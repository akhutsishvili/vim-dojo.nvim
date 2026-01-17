-- vim-dojo/games/visual/block.lua
-- Block visual mode drill - column editing with Ctrl-V

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")

local M = {}

--- Create block visual mode game instance
---@return table Game instance
function M.new()
  local game = base.new_visual_game({
    name = "visual.block",
    display_name = "Block Edit",
    description = "Column editing with block visual mode (Ctrl-V)",
    category = "visual",
    skills = { "visual_block", "column_editing" },
    commands_taught = { "<C-v>", "I", "A", "d", "c" },
  })

  -- Challenge types
  local challenges = {
    { type = "delete_column", desc = "delete the column" },
    { type = "delete_prefix", desc = "delete the prefix" },
  }

  function game:generate_round(round_num)
    local challenge = challenges[math.random(#challenges)]
    local lines = {}

    if challenge.type == "delete_column" then
      -- Generate lines with a deletable column marker
      local marker = "|X|"
      local num_lines = 5
      local fixed_width = 12  -- Fixed width for 'before' part to align markers

      for i = 1, num_lines do
        local before = generator.random_word()
        local after = generator.random_sentence(3)
        -- Pad 'before' to fixed width so |X| markers align vertically
        local padded_before = string.format("%-" .. fixed_width .. "s", before)
        lines[i] = string.format("  %s%s %s", padded_before, marker, after)
      end

      -- Find column position of marker (same for all lines due to fixed width)
      local col = 2 + fixed_width  -- "  " + padded_before

      return {
        content = lines,
        target = nil,
        marker = marker,
        start_pos = { row = 1, col = col },
        num_lines = num_lines,
        challenge_type = challenge.type,
        instructions = "Delete '|X|' column from all lines -> <C-v> then 'jjjj' to select, then 'd'",
        original_lines = vim.deepcopy(lines),
      }
    else -- delete_prefix
      -- Generate lines with a common prefix to delete
      local prefix = ">>> "
      local num_lines = 5

      for i = 1, num_lines do
        local content = generator.random_sentence(5)
        lines[i] = prefix .. content
      end

      return {
        content = lines,
        target = nil,
        marker = prefix,
        start_pos = { row = 1, col = 0 },
        num_lines = num_lines,
        challenge_type = challenge.type,
        instructions = "Delete '>>> ' prefix from all lines -> <C-v> then 'jjjjl' to select, then 'd'",
        original_lines = vim.deepcopy(lines),
      }
    end
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check if marker/prefix has been removed from all lines
    local marker = round_data.marker

    for i = 1, round_data.num_lines do
      local line = buffer_lines[i]
      if line and string.find(line, marker, 1, true) then
        return false, nil
      end
    end

    return true, "Block edit complete!"
  end

  function game:get_hint(round_data)
    if round_data.challenge_type == "delete_column" then
      return "<C-v> enters block visual mode. Move down with j, then press 'd' to delete the block"
    else
      return "<C-v> for block visual, extend with j and l, then 'd' to delete"
    end
  end

  return game
end

return M
