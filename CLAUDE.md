# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

vim-dojo.nvim is a gamified NeoVim learning plugin written in Lua. It provides timed drills for practicing Vim motions, text objects, and editing commands.

## Commands

```bash
# Test the plugin in NeoVim
:VimDojo              # Open game menu
:VimDojo stats        # Show statistics
:VimDojo reset        # Reset progress
:VimDojo motion.hjkl  # Start specific game directly
:VimDojoStats         # Show statistics (alternate command)
```

No build or test commands - this is a NeoVim plugin tested by running inside NeoVim.

## Architecture

### Game Flow (State Machine)
`core/state.lua` manages transitions: IDLE → MENU → INIT → COUNTDOWN → ACTIVE → EVALUATE → RESULT → (next round or SESSION_END)

### Core Loop
`engine/game_runner.lua` orchestrates gameplay:
- Manages timers (round timeout, HUD tick updates)
- Sets up buffer watchers to detect win conditions on every text/cursor change
- Handles round transitions with state guards to prevent invalid transitions

### Game Interface
All games extend `games/base.lua` and must implement:
- `generate_round(round_num)` → returns `{ content, target, start_pos, instructions }`
- `check_win(buffer_lines, cursor_pos, round_data)` → returns `boolean, reason`
- `get_hint(round_data)` → returns hint string

Three game type helpers: `new_motion_game`, `new_edit_game`, `new_visual_game`

### Game Registration
Games register in `games/init.lua` via `registry.register(name, constructor)`. Game names follow `category.name` convention (e.g., `motion.hjkl`, `search.char`).

### UI Layer
- `ui/window.lua` - Floating window management with buffer/keymap helpers
- `ui/hud.lua` - Timer display, round counter, streak; manages content offset for game area
- `ui/menu.lua` - Game selection interface
- `ui/results.lua` - Session summary with grades

### HUD Offset
The HUD occupies lines at the top of the buffer. Games must account for this:
- `hud.get_content_start()` returns the line offset
- Cursor positions from games are adjusted by adding this offset
- Win condition checks subtract the offset when reading buffer content

### Progress Persistence
`progress/persistence.lua` saves to `vim.fn.stdpath("data")/vim-dojo/progress.json`

### Difficulty System
`difficulty/levels.lua` defines timing per level. `difficulty/adaptive.lua` adjusts based on success rate, timing, and streak.

## Adding a New Game

1. Create file in appropriate `games/` subdirectory
2. Use `base.new_motion_game()`, `base.new_edit_game()`, or `base.new_visual_game()`
3. Implement `generate_round()` and `check_win()`
4. Register in `games/init.lua`
5. Add to `games.enabled` list in `core/config.lua`

## Key Patterns

- Modules use `local M = {}` pattern, return `M`
- Cross-module communication via `core/events.lua` pub/sub
- All timers use `vim.fn.timer_start` with `vim.schedule` for safe callbacks
- State guards in `game_runner.lua` prevent operations during invalid states

## Security Guidelines

### File I/O
- Only write to `vim.fn.stdpath("data")/vim-dojo/` directory
- Use `pcall` around `io.open`, `file:read`, `file:write` operations
- Validate JSON before parsing with `vim.json.decode`
- Never execute or load code from progress files

### Buffer Safety
- Always check `vim.api.nvim_buf_is_valid(buf)` before buffer operations
- Use `pcall` for buffer modifications that may race with user actions
- Track `round_id` to invalidate stale callbacks from previous rounds

### Timer Safety
- Pass round context to timer callbacks to detect stale executions
- Always stop timers in cleanup paths (`stop_timers()` in `quit()`)
- Use `vim.schedule()` to defer operations to safe context

### Input Handling
- Game content is generated internally, never from user input or external files
- Keymaps are set only on plugin-owned buffers
- No shell commands or external process execution
