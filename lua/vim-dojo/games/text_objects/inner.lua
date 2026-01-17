-- vim-dojo/games/text_objects/inner.lua
-- Text object drill - delete/change inner text objects

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create inner text object game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "text_objects.inner",
    display_name = "Delete Arena",
    description = "Delete text objects using di\"/di'/dis",
    category = "text_objects",
    skills = { "text_objects", "delete_operator" },
    commands_taught = { "di\"", "di'", "dis" },
  })

  -- Code snippet templates for each delimiter type
  local snippets = {
    -- Double quotes
    {
      templates = {
        { before = 'const name = ', left = '"', content = "hello world", right = '"', after = ';' },
        { before = 'fmt.Println(', left = '"', content = "debug message", right = '"', after = ')' },
        { before = 'log.Error(', left = '"', content = "failed to connect", right = '"', after = ')' },
        { before = 'return ', left = '"', content = "success", right = '"', after = '' },
        { before = 'const msg = ', left = '"', content = "user not found", right = '"', after = ';' },
        { before = 'throw new Error(', left = '"', content = "invalid input", right = '"', after = ');' },
      },
      key = 'di"',
      delim_name = "quotes",
    },
    -- Single quotes
    {
      templates = {
        { before = "const char = ", left = "'", content = "x", right = "'", after = ";" },
        { before = "let key = ", left = "'", content = "user_id", right = "'", after = ";" },
        { before = "data[", left = "'", content = "name", right = "'", after = "]" },
        { before = "import ", left = "'", content = "./utils", right = "'", after = "" },
        { before = "require(", left = "'", content = "express", right = "'", after = ")" },
        { before = "config[", left = "'", content = "database", right = "'", after = "]" },
      },
      key = "di'",
      delim_name = "single quotes",
    },
    -- Sentence
    {
      templates = {
        { before = "", content = "This is the target sentence.", after = " Another sentence follows.", is_sentence = true },
        { before = "First sentence here. ", content = "Delete this middle one.", after = " Last sentence.", is_sentence = true },
        { before = "Keep this. ", content = "Remove this sentence now.", after = " Keep this too.", is_sentence = true },
        { before = "", content = "The quick brown fox jumps.", after = " Over the lazy dog.", is_sentence = true },
        { before = "Introduction. ", content = "This part should be deleted.", after = " Conclusion.", is_sentence = true },
        { before = "", content = "Delete me please.", after = " But keep this one.", is_sentence = true },
      },
      key = "dis",
      delim_name = "sentence",
    },
  }

  function game:generate_round(round_num)
    -- Pick random snippet category
    local snippet_cat = snippets[math.random(#snippets)]

    -- Pick random template from category
    local template = snippet_cat.templates[math.random(#snippet_cat.templates)]

    local line, expected_line, start_col, inner_text

    if template.is_sentence then
      -- Sentence mode: mark with >>> <<<
      inner_text = template.content
      local marked_content = ">>>" .. template.content .. "<<<"
      line = template.before .. marked_content .. template.after
      -- After dis, the sentence is deleted (including the space)
      expected_line = template.before .. template.after
      -- Position cursor inside the marked sentence
      start_col = #template.before + 3 -- Inside >>>
    else
      -- Delimiter mode: mark content with >>> <<<
      inner_text = template.content
      local marked_content = ">>>" .. template.content .. "<<<"
      line = template.before .. template.left .. marked_content .. template.right .. template.after
      -- Expected: delimiters remain, content gone (including markers)
      expected_line = template.before .. template.left .. template.right .. template.after
      -- Position cursor inside the delimiters
      start_col = #template.before + 1 + 3 -- After left delim and inside >>>
    end

    return {
      content = { "", line, "" },
      target = nil,
      object_type = {
        left = template.left or "",
        right = template.right or "",
        is_sentence = template.is_sentence,
      },
      key = snippet_cat.key,
      delim_name = snippet_cat.delim_name,
      start_pos = { row = 2, col = start_col },
      instructions = "Delete inside " .. snippet_cat.delim_name .. " using '" .. snippet_cat.key .. "'",
      original_line = line,
      expected_line = expected_line,
      inner_text = inner_text,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Get line 2 (game content line)
    local line = buffer_lines[2]
    if not line then
      return false, nil
    end

    -- Remove the >>> <<< markers for comparison
    line = line:gsub(">>>", ""):gsub("<<<", "")

    if round_data.object_type.is_sentence then
      -- For sentence: check if the sentence content is gone
      if not line:find(round_data.inner_text, 1, true) then
        return true, "Sentence deleted!"
      end
    else
      -- For delimiters: check if delimiters are empty
      local left = round_data.object_type.left
      local right = round_data.object_type.right

      -- Check if the line has empty delimiters
      if line:find(left .. right, 1, true) then
        return true, "Text object deleted!"
      end

      -- Check if content is gone
      if not line:find(round_data.inner_text, 1, true) then
        return true, "Content deleted!"
      end
    end

    return false, nil
  end

  function game:get_hint(round_data)
    if round_data.object_type.is_sentence then
      return "Position cursor in the sentence and type '" .. round_data.key .. "'"
    else
      return "Position cursor inside " .. round_data.delim_name ..
          " and type '" .. round_data.key .. "'"
    end
  end

  return game
end

return M
