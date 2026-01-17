-- vim-dojo/games/motion/document.lua
-- Document navigation drill - navigate using gg/G/H/M/L and line numbers

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")
local hud = require("vim-dojo.ui.hud")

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

    -- Get HUD offset to display buffer-relative line numbers
    -- This ensures displayed numbers match what users type for {n}G commands
    local hud_offset = hud.get_content_start()
    if hud_offset < 1 then
      hud_offset = 5 -- Default before first render
    end

    for i = 1, total_lines do
      local content = generator.random_sentence(math.random(4, 8))
      -- Display buffer line number so {n}G commands work as shown
      local buffer_line = i + hud_offset
      lines[i] = string.format("[%2d] %s", buffer_line, content)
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

    local target_line  -- Game-relative (1-20)
    local key = target_type.key
    local desc = target_type.desc

    if target_type.type == "first" then
      target_line = 1
      -- Use buffer line number for the command
      local buffer_target = 1 + hud_offset
      key = string.format("%dgg", buffer_target)
      desc = string.format("line %d (first)", buffer_target)
    elseif target_type.type == "last" then
      target_line = total_lines
      -- G works correctly - last buffer line is last game line
    elseif target_type.type == "line_num" or target_type.type == "line_gg" then
      -- Pick a random line (not first or last for variety)
      target_line = math.random(3, total_lines - 2)
      -- Use buffer line number for the command
      local buffer_target = target_line + hud_offset
      if target_type.type == "line_num" then
        key = string.format("%dG", buffer_target)
      else
        key = string.format("%dgg", buffer_target)
      end
      desc = string.format("line %d", buffer_target)
    end

    -- Mark target line (replace [nn] with >>>)
    -- Format is "[%2d] content" = 5 chars before content
    lines[target_line] = ">>> " .. lines[target_line]:sub(6)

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
      target = { row = target_line, col = 0 },  -- Game-relative for check_win
      target_type = target_type,
      target_line = target_line,
      buffer_line = target_line + hud_offset,  -- Buffer-relative for hints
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
    local buffer_line = round_data.buffer_line or round_data.target_line
    local hints = {
      first = string.format("'{n}gg' jumps to line n (try '%dgg')", buffer_line),
      last = "'G' jumps to the last line of the file",
      line_num = string.format("'{n}G' jumps to line n (try '%dG')", buffer_line),
      line_gg = string.format("'{n}gg' also jumps to line n (try '%dgg')", buffer_line),
    }
    return hints[round_data.target_type.type] or "Use gg, G, or {n}G to navigate"
  end

  return game
end

return M
