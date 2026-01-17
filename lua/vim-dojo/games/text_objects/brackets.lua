-- vim-dojo/games/text_objects/brackets.lua
-- Bracket text object drill - delete inside brackets in code snippets

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create bracket text object game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "text_objects.brackets",
    display_name = "Bracket Blitz",
    description = "Delete inside brackets using di{/di(/di[/di<",
    category = "text_objects",
    skills = { "text_objects", "bracket_navigation", "delete_operator" },
    commands_taught = { "di{", "di(", "di[", "di<", "da{", "da(", "da[", "da<" },
  })

  -- Code snippet templates with brackets
  local snippets = {
    -- Curly braces {}
    {
      template = "func main() {**content**}",
      left = "{", right = "}",
      key = "di{",
      content_options = { "fmt.Println()", "return nil", "x := 42" },
    },
    {
      template = "if err != nil {**content**}",
      left = "{", right = "}",
      key = "di{",
      content_options = { "return err", "log.Fatal(err)", "panic(err)" },
    },
    {
      template = "for i := 0; i < n; i++ {**content**}",
      left = "{", right = "}",
      key = "di{",
      content_options = { "sum += i", "process(i)", "items[i] = i" },
    },
    -- Parentheses ()
    {
      template = "console.log(**content**)",
      left = "(", right = ")",
      key = "di(",
      content_options = { '"hello"', "data", "err.message" },
    },
    {
      template = "function(**content**) { return x }",
      left = "(", right = ")",
      key = "di(",
      content_options = { "x, y, z", "data", "options = {}" },
    },
    {
      template = "if (**content**) { return }",
      left = "(", right = ")",
      key = "di(",
      content_options = { "x > 0", "isValid", "err != nil" },
    },
    -- Square brackets []
    {
      template = "items[**content**]",
      left = "[", right = "]",
      key = "di[",
      content_options = { "0", "i", "key" },
    },
    {
      template = "const arr = [**content**]",
      left = "[", right = "]",
      key = "di[",
      content_options = { "1, 2, 3", '"a", "b"', "x, y" },
    },
    {
      template = "data[**content**] = value",
      left = "[", right = "]",
      key = "di[",
      content_options = { '"name"', "index", "0" },
    },
    -- Angle brackets <>
    {
      template = "Vec<**content**>",
      left = "<", right = ">",
      key = "di<",
      content_options = { "i32", "String", "T" },
    },
    {
      template = "HashMap<**content**>",
      left = "<", right = ">",
      key = "di<",
      content_options = { "String, i32", "K, V", "&str, Vec<u8>" },
    },
    {
      template = "Array<**content**>",
      left = "<", right = ">",
      key = "di<",
      content_options = { "number", "string", "T extends Base" },
    },
  }

  function game:generate_round(round_num)
    -- Pick a random snippet
    local snippet = snippets[math.random(#snippets)]

    -- Pick random content
    local content = snippet.content_options[math.random(#snippet.content_options)]

    -- Build the line
    local line = snippet.template:gsub("%*%*content%*%*", content)

    -- Find the bracket positions
    local left_pos = line:find(snippet.left, 1, true)
    local right_pos = line:find(snippet.right, left_pos + 1, true)

    -- Calculate cursor start position (inside the brackets)
    local start_col = left_pos -- Place cursor on or after the opening bracket

    -- Expected result after di{, di(, etc.
    local expected = line:sub(1, left_pos) .. line:sub(right_pos)

    -- Mark the content to delete with >>> <<<
    local marked_line = line:sub(1, left_pos) .. ">>>" .. content .. "<<<" .. line:sub(right_pos)

    return {
      content = { "", marked_line, "" },
      target = nil,
      start_pos = { row = 2, col = start_col + 3 }, -- Inside the >>> marker
      left_delim = snippet.left,
      right_delim = snippet.right,
      key = snippet.key,
      original_line = line,
      content_to_delete = content,
      expected_line = expected,
      instructions = "Delete inside " .. snippet.left .. snippet.right .. " with '" .. snippet.key .. "'",
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Get the edited line (line 2)
    local line = buffer_lines[2]
    if not line then
      return false, nil
    end

    -- Remove the >>> <<< markers for comparison
    line = line:gsub(">>>", ""):gsub("<<<", "")

    -- Check if content was deleted (brackets remain but content gone)
    local left = round_data.left_delim
    local right = round_data.right_delim

    -- Check if the line has empty brackets
    if line:find(left .. right, 1, true) then
      return true, "Brackets cleared!"
    end

    -- Check if content is gone
    if not line:find(round_data.content_to_delete, 1, true) then
      return true, "Content deleted!"
    end

    return false, nil
  end

  function game:get_hint(round_data)
    return "Position cursor inside " .. round_data.left_delim .. round_data.right_delim ..
           " and type '" .. round_data.key .. "'"
  end

  return game
end

return M
