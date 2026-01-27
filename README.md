# vim-dojo.nvim

A gamified NeoVim learning plugin for mastering Vim motions, text objects, and editing commands through timed drills.

## Features

- **29 Training Games** across 9 categories
- **Adaptive Difficulty** - automatically adjusts based on your performance
- **Progress Tracking** - persistent stats with WPM, accuracy, and streaks
- **Quick Sessions** - designed for 5-10 minute practice drills
- **Code Navigation** - Go and TypeScript specific challenges

## Installation

### lazy.nvim

```lua
{
  "akhutsishvili/vim-dojo.nvim",
  cmd = { "VimDojo", "VimDojoStats" },
  keys = {
    { "<leader>vd", "<cmd>VimDojo<cr>", desc = "Vim Dojo" },
    { "<leader>vs", "<cmd>VimDojoStats<cr>", desc = "Vim Dojo Stats" },
  },
  opts = {},
}
```

### packer.nvim

```lua
use {
  "yourusername/vim-dojo.nvim",
  config = function()
    require("vim-dojo").setup()
  end
}
```

## Usage

| Command | Description |
|---------|-------------|
| `:VimDojo` | Open game selection menu |
| `:VimDojo stats` | Show your statistics |
| `:VimDojo reset` | Reset all progress |
| `:VimDojo motion.hjkl` | Start a specific game directly |
| `:VimDojoStats` | Show statistics (alternate) |

### In-Game Controls

- `q` - Quit current game
- `r` - Restart game (from results screen)
- `m` - Return to menu (from results screen)

## Games

### Motion
| Game | Skills | Commands |
|------|--------|----------|
| Arrow Keys | Basic movement | `h` `j` `k` `l` |
| Word Jumper | Word navigation | `w` `b` `e` `W` `B` `E` |
| Line Striker | Line navigation | `0` `^` `$` `g_` `f` `F` `t` `T` |
| Document Jump | File navigation | `gg` `G` `{count}G` |
| Bracket Bounce | Bracket matching | `%` |
| Block Hopper | Paragraph navigation | `{` `}` |

### Search
| Game | Skills | Commands |
|------|--------|----------|
| Char Finder | Character search | `f` `F` `t` `T` `;` `,` |
| Reverse Search | Backward search | `F` `T` `;` `,` |
| Char Chase | Bidirectional search | `f` `F` `t` `T` |
| Search & Destroy | Pattern search | `/` `?` `n` `N` |
| Word Beacon | Star search | `*` `#` `n` `N` |

### Text Objects
| Game | Skills | Commands |
|------|--------|----------|
| Inner Worlds | Inner text objects | `vi` `viw` `vi(` `vi"` `vi[` `vi{` |
| Bracket Buster | Bracket operations | `di` `ci` `yi` `di(` `ci(` `yi(` |

### Visual Mode
| Game | Skills | Commands |
|------|--------|----------|
| Selection Challenge | Text selection | `v` `V` `<C-v>` |
| Block Select | Block visual | `<C-v>` `j` `k` |
| Column Commander | Block insert/append | `<C-v>` `I` `A` `$` |

### Editing
| Game | Skills | Commands |
|------|--------|----------|
| Entry Point | Insert mode entry | `i` `a` `o` `O` `I` `A` |
| Echo Chamber | Dot repeat | `.` `cw` `n` `/` `*` |
| Line Surgeon | Join and replace | `J` `gJ` `r` `R` |

### Operators
| Game | Skills | Commands |
|------|--------|----------|
| Change Artist | Change operator | `ciw` `ci"` `ci(` `cw` `cc` `C` `s` |
| Clipboard Juggler | Yank and paste | `yiw` `yy` `yi"` `p` `P` `Y` |

### Advanced
| Game | Skills | Commands |
|------|--------|----------|
| Macro Machine | Macros | `qa` `q` `@a` `@@` `{count}@a` |
| Bookmark Blitz | Marks | `ma` `'a` `` `a `` `m{letter}` |

### Code Navigation
| Game | Skills | Commands |
|------|--------|----------|
| Function Finder | Go functions | `gd` `gD` `[m` `]m` |
| Method Master | TS methods | `[m` `]m` `gd` |

### Quiz
| Game | Description |
|------|-------------|
| Navigation Quiz | Test your movement command knowledge |
| Editing Quiz | Test your editing command knowledge |
| Search Quiz | Test your search command knowledge |
| Advanced Quiz | Test your advanced Vim knowledge |
| Mixed Quiz | Questions from all categories |

## Difficulty Levels

| Level | Round Time | Hints |
|-------|------------|-------|
| Tutorial | 60s | Immediate |
| Beginner | 15s | After 8s |
| Novice | 12s | After 10s |
| Competent | 10s | After 12s |
| Proficient | 8s | None |
| Expert | 6s | None |
| Master | 4s | None |

Difficulty adjusts automatically based on:
- Success rate (50% weight)
- Completion speed (30% weight)
- Win/loss streaks (20% weight)

## Configuration

```lua
require("vim-dojo").setup({
  difficulty = {
    initial_level = "beginner",  -- Starting difficulty
    adaptive = true,             -- Auto-adjust difficulty
  },
  session = {
    rounds_per_session = 10,     -- Rounds before session ends
    countdown_seconds = 3,       -- Countdown before round starts
  },
  games = {
    enabled = {                  -- Games to include in menu
      "motion.hjkl",
      "motion.word",
      "motion.line",
      "motion.document",
      "motion.match_bracket",
      "motion.paragraph",
      "search.char",
      "search.char_backward",
      "search.char_both",
      "search.pattern",
      "search.star",
      "text_objects.inner",
      "text_objects.brackets",
      "visual.selection",
      "visual.block",
      "visual.block_insert",
      "edit.insert_entry",
      "edit.dot_repeat",
      "edit.join_replace",
      "operator.change",
      "operator.yank_paste",
      "advanced.macros",
      "advanced.marks",
      "code.go_function",
      "code.ts_method",
      "quiz.navigation",
      "quiz.editing",
      "quiz.search",
      "quiz.advanced",
      "quiz.mixed",
    },
  },
  ui = {
    width_ratio = 0.8,           -- Window width (% of screen)
    height_ratio = 0.8,          -- Window height (% of screen)
    border = "rounded",          -- Border style
  },
  keymaps = {
    quit = "q",
    menu = "m",
    restart = "r",
  },
})
```

## Progress Storage

Progress is saved to `~/.local/share/nvim/vim-dojo/progress.json` (or equivalent `stdpath("data")`).

## Inspired By

- [vim-be-good](https://github.com/ThePrimeagen/vim-be-good) by ThePrimeagen

## License

MIT
