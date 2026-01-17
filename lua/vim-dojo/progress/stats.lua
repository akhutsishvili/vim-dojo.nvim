-- vim-dojo/progress/stats.lua
-- Statistics calculations and display

local persistence = require("vim-dojo.progress.persistence")
local levels = require("vim-dojo.difficulty.levels")

local M = {}

--- Calculate WPM from keystrokes and time
---@param keystrokes number Total keystrokes
---@param time_ms number Time in milliseconds
---@return number WPM
function M.calculate_wpm(keystrokes, time_ms)
  if time_ms <= 0 then
    return 0
  end
  local minutes = time_ms / 60000
  local words = keystrokes / 5 -- Standard: 5 keystrokes = 1 word
  return words / minutes
end

--- Calculate accuracy percentage
---@param correct number Correct actions
---@param total number Total actions
---@return number Percentage (0-100)
function M.calculate_accuracy(correct, total)
  if total <= 0 then
    return 0
  end
  return (correct / total) * 100
end

--- Get overall stats summary
---@return table
function M.get_summary()
  local data = persistence.get_all_stats()

  local total = data.total_stats
  local overall_accuracy = 0
  if total.total_rounds > 0 then
    overall_accuracy = (total.total_wins / total.total_rounds) * 100
  end

  local total_wpm = M.calculate_wpm(total.total_keystrokes, total.total_time_ms)

  return {
    total_rounds = total.total_rounds,
    total_wins = total.total_wins,
    total_time_ms = total.total_time_ms,
    total_keystrokes = total.total_keystrokes,
    overall_accuracy = overall_accuracy,
    average_wpm = total_wpm,
    skills_practiced = vim.tbl_count(data.skills),
    sessions_played = #data.sessions,
  }
end

--- Get skill breakdown
---@return table[] Sorted by total rounds
function M.get_skill_breakdown()
  local data = persistence.get_all_stats()
  local skills = {}

  for name, stats in pairs(data.skills) do
    table.insert(skills, {
      name = name,
      display_name = name:gsub("%.", " > "),
      success_rate = stats.success_rate,
      avg_time_ms = stats.avg_time_ms,
      best_time_ms = stats.best_time_ms,
      total_rounds = stats.total_rounds,
      total_wins = stats.total_wins,
      mastery = M.calculate_mastery(stats),
    })
  end

  -- Sort by total rounds (most practiced first)
  table.sort(skills, function(a, b)
    return a.total_rounds > b.total_rounds
  end)

  return skills
end

--- Calculate mastery level for a skill
---@param stats table Skill stats
---@return string Mastery level
function M.calculate_mastery(stats)
  if stats.total_rounds < 10 then
    return "Learning"
  elseif stats.success_rate >= 0.95 then
    return "Mastered"
  elseif stats.success_rate >= 0.85 then
    return "Proficient"
  elseif stats.success_rate >= 0.70 then
    return "Competent"
  elseif stats.success_rate >= 0.50 then
    return "Developing"
  else
    return "Practicing"
  end
end

