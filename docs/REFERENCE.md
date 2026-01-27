# LazyVim Complete Reference Guide

Complete reference guide for LazyVim operations, keybindings, and workflows.

---

## Table of Contents

- [[#Quick Start]]
- [[#Navigation]]
- [[#File Explorer (neo-tree)]]
- [[#Buffers & Tabs]]
- [[#Editing]]
- [[#Comments]]
- [[#Search & Find]]
- [[#Search & Replace]]
- [[#LSP (Language Server Protocol)]]
- [[#Quickfix & Trouble]]
- [[#Diagnostics & Errors]]
- [[#Terminal]]
- [[#Projects]]
- [[#Display & Centering]]
- [[#Visual Mode]]
- [[#Macros]]
- [[#Common Workflows]]
- [[#Tips & Tricks]]
- [[#Configuration]]

---

## Quick Start

### Leader Key

The `<leader>` key is **Space** by default in LazyVim. Most commands start with pressing Space.

### Keyboard Notation

|Notation|Meaning|
|---|---|
|`<leader>`|Space key|
|`<C-x>`|Ctrl + x|
|`<S-x>`|Shift + x|
|`<M-x>` or `<A-x>`|Alt/Meta + x|
|`<CR>`|Enter/Return|
|`<Esc>`|Escape key|

### Escape Alternatives

|Key|Action|
|---|---|
|`<Esc>`|Exit insert/visual mode|
|`<C-[>`|Same as Escape (useful if Esc is far)|
|`<C-c>`|Exit mode (may not trigger some events)|

### LazyVim Mnemonic System

LazyVim organizes keybindings by purpose. After pressing `<leader>`:

|Prefix|Purpose|Examples|
|---|---|---|
|`s`|**S**earch|`ss` symbols, `sg` grep, `sw` word|
|`f`|**F**ind/Files|`ff` files, `fb` buffers, `fr` recent|
|`c`|**C**ode|`ca` actions, `cr` rename|
|`x`|Diagnostics/Trouble|`xx` all, `xX` buffer|
|`b`|**B**uffers|`bd` delete, `bb` switch|
|`g`|**G**it|`gg` lazygit, `gs` status|

---

## Navigation

### Basic Movement

|Key|Action|
|---|---|
|`gg`|Go to first line|
|`G`|Go to last line|
|`<number>G`|Go to specific line (e.g., `50G`)|
|`:<number>`|Jump to line number (e.g., `:50`)|
|`w`|Next word|
|`b`|Previous word|
|`e`|End of word|
|`0`|Start of line|
|`$`|End of line|
|`^` or `_`|First non-whitespace character|
|`%`|Jump to matching bracket `()`, `[]`, `{}`|
|`}`|Next paragraph/block|
|`{`|Previous paragraph/block|

### LSP Navigation

|Key|Action|
|---|---|
|`gd`|Go to definition|
|`gD`|Go to declaration|
|`gr`|Go to references (find all usages)|
|`gi`|Go to implementation|
|`gy`|Go to type definition|
|`K`|Show hover documentation|

### Jump List Navigation

|Key|Action|
|---|---|
|`<C-o>`|Jump back to previous position|
|`<C-i>`|Jump forward to next position|
|`:jumps`|View jump list history|

**Common Usage:**

- After `gd` (go to definition): Press `<C-o>` to return
- After searching with `/` then `n`: Use `<C-o>` to go back through positions
- After opening a file: Press `<C-o>` to return to previous file
- Use `3<C-o>` to jump back 3 positions at once

### Change List Navigation

|Key|Action|
|---|---|
|`g;`|Go to previous change location|
|`g,`|Go to next change location|
|`:changes`|View change list|

### Mark-Based Navigation

|Key|Action|
|---|---|
|` `` `|Jump to last position before last jump (two backticks)|
|`''`|Jump to line of last position (two single quotes)|
|`'.`|Jump to last change position|
|`'^`|Jump to last insert position|

### Diagnostics Navigation

|Key|Action|
|---|---|
|`]d`|Next diagnostic/error|
|`[d`|Previous diagnostic/error|

---

## File Explorer (neo-tree)

### Opening File Explorer

|Key|Action|
|---|---|
|`<leader>e`|Toggle file explorer|
|`<leader>fe`|Open file explorer|

### Inside neo-tree

|Key|Action|
|---|---|
|`j` / `k`|Navigate down/up|
|`Enter`|Open file/expand directory|
|`l`|Open file/expand directory (alternative)|
|`h`|Collapse directory/go to parent|
|`H`|Toggle hidden files (dotfiles)|
|`g` then `i`|Toggle git ignored files|
|`?`|Show all available commands|

### File Operations

|Key|Action|
|---|---|
|`a`|Add new file|
|`d`|Delete file|
|`r`|Rename file|
|`c`|Copy file|
|`m`|Move file|
|`tab`|Multi-select files for bulk operations|

---

## Buffers & Tabs

### Buffer Navigation

|Key|Action|
|---|---|
|`<S-h>` (Shift+h)|Previous buffer|
|`<S-l>` (Shift+l)|Next buffer|
|`<leader>bb`|Switch to other buffer (toggle)|
|`<leader>bd`|Delete/close current buffer|
|`<leader>,`|Buffer picker|
|`<leader>fb`|Find buffers (Telescope)|
|`<leader>fr`|Recent files/buffers|

### Tab Navigation

|Key|Action|
|---|---|
|`gt`|Next tab|
|`gT`|Previous tab|
|`<number>gt`|Go to specific tab (e.g., `2gt`)|

---

## Editing

### Insert Mode Entry

|Key|Action|
|---|---|
|`i`|Insert before cursor|
|`I`|Insert at first non-whitespace of line|
|`a`|Append after cursor|
|`A`|Append at end of line|
|`o`|Open new line below and insert|
|`O`|Open new line above and insert|

### Insert Mode Navigation & Editing

|Key|Action|
|---|---|
|`<C-h>`|Move left (backspace)|
|`<C-l>`|Move right|
|`<C-j>`|Move down (if configured)|
|`<C-k>`|Move up (if configured)|
|`<C-w>`|Delete word before cursor|
|`<C-u>`|Delete to start of line|
|`<End>` or `<C-e>`|Go to end of line|
|`<Home>` or `<C-a>`|Go to start of line|
|`<C-t>`|Indent line|
|`<C-d>`|Unindent line|

**Note:** These shortcuts allow you to make quick edits without leaving INSERT mode.

### Line Operations

|Key|Action|
|---|---|
|`yy`|Copy (yank) current line|
|`Y`|Copy current line (same as `yy`)|
|`dd`|Cut (delete) line|
|`p`|Paste below|
|`P`|Paste above|
|`yyp`|Duplicate line below|
|`yyP`|Duplicate line above|
|`J`|Join current line with next (adds space)|
|`gJ`|Join without adding space|

### Copy Multiple Lines

|Key|Action|
|---|---|
|`3yy`|Copy 3 lines from current|
|`y5j`|Copy current + 5 lines down|
|`V` then `y`|Visual select lines, then copy|

### System Clipboard

|Key|Action|
|---|---|
|`"+y`|Copy selection to system clipboard|
|`"+yy`|Copy line to system clipboard|
|`"+p`|Paste from system clipboard|
|`<leader>y`|Copy to system clipboard (visual mode)|

### Undo/Redo

|Key|Action|
|---|---|
|`u`|Undo|
|`<C-r>`|Redo|

### Text Objects & Selection

|Key|Action|
|---|---|
|`vip`|Select inner paragraph|
|`vap`|Select around paragraph|
|`vif`|Select inside function|
|`vaf`|Select around function|
|`vi{`|Select inside braces|
|`va{`|Select around braces (including braces)|
|`viw`|Select inner word|
|`vaw`|Select around word (including whitespace)|
|`gv`|Reselect last visual selection|
|`gw`|Reselect what was just operated on|

---

## Comments

|Key|Action|
|---|---|
|`gcc`|Toggle comment on current line|
|`gc`|Toggle comment (motion/visual mode)|
|`gcap`|Comment a paragraph|
|`gc3j`|Comment current line + 3 down|
|`gbc`|Toggle block comment (visual mode)|
|`gco`|Add comment on line below|
|`gcO`|Add comment on line above|

**Note:** Auto-detects language syntax (`//`, `#`, `<!-- -->`, etc.)

---

## Search & Find

### Basic Search

|Key|Action|
|---|---|
|`/pattern`|Search forward|
|`?pattern`|Search backward|
|`n`|Next occurrence|
|`N`|Previous occurrence|
|`*`|Search word under cursor (forward)|
|`#`|Search word under cursor (backward)|
|`:noh`|Clear search highlighting|
|`<Esc><Esc>`|Clear search highlighting (double escape)|

### Telescope Search

|Key|Action|
|---|---|
|`<leader>ff`|Find files|
|`<leader>fg`|Live grep (search in files)|
|`<leader>fb`|Find buffers|
|`<leader>/`|Search in current buffer (default)|
|`<leader>sg`|Grep search in project|
|`<leader>sw`|Search word under cursor in project|

**Note:** Some configurations map `<leader>/` to project-wide grep instead of buffer search.

### Symbol Search (LSP)

|Key|Action|
|---|---|
|`<leader>ss`|Search document symbols (current file)|
|`<leader>sS`|Search workspace symbols (all files)|

---

## Search & Replace

### Substitute Commands

```vim
:%s/old/new/g           " Replace all in file
:%s/old/new/gc          " Replace with confirmation
:5,10s/old/new/g        " Replace in lines 5-10
:'<,'>s/old/new/g       " Replace in visual selection
```

### Project-Wide Replace

|Key|Action|
|---|---|
|`<leader>sr`|Search and replace across project|

### Visual Mode Replace

1. Select lines with `V`
2. Type `:s/old/new/g`
3. Press Enter
4. Command becomes `:'<,'>s/old/new/g`

### Common Patterns

```vim
:%s/,omitempty//g                    " Remove ,omitempty
:%s/\n/, /g                          " Join lines with comma
:s/\n/, /g                           " Join selected lines (visual mode)
:%s/json:"\([^"]*\),omitempty"/json:"\1"/g  " Remove ,omitempty from Go tags
```

---

## LSP (Language Server Protocol)

### Code Actions

|Key|Action|
|---|---|
|`<leader>ca`|Code actions (quick fixes, refactors)|
|`<leader>cr`|Rename symbol (refactor everywhere)|
|`gr`|Find all references/usages|
|`<leader>xr`|Show references in Trouble|
|`gd`|Go to definition|
|`K`|Show documentation/hover|

### Renaming Workflow

1. Put cursor on function/variable name
2. Press `<leader>cr`
3. Type new name
4. Press Enter
5. All usages across project are renamed

---

## Quickfix & Trouble

### Quickfix List

|Key|Action|
|---|---|
|`<C-q>`|Send Telescope results to quickfix|
|`:copen`|Open quickfix list|
|`:cclose`|Close quickfix list|
|`qq`|Close quickfix (custom binding)|
|`:cnext`|Next quickfix item|
|`:cprev`|Previous quickfix item|

### Trouble.nvim

|Key|Action|
|---|---|
|`<leader>xx`|Open Trouble (all diagnostics)|
|`<leader>xX`|Buffer diagnostics only|
|`<leader>xr`|Show references in Trouble|
|`q`|Close Trouble / Reopen last Trouble|

**Tip:** Use `<C-q>` in Telescope to send search results to quickfix, then work through them systematically.

---

## Diagnostics & Errors

### Viewing Diagnostics

|Key|Action|
|---|---|
|`<leader>cd`|Show line diagnostics (floating)|
|`<leader>xx`|Open all diagnostics in Trouble|
|`<leader>xX`|Buffer diagnostics only|
|`]d`|Next diagnostic|
|`[d`|Previous diagnostic|

### Export Diagnostics

```vim
:copen              " Open quickfix list with errors
```

---

## Terminal

### Opening Terminal

|Key|Action|
|---|---|
|`<leader>ft`|Open floating terminal|
|`<leader>fT`|Open terminal in new tab|
|`<C-/>` (Ctrl+/)|Toggle terminal|
|`:terminal` or `:term`|Open in current window|
|`:split \| terminal`|Horizontal split terminal|
|`:vsplit \| terminal`|Vertical split terminal|

### Terminal Mode

|Key|Action|
|---|---|
|`<C-\><C-n>`|Exit terminal mode to normal mode|
|`i` or `a`|Return to terminal mode|
|`exit` or `<C-d>`|Close terminal|

### Terminal Mode Editing

|Key|Action|
|---|---|
|`<C-u>`|Clear from cursor to beginning of line|
|`<C-k>`|Clear from cursor to end of line|
|`<C-w>`|Delete word before cursor|
|`<C-c>`|Cancel current command|
|`<C-l>`|Clear screen (in most shells)|
|`clear`|Clear entire terminal screen (command)|

**Bash/Zsh Specific:**

|Key|Action|
|---|---|
|`<C-u>`|Delete entire line before cursor|
|`<C-a>` then `<C-k>`|Go to start, then delete to end (clears whole line)|
|`<C-e>` then `<C-u>`|Go to end, then delete to start|

**Edit in Normal Mode:**

1. Press `<C-\><C-n>` to exit terminal mode
2. Use normal Vim commands (`dd`, `dw`, etc.)
3. Press `i` or `a` to return to terminal mode

**Tip:** The most common command is `<C-u>` to quickly clear what you've typed on the current line in terminal mode!

---

## Projects

### Project Management

|Key|Action|
|---|---|
|`<leader>fp`|Find/switch projects (Telescope)|
|`:Telescope projects`|Open project picker|

### Manual Project Operations

```vim
:cd /path/to/project        " Change directory
:lcd /path/to/project       " Local to current window
:mksession ~/proj.vim       " Save session
:source ~/proj.vim          " Load session
```

### Setup Project Detection

Create `~/.config/nvim/lua/plugins/telescope-project.lua`:

```lua
return {
  "nvim-telescope/telescope-project.nvim",
  dependencies = { "nvim-telescope/telescope.nvim" },
  config = function()
    require("telescope").load_extension("project")
    require("project_nvim").setup({
      detection_methods = { "pattern", "lsp" },
      patterns = {
        ".git", "Makefile", "package.json",
        "go.mod", "Cargo.toml", "pyproject.toml"
      },
      base_dirs = {
        '~/projects',
        '~/work',
      },
    })
  end,
}
```

---

## Display & Centering

### Screen Positioning

|Key|Action|
|---|---|
|`zz`|Center current line in window|
|`zt`|Move current line to top|
|`zb`|Move current line to bottom|

### Scrolling

|Key|Action|
|---|---|
|`<C-d>`|Scroll down half page|
|`<C-u>`|Scroll up half page|
|`<C-e>`|Scroll down one line|
|`<C-y>`|Scroll up one line|
|`<C-f>`|Scroll down full page|
|`<C-b>`|Scroll up full page|

---

## Visual Mode

|Key|Action|
|---|---|
|`v`|Visual character mode|
|`V`|Visual line mode|
|`<C-v>`|Visual block mode|
|`gv`|Reselect last selection|
|`o`|Move to other end of selection|

### Visual Block Editing

1. `<C-v>` - enter visual block mode
2. Select lines with `j`/`k`
3. `I` - insert at beginning of each line
4. Type text, press `<Esc>`
5. Changes apply to all selected lines

---

## Macros

|Key|Action|
|---|---|
|`qa`|Start recording macro to register 'a'|
|`q`|Stop recording|
|`@a`|Play macro from register 'a'|
|`@@`|Repeat last macro|
|`10@a`|Execute macro 10 times|

---

## Common Workflows

### Refactoring a Function Name

1. Put cursor on function name
2. `<leader>cr` - rename
3. Type new name, press Enter
4. All references updated across project

### Finding and Replacing Text

1. `:%s/old/new/gc` - replace with confirmation
2. Press `y` to confirm, `n` to skip, `a` for all remaining

### Working with Multiple Files

1. `<leader>ff` - find and open files
2. `<S-l>` / `<S-h>` - switch between buffers
3. `<leader>bd` - close current buffer

### Debugging Errors

1. `<leader>xx` - open all diagnostics in Trouble
2. `]d` / `[d` - navigate between errors
3. `<leader>ca` - see code actions for fixes
4. `K` - view documentation

### Multi-line Block Editing

1. `<C-v>` - visual block mode
2. Select lines with `j`/`k`
3. `I` - insert at beginning
4. Type text, press `<Esc>`
5. Changes apply to all lines

### Sending Search Results to Quickfix

1. `<leader>sg` - grep search for term
2. Review results in Telescope
3. `<C-q>` - send all results to quickfix
4. `:copen` - open quickfix list
5. Navigate with `:cnext` / `:cprev`

---

## Tips & Tricks

### Editor Tips

1. **Center after search**: After pressing `n`, press `zz` to center the result
2. **Quick file navigation**: `<leader>ff` then type partial filename
3. **Symbol search**: `<leader>sS` to find any function/class in project
4. **Comment blocks**: Visual select (`V`), then `gc`
5. **Join lines with comma**: Visual select, then `:s/\n/, /g`
6. **Persistent terminals**: Use `<C-/>` for quick toggleable terminal
7. **Project switching**: `<leader>fp` to quickly switch between projects
8. **Jump back button**: Use `<C-o>` like a "back" button in a browser
9. **Quick line clear in terminal**: `<C-u>` is your best friend in terminal mode

### Shell Tips

These work in terminal and are useful to remember:

|Command|Action|
|---|---|
|`cd -`|Go back to previous directory|
|`git switch -`|Switch to previous git branch|

**Tip:** ohmyzsh plugins provide many useful aliases. Review them to discover new commands and shortcuts for tools you use.

---

## Configuration

### File Locations

|Path|Purpose|
|---|---|
|`~/.config/nvim/`|Main config directory|
|`~/.config/nvim/lua/plugins/`|Plugin configurations|
|`~/.config/nvim/lua/config/`|Core settings|
|`~/.local/share/nvim/project_nvim/project_history`|Project history|

### Help Commands

|Command|Action|
|---|---|
|`:help <topic>`|Open help for topic|
|`:Telescope keymaps`|Search all keymaps|
|`:checkhealth`|Check LazyVim installation|
|`:Lazy`|Open plugin manager|

### Useful Links

- LazyVim Documentation: <https://www.lazyvim.org/>
- LazyVim Keymaps: <https://www.lazyvim.org/keymaps>
- Neovim Documentation: <https://neovim.io/doc/>

---

**Note:** All keybindings assume default LazyVim configuration where `<leader>` = Space key. Some keybindings may vary if you have custom configurations.

# vim #lazyvim #neovim #reference
