-- vim-dojo/engine/game_runner.lua
-- Core game loop controller

local state = require("vim-dojo.core.state")
local events = require("vim-dojo.core.events")
local config = require("vim-dojo.core.config")
local window = require("vim-dojo.ui.window")
local registry = require("vim-dojo.games.registry")
local validator = require("vim-dojo.engine.validator")
local levels = require("vim-dojo.difficulty.levels")
local hud = require("vim-dojo.ui.hud")

local M = {}

-- Runner state
local runner = {
  current_game = nil,
  round_data = nil,
  timer_handle = nil,
  tick_handle = nil,
  time_remaining = 0,
  check_handle = nil,
  hint_shown = false,
  round_id = 0,  -- Prevents stale timer callbacks
  watched_buf = nil,  -- Track buffer for cleanup
}

--- Stop all timers and increment round_id to invalidate stale callbacks
local function stop_timers()
  -- Increment round_id to invalidate any pending timer callbacks
  runner.round_id = runner.round_id + 1

  if runner.timer_handle then
    vim.fn.timer_stop(runner.timer_handle)
    runner.timer_handle = nil
  end
  if runner.tick_handle then
    vim.fn.timer_stop(runner.tick_handle)
    runner.tick_handle = nil
  end
  if runner.check_handle then
    vim.fn.timer_stop(runner.check_handle)
    runner.check_handle = nil
  end

  -- Clean up autocmds immediately
  pcall(vim.api.nvim_del_augroup_by_name, "VimDojoRunner")
end

--- Handle round timeout
---@param expected_round_id number The round_id when timer was started
local function on_timeout(expected_round_id)
  -- Guard: ignore stale timer callbacks
  if expected_round_id ~= runner.round_id then
    return
  end

  stop_timers()

  if not state.is(state.States.ACTIVE) then
    return
  end

  state.record_round(false, { reason = "timeout" })
  events.emit(events.events.ROUND_TIMEOUT, {})
  events.emit(events.events.ROUND_LOSE, { reason = "timeout" })

  state.transition(state.States.EVALUATE)
  M.show_round_result(false, "Time's up!")
end

--- Timer tick (updates HUD)
---@param expected_round_id number The round_id when timer was started
local function on_tick(expected_round_id)
  -- Guard: ignore stale timer callbacks
  if expected_round_id ~= runner.round_id then
    return
  end

  runner.time_remaining = runner.time_remaining - 100

  events.emit(events.events.TIMER_TICK, {
    remaining = runner.time_remaining,
  })

  -- Update HUD
  hud.update_timer(runner.time_remaining)

  -- Check for hint display
  if not runner.hint_shown and runner.current_game then
    local session = state.get_session()
    local level = levels.get(session.difficulty)
    if level.hint_delay_ms and runner.time_remaining <= level.hint_delay_ms then
      runner.hint_shown = true
      local hint = runner.current_game:get_hint(runner.round_data)
      hud.show_hint(hint)
    end
  end
end

--- Check win condition (called on buffer change)
---@param expected_round_id number|nil The round_id when watch was set up
local function check_win(expected_round_id)
  -- Guard: ignore stale callbacks
  if expected_round_id and expected_round_id ~= runner.round_id then
    return
  end

  if not state.is(state.States.ACTIVE) then
    return
  end

  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- Get cursor position and adjust for HUD offset
  local cursor = vim.api.nvim_win_get_cursor(window.get_win())
  local hud_offset = hud.get_content_start()

  -- Adjust cursor row to be relative to game content
  local game_cursor = { cursor[1] - hud_offset, cursor[2] }

  -- Get only the game content lines (after HUD)
  local all_lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local game_lines = {}
  for i = hud_offset + 1, #all_lines do
    table.insert(game_lines, all_lines[i])
  end

  local won, reason = runner.current_game:check_win(game_lines, game_cursor, runner.round_data)

  if won then
    stop_timers()

    -- Return to normal mode
    vim.cmd("stopinsert")
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)

    local session = state.get_session()
    local elapsed = vim.loop.now() - (session.round_start_time or vim.loop.now())

    state.record_round(true, {
      time_ms = elapsed,
      reason = reason,
    })

    events.emit(events.events.ROUND_WIN, {
      time_ms = elapsed,
      reason = reason,
    })

    state.transition(state.States.EVALUATE)
    M.show_round_result(true, reason)
  end
end

