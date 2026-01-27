-- vim-dojo/games/edit/dot_repeat.lua
-- Echo Chamber drill - practice the dot repeat command (.)

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create dot repeat game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "edit.dot_repeat",
    display_name = "Echo Chamber",
    description = "Fix repeated errors using dot repeat (.)",
    category = "edit",
    skills = { "dot_repeat", "change_word", "search_next" },
    commands_taught = { ".", "cw", "n", "/", "*" },
  })

  -- Wrong/correct word pairs with surrounding code templates
  local word_pairs = {
    {
      old_word = "var",
      new_word = "const",
      code_templates = {
        function(w) return w .. " name = 'Alice';" end,
        function(w) return w .. " count = 0;" end,
        function(w) return w .. " items = [];" end,
        function(w) return w .. " config = {};" end,
        function(w) return w .. " result = null;" end,
        function(w) return w .. " enabled = true;" end,
        function(w) return w .. " timeout = 3000;" end,
        function(w) return w .. " message = 'hello';" end,
      },
      filler = {
        "function processData(input) {",
        "  // Process the input data",
        "  return input.trim();",
        "}",
        "",
        "class DataService {",
        "  constructor() {",
        "    this.cache = new Map();",
        "  }",
        "}",
        "",
        "if (isValid) {",
        "  console.log('success');",
        "}",
      },
    },
    {
      old_word = "foo",
      new_word = "bar",
      code_templates = {
        function(w) return "const " .. w .. " = getData();" end,
        function(w) return "console.log(" .. w .. ");" end,
        function(w) return "return " .. w .. ";" end,
        function(w) return "if (" .. w .. " !== null) {" end,
        function(w) return "  process(" .. w .. ");" end,
        function(w) return "export default " .. w .. ";" end,
        function(w) return "const result = transform(" .. w .. ");" end,
        function(w) return "await " .. w .. ".save();" end,
      },
      filler = {
        "import { getData } from './utils';",
        "",
        "function main() {",
        "  // Main entry point",
        "  const config = loadConfig();",
        "}",
        "",
        "class Handler {",
        "  handle(request) {",
        "    return request.body;",
        "  }",
        "}",
      },
    },
    {
      old_word = "let",
      new_word = "const",
      code_templates = {
        function(w) return w .. " value = 42;" end,
        function(w) return w .. " data = fetchData();" end,
        function(w) return w .. " user = getUser();" end,
        function(w) return w .. " options = {};" end,
        function(w) return w .. " list = [];" end,
        function(w) return w .. " flag = false;" end,
        function(w) return w .. " path = '/api';" end,
        function(w) return w .. " port = 8080;" end,
      },
      filler = {
        "import express from 'express';",
        "",
        "function setup() {",
        "  // Initialize application",
        "  return true;",
        "}",
        "",
        "const app = express();",
        "",
        "app.listen(3000, () => {",
        "  console.log('running');",
        "});",
      },
    },
    {
      old_word = "null",
      new_word = "undefined",
      code_templates = {
        function(w) return "let result = " .. w .. ";" end,
        function(w) return "if (value === " .. w .. ") {" end,
        function(w) return "return " .. w .. ";" end,
        function(w) return "const fallback = " .. w .. ";" end,
        function(w) return "this.state = " .. w .. ";" end,
        function(w) return "  default: return " .. w .. ";" end,
        function(w) return "const empty = " .. w .. ";" end,
        function(w) return "if (x !== " .. w .. ") process(x);" end,
      },
      filler = {
        "function validate(input) {",
        "  if (!input) {",
        "    throw new Error('invalid');",
        "  }",
        "}",
        "",
        "class Store {",
        "  get(key) {",
        "    return this.data[key];",
        "  }",
        "}",
      },
    },
    {
      old_word = "==",
      new_word = "===",
      code_templates = {
        function(w) return "if (x " .. w .. " 0) {" end,
        function(w) return "if (name " .. w .. " 'admin') {" end,
        function(w) return "while (count " .. w .. " max) {" end,
        function(w) return "return value " .. w .. " expected;" end,
        function(w) return "const match = a " .. w .. " b;" end,
        function(w) return "if (status " .. w .. " 200) {" end,
        function(w) return "  assert(result " .. w .. " true);" end,
        function(w) return "if (type " .. w .. " 'string') {" end,
      },
      filler = {
        "function check(input) {",
        "  // Validate input type",
        "  return typeof input;",
        "}",
        "",
        "const handler = (req, res) => {",
        "  res.send('ok');",
        "};",
        "",
        "module.exports = { check };",
      },
    },
  }

  -- Difficulty determines occurrence count
  local difficulty_counts = {
    tutorial = { min = 3, max = 3 },
    beginner = { min = 3, max = 4 },
    intermediate = { min = 4, max = 5 },
    advanced = { min = 5, max = 6 },
    expert = { min = 6, max = 8 },
  }

  function game:generate_round(round_num)
    -- Pick a word pair
    local pair = word_pairs[math.random(#word_pairs)]
    local old_word = pair.old_word
    local new_word = pair.new_word

    -- Determine occurrence count
    local counts = difficulty_counts[self.difficulty] or difficulty_counts.intermediate
    local occurrence_count = math.random(counts.min, counts.max)

    -- Pick random code templates for the wrong lines
    local available_templates = vim.deepcopy(pair.code_templates)
    -- Shuffle templates
    for i = #available_templates, 2, -1 do
      local j = math.random(1, i)
      available_templates[i], available_templates[j] = available_templates[j], available_templates[i]
    end

    -- Build wrong lines (using old_word)
    local wrong_lines = {}
    for i = 1, occurrence_count do
      local template = available_templates[((i - 1) % #available_templates) + 1]
      table.insert(wrong_lines, template(old_word))
    end

    -- Build expected lines (using new_word)
    local correct_lines = {}
    for i = 1, occurrence_count do
      local template = available_templates[((i - 1) % #available_templates) + 1]
      table.insert(correct_lines, template(new_word))
    end

    -- Pick filler lines to intersperse
    local filler = vim.deepcopy(pair.filler)
    -- Filter filler to avoid lines containing old_word
    local safe_filler = {}
    for _, line in ipairs(filler) do
      if not string.find(line, old_word, 1, true) then
        table.insert(safe_filler, line)
      end
    end

    -- Build final content by interspersing wrong lines among filler
    local content = {}
    local target_lines = {} -- 1-indexed line numbers where wrong word appears
    local expected_content = {}

    -- Strategy: place filler lines first, then insert wrong lines at distributed positions
    local total_lines = occurrence_count + math.min(#safe_filler, 8)
    local filler_idx = 1

    -- Distribute wrong lines evenly
    local positions = {}
    local spacing = math.floor(total_lines / (occurrence_count + 1))
    for i = 1, occurrence_count do
      local pos = i * spacing
      if pos < 1 then pos = 1 end
      if pos > total_lines then pos = total_lines end
      positions[pos] = i
    end

    local wrong_idx = 1
    for line_num = 1, total_lines do
      if positions[line_num] then
        -- Place a wrong line
        table.insert(content, wrong_lines[wrong_idx])
        table.insert(expected_content, correct_lines[wrong_idx])
        table.insert(target_lines, #content)
        wrong_idx = wrong_idx + 1
      else
        -- Place a filler line
        if filler_idx <= #safe_filler then
          table.insert(content, safe_filler[filler_idx])
          table.insert(expected_content, safe_filler[filler_idx])
          filler_idx = filler_idx + 1
        else
          -- Extra filler from generator
          local extra = generator.random_sentence(math.random(4, 7), "programming")
          table.insert(content, "// " .. extra)
          table.insert(expected_content, "// " .. extra)
        end
      end
    end

    -- If we did not place all wrong lines (edge case), append remaining
    while wrong_idx <= occurrence_count do
      table.insert(content, wrong_lines[wrong_idx])
      table.insert(expected_content, correct_lines[wrong_idx])
      table.insert(target_lines, #content)
      wrong_idx = wrong_idx + 1
    end

    -- Start cursor on the first occurrence
    local start_row = target_lines[1] or 1
    -- Find column of old_word on that line
    local start_col = 0
    local first_line = content[start_row]
    if first_line then
      local found = string.find(first_line, old_word, 1, true)
      if found then
        start_col = found - 1
      end
    end

    return {
      content = content,
      target = nil,
      start_pos = { row = start_row, col = start_col },
      instructions = "Change all '" .. old_word .. "' to '" .. new_word ..
          "' (" .. occurrence_count .. " occurrences) -> fix one with 'cw" .. new_word .. "', then use 'n.' to repeat",
      old_word = old_word,
      new_word = new_word,
      occurrence_count = occurrence_count,
      target_lines = target_lines,
      original_lines = vim.deepcopy(content),
      expected_lines = expected_content,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    local old = round_data.old_word
    local new = round_data.new_word

    -- Check every target line: old_word should be gone, new_word should be present
    for _, line_num in ipairs(round_data.target_lines) do
      local line = buffer_lines[line_num]
      if not line then
        return false, nil
      end
      -- Old word must not appear
      if string.find(line, old, 1, true) then
        return false, nil
      end
      -- New word must appear
      if not string.find(line, new, 1, true) then
        return false, nil
      end
    end

    return true, "All occurrences fixed!"
  end

  function game:get_hint(round_data)
    return "Fix the first '" .. round_data.old_word .. "' with 'cw" .. round_data.new_word ..
        "<Esc>', then use '/" .. round_data.old_word .. "' + 'n' to find the next, and '.' to repeat the change"
  end

  return game
end

return M
