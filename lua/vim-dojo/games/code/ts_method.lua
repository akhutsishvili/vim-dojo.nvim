-- vim-dojo/games/code/ts_method.lua
-- TypeScript method navigation drill

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create TypeScript method navigation game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "code.ts_method",
    display_name = "TypeScript Method Jump",
    description = "Navigate between TypeScript methods",
    category = "code",
    skills = { "code_navigation", "method_jumping" },
    commands_taught = { "]m", "[m", "]]", "[[" },
  })

  function game:generate_round(round_num)
    local code = generator.generate_typescript_code()

    -- Pick a target method (not the first one for variety)
    local target_idx = math.random(2, #code.methods)
    local target_method = code.methods[target_idx]

    -- Start at a different method
    local start_idx = 1
    if target_idx == 1 then
      start_idx = 2
    end
    local start_method = code.methods[start_idx]

    -- Determine direction
    local direction = target_idx > start_idx and "forward" or "backward"
    local key = direction == "forward" and "]m" or "[m"
    local jumps = math.abs(target_idx - start_idx)

    -- Add marker to target method line
    local lines = vim.deepcopy(code.lines)
    lines[target_method.row] = ">>> " .. lines[target_method.row]

    -- Extract method name for instruction
    local method_name = target_method.signature:match("([%w_]+)%s*%(") or
                        target_method.signature:match("([%w_]+)%s*=") or
                        "target"

    return {
      content = lines,
      target = { row = target_method.row, col = 4 },  -- After ">>> "
      target_method = target_method,
      start_pos = { row = start_method.row, col = 0 },
      instructions = string.format("Go to '%s' -> press '%s' %dx", method_name, key, jumps),
      direction = direction,
      jumps_needed = jumps,
      filetype = "typescript",  -- Enable ]m/[m motions
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check if on target method line
    if cursor_pos[1] == round_data.target.row then
      return true, "Found the method!"
    end
    return false, nil
  end

  function game:get_hint(round_data)
    if round_data.direction == "forward" then
      return "Use ']m' to jump to the '{' of the next method"
    else
      return "Use '[m' to jump to the '{' of the previous method"
    end
  end

  return game
end

return M
