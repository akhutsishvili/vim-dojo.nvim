-- vim-dojo/ui/menu.lua
-- Game selection menu

local window = require("vim-dojo.ui.window")
local registry = require("vim-dojo.games.registry")
local events = require("vim-dojo.core.events")
local config = require("vim-dojo.core.config")
local levels = require("vim-dojo.difficulty.levels")

local M = {}

-- Menu state
local menu = {
  items = {},
  selected = 1,
  scroll_offset = 0,
  difficulty_index = 2,  -- Default to "beginner" (index 2)
  showing_help = false,
}

--- Build menu items from registry
local function build_menu_items()
  local items = {}
  local structure = registry.get_menu_structure()

  for _, category in ipairs(structure) do
    -- Category header
    table.insert(items, {
      type = "header",
      text = "── " .. category.category_name .. " ──",
      category = category.category,
    })

    -- Games in category
    for _, game in ipairs(category.games) do
      table.insert(items, {
        type = "game",
        name = game.name,
        display_name = game.display_name,
        description = game.description,
        commands_taught = game.commands_taught,
      })
    end

    -- Spacing
    table.insert(items, { type = "spacer" })
  end

  return items
end

--- Get current difficulty info
local function get_current_difficulty()
  local level_name = levels.get_by_index(menu.difficulty_index)
  local level = levels.get(level_name)
  return level_name, level
end

-- Forward declaration for render (needed by toggle_help)
local render

--- Render help view for the selected game
local function render_help()
  local selected_item = menu.items[menu.selected]
  if not selected_item or selected_item.type ~= "game" then
    return
  end

  local dims = window.get_dimensions()
  local width = dims.width - 4
  local lines = {}

  -- Title
  table.insert(lines, "")
  table.insert(lines, window.center_text("🥋 " .. selected_item.display_name))
  table.insert(lines, "")

  -- Description
  table.insert(lines, string.rep("─", width))
  table.insert(lines, "")
  if selected_item.description then
    table.insert(lines, window.center_text(selected_item.description))
  end
  table.insert(lines, "")

  -- Commands taught
  local commands = selected_item.commands_taught
  if commands and #commands > 0 then
    table.insert(lines, window.center_text("Commands:"))
    table.insert(lines, "")
    table.insert(lines, window.center_text(table.concat(commands, "  ")))
  end

  -- Footer
  table.insert(lines, "")
  table.insert(lines, string.rep("─", width))
  table.insert(lines, "")
  table.insert(lines, window.center_text("Press ? to go back"))

  window.set_content(lines)
end

--- Toggle between help view and menu
local function toggle_help()
  menu.showing_help = not menu.showing_help
  render()
end

