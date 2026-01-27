-- vim-dojo/games/advanced/macros.lua
-- Macro Machine drill - repetitive editing tasks best solved with macros

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create macro game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "advanced.macros",
    display_name = "Macro Machine",
    description = "Repetitive edits best solved with macros (qa...q, @a, @@, 5@a)",
    category = "advanced",
    skills = { "macros", "recording", "replaying" },
    commands_taught = { "qa", "q", "@a", "@@", "{count}@a" },
  })

  -- Template types for macro challenges
  local templates = {
    -- CSV to property: "name,John" -> 'name: "John"'
    {
      type = "csv_to_property",
      generate = function(count)
        local keys = { "name", "age", "city", "email", "role", "status", "level", "score" }
        local values = { "John", "42", "London", "a@b.co", "admin", "active", "expert", "99" }
        local input = {}
        local expected = {}
        for i = 1, count do
          local idx = ((i - 1) % #keys) + 1
          input[i] = keys[idx] .. "," .. values[idx]
          expected[i] = keys[idx] .. ': "' .. values[idx] .. '"'
        end
        return input, expected
      end,
      instruction = "Convert CSV to properties -> record: qa f,r: la\"<Esc>A\"<Esc>j0 q then replay",
      hint = "Record: qa f,r: la\"<Esc>A\"<Esc>j0 q -- then replay with @a or {count}@a",
    },
    -- Add quotes: "apple" -> '"apple",'
    {
      type = "add_quotes",
      generate = function(count)
        local words = { "apple", "banana", "cherry", "date", "elderberry", "fig", "grape", "hazelnut" }
        local input = {}
        local expected = {}
        for i = 1, count do
          local idx = ((i - 1) % #words) + 1
          input[i] = words[idx]
          expected[i] = '"' .. words[idx] .. '",'
        end
        return input, expected
      end,
      instruction = 'Wrap each line in quotes and add comma -> record: qa I"<Esc>A",<Esc>j0 q then replay',
      hint = 'Record: qa I"<Esc>A",<Esc>j0 q -- then replay with @a or {count}@a',
    },
    -- Swap columns: "a | b" -> "b | a"
    {
      type = "swap_columns",
      generate = function(count)
        local left_words = { "foo", "bar", "baz", "qux", "alpha", "beta", "gamma", "delta" }
        local right_words = { "one", "two", "three", "four", "five", "six", "seven", "eight" }
        local input = {}
        local expected = {}
        for i = 1, count do
          local idx = ((i - 1) % #left_words) + 1
          input[i] = left_words[idx] .. " | " .. right_words[idx]
          expected[i] = right_words[idx] .. " | " .. left_words[idx]
        end
        return input, expected
      end,
      instruction = "Swap columns around '|' -> record macro to swap left/right, then replay",
      hint = "One approach: qa 0dwf|lelpb0j q -- then replay with @a or {count}@a",
    },
    -- Prefix+suffix: "item" -> "<li>item</li>"
    {
      type = "html_wrap",
      generate = function(count)
        local items = { "Home", "About", "Contact", "Blog", "Help", "Login", "Settings", "Profile" }
        local input = {}
        local expected = {}
        for i = 1, count do
          local idx = ((i - 1) % #items) + 1
          input[i] = items[idx]
          expected[i] = "<li>" .. items[idx] .. "</li>"
        end
        return input, expected
      end,
      instruction = "Wrap each line in <li>...</li> tags -> record: qa I<li><Esc>A</li><Esc>j0 q then replay",
      hint = "Record: qa I<li><Esc>A</li><Esc>j0 q -- then replay with @a or {count}@a",
    },
  }

  --- Get line count based on difficulty
  ---@param round_num number
  ---@return number
  local function get_line_count(round_num)
    if round_num <= 2 then
      return 3
    elseif round_num <= 4 then
      return 4
    elseif round_num <= 6 then
      return 5
    elseif round_num <= 8 then
      return 6
    else
      return math.min(8, 5 + math.floor(round_num / 3))
    end
  end

  function game:generate_round(round_num)
    local line_count = get_line_count(round_num)

    -- Pick a template
    local template = templates[math.random(#templates)]

    -- For early rounds, prefer simpler templates (add_quotes, html_wrap)
    if round_num <= 2 then
      template = templates[math.random(2) == 1 and 2 or 4] -- add_quotes or html_wrap
    end

    local input_lines, expected_lines = template.generate(line_count)

    return {
      content = input_lines,
      target = nil,
      start_pos = { row = 1, col = 0 },
      instructions = template.instruction,
      template_type = template.type,
      expected_lines = expected_lines,
      original_lines = vim.deepcopy(input_lines),
      line_count = line_count,
      hint_text = template.hint,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    local expected = round_data.expected_lines
    local count = round_data.line_count

    -- Check each line matches the expected output
    for i = 1, count do
      local actual = buffer_lines[i]
      if not actual or actual ~= expected[i] then
        return false, nil
      end
    end

    return true, "All lines transformed!"
  end

  function game:get_hint(round_data)
    return round_data.hint_text
  end

  return game
end

return M
