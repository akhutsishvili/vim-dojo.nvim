-- vim-dojo/difficulty/levels.lua
-- Difficulty level definitions

local M = {}

-- Difficulty levels in order
M.order = {
  "tutorial",
  "beginner",
  "novice",
  "competent",
  "proficient",
  "expert",
  "master",
}

-- Level definitions
M.levels = {
  tutorial = {
    name = "Tutorial",
    description = "Learning the basics with unlimited time",
    round_time_ms = 60000, -- 60 seconds (effectively unlimited)
    hint_delay_ms = 3000, -- Show hint after 3 seconds
    show_hints = true,
    order = 1,
  },
  beginner = {
    name = "Beginner",
    description = "Getting started with generous time",
    round_time_ms = 15000, -- 15 seconds
    hint_delay_ms = 8000, -- Show hint after 8 seconds
    show_hints = true,
    order = 2,
  },
  novice = {
    name = "Novice",
    description = "Building muscle memory",
    round_time_ms = 12000, -- 12 seconds
    hint_delay_ms = 10000, -- Show hint after 10 seconds
    show_hints = true,
    order = 3,
  },
  competent = {
    name = "Competent",
    description = "Getting faster",
    round_time_ms = 10000, -- 10 seconds
    hint_delay_ms = 12000, -- Hint only if really stuck
    show_hints = true,
    order = 4,
  },
  proficient = {
    name = "Proficient",
    description = "Speed and accuracy",
    round_time_ms = 8000, -- 8 seconds
    hint_delay_ms = nil, -- No hints
    show_hints = false,
    order = 5,
  },
  expert = {
    name = "Expert",
    description = "Testing your mastery",
    round_time_ms = 6000, -- 6 seconds
    hint_delay_ms = nil,
    show_hints = false,
    order = 6,
  },
  master = {
    name = "Master",
    description = "Lightning fast execution",
    round_time_ms = 4000, -- 4 seconds
    hint_delay_ms = nil,
    show_hints = false,
    order = 7,
  },
}

--- Get level definition
---@param level string Level name
---@return table|nil Level definition
function M.get(level)
  return M.levels[level]
end

--- Get next level
---@param current string Current level name
---@return string|nil Next level name
function M.next(current)
  for i, level in ipairs(M.order) do
    if level == current and i < #M.order then
      return M.order[i + 1]
    end
  end
  return nil
end

--- Get previous level
---@param current string Current level name
---@return string|nil Previous level name
function M.previous(current)
  for i, level in ipairs(M.order) do
    if level == current and i > 1 then
      return M.order[i - 1]
    end
  end
  return nil
end

--- Check if level exists
---@param level string Level name
---@return boolean
function M.exists(level)
  return M.levels[level] ~= nil
end

--- Get level index (1-based)
---@param level string Level name
---@return number
function M.get_index(level)
  for i, l in ipairs(M.order) do
    if l == level then
      return i
    end
  end
  return 0
end

--- Get level by index
---@param index number 1-based index
---@return string|nil Level name
function M.get_by_index(index)
  return M.order[index]
end

--- Get all levels for display
---@return table[] { name, display_name, description }
function M.get_all()
  local result = {}
  for _, level_name in ipairs(M.order) do
    local level = M.levels[level_name]
    table.insert(result, {
      name = level_name,
      display_name = level.name,
      description = level.description,
      round_time_ms = level.round_time_ms,
    })
  end
  return result
end

--- Get level count
---@return number
function M.count()
  return #M.order
end

return M
