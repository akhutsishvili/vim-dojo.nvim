-- vim-dojo/games/registry.lua
-- Game type registration and lookup

local base = require("vim-dojo.games.base")
local config = require("vim-dojo.core.config")

local M = {}

-- Registered games storage
-- Structure: { "category.name" = game_factory }
local games = {}

-- Categories for organization
M.categories = {
  motion = {
    name = "Motion",
    description = "Movement and navigation",
    order = 1,
  },
  search = {
    name = "Search",
    description = "Finding text and characters",
    order = 2,
  },
  text_objects = {
    name = "Text Objects",
    description = "Operating on text objects",
    order = 3,
  },
  visual = {
    name = "Visual Mode",
    description = "Selection and visual operations",
    order = 4,
  },
  operator = {
    name = "Operators",
    description = "Change, yank, and paste",
    order = 5,
  },
  code = {
    name = "Code",
    description = "Code-specific navigation",
    order = 6,
  },
  advanced = {
    name = "Advanced",
    description = "Macros, marks, and advanced techniques",
    order = 7,
  },
  edit = {
    name = "Editing",
    description = "Insert, repeat, join, and replace",
    order = 8,
  },
  quiz = {
    name = "Quiz",
    description = "Test your Vim knowledge",
    order = 9,
  },
}

--- Register a game
---@param name string Full game name (e.g., "motion.hjkl")
---@param factory function Factory function that returns a game instance
function M.register(name, factory)
  -- Validate factory produces valid game
  local test_game = factory()
  local valid, err = base.validate(test_game)
  if not valid then
    error(string.format("Invalid game '%s': %s", name, err))
  end

  games[name] = factory
end

--- Get a game instance
---@param name string Game name
---@return table|nil Game instance
function M.get(name)
  local factory = games[name]
  if not factory then
    return nil
  end
  return factory()
end

--- Check if a game exists
---@param name string Game name
---@return boolean
function M.exists(name)
  return games[name] ~= nil
end

--- Get all registered games
---@return table { name = game_info, ... }
function M.list_all()
  local list = {}
  for name, factory in pairs(games) do
    local game = factory()
    list[name] = game:get_info()
  end
  return list
end

--- Get enabled games (filtered by config)
---@return table { name = game_info, ... }
function M.list_enabled()
  local all = M.list_all()
  local enabled = {}

  for name, info in pairs(all) do
    if config.is_game_enabled(name) then
      enabled[name] = info
    end
  end

  return enabled
end

--- Get games by category
---@param category string Category name
---@return table { name = game_info, ... }
function M.list_by_category(category)
  local all = M.list_enabled()
  local filtered = {}

  for name, info in pairs(all) do
    if info.category == category then
      filtered[name] = info
    end
  end

  return filtered
end

--- Get game names as sorted list
---@return string[] Sorted game names
function M.get_game_names()
  local names = {}
  for name, _ in pairs(games) do
    if config.is_game_enabled(name) then
      table.insert(names, name)
    end
  end
  table.sort(names)
  return names
end

--- Get games organized by category for menu
---@return table[] { category, games = { name, display_name, description } }
function M.get_menu_structure()
  local structure = {}
  local enabled = M.list_enabled()

  -- Group by category
  local by_category = {}
  for name, info in pairs(enabled) do
    local cat = info.category
    by_category[cat] = by_category[cat] or {}
    table.insert(by_category[cat], {
      name = name,
      display_name = info.display_name,
      description = info.description,
      commands_taught = info.commands_taught,
    })
  end

  -- Sort categories by order
  local sorted_cats = {}
  for cat, _ in pairs(by_category) do
    table.insert(sorted_cats, cat)
  end
  table.sort(sorted_cats, function(a, b)
    local order_a = M.categories[a] and M.categories[a].order or 99
    local order_b = M.categories[b] and M.categories[b].order or 99
    return order_a < order_b
  end)

  -- Build structure
  for _, cat in ipairs(sorted_cats) do
    local cat_info = M.categories[cat] or { name = cat, description = "" }
    local games_list = by_category[cat]

    -- Sort games within category
    table.sort(games_list, function(a, b)
      return a.name < b.name
    end)

    table.insert(structure, {
      category = cat,
      category_name = cat_info.name,
      category_desc = cat_info.description,
      games = games_list,
    })
  end

  return structure
end

--- Get total game count
---@return number
function M.count()
  local count = 0
  for _ in pairs(games) do
    count = count + 1
  end
  return count
end

--- Get enabled game count
---@return number
function M.count_enabled()
  local count = 0
  for name in pairs(games) do
    if config.is_game_enabled(name) then
      count = count + 1
    end
  end
  return count
end

return M
