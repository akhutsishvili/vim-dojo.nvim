-- vim-dojo/games/motion/document.lua
-- Document navigation drill - navigate using gg/G/H/M/L and line numbers

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create document navigation game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "motion.document",
    display_name = "Document Jump",
    description = "Navigate through documents using gg/G/H/M/L and line numbers",
    category = "motion",
    skills = { "document_navigation", "screen_movement" },
    commands_taught = { "gg", "G", "H", "M", "L", "{count}G", "{count}gg" },
  })

  -- Target types with commands
  local targets = {
    { type = "first", key = "gg", desc = "first line" },
    { type = "last", key = "G", desc = "last line" },
    { type = "line_num", key = "{n}G", desc = "line %d" },
    { type = "line_gg", key = "{n}gg", desc = "line %d" },
  }

  function game:generate_round(round_num)
    -- Generate a document with numbered lines (20 lines for better screen nav)
    local lines = {}
    local total_lines = 20

    for i = 1, total_lines do
      local content = generator.random_sentence(math.random(4, 8))
      lines[i] = string.format("[%2d] %s", i, content)
    end

    -- Pick target type (weighted toward numbered jumps for practice)
    local target_type
    if round_num <= 3 then
      -- Early rounds: basic gg/G
      target_type = targets[math.random(1, 2)]
    else
      -- Later rounds: include numbered jumps
      target_type = targets[math.random(1, #targets)]
    end

    local target_line
    local key = target_type.key
    local desc = target_type.desc

    if target_type.type == "first" then
      target_line = 1
    elseif target_type.type == "last" then
      target_line = total_lines
    elseif target_type.type == "line_num" or target_type.type == "line_gg" then
      -- Pick a random line (not first or last for variety)
      target_line = math.random(3, total_lines - 2)
      if target_type.type == "line_num" then
        key = string.format("%dG", target_line)
      else
        key = string.format("%dgg", target_line)
      end
      desc = string.format("line %d", target_line)
    end

    -- Mark target line
    lines[target_line] = ">>> " .. lines[target_line]:sub(5) -- Replace [nn] with >>>

    -- Start position (somewhere in the middle, away from target)
    local start_line
    if target_line <= 5 then
      start_line = math.random(10, 15)
    elseif target_line >= total_lines - 5 then
      start_line = math.random(5, 10)
    else
      -- Start far from target
      if math.random() > 0.5 then
        start_line = math.random(1, math.max(1, target_line - 5))
      else
        start_line = math.random(math.min(total_lines, target_line + 5), total_lines)
      end
    end

    return {
      content = lines,
      target = { row = target_line, col = 0 },
      target_type = target_type,
      target_line = target_line,
      start_pos = { row = start_line, col = 0 },
      instructions = string.format("Go to %s -> press '%s'", desc, key),
      key = key,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Win if on the target line (any column)
    if cursor_pos[1] == round_data.target.row then
      return true, "Document navigation mastered!"
    end
    return false, nil
  end

  function game:get_hint(round_data)
    local hints = {
      first = "'gg' jumps to the first line of the file",
      last = "'G' jumps to the last line of the file",
      line_num = string.format("'{n}G' jumps to line n (try '%dG')", round_data.target_line),
      line_gg = string.format("'{n}gg' also jumps to line n (try '%dgg')", round_data.target_line),
    }
    return hints[round_data.target_type.type] or "Use gg, G, or {n}G to navigate"
  end

  return game
end

return M
