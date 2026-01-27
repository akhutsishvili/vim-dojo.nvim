-- vim-dojo/games/advanced/marks.lua
-- Bookmark Blitz drill - setting and jumping to marks

local base = require("vim-dojo.games.base")
local generator = require("vim-dojo.content.generator")
local validator = require("vim-dojo.engine.validator")

local M = {}

--- Create marks game instance
---@return table Game instance
function M.new()
  local game = base.new_edit_game({
    name = "advanced.marks",
    display_name = "Bookmark Blitz",
    description = "Set marks, jump to targets, and return using 'a / `a",
    category = "advanced",
    skills = { "marks", "navigation", "set_and_return" },
    commands_taught = { "ma", "'a", "`a", "m{letter}" },
  })

  -- Code-like content to fill the buffer
  local code_blocks = {
    {
      "local config = {",
      '  host = "localhost",',
      "  port = 8080,",
      "  debug = false,",
      "}",
    },
    {
      "function process(data)",
      "  local result = {}",
      "  for k, v in pairs(data) do",
      "    result[k] = transform(v)",
      "  end",
      "  return result",
      "end",
    },
    {
      "-- Initialize modules",
      "local logger = require('logger')",
      "local db = require('database')",
      "local cache = require('cache')",
    },
    {
      "if status == 'ready' then",
      "  start_server()",
      "  logger.info('Server started')",
      "else",
      "  logger.warn('Not ready')",
      "end",
    },
    {
      "local handlers = {",
      "  on_connect = function(client)",
      "    clients[client.id] = client",
      "  end,",
      "  on_disconnect = function(client)",
      "    clients[client.id] = nil",
      "  end,",
      "}",
    },
  }

  --- Build a multi-block buffer of code-like content
  ---@param target_line number Line where the edit target will be placed
  ---@return string[] lines
  local function build_buffer(target_line)
    local lines = {}
    local blocks_used = {}

    -- Shuffle and pick blocks to fill ~18-20 lines
    local available = {}
    for i = 1, #code_blocks do
      available[i] = i
    end

    -- Fisher-Yates shuffle
    for i = #available, 2, -1 do
      local j = math.random(1, i)
      available[i], available[j] = available[j], available[i]
    end

    for _, idx in ipairs(available) do
      local block = code_blocks[idx]
      for _, line in ipairs(block) do
        table.insert(lines, line)
      end
      table.insert(lines, "") -- blank line between blocks
      if #lines >= 18 then
        break
      end
    end

    -- Ensure we have enough lines (pad if needed)
    while #lines < 20 do
      table.insert(lines, generator.random_sentence(math.random(4, 7)))
    end

    return lines
  end

  --- Determine challenge type based on round progression
  ---@param round_num number
  ---@return string "set_and_return"
  local function get_challenge_type(round_num)
    -- All rounds use the set-and-return workflow since we cannot
    -- programmatically pre-set marks from generate_round
    return "set_and_return"
  end

  function game:generate_round(round_num)
    -- Positions: start near top, target edit far down the buffer
    local start_row = math.random(2, 4)
    local target_row = math.random(14, 18)

    local lines = build_buffer(target_row)

    -- The target line gets a marker the player must delete
    -- We place "TODO: " at the start of the target line
    local target_marker = "TODO: "
    local original_target = lines[target_row]
    lines[target_row] = target_marker .. original_target

    -- Mark the target visually with >>> so the player can find it
    -- (placed as a comment after the content won't work, so use a dedicated marker line)
    -- Instead, we use the instructions to tell the player the line number
    -- and add a visual indicator
    lines[target_row] = target_marker .. original_target .. "  <<<FIX"

    -- The expected result: target line has TODO: removed and <<<FIX removed
    local expected_target_line = original_target

    -- Build instruction based on difficulty
    local instruction
    if round_num <= 3 then
      instruction = string.format(
        "Set mark 'a' (ma), go to line %d, delete 'TODO: ' and '<<<FIX', return with 'a",
        target_row
      )
    else
      instruction = string.format(
        "ma -> jump to line %d -> remove markers -> 'a to return",
        target_row
      )
    end

    return {
      content = lines,
      target = nil,
      start_pos = { row = start_row, col = 0 },
      instructions = instruction,
      challenge_type = "set_and_return",
      mark_pos = { row = start_row, col = 0 },
      target_pos = { row = target_row, col = 0 },
      target_row = target_row,
      expected_target_line = expected_target_line,
      target_marker = target_marker,
      original_lines = vim.deepcopy(lines),
      line_count = #lines,
      return_row = start_row,
      -- Tolerance: cursor must be within 2 lines of start to count as "returned"
      return_tolerance = 2,
    }
  end

  function game:check_win(buffer_lines, cursor_pos, round_data)
    local target_row = round_data.target_row
    local expected_line = round_data.expected_target_line

    -- Condition 1: The target line must have the markers removed
    local actual_line = buffer_lines[target_row]
    if not actual_line then
      return false, nil
    end

    -- Check that TODO: prefix is removed
    if actual_line:find("TODO:", 1, true) then
      return false, nil
    end

    -- Check that <<<FIX suffix is removed
    if actual_line:find("<<<FIX", 1, true) then
      return false, nil
    end

    -- Condition 2: The cursor must be back near the original position
    local cursor_row = cursor_pos[1]
    local return_row = round_data.return_row
    local tolerance = round_data.return_tolerance

    if math.abs(cursor_row - return_row) > tolerance then
      return false, nil
    end

    return true, "Mark set and return complete!"
  end

  function game:get_hint(round_data)
    if round_data.challenge_type == "set_and_return" then
      return string.format(
        "1) 'ma' to set mark  2) '%dG' to jump to target  3) edit the line  4) 'a to return",
        round_data.target_row
      )
    end
    return "Use 'ma' to set a mark, then 'a or `a to jump back"
  end

  return game
end

return M
