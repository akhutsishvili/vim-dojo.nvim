-- vim-dojo/games/quiz/input.lua
-- Answer input handling for quiz questions

local window = require("vim-dojo.ui.window")

local M = {}

--- Set up keymaps for multiple choice answer
--- The callback receives the chosen index (1-4)
---@param callback function Called with the selected answer index
function M.setup_multiple_choice(callback)
  local keys = { "a", "b", "c", "d" }
  for i, key in ipairs(keys) do
    window.set_keymap("n", key, function()
      M.cleanup()
      callback(i)
    end, { desc = "Answer " .. key })
  end
end

--- Set up type-command input
--- Makes the input line editable and sets <CR> to capture the typed answer.
--- The callback receives the typed string.
---@param input_line_num number 1-indexed line number containing the input prompt
---@param callback function Called with the answer string
function M.setup_type_command(input_line_num, callback)
  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- Make the buffer modifiable so the player can type
  pcall(vim.api.nvim_buf_set_option, buf, "modifiable", true)

  -- Place cursor on the input line, at the end of the prompt
  local lines = vim.api.nvim_buf_get_lines(buf, input_line_num - 1, input_line_num, false)
  local prompt_text = lines[1] or ""
  local cursor_col = #prompt_text
  window.set_cursor(input_line_num, cursor_col)

  -- Enter insert mode so the player can type right away
  vim.schedule(function()
    -- Verify buffer is still valid before entering insert mode
    if buf and vim.api.nvim_buf_is_valid(buf) then
      vim.cmd("startinsert!")
    end
  end)

  -- Set <CR> in both normal and insert mode to submit the answer
  local function submit()
    -- Read the input line content
    if not buf or not vim.api.nvim_buf_is_valid(buf) then
      return
    end

    -- Exit insert mode first if we are in it
    local mode = vim.api.nvim_get_mode().mode
    if mode == "i" or mode == "ic" then
      vim.cmd("stopinsert")
    end

    local current_lines = vim.api.nvim_buf_get_lines(buf, input_line_num - 1, input_line_num, false)
    local answer_line = current_lines[1] or ""

    -- Extract the answer after the prompt
    local answer = answer_line:match("Type your answer:%s*(.*)")
    if answer then
      answer = vim.trim(answer)
    else
      answer = ""
    end

    M.cleanup()
    callback(answer)
  end

  window.set_keymap("n", "<CR>", submit, { desc = "Submit answer" })
  window.set_keymap("i", "<CR>", submit, { desc = "Submit answer" })
end

--- Clean up quiz keymaps
function M.cleanup()
  local buf = window.get_buf()
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- Remove answer keymaps (both normal and insert mode)
  local normal_keys = { "a", "b", "c", "d", "<CR>" }
  for _, key in ipairs(normal_keys) do
    pcall(vim.api.nvim_buf_del_keymap, buf, "n", key)
  end

  -- Remove insert mode <CR>
  pcall(vim.api.nvim_buf_del_keymap, buf, "i", "<CR>")

  -- Exit insert mode if still in it
  local mode = vim.api.nvim_get_mode().mode
  if mode == "i" or mode == "ic" then
    pcall(vim.cmd, "stopinsert")
  end
end

return M
