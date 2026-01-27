-- vim-dojo/games/quiz/renderer.lua
-- Formats quiz questions for display in the floating buffer

local window = require("vim-dojo.ui.window")

local M = {}

--- Build a separator line of the given width
---@param width number Width in characters
---@return string
local function separator(width)
  return string.rep("─", width)
end

--- Pad text with a left margin
---@param text string
---@param margin number|nil Default 2
---@return string
local function pad(text, margin)
  margin = margin or 2
  return string.rep(" ", margin) .. text
end

--- Render a multiple choice question
---@param question_data table The question record
---@param round_num number Current round number
---@param total_rounds number Total rounds in the session
---@param streak number Current combo/streak count
---@return string[] Lines for the buffer
function M.render_multiple_choice(question_data, round_num, total_rounds, streak)
  local dims = window.get_dimensions()
  local width = dims.width > 0 and dims.width or 60

  local lines = {}

  -- Line 1: header
  local header = "DOJO QUIZ"
  local round_info = string.format("Round %d/%d", round_num, total_rounds)
  local header_padding = width - #header - #round_info - 4
  if header_padding < 1 then header_padding = 1 end
  table.insert(lines, pad(header .. string.rep(" ", header_padding) .. round_info))

  -- Line 2: separator
  table.insert(lines, separator(width))

  -- Line 3: empty
  table.insert(lines, "")

  -- Line 4: question text (may wrap, but we display as-is)
  table.insert(lines, pad(question_data.question))

  -- Line 5: empty
  table.insert(lines, "")

  -- Lines 6-9: choices a/b/c/d
  local choice_labels = { "a", "b", "c", "d" }
  for i, choice in ipairs(question_data.choices) do
    local label = choice_labels[i] or tostring(i)
    table.insert(lines, pad("  " .. label .. ")  " .. choice))
  end

  -- Line 10: empty
  table.insert(lines, "")

  -- Line 11: instruction
  table.insert(lines, pad("Press a, b, c, or d to answer"))

  -- Line 12: separator
  table.insert(lines, separator(width))

  -- Line 13: category + streak info
  local cat_text = "Category: " .. (question_data.category or "general")
  local streak_text = ""
  if streak and streak > 0 then
    streak_text = "  Streak: " .. streak
  end
  table.insert(lines, pad(cat_text .. streak_text))

  return lines
end

--- Render a type-command question
---@param question_data table The question record
---@param round_num number Current round number
---@param total_rounds number Total rounds in the session
---@param streak number Current combo/streak count
---@return string[] Lines for the buffer
function M.render_type_command(question_data, round_num, total_rounds, streak)
  local dims = window.get_dimensions()
  local width = dims.width > 0 and dims.width or 60

  local lines = {}

  -- Line 1: header
  local header = "DOJO QUIZ"
  local round_info = string.format("Round %d/%d", round_num, total_rounds)
  local header_padding = width - #header - #round_info - 4
  if header_padding < 1 then header_padding = 1 end
  table.insert(lines, pad(header .. string.rep(" ", header_padding) .. round_info))

  -- Line 2: separator
  table.insert(lines, separator(width))

  -- Line 3: empty
  table.insert(lines, "")

  -- Line 4: question text
  table.insert(lines, pad(question_data.question))

  -- Line 5: empty
  table.insert(lines, "")

  -- Optional: code context block
  if question_data.context then
    table.insert(lines, pad("Context:"))
    for _, ctx_line in ipairs(question_data.context.lines) do
      table.insert(lines, pad("  " .. ctx_line, 4))
    end
    if question_data.context.cursor_desc then
      table.insert(lines, pad("  (" .. question_data.context.cursor_desc .. ")", 4))
    end
    table.insert(lines, "")
  end

  -- Input line: "Type your answer: "
  -- This is the line the player will edit
  table.insert(lines, pad("Type your answer: "))

  -- Empty
  table.insert(lines, "")

  -- Instruction
  table.insert(lines, pad("Press <Enter> to submit your answer"))

  -- Separator
  table.insert(lines, separator(width))

  -- Category + streak
  local cat_text = "Category: " .. (question_data.category or "general")
  local streak_text = ""
  if streak and streak > 0 then
    streak_text = "  Streak: " .. streak
  end
  table.insert(lines, pad(cat_text .. streak_text))

  return lines
end

--- Find the line number (1-indexed) of the input prompt in rendered type_command content
---@param lines string[] The rendered lines
---@return number|nil The 1-indexed line number of the input line
function M.find_input_line(lines)
  for i, line in ipairs(lines) do
    if line:match("Type your answer:") then
      return i
    end
  end
  return nil
end

--- Render answer feedback (correct/incorrect)
---@param question_data table The question record
---@param was_correct boolean Whether the answer was correct
---@param player_answer string|number The player's answer
---@param time_ms number|nil Time taken in milliseconds
---@return string[] Lines for the buffer
function M.render_feedback(question_data, was_correct, player_answer, time_ms)
  local dims = window.get_dimensions()
  local width = dims.width > 0 and dims.width or 60

  local lines = {}

  -- Empty lines to visually center
  table.insert(lines, "")

  -- Result banner
  if was_correct then
    table.insert(lines, window.center_text("CORRECT!"))
  else
    table.insert(lines, window.center_text("INCORRECT"))
  end

  table.insert(lines, "")

  -- Show what the player answered
  if question_data.question_type == "multiple_choice" then
    local choice_labels = { "a", "b", "c", "d" }
    local player_label = choice_labels[player_answer] or "?"
    local player_text = question_data.choices[player_answer] or "?"
    table.insert(lines, pad("Your answer:    " .. player_label .. ") " .. player_text))

    if not was_correct then
      local correct_label = choice_labels[question_data.correct_index] or "?"
      local correct_text = question_data.choices[question_data.correct_index] or "?"
      table.insert(lines, pad("Correct answer: " .. correct_label .. ") " .. correct_text))
    end
  else
    table.insert(lines, pad("Your answer:    " .. tostring(player_answer)))

    if not was_correct then
      local correct = table.concat(question_data.correct_answers, " or ")
      table.insert(lines, pad("Correct answer: " .. correct))
    end
  end

  table.insert(lines, "")

  -- Explanation
  if question_data.explanation then
    table.insert(lines, pad(question_data.explanation))
  end

  table.insert(lines, "")

  -- Timing info
  if time_ms then
    local seconds = time_ms / 1000
    table.insert(lines, pad(string.format("Time: %.1fs", seconds)))
  end

  table.insert(lines, "")
  table.insert(lines, separator(width))
  table.insert(lines, window.center_text("Next question shortly..."))

  return lines
end

return M
