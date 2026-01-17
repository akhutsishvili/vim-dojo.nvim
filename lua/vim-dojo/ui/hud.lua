-- vim-dojo/ui/hud.lua
-- Timer, score, streak display

local window = require("vim-dojo.ui.window")

local M = {}

-- HUD state
local hud = {
  lines = {},
  content_start = 5, -- Line where game content starts
  hint_line = nil,
  game_content = {}, -- Store game content separately
  round_text = "",   -- Stored for timer updates
  streak_text = "",  -- Stored for timer updates
}

-- HUD layout constants
local TIMER_LINE = 1
local INFO_LINE = 2
local INSTRUCTION_LINE = 3
local SEPARATOR_LINE = 4

--- Format time in seconds
---@param ms number Milliseconds
---@return string
local function format_time(ms)
  local seconds = math.floor(ms / 1000)
  local tenths = math.floor((ms % 1000) / 100)
  return string.format("%d.%d", seconds, tenths)
end

--- Create progress bar
---@param current number Current value
---@param total number Total value
---@param width number Bar width in characters
---@return string
local function progress_bar(current, total, width)
  local filled = math.floor((current / total) * width)
  local empty = width - filled
  return "[" .. string.rep("█", filled) .. string.rep("░", empty) .. "]"
end

--- Create streak indicator
---@param streak number Current streak (positive = wins, negative = losses)
---@return string
local function streak_indicator(streak)
  if streak == 0 then
    return ""
  elseif streak > 0 then
    return " 🔥" .. streak
  else
    return " ❄️" .. math.abs(streak)
  end
end

--- Initialize HUD
function M.init()
  hud.lines = {}
  hud.hint_line = nil
  hud.game_content = {}
end

--- Set game content (called before update)
---@param content string[] Game content lines
function M.set_game_content(content)
  hud.game_content = content or {}
end

--- Build timer line with fixed layout
---@param timer_str string Timer display string
---@param width number Line width
---@return string
local function build_timer_line(timer_str, width)
  -- Fixed width timer area (15 chars): "Time: XX.X    "
  local timer_part = string.format("%-15s", timer_str)
  -- Right side with round info
  local right_part = hud.round_text .. hud.streak_text
  local padding = width - #timer_part - #right_part - 1
  if padding < 1 then padding = 1 end
  return " " .. timer_part .. string.rep(" ", padding) .. right_part
end

--- Update HUD display
---@param data table { round, total_rounds, streak, instruction }
function M.update(data)
  local dims = window.get_dimensions()
  local width = dims.width - 4 -- Padding

  -- Store round info for timer updates
  hud.round_text = string.format("Round %d/%d", data.round or 1, data.total_rounds or 10)
  hud.streak_text = streak_indicator(data.streak or 0)

  -- Line 1: Timer and round info
  local line1 = build_timer_line("Time: --.-", width)

  -- Line 2: Progress bar
  local bar = progress_bar(data.round or 1, data.total_rounds or 10, math.min(40, width - 10))
  local line2 = " " .. bar

  -- Line 3: Instructions
  local instruction = data.instruction or "Complete the challenge!"
  local line3 = " " .. instruction

  -- Line 4: Separator
  local line4 = string.rep("─", width)

  hud.lines = { line1, line2, line3, line4 }

  M.render()
end

--- Update timer display
---@param ms number Remaining milliseconds
function M.update_timer(ms)
  if #hud.lines < 1 then
    return
  end

  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local dims = window.get_dimensions()
  local width = dims.width - 4

  local timer_text = "Time: " .. format_time(ms)

  -- Rebuild the timer line with fixed layout
  hud.lines[TIMER_LINE] = build_timer_line(timer_text, width)

  -- Only update the timer line in the buffer (protected to handle race conditions)
  pcall(function()
    vim.api.nvim_buf_set_option(buf, "modifiable", true)
    vim.api.nvim_buf_set_lines(buf, 0, 1, false, { hud.lines[TIMER_LINE] })
  end)
end

--- Show hint
---@param hint string Hint text
function M.show_hint(hint)
  if not hint or hint == "" then
    return
  end

  -- Store hint and re-render to recalculate content_start properly
  hud.hint_line = " 💡 Hint: " .. hint
  M.render()
end

--- Render HUD to buffer
function M.render()
  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- Build new buffer content
  local new_lines = vim.deepcopy(hud.lines)

  -- Add hint if present
  if hud.hint_line then
    table.insert(new_lines, hud.hint_line)
  end

  -- Add empty line before game content
  table.insert(new_lines, "")
  hud.content_start = #new_lines

  -- Add game content
  for _, line in ipairs(hud.game_content) do
    table.insert(new_lines, line)
  end

  -- Update buffer (protected to handle race conditions)
  pcall(function()
    vim.api.nvim_buf_set_option(buf, "modifiable", true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, new_lines)
  end)
end

--- Show countdown
---@param seconds number Countdown seconds
---@param callback function Called when countdown complete
function M.show_countdown(seconds, callback)
  local buf = window.get_buf()
  if not buf then
    callback()
    return
  end

  local dims = window.get_dimensions()

  local function show_count(n)
    if n <= 0 then
      callback()
      return
    end

    local lines = {}
    local vertical_center = math.floor(dims.height / 2) - 2

    for _ = 1, vertical_center do
      table.insert(lines, "")
    end

    local count_text = tostring(n)
    local centered = window.center_text(count_text)
    table.insert(lines, centered)
    table.insert(lines, "")
    table.insert(lines, window.center_text("Get ready..."))

    window.set_content(lines)

    vim.defer_fn(function()
      show_count(n - 1)
    end, 1000)
  end

  show_count(seconds)
end

--- Show result message
---@param won boolean
---@param message string
function M.show_result(won, message)
  local buf = window.get_buf()
  if not buf then
    return
  end

  local dims = window.get_dimensions()

  local lines = {}
  local vertical_center = math.floor(dims.height / 2) - 2

  for _ = 1, vertical_center do
    table.insert(lines, "")
  end

  local result_text = won and "✅ SUCCESS!" or "❌ FAILED"
  table.insert(lines, window.center_text(result_text))
  table.insert(lines, "")
  if message then
    table.insert(lines, window.center_text(message))
  end

  window.set_content(lines)
end

--- Get content start line (for game to know where to put content)
---@return number
function M.get_content_start()
  return hud.content_start
end

return M