--- Render menu to buffer
render = function()
  if menu.showing_help then
    render_help()
    return
  end

  local dims = window.get_dimensions()
  local lines = {}
  local width = dims.width - 4

  -- Title
  table.insert(lines, "")
  table.insert(lines, window.center_text("🥋 VIM DOJO 🥋"))
  table.insert(lines, window.center_text("Master Vim through practice"))
  table.insert(lines, "")

  -- Difficulty selector
  local level_name, level = get_current_difficulty()
  local time_str = string.format("%.0fs", level.round_time_ms / 1000)
  local difficulty_display = string.format("◀  %s (%s)  ▶", level.name, time_str)
  table.insert(lines, window.center_text("Difficulty: " .. difficulty_display))
  table.insert(lines, window.center_text(level.description))
  table.insert(lines, "")
  table.insert(lines, string.rep("─", width))
  table.insert(lines, "")

  -- Menu items
  local visible_height = dims.height - 10 -- Account for header/footer
  local start_idx = menu.scroll_offset + 1
  local end_idx = math.min(#menu.items, start_idx + visible_height - 1)

  for i = start_idx, end_idx do
    local item = menu.items[i]
    local line = ""

    if item.type == "header" then
      line = "  " .. item.text
    elseif item.type == "game" then
      local prefix = (i == menu.selected) and " ▶ " or "   "
      local suffix = (i == menu.selected) and " ◀" or ""
      line = prefix .. item.display_name .. suffix
    elseif item.type == "spacer" then
      line = ""
    end

    table.insert(lines, line)
  end

  -- Footer
  table.insert(lines, "")
  table.insert(lines, string.rep("─", width))
  table.insert(lines, "")
  table.insert(lines, window.center_text("←/→ Difficulty  │  ↑/↓ Navigate  │  Enter: Start  │  ?: Help  │  q: Quit"))

  -- Show description of selected game
  local selected_item = menu.items[menu.selected]
  if selected_item and selected_item.type == "game" and selected_item.description then
    table.insert(lines, "")
    table.insert(lines, window.center_text(selected_item.description))
  end

  window.set_content(lines)
end

--- Change difficulty left (easier)
local function difficulty_left()
  if menu.difficulty_index > 1 then
    menu.difficulty_index = menu.difficulty_index - 1
    render()
  end
end

--- Change difficulty right (harder)
local function difficulty_right()
  if menu.difficulty_index < levels.count() then
    menu.difficulty_index = menu.difficulty_index + 1
    render()
  end
end

--- Move selection up
local function move_up()
  local start = menu.selected - 1

  -- Find previous selectable item
  for i = start, 1, -1 do
    if menu.items[i].type == "game" then
      menu.selected = i
      -- Adjust scroll if needed
      if i <= menu.scroll_offset then
        menu.scroll_offset = math.max(0, i - 1)
      end
      render()
      return
    end
  end

  -- Wrap to bottom
  for i = #menu.items, menu.selected + 1, -1 do
    if menu.items[i].type == "game" then
      menu.selected = i
      local dims = window.get_dimensions()
      menu.scroll_offset = math.max(0, i - (dims.height - 12))
      render()
      return
    end
  end
end

--- Move selection down
local function move_down()
  local start = menu.selected + 1

  -- Find next selectable item
  for i = start, #menu.items do
    if menu.items[i].type == "game" then
      menu.selected = i
      -- Adjust scroll if needed
      local dims = window.get_dimensions()
      local visible_height = dims.height - 10
      if i > menu.scroll_offset + visible_height then
        menu.scroll_offset = i - visible_height
      end
      render()
      return
    end
  end

  -- Wrap to top
  for i = 1, menu.selected - 1 do
    if menu.items[i].type == "game" then
      menu.selected = i
      menu.scroll_offset = 0
      render()
      return
    end
  end
end

--- Select current item
local function select_item()
  local item = menu.items[menu.selected]
  if item and item.type == "game" then
    local difficulty = levels.get_by_index(menu.difficulty_index)
    events.emit(events.events.MENU_SELECT, {
      game = item.name,
      difficulty = difficulty,
    })
    M.close()

    -- Start the game with selected difficulty
    vim.defer_fn(function()
      local runner = require("vim-dojo.engine.game_runner")
      runner.start_game(item.name, difficulty)
    end, 50)
  end
end

--- Set up menu keymaps
local function setup_keymaps()
  local quit_key = config.get("keymaps.quit") or "q"

  -- Navigation
  window.set_keymap("n", "j", move_down, { desc = "Move down" })
  window.set_keymap("n", "k", move_up, { desc = "Move up" })
  window.set_keymap("n", "<Down>", move_down, { desc = "Move down" })
  window.set_keymap("n", "<Up>", move_up, { desc = "Move up" })

  -- Difficulty selection
  window.set_keymap("n", "h", difficulty_left, { desc = "Easier difficulty" })
  window.set_keymap("n", "l", difficulty_right, { desc = "Harder difficulty" })
  window.set_keymap("n", "<Left>", difficulty_left, { desc = "Easier difficulty" })
  window.set_keymap("n", "<Right>", difficulty_right, { desc = "Harder difficulty" })

  -- Selection
  window.set_keymap("n", "<CR>", select_item, { desc = "Select" })
  window.set_keymap("n", "<Space>", select_item, { desc = "Select" })

  -- Help
  window.set_keymap("n", "?", toggle_help, { desc = "Show game help" })

  -- Quit
  window.set_keymap("n", quit_key, M.close, { desc = "Quit" })
  window.set_keymap("n", "<Esc>", M.close, { desc = "Quit" })
end

--- Open the menu
function M.open()
  -- Build menu items
  menu.items = build_menu_items()
  menu.selected = 1
  menu.scroll_offset = 0
  menu.showing_help = false

  -- Set initial difficulty from config
  local initial_level = config.get("difficulty.initial_level") or "beginner"
  menu.difficulty_index = levels.get_index(initial_level)
  if menu.difficulty_index == 0 then
    menu.difficulty_index = 2  -- Default to beginner
  end

  -- Find first selectable item
  for i, item in ipairs(menu.items) do
    if item.type == "game" then
      menu.selected = i
      break
    end
  end

  -- Open window
  window.open({ title = " Vim Dojo - Select Game " })

  -- Set up keymaps
  setup_keymaps()

  -- Render
  render()
end

--- Close the menu
function M.close()
  window.close()
end

--- Check if menu is open
---@return boolean
function M.is_open()
  return window.is_open()
end

return M
