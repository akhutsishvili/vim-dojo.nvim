-- vim-dojo/games/operator/change.lua
-- Change operator drill - replace text using c motions and text objects

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create change operator game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "operator.change",
    display_name = "Change Artist",
    description = "Replace text using ciw/ci\"/ci(/cw/cc/C/s",
    category = "operator",
    skills = { "change_operator", "text_objects", "insert_mode" },
    commands_taught = { "ciw", "ci\"", "ci(", "cw", "cc", "C", "s" },
  })

  -- Challenge templates grouped by change type
  local challenge_types = {
    -- ciw: change inner word
    {
      templates = {
        { line = "const >>>oldName<<< = getValue()", old = "oldName", new = "counter" },
        { line = "let >>>tempVar<<< = items.length", old = "tempVar", new = "total" },
        { line = "function >>>doStuff<<<(data) {", old = "doStuff", new = "process" },
        { line = "return >>>result<<< + offset", old = "result", new = "sum" },
        { line = "local >>>tmp<<< = compute(x, y)", old = "tmp", new = "output" },
        { line = "console.log(>>>message<<<)", old = "message", new = "status" },
      },
      key = "ciw",
      desc = "inner word",
      difficulty = { "tutorial", "beginner" },
    },
    -- ci": change inside double quotes
    {
      templates = {
        { line = 'const msg = ">>>old message<<<"', old = "old message", new = "hello world" },
        { line = 'fmt.Println(">>>debug output<<<")', old = "debug output", new = "done" },
        { line = 'log.Error(">>>failed to connect<<<")', old = "failed to connect", new = "timeout error" },
        { line = 'title := ">>>untitled<<<"', old = "untitled", new = "my document" },
        { line = 'throw new Error(">>>bad input<<<")', old = "bad input", new = "invalid format" },
      },
      key = 'ci"',
      desc = "inside quotes",
      difficulty = { "novice", "competent" },
    },
    -- ci(: change inside parentheses
    {
      templates = {
        { line = "calculate(>>>wrong, args<<<)", old = "wrong, args", new = "x, y" },
        { line = "render(>>>oldComponent<<<)", old = "oldComponent", new = "NewWidget" },
        { line = "if (>>>x > 0<<<) {", old = "x > 0", new = "isValid" },
        { line = "forEach(>>>item<<<) {", old = "item", new = "element" },
        { line = "parseInt(>>>rawValue<<<)", old = "rawValue", new = "userInput" },
      },
      key = "ci(",
      desc = "inside parentheses",
      difficulty = { "novice", "competent" },
    },
    -- cw: change word forward
    {
      templates = {
        { line = "the >>>quick<<< brown fox", old = "quick", new = "slow" },
        { line = ">>>var<<< count = 0", old = "var", new = "let" },
        { line = "import >>>old_module<<< from", old = "old_module", new = "utils" },
        { line = "type >>>Any<<< = string", old = "Any", new = "Name" },
      },
      key = "cw",
      desc = "word forward",
      difficulty = { "beginner", "novice" },
    },
    -- cc: change entire line
    {
      templates = {
        { line = ">>>return null<<<", old = "return null", new = "return result" },
        { line = ">>>  console.log(debug)<<<", old = "  console.log(debug)", new = "  console.log(output)" },
        { line = ">>>let x = 0<<<", old = "let x = 0", new = "let x = 42" },
        { line = ">>>pass<<<", old = "pass", new = "return True" },
      },
      key = "cc",
      desc = "entire line",
      difficulty = { "proficient", "expert" },
    },
    -- C: change to end of line
    {
      templates = {
        { line = "const value = >>>oldExpression<<<", old = "oldExpression", new = "getData()", cursor_at_old = true },
        { line = "return >>>err<<<", old = "err", new = "nil", cursor_at_old = true },
        { line = "name := >>>placeholder<<<", old = "placeholder", new = '"actual"', cursor_at_old = true },
        { line = "status = >>>PENDING<<<", old = "PENDING", new = "DONE", cursor_at_old = true },
      },
      key = "C",
      desc = "to end of line",
      difficulty = { "proficient", "expert" },
    },
  }

  function game:generate_round(round_num)
    -- Select challenge type based on difficulty
    local available = {}
    for _, ct in ipairs(challenge_types) do
      for _, d in ipairs(ct.difficulty) do
        if d == self.difficulty then
          table.insert(available, ct)
          break
        end
      end
    end

    -- Fallback: if no match, use ciw (simplest)
    if #available == 0 then
      available = { challenge_types[1] }
    end

    local challenge = available[math.random(#available)]
    local template = challenge.templates[math.random(#challenge.templates)]

    local line = template.line
    local old_text = template.old
    local new_text = template.new

    -- Calculate cursor start position inside the marked text
    local marker_start = line:find(">>>", 1, true)
    local start_col = marker_start - 1 + 3 -- After >>>

    -- Build context lines around the challenge line
    local context_before = generator.random_sentence(math.random(4, 7))
    local context_after = generator.random_sentence(math.random(4, 7))

    -- The target line is line 2 (1-indexed) in the content
    local content = { context_before, line, context_after }

    -- Build expected line: markers removed, old text replaced with new
    local clean_line = line:gsub(">>>", ""):gsub("<<<", "")
    local expected_line = clean_line:gsub(old_text, new_text, 1)

    return {
      content = content,
      target = nil,
      start_pos = { row = 2, col = start_col },
      instructions = "Change '" .. old_text .. "' to '" .. new_text .. "' using '" .. challenge.key .. "'",
      key = challenge.key,
      old_text = old_text,
      new_text = new_text,
      original_line = clean_line,
      expected_line = expected_line,
      target_line = 2,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    local line = buffer_lines[round_data.target_line]
    if not line then
      return false, nil
    end

    -- Strip markers for comparison
    line = line:gsub(">>>", ""):gsub("<<<", "")

    -- Win: old text absent AND new text present
    local old_gone = not line:find(round_data.old_text, 1, true)
    local new_present = line:find(round_data.new_text, 1, true)

    if old_gone and new_present then
      return true, "Changed!"
    end

    return false, nil
  end

  function game:get_hint(round_data)
    if round_data.key == "ciw" then
      return "Place cursor on the word and type 'ciw', then type '" .. round_data.new_text .. "', press <Esc>"
    elseif round_data.key == 'ci"' then
      return "Place cursor inside the quotes and type 'ci\"', then type '" .. round_data.new_text .. "', press <Esc>"
    elseif round_data.key == "ci(" then
      return "Place cursor inside the parens and type 'ci(', then type '" .. round_data.new_text .. "', press <Esc>"
    elseif round_data.key == "cw" then
      return "Place cursor on the word and type 'cw', then type '" .. round_data.new_text .. "', press <Esc>"
    elseif round_data.key == "cc" then
      return "Type 'cc' to change the entire line, then type '" .. round_data.new_text .. "', press <Esc>"
    elseif round_data.key == "C" then
      return "Move to '" .. round_data.old_text .. "' and type 'C', then type '" .. round_data.new_text .. "', press <Esc>"
    else
      return "Use '" .. round_data.key .. "' to change the text, then type the replacement"
    end
  end

  return game
end

return M
