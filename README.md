# vim-dojo.nvim

A gamified NeoVim learning plugin for mastering Vim motions, text objects, and editing commands through timed drills.

## Features

- **13 Training Games** across 6 categories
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
| HJKL Drill | Basic movement | `h` `j` `k` `l` |
| Word Sprint | Word navigation | `w` `b` `e` `W` `B` `E` |
| Line Jump | Line navigation | `0` `^` `$` `j` `k` |
| Document Jump | File navigation | `gg` `G` `{n}G` `{n}gg` |

### Search
| Game | Skills | Commands |
|------|--------|----------|
| Char Hunt (Forward) | Find in line | `f` `t` |
| Char Hunt (Backward) | Find in line | `F` `T` |
| Char Hunt (Both) | Find in line | `f` `F` `t` `T` |

### Text Objects
| Game | Skills | Commands |
|------|--------|----------|
| Delete Arena | Inner objects | `diw` `di"` `di'` `dis` |
| Bracket Challenge | Bracket objects | `di{` `di(` `di[` `da{` |

### Visual Mode
| Game | Skills | Commands |
|------|--------|----------|
| Selection Challenge | Character visual | `v` `viw` `d` |
| Block Edit | Block visual | `<C-v>` `j` `k` `d` |

### Code Navigation
| Game | Skills | Commands |
|------|--------|----------|
| Go Function Jump | Go functions | `]f` `[f` |
| TypeScript Method Jump | TS methods | `]m` `[m` |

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
      "search.char",
      "search.char_backward",
      "search.char_both",
      "text_objects.inner",
      "text_objects.brackets",
      "visual.selection",
      "visual.block",
      "code.go_function",
      "code.ts_method",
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
