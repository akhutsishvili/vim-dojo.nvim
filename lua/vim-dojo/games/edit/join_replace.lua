-- vim-dojo/games/edit/join_replace.lua
-- Line Surgeon drill - practice J, gJ, r, R commands

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create join/replace game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "edit.join_replace",
    display_name = "Line Surgeon",
    description = "Join lines and replace characters with J, gJ, r, R",
    category = "edit",
    skills = { "join_lines", "replace_char", "replace_mode" },
    commands_taught = { "J", "gJ", "r", "R" },
  })

  -- Join challenge templates: two lines that should become one
  local join_templates = {
    {
      line1 = "const result = getUser(",
      line2 = '  "admin");',
      expected = 'const result = getUser( "admin");',
      instructions = "Join these two lines into one -> use 'J'",
      hint = "Press 'J' to join the current line with the line below",
    },
    {
      line1 = "if (isValid &&",
      line2 = "    isActive) {",
      expected = "if (isValid && isActive) {",
      instructions = "Join the split condition into one line -> use 'J'",
      hint = "Press 'J' to join lines (adds a space between them)",
    },
    {
      line1 = "const greeting =",
      line2 = '  "hello world";',
      expected = 'const greeting = "hello world";',
      instructions = "Join the declaration into one line -> use 'J'",
      hint = "Press 'J' to join lines together with a space",
    },
    {
      line1 = "return a +",
      line2 = "       b + c;",
      expected = "return a + b + c;",
      instructions = "Join the return statement into one line -> use 'J'",
      hint = "Press 'J' to join the current line with the next line",
    },
    {
      line1 = "console.log(",
      line2 = '  message);',
      expected = 'console.log( message);',
      instructions = "Join the function call into one line -> use 'J'",
      hint = "Press 'J' on the first line to join with the line below",
    },
  }

  -- gJ templates: join without space (exact concatenation)
  local gj_templates = {
    {
      line1 = "hel",
      line2 = "lo world",
      expected = "hello world",
      instructions = "Join lines without adding a space -> use 'gJ'",
      hint = "Press 'gJ' to join lines without inserting a space",
    },
    {
      line1 = "http://example",
      line2 = ".com/api",
      expected = "http://example.com/api",
      instructions = "Join URL parts without a space -> use 'gJ'",
      hint = "Press 'gJ' to concatenate lines without adding space",
    },
    {
      line1 = "const path = base",
      line2 = "Path + ext;",
      expected = "const path = basePath + ext;",
      instructions = "Join split identifier without space -> use 'gJ'",
      hint = "'gJ' joins lines without inserting any space between them",
    },
    {
      line1 = 'const url = "api/',
      line2 = 'users";',
      expected = 'const url = "api/users";',
      instructions = "Join string literal without space -> use 'gJ'",
      hint = "Press 'gJ' to join without adding a space character",
    },
  }

  -- Replace character templates: a single typo character to fix
  local replace_char_templates = {
    {
      line = "funcxion processData(input) {",
      typo_col = 4,
      correct_char = "t",
      expected_line = "function processData(input) {",
      instructions = "Fix the typo: 'funcxion' -> 'function' -> move to 'x' and use 'rt'",
      hint = "Move cursor to the wrong character and press 'r' followed by the correct character",
    },
    {
      line = "const resulr = calculate(x, y);",
      typo_col = 11,
      correct_char = "t",
      expected_line = "const result = calculate(x, y);",
      instructions = "Fix the typo: 'resulr' -> 'result' -> move to wrong 'r' and use 'rt'",
      hint = "Press 'r' then the correct character to replace under cursor",
    },
    {
      line = "if (isValid && isActife) {",
      typo_col = 20,
      correct_char = "v",
      expected_line = "if (isValid && isActive) {",
      instructions = "Fix the typo: 'isActife' -> 'isActive' -> move to 'f' and use 'rv'",
      hint = "Move to the incorrect character and press 'r' then 'v'",
    },
    {
      line = "import Reacc from 'react';",
      typo_col = 10,
      correct_char = "t",
      expected_line = "import React from 'react';",
      instructions = "Fix the typo: 'Reacc' -> 'React' -> move to second 'c' and use 'rt'",
      hint = "Use 'r' to replace a single character without entering insert mode",
    },
    {
      line = "const daba = fetchData();",
      typo_col = 8,
      correct_char = "t",
      expected_line = "const data = fetchData();",
      instructions = "Fix the typo: 'daba' -> 'data' -> move to 'b' and use 'rt'",
      hint = "Press 'r' on the wrong character, then type the correct one",
    },
    {
      line = "retunn value + offset;",
      typo_col = 4,
      correct_char = "r",
      expected_line = "return value + offset;",
      instructions = "Fix the typo: 'retunn' -> 'return' -> move to second 'n' and use 'rr'",
      hint = "Move cursor to the typo character and press 'r' then the correct character",
    },
  }

  -- Replace mode templates: substring to overwrite
  local replace_mode_templates = {
    {
      line = 'const status = "abc";',
      old_text = "abc",
      new_text = "ok!",
      replace_col = 17,
      expected_line = 'const status = "ok!";',
      instructions = "Replace 'abc' with 'ok!' -> move to 'a' and use 'Rok!'",
      hint = "Press 'R' to enter Replace mode, then type the replacement text",
    },
    {
      line = "const port = 0000;",
      old_text = "0000",
      new_text = "8080",
      replace_col = 13,
      expected_line = "const port = 8080;",
      instructions = "Replace '0000' with '8080' -> move to first '0' and use 'R8080'",
      hint = "Press 'R' for Replace mode, then type '8080' to overwrite",
    },
    {
      line = 'let mode = "xxxx";',
      old_text = "xxxx",
      new_text = "dark",
      replace_col = 12,
      expected_line = 'let mode = "dark";',
      instructions = "Replace 'xxxx' with 'dark' -> move to first 'x' and use 'Rdark'",
      hint = "'R' enters Replace mode where each keystroke overwrites existing text",
    },
    {
      line = "const year = 0000;",
      old_text = "0000",
      new_text = "2025",
      replace_col = 13,
      expected_line = "const year = 2025;",
      instructions = "Replace '0000' with '2025' -> move to first '0' and use 'R2025'",
      hint = "Press 'R' to enter Replace mode, then overwrite character by character",
    },
    {
      line = 'const color = "rrr";',
      old_text = "rrr",
      new_text = "red",
      replace_col = 15,
      expected_line = 'const color = "red";',
      instructions = "Replace 'rrr' with 'red' -> move to first 'r' and use 'Rred'",
      hint = "Use 'R' to enter Replace mode and type the correct text",
    },
  }

  -- Difficulty progression
  local difficulty_challenges = {
    tutorial = { "join", "replace_char" },
    beginner = { "join", "replace_char" },
    intermediate = { "join", "replace_char", "replace_mode" },
    advanced = { "join", "gJ", "replace_char", "replace_mode" },
    expert = { "join", "gJ", "replace_char", "replace_mode" },
  }

  function game:generate_round(round_num)
    -- Pick challenge type based on difficulty
    local available = difficulty_challenges[self.difficulty] or difficulty_challenges.intermediate
    local challenge_type = available[math.random(#available)]

    if challenge_type == "join" then
      local template = join_templates[math.random(#join_templates)]

      -- Build content: some context lines + the two target lines + more context
      local before_lines = {
        "// Module setup",
        'const config = require("./config");',
        "",
      }
      local after_lines = {
        "",
        "// End of block",
        "module.exports = { process };",
      }

      local content = {}
      for _, line in ipairs(before_lines) do
        table.insert(content, line)
      end
      local target_row = #content + 1
      table.insert(content, ">>> " .. template.line1)
      table.insert(content, ">>> " .. template.line2)
      for _, line in ipairs(after_lines) do
        table.insert(content, line)
      end

      -- Expected: the two marked lines become one (without >>> markers)
      local expected = vim.deepcopy(content)
      expected[target_row] = ">>> " .. template.expected
      table.remove(expected, target_row + 1)

      return {
        content = content,
        target = nil,
        start_pos = { row = target_row, col = 0 },
        instructions = template.instructions .. " (lines marked with >>>)",
        challenge_type = "join",
        target_row = target_row,
        original_lines = vim.deepcopy(content),
        expected_lines = expected,
        expected_joined = ">>> " .. template.expected,
        original_line_count = #content,
        hint_text = template.hint,
      }

    elseif challenge_type == "gJ" then
      local template = gj_templates[math.random(#gj_templates)]

      local before_lines = {
        "// Broken identifier or string",
        "",
      }
      local after_lines = {
        "",
        "// Should be on one line",
      }

      local content = {}
      for _, line in ipairs(before_lines) do
        table.insert(content, line)
      end
      local target_row = #content + 1
      table.insert(content, ">>> " .. template.line1)
      table.insert(content, ">>> " .. template.line2)
      for _, line in ipairs(after_lines) do
        table.insert(content, line)
      end

      local expected = vim.deepcopy(content)
      expected[target_row] = ">>> " .. template.expected
      table.remove(expected, target_row + 1)

      return {
        content = content,
        target = nil,
        start_pos = { row = target_row, col = 0 },
        instructions = template.instructions .. " (lines marked with >>>)",
        challenge_type = "gJ",
        target_row = target_row,
        original_lines = vim.deepcopy(content),
        expected_lines = expected,
        expected_joined = ">>> " .. template.expected,
        original_line_count = #content,
        hint_text = template.hint,
      }

    elseif challenge_type == "replace_char" then
      local template = replace_char_templates[math.random(#replace_char_templates)]

      -- Build content with context
      local content = {
        "// Fix the typo in the code below",
        "",
        template.line,
        "",
        "// The rest of the code is correct",
      }

      local target_row = 3

      return {
        content = content,
        target = nil,
        start_pos = { row = target_row, col = template.typo_col },
        instructions = template.instructions,
        challenge_type = "replace_char",
        target_row = target_row,
        typo_col = template.typo_col,
        correct_char = template.correct_char,
        expected_line = template.expected_line,
        original_lines = vim.deepcopy(content),
        hint_text = template.hint,
      }

    else -- replace_mode
      local template = replace_mode_templates[math.random(#replace_mode_templates)]

      local content = {
        "// Overwrite the placeholder text",
        "",
        template.line,
        "",
        "// Use Replace mode (R) to fix it",
      }

      local target_row = 3

      return {
        content = content,
        target = nil,
        start_pos = { row = target_row, col = template.replace_col },
        instructions = template.instructions,
        challenge_type = "replace_mode",
        target_row = target_row,
        old_text = template.old_text,
        new_text = template.new_text,
        expected_line = template.expected_line,
        original_lines = vim.deepcopy(content),
        hint_text = template.hint,
      }
    end
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    local ct = round_data.challenge_type

    if ct == "join" or ct == "gJ" then
      -- Line count should be reduced by 1
      if #buffer_lines >= round_data.original_line_count then
        return false, nil
      end
      -- The target row should contain the joined content
      local line = buffer_lines[round_data.target_row]
      if not line then
        return false, nil
      end
      -- Strip the >>> marker for comparison if present
      local clean = line:gsub("^>>> ", "")
      local expected_clean = round_data.expected_joined:gsub("^>>> ", "")
      if clean == expected_clean then
        return true, "Lines joined!"
      end
      -- Also accept if line count reduced and both original lines are gone
      local orig1 = round_data.original_lines[round_data.target_row]
      local orig2 = round_data.original_lines[round_data.target_row + 1]
      local found_orig1 = false
      local found_orig2 = false
      for _, bl in ipairs(buffer_lines) do
        if bl == orig1 then found_orig1 = true end
        if bl == orig2 then found_orig2 = true end
      end
      if not found_orig1 and not found_orig2 then
        return true, "Lines joined!"
      end

    elseif ct == "replace_char" then
      -- Check if the target line matches expected
      local line = buffer_lines[round_data.target_row]
      if not line then
        return false, nil
      end
      if line == round_data.expected_line then
        return true, "Character replaced!"
      end

    elseif ct == "replace_mode" then
      -- Check if old text is replaced with new text
      local line = buffer_lines[round_data.target_row]
      if not line then
        return false, nil
      end
      if line == round_data.expected_line then
        return true, "Text overwritten!"
      end
      -- Also accept if old text is gone and new text is present
      if not string.find(line, round_data.old_text, 1, true) and
          string.find(line, round_data.new_text, 1, true) then
        return true, "Text replaced!"
      end
    end

    return false, nil
  end

  function game:get_hint(round_data)
    return round_data.hint_text or "Complete the editing challenge"
  end

  return game
end

return M
