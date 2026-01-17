-- vim-dojo/games/search/char_backward.lua
-- Character search drill - backward search using F/T

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create backward character search game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "search.char_backward",
    display_name = "Char Hunt (Backward)",
    description = "Find characters backward using F/T",
    category = "search",
    skills = { "character_search", "inline_navigation" },
    commands_taught = { "F", "T", ";", "," },
  })

  -- Backward search types only
  local search_types = {
    { key = "F", desc = "backward to", lands_on = true },
    { key = "T", desc = "backward until", lands_on = false },
  }

  function game:generate_round(round_num)
    -- Pick a target character
    local target_char = generator.random_char("abcdefghijklmnopqrstuvwxyz")
    local hunt = generator.generate_char_hunt_line(target_char)

    -- Pick search type
    local search_type
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      search_type = search_types[1] -- Just F
    else
      search_type = search_types[math.random(#search_types)]
    end

    -- Start at end of line for backward search
    local start_col = #hunt.line - 1

    -- Calculate target column
    local target_col = hunt.target_col
    if not search_type.lands_on then
      -- T lands one character after
      target_col = target_col + 1
    end

    -- Mark the target character
    local line = hunt.line
    local before = line:sub(1, hunt.target_col)
    local after = line:sub(hunt.target_col + 2)
    line = before .. "[" .. target_char .. "]" .. after

    -- Adjust target_col for the added bracket
    target_col = target_col + 1 -- Now points to the char inside brackets

    return {
      content = { line },
      target = { row = 1, col = target_col },
      target_char = target_char,
      search_type = search_type,
      start_pos = { row = 1, col = start_col + 2 }, -- Adjust for brackets
      instructions = "Use '" .. search_type.key .. target_char .. "' to jump " .. search_type.desc .. " [" .. target_char .. "]",
      expected = nil,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    if validator.cursor_at(cursor_pos, round_data.target) then
      return true, "Found it!"
    end
    return false, nil
  end

  function game:get_hint(round_data)
    local st = round_data.search_type
    return string.format("Type '%s%s' to jump %s '%s'",
      st.key, round_data.target_char, st.desc, round_data.target_char)
  end

  return game
end

return M
