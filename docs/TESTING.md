# Manual Testing Plan — vim-dojo.nvim Expansion

## Setup

1. Open NeoVim
2. Run `:VimDojo` — verify the menu shows all new categories and games
3. Confirm categories visible: Motion, Search, Text Objects, Visual, Operators, Code, Advanced, Editing, Quiz

---

## Phase 1: Core Games

### 1. operator.change — "Change Artist"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo operator.change` | Game starts, countdown, HUD shows |
| 2 | Read instructions — e.g. "Change `oldName` to `newValue` using `ciw`" | Marked text visible with `>>>oldName<<<` |
| 3 | Position cursor inside the marked word, type `ciw`, type the new value, press `<Esc>` | Round detected as won |
| 4 | Play through 3 rounds | Rounds advance, timer resets each round |
| 5 | Let a round time out | Round shows as lost, session continues |
| 6 | Press `q` to quit | Returns to editor cleanly |

### 2. operator.yank_paste — "Clipboard Juggler"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo operator.yank_paste` | Game starts |
| 2 | Read instructions — e.g. "Yank the marked word and paste at `_____`" | Source marked with `>>>word<<<`, placeholder `_____` visible |
| 3 | Yank source with `yiw` (or `yy` depending on round), navigate to `_____`, paste with `p` | Win detected — placeholder replaced |
| 4 | Play 3 rounds | Different yank types appear at higher rounds |

### 3. search.pattern — "Search & Destroy"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo search.pattern` | 15 lines of code-like text displayed |
| 2 | Read instructions — e.g. "Navigate to `config` on the >>> marked line" | Target word appears multiple times, one line has `>>>` marker |
| 3 | Type `/config<CR>`, press `n` to reach the marked occurrence | Win detected when cursor lands on target word on marked line |
| 4 | Try using `?` for backward search on a later round | Also works |

### 4. search.star — "Word Beacon"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo search.star` | Code with a variable on multiple lines |
| 2 | Cursor starts on one occurrence of the variable | Cursor positioned on the word |
| 3 | Press `*` to jump to next occurrence, `n` if needed | Win when cursor reaches `>>>` marked occurrence |
| 4 | On advanced rounds, try `#` for backward jump | Works correctly |

### 5. motion.paragraph — "Block Hopper"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo motion.paragraph` | 5-7 code blocks separated by blank lines |
| 2 | One block's first line marked with `>>>` | Target clearly visible |
| 3 | Use `}` or `{` to jump between blocks | Win when cursor is on the target row |
| 4 | Verify `}` lands on blank lines between blocks (standard Vim behavior) | Paragraph motions work normally |

### 6. motion.match_bracket — "Bracket Bounce"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo motion.match_bracket` | Nested code with brackets |
| 2 | Cursor starts on a bracket character `(`, `{`, or `[` | Start position on a bracket |
| 3 | Press `%` to jump to matching bracket | Win when cursor lands on the match |
| 4 | Verify works for all bracket types: `()`, `{}`, `[]` | All types recognized |

---

## Phase 2: Advanced Editing Games

### 7. edit.insert_entry — "Entry Point"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo edit.insert_entry` | Code snippet displayed |
| 2 | **A test:** Instructions say "Add `;` at end of line" — press `A;`then`<Esc>` | Win detected (line ends with `;`) |
| 3 | **I test:** Instructions say "Add `- ` at start" — press `I- `then`<Esc>` | Win detected (line starts with `- `) |
| 4 | **o test:** Instructions say "Add line below" — press `o`, type content, `<Esc>` | Win detected (new line exists) |
| 5 | **O test:** Instructions say "Add line above" — press `O`, type content, `<Esc>` | Win detected (new line above) |

### 8. edit.dot_repeat — "Echo Chamber"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo edit.dot_repeat` | 8-12 lines with repeated wrong word (e.g. `var`) |
| 2 | Instructions say "Change all `var` to `const`" | Multiple `var` occurrences highlighted |
| 3 | Navigate to first `var`, type `ciwconst<Esc>` | First occurrence fixed |
| 4 | Type `/var<CR>` then `.` to fix next, repeat `n.` for remaining | Win when ALL occurrences are fixed |
| 5 | Verify partial fix does NOT trigger win | Only all-fixed = win |

### 9. edit.join_replace — "Line Surgeon"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo edit.join_replace` | Code with marked lines |
| 2 | **J test:** Two marked lines → press `J` to join | Win: line count reduced, content joined |
| 3 | **r test:** Typo char marked (e.g. `funcxion`) → press `rt` to fix `x`→`t` | Win: character corrected |
| 4 | **R test:** Placeholder substring → press `R`, type replacement, `<Esc>` | Win: old text gone, new text present |
| 5 | On advanced rounds, **gJ** appears (join without space) | Works correctly |

### 10. visual.block_insert — "Column Commander"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo visual.block_insert` | Multiple lines needing same prefix/suffix |
| 2 | **Prefix test (e.g. add `// `):** `<C-v>jjjI// <Esc>` | All lines get `// ` prefix → win |
| 3 | **Suffix test (e.g. add `;`):** `<C-v>jjj$A;<Esc>` | All lines get `;` suffix → win |
| 4 | Verify the text appears on ALL lines after pressing `<Esc>` | NeoVim block insert applies to all selected lines |

