-- vim-dojo/games/edit/insert_entry.lua
-- Entry Point drill - practice insert mode entry commands (i, a, o, O, I, A)

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create insert entry point game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "edit.insert_entry",
    display_name = "Entry Point",
    description = "Enter insert mode at the right place using i, a, o, O, I, A",
    category = "edit",
    skills = { "insert_mode", "entry_points" },
    commands_taught = { "i", "a", "o", "O", "I", "A" },
  })

  -- Challenge templates grouped by command type
  local challenge_types = {
    -- A: append at end of line
    A = {
      {
        lines = {
          "const x = 5",
          "let y = 10",
          "var z = 15",
        },
        target_line = 1,
        suffix = ";",
        instructions = "Add ';' at end of line 1 -> use 'A;'",
        hint = "Press 'A' to enter insert mode at end of line, then type ';'",
      },
      {
        lines = {
          "function greet(name)",
          "  return name",
          "end",
        },
        target_line = 2,
        suffix = ";",
        instructions = "Add ';' at end of line 2 -> use 'A;'",
        hint = "Press 'A' to enter insert mode at end of line, then type ';'",
      },
      {
        lines = {
          "import React from 'react'",
          "import useState from 'react'",
          "",
          "export default App",
        },
        target_line = 1,
        suffix = ";",
        instructions = "Add ';' at end of line 1 -> use 'A;'",
        hint = "Move to line 1 and press 'A' to append, then type ';'",
      },
      {
        lines = {
          "const items = [",
          '  "apple"',
          '  "banana"',
          '  "cherry"',
          "]",
        },
        target_line = 2,
        suffix = ",",
        instructions = "Add ',' at end of line 2 -> use 'A,'",
        hint = "Press 'A' to enter insert mode at end of line, then type ','",
      },
      {
        lines = {
          "if (x > 0)",
          "  console.log(x)",
          "end",
        },
        target_line = 1,
        suffix = " {",
        instructions = "Add ' {' at end of line 1 -> use 'A {'",
        hint = "Press 'A' to enter insert mode at end of line, then type ' {'",
      },
    },

    -- I: insert at beginning of line (first non-blank)
    I = {
      {
        lines = {
          "Buy groceries",
          "Walk the dog",
          "Clean kitchen",
        },
        target_line = 1,
        prefix = "- ",
        instructions = "Add '- ' at start of line 1 -> use 'I- '",
        hint = "Press 'I' to insert at the beginning of line, then type '- '",
      },
      {
        lines = {
          "TODO: fix login bug",
          "TODO: update docs",
          "TODO: write tests",
        },
        target_line = 2,
        prefix = "// ",
        instructions = "Add '// ' at start of line 2 -> use 'I// '",
        hint = "Move to line 2 and press 'I' to insert at start, then type '// '",
      },
      {
        lines = {
          "first item",
          "second item",
          "third item",
        },
        target_line = 1,
        prefix = "1. ",
        instructions = "Add '1. ' at start of line 1 -> use 'I1. '",
        hint = "Press 'I' to insert at the beginning of line, then type '1. '",
      },
      {
        lines = {
          "Error: connection refused",
          "Error: timeout expired",
          "Error: bad request",
        },
        target_line = 3,
        prefix = "[WARN] ",
        instructions = "Add '[WARN] ' at start of line 3 -> use 'I[WARN] '",
        hint = "Move to line 3 and press 'I' to insert at start, then type '[WARN] '",
      },
      {
        lines = {
          "return null",
          "return undefined",
          "return false",
        },
        target_line = 1,
        prefix = "  ",
        instructions = "Add 2 spaces indent at start of line 1 -> use 'I  '",
        hint = "Press 'I' to insert at the beginning, then type two spaces",
      },
    },

    -- o: open new line below
    o = {
      {
        lines = {
          "function foo() {",
          "}",
        },
        target_line = 1,
        new_line_text = "  return null;",
        position = "below",
        instructions = "Add 'return null;' inside function -> use 'o  return null;'",
        hint = "Press 'o' to open a new line below, then type '  return null;'",
      },
      {
        lines = {
          "const config = {",
          "  debug: false,",
          "};",
        },
        target_line = 2,
        new_line_text = "  verbose: true,",
        position = "below",
        instructions = "Add 'verbose: true,' after debug -> use 'o  verbose: true,'",
        hint = "Move to line 2 and press 'o' to open line below, then type '  verbose: true,'",
      },
      {
        lines = {
          "# Shopping List",
          "- Apples",
          "- Oranges",
        },
        target_line = 3,
        new_line_text = "- Bananas",
        position = "below",
        instructions = "Add '- Bananas' after Oranges -> use 'o- Bananas'",
        hint = "Move to last item and press 'o', then type '- Bananas'",
      },
      {
        lines = {
          "import os",
          "import sys",
          "",
          "def main():",
        },
        target_line = 2,
        new_line_text = "import json",
        position = "below",
        instructions = "Add 'import json' after sys -> use 'o' then 'import json'",
        hint = "Move to line 2 and press 'o' to add a new line below",
      },
      {
        lines = {
          "<ul>",
          "  <li>First</li>",
          "</ul>",
        },
        target_line = 2,
        new_line_text = "  <li>Second</li>",
        position = "below",
        instructions = "Add '<li>Second</li>' after First -> use 'o  <li>Second</li>'",
        hint = "Press 'o' on the First line to add a new line below",
      },
    },

    -- O: open new line above
    O = {
      {
        lines = {
          "dangerous_operation()",
          "process_data()",
          "save_results()",
        },
        target_line = 1,
        new_line_text = "// TODO: add error handling",
        position = "above",
        instructions = "Add comment above line 1 -> use 'O// TODO: add error handling'",
        hint = "Press 'O' to open a new line above, then type the comment",
      },
      {
        lines = {
          "class MyComponent extends React.Component {",
          "  render() {",
          "    return null;",
          "  }",
          "}",
        },
        target_line = 1,
        new_line_text = "// @deprecated Use FunctionComponent instead",
        position = "above",
        instructions = "Add deprecation notice above class -> use 'O'",
        hint = "Press 'O' to open a new line above, then type the comment",
      },
      {
        lines = {
          "def calculate(x, y):",
          "    return x + y",
        },
        target_line = 1,
        new_line_text = "# Adds two numbers together",
        position = "above",
        instructions = "Add docstring above function -> use 'O# Adds two numbers together'",
        hint = "Press 'O' to open a new line above the function definition",
      },
      {
        lines = {
          "  margin: 0;",
          "  padding: 10px;",
          "  color: red;",
        },
        target_line = 1,
        new_line_text = "  /* Reset styles */",
        position = "above",
        instructions = "Add CSS comment above -> use 'O  /* Reset styles */'",
        hint = "Press 'O' to insert a line above, then type the comment",
      },
      {
        lines = {
          "DROP TABLE users;",
          "DROP TABLE orders;",
        },
        target_line = 1,
        new_line_text = "-- WARNING: destructive operation",
        position = "above",
        instructions = "Add SQL comment above -> use 'O-- WARNING: destructive operation'",
        hint = "Press 'O' to open a new line above, then type the warning comment",
      },
    },

    -- a: append after cursor (insert after current character)
    a = {
      {
        lines = {
          "function greet {",
          '  return "hello"',
          "}",
        },
        target_line = 1,
        target_col = 14,
        insert_text = "()",
        instructions = "Add '()' after 'greet' on line 1 -> move to 't' and use 'a()'",
        hint = "Move cursor to the 't' in 'greet', then press 'a' and type '()'",
      },
      {
        lines = {
          "const arr = [1, 2, 3]",
          "console.log(arr)",
        },
        target_line = 2,
        target_col = 15,
        insert_text = "[0]",
        instructions = "Add '[0]' after 'arr' in log -> move to last 'r' and use 'a[0]'",
        hint = "Move to the last 'r' in 'arr' on line 2, press 'a' and type '[0]'",
      },
      {
        lines = {
          "def process_data:",
          "  pass",
        },
        target_line = 1,
        target_col = 15,
        insert_text = "()",
        instructions = "Add '()' after 'process_data' -> move to 'a' and use 'a()'",
        hint = "Move cursor to the 'a' at end of 'data', then press 'a' to append",
      },
      {
        lines = {
          "let result = getValue",
          "console.log(result)",
        },
        target_line = 1,
        target_col = 20,
        insert_text = "()",
        instructions = "Add '()' after 'getValue' -> move to 'e' and use 'a()'",
        hint = "Move to the 'e' at end of 'getValue', press 'a' and type '()'",
      },
    },
  }

  -- Difficulty progression
  local difficulty_types = {
    tutorial = { "A", "o" },
    beginner = { "A", "o" },
    intermediate = { "A", "I", "o", "O" },
    advanced = { "A", "I", "o", "O", "a" },
    expert = { "A", "I", "o", "O", "a" },
  }

  function game:generate_round(round_num)
    -- Pick command type based on difficulty
    local available = difficulty_types[self.difficulty] or difficulty_types.intermediate
    local cmd_type = available[math.random(#available)]
    local templates = challenge_types[cmd_type]
    local template = templates[math.random(#templates)]

    local content = vim.deepcopy(template.lines)
    local target_line = template.target_line
    local expected_lines = vim.deepcopy(content)

    -- Build expected result based on command type
    if cmd_type == "A" then
      expected_lines[target_line] = content[target_line] .. template.suffix
    elseif cmd_type == "I" then
      expected_lines[target_line] = template.prefix .. content[target_line]
    elseif cmd_type == "o" then
      -- Insert new line below target
      table.insert(expected_lines, target_line + 1, template.new_line_text)
    elseif cmd_type == "O" then
      -- Insert new line above target
      table.insert(expected_lines, target_line, template.new_line_text)
    elseif cmd_type == "a" then
      local line = content[target_line]
      local col = template.target_col
      expected_lines[target_line] = line:sub(1, col + 1) .. template.insert_text .. line:sub(col + 2)
    end

    -- Determine start position
    local start_pos
    if cmd_type == "a" then
      start_pos = { row = target_line, col = template.target_col }
    else
      start_pos = { row = target_line, col = 0 }
    end

    return {
      content = content,
      target = nil,
      start_pos = start_pos,
      instructions = template.instructions,
      cmd_type = cmd_type,
      target_line = target_line,
      expected_lines = expected_lines,
      original_lines = vim.deepcopy(content),
      -- Type-specific fields
      suffix = template.suffix,
      prefix = template.prefix,
      new_line_text = template.new_line_text,
      position = template.position,
      insert_text = template.insert_text,
      target_col = template.target_col,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    local cmd = round_data.cmd_type
    local tl = round_data.target_line

    if cmd == "A" then
      -- Line should end with the expected suffix
      local line = buffer_lines[tl]
      if not line then
        return false, nil
      end
      local expected = round_data.original_lines[tl] .. round_data.suffix
      if line == expected then
        return true, "Appended at end!"
      end

    elseif cmd == "I" then
      -- Line should start with the expected prefix
      local line = buffer_lines[tl]
      if not line then
        return false, nil
      end
      local expected = round_data.prefix .. round_data.original_lines[tl]
      if line == expected then
        return true, "Inserted at start!"
      end

    elseif cmd == "o" then
      -- New line should exist below target
      local new_line_idx = tl + 1
      if #buffer_lines > #round_data.original_lines then
        local line = buffer_lines[new_line_idx]
        if line and line == round_data.new_line_text then
          return true, "New line added below!"
        end
      end

    elseif cmd == "O" then
      -- New line should exist above target (shifts original content down)
      if #buffer_lines > #round_data.original_lines then
        local line = buffer_lines[tl]
        if line and line == round_data.new_line_text then
          return true, "New line added above!"
        end
      end

    elseif cmd == "a" then
      -- Check the full expected buffer
      if self:buffer_matches(buffer_lines, round_data.expected_lines) then
        return true, "Text inserted!"
      end
    end

    return false, nil
  end

  function game:get_hint(round_data)
    local hints = {
      A = "Press 'A' to enter insert mode at end of line",
      I = "Press 'I' to enter insert mode at start of line",
      o = "Press 'o' to open a new line below and enter insert mode",
      O = "Press 'O' to open a new line above and enter insert mode",
      a = "Press 'a' to enter insert mode after the cursor",
    }
    return hints[round_data.cmd_type] or "Use the right insert mode entry point"
  end

  return game
end

return M
