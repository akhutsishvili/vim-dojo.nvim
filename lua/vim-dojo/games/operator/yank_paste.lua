-- vim-dojo/games/operator/yank_paste.lua
-- Yank and paste drill - copy text and paste at target location

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create yank/paste game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "operator.yank_paste",
    display_name = "Clipboard Juggler",
    description = "Copy text with yy/yiw/yi\" and paste with p/P",
    category = "operator",
    skills = { "yank_operator", "paste", "registers" },
    commands_taught = { "yiw", "yy", "yi\"", "p", "P", "Y" },
  })

  -- Challenge templates grouped by yank type
  local challenge_types = {
    -- yy + p: yank whole line, paste below
    {
      templates = {
        {
          source_word = nil, -- whole line mode
          build = function()
            local src = ">>>  " .. generator.random_sentence(4, "programming") .. "<<<"
            return {
              lines = {
                generator.random_sentence(5, "common"),
                src,
                "",
                generator.random_sentence(5, "common"),
                "_____",
                generator.random_sentence(5, "common"),
              },
              source_line = 2,
              target_line = 5,
              -- After yy on source, navigate to _____ line, p pastes below or P pastes at
              -- Expected: _____ replaced by clean source content
              source_clean = src:gsub(">>>", ""):gsub("<<<", ""),
            }
          end,
        },
        {
          build = function()
            local src = ">>>  return " .. generator.random_word("identifiers") .. "<<<"
            return {
              lines = {
                "function process() {",
                src,
                "}",
                "",
                "function copy() {",
                "_____",
                "}",
              },
              source_line = 2,
              target_line = 6,
              source_clean = src:gsub(">>>", ""):gsub("<<<", ""),
            }
          end,
        },
      },
      key = "yy",
      paste_key = "p",
      desc = "line yank + paste",
      difficulty = { "tutorial", "beginner" },
    },
    -- yiw + p: yank inner word, paste at target
    {
      templates = {
        {
          build = function()
            local word = generator.random_word("identifiers")
            return {
              lines = {
                "const " .. ">>>" .. word .. "<<<" .. " = getValue()",
                generator.random_sentence(5, "common"),
                "let target = _____",
                generator.random_sentence(5, "common"),
                generator.random_sentence(4, "common"),
              },
              source_line = 1,
              target_line = 3,
              source_word = word,
              source_clean = word,
            }
          end,
        },
        {
          build = function()
            local word = generator.random_word("identifiers")
            return {
              lines = {
                "import { " .. ">>>" .. word .. "<<<" .. " } from './utils'",
                "",
                "const ref = _____",
                generator.random_sentence(5, "common"),
              },
              source_line = 1,
              target_line = 3,
              source_word = word,
              source_clean = word,
            }
          end,
        },
        {
          build = function()
            local word = generator.random_word("identifiers")
            return {
              lines = {
                generator.random_sentence(5, "common"),
                "let " .. ">>>" .. word .. "<<<" .. " = compute()",
                generator.random_sentence(4, "common"),
                "print(_____)",
                generator.random_sentence(4, "common"),
              },
              source_line = 2,
              target_line = 4,
              source_word = word,
              source_clean = word,
            }
          end,
        },
      },
      key = "yiw",
      paste_key = "p",
      desc = "word yank + paste",
      difficulty = { "beginner", "novice" },
    },
    -- yi" + p: yank inside quotes, paste at target
    {
      templates = {
        {
          build = function()
            local text = generator.random_word("common") .. " " .. generator.random_word("common")
            return {
              lines = {
                'const msg = ">>>' .. text .. '<<<"',
                generator.random_sentence(5, "common"),
                "let copy = _____",
                generator.random_sentence(4, "common"),
                generator.random_sentence(4, "common"),
              },
              source_line = 1,
              target_line = 3,
              source_word = text,
              source_clean = text,
            }
          end,
        },
        {
          build = function()
            local text = generator.random_word("identifiers") .. "_" .. generator.random_word("identifiers")
            return {
              lines = {
                generator.random_sentence(5, "common"),
                'log.Info(">>>' .. text .. '<<<")',
                generator.random_sentence(4, "common"),
                "output = _____",
                generator.random_sentence(4, "common"),
              },
              source_line = 2,
              target_line = 4,
              source_word = text,
              source_clean = text,
            }
          end,
        },
      },
      key = 'yi"',
      paste_key = "p",
      desc = "quote yank + paste",
      difficulty = { "competent", "proficient" },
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

    -- Fallback: use yy (simplest)
    if #available == 0 then
      available = { challenge_types[1] }
    end

    local challenge = available[math.random(#available)]
    local template = challenge.templates[math.random(#challenge.templates)]
    local data = template.build()

    -- Calculate cursor start: on the source line, at the >>> marker
    local source_line_text = data.lines[data.source_line]
    local marker_pos = source_line_text:find(">>>", 1, true)
    local start_col = marker_pos and (marker_pos - 1 + 3) or 0

    return {
      content = data.lines,
      target = nil,
      start_pos = { row = data.source_line, col = start_col },
      instructions = "Yank with '" .. challenge.key .. "', navigate to _____, paste with '" .. challenge.paste_key .. "'",
      key = challenge.key,
      paste_key = challenge.paste_key,
      source_line = data.source_line,
      target_line = data.target_line,
      source_clean = data.source_clean,
      source_word = data.source_word,
      placeholder = "_____",
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Check that the placeholder is gone somewhere in the buffer
    local placeholder_found = false
    local source_found = false

    for i, line in ipairs(buffer_lines) do
      local clean = line:gsub(">>>", ""):gsub("<<<", "")
      if clean:find(round_data.placeholder, 1, true) then
        placeholder_found = true
      end
      -- Check if the source text appears on or near the target line
      -- (yy paste adds a new line, so target might shift by 1)
      if i >= round_data.target_line - 1 and i <= round_data.target_line + 1 then
        if clean:find(round_data.source_clean, 1, true) then
          source_found = true
        end
      end
    end

    -- Win: placeholder gone AND source text appears near target
    if not placeholder_found and source_found then
      return true, "Pasted!"
    end

    -- Alternate win: for yy, the source line content appears on a new line near target
    if round_data.key == "yy" then
      -- Check if any line near target has the source content
      for i = math.max(1, round_data.target_line - 2), math.min(#buffer_lines, round_data.target_line + 2) do
        local clean = (buffer_lines[i] or ""):gsub(">>>", ""):gsub("<<<", "")
        if clean:find(round_data.source_clean, 1, true) and i ~= round_data.source_line then
          return true, "Line pasted!"
        end
      end
    end

    return false, nil
  end

  function game:get_hint(round_data)
    if round_data.key == "yy" then
      return "Move to the >>> line, press 'yy' to yank it, then navigate to _____ and press 'p' to paste below"
    elseif round_data.key == "yiw" then
      return "Move cursor onto the >>> word, press 'yiw' to yank it, navigate to _____, press 'p' to paste"
    elseif round_data.key == 'yi"' then
      return "Move cursor inside the quotes, press 'yi\"' to yank, navigate to _____, press 'p' to paste"
    else
      return "Yank with '" .. round_data.key .. "', navigate to _____, paste with '" .. round_data.paste_key .. "'"
    end
  end

  return game
end

return M