---

## Phase 3: Quiz System

### 11. quiz.navigation — "Navigation Quiz"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo quiz.navigation` | Quiz UI displays in floating window |
| 2 | **Multiple choice question** appears with a/b/c/d options | Question, 4 choices, "Press a, b, c, or d" instruction |
| 3 | Press correct answer key (e.g. `b`) | Feedback: "CORRECT!" + explanation shown |
| 4 | Press wrong answer key | Feedback: "INCORRECT" + correct answer + explanation |
| 5 | After feedback, next question loads automatically | Round advances |
| 6 | Complete 10 rounds | Session summary with grade |

### 12. quiz.editing — "Editing Quiz"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo quiz.editing` | Quiz starts |
| 2 | **Type-command question** appears (e.g. "How do you delete inside quotes?") | Shows "Type your answer:" prompt |
| 3 | Type `di"` then press `<Enter>` | Correct answer detected |
| 4 | Type wrong answer and press `<Enter>` | Shows correct answer and explanation |
| 5 | Verify context code block shows when question has context | Code snippet displayed with cursor description |

### 13. quiz.search — "Search Quiz"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo quiz.search` | Quiz starts with search-category questions |
| 2 | Answer 10 questions | Mix of MC and type-command questions about f/F/t/T, /pattern, *, # etc. |
| 3 | Session ends with grade | Stats displayed |

### 14. quiz.advanced — "Advanced Quiz"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo quiz.advanced` | Questions about macros, marks, registers, visual block |
| 2 | Play through session | Questions cover qa, @a, ma, 'a, gd, gU, etc. |

### 15. quiz.mixed — "Mixed Quiz"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo quiz.mixed` | Questions from all categories |
| 2 | Verify questions span different categories | Not all from one category |
| 3 | No duplicate questions within a session | Each question appears once |

---

## Phase 4: Challenging Games

### 16. advanced.macros — "Macro Machine"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo advanced.macros` | 3-8 lines of repetitive content |
| 2 | Read instructions (e.g. "Wrap each line in `<li>...</li>` tags") | Clear transformation described |
| 3 | On line 1: `qaI<li><Esc>A</li><Esc>j0q` (record macro) | First line transformed |
| 4 | Type `@a` or `4@a` to replay on remaining lines | All lines transform → win |
| 5 | Alternatively, do it manually (slower, harder at expert difficulty) | Still wins if all lines match |
| 6 | Verify all 4 template types work across rounds | CSV→property, add quotes, swap columns, HTML wrap |

### 17. advanced.marks — "Bookmark Blitz"

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo advanced.marks` | ~20 lines of code, cursor near top |
| 2 | Read instructions — "Set mark, jump to line X, remove markers, return" | Target line has `TODO: ` prefix and `<<<FIX` suffix |
| 3 | Type `ma` to set mark at current position | Mark set (invisible) |
| 4 | Navigate to target line (e.g. `14G`) | Cursor on target line |
| 5 | Remove `TODO: ` and `<<<FIX` (e.g. `0dwf<dt<CR>` or similar) | Markers cleaned |
| 6 | Type `'a` to return to mark | Cursor returns near original position |
| 7 | Win triggers when both conditions met: markers gone AND cursor returned | Win detected |
| 8 | Verify NOT winning if only one condition met (edited but didn't return) | No premature win |

---

## Cross-Cutting Tests

### Menu & Navigation

| # | Step | Expected |
|---|------|----------|
| 1 | `:VimDojo` | Menu shows all categories with game counts |
| 2 | Navigate menu and select a new game | Navigate with j/k, categories visible |
| 3 | All 25 games + 5 quizzes listed | 30 total entries |

### HUD & Timer

| # | Step | Expected |
|---|------|----------|
| 1 | Start any game | HUD shows: timer, round X/10, streak, instructions |
| 2 | Timer counts down | Updates every 100ms |
| 3 | Win a round fast | Streak counter increments |
| 4 | Lose a round | Streak resets or goes negative |

### Session Results & Cross-Reference

| # | Step | Expected |
|---|------|----------|
| 1 | Complete a full 10-round drill session with >70% success | Results screen shows grade + "Test your knowledge! Try: quiz.editing" |
| 2 | Complete a quiz session | Results screen shows grade + "Practice what you learned! Try: ..." |
| 3 | Press `r` on results screen | Game replays |
| 4 | Press `m` on results screen | Returns to menu |
| 5 | Press `q` on results screen | Closes window |

### Persistence

| # | Step | Expected |
|---|------|----------|
| 1 | Complete a session of any new game | Session saved |
| 2 | `:VimDojo stats` | Stats include the new game's results |

### Edge Cases

| # | Step | Expected |
|---|------|----------|
| 1 | Press `q` mid-round in any game | Quits cleanly, no errors |
| 2 | Resize terminal window during a game | No crash (UI may not resize) |
| 3 | Start a quiz, let it time out | Round counted as lost, session continues |
| 4 | In type-command quiz, submit empty answer | Treated as wrong answer, shows correct |
| 5 | `:VimDojo reset` then `:VimDojo stats` | Progress cleared |
