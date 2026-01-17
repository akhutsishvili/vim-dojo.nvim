-- plugin/vim-dojo.lua
-- Auto-loads vim-dojo when NeoVim starts (for non-lazy.nvim users)

if vim.g.loaded_vim_dojo then
  return
end
vim.g.loaded_vim_dojo = 1

-- Create commands immediately so they're available before setup()
vim.api.nvim_create_user_command("VimDojo", function(opts)
  require("vim-dojo").setup()
  if opts.args == "" then
    require("vim-dojo.ui.menu").open()
  elseif opts.args == "stats" then
    require("vim-dojo").show_stats()
  elseif opts.args == "reset" then
    require("vim-dojo.progress.persistence").reset()
    vim.notify("[vim-dojo] Progress reset!", vim.log.levels.INFO)
  else
    local registry = require("vim-dojo.games.registry")
    if registry.exists(opts.args) then
      require("vim-dojo.engine.game_runner").start_game(opts.args)
    else
      vim.notify("[vim-dojo] Unknown game: " .. opts.args, vim.log.levels.ERROR)
    end
  end
end, {
  nargs = "?",
  complete = function(arg_lead)
    require("vim-dojo").setup()
    local completions = { "stats", "reset" }
    local registry = require("vim-dojo.games.registry")
    for _, name in ipairs(registry.get_game_names()) do
      table.insert(completions, name)
    end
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

vim.api.nvim_create_user_command("VimDojoStats", function()
  require("vim-dojo").setup()
  require("vim-dojo").show_stats()
end, {
  desc = "Show Vim Dojo statistics",
})
