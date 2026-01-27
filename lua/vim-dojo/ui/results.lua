-- vim-dojo/ui/results.lua
-- Round and session results display

local window = require("vim-dojo.ui.window")
local state = require("vim-dojo.core.state")
local config = require("vim-dojo.core.config")
local events = require("vim-dojo.core.events")

local M = {}

--- Format duration
---@param ms number Milliseconds
---@return string
local function format_duration(ms)
  local seconds = ms / 1000
  if seconds < 60 then
    return string.format("%.1fs", seconds)
  else
    local minutes = math.floor(seconds / 60)
    local secs = seconds % 60
    return string.format("%dm %.1fs", minutes, secs)
  end
end

--- Create a stat line
---@param label string
---@param value string
---@param width number
---@return string
local function stat_line(label, value, width)
  local dots = width - #label - #value - 4
  if dots < 1 then
    dots = 1
  end
  return "  " .. label .. " " .. string.rep(".", dots) .. " " .. value
end

--- Show session summary
function M.show_session_summary()
  local stats = state.get_session_stats()
  local dims = window.get_dimensions()
  local width = dims.width - 8

  local lines = {}

  -- Header
  table.insert(lines, "")
  table.insert(lines, window.center_text("🏆 SESSION COMPLETE 🏆"))
  table.insert(lines, "")
  table.insert(lines, string.rep("═", width))
  table.insert(lines, "")

  -- Performance grade
  local grade = "F"
  local grade_emoji = "💀"
  if stats.success_rate >= 0.95 then
    grade = "S"
    grade_emoji = "🌟"
  elseif stats.success_rate >= 0.9 then
    grade = "A"
    grade_emoji = "🥇"
  elseif stats.success_rate >= 0.8 then
    grade = "B"
    grade_emoji = "🥈"
  elseif stats.success_rate >= 0.7 then
    grade = "C"
    grade_emoji = "🥉"
  elseif stats.success_rate >= 0.6 then
    grade = "D"
    grade_emoji = "📝"
  end

  table.insert(lines, window.center_text(grade_emoji .. " Grade: " .. grade .. " " .. grade_emoji))
  table.insert(lines, "")
  table.insert(lines, string.rep("─", width))
  table.insert(lines, "")

  -- Stats
  table.insert(lines, stat_line("Game", stats.game_type or "Unknown", width))
  table.insert(lines, stat_line("Difficulty", stats.difficulty or "Unknown", width))
  table.insert(lines, "")
  table.insert(lines, stat_line("Rounds Won", tostring(stats.wins), width))
  table.insert(lines, stat_line("Rounds Lost", tostring(stats.losses), width))
  table.insert(lines, stat_line("Success Rate", string.format("%.0f%%", stats.success_rate * 100), width))
  table.insert(lines, "")
  table.insert(lines, stat_line("Duration", format_duration(stats.duration_ms), width))
  table.insert(lines, stat_line("Keystrokes", tostring(stats.keystrokes), width))
  table.insert(lines, stat_line("WPM", string.format("%.0f", stats.wpm), width))

  -- Best streak
  if math.abs(stats.streak) > 1 then
    local streak_text = stats.streak > 0 and ("+" .. stats.streak .. " wins") or (stats.streak .. " losses")
    table.insert(lines, stat_line("Final Streak", streak_text, width))
  end

  table.insert(lines, "")
  table.insert(lines, string.rep("─", width))
  table.insert(lines, "")

  -- Cross-reference suggestions (quiz ↔ drill)
  local game_type = stats.game_type or ""
  local suggestion = nil

  if game_type:match("^quiz%.") then
    -- Quiz completed — suggest related drills
    local drill_map = {
      ["quiz.navigation"] = "Try: motion.hjkl, motion.word, motion.paragraph",
      ["quiz.editing"] = "Try: text_objects.inner, operator.change, edit.dot_repeat",
      ["quiz.search"] = "Try: search.char, search.pattern, search.star",
      ["quiz.advanced"] = "Try: advanced.macros, advanced.marks, visual.block_insert",
      ["quiz.mixed"] = "Try any drill to build muscle memory!",
    }
    suggestion = drill_map[game_type]
    if suggestion then
      suggestion = "Practice what you learned! " .. suggestion
    end
  else
    -- Drill completed — suggest related quiz
    local quiz_map = {
      motion = "quiz.navigation",
      search = "quiz.search",
      text_objects = "quiz.editing",
      operator = "quiz.editing",
      edit = "quiz.editing",
      visual = "quiz.advanced",
      advanced = "quiz.advanced",
      code = "quiz.advanced",
    }
    local category = game_type:match("^([^%.]+)%.")
    local quiz_name = quiz_map[category]
    if quiz_name and stats.success_rate >= 0.7 then
      suggestion = "Test your knowledge! Try: " .. quiz_name
    end
  end

  if suggestion then
    table.insert(lines, "  " .. suggestion)
    table.insert(lines, "")
    table.insert(lines, string.rep("─", width))
    table.insert(lines, "")
  end

  -- Options
  table.insert(lines, window.center_text("What's next?"))
  table.insert(lines, "")
  table.insert(lines, window.center_text("[r] Replay  │  [m] Menu  │  [q] Quit"))

  window.set_content(lines)

  -- Set up keymaps
  local quit_key = config.get("keymaps.quit") or "q"
  local menu_key = config.get("keymaps.menu") or "m"
  local restart_key = config.get("keymaps.restart") or "r"

  window.set_keymap("n", restart_key, function()
    local runner = require("vim-dojo.engine.game_runner")
    runner.restart()
  end, { desc = "Replay" })

  window.set_keymap("n", menu_key, function()
    local runner = require("vim-dojo.engine.game_runner")
    runner.quit()
    vim.defer_fn(function()
      local menu = require("vim-dojo.ui.menu")
      menu.open()
    end, 100)
  end, { desc = "Back to menu" })

  window.set_keymap("n", quit_key, function()
    local runner = require("vim-dojo.engine.game_runner")
    runner.quit()
  end, { desc = "Quit" })

  window.set_keymap("n", "<Esc>", function()
    local runner = require("vim-dojo.engine.game_runner")
    runner.quit()
  end, { desc = "Quit" })

  -- Save progress
  vim.defer_fn(function()
    local persistence = require("vim-dojo.progress.persistence")
    persistence.save_session(stats)
  end, 0)
end

--- Show round result briefly
---@param won boolean
---@param time_ms number|nil Time taken
---@param message string|nil Additional message
function M.show_round_result(won, time_ms, message)
  local dims = window.get_dimensions()
  local lines = {}

  local vertical_center = math.floor(dims.height / 2) - 3

  for _ = 1, vertical_center do
    table.insert(lines, "")
  end

  if won then
    table.insert(lines, window.center_text("✅ SUCCESS!"))
    if time_ms then
      table.insert(lines, window.center_text(format_duration(time_ms)))
    end
  else
    table.insert(lines, window.center_text("❌ FAILED"))
  end

  if message then
    table.insert(lines, "")
    table.insert(lines, window.center_text(message))
  end

  window.set_content(lines)
end

return M
