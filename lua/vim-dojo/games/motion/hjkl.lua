-- vim-dojo/games/motion/hjkl.lua
-- HJKL movement drill - navigate to target using only h/j/k/l

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create HJKL game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "motion.hjkl",
    display_name = "HJKL Drill",
    description = "Navigate to the target using h/j/k/l keys",
    category = "motion",
    skills = { "basic_movement", "cursor_control" },
    commands_taught = { "h", "j", "k", "l" },
  })

  -- Grid settings based on difficulty
  local grid_sizes = {
    tutorial = { width = 10, height = 5 },
    beginner = { width = 15, height = 7 },
    novice = { width = 20, height = 9 },
    competent = { width = 25, height = 11 },
    proficient = { width = 30, height = 13 },
    expert = { width = 35, height = 15 },
    master = { width = 40, height = 17 },
  }

  function game:generate_round(round_num)
    local size = grid_sizes[self.difficulty] or grid_sizes.beginner
    local grid = generator.generate_grid(size.width, size.height, ".", "X")

    -- Calculate start position (opposite corner from target for variety)
    local start_row, start_col
    if grid.target_pos.row <= size.height / 2 then
      start_row = math.random(math.floor(size.height * 0.6), size.height)
    else
      start_row = math.random(1, math.floor(size.height * 0.4))
    end

    if grid.target_pos.col <= size.width / 2 then
      start_col = math.random(math.floor(size.width * 0.6), size.width - 1)
    else
      start_col = math.random(0, math.floor(size.width * 0.4))
    end

    return {
      content = grid.lines,
      target = grid.target_pos,
      start_pos = { row = start_row, col = start_col },
      instructions = "Move to the X using only h/j/k/l",
      expected = nil, -- No buffer change expected, just cursor move
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    if validator.cursor_at(cursor_pos, round_data.target) then
      return true, "Target reached!"
    end
    return false, nil
  end

  function game:get_hint(round_data)
    local target = round_data.target
    local start = round_data.start_pos

    local hints = {}
    if target.row < start.row then
      table.insert(hints, "k to go up")
    elseif target.row > start.row then
      table.insert(hints, "j to go down")
    end

    if target.col < start.col then
      table.insert(hints, "h to go left")
    elseif target.col > start.col then
      table.insert(hints, "l to go right")
    end

    return table.concat(hints, ", ")
  end

  return game
end

return M
