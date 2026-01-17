-- vim-dojo/progress/persistence.lua
-- JSON-based save/load for progress

local config = require("vim-dojo.core.config")

local M = {}

-- Data file path
local data_dir = vim.fn.stdpath("data") .. "/vim-dojo"
local progress_file = data_dir .. "/progress.json"

--- Ensure data directory exists
local function ensure_data_dir()
  if vim.fn.isdirectory(data_dir) == 0 then
    vim.fn.mkdir(data_dir, "p")
  end
end

--- Load progress data from file
---@return table Progress data
function M.load()
  ensure_data_dir()

  if vim.fn.filereadable(progress_file) == 0 then
    return M.get_default_data()
  end

  local file = io.open(progress_file, "r")
  if not file then
    return M.get_default_data()
  end

  local content = file:read("*all")
  file:close()

  if not content or content == "" then
    return M.get_default_data()
  end

  local ok, data = pcall(vim.json.decode, content)
  if not ok or not data then
    vim.notify("[vim-dojo] Failed to parse progress file, starting fresh", vim.log.levels.WARN)
    return M.get_default_data()
  end

  return data
end

--- Save progress data to file
---@param data table Progress data
---@return boolean Success
function M.save(data)
  ensure_data_dir()

  local ok, json = pcall(vim.json.encode, data)
  if not ok then
    vim.notify("[vim-dojo] Failed to encode progress data", vim.log.levels.ERROR)
    return false
  end

  local file = io.open(progress_file, "w")
  if not file then
    vim.notify("[vim-dojo] Failed to open progress file for writing", vim.log.levels.ERROR)
    return false
  end

  file:write(json)
  file:close()

  return true
end

--- Get default progress data structure
---@return table
function M.get_default_data()
  return {
    version = 1,
    created_at = os.time(),
    updated_at = os.time(),
    skills = {}, -- { skill_name = { success_rate, avg_time, best_time, total_rounds } }
    sessions = {}, -- Recent session history
    personal_bests = {}, -- { "game:difficulty" = best_time_ms }
    total_stats = {
      total_rounds = 0,
      total_wins = 0,
      total_time_ms = 0,
      total_keystrokes = 0,
    },
  }
end

--- Save a completed session
---@param stats table Session stats from state.get_session_stats()
function M.save_session(stats)
  if not config.get("progress.enabled") then
    return
  end

  local data = M.load()

  -- Update timestamp
  data.updated_at = os.time()

  -- Update skill stats
  local skill_name = stats.game_type
  if skill_name then
    local skill = data.skills[skill_name] or {
      success_rate = 0,
      avg_time_ms = 0,
      best_time_ms = nil,
      total_rounds = 0,
      total_wins = 0,
    }

    -- Update running averages
    local old_total = skill.total_rounds
    local new_total = old_total + stats.rounds_played

    if new_total > 0 then
      skill.success_rate = ((skill.success_rate * old_total) + (stats.success_rate * stats.rounds_played)) / new_total
      skill.avg_time_ms = ((skill.avg_time_ms * old_total) + (stats.duration_ms / stats.rounds_played * stats.rounds_played)) / new_total
    end

    skill.total_rounds = new_total
    skill.total_wins = skill.total_wins + stats.wins

    data.skills[skill_name] = skill
  end

  -- Add to session history
  table.insert(data.sessions, {
    game_type = stats.game_type,
    difficulty = stats.difficulty,
    rounds_played = stats.rounds_played,
    wins = stats.wins,
    losses = stats.losses,
    success_rate = stats.success_rate,
    duration_ms = stats.duration_ms,
    wpm = stats.wpm,
    timestamp = os.time(),
  })

  -- Trim session history
  local max_sessions = config.get("progress.max_sessions") or 100
  while #data.sessions > max_sessions do
    table.remove(data.sessions, 1)
  end

  -- Update total stats
  data.total_stats.total_rounds = data.total_stats.total_rounds + stats.rounds_played
  data.total_stats.total_wins = data.total_stats.total_wins + stats.wins
  data.total_stats.total_time_ms = data.total_stats.total_time_ms + stats.duration_ms
  data.total_stats.total_keystrokes = data.total_stats.total_keystrokes + stats.keystrokes

  M.save(data)
end

--- Record a personal best
---@param game_name string Game name
---@param difficulty string Difficulty level
---@param time_ms number Time in milliseconds
function M.record_personal_best(game_name, difficulty, time_ms)
  local data = M.load()
  local key = game_name .. ":" .. difficulty

  local current_best = data.personal_bests[key]
  if not current_best or time_ms < current_best then
    data.personal_bests[key] = time_ms
    M.save(data)
    return true
  end

  return false
end

--- Get personal best for a game
---@param game_name string Game name
---@param difficulty string Difficulty level
---@return number|nil Best time in ms
function M.get_personal_best(game_name, difficulty)
  local data = M.load()
  local key = game_name .. ":" .. difficulty
  return data.personal_bests[key]
end

--- Get skill stats
---@param skill_name string Skill/game name
---@return table|nil Skill stats
function M.get_skill_stats(skill_name)
  local data = M.load()
  return data.skills[skill_name]
end

--- Get all stats for display
---@return table
function M.get_all_stats()
  return M.load()
end

--- Reset all progress
function M.reset()
  local data = M.get_default_data()
  M.save(data)
end

--- Get recent sessions for a game
---@param game_name string|nil Game name (nil for all)
---@param limit number|nil Max sessions to return
---@return table[]
function M.get_recent_sessions(game_name, limit)
  local data = M.load()
  local sessions = {}

  for i = #data.sessions, 1, -1 do
    local session = data.sessions[i]
    if not game_name or session.game_type == game_name then
      table.insert(sessions, session)
      if limit and #sessions >= limit then
        break
      end
    end
  end

  return sessions
end

return M