--- Set up buffer change detection
local function setup_buffer_watch()
  -- Clear any existing autocmds first
  pcall(vim.api.nvim_del_augroup_by_name, "VimDojoRunner")

  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- Track buffer for reference
  runner.watched_buf = buf

  -- Capture current round_id to detect stale callbacks
  local current_round_id = runner.round_id

  -- Watch for text changes
  vim.api.nvim_buf_attach(buf, false, {
    on_lines = function()
      -- Check if this callback is stale
      if current_round_id ~= runner.round_id then
        return true  -- Detach
      end
      if not vim.api.nvim_buf_is_valid(buf) then
        return true  -- Detach
      end
      if state.is(state.States.ACTIVE) then
        vim.schedule(function()
          check_win(current_round_id)
        end)
      end
      return not state.is(state.States.ACTIVE)  -- Detach when not active
    end,
  })

  -- Watch for cursor movement
  local augroup = vim.api.nvim_create_augroup("VimDojoRunner", { clear = true })
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
    group = augroup,
    buffer = buf,
    callback = function()
      -- Check if this callback is stale
      if current_round_id ~= runner.round_id then
        return true  -- Remove autocmd
      end
      if state.is(state.States.ACTIVE) then
        -- Track keystrokes (approximate)
        state.add_keystrokes(1)
        check_win(current_round_id)
      end
    end,
  })
end

--- Show round result
---@param won boolean
---@param reason string|nil
function M.show_round_result(won, reason)
  state.transition(state.States.RESULT)

  local session = state.get_session()

  -- Immediate transition to next round (no pause)
  vim.defer_fn(function()
    -- Guard: only proceed if still in RESULT state
    if not state.is(state.States.RESULT) then
      return
    end

    if state.is_session_complete() then
      state.transition(state.States.SESSION_END)
      -- Require here to avoid circular dependency
      local results = require("vim-dojo.ui.results")
      results.show_session_summary()
    else
      -- Continue to next round immediately
      state.transition(state.States.INIT)
      M.start_round(true) -- skip countdown
    end
  end, won and 100 or 500) -- Very brief pause
end

--- Start a round
---@param skip_countdown boolean|nil Skip the countdown (for subsequent rounds)
function M.start_round(skip_countdown)
  if not runner.current_game then
    vim.notify("[vim-dojo] No game loaded", vim.log.levels.ERROR)
    return
  end

  -- Guard: don't start if session has ended or we're idle
  if state.is(state.States.SESSION_END) or state.is(state.States.IDLE) then
    return
  end

  state.start_round()
  runner.hint_shown = false

  local session = state.get_session()

  -- Generate round content
  runner.round_data = runner.current_game:generate_round(session.round)

  -- Skip countdown for rounds after the first
  if skip_countdown or session.round > 1 then
    state.transition(state.States.COUNTDOWN)
    M.activate_round()
  else
    state.transition(state.States.COUNTDOWN)
    local countdown = config.get("session.countdown_seconds") or 3
    hud.show_countdown(countdown, function()
      M.activate_round()
    end)
  end
end

