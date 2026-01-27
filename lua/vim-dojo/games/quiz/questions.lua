-- vim-dojo/games/quiz/questions.lua
-- Question database for Vim knowledge quizzes

local M = {}

M.questions = {
  ---------------------------------------------------------------------------
  -- NAVIGATION (~25 questions)
  ---------------------------------------------------------------------------
  navigation = {
    -- 1
    {
      id = "nav_01",
      question = "What does 'w' do?",
      question_type = "multiple_choice",
      choices = {
        "Move to end of current word",
        "Move to start of next word",
        "Move to start of previous word",
        "Delete a word",
      },
      correct_index = 2,
      explanation = "'w' moves the cursor forward to the beginning of the next word.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 2
    {
      id = "nav_02",
      question = "What does '0' do?",
      question_type = "multiple_choice",
      choices = {
        "Move to end of line",
        "Move to first non-blank character",
        "Move to start of line (column 0)",
        "Delete to start of line",
      },
      correct_index = 3,
      explanation = "'0' moves the cursor to the very first column of the current line.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 3
    {
      id = "nav_03",
      question = "How do you move to the end of the current line?",
      question_type = "type_command",
      correct_answers = { "$" },
      explanation = "'$' moves the cursor to the end of the current line.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 4
    {
      id = "nav_04",
      question = "How do you move to the first non-blank character of the line?",
      question_type = "type_command",
      correct_answers = { "^" },
      explanation = "'^' moves to the first non-blank (non-whitespace) character on the line.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 5
    {
      id = "nav_05",
      question = "How do you move to the last line of the file?",
      question_type = "type_command",
      correct_answers = { "G" },
      explanation = "'G' moves the cursor to the last line of the file.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 6
    {
      id = "nav_06",
      question = "How do you move to the first line of the file?",
      question_type = "type_command",
      correct_answers = { "gg" },
      explanation = "'gg' moves the cursor to the first line of the file.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 7
    {
      id = "nav_07",
      question = "What does '{' do?",
      question_type = "multiple_choice",
      choices = {
        "Move to matching brace",
        "Move to start of current paragraph",
        "Move to previous paragraph boundary",
        "Indent current block",
      },
      correct_index = 3,
      explanation = "'{' jumps backward to the previous blank line (paragraph boundary).",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 8
    {
      id = "nav_08",
      question = "What does '}' do?",
      question_type = "multiple_choice",
      choices = {
        "Move to matching brace",
        "Move to end of current paragraph",
        "Move to next paragraph boundary",
        "Outdent current block",
      },
      correct_index = 3,
      explanation = "'}' jumps forward to the next blank line (paragraph boundary).",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 9
    {
      id = "nav_09",
      question = "What does '%' do?",
      question_type = "multiple_choice",
      choices = {
        "Move to matching bracket/parenthesis/brace",
        "Move to 50% of file",
        "Execute the last command",
        "Search for the word under cursor",
      },
      correct_index = 1,
      explanation = "'%' jumps to the matching bracket, parenthesis, or brace.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 10
    {
      id = "nav_10",
      question = "What is the difference between 'w' and 'W'?",
      question_type = "multiple_choice",
      choices = {
        "'W' moves backwards, 'w' moves forwards",
        "'w' treats punctuation as word boundaries, 'W' only uses whitespace",
        "'W' deletes a word, 'w' moves to next word",
        "There is no difference",
      },
      correct_index = 2,
      explanation = "'w' moves by words (punctuation counts as boundaries), 'W' moves by WORDS (only whitespace counts).",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 11
    {
      id = "nav_11",
      question = "How do you move to the end of the current word?",
      question_type = "type_command",
      correct_answers = { "e" },
      explanation = "'e' moves the cursor to the end of the current or next word.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 12
    {
      id = "nav_12",
      question = "How do you move backward to the start of the previous word?",
      question_type = "type_command",
      correct_answers = { "b" },
      explanation = "'b' moves backward to the beginning of the previous word.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 13
    {
      id = "nav_13",
      question = "What does Ctrl-d do?",
      question_type = "multiple_choice",
      choices = {
        "Delete current line",
        "Duplicate current line",
        "Scroll down half a page",
        "Go to definition",
      },
      correct_index = 3,
      explanation = "Ctrl-d scrolls the window down by half a page.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 14
    {
      id = "nav_14",
      question = "What does Ctrl-u do?",
      question_type = "multiple_choice",
      choices = {
        "Undo",
        "Scroll up half a page",
        "Uppercase current word",
        "Move to previous change",
      },
      correct_index = 2,
      explanation = "Ctrl-u scrolls the window up by half a page.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 15
    {
      id = "nav_15",
      question = "What does 'zz' do?",
      question_type = "multiple_choice",
      choices = {
        "Save and quit",
        "Center the current line in the window",
        "Fold current section",
        "Redo the last action",
      },
      correct_index = 2,
      explanation = "'zz' scrolls the screen to center the current line vertically in the window.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 16
    {
      id = "nav_16",
      question = "What does 'zt' do?",
      question_type = "multiple_choice",
      choices = {
        "Move cursor to top of screen",
        "Scroll so current line is at the top of the window",
        "Move to the first line of file",
        "Toggle fold under cursor",
      },
      correct_index = 2,
      explanation = "'zt' scrolls the screen so the current line is at the top of the window.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 17
    {
      id = "nav_17",
      question = "What does 'H' do in normal mode?",
      question_type = "multiple_choice",
      choices = {
        "Move cursor left (same as h)",
        "Move cursor to the top of the visible screen",
        "Open help",
        "Go to first line of file",
      },
      correct_index = 2,
      explanation = "'H' moves the cursor to the highest (top) line visible on the screen.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 18
    {
      id = "nav_18",
      question = "What does 'M' do in normal mode?",
      question_type = "multiple_choice",
      choices = {
        "Enter mark mode",
        "Move cursor to the middle of the visible screen",
        "Move to matching bracket",
        "Open marks list",
      },
      correct_index = 2,
      explanation = "'M' moves the cursor to the middle line of the visible screen.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 19
    {
      id = "nav_19",
      question = "What does 'L' do in normal mode?",
      question_type = "multiple_choice",
      choices = {
        "Move cursor right",
        "Move to end of line",
        "Move cursor to the bottom of the visible screen",
        "Load a file",
      },
      correct_index = 3,
      explanation = "'L' moves the cursor to the lowest (bottom) line visible on the screen.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 20
    {
      id = "nav_20",
      question = "How do you jump to line 42?",
      question_type = "type_command",
      correct_answers = { "42G", "42gg", ":42" },
      explanation = "'42G', '42gg', or ':42' all move the cursor to line 42.",
      category = "navigation",
      difficulty = "beginner",
    },
    -- 21
    {
      id = "nav_21",
      question = "What does 'g;' do?",
      question_type = "multiple_choice",
      choices = {
        "Go to previous paragraph",
        "Go to previous change location in the change list",
        "Go to end of line",
        "Repeat the last f/t search",
      },
      correct_index = 2,
      explanation = "'g;' navigates backward through the change list to the previous edit position.",
      category = "navigation",
      difficulty = "advanced",
    },
    -- 22
    {
      id = "nav_22",
      question = "What does Ctrl-o do?",
      question_type = "multiple_choice",
      choices = {
        "Open a new file",
        "Go back in the jump list (older position)",
        "Insert a blank line below",
        "Open fold under cursor",
      },
      correct_index = 2,
      explanation = "Ctrl-o moves backward through the jump list to a previous cursor position.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 23
    {
      id = "nav_23",
      question = "What does Ctrl-i do?",
      question_type = "multiple_choice",
      choices = {
        "Enter insert mode",
        "Indent current line",
        "Go forward in the jump list (newer position)",
        "Show file info",
      },
      correct_index = 3,
      explanation = "Ctrl-i moves forward through the jump list to a newer cursor position.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 24
    {
      id = "nav_24",
      question = "What does 'zb' do?",
      question_type = "multiple_choice",
      choices = {
        "Fold current block",
        "Scroll so current line is at the bottom of the window",
        "Move cursor to bottom of screen",
        "Go to beginning of fold",
      },
      correct_index = 2,
      explanation = "'zb' scrolls the screen so the current line appears at the bottom of the window.",
      category = "navigation",
      difficulty = "intermediate",
    },
    -- 25
    {
      id = "nav_25",
      question = "You are on line 100. What is the fastest way to get to line 1?",
      question_type = "multiple_choice",
      choices = {
        "Press k 99 times",
        "Type 'gg'",
        "Type ':0'",
        "Both 'gg' and ':1' work, but 'gg' is fastest",
      },
      correct_index = 4,
      explanation = "'gg' is the quickest: two keystrokes to reach the first line. ':1<CR>' also works but requires 3+ keystrokes.",
      category = "navigation",
      difficulty = "beginner",
    },
  },

  ---------------------------------------------------------------------------
  -- EDITING (~25 questions)
  ---------------------------------------------------------------------------
  editing = {
    -- 1
    {
      id = "edit_01",
      question = "How do you delete the entire current line?",
      question_type = "type_command",
      correct_answers = { "dd" },
      explanation = "'dd' deletes (cuts) the entire current line.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 2
    {
      id = "edit_02",
      question = "How do you yank (copy) the entire current line?",
      question_type = "type_command",
      correct_answers = { "yy", "Y" },
      explanation = "'yy' yanks (copies) the entire current line.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 3
    {
      id = "edit_03",
      question = "What does 'p' do after yanking a line?",
      question_type = "multiple_choice",
      choices = {
        "Paste before the cursor",
        "Paste above the current line",
        "Paste below the current line",
        "Paste at end of line",
      },
      correct_index = 3,
      explanation = "After yanking a whole line, 'p' pastes it on a new line below the current one.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 4
    {
      id = "edit_04",
      question = "How do you delete from the cursor to the end of the line?",
      question_type = "type_command",
      correct_answers = { "D", "d$" },
      explanation = "'D' or 'd$' deletes from the cursor position to the end of the line.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 5
    {
      id = "edit_05",
      question = "How do you change (delete and enter insert mode) the current word?",
      question_type = "type_command",
      correct_answers = { "ciw", "cw" },
      explanation = "'ciw' changes the inner word (entire word regardless of cursor position). 'cw' changes from cursor to end of word.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 6
    {
      id = "edit_06",
      question = "How do you delete inside double quotes?",
      question_type = "type_command",
      correct_answers = { 'di"' },
      explanation = 'di" uses the "inner quotes" text object to delete everything between the double quotes.',
      category = "editing",
      difficulty = "beginner",
      context = {
        lines = { 'const name = "hello world";' },
        cursor_desc = "cursor on 'h'",
      },
    },
    -- 7
    {
      id = "edit_07",
      question = "What does 'J' do in normal mode?",
      question_type = "multiple_choice",
      choices = {
        "Move cursor down (same as j)",
        "Jump to definition",
        "Join the current line with the line below",
        "Jump to the last edit position",
      },
      correct_index = 3,
      explanation = "'J' joins the current line with the next line, adding a space between them.",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 8
    {
      id = "edit_08",
      question = "What does 'r' followed by a character do?",
      question_type = "multiple_choice",
      choices = {
        "Record a macro",
        "Replace the character under the cursor with the typed character",
        "Redo the last action",
        "Repeat the last substitution",
      },
      correct_index = 2,
      explanation = "'r' replaces the single character under the cursor without entering insert mode.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 9
    {
      id = "edit_09",
      question = "What does 'R' do?",
      question_type = "multiple_choice",
      choices = {
        "Replace a single character",
        "Redo the last action",
        "Enter Replace mode (overtype characters)",
        "Record a macro",
      },
      correct_index = 3,
      explanation = "'R' enters Replace mode where each character you type overwrites the existing one.",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 10
    {
      id = "edit_10",
      question = "What does '.' (dot) do?",
      question_type = "multiple_choice",
      choices = {
        "Move to the end of the sentence",
        "Repeat the last change command",
        "Insert a period",
        "Go to the last edit location",
      },
      correct_index = 2,
      explanation = "The dot command '.' repeats the last change (edit) you made.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 11
    {
      id = "edit_11",
      question = "How do you undo the last change?",
      question_type = "type_command",
      correct_answers = { "u" },
      explanation = "'u' undoes the last change.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 12
    {
      id = "edit_12",
      question = "How do you redo an undone change?",
      question_type = "type_command",
      correct_answers = { "<C-r>", "Ctrl-r", "ctrl-r", "<c-r>" },
      explanation = "Ctrl-r redoes the last undone change.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 13
    {
      id = "edit_13",
      question = "How do you indent the current line one level?",
      question_type = "type_command",
      correct_answers = { ">>" },
      explanation = "'>>' indents the current line by one shiftwidth level.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 14
    {
      id = "edit_14",
      question = "What does '<<' do?",
      question_type = "multiple_choice",
      choices = {
        "Move cursor to start of file",
        "Outdent (unindent) the current line one level",
        "Shift line left by one character",
        "Delete to start of line",
      },
      correct_index = 2,
      explanation = "'<<' removes one level of indentation from the current line.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 15
    {
      id = "edit_15",
      question = "How do you enter insert mode at the beginning of the line (first non-blank)?",
      question_type = "type_command",
      correct_answers = { "I" },
      explanation = "'I' moves the cursor to the first non-blank character and enters insert mode.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 16
    {
      id = "edit_16",
      question = "How do you enter insert mode at the end of the line?",
      question_type = "type_command",
      correct_answers = { "A" },
      explanation = "'A' appends text at the end of the current line (enters insert mode after the last character).",
      category = "editing",
      difficulty = "beginner",
    },
    -- 17
    {
      id = "edit_17",
      question = "How do you open a new line below the cursor and enter insert mode?",
      question_type = "type_command",
      correct_answers = { "o" },
      explanation = "'o' opens a new line below the cursor and enters insert mode.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 18
    {
      id = "edit_18",
      question = "What does 'O' (capital O) do?",
      question_type = "multiple_choice",
      choices = {
        "Open a new line above and enter insert mode",
        "Open a new line below and enter insert mode",
        "Open a file",
        "Overwrite mode",
      },
      correct_index = 1,
      explanation = "'O' opens a new line above the cursor and enters insert mode.",
      category = "editing",
      difficulty = "beginner",
    },
    -- 19
    {
      id = "edit_19",
      question = "What does 'dap' do?",
      question_type = "multiple_choice",
      choices = {
        "Delete a parenthesized block",
        "Delete around paragraph (including surrounding blank lines)",
        "Delete a pattern match",
        "Delete all in page",
      },
      correct_index = 2,
      explanation = "'dap' deletes 'around paragraph' -- the paragraph text plus any surrounding blank lines.",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 20
    {
      id = "edit_20",
      question = "What does 'ci(' do when the cursor is inside parentheses?",
      question_type = "multiple_choice",
      choices = {
        "Copy inside parentheses",
        "Change (delete and enter insert mode) the text inside the parentheses",
        "Cut inside parentheses",
        "Comment inside parentheses",
      },
      correct_index = 2,
      explanation = "'ci(' deletes everything inside the parentheses and enters insert mode.",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 21
    {
      id = "edit_21",
      question = "What is the difference between 'diw' and 'daw'?",
      question_type = "multiple_choice",
      choices = {
        "'diw' deletes the word, 'daw' deletes the word plus surrounding whitespace",
        "'daw' deletes the word, 'diw' deletes the word plus surrounding whitespace",
        "'diw' deletes inside word, 'daw' deletes all words",
        "There is no difference",
      },
      correct_index = 1,
      explanation = "'diw' deletes just the word (inner). 'daw' deletes the word and adjacent whitespace (around).",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 22
    {
      id = "edit_22",
      question = "How do you delete an entire function call including parentheses: foo(bar, baz)?",
      question_type = "type_command",
      correct_answers = { "da(", "da)", "dab" },
      explanation = "'da(' or 'da)' or 'dab' deletes 'around parentheses' including the parens themselves. (Cursor must be inside.)",
      category = "editing",
      difficulty = "intermediate",
      context = {
        lines = { "result = foo(bar, baz)" },
        cursor_desc = "cursor on 'bar'",
      },
    },
    -- 23
    {
      id = "edit_23",
      question = "What does 'C' do?",
      question_type = "multiple_choice",
      choices = {
        "Copy the current line",
        "Change (delete and insert) from cursor to end of line",
        "Comment the current line",
        "Close the current buffer",
      },
      correct_index = 2,
      explanation = "'C' is equivalent to 'c$' -- it deletes from the cursor to end of line and enters insert mode.",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 24
    {
      id = "edit_24",
      question = "What does 'xp' do?",
      question_type = "multiple_choice",
      choices = {
        "Delete and paste (swap two characters)",
        "Extract and push (version control)",
        "Exit and print",
        "Execute previous command",
      },
      correct_index = 1,
      explanation = "'x' deletes the character under cursor, 'p' pastes it after -- effectively swapping two characters.",
      category = "editing",
      difficulty = "intermediate",
    },
    -- 25
    {
      id = "edit_25",
      question = "How do you yank (copy) from the cursor to the end of the line?",
      question_type = "type_command",
      correct_answers = { "y$", "Y" },
      explanation = "'y$' yanks from cursor to end of line. In many Vim configs 'Y' is remapped to 'y$' as well.",
      category = "editing",
      difficulty = "beginner",
    },
  },

  ---------------------------------------------------------------------------
  -- SEARCH (~15 questions)
  ---------------------------------------------------------------------------
  search = {
    -- 1
    {
      id = "srch_01",
      question = "What does 'f' followed by a character do?",
      question_type = "multiple_choice",
      choices = {
        "Find and replace the character",
        "Move cursor forward to the next occurrence of the character on the current line",
        "Search the entire file for the character",
        "Fold the section starting with that character",
      },
      correct_index = 2,
      explanation = "'f{char}' finds the next occurrence of {char} on the current line and moves the cursor to it.",
      category = "search",
      difficulty = "beginner",
    },
    -- 2
    {
      id = "srch_02",
      question = "What does 'F' followed by a character do?",
      question_type = "multiple_choice",
      choices = {
        "Move cursor backward to the previous occurrence of the character on the line",
        "Move cursor forward to the character",
        "Find all occurrences in the file",
        "Filter lines containing the character",
      },
      correct_index = 1,
      explanation = "'F{char}' searches backward on the current line for {char}.",
      category = "search",
      difficulty = "beginner",
    },
    -- 3
    {
      id = "srch_03",
      question = "What does 't' followed by a character do?",
      question_type = "multiple_choice",
      choices = {
        "Move to the character (same as f)",
        "Move to one character before the next occurrence on the line",
        "Move to the top of the file",
        "Toggle the character's case",
      },
      correct_index = 2,
      explanation = "'t{char}' moves the cursor to the character just before (till) the next occurrence of {char}.",
      category = "search",
      difficulty = "intermediate",
    },
    -- 4
    {
      id = "srch_04",
      question = "What does ';' do after an f/t command?",
      question_type = "multiple_choice",
      choices = {
        "Enter command mode",
        "Repeat the last f/F/t/T search in the same direction",
        "Go to end of statement",
        "Insert a semicolon",
      },
      correct_index = 2,
      explanation = "';' repeats the last f, F, t, or T search in the same direction.",
      category = "search",
      difficulty = "intermediate",
    },
    -- 5
    {
      id = "srch_05",
      question = "What does ',' do after an f/t command?",
      question_type = "multiple_choice",
      choices = {
        "Repeat the last f/F/t/T search in the opposite direction",
        "Go to the previous search result",
        "Insert a comma",
        "Toggle between forward/backward search",
      },
      correct_index = 1,
      explanation = "',' repeats the last f/F/t/T search in the reverse direction.",
      category = "search",
      difficulty = "intermediate",
    },
    -- 6
    {
      id = "srch_06",
      question = "How do you search forward for a pattern in the file?",
      question_type = "type_command",
      correct_answers = { "/", "/pattern" },
      explanation = "Type '/' followed by a pattern then <Enter> to search forward in the file.",
      category = "search",
      difficulty = "beginner",
    },
    -- 7
    {
      id = "srch_07",
      question = "How do you search backward for a pattern in the file?",
      question_type = "type_command",
      correct_answers = { "?", "?pattern" },
      explanation = "Type '?' followed by a pattern then <Enter> to search backward in the file.",
      category = "search",
      difficulty = "beginner",
    },
    -- 8
    {
      id = "srch_08",
      question = "After searching with /, how do you jump to the next match?",
      question_type = "type_command",
      correct_answers = { "n" },
      explanation = "'n' repeats the last search in the same direction.",
      category = "search",
      difficulty = "beginner",
    },
    -- 9
    {
      id = "srch_09",
      question = "After searching, how do you jump to the previous match (reverse direction)?",
      question_type = "type_command",
      correct_answers = { "N" },
      explanation = "'N' repeats the last search in the opposite direction.",
      category = "search",
      difficulty = "beginner",
    },
    -- 10
    {
      id = "srch_10",
      question = "What does '*' do?",
      question_type = "multiple_choice",
      choices = {
        "Multiply the current number",
        "Search forward for the exact word under the cursor",
        "Mark the current position",
        "Open a wildcard menu",
      },
      correct_index = 2,
      explanation = "'*' searches forward for the whole word under the cursor.",
      category = "search",
      difficulty = "intermediate",
    },
    -- 11
    {
      id = "srch_11",
      question = "What does '#' do?",
      question_type = "multiple_choice",
      choices = {
        "Comment the current line",
        "Search backward for the exact word under the cursor",
        "Go to alternate file",
        "Show word count",
      },
      correct_index = 2,
      explanation = "'#' searches backward for the whole word under the cursor.",
      category = "search",
      difficulty = "intermediate",
    },
    -- 12
    {
      id = "srch_12",
      question = "What does ':s/foo/bar/' do?",
      question_type = "multiple_choice",
      choices = {
        "Replace all occurrences of 'foo' with 'bar' in the file",
        "Replace the first occurrence of 'foo' with 'bar' on the current line",
        "Search for 'foo' and 'bar'",
        "Swap 'foo' and 'bar' globally",
      },
      correct_index = 2,
      explanation = "':s/foo/bar/' substitutes the first occurrence of 'foo' with 'bar' on the current line only.",
      category = "search",
      difficulty = "intermediate",
    },
    -- 13
    {
      id = "srch_13",
      question = "How do you replace all occurrences of 'foo' with 'bar' on the current line?",
      question_type = "type_command",
      correct_answers = { ":s/foo/bar/g" },
      explanation = "':s/foo/bar/g' replaces all occurrences on the current line. The 'g' flag means global (all matches on the line).",
      category = "search",
      difficulty = "intermediate",
    },
    -- 14
    {
      id = "srch_14",
      question = "How do you replace all occurrences of 'foo' with 'bar' in the entire file?",
      question_type = "type_command",
      correct_answers = { ":%s/foo/bar/g" },
      explanation = "':%s/foo/bar/g' performs substitution across all lines (%) with the global flag (g).",
      category = "search",
      difficulty = "intermediate",
    },
    -- 15
    {
      id = "srch_15",
      question = "Given the line 'foo_bar_baz', cursor on 'f', what is the fastest way to move to 'b' in 'baz'?",
      question_type = "multiple_choice",
      choices = {
        "Type 'fb'",
        "Type '2fb'",
        "Type 'fb;' (f-b then semicolon)",
        "Both '2fb' and 'fb;' work, but '2fb' is fewer keystrokes",
      },
      correct_index = 4,
      explanation = "'2fb' jumps to the second 'b' on the line in 3 keystrokes. 'fb;' also works but uses 3 keystrokes plus the semicolon.",
      category = "search",
      difficulty = "intermediate",
    },
  },

  ---------------------------------------------------------------------------
  -- ADVANCED (~20 questions)
  ---------------------------------------------------------------------------
  advanced = {
    -- 1
    {
      id = "adv_01",
      question = "How do you enter character-wise visual mode?",
      question_type = "type_command",
      correct_answers = { "v" },
      explanation = "'v' enters character-wise visual mode for selecting text character by character.",
      category = "advanced",
      difficulty = "beginner",
    },
    -- 2
    {
      id = "adv_02",
      question = "How do you enter line-wise visual mode?",
      question_type = "type_command",
      correct_answers = { "V" },
      explanation = "'V' enters line-wise visual mode, selecting entire lines at a time.",
      category = "advanced",
      difficulty = "beginner",
    },
    -- 3
    {
      id = "adv_03",
      question = "How do you enter block-wise (column) visual mode?",
      question_type = "type_command",
      correct_answers = { "<C-v>", "Ctrl-v", "ctrl-v", "<c-v>" },
      explanation = "Ctrl-v enters block-wise visual mode for selecting rectangular blocks of text.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 4
    {
      id = "adv_04",
      question = "In visual block mode (Ctrl-v), you select a column across 5 lines. What does 'I' then typing 'hello' then Escape do?",
      question_type = "multiple_choice",
      choices = {
        "Inserts 'hello' on only the first line",
        "Inserts 'hello' at the beginning of each of the 5 selected lines",
        "Replaces the selection with 'hello'",
        "Nothing -- 'I' is not valid in visual block mode",
      },
      correct_index = 2,
      explanation = "In visual block mode, 'I' inserts text at the start of the block on every selected line.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 5
    {
      id = "adv_05",
      question = "How do you start recording a macro into register 'a'?",
      question_type = "type_command",
      correct_answers = { "qa" },
      explanation = "'qa' starts recording a macro into register 'a'. Press 'q' again to stop recording.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 6
    {
      id = "adv_06",
      question = "How do you play back a macro stored in register 'a'?",
      question_type = "type_command",
      correct_answers = { "@a" },
      explanation = "'@a' executes the macro stored in register 'a'.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 7
    {
      id = "adv_07",
      question = "What does '@@' do?",
      question_type = "multiple_choice",
      choices = {
        "Record a macro into the default register",
        "Replay the last executed macro",
        "Play macro 'a' twice",
        "Show all recorded macros",
      },
      correct_index = 2,
      explanation = "'@@' replays the most recently executed macro.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 8
    {
      id = "adv_08",
      question = "How do you run a macro in register 'a' 10 times?",
      question_type = "type_command",
      correct_answers = { "10@a" },
      explanation = "'10@a' executes the macro in register 'a' ten times.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 9
    {
      id = "adv_09",
      question = "What does '\"ay' do before a yank command?",
      question_type = "multiple_choice",
      choices = {
        "Yank into register 'a'",
        "Append to register 'a'",
        "Yank the letter 'a'",
        "Yank all text",
      },
      correct_index = 1,
      explanation = "'\"a' specifies register 'a', so '\"ay{motion}' yanks text into register 'a'.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 10
    {
      id = "adv_10",
      question = "What is register '0' used for?",
      question_type = "multiple_choice",
      choices = {
        "The black hole register (discards text)",
        "The last yanked text (yank register)",
        "The system clipboard",
        "The last search pattern",
      },
      correct_index = 2,
      explanation = "Register '0' always holds the most recently yanked text, even if you delete something afterward.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 11
    {
      id = "adv_11",
      question = "What register holds the system clipboard?",
      question_type = "multiple_choice",
      choices = {
        "Register '0'",
        "Register '*'",
        "Register '+'",
        "Both '+' and '*' can access the system clipboard",
      },
      correct_index = 4,
      explanation = "Register '+' is the system clipboard and '*' is the primary selection. On many systems both access the clipboard.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 12
    {
      id = "adv_12",
      question = "How do you set a mark named 'a' at the current cursor position?",
      question_type = "type_command",
      correct_answers = { "ma" },
      explanation = "'ma' sets mark 'a' at the current cursor position.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 12b (extra type_command)
    {
      id = "adv_12b",
      question = "How do you jump to the exact position (line and column) of mark 'a'?",
      question_type = "type_command",
      correct_answers = { "`a" },
      explanation = "`a (backtick a) jumps to the exact line and column of mark 'a'.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 13
    {
      id = "adv_13",
      question = "What is the difference between `'a` (single quote) and `` `a `` (backtick) for jumping to a mark?",
      question_type = "multiple_choice",
      choices = {
        "They are exactly the same",
        "'a jumps to the line of mark a; `a jumps to the exact line and column",
        "'a jumps to the column, `a jumps to the line",
        "'a is for global marks, `a is for local marks",
      },
      correct_index = 2,
      explanation = "Single quote (') jumps to the first non-blank character of the marked line. Backtick (`) jumps to the exact position (line and column).",
      category = "advanced",
      difficulty = "advanced",
    },
    -- 14
    {
      id = "adv_14",
      question = "What does 'gd' do?",
      question_type = "multiple_choice",
      choices = {
        "Go to the global definition of the word under cursor",
        "Go to the local declaration of the word under cursor",
        "Go down one paragraph",
        "Delete to end of file",
      },
      correct_index = 2,
      explanation = "'gd' jumps to the local declaration of the variable under the cursor within the current function.",
      category = "advanced",
      difficulty = "advanced",
    },
    -- 15
    {
      id = "adv_15",
      question = "What does 'gf' do?",
      question_type = "multiple_choice",
      choices = {
        "Go to the file whose path is under the cursor",
        "Go forward one page",
        "Go to the first line",
        "Format the file",
      },
      correct_index = 1,
      explanation = "'gf' opens the file whose name or path is under the cursor.",
      category = "advanced",
      difficulty = "advanced",
    },
    -- 16
    {
      id = "adv_16",
      question = "What does 'gu' followed by a motion do?",
      question_type = "multiple_choice",
      choices = {
        "Go up by the motion amount",
        "Undo the motion",
        "Make the text covered by the motion lowercase",
        "Guess the next completion",
      },
      correct_index = 3,
      explanation = "'gu{motion}' converts the text covered by the motion to lowercase.",
      category = "advanced",
      difficulty = "advanced",
    },
    -- 17
    {
      id = "adv_17",
      question = "What does 'gU' followed by a motion do?",
      question_type = "multiple_choice",
      choices = {
        "Make the text covered by the motion uppercase",
        "Undo globally",
        "Move up in the buffer",
        "Go to the URL under cursor",
      },
      correct_index = 1,
      explanation = "'gU{motion}' converts the text covered by the motion to uppercase.",
      category = "advanced",
      difficulty = "advanced",
    },
    -- 18
    {
      id = "adv_18",
      question = "What does '~' do on a character in normal mode?",
      question_type = "multiple_choice",
      choices = {
        "Delete the character",
        "Toggle the case of the character under the cursor",
        "Move to the home directory",
        "Start a shell command",
      },
      correct_index = 2,
      explanation = "'~' toggles the case (upper/lower) of the character under the cursor and advances to the next character.",
      category = "advanced",
      difficulty = "intermediate",
    },
    -- 19
    {
      id = "adv_19",
      question = "What does Ctrl-] do when the cursor is on a tag/keyword?",
      question_type = "multiple_choice",
      choices = {
        "Close the current fold",
        "Jump to the definition/tag of the word under cursor",
        "Indent the current block",
        "Exit insert mode",
      },
      correct_index = 2,
      explanation = "Ctrl-] jumps to the definition of the keyword under the cursor using the tags file.",
      category = "advanced",
      difficulty = "advanced",
    },
    -- 20
    {
      id = "adv_20",
      question = "What does 'q:' do?",
      question_type = "multiple_choice",
      choices = {
        "Quit and save",
        "Open the command-line window with command history",
        "Record a macro into register ':'",
        "Show the last executed commands",
      },
      correct_index = 2,
      explanation = "'q:' opens the command-line window showing your Ex command history, where you can edit and re-run commands.",
      category = "advanced",
      difficulty = "advanced",
    },
  },
}

-- Assign sequential numeric IDs if not present, for exclude tracking
local _all_questions_cache = nil

--- Get all questions as a flat list
---@return table[] All questions
local function get_all()
  if _all_questions_cache then
    return _all_questions_cache
  end
  local all = {}
  for _, category_questions in pairs(M.questions) do
    for _, q in ipairs(category_questions) do
      table.insert(all, q)
    end
  end
  _all_questions_cache = all
  return all
end

--- Get questions by category
---@param category string Category name: "navigation", "editing", "search", "advanced"
---@return table[] Questions in that category
function M.get_by_category(category)
  return M.questions[category] or {}
end

--- Get questions by difficulty level
---@param difficulty string Difficulty: "beginner", "intermediate", "advanced"
---@return table[] Questions matching the difficulty
function M.get_by_difficulty(difficulty)
  local results = {}
  local all = get_all()
  for _, q in ipairs(all) do
    if q.difficulty == difficulty then
      table.insert(results, q)
    end
  end
  return results
end

--- Get random questions
---@param count number Number of questions to return
---@param opts table|nil Options: { category = string, difficulty = string, exclude_ids = string[] }
---@return table[] Selected questions
function M.get_random(count, opts)
  opts = opts or {}

  -- Build pool
  local pool
  if opts.category then
    pool = vim.deepcopy(M.get_by_category(opts.category))
  else
    pool = vim.deepcopy(get_all())
  end

  -- Filter by difficulty
  if opts.difficulty then
    local filtered = {}
    for _, q in ipairs(pool) do
      if q.difficulty == opts.difficulty then
        table.insert(filtered, q)
      end
    end
    pool = filtered
  end

  -- Exclude specific IDs
  if opts.exclude_ids and #opts.exclude_ids > 0 then
    local exclude_set = {}
    for _, id in ipairs(opts.exclude_ids) do
      exclude_set[id] = true
    end
    local filtered = {}
    for _, q in ipairs(pool) do
      if not exclude_set[q.id] then
        table.insert(filtered, q)
      end
    end
    pool = filtered
  end

  -- Shuffle using Fisher-Yates
  for i = #pool, 2, -1 do
    local j = math.random(1, i)
    pool[i], pool[j] = pool[j], pool[i]
  end

  -- Return up to count
  local results = {}
  for i = 1, math.min(count, #pool) do
    table.insert(results, pool[i])
  end

  return results
end

return M
