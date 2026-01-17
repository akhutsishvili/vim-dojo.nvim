-- vim-dojo/games/motion/word.lua
-- Word motion drill - navigate using w/b/e/W/B/E

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create word motion game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "motion.word",
    display_name = "Word Sprint",
    description = "Navigate to target word using w/b/e motions",
    category = "motion",
    skills = { "word_navigation", "text_movement" },
    commands_taught = { "w", "b", "e", "W", "B", "E" },
  })

  function game:generate_round(round_num)
    -- Generate text with a target word
    local target_word = generator.random_word("programming")
    local text = generator.generate_text_with_target(7, target_word)

    -- Wrap target word with ** markers for visibility
    local target_line = text.lines[text.target_pos.row]
    local marked_word = "**" .. target_word .. "**"
    text.lines[text.target_pos.row] = target_line:gsub(target_word, marked_word, 1)

    -- Adjust target column to account for leading **
    local new_col = text.target_pos.col + 2

    -- Start at random position on a different line
    local start_row
    repeat
      start_row = math.random(1, #text.lines)
    until start_row ~= text.target_pos.row

    local start_line = text.lines[start_row]
    local start_col = math.random(0, math.max(0, #start_line - 1))

    return {
      content = text.lines,
      target = { row = text.target_pos.row, col = new_col },
      target_word = target_word,
      start_pos = { row = start_row, col = start_col },
      instructions = "Navigate to **" .. target_word .. "** using j/k and w",
      expected = nil,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check if cursor is on the target word
    local line = buffer_lines[cursor_pos[1]]
    if not line then
      return false, nil
    end

    -- Check if cursor is within the **word** marker area
    local marked = "**" .. round_data.target_word .. "**"
    local mark_start = line:find(marked, 1, true)
    if mark_start then
      local mark_end = mark_start + #marked - 1
      local col = cursor_pos[2] + 1 -- convert to 1-indexed
      if col >= mark_start and col <= mark_end then
        return true, "Found it!"
      end
    end

    -- Also accept being at the exact target position
    if validator.cursor_at(cursor_pos, round_data.target) then
      return true, "Target reached!"
    end

    return false, nil
  end

  function game:get_hint(round_data)
    local target = round_data.target
    local start = round_data.start_pos

    if target.row > start.row then
      return "Use j to go down, then w to move forward through words"
    elseif target.row < start.row then
      return "Use k to go up, then w to move forward"
    else
      return "Use w to jump forward word by word, b to go back"
    end
  end

  return game
end

return M
