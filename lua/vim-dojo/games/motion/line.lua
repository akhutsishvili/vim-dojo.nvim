-- vim-dojo/games/motion/line.lua
-- Line motion drill - navigate using j/k + 0/^/$

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create line motion game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "motion.line",
    display_name = "Line Jump",
    description = "Navigate to line start/end using j/k and 0/^/$",
    category = "motion",
    skills = { "line_navigation", "vertical_movement" },
    commands_taught = { "j", "k", "0", "^", "$" },
  })

  -- Target types
  local targets = {
    { type = "start", key = "0", desc = "beginning" },
    { type = "first_char", key = "^", desc = "first character" },
    { type = "end", key = "$", desc = "end" },
  }

  function game:generate_round(round_num)
    -- Generate lines with varying indentation
    local lines = {}
    for i = 1, 9 do
      local indent = string.rep(" ", math.random(1, 4) * 2) -- Always some indent for ^
      local content = generator.random_sentence(math.random(4, 7))
      -- Line number at the end
      lines[i] = indent .. content .. string.format(" [%d]", i)
    end

    -- Pick target line and start line (must be different)
    local target_line = math.random(2, 8)
    local start_line
    repeat
      start_line = math.random(2, 8)
    until math.abs(start_line - target_line) >= 2 -- At least 2 lines apart

    local target_type = targets[math.random(#targets)]

    -- Calculate target column and adjust line if needed
    local line = lines[target_line]
    local target_col
    if target_type.type == "start" then
      target_col = 0
    elseif target_type.type == "first_char" then
      -- First non-blank character
      local indent_len = #(line:match("^%s*") or "")
      target_col = indent_len
    else -- end
      -- Replace line number suffix with X marker for $ target
      lines[target_line] = line:gsub(" %[%d%]$", "") .. "X"
      target_col = #lines[target_line] - 1
    end

    -- Start in middle of start line
    local start_col = math.floor(#lines[start_line] / 2)

    return {
      content = lines,
      target = { row = target_line, col = target_col },
      target_type = target_type,
      start_pos = { row = start_line, col = start_col },
      start_line = start_line,
      target_line_num = target_line,
      instructions = string.format("You are on line [%d], go to line [%d] %s -> press '%s'",
        start_line, target_line, target_type.desc, target_type.key),
      expected = nil,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    if validator.cursor_at(cursor_pos, round_data.target) then
      return true, "Perfect!"
    end
    return false, nil
  end

  function game:get_hint(round_data)
    local target = round_data.target
    local start = round_data.start_line
    local dir_key = target.row > start and "j" or "k"
    local count = math.abs(target.row - start)
    return string.format("%d%s to reach line %d, then %s",
      count, dir_key, round_data.target_line_num, round_data.target_type.key)
  end

  return game
end

return M
