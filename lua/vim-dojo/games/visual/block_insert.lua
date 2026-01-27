-- vim-dojo/games/visual/block_insert.lua
-- Column Commander drill - practice block visual insert/append (<C-v> + I/A)

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create block insert game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "visual.block_insert",
    display_name = "Column Commander",
    description = "Add text to multiple lines using block visual insert/append",
    category = "visual",
    skills = { "visual_block", "block_insert", "block_append" },
    commands_taught = { "<C-v>", "I", "A", "$" },
  })

  -- Challenge templates
  local challenge_types = {
    -- Comment prefix: add // to multiple code lines
    comment_prefix = {
      prefix = "// ",
      suffix = nil,
      make_lines = function(count)
        local code_lines = {
          "const x = 1;",
          "const y = 2;",
          "const z = 3;",
          "let sum = x + y;",
          "let diff = x - y;",
          "console.log(sum);",
          "console.log(diff);",
          "return sum + diff;",
        }
        local lines = {}
        for i = 1, count do
          lines[i] = code_lines[((i - 1) % #code_lines) + 1]
        end
        return lines
      end,
      instructions_fmt = "Comment out %d lines by adding '// ' prefix -> <C-v>%sI// <Esc>",
      hint = "Use <C-v> to start block visual, move down with 'j', then press 'I' to insert before the block",
    },

    -- Semicolons: add ; at end of multiple lines
    semicolons = {
      prefix = nil,
      suffix = ";",
      make_lines = function(count)
        local code_lines = {
          "const name = 'Alice'",
          "const age = 30",
          "const city = 'NYC'",
          "let score = 100",
          "let level = 5",
          "const active = true",
          "const verified = false",
          "let count = 0",
        }
        local lines = {}
        for i = 1, count do
          lines[i] = code_lines[((i - 1) % #code_lines) + 1]
        end
        return lines
      end,
      instructions_fmt = "Add ';' to end of %d lines -> <C-v>%s$A;<Esc>",
      hint = "Use <C-v> to start block visual, 'j' to extend down, '$' to select to end, then 'A' to append",
    },

    -- Indent: add 2-space indent to multiple lines
    indent = {
      prefix = "  ",
      suffix = nil,
      make_lines = function(count)
        local code_lines = {
          "if (isReady) {",
          "process(data);",
          "logResult();",
          "return true;",
          "cleanup();",
          "notify(user);",
        }
        local lines = {}
        for i = 1, count do
          lines[i] = code_lines[((i - 1) % #code_lines) + 1]
        end
        return lines
      end,
      instructions_fmt = "Indent %d lines by adding 2 spaces -> <C-v>%sI  <Esc>",
      hint = "Use <C-v> then 'j' to select lines, then 'I' and type two spaces",
    },

    -- Bullet: add "- " to multiple lines
    bullet = {
      prefix = "- ",
      suffix = nil,
      make_lines = function(count)
        local items = {
          "Buy groceries",
          "Walk the dog",
          "Write tests",
          "Review PR",
          "Update docs",
          "Fix login bug",
          "Deploy to staging",
          "Send report",
        }
        local lines = {}
        for i = 1, count do
          lines[i] = items[((i - 1) % #items) + 1]
        end
        return lines
      end,
      instructions_fmt = "Add '- ' bullet prefix to %d lines -> <C-v>%sI- <Esc>",
      hint = "Use <C-v> for block visual, extend with 'j', then 'I' to insert '- ' at the start",
    },

    -- Hash comment: add # to multiple lines (Python/Ruby style)
    hash_comment = {
      prefix = "# ",
      suffix = nil,
      make_lines = function(count)
        local code_lines = {
          "import os",
          "import sys",
          "import json",
          "data = load()",
          "result = process(data)",
          "save(result)",
        }
        local lines = {}
        for i = 1, count do
          lines[i] = code_lines[((i - 1) % #code_lines) + 1]
        end
        return lines
      end,
      instructions_fmt = "Comment %d lines by adding '# ' prefix -> <C-v>%sI# <Esc>",
      hint = "Use <C-v> to enter block visual mode, 'j' to extend, then 'I' to insert",
    },

    -- Pipe suffix: add " |" to multiple lines for shell piping
    pipe_suffix = {
      prefix = nil,
      suffix = " \\",
      make_lines = function(count)
        local cmds = {
          "grep -r 'TODO' src/",
          "sort -u",
          "head -n 20",
          "wc -l",
          "xargs echo",
          "tee output.log",
        }
        local lines = {}
        for i = 1, count do
          lines[i] = "  " .. cmds[((i - 1) % #cmds) + 1]
        end
        return lines
      end,
      instructions_fmt = "Add ' \\' continuation to %d lines -> <C-v>%s$A \\<Esc>",
      hint = "Use <C-v>, 'j' to extend, '$' to end of lines, then 'A' to append",
    },
  }

  -- Group challenge keys by operation type for difficulty progression
  local prefix_challenges = { "comment_prefix", "indent", "bullet", "hash_comment" }
  local suffix_challenges = { "semicolons", "pipe_suffix" }

  -- Difficulty settings
  local difficulty_settings = {
    tutorial = { line_count = 3, types = { "comment_prefix", "bullet" } },
    beginner = { line_count = 4, types = { "comment_prefix", "bullet", "indent" } },
    intermediate = { line_count = 5, types = { "comment_prefix", "semicolons", "indent", "bullet" } },
    advanced = { line_count = 6, types = { "comment_prefix", "semicolons", "indent", "bullet", "hash_comment", "pipe_suffix" } },
    expert = { line_count = 7, types = { "comment_prefix", "semicolons", "indent", "bullet", "hash_comment", "pipe_suffix" } },
  }

  function game:generate_round(round_num)
    -- Pick challenge based on difficulty
    local settings = difficulty_settings[self.difficulty] or difficulty_settings.intermediate
    local type_key = settings.types[math.random(#settings.types)]
    local challenge = challenge_types[type_key]
    local line_count = settings.line_count

    -- Generate the target lines
    local target_lines = challenge.make_lines(line_count)

    -- Build expected lines (with prefix/suffix applied)
    local expected_lines = {}
    for i, line in ipairs(target_lines) do
      local result = line
      if challenge.prefix then
        result = challenge.prefix .. result
      end
      if challenge.suffix then
        result = result .. challenge.suffix
      end
      expected_lines[i] = result
    end

    -- Build content: header + target lines + footer
    local content = {}
    table.insert(content, "-- Modify the lines below:")
    table.insert(content, "")
    local first_target_row = #content + 1
    for _, line in ipairs(target_lines) do
      table.insert(content, line)
    end
    local last_target_row = #content
    table.insert(content, "")
    table.insert(content, "-- Do not modify above this line")

    -- Build full expected content
    local expected_content = {}
    table.insert(expected_content, "-- Modify the lines below:")
    table.insert(expected_content, "")
    for _, line in ipairs(expected_lines) do
      table.insert(expected_content, line)
    end
    table.insert(expected_content, "")
    table.insert(expected_content, "-- Do not modify above this line")

    -- Build j's for instruction string
    local j_count = line_count - 1
    local j_keys = string.rep("j", j_count)

    -- Determine start column
    local start_col = 0
    if challenge.suffix and not challenge.prefix then
      -- For suffix challenges, start at beginning but instruction says use $
      start_col = 0
    end

    local instructions = string.format(challenge.instructions_fmt, line_count, j_keys)

    return {
      content = content,
      target = nil,
      start_pos = { row = first_target_row, col = start_col },
      instructions = instructions,
      challenge_key = type_key,
      prefix = challenge.prefix,
      suffix = challenge.suffix,
      first_target_row = first_target_row,
      last_target_row = last_target_row,
      line_count = line_count,
      target_lines = target_lines,
      expected_lines = expected_lines,
      expected_content = expected_content,
      original_lines = vim.deepcopy(content),
      hint_text = challenge.hint,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check each target line for expected prefix/suffix
    local first = round_data.first_target_row
    local count = round_data.line_count

    for i = 1, count do
      local line = buffer_lines[first + i - 1]
      if not line then
        return false, nil
      end

      local expected = round_data.expected_lines[i]
      if line ~= expected then
        -- Flexible check: verify prefix/suffix is present
        local ok = true
        if round_data.prefix then
          -- Line must start with the prefix followed by original content
          local orig = round_data.target_lines[i]
          if line ~= round_data.prefix .. orig then
            ok = false
          end
        end
        if round_data.suffix then
          -- Line must end with the suffix
          local orig = round_data.target_lines[i]
          if line ~= orig .. round_data.suffix then
            ok = false
          end
        end
        if not ok then
          return false, nil
        end
      end
    end

    return true, "Column edit complete!"
  end

  function game:get_hint(round_data)
    return round_data.hint_text or "Use <C-v> for block visual mode, then I or A to insert/append"
  end

  return game
end

return M