--- Activate the round (after countdown)
function M.activate_round()
  -- Guard: only activate if in COUNTDOWN state
  if not state.is(state.States.COUNTDOWN) then
    return
  end

  -- Check buffer validity before proceeding
  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    M.quit()
    return
  end

  state.transition(state.States.ACTIVE)

  -- Increment round_id for this new round
  runner.round_id = runner.round_id + 1
  local current_round_id = runner.round_id

  -- Ensure we're in normal mode (clear any visual selection)
  vim.cmd("stopinsert")
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)

  local session = state.get_session()
  local level = levels.get(session.difficulty)

  -- Set game content for HUD to render
  hud.set_game_content(runner.round_data.content)

  -- Update HUD (this renders both HUD and game content)
  hud.update({
    round = session.round,
    total_rounds = session.total_rounds,
    streak = session.streak,
    instruction = runner.round_data.instructions,
  })

  -- Make buffer modifiable for the game
  pcall(vim.api.nvim_buf_set_option, buf, "modifiable", true)

  -- Set filetype if specified by the game (enables language-specific motions like ]m)
  if runner.round_data.filetype then
    pcall(vim.api.nvim_buf_set_option, buf, "filetype", runner.round_data.filetype)
  end

  -- Position cursor (accounting for HUD offset)
  if runner.round_data.start_pos then
    local hud_offset = hud.get_content_start()
    window.set_cursor(runner.round_data.start_pos.row + hud_offset, runner.round_data.start_pos.col)
  end

  -- Set up timers
  runner.time_remaining = level.round_time_ms

  -- Main timeout (pass round_id to detect stale callbacks)
  runner.timer_handle = vim.fn.timer_start(level.round_time_ms, function()
    vim.schedule(function()
      on_timeout(current_round_id)
    end)
  end)

  -- Tick for HUD updates (every 100ms)
  runner.tick_handle = vim.fn.timer_start(100, function()
    vim.schedule(function()
      on_tick(current_round_id)
    end)
  end, { ["repeat"] = -1 })

  -- Quiz mode: set up answer keymaps instead of buffer watchers
  if runner.round_data.quiz_mode and runner.current_game.setup_input then
    -- For quiz type_command questions, keep buffer modifiable on the input line
    -- For multiple choice, make buffer read-only
    local q = runner.round_data.question_data
    if q and q.question_type == "multiple_choice" then
      pcall(vim.api.nvim_buf_set_option, buf, "modifiable", false)
    end

    runner.current_game:setup_input(runner.round_data, function(correct, answer)
      -- Guard: ignore stale callbacks
      if current_round_id ~= runner.round_id then
        return
      end
      if not state.is(state.States.ACTIVE) then
        return
      end

      stop_timers()

      local session_data = state.get_session()
      local elapsed = vim.loop.now() - (session_data.round_start_time or vim.loop.now())

      state.record_round(correct, {
        time_ms = elapsed,
        reason = correct and "correct_answer" or "wrong_answer",
      })

      if correct then
        events.emit(events.events.ROUND_WIN, { time_ms = elapsed })
      else
        events.emit(events.events.ROUND_LOSE, { reason = "wrong_answer" })
      end

      state.transition(state.States.EVALUATE)

      -- Show feedback briefly using the quiz renderer
      local ok, renderer = pcall(require, "vim-dojo.games.quiz.renderer")
      if ok then
        local feedback_lines = renderer.render_feedback(
          runner.round_data.question_data,
          correct,
          answer,
          elapsed
        )
        pcall(vim.api.nvim_buf_set_option, buf, "modifiable", true)
        hud.set_game_content(feedback_lines)
        hud.render()
      end

      M.show_round_result(correct, correct and "Correct!" or "Incorrect")
    end)
  else
    -- Standard game: set up buffer watchers for win condition checking
    setup_buffer_watch()
  end

  events.emit(events.events.ROUND_START, {
    round = session.round,
    round_data = runner.round_data,
  })
end

--- Start a game session
---@param game_name string Game type identifier
---@param difficulty string|nil Difficulty level (uses config default if nil)
function M.start_game(game_name, difficulty)
  -- Get game
  local game = registry.get(game_name)
  if not game then
    vim.notify(string.format("[vim-dojo] Game not found: %s", game_name), vim.log.levels.ERROR)
    return
  end

  -- Get difficulty
  difficulty = difficulty or config.get("difficulty.initial_level") or "beginner"

  -- Initialize
  runner.current_game = game
  game:init(difficulty)

  -- Set up session
  local total_rounds = config.get("session.rounds_per_session") or 10
  state.start_session(game_name, difficulty, total_rounds)

  -- Open window
  window.open({ title = " " .. game.display_name .. " " })

  -- Set up quit keymap
  local quit_key = config.get("keymaps.quit") or "q"
  window.set_keymap("n", quit_key, function()
    M.quit()
  end, { desc = "Quit game" })

  events.emit(events.events.GAME_START, {
    game = game_name,
    difficulty = difficulty,
  })

  -- Initialize HUD
  hud.init()

  -- Start first round
  state.transition(state.States.INIT)
  M.start_round()
end

--- Quit current game
function M.quit()
  stop_timers()  -- Also cleans up autocmds and increments round_id

  if runner.current_game then
    runner.current_game:cleanup()
    runner.current_game = nil
  end

  runner.round_data = nil
  runner.watched_buf = nil

  window.close()
  state.reset()

  events.emit(events.events.GAME_END, {})
end

--- Restart current game
function M.restart()
  if not runner.current_game then
    return
  end

  local game_name = runner.current_game.name
  local session = state.get_session()
  local difficulty = session.difficulty

  M.quit()

  vim.defer_fn(function()
    M.start_game(game_name, difficulty)
  end, 100)
end

--- Get current game info
---@return table|nil
function M.get_current_game()
  if runner.current_game then
    return runner.current_game:get_info()
  end
  return nil
end

--- Check if a game is running
---@return boolean
function M.is_running()
  return runner.current_game ~= nil and not state.is(state.States.IDLE)
end

return M
