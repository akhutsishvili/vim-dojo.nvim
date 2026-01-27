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

  -- Edit games
  local insert_entry = require("vim-dojo.games.edit.insert_entry")
  registry.register("edit.insert_entry", insert_entry.new)

  local dot_repeat = require("vim-dojo.games.edit.dot_repeat")
  registry.register("edit.dot_repeat", dot_repeat.new)

  local join_replace = require("vim-dojo.games.edit.join_replace")
  registry.register("edit.join_replace", join_replace.new)

  -- Visual games (block insert)
  local block_insert = require("vim-dojo.games.visual.block_insert")
  registry.register("visual.block_insert", block_insert.new)

  -- Code games
  local go_function = require("vim-dojo.games.code.go_function")
  registry.register("code.go_function", go_function.new)

  local ts_method = require("vim-dojo.games.code.ts_method")
  registry.register("code.ts_method", ts_method.new)

  -- Advanced games
  local macros = require("vim-dojo.games.advanced.macros")
  registry.register("advanced.macros", macros.new)

  local marks = require("vim-dojo.games.advanced.marks")
  registry.register("advanced.marks", marks.new)

  -- Operator games
  local change = require("vim-dojo.games.operator.change")
  registry.register("operator.change", change.new)

  local yank_paste = require("vim-dojo.games.operator.yank_paste")
  registry.register("operator.yank_paste", yank_paste.new)

  -- Search games (pattern & star)
  local pattern = require("vim-dojo.games.search.pattern")
  registry.register("search.pattern", pattern.new)

  local star = require("vim-dojo.games.search.star")
  registry.register("search.star", star.new)

  -- Motion games (paragraph & bracket match)
  local paragraph = require("vim-dojo.games.motion.paragraph")
  registry.register("motion.paragraph", paragraph.new)

  local match_bracket = require("vim-dojo.games.motion.match_bracket")
  registry.register("motion.match_bracket", match_bracket.new)

  -- Quiz games
  local quiz = require("vim-dojo.games.quiz.init")
  registry.register("quiz.navigation", quiz.new_navigation)
  registry.register("quiz.editing", quiz.new_editing)
  registry.register("quiz.search", quiz.new_search)
  registry.register("quiz.advanced", quiz.new_advanced)
  registry.register("quiz.mixed", quiz.new_mixed)
end

return M
