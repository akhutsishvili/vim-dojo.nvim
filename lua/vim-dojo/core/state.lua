-- vim-dojo/core/state.lua
-- Global state machine for game flow

local events = require("vim-dojo.core.events")

local M = {}

-- Game states
M.States = {
  IDLE = "idle",           -- Not running, waiting to start
  MENU = "menu",           -- Showing game selection menu
  INIT = "init",           -- Initializing a game/round
  COUNTDOWN = "countdown", -- Countdown before round starts
  ACTIVE = "active",       -- Round in progress
  EVALUATE = "evaluate",   -- Checking win/lose condition
  RESULT = "result",       -- Showing round result
  SESSION_END = "session_end", -- Session complete, showing summary
}

-- Valid state transitions
local transitions = {
  [M.States.IDLE] = { M.States.MENU, M.States.INIT },
  [M.States.MENU] = { M.States.INIT, M.States.IDLE },
  [M.States.INIT] = { M.States.COUNTDOWN, M.States.IDLE },
  [M.States.COUNTDOWN] = { M.States.ACTIVE, M.States.IDLE },
  [M.States.ACTIVE] = { M.States.EVALUATE, M.States.IDLE },
  [M.States.EVALUATE] = { M.States.RESULT },
  [M.States.RESULT] = { M.States.INIT, M.States.SESSION_END, M.States.MENU, M.States.IDLE },
  [M.States.SESSION_END] = { M.States.MENU, M.States.IDLE },
}

-- Current state
local current_state = M.States.IDLE

-- Session data
local session = {
  game_type = nil,      -- Current game being played
  difficulty = nil,     -- Current difficulty level
  round = 0,            -- Current round number
  total_rounds = 10,    -- Rounds per session
  wins = 0,             -- Rounds won
  losses = 0,           -- Rounds lost
  streak = 0,           -- Current win/loss streak (positive = wins)
  start_time = nil,     -- Session start timestamp
  round_start_time = nil, -- Current round start timestamp
  keystrokes = 0,       -- Total keystrokes this session
  round_data = {},      -- Data for current round (set by game)
}

--- Check if a transition is valid
---@param from string Current state
---@param to string Target state
---@return boolean
local function is_valid_transition(from, to)
  local valid = transitions[from]
  if not valid then
    return false
  end
  for _, state in ipairs(valid) do
    if state == to then
      return true
    end
  end
  return false
end

--- Get current state
---@return string
function M.get()
  return current_state
end

--- Check if in a specific state
---@param state string State to check
---@return boolean
function M.is(state)
  return current_state == state
end

--- Transition to a new state
---@param new_state string Target state
---@param data table|nil Optional data to pass with transition
---@return boolean Success
function M.transition(new_state, data)
  if not is_valid_transition(current_state, new_state) then
    vim.notify(
      string.format("[vim-dojo] Invalid state transition: %s -> %s", current_state, new_state),
      vim.log.levels.WARN
    )
    return false
  end

  local old_state = current_state
  current_state = new_state

  events.emit(events.events.STATE_CHANGE, {
    from = old_state,
    to = new_state,
    data = data,
  })

  return true
end

--- Force state (use sparingly, mainly for cleanup)
---@param state string State to force
function M.force(state)
  local old_state = current_state
  current_state = state
  events.emit(events.events.STATE_CHANGE, {
    from = old_state,
    to = state,
    forced = true,
  })
end

--- Get session data
---@return table
function M.get_session()
  return vim.deepcopy(session)
end

--- Update session data
---@param updates table Fields to update
function M.update_session(updates)
  for k, v in pairs(updates) do
    session[k] = v
  end
end

--- Start a new session
---@param game_type string Game type identifier
---@param difficulty string Difficulty level
---@param total_rounds number|nil Number of rounds (default 10)
function M.start_session(game_type, difficulty, total_rounds)
  session = {
    game_type = game_type,
    difficulty = difficulty,
    round = 0,
    total_rounds = total_rounds or 10,
    wins = 0,
    losses = 0,
    streak = 0,
    start_time = vim.loop.now(),
    round_start_time = nil,
    keystrokes = 0,
    round_data = {},
  }
end

--- Start a new round
function M.start_round()
  session.round = session.round + 1
  session.round_start_time = vim.loop.now()
  session.round_data = {}
end

--- Record round result
---@param won boolean Whether the round was won
---@param data table|nil Additional round data
function M.record_round(won, data)
  if won then
    session.wins = session.wins + 1
    if session.streak >= 0 then
      session.streak = session.streak + 1
    else
      session.streak = 1
    end
  else
    session.losses = session.losses + 1
    if session.streak <= 0 then
      session.streak = session.streak - 1
    else
      session.streak = -1
    end
  end

  if data then
    for k, v in pairs(data) do
      session.round_data[k] = v
    end
  end
end

--- Add keystrokes to session count
---@param count number Number of keystrokes
function M.add_keystrokes(count)
  session.keystrokes = session.keystrokes + (count or 1)
end

--- Check if session is complete
---@return boolean
function M.is_session_complete()
  return session.round >= session.total_rounds
end

--- Get session stats
---@return table
function M.get_session_stats()
  local elapsed = vim.loop.now() - (session.start_time or vim.loop.now())
  local minutes = elapsed / 60000

  return {
    game_type = session.game_type,
    difficulty = session.difficulty,
    rounds_played = session.round,
    total_rounds = session.total_rounds,
    wins = session.wins,
    losses = session.losses,
    success_rate = session.round > 0 and (session.wins / session.round) or 0,
    streak = session.streak,
    duration_ms = elapsed,
    keystrokes = session.keystrokes,
    wpm = minutes > 0 and ((session.keystrokes / 5) / minutes) or 0,
  }
end

--- Reset to idle state
function M.reset()
  current_state = M.States.IDLE
  session = {
    game_type = nil,
    difficulty = nil,
    round = 0,
    total_rounds = 10,
    wins = 0,
    losses = 0,
    streak = 0,
    start_time = nil,
    round_start_time = nil,
    keystrokes = 0,
    round_data = {},
  }
end

return M
