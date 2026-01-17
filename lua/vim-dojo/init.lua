-- vim-dojo/init.lua
-- Main entry point for vim-dojo plugin

local M = {}

-- Plugin version
M.version = "0.1.0"

--- Setup the plugin
---@param opts table|nil User configuration
function M.setup(opts)
  -- Load and configure
  local config = require("vim-dojo.core.config")
  config.setup(opts)

  -- Register all games
  local games = require("vim-dojo.games")
  games.register_all()

  -- Create commands
  M.create_commands()

  -- Set up highlights
  M.setup_highlights()
end

--- Create user commands
function M.create_commands()
  -- Main command to open menu
  vim.api.nvim_create_user_command("VimDojo", function(cmd_opts)
    local args = cmd_opts.args

    if args == "" then
      -- Open menu
      local menu = require("vim-dojo.ui.menu")
      menu.open()
    elseif args == "stats" then
      -- Show stats
      M.show_stats()
    elseif args == "reset" then
      -- Reset progress
      local persistence = require("vim-dojo.progress.persistence")
      persistence.reset()
      vim.notify("[vim-dojo] Progress reset!", vim.log.levels.INFO)
    else
      -- Try to start specific game
      local registry = require("vim-dojo.games.registry")
      if registry.exists(args) then
        local runner = require("vim-dojo.engine.game_runner")
        runner.start_game(args)
      else
        vim.notify("[vim-dojo] Unknown game: " .. args, vim.log.levels.ERROR)
      end
    end
  end, {
    nargs = "?",
    complete = function(arg_lead, cmd_line, cursor_pos)
      local completions = { "stats", "reset" }

      -- Add game names
      local registry = require("vim-dojo.games.registry")
      for _, name in ipairs(registry.get_game_names()) do
        table.insert(completions, name)
      end

      -- Filter by arg_lead
      if arg_lead ~= "" then
        local filtered = {}
        for _, c in ipairs(completions) do
          if c:sub(1, #arg_lead) == arg_lead then
            table.insert(filtered, c)
          end
        end
        return filtered
      end

      return completions
    end,
    desc = "Open Vim Dojo training",
  })

  -- Stats command
  vim.api.nvim_create_user_command("VimDojoStats", function()
    M.show_stats()
  end, {
    desc = "Show Vim Dojo statistics",
  })
end

--- Show statistics in a floating window
function M.show_stats()
  local stats_mod = require("vim-dojo.progress.stats")
  local lines = stats_mod.get_stats_display()

  -- Create buffer
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_buf_set_option(buf, "modifiable", false)
  vim.api.nvim_buf_set_option(buf, "bufhidden", "wipe")

  -- Calculate window size
  local width = 60
  local height = math.min(#lines + 2, math.floor(vim.o.lines * 0.8))

  -- Create window
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " Vim Dojo Stats ",
    title_pos = "center",
  })

  -- Close on q or Escape
  vim.keymap.set("n", "q", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, noremap = true, silent = true })

  vim.keymap.set("n", "<Esc>", function()
    vim.api.nvim_win_close(win, true)
  end, { buffer = buf, noremap = true, silent = true })
end

--- Set up highlight groups
function M.setup_highlights()
  -- Define highlight groups
  local highlights = {
    VimDojoTarget = { fg = "#ff6b6b", bold = true },
    VimDojoSuccess = { fg = "#51cf66", bold = true },
    VimDojoFail = { fg = "#ff6b6b", bold = true },
    VimDojoHint = { fg = "#ffd43b", italic = true },
    VimDojoTimer = { fg = "#74c0fc" },
    VimDojoTimerWarning = { fg = "#ffd43b" },
    VimDojoTimerCritical = { fg = "#ff6b6b", bold = true },
  }

  for name, attrs in pairs(highlights) do
    vim.api.nvim_set_hl(0, name, attrs)
  end
end

--- Quick start a specific game
---@param game_name string Game identifier
---@param difficulty string|nil Difficulty level
function M.play(game_name, difficulty)
  local runner = require("vim-dojo.engine.game_runner")
  runner.start_game(game_name, difficulty)
end

--- Open the menu
function M.menu()
  local menu = require("vim-dojo.ui.menu")
  menu.open()
end

--- Get current version
---@return string
function M.get_version()
  return M.version
end

return M
