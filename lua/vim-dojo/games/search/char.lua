-- vim-dojo/games/search/char.lua
-- Character search drill - use f/F/t/T to find characters

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create character search game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "search.char",
    display_name = "Char Hunt (Forward)",
    description = "Find characters forward using f/t",
    category = "search",
    skills = { "character_search", "inline_navigation" },
    commands_taught = { "f", "t", ";", "," },
  })

  -- Search types
  local search_types = {
    { key = "f", desc = "forward to", lands_on = true, forward = true },
    { key = "F", desc = "backward to", lands_on = true, forward = false },
    { key = "t", desc = "forward until", lands_on = false, forward = true },
    { key = "T", desc = "backward until", lands_on = false, forward = false },
  }

  function game:generate_round(round_num)
    -- Pick a target character
    local target_char = generator.random_char("abcdefghijklmnopqrstuvwxyz")
    local hunt = generator.generate_char_hunt_line(target_char)

    -- Forward search types only for this game
    local forward_types = {
      search_types[1], -- f
      search_types[3], -- t
    }

    -- Pick search type based on difficulty
    local search_type
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      search_type = forward_types[1] -- Just 'f'
    else
      search_type = forward_types[math.random(#forward_types)]
    end

    -- Start at beginning for forward search
    local start_col = 0

    -- Calculate target column
    local target_col = hunt.target_col
    if not search_type.lands_on then
      -- t lands one character before
      target_col = target_col - 1
    end

    -- Mark the target character with brackets
    local line = hunt.line
    local before = line:sub(1, hunt.target_col)
    local after = line:sub(hunt.target_col + 2)
    line = before .. "[" .. target_char .. "]" .. after

    -- Adjust target_col for the added bracket
    target_col = target_col + 1

    return {
      content = { line },
      target = { row = 1, col = target_col },
      target_char = target_char,
      search_type = search_type,
      start_pos = { row = 1, col = start_col },
      instructions = "--> '" .. search_type.key .. target_char .. "' to [" .. target_char .. "]",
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