--- Get recent performance trend
---@param game_name string|nil Game to analyze
---@param session_count number Number of sessions to analyze
---@return table Trend data
function M.get_trend(game_name, session_count)
  local sessions = persistence.get_recent_sessions(game_name, session_count)

  if #sessions < 2 then
    return { direction = "neutral", change = 0 }
  end

  -- Compare first half to second half
  local mid = math.floor(#sessions / 2)
  local first_half_rate = 0
  local second_half_rate = 0

  for i = 1, mid do
    first_half_rate = first_half_rate + (sessions[i].success_rate or 0)
  end
  for i = mid + 1, #sessions do
    second_half_rate = second_half_rate + (sessions[i].success_rate or 0)
  end

  first_half_rate = first_half_rate / mid
  second_half_rate = second_half_rate / (#sessions - mid)

  local change = second_half_rate - first_half_rate
  local direction = "neutral"
  if change > 0.05 then
    direction = "improving"
  elseif change < -0.05 then
    direction = "declining"
  end

  return {
    direction = direction,
    change = change,
    first_half_rate = first_half_rate,
    second_half_rate = second_half_rate,
  }
end

--- Get personal bests
---@return table[] Sorted by game name
function M.get_personal_bests()
  local data = persistence.get_all_stats()
  local bests = {}

  for key, time_ms in pairs(data.personal_bests) do
    local parts = vim.split(key, ":", { plain = true })
    local game_name = parts[1]
    local difficulty = parts[2]

    table.insert(bests, {
      game = game_name,
      difficulty = difficulty,
      time_ms = time_ms,
      time_str = string.format("%.2fs", time_ms / 1000),
    })
  end

  table.sort(bests, function(a, b)
    return a.game < b.game
  end)

  return bests
end

--- Format time for display
---@param ms number Milliseconds
---@return string Formatted time
function M.format_time(ms)
  if ms < 1000 then
    return string.format("%dms", ms)
  elseif ms < 60000 then
    return string.format("%.1fs", ms / 1000)
  else
    local minutes = math.floor(ms / 60000)
    local seconds = (ms % 60000) / 1000
    return string.format("%dm %.1fs", minutes, seconds)
  end
end

--- Format percentage for display
---@param rate number Rate (0-1)
---@return string Formatted percentage
function M.format_percentage(rate)
  return string.format("%.0f%%", rate * 100)
end

--- Get stats display lines for :VimDojoStats
---@return string[]
function M.get_stats_display()
  local summary = M.get_summary()
  local skills = M.get_skill_breakdown()
  local bests = M.get_personal_bests()

  local lines = {}

  -- Header
  table.insert(lines, "")
  table.insert(lines, "  🥋 VIM DOJO STATISTICS 🥋")
  table.insert(lines, "")
  table.insert(lines, string.rep("═", 50))
  table.insert(lines, "")

  -- Overall stats
  table.insert(lines, "  📊 OVERALL PROGRESS")
  table.insert(lines, "")
  table.insert(lines, string.format("    Total Rounds:     %d", summary.total_rounds))
  table.insert(lines, string.format("    Rounds Won:       %d", summary.total_wins))
  table.insert(lines, string.format("    Accuracy:         %.1f%%", summary.overall_accuracy))
  table.insert(lines, string.format("    Average WPM:      %.0f", summary.average_wpm))
  table.insert(lines, string.format("    Time Practiced:   %s", M.format_time(summary.total_time_ms)))
  table.insert(lines, string.format("    Skills Practiced: %d", summary.skills_practiced))
  table.insert(lines, "")

  -- Skills breakdown
  if #skills > 0 then
    table.insert(lines, string.rep("─", 50))
    table.insert(lines, "")
    table.insert(lines, "  🎯 SKILL BREAKDOWN")
    table.insert(lines, "")

    for _, skill in ipairs(skills) do
      local mastery_icon = "📝"
      if skill.mastery == "Mastered" then
        mastery_icon = "🌟"
      elseif skill.mastery == "Proficient" then
        mastery_icon = "🥇"
      elseif skill.mastery == "Competent" then
        mastery_icon = "🥈"
      end

      table.insert(lines, string.format("    %s %s", mastery_icon, skill.display_name))
      table.insert(lines, string.format("       %s | %d rounds | %.0f%% success",
        skill.mastery, skill.total_rounds, skill.success_rate * 100))
      table.insert(lines, "")
    end
  end

  -- Personal bests
  if #bests > 0 then
    table.insert(lines, string.rep("─", 50))
    table.insert(lines, "")
    table.insert(lines, "  🏆 PERSONAL BESTS")
    table.insert(lines, "")

    for _, best in ipairs(bests) do
      local level_info = levels.get(best.difficulty)
      local level_name = level_info and level_info.name or best.difficulty
      table.insert(lines, string.format("    %s (%s): %s",
        best.game, level_name, best.time_str))
    end
    table.insert(lines, "")
  end

  table.insert(lines, string.rep("═", 50))
  table.insert(lines, "")
  table.insert(lines, "  Press 'q' to close")

  return lines
end

return M
