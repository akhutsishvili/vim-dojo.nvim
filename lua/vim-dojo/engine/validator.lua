-- vim-dojo/engine/validator.lua
-- Win condition checking utilities

local M = {}

--- Check if cursor is at exact position
---@param cursor table { row, col } (1-indexed row, 0-indexed col)
---@param target table { row, col }
---@return boolean
function M.cursor_at(cursor, target)
  return cursor[1] == target.row and cursor[2] == target.col
end

--- Check if cursor is on target row
---@param cursor table { row, col }
---@param target_row number
---@return boolean
function M.cursor_on_row(cursor, target_row)
  return cursor[1] == target_row
end

--- Check if cursor is on target column
---@param cursor table { row, col }
---@param target_col number
---@return boolean
function M.cursor_on_col(cursor, target_col)
  return cursor[2] == target_col
end

--- Check if buffer content matches expected
---@param actual string[]
---@param expected string[]
---@return boolean
function M.buffer_equals(actual, expected)
  if #actual ~= #expected then
    return false
  end
  for i, line in ipairs(actual) do
    if line ~= expected[i] then
      return false
    end
  end
  return true
end

--- Check if specific line matches
---@param lines string[]
---@param line_num number 1-indexed
---@param expected string
---@return boolean
function M.line_equals(lines, line_num, expected)
  if line_num < 1 or line_num > #lines then
    return false
  end
  return lines[line_num] == expected
end

--- Check if text was deleted (line is shorter or missing)
---@param original string[]
---@param current string[]
---@param target_line number
---@param target_text string
---@return boolean
function M.text_deleted(original, current, target_line, target_text)
  -- Check if the target text is no longer present
  if target_line > #current then
    return true
  end
  return not string.find(current[target_line], target_text, 1, true)
end

--- Check if text was changed
---@param original_line string
---@param current_line string
---@param old_text string
---@param new_text string
---@return boolean
function M.text_changed(original_line, current_line, old_text, new_text)
  -- Original should contain old text
  if not string.find(original_line, old_text, 1, true) then
    return false
  end
  -- Current should contain new text
  if not string.find(current_line, new_text, 1, true) then
    return false
  end
  -- Current should not contain old text
  return not string.find(current_line, old_text, 1, true)
end

--- Check if character at position was deleted
---@param original string[]
---@param current string[]
---@param pos table { row, col }
---@return boolean
function M.char_deleted(original, current, pos)
  local orig_line = original[pos.row]
  local curr_line = current[pos.row]

  if not orig_line or not curr_line then
    return false
  end

  -- Check if the character at pos.col is gone
  local orig_char = orig_line:sub(pos.col + 1, pos.col + 1)
  local expected = orig_line:sub(1, pos.col) .. orig_line:sub(pos.col + 2)

  return curr_line == expected
end

--- Check if word was deleted
---@param original string
---@param current string
---@param word string
---@return boolean
function M.word_deleted(original, current, word)
  -- Word should be in original
  if not string.find(original, word, 1, true) then
    return false
  end
  -- Word should not be in current
  return not string.find(current, word, 1, true)
end

--- Check if inside text object was deleted
--- e.g., for `di"` on `foo "bar" baz` should result in `foo "" baz`
---@param original string
---@param current string
---@param left_delim string
---@param right_delim string
---@return boolean
function M.inner_object_deleted(original, current, left_delim, right_delim)
  -- Find delimiters in original
  local left_pos = string.find(original, left_delim, 1, true)
  local right_pos = string.find(original, right_delim, left_pos + 1, true)

  if not left_pos or not right_pos then
    return false
  end

  -- Expected result: delimiters remain but content between them is gone
  local expected = original:sub(1, left_pos) .. original:sub(right_pos)
  return current == expected
end

--- Check if around text object was deleted
--- e.g., for `da"` on `foo "bar" baz` should result in `foo  baz`
---@param original string
---@param current string
---@param left_delim string
---@param right_delim string
---@return boolean
function M.around_object_deleted(original, current, left_delim, right_delim)
  -- Find delimiters in original
  local left_pos = string.find(original, left_delim, 1, true)
  local right_pos = string.find(original, right_delim, left_pos + 1, true)

  if not left_pos or not right_pos then
    return false
  end

  -- Expected result: delimiters and content are gone
  local expected = original:sub(1, left_pos - 1) .. original:sub(right_pos + 1)
  return current == expected
end

--- Count occurrences of pattern in text
---@param text string
---@param pattern string
---@return number
function M.count_occurrences(text, pattern)
  local count = 0
  local pos = 1
  while true do
    local found = string.find(text, pattern, pos, true)
    if not found then
      break
    end
    count = count + 1
    pos = found + 1
  end
  return count
end

--- Get word at cursor position
---@param line string
---@param col number 0-indexed
---@return string|nil
function M.get_word_at(line, col)
  -- Find word boundaries
  local start_pos = col + 1
  local end_pos = col + 1

  -- Go back to find start of word
  while start_pos > 1 do
    local char = line:sub(start_pos - 1, start_pos - 1)
    if not char:match("%w") then
      break
    end
    start_pos = start_pos - 1
  end

  -- Go forward to find end of word
  while end_pos <= #line do
    local char = line:sub(end_pos, end_pos)
    if not char:match("%w") then
      break
    end
    end_pos = end_pos + 1
  end

  if start_pos >= end_pos then
    return nil
  end

  return line:sub(start_pos, end_pos - 1)
end

return M
