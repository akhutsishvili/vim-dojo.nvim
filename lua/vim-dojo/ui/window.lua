-- vim-dojo/ui/window.lua
-- Floating window management

local config = require("vim-dojo.core.config")
local events = require("vim-dojo.core.events")

local M = {}

-- Window state
local state = {
  win = nil,
  buf = nil,
  original_buf = nil,
  original_win = nil,
}

--- Calculate window dimensions
---@return table { width, height, row, col }
local function calc_dimensions()
  local ui_config = config.get("ui") or {}
  local width_ratio = ui_config.width_ratio or 0.8
  local height_ratio = ui_config.height_ratio or 0.8

  local width = math.floor(vim.o.columns * width_ratio)
  local height = math.floor(vim.o.lines * height_ratio)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  return {
    width = width,
    height = height,
    row = row,
    col = col,
  }
end

--- Create game buffer
---@return number Buffer handle
local function create_buffer()
  local buf = vim.api.nvim_create_buf(false, true)

  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(buf, "buftype", "nofile")
  vim.api.nvim_buf_set_option(buf, "swapfile", false)
  vim.api.nvim_buf_set_option(buf, "filetype", "vim-dojo")

  -- Disable auto-pair plugins in game buffer
  vim.b[buf].autopairs_enabled = false    -- nvim-autopairs
  vim.b[buf].minipairs_disable = true     -- mini.pairs
  vim.b[buf].autopairs_disable = true     -- generic / pears.nvim

  return buf
end

--- Open the game window
---@param opts table|nil Optional overrides { title, modifiable }
---@return number, number Window handle, buffer handle
function M.open(opts)
  opts = opts or {}

  -- Save original position
  state.original_buf = vim.api.nvim_get_current_buf()
  state.original_win = vim.api.nvim_get_current_win()

  -- Create buffer
  state.buf = create_buffer()

  -- Calculate dimensions
  local dims = calc_dimensions()
  local ui_config = config.get("ui") or {}

  -- Window options
  local win_opts = {
    relative = "editor",
    width = dims.width,
    height = dims.height,
    row = dims.row,
    col = dims.col,
    style = "minimal",
    border = ui_config.border or "rounded",
    title = opts.title or ui_config.title or " Vim Dojo ",
    title_pos = "center",
  }

  -- Create window
  state.win = vim.api.nvim_open_win(state.buf, true, win_opts)

  -- Window settings
  vim.api.nvim_win_set_option(state.win, "wrap", false)
  vim.api.nvim_win_set_option(state.win, "cursorline", true)
  vim.api.nvim_win_set_option(state.win, "number", false)
  vim.api.nvim_win_set_option(state.win, "relativenumber", false)
  vim.api.nvim_win_set_option(state.win, "signcolumn", "no")

  -- Set modifiable based on opts
  if opts.modifiable ~= nil then
    vim.api.nvim_buf_set_option(state.buf, "modifiable", opts.modifiable)
  end

  events.emit(events.events.WINDOW_OPEN, {
    win = state.win,
    buf = state.buf,
  })

  return state.win, state.buf
end

--- Close the game window
function M.close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end

  state.win = nil
  state.buf = nil

  -- Restore original position
  if state.original_win and vim.api.nvim_win_is_valid(state.original_win) then
    vim.api.nvim_set_current_win(state.original_win)
  end

  events.emit(events.events.WINDOW_CLOSE, {})
end

--- Check if window is open
---@return boolean
function M.is_open()
  return state.win ~= nil and vim.api.nvim_win_is_valid(state.win)
end

--- Get current window handle
---@return number|nil
function M.get_win()
  return state.win
end

--- Get current buffer handle
---@return number|nil
function M.get_buf()
  return state.buf
end

--- Set buffer content
---@param lines string[] Lines to set
---@param opts table|nil { modifiable }
function M.set_content(lines, opts)
  opts = opts or {}
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    return
  end

  -- Temporarily make modifiable
  vim.api.nvim_buf_set_option(state.buf, "modifiable", true)
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)

  -- Restore modifiable state
  if opts.modifiable ~= nil then
    vim.api.nvim_buf_set_option(state.buf, "modifiable", opts.modifiable)
  else
    vim.api.nvim_buf_set_option(state.buf, "modifiable", false)
  end
end

--- Get buffer content
---@return string[]
function M.get_content()
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    return {}
  end
  return vim.api.nvim_buf_get_lines(state.buf, 0, -1, false)
end

--- Set cursor position
---@param row number 1-indexed row
---@param col number 0-indexed column
function M.set_cursor(row, col)
  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    return
  end
  vim.api.nvim_win_set_cursor(state.win, { row, col })
end

--- Get cursor position
---@return number, number row (1-indexed), col (0-indexed)
function M.get_cursor()
  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    return 1, 0
  end
  local pos = vim.api.nvim_win_get_cursor(state.win)
  return pos[1], pos[2]
end

--- Set a keymap for the game buffer
---@param mode string Mode (n, i, v, etc.)
---@param lhs string Key sequence
---@param rhs string|function Action
---@param opts table|nil Keymap options
function M.set_keymap(mode, lhs, rhs, opts)
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    return
  end
  opts = vim.tbl_extend("force", { noremap = true, silent = true, buffer = state.buf }, opts or {})
  vim.keymap.set(mode, lhs, rhs, opts)
end

--- Clear all buffer keymaps
function M.clear_keymaps()
  if not state.buf or not vim.api.nvim_buf_is_valid(state.buf) then
    return
  end
  -- Get all buffer-local keymaps and delete them
  for _, mode in ipairs({ "n", "i", "v", "x" }) do
    local maps = vim.api.nvim_buf_get_keymap(state.buf, mode)
    for _, map in ipairs(maps) do
      pcall(vim.api.nvim_buf_del_keymap, state.buf, mode, map.lhs)
    end
  end
end

--- Update window title
---@param title string New title
function M.set_title(title)
  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    return
  end
  vim.api.nvim_win_set_config(state.win, { title = title, title_pos = "center" })
end

--- Get window dimensions
---@return table { width, height }
function M.get_dimensions()
  if not state.win or not vim.api.nvim_win_is_valid(state.win) then
    return { width = 0, height = 0 }
  end
  return {
    width = vim.api.nvim_win_get_width(state.win),
    height = vim.api.nvim_win_get_height(state.win),
  }
end

--- Center text in window
---@param text string Text to center
---@return string Padded text
function M.center_text(text)
  local dims = M.get_dimensions()
  local padding = math.floor((dims.width - #text) / 2)
  if padding > 0 then
    return string.rep(" ", padding) .. text
  end
  return text
end

--- Create empty lines
---@param count number Number of empty lines
---@return string[]
function M.empty_lines(count)
  local lines = {}
  for _ = 1, count do
    table.insert(lines, "")
  end
  return lines
end

return M
