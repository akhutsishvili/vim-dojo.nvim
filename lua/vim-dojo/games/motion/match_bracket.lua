-- vim-dojo/games/motion/match_bracket.lua
-- Bracket matching drill - jump to matching bracket using %

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create bracket matching game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "motion.match_bracket",
    display_name = "Bracket Bounce",
    description = "Jump to matching brackets using %",
    category = "motion",
    skills = { "bracket_matching", "code_navigation" },
    commands_taught = { "%" },
  })

  -- Code snippets with nested brackets
  -- Each snippet defines lines and bracket pairs: { open_row, open_col, close_row, close_col }
  local snippet_builders = {
    -- Simple function with braces
    function()
      local name = generator.random_word("identifiers")
      local lines = {
        "function " .. name .. "(x, y) {",
        "  return x + y",
        "}",
      }
      local pairs = {
        { open = { row = 1, col = #("function " .. name) }, close = { row = 1, col = #("function " .. name) + 3 }, char = "(" },
        { open = { row = 1, col = #lines[1] - 1 }, close = { row = 3, col = 0 }, char = "{" },
      }
      return lines, pairs
    end,
    -- If statement with nested parens and braces
    function()
      local var = generator.random_word("identifiers")
      local lines = {
        "if (" .. var .. " > 0) {",
        "  console.log(" .. var .. ")",
        "  " .. var .. " = " .. var .. " - 1",
        "}",
      }
      local paren_open = 3 -- "if ("
      local paren_close = paren_open + #var + 4 -- after " > 0"
      local brace_open = #lines[1] - 1
      local pairs = {
        { open = { row = 1, col = paren_open }, close = { row = 1, col = paren_close }, char = "(" },
        { open = { row = 1, col = brace_open }, close = { row = 4, col = 0 }, char = "{" },
        { open = { row = 2, col = #("  console.log") }, close = { row = 2, col = #lines[2] - 1 }, char = "(" },
      }
      return lines, pairs
    end,
    -- Nested array/object
    function()
      local lines = {
        "const data = {",
        '  items: [1, 2, 3],',
        '  nested: {',
        '    value: (10 + 20)',
        '  }',
        '}',
      }
      local pairs = {
        { open = { row = 1, col = #"const data = " }, close = { row = 6, col = 0 }, char = "{" },
        { open = { row = 2, col = #"  items: " }, close = { row = 2, col = #"  items: [1, 2, 3" }, char = "[" },
        { open = { row = 3, col = #"  nested: " }, close = { row = 5, col = 2 }, char = "{" },
        { open = { row = 4, col = #"    value: " }, close = { row = 4, col = #"    value: (10 + 20" }, char = "(" },
      }
      return lines, pairs
    end,
    -- Function with array return
    function()
      local name = generator.random_word("identifiers")
      local lines = {
        "function " .. name .. "() {",
        "  const arr = [",
        "    { id: 1 },",
        "    { id: 2 },",
        "  ]",
        "  return arr",
        "}",
      }
      local pairs = {
        { open = { row = 1, col = #("function " .. name) }, close = { row = 1, col = #("function " .. name) + 1 }, char = "(" },
        { open = { row = 1, col = #lines[1] - 1 }, close = { row = 7, col = 0 }, char = "{" },
        { open = { row = 2, col = #"  const arr = " }, close = { row = 5, col = 2 }, char = "[" },
        { open = { row = 3, col = 4 }, close = { row = 3, col = #"    { id: 1 " }, char = "{" },
        { open = { row = 4, col = 4 }, close = { row = 4, col = #"    { id: 2 " }, char = "{" },
      }
      return lines, pairs
    end,
    -- Try/catch block
    function()
      local lines = {
        "try {",
        "  fetch(url).then(function(res) {",
        "    return res.json()",
        "  })",
        "} catch (err) {",
        "  log(err)",
        "}",
      }
      local pairs = {
        { open = { row = 1, col = 4 }, close = { row = 5, col = 0 }, char = "{" },
        { open = { row = 2, col = #"  fetch" }, close = { row = 4, col = 3 }, char = "(" },
        { open = { row = 2, col = #"  fetch(url).then" }, close = { row = 4, col = 2 }, char = "(" },
        { open = { row = 2, col = #lines[2] - 1 }, close = { row = 4, col = 2 }, char = "{" },
        { open = { row = 5, col = #"} catch " }, close = { row = 5, col = #"} catch (err" }, char = "(" },
        { open = { row = 5, col = #lines[5] - 1 }, close = { row = 7, col = 0 }, char = "{" },
      }
      return lines, pairs
    end,
  }

  function game:generate_round(round_num)
    -- Pick a random code snippet
    local builder = snippet_builders[math.random(#snippet_builders)]
    local lines, bracket_pairs = builder()

    -- Filter to valid pairs only (verify brackets exist at stated positions)
    local valid_pairs = {}
    for _, bp in ipairs(bracket_pairs) do
      local open_line = lines[bp.open.row]
      local close_line = lines[bp.close.row]
      if open_line and close_line then
        local open_char = open_line:sub(bp.open.col + 1, bp.open.col + 1)
        local matching = { ["("] = ")", ["{"] = "}", ["["] = "]" }
        local close_char = close_line:sub(bp.close.col + 1, bp.close.col + 1)
        if open_char == bp.char and close_char == matching[bp.char] then
          table.insert(valid_pairs, bp)
        end
      end
    end

    -- Fallback if no valid pairs found
    if #valid_pairs == 0 then
      -- Use the simplest snippet
      lines = {
        "function test() {",
        "  return 42",
        "}",
      }
      valid_pairs = {
        { open = { row = 1, col = #"function test" }, close = { row = 1, col = #"function test()" - 1 }, char = "(" },
        { open = { row = 1, col = #lines[1] - 1 }, close = { row = 3, col = 0 }, char = "{" },
      }
    end

    -- Pick a bracket pair
    local pair = valid_pairs[math.random(#valid_pairs)]
    local matching_chars = { ["("] = ")", ["{"] = "}", ["["] = "]" }
    local close_char = matching_chars[pair.char]

    -- Randomly choose: start on open or close bracket
    local start_on_open = math.random() > 0.5
    local start_pos, target_pos

    if start_on_open then
      start_pos = pair.open
      target_pos = pair.close
    else
      start_pos = pair.close
      target_pos = pair.open
    end

    -- Mark the start bracket with a cursor indicator
    local start_line = lines[start_pos.row]
    local start_char = start_line:sub(start_pos.col + 1, start_pos.col + 1)

    -- Mark the target bracket for visibility
    local target_line = lines[target_pos.row]
    local t_col = target_pos.col
    local target_char = target_line:sub(t_col + 1, t_col + 1)
    -- Insert >>> before target bracket
    lines[target_pos.row] = target_line:sub(1, t_col) .. ">>>" .. target_char .. "<<<" .. target_line:sub(t_col + 2)

    -- Adjust target column for the >>> marker
    local adjusted_target_col = t_col + 3 -- The bracket is now after >>>

    -- If start is on the same line as target AND start col is after the marker insertion, adjust
    local adjusted_start_col = start_pos.col
    if start_pos.row == target_pos.row and start_pos.col > t_col then
      adjusted_start_col = start_pos.col + 6 -- account for >>> and <<<
    end

    -- Build direction description
    local from_char = start_on_open and pair.char or close_char
    local to_char = start_on_open and close_char or pair.char

    return {
      content = lines,
      target = { row = target_pos.row, col = adjusted_target_col },
      start_pos = { row = start_pos.row, col = adjusted_start_col },
      from_char = from_char,
      to_char = to_char,
      bracket_type = pair.char,
      instructions = "Press '%' to jump from '" .. from_char .. "' to the matching >>>" .. to_char .. "<<<",
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Find the target row dynamically by looking for the >>>bracket<<< marker
    -- (row index can shift if the HUD re-renders, e.g. when a hint is shown)
    local marker_pattern = ">>>" .. round_data.to_char .. "<<<"
    local target_row = nil
    for i, l in ipairs(buffer_lines) do
      if l:find(marker_pattern, 1, true) then
        target_row = i
        break
      end
    end
    if not target_row then
      return false, nil
    end

    -- Check if cursor is on the target row
    if cursor_pos[1] ~= target_row then
      return false, nil
    end

    -- Accept cursor at the target bracket character within the >>> <<< markers
    local line = buffer_lines[target_row]
    local col_1indexed = cursor_pos[2] + 1
    local marker_pos = line:find(marker_pattern, 1, true)
    if marker_pos then
      local bracket_pos = marker_pos + 3 -- The bracket after >>>
      if col_1indexed >= marker_pos and col_1indexed <= bracket_pos then
        return true, "Bracket matched!"
      end
    end

    return false, nil
  end

  function game:get_hint(round_data)
    return "Place cursor on '" .. round_data.from_char .. "' and press '%' to jump to the matching '" .. round_data.to_char .. "'"
  end

  return game
end

return M
