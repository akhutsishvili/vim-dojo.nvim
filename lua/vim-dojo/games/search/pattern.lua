-- vim-dojo/games/search/pattern.lua
-- Pattern search drill - navigate using /pattern, ?pattern, n, N

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create pattern search game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "search.pattern",
    display_name = "Search & Destroy",
    description = "Find words using /pattern, ?pattern, n, N",
    category = "search",
    skills = { "pattern_search", "search_navigation" },
    commands_taught = { "/", "?", "n", "N" },
  })

  -- Code-like line templates for realistic content
  local code_templates = {
    function(w) return "const " .. w .. " = require('" .. generator.random_word("identifiers") .. "')" end,
    function(w) return "let " .. generator.random_word("identifiers") .. " = " .. w .. ".get()" end,
    function(w) return "if (" .. w .. " !== null) {" end,
    function(w) return "  return " .. w .. ".toString()" end,
    function(w) return "function process(" .. w .. ") {" end,
    function(w) return "  console.log(" .. w .. ")" end,
    function(w) return "  " .. w .. ".update(data)" end,
    function(w) return "export default " .. w end,
    function(w) return "  const result = " .. w .. ".parse(input)" end,
    function(w) return "  " .. w .. " = await fetch(url)" end,
  }

  -- Filler line templates (no target word)
  local filler_templates = {
    function() return "  " .. generator.random_sentence(math.random(4, 7), "programming") end,
    function() return "const " .. generator.random_word("identifiers") .. " = " .. math.random(1, 100) end,
    function() return "// " .. generator.random_sentence(math.random(3, 6), "common") end,
    function() return "  let " .. generator.random_word("identifiers") .. " = []" end,
    function() return "  for (let i = 0; i < n; i++) {" end,
    function() return "  }" end,
    function() return "" end,
    function() return "import { " .. generator.random_word("identifiers") .. " } from './lib'" end,
  }

  function game:generate_round(round_num)
    local target_word = generator.random_word("identifiers")
    local total_lines = 15

    -- Determine how many occurrences based on difficulty
    local num_occurrences
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      num_occurrences = 2
    elseif self.difficulty == "novice" or self.difficulty == "competent" then
      num_occurrences = 3
    else
      num_occurrences = math.random(4, 5)
    end

    -- Pick which lines will contain the target word
    local target_lines = {}
    while #target_lines < num_occurrences do
      local line_num = math.random(1, total_lines)
      local already_used = false
      for _, existing in ipairs(target_lines) do
        if existing == line_num then
          already_used = true
          break
        end
      end
      if not already_used then
        table.insert(target_lines, line_num)
      end
    end
    table.sort(target_lines)

    -- Pick which occurrence the player must navigate to
    local target_occurrence_idx = math.random(1, num_occurrences)
    local target_row = target_lines[target_occurrence_idx]

    -- Build lines
    local lines = {}
    local target_line_set = {}
    for _, ln in ipairs(target_lines) do
      target_line_set[ln] = true
    end

    for i = 1, total_lines do
      if target_line_set[i] then
        -- Line with target word
        local tmpl = code_templates[math.random(#code_templates)]
        lines[i] = tmpl(target_word)
      else
        -- Filler line (ensure it does not accidentally contain target word)
        local filler
        repeat
          local tmpl = filler_templates[math.random(#filler_templates)]
          filler = tmpl()
        until not filler:find(target_word, 1, true)
        lines[i] = filler
      end
    end

    -- Mark the target line with >>> at the start
    lines[target_row] = ">>> " .. lines[target_row]

    -- Find target column (position of target_word on the marked line)
    local target_col = lines[target_row]:find(target_word, 1, true)
    target_col = target_col and (target_col - 1) or 0

    -- Start cursor far from target
    local start_row
    if target_row <= math.floor(total_lines / 2) then
      start_row = math.random(math.min(total_lines, target_row + 4), total_lines)
    else
      start_row = math.random(1, math.max(1, target_row - 4))
    end

    -- Build occurrence description
    local ordinals = { "1st", "2nd", "3rd", "4th", "5th" }
    local occurrence_desc = ordinals[target_occurrence_idx] or (target_occurrence_idx .. "th")

    return {
      content = lines,
      target = { row = target_row, col = target_col },
      target_word = target_word,
      target_row = target_row,
      num_occurrences = num_occurrences,
      occurrence_index = target_occurrence_idx,
      start_pos = { row = start_row, col = 0 },
      instructions = "Search for '" .. target_word .. "' -> navigate to the >>> marked line (" .. occurrence_desc .. " occurrence)",
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Find the >>> marked line dynamically (its index can shift if the HUD
    -- re-renders, e.g. when a hint is shown mid-round)
    local marked_row = nil
    for i, l in ipairs(buffer_lines) do
      if l:sub(1, 4) == ">>> " then
        marked_row = i
        break
      end
    end
    if not marked_row then
      return false, nil
    end

    -- Check if cursor is on the marked row
    if cursor_pos[1] ~= marked_row then
      return false, nil
    end

    -- Check if cursor is on the target word
    local line = buffer_lines[marked_row]
    local col_1indexed = cursor_pos[2] + 1
    local word_start = line:find(round_data.target_word, 1, true)
    if word_start then
      local word_end = word_start + #round_data.target_word - 1
      if col_1indexed >= word_start and col_1indexed <= word_end then
        return true, "Target found!"
      end
    end

    return false, nil
  end

  function game:get_hint(round_data)
    local hint = "Type '/" .. round_data.target_word .. "' then <Enter> to search"
    if round_data.occurrence_index > 1 then
      hint = hint .. ", then press 'n' " .. (round_data.occurrence_index - 1) .. " time(s) to reach the >>> line"
    end
    return hint
  end

  return game
end

return M
