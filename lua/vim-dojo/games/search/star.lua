-- vim-dojo/games/search/star.lua
-- Star search drill - navigate using * and # word search

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create star search game instance
---@return table Game instance
function M.new()
  local game = base.new_motion_game({
    name = "search.star",
    display_name = "Word Beacon",
    description = "Jump between word occurrences using * and #",
    category = "search",
    skills = { "star_search", "word_navigation" },
    commands_taught = { "*", "#", "n", "N" },
  })

  -- Pseudo-code templates that use a variable name
  local code_templates = {
    function(v) return "const " .. v .. " = getDefault()" end,
    function(v) return "if (" .. v .. " != null) {" end,
    function(v) return "  " .. v .. ".init()" end,
    function(v) return "  process(" .. v .. ")" end,
    function(v) return "  return " .. v end,
    function(v) return "  let result = " .. v .. ".value" end,
    function(v) return "  update(" .. v .. ", options)" end,
    function(v) return "  console.log(" .. v .. ".status)" end,
    function(v) return "function handle(" .. v .. ") {" end,
    function(v) return "  validate(" .. v .. ")" end,
  }

  -- Filler templates (no variable)
  local filler_templates = {
    function() return "  " .. generator.random_sentence(math.random(3, 6), "programming") end,
    function() return "  let " .. generator.random_word("identifiers") .. " = 0" end,
    function() return "  // " .. generator.random_sentence(math.random(3, 5), "common") end,
    function() return "}" end,
    function() return "" end,
    function() return "  try {" end,
    function() return "  } catch (err) {" end,
    function() return "  }" end,
  }

  function game:generate_round(round_num)
    -- Pick a variable name for the star search
    local variables = { "config", "result", "user", "data", "item", "value", "status", "response", "handler", "client" }
    local var_name = variables[math.random(#variables)]

    local total_lines = 12

    -- Number of occurrences based on difficulty
    local num_occurrences
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      num_occurrences = 3
    elseif self.difficulty == "novice" or self.difficulty == "competent" then
      num_occurrences = 4
    else
      num_occurrences = math.random(5, 6)
    end

    -- Pick which lines contain the variable
    local var_lines = {}
    while #var_lines < num_occurrences do
      local line_num = math.random(1, total_lines)
      local already_used = false
      for _, existing in ipairs(var_lines) do
        if existing == line_num then
          already_used = true
          break
        end
      end
      if not already_used then
        table.insert(var_lines, line_num)
      end
    end
    table.sort(var_lines)

    -- Build lines
    local lines = {}
    local var_line_set = {}
    for _, ln in ipairs(var_lines) do
      var_line_set[ln] = true
    end

    for i = 1, total_lines do
      if var_line_set[i] then
        local tmpl = code_templates[math.random(#code_templates)]
        lines[i] = tmpl(var_name)
      else
        -- Filler (ensure no accidental variable match)
        local filler
        repeat
          local tmpl = filler_templates[math.random(#filler_templates)]
          filler = tmpl()
        until not filler:find(var_name, 1, true)
        lines[i] = filler
      end
    end

    -- Pick start occurrence and target occurrence
    local start_idx, target_idx
    if self.difficulty == "tutorial" or self.difficulty == "beginner" then
      -- Target is the next occurrence (one * press)
      start_idx = 1
      target_idx = 2
    elseif self.difficulty == "novice" or self.difficulty == "competent" then
      -- Target is 2-3 hops away
      start_idx = 1
      target_idx = math.min(num_occurrences, math.random(2, 3))
    else
      -- Could require # (backward) or multiple n
      start_idx = math.random(1, num_occurrences)
      repeat
        target_idx = math.random(1, num_occurrences)
      until target_idx ~= start_idx
    end

    local start_row = var_lines[start_idx]
    local target_row = var_lines[target_idx]

    -- Find column of var_name on start and target lines
    local start_col = lines[start_row]:find(var_name, 1, true)
    start_col = start_col and (start_col - 1) or 0

    local target_col = lines[target_row]:find(var_name, 1, true)
    target_col = target_col and (target_col - 1) or 0

    -- Mark the target line
    lines[target_row] = ">>> " .. lines[target_row]
    -- Recalculate target_col after adding marker
    target_col = target_col + 4

    -- Determine direction hint
    local direction
    local hops
    if target_idx > start_idx then
      direction = "forward"
      hops = target_idx - start_idx
    else
      direction = "backward"
      hops = start_idx - target_idx
    end

    return {
      content = lines,
      target = { row = target_row, col = target_col },
      target_row = target_row,
      var_name = var_name,
      start_pos = { row = start_row, col = start_col },
      direction = direction,
      hops = hops,
      num_occurrences = num_occurrences,
      instructions = "Cursor is on '" .. var_name .. "' -> jump " .. direction .. " to the >>> marked occurrence",
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    -- Find the >>> marked line dynamically (its index can shift if the HUD
    -- re-renders, e.g. when a hint is shown mid-round)
    local marked_row = nil
    for i, l in ipairs(buffer_lines) do
      if l:sub(1, 4) == ">>> " then
        marked_row = i
        break
      end
    end
    if not marked_row then
      return false, nil
    end

    -- Check if cursor is on the marked row
    if cursor_pos[1] ~= marked_row then
      return false, nil
    end

    -- Check if cursor is on the variable name
    local line = buffer_lines[marked_row]
    local col_1indexed = cursor_pos[2] + 1
    -- Find all occurrences of var_name on this line
    local pos = 1
    while true do
      local found = line:find(round_data.var_name, pos, true)
      if not found then
        break
      end
      local found_end = found + #round_data.var_name - 1
      if col_1indexed >= found and col_1indexed <= found_end then
        return true, "Beacon found!"
      end
      pos = found + 1
    end

    return false, nil
  end

  function game:get_hint(round_data)
    if round_data.direction == "forward" then
      if round_data.hops == 1 then
        return "Press '*' to jump to the next occurrence of '" .. round_data.var_name .. "'"
      else
        return "Press '*' then 'n' " .. (round_data.hops - 1) .. " time(s) to reach the >>> line"
      end
    else
      if round_data.hops == 1 then
        return "Press '#' to jump to the previous occurrence of '" .. round_data.var_name .. "'"
      else
        return "Press '#' then 'n' " .. (round_data.hops - 1) .. " time(s) to reach the >>> line"
      end
    end
  end

  return game
end

return M
