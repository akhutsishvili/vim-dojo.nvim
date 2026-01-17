-- vim-dojo/games/search/char_both.lua
-- Character search drill - both directions using f/F/t/T

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create bidirectional character search game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "search.char_both",
    display_name = "Char Hunt (Both)",
    description = "Find characters in both directions using f/F/t/T",
    category = "search",
    skills = { "character_search", "inline_navigation" },
    commands_taught = { "f", "F", "t", "T", ";", "," },
  })

  -- All search types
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

    -- Randomly pick any search type
    local search_type = search_types[math.random(#search_types)]

    -- Determine start position based on search direction
    local start_col
    if search_type.forward then
      start_col = 0 -- Start at beginning for forward search
    else
      start_col = #hunt.line - 1 -- Start at end for backward search
    end

    -- Calculate target column
    local target_col = hunt.target_col
    if not search_type.lands_on then
      -- t/T land one character before/after
      if search_type.forward then
        target_col = target_col - 1
      else
        target_col = target_col + 1
      end
    end

    -- Mark the target character with brackets
    local line = hunt.line
    local before = line:sub(1, hunt.target_col)
    local after = line:sub(hunt.target_col + 2)
    line = before .. "[" .. target_char .. "]" .. after

    -- Adjust positions for the added brackets
    if search_type.forward then
      target_col = target_col + 1 -- Points to char inside brackets
    else
      target_col = target_col + 1 -- Points to char inside brackets
      start_col = start_col + 2 -- Adjust for brackets
    end

    -- Direction indicator
    local dir_arrow = search_type.forward and "-->" or "<--"

    return {
      content = { line },
      target = { row = 1, col = target_col },
      target_char = target_char,
      search_type = search_type,
      start_pos = { row = 1, col = start_col },
      instructions = dir_arrow .. " '" .. search_type.key .. target_char .. "' to [" .. target_char .. "]",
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
    local dir = st.forward and "forward" or "backward"
    return string.format("Search %s: type '%s%s'", dir, st.key, round_data.target_char)
  end

  return game
end

return M
