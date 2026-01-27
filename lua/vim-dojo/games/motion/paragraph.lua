-- vim-dojo/games/motion/paragraph.lua
-- Paragraph motion drill - navigate code blocks using { and }

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create paragraph motion game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "motion.paragraph",
    display_name = "Block Hopper",
    description = "Navigate between code blocks using { and }",
    category = "motion",
    skills = { "paragraph_navigation", "block_movement" },
    commands_taught = { "{", "}" },
  })

  -- Code block templates (each returns 3-4 lines)
  local block_templates = {
    function()
      return {
        "function " .. generator.random_word("identifiers") .. "() {",
        "  const " .. generator.random_word("identifiers") .. " = " .. math.random(1, 100),
        "  return " .. generator.random_word("identifiers"),
        "}",
      }
    end,
    function()
      return {
        "if (" .. generator.random_word("identifiers") .. " > 0) {",
        "  " .. generator.random_word("identifiers") .. ".process()",
        "  " .. generator.random_word("identifiers") .. " += 1",
        "}",
      }
    end,
    function()
      return {
        "for (let i = 0; i < " .. generator.random_word("identifiers") .. ".length; i++) {",
        "  const item = " .. generator.random_word("identifiers") .. "[i]",
        "  handle(item)",
        "}",
      }
    end,
    function()
      return {
        "class " .. generator.random_word("identifiers") .. " {",
        "  constructor() {",
        "    this.value = null",
        "  }",
        "}",
      }
    end,
    function()
      return {
        "try {",
        "  " .. generator.random_word("identifiers") .. " = await fetch(url)",
        "  process(" .. generator.random_word("identifiers") .. ")",
        "}",
      }
    end,
    function()
      return {
        "const " .. generator.random_word("identifiers") .. " = {",
        '  name: "' .. generator.random_word("common") .. '",',
        "  value: " .. math.random(1, 999),
        "}",
      }
    end,
    function()
      return {
        "export default {",
        "  " .. generator.random_word("identifiers") .. ": true,",
        "  " .. generator.random_word("identifiers") .. ': "' .. generator.random_word("common") .. '",',
        "}",
      }
    end,
  }

  function game:generate_round(round_num)
    -- Number of blocks based on difficulty
    local num_blocks
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      num_blocks = 5
    elseif self.difficulty == "novice" or self.difficulty == "competent" then
      num_blocks = 6
    else
      num_blocks = 7
    end

    -- Generate blocks separated by blank lines
    local lines = {}
    local block_starts = {} -- row index where each block starts

    for b = 1, num_blocks do
      -- Add blank line separator (except before first block)
      if b > 1 then
        table.insert(lines, "")
      end

      local block_start = #lines + 1
      table.insert(block_starts, block_start)

      local tmpl = block_templates[math.random(#block_templates)]
      local block_lines = tmpl()
      for _, line in ipairs(block_lines) do
        table.insert(lines, line)
      end
    end

    -- Pick target block and a line within it
    local start_block, target_block
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      -- Adjacent blocks
      start_block = math.random(1, num_blocks - 1)
      target_block = start_block + 1
    else
      -- Blocks at least 2 apart
      start_block = math.random(1, num_blocks)
      repeat
        target_block = math.random(1, num_blocks)
      until math.abs(target_block - start_block) >= 2
    end

    -- Pick target row: first line of target block
    local target_row = block_starts[target_block]

    -- Mark target line with >>>
    lines[target_row] = ">>> " .. lines[target_row]

    -- Start on first line of start block
    local start_row = block_starts[start_block]
    local start_col = 0

    -- Direction for instructions
    local direction = target_block > start_block and "down" or "up"
    local key = target_block > start_block and "}" or "{"
    local block_dist = math.abs(target_block - start_block)

    return {
      content = lines,
      target = { row = target_row, col = 0 },
      target_row = target_row,
      target_block = target_block,
      start_block = start_block,
      start_pos = { row = start_row, col = start_col },
      direction = direction,
      key = key,
      block_distance = block_dist,
      instructions = "Jump " .. direction .. " to the >>> marked block using '" .. key .. "'",
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Find the >>> marked line dynamically (its index can shift if the HUD
    -- re-renders, e.g. when a hint is shown mid-round)
    for i, l in ipairs(buffer_lines) do
      if l:sub(1, 4) == ">>> " then
        -- Accept cursor on the >>> line itself
        if cursor_pos[1] == i then
          return true, "Block reached!"
        end
        -- Accept cursor on the blank line immediately before the >>> line
        -- (where } actually lands — Vim paragraph motions jump to blank lines)
        if i > 1 and buffer_lines[i - 1] == "" and cursor_pos[1] == i - 1 then
          return true, "Block reached!"
        end
        break
      end
    end
    return false, nil
  end

  function game:get_hint(round_data)
    local count = round_data.block_distance
    if count == 1 then
      return "Press '" .. round_data.key .. "' to jump to the next paragraph boundary"
    else
      return "Press '" .. round_data.key .. "' " .. count .. " times (or '" .. count .. round_data.key .. "') to reach the >>> block"
    end
  end

  return game
end

return M
