-- vim-dojo/core/config.lua
-- Configuration management with sensible defaults

local M = {}

-- Default configuration
M.defaults = {
  -- Difficulty settings
  difficulty = {
    initial_level = "beginner",
    adaptive = true,
    -- Thresholds for adaptive scaling
    scaling = {
      success_weight = 0.5,  -- 50% weight for success rate
      timing_weight = 0.3,   -- 30% weight for completion speed
      streak_weight = 0.2,   -- 20% weight for streak
      increase_threshold = 0.8, -- Success rate to increase difficulty
      decrease_threshold = 0.5, -- Success rate to decrease difficulty
      streak_increase = 5,   -- Wins in a row to consider increase
      streak_decrease = 3,   -- Losses in a row to consider decrease
    },
  },

  -- Session settings
  session = {
    rounds_per_session = 10,
    show_hints = true,
    countdown_seconds = 3,
  },

  -- Game settings
  games = {
    enabled = {
      "motion.hjkl",
      "motion.word",
      "motion.line",
      "motion.document",
      "search.char",
      "search.char_backward",
      "search.char_both",
      "text_objects.inner",
      "text_objects.brackets",
      "visual.selection",
      "visual.block",
      "visual.block_insert",
      "edit.insert_entry",
      "edit.dot_repeat",
      "edit.join_replace",
      "code.go_function",
      "code.ts_method",
      "advanced.macros",
      "advanced.marks",
      "operator.change",
      "operator.yank_paste",
      "search.pattern",
      "search.star",
      "motion.paragraph",
      "motion.match_bracket",
      "quiz.navigation",
      "quiz.editing",
      "quiz.search",
      "quiz.advanced",
      "quiz.mixed",
    },
    code = {
      languages = { "go", "typescript" },
    },
  },

  -- UI settings
  ui = {
    width_ratio = 0.8,    -- 80% of screen width
    height_ratio = 0.8,   -- 80% of screen height
    border = "rounded",
    title = " Vim Dojo ",
    show_hud = true,
  },

  -- Progress persistence
  progress = {
    enabled = true,
    max_sessions = 100, -- Keep last 100 sessions
  },

  -- Keymaps (can be customized)
  keymaps = {
    quit = "q",
    menu = "m",
    restart = "r",
  },
}

-- Active configuration (merged with user config)
M.options = {}

--- Deep merge two tables
---@param t1 table Base table
---@param t2 table Table to merge in
---@return table Merged table
local function deep_merge(t1, t2)
  local result = vim.deepcopy(t1)
  for k, v in pairs(t2) do
    if type(v) == "table" and type(result[k]) == "table" then
      result[k] = deep_merge(result[k], v)
    else
      result[k] = v
    end
  end
  return result
end

--- Setup configuration with user options
---@param opts table|nil User configuration
function M.setup(opts)
  opts = opts or {}
  M.options = deep_merge(M.defaults, opts)
end

--- Get a configuration value by path
---@param path string Dot-separated path (e.g., "difficulty.initial_level")
---@return any
function M.get(path)
  local keys = vim.split(path, ".", { plain = true })
  local value = M.options
  for _, key in ipairs(keys) do
    if type(value) ~= "table" then
      return nil
    end
    value = value[key]
  end
  return value
end

--- Check if a game is enabled
---@param game_name string Game identifier (e.g., "motion.hjkl")
---@return boolean
function M.is_game_enabled(game_name)
  local enabled = M.get("games.enabled")
  if not enabled then
    return false
  end
  for _, name in ipairs(enabled) do
    if name == game_name then
      return true
    end
  end
  return false
end

-- Initialize with defaults
M.setup()

return M
