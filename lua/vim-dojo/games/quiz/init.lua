-- vim-dojo/games/quiz/init.lua
-- Quiz game constructors for knowledge-testing drills

local base = require("vim-dojo.games.base")
local questions = require("vim-dojo.games.quiz.questions")
local renderer = require("vim-dojo.games.quiz.renderer")
local input = require("vim-dojo.games.quiz.input")

local M = {}

--- Create a quiz game for a specific category
---@param opts table { name, display_name, description, quiz_category, skills }
---@return table Game instance
local function create_quiz(opts)
  local game = base.new_edit_game({
    name = opts.name,
    display_name = opts.display_name,
    description = opts.description,
    category = "quiz",
    skills = opts.skills or {},
    commands_taught = {},
  })

  -- Mark as quiz mode so the engine can detect it
  game.game_mode = "quiz"
  game.quiz_category = opts.quiz_category -- "navigation", "editing", "search", "advanced", "mixed"

  -- Quiz scoring state
  game.quiz_score = 0
  game.quiz_combo = 0
  game.quiz_multiplier = 1.0

  -- Track asked question IDs to avoid repeats within a session
  game.asked_ids = {}

  function game:generate_round(round_num)
    -- Get a random question from the category, avoiding repeats
    local q
    if self.quiz_category == "mixed" then
      local selected = questions.get_random(1, { exclude_ids = self.asked_ids })
      q = selected[1]
    else
      local selected = questions.get_random(1, {
        category = self.quiz_category,
        exclude_ids = self.asked_ids,
      })
      q = selected[1]
    end

    -- Fallback: if all questions exhausted, reset exclusion list
    if not q then
      self.asked_ids = {}
      if self.quiz_category == "mixed" then
        q = questions.get_random(1, {})[1]
      else
        q = questions.get_random(1, { category = self.quiz_category })[1]
      end
    end

    -- Track this question
    if q and q.id then
      table.insert(self.asked_ids, q.id)
    end

    -- Render the question
    local content
    if q.question_type == "multiple_choice" then
      content = renderer.render_multiple_choice(q, round_num, 10, self.quiz_combo)
    else
      content = renderer.render_type_command(q, round_num, 10, self.quiz_combo)
    end

    -- Find input line for type_command questions
    local input_line_num = nil
    if q.question_type == "type_command" then
      input_line_num = renderer.find_input_line(content)
    end

    return {
      content = content,
      start_pos = { row = 1, col = 0 },
      instructions = "Answer the question!",
      question_data = q,
      -- Quiz games use special answer handling, not buffer-change detection
      quiz_mode = true,
      input_line_num = input_line_num,
      -- Answer state (set by input handler)
      answered = false,
      correct = false,
    }
  end

  -- check_win for quiz is called via buffer watchers but the real answer checking
  -- happens through keymaps. When the input handler fires, it sets round_data.answered.
  function game:check_win(buffer_lines, cursor_pos, round_data)
    if round_data.answered then
      return true, round_data.correct and "Correct!" or "Incorrect"
    end
    return false, nil
  end

  --- Check if an answer is correct for the given round
  ---@param answer number|string The player's answer (index for MC, string for type_command)
  ---@param round_data table The round data containing question_data
  ---@return boolean Whether the answer is correct
  function game:check_answer(answer, round_data)
    local q = round_data.question_data
    if q.question_type == "multiple_choice" then
      return answer == q.correct_index
    else
      -- type_command: check against all valid answers (case-sensitive for Vim commands)
      local typed = vim.trim(tostring(answer))
      for _, valid in ipairs(q.correct_answers) do
        if typed == valid then
          return true
        end
      end
      -- Also try case-insensitive for special key notations like <C-r> / <c-r>
      local typed_lower = typed:lower()
      for _, valid in ipairs(q.correct_answers) do
        if typed_lower == valid:lower() then
          return true
        end
      end
      return false
    end
  end

  --- Set up answer input handlers for the current round
  ---@param round_data table The round data from generate_round
  ---@param on_answer function Callback when answer is submitted: function(correct, answer)
  function game:setup_input(round_data, on_answer)
    local q = round_data.question_data

    if q.question_type == "multiple_choice" then
      input.setup_multiple_choice(function(choice_index)
        local correct = self:check_answer(choice_index, round_data)
        round_data.answered = true
        round_data.correct = correct

        -- Update combo
        if correct then
          self.quiz_combo = self.quiz_combo + 1
          self.quiz_score = self.quiz_score + 1
        else
          self.quiz_combo = 0
        end

        if on_answer then
          on_answer(correct, choice_index)
        end
      end)
    else
      -- type_command
      local input_line = round_data.input_line_num
      if input_line then
        input.setup_type_command(input_line, function(typed_answer)
          local correct = self:check_answer(typed_answer, round_data)
          round_data.answered = true
          round_data.correct = correct

          -- Update combo
          if correct then
            self.quiz_combo = self.quiz_combo + 1
            self.quiz_score = self.quiz_score + 1
          else
            self.quiz_combo = 0
          end

          if on_answer then
            on_answer(correct, typed_answer)
          end
        end)
      end
    end
  end

  function game:get_hint(round_data)
    local q = round_data.question_data
    if q.question_type == "multiple_choice" then
      return "Think about what each Vim command does"
    else
      return "Type the exact keystrokes you would use"
    end
  end

  --- Clean up quiz state on game end
  local parent_cleanup = game.cleanup
  function game:cleanup()
    input.cleanup()
    self.quiz_score = 0
    self.quiz_combo = 0
    self.quiz_multiplier = 1.0
    self.asked_ids = {}
    parent_cleanup(self)
  end

  return game
end

--- Create navigation quiz game
---@return table Game instance
function M.new_navigation()
  return create_quiz({
    name = "quiz.navigation",
    display_name = "Navigation Quiz",
    description = "Test your movement command knowledge",
    quiz_category = "navigation",
    skills = { "navigation_knowledge" },
  })
end

--- Create editing quiz game
---@return table Game instance
function M.new_editing()
  return create_quiz({
    name = "quiz.editing",
    display_name = "Editing Quiz",
    description = "Test your editing command knowledge",
    quiz_category = "editing",
    skills = { "editing_knowledge" },
  })
end

--- Create search quiz game
---@return table Game instance
function M.new_search()
  return create_quiz({
    name = "quiz.search",
    display_name = "Search Quiz",
    description = "Test your search command knowledge",
    quiz_category = "search",
    skills = { "search_knowledge" },
  })
end

--- Create advanced quiz game
---@return table Game instance
function M.new_advanced()
  return create_quiz({
    name = "quiz.advanced",
    display_name = "Advanced Quiz",
    description = "Test your advanced Vim knowledge",
    quiz_category = "advanced",
    skills = { "advanced_knowledge" },
  })
end

--- Create mixed quiz game (all categories)
---@return table Game instance
function M.new_mixed()
  return create_quiz({
    name = "quiz.mixed",
    display_name = "Mixed Quiz",
    description = "Questions from all categories",
    quiz_category = "mixed",
    skills = { "general_knowledge" },
  })
end

return M
