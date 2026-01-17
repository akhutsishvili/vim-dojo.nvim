-- vim-dojo/difficulty/adaptive.lua
-- Performance-based difficulty scaling

local config = require("vim-dojo.core.config")
local levels = require("vim-dojo.difficulty.levels")
local events = require("vim-dojo.core.events")

local M = {}

--- Calculate difficulty adjustment
---@param stats table Session stats
---@return string new_level, string|nil reason
function M.calculate_adjustment(stats)
  local current = stats.difficulty
  if not current or not levels.exists(current) then
    current = config.get("difficulty.initial_level") or "beginner"
  end

  -- Check if adaptive is enabled
  if not config.get("difficulty.adaptive") then
    return current, nil
  end

  local scaling = config.get("difficulty.scaling") or {}
  local success_weight = scaling.success_weight or 0.5
  local timing_weight = scaling.timing_weight or 0.3
  local streak_weight = scaling.streak_weight or 0.2
  local increase_threshold = scaling.increase_threshold or 0.8
  local decrease_threshold = scaling.decrease_threshold or 0.5
  local streak_increase = scaling.streak_increase or 5
  local streak_decrease = scaling.streak_decrease or 3

  -- Calculate components
  local success_rate = stats.success_rate or 0
  local streak = stats.streak or 0

  -- Timing score: compare to expected time
  local level_def = levels.get(current)
  local expected_time = level_def and level_def.round_time_ms or 10000
  local avg_time = stats.avg_time_ms or expected_time
  local timing_score = 1.0
  if avg_time < expected_time * 0.5 then
    timing_score = 1.5 -- Very fast
  elseif avg_time < expected_time * 0.75 then
    timing_score = 1.2 -- Fast
  elseif avg_time > expected_time * 0.9 then
    timing_score = 0.7 -- Slow (close to timeout)
  end

  -- Streak factor
  local streak_factor = 1.0
  if streak >= streak_increase then
    streak_factor = 1.3
  elseif streak <= -streak_decrease then
    streak_factor = 0.7
  end

  -- Calculate weighted score
  local score = (success_rate * success_weight) + (timing_score * timing_weight) + (streak_factor * streak_weight)

  -- Determine adjustment
  if score >= increase_threshold then
    local next_level = levels.next(current)
    if next_level then
      return next_level, "Excellent performance! Increasing difficulty."
    end
  elseif score < decrease_threshold then
    local prev_level = levels.previous(current)
    if prev_level then
      return prev_level, "Let's slow down a bit to build confidence."
    end
  end

  return current, nil
end

--- Apply difficulty adjustment after session
---@param stats table Session stats
---@return string new_level, boolean changed, string|nil reason
function M.apply_adjustment(stats)
  local new_level, reason = M.calculate_adjustment(stats)
  local changed = new_level ~= stats.difficulty

  if changed then
    if levels.get_index(new_level) > levels.get_index(stats.difficulty) then
      events.emit(events.events.LEVEL_UP, {
        from = stats.difficulty,
        to = new_level,
        reason = reason,
      })
    else
      events.emit(events.events.LEVEL_DOWN, {
        from = stats.difficulty,
        to = new_level,
        reason = reason,
      })
    end
  end

  return new_level, changed, reason
end

--- Get recommended starting level based on historical performance
---@param game_name string Game type
---@param historical_stats table|nil Historical stats for this game
---@return string Recommended level
function M.get_recommended_level(game_name, historical_stats)
  if not historical_stats or not historical_stats.sessions or #historical_stats.sessions == 0 then
    return config.get("difficulty.initial_level") or "beginner"
  end

  -- Look at recent sessions for this game
  local recent_sessions = {}
  for i = #historical_stats.sessions, math.max(1, #historical_stats.sessions - 4), -1 do
    local session = historical_stats.sessions[i]
    if session.game_type == game_name then
      table.insert(recent_sessions, session)
    end
    if #recent_sessions >= 3 then
      break
    end
  end

  if #recent_sessions == 0 then
    return config.get("difficulty.initial_level") or "beginner"
  end

  -- Calculate average performance
  local total_success = 0
  local last_difficulty = nil

  for _, session in ipairs(recent_sessions) do
    total_success = total_success + (session.success_rate or 0)
    last_difficulty = session.difficulty
  end

  local avg_success = total_success / #recent_sessions

  -- Recommend based on average
  if avg_success >= 0.85 and last_difficulty then
    local next_level = levels.next(last_difficulty)
    return next_level or last_difficulty
  elseif avg_success < 0.5 and last_difficulty then
    local prev_level = levels.previous(last_difficulty)
    return prev_level or last_difficulty
  end

  return last_difficulty or config.get("difficulty.initial_level") or "beginner"
end

--- Get difficulty info for display
---@param level string Level name
---@return table Info for display
function M.get_info(level)
  local level_def = levels.get(level)
  if not level_def then
    return {}
  end

  return {
    name = level_def.name,
    description = level_def.description,
    time_limit = string.format("%.0fs", level_def.round_time_ms / 1000),
    hints = level_def.show_hints and "Yes" or "No",
    position = levels.get_index(level) .. "/" .. levels.count(),
  }
end

return M
