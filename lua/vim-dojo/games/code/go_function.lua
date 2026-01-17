-- vim-dojo/games/code/go_function.lua
-- Go function navigation drill

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create Go function navigation game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "code.go_function",
    display_name = "Go Function Jump",
    description = "Navigate between Go functions using ]f/[f",
    category = "code",
    skills = { "code_navigation", "function_jumping" },
    commands_taught = { "]f", "[f", "]]", "[[" },
  })

  function game:generate_round(round_num)
    local code = generator.generate_go_code()

    -- Pick a target function (not the first one)
    local target_idx = math.random(2, #code.functions)
    local target_func = code.functions[target_idx]

    -- Start at a different function
    local start_idx = 1
    if target_idx == 1 then
      start_idx = 2
    end
    local start_func = code.functions[start_idx]

    -- Determine direction
    local direction = target_idx > start_idx and "forward" or "backward"
    local key = direction == "forward" and "]f" or "[f"
    local jumps = math.abs(target_idx - start_idx)

    -- Add marker to target function line
    local lines = vim.deepcopy(code.lines)
    lines[target_func.row] = ">>> " .. lines[target_func.row]

    -- Extract function name for instruction
    local func_name = target_func.signature:match("func%s+([%w_]+)") or
                      target_func.signature:match("func%s+%([^)]+%)%s+([%w_]+)") or
                      "target"

    return {
      content = lines,
      target = { row = target_func.row, col = 4 },  -- After ">>> "
      target_func = target_func,
      start_pos = { row = start_func.row, col = 0 },
      instructions = string.format("Go to '%s' -> press '%s' %dx", func_name, key, jumps),
      direction = direction,
      jumps_needed = jumps,
      filetype = "go",  -- Enable ]f/[f motions
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check if on target function line (anywhere on the line counts)
    if cursor_pos[1] == round_data.target.row then
      return true, "Found the function!"
    end

    return false, nil
  end

  function game:get_hint(round_data)
    if round_data.direction == "forward" then
      return "Use ']f' to jump to the next function definition"
    else
      return "Use '[f' to jump to the previous function definition"
    end
  end

  return game
end

return M
