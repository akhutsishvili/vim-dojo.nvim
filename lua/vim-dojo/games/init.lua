-- vim-dojo/games/init.lua
-- Game registration loader

local registry = require("vim-dojo.games.registry")

local M = {}

--- Register all built-in games
function M.register_all()
  -- Motion games
  local hjkl = require("vim-dojo.games.motion.hjkl")
  registry.register("motion.hjkl", hjkl.new)

  local word = require("vim-dojo.games.motion.word")
  registry.register("motion.word", word.new)

  local line = require("vim-dojo.games.motion.line")
  registry.register("motion.line", line.new)

  local document = require("vim-dojo.games.motion.document")
  registry.register("motion.document", document.new)

  -- Search games
  local char = require("vim-dojo.games.search.char")
  registry.register("search.char", char.new)

  local char_backward = require("vim-dojo.games.search.char_backward")
  registry.register("search.char_backward", char_backward.new)

  local char_both = require("vim-dojo.games.search.char_both")
  registry.register("search.char_both", char_both.new)

  -- Text object games
  local inner = require("vim-dojo.games.text_objects.inner")
  registry.register("text_objects.inner", inner.new)

  local brackets = require("vim-dojo.games.text_objects.brackets")
  registry.register("text_objects.brackets", brackets.new)

  -- Visual games
  local selection = require("vim-dojo.games.visual.selection")
  registry.register("visual.selection", selection.new)

  local block = require("vim-dojo.games.visual.block")
  registry.register("visual.block", block.new)

  -- Code games
  local go_function = require("vim-dojo.games.code.go_function")
  registry.register("code.go_function", go_function.new)

  local ts_method = require("vim-dojo.games.code.ts_method")
  registry.register("code.ts_method", ts_method.new)
end

return M
