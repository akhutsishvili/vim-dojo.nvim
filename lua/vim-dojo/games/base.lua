-- vim-dojo/games/base.lua
-- Abstract game interface that all games must implement

local M = {}

--- Create a new game instance
--- All games should follow this interface
---@param opts table Game-specific options
---@return table Game instance
function M.new(opts)
  opts = opts or {}

  local game = {
    -- Metadata
    name = opts.name or "unnamed",
    display_name = opts.display_name or "Unnamed Game",
    description = opts.description or "",
    category = opts.category or "misc",
    skills = opts.skills or {},
    commands_taught = opts.commands_taught or {},

    -- Difficulty settings
    difficulty = opts.difficulty or "beginner",

    -- State
    initialized = false,
    round_data = nil,
  }

  --- Initialize the game (called once when game is selected)
  ---@param difficulty string Current difficulty level
  function game:init(difficulty)
    self.difficulty = difficulty
    self.initialized = true
  end

  --- Generate a new round
  --- Must return: { content, target, start_pos, instructions, expected }
  ---@param round_num number Current round number
  ---@return table Round data
  function game:generate_round(round_num)
    error("Game must implement generate_round()")
  end

  --- Check if the current buffer state represents a win
  ---@param buffer_lines string[] Current buffer content
  ---@param cursor_pos table { row, col }
  ---@param round_data table Data from generate_round
  ---@return boolean, string|nil Won, reason
  function game:check_win(buffer_lines, cursor_pos, round_data)
    error("Game must implement check_win()")
  end

  --- Get hint for current round
  ---@param round_data table Data from generate_round
  ---@return string Hint text
  function game:get_hint(round_data)
    return "No hint available"
  end

  --- Clean up game state
  function game:cleanup()
    self.initialized = false
    self.round_data = nil
  end

  --- Get game info for display
  ---@return table { name, display_name, description, category, skills, commands }
  function game:get_info()
    return {
      name = self.name,
      display_name = self.display_name,
      description = self.description,
      category = self.category,
      skills = self.skills,
      commands_taught = self.commands_taught,
    }
  end

  return game
end

--- Validate that a game implements required methods
---@param game table Game instance
---@return boolean, string|nil Valid, error message
function M.validate(game)
  local required = { "init", "generate_round", "check_win", "get_hint", "cleanup", "get_info" }

  for _, method in ipairs(required) do
    if type(game[method]) ~= "function" then
      return false, "Missing required method: " .. method
    end
  end

  if not game.name or game.name == "" then
    return false, "Game must have a name"
  end

  return true, nil
end

--- Create a motion-type game helper
---@param opts table Game options
---@return table Game instance with motion helpers
function M.new_motion_game(opts)
  local game = M.new(opts)

  --- Check if cursor is at target position
  ---@param cursor_pos table { row, col }
  ---@param target table { row, col }
  ---@return boolean
  function game:cursor_at_target(cursor_pos, target)
    return cursor_pos[1] == target.row and cursor_pos[2] == target.col
  end

  return game
end

--- Create an edit-type game helper
---@param opts table Game options
---@return table Game instance with edit helpers
function M.new_edit_game(opts)
  local game = M.new(opts)

  --- Check if buffer matches expected content
  ---@param buffer_lines string[]
  ---@param expected string[]
  ---@return boolean
  function game:buffer_matches(buffer_lines, expected)
    if #buffer_lines ~= #expected then
      return false
    end
    for i, line in ipairs(buffer_lines) do
      if line ~= expected[i] then
        return false
      end
    end
    return true
  end

  --- Check if specific line matches
  ---@param buffer_lines string[]
  ---@param line_num number 1-indexed
  ---@param expected string
  ---@return boolean
  function game:line_matches(buffer_lines, line_num, expected)
    return buffer_lines[line_num] == expected
  end

  return game
end

--- Create a visual-type game helper
---@param opts table Game options
---@return table Game instance with visual helpers
function M.new_visual_game(opts)
  local game = M.new(opts)

  --- Check if visual selection matches target
  --- Note: This requires tracking visual mode state
  ---@param start_pos table { row, col }
  ---@param end_pos table { row, col }
  ---@param target table { start = {row, col}, end = {row, col} }
  ---@return boolean
  function game:selection_matches(start_pos, end_pos, target)
    return start_pos[1] == target.start.row
        and start_pos[2] == target.start.col
        and end_pos[1] == target["end"].row
        and end_pos[2] == target["end"].col
  end

  return game
end

--- Create a quiz-type game helper
---@param opts table Game options
---@return table Game instance with quiz helpers
function M.new_quiz_game(opts)
  local game = M.new(opts)

  -- Mark as quiz mode for engine detection
  game.game_mode = "quiz"

  return game
end

return M
