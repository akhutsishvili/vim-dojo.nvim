-- vim-dojo/games/visual/selection.lua
-- Visual selection drill - select text using v/V

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")

local M = {}

--- Create visual selection game instance
---@return table Game instance
function M.new()
  local game = base.new_visual_game({
    name = "visual.selection",
    display_name = "Selection Challenge",
    description = "Select and delete text using visual mode",
    category = "visual",
    skills = { "visual_mode", "selection" },
    commands_taught = { "v", "V", "d", "y" },
  })

  function game:generate_round(round_num)
    -- Generate lines (but we'll regenerate target line with unique words)
    local lines = generator.random_lines(5, 30, 50)

    -- Pick a line to be the target
    local target_line = math.random(2, 4)

    -- Generate a line with unique words to avoid duplicate word issues
    local all_words = {}
    for _, category in ipairs({ "common", "programming", "identifiers" }) do
      for _, word in ipairs(generator.words[category]) do
        table.insert(all_words, word)
      end
    end

    -- Shuffle and pick unique words
    local unique_words = {}
    local used = {}
    local word_count = math.random(6, 10)

    while #unique_words < word_count and #unique_words < #all_words do
      local word = all_words[math.random(#all_words)]
      if not used[word] then
        used[word] = true
        table.insert(unique_words, word)
      end
    end

    local line = table.concat(unique_words, " ")
    lines[target_line] = line
    local words = unique_words

    local target_word_idx = math.random(2, math.max(2, #words - 1))
    local target_word = words[target_word_idx]

    -- Find position of target word
    local col = 0
    for i = 1, target_word_idx - 1 do
      col = col + #words[i] + 1
    end

    -- Calculate expected result (word deleted)
    local expected_line = line:sub(1, col) .. line:sub(col + #target_word + 2)
    expected_line = expected_line:gsub("  ", " ") -- Clean double spaces
    local expected_lines = vim.deepcopy(lines)
    expected_lines[target_line] = expected_line

    return {
      content = lines,
      target = nil,
      target_word = target_word,
      target_line = target_line,
      start_pos = { row = target_line, col = col },
      instructions = "Select '" .. target_word .. "' with 'viw' then delete with 'd'",
      original_lines = vim.deepcopy(lines),
      expected = expected_lines,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check if target word was deleted
    local line = buffer_lines[round_data.target_line]
    if not line then
      return false, nil
    end

    if not string.find(line, round_data.target_word, 1, true) then
      return true, "Word deleted!"
    end

    return false, nil
  end

  function game:get_hint(round_data)
    return "Move to '" .. round_data.target_word .. "', press 'viw' to select it, then 'd' to delete"
  end

  return game
end

return M
