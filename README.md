# My Neovim config

I like VS Code’s layout and Vim’s editing. This is what I use: Tokyo Night, an Explorer on the left, file tabs up top, symbol breadcrumbs in the statusline, and a terminal I can pull up without leaving the editor. It starts in a buffer, not a dashboard.

## What I reach for

Space is my leader key. Mappings below are Normal mode unless noted.

| Key | Action |
| --- | --- |
| `Space Space` | Search Ex commands in the command palette |
| `Space e` / `Space E` | Toggle the Explorer / reveal the current file |
| `Space ff` / `Space fo` / `Space fb` | Find a file, reopen a recent file, or switch buffers |
| `Space fg` / `Space fs` | Search the working directory as I type / search the word under the cursor |
| `Space fr` / `Space fp` | Switch to the project root / reopen a recent project |
| `Alt-1` / `Alt-2` / `Alt-3` | Toggle a bottom, side, or floating terminal |
| `Space ft` | Toggle the same floating terminal from Normal mode |
| `Space gg` | Open LazyGit when installed |
| `Space a` / `Ctrl-e` | Pin a file with Harpoon / open the pin list |
| `Space q` | Show this file’s diagnostics in the location list |
| `F2` / `F3` / `F4` | Rename a symbol, format, or show code actions |
| `F5` / `F9` | Start or continue debugging / toggle a breakpoint |
| `Space ?` | Browse keymaps with WhichKey |

I use two-space indentation (Makefiles keep tabs), relative numbers, persistent undo, and an 80-column guide. Files format on save when an attached LSP provides a formatter. In Insert mode, `Ctrl-Space` opens completion, Tab moves through suggestions or snippet fields, and Enter confirms a selection.

`Space cc` is my quick compile-and-run shortcut for single files. It suggests `gcc -Wall`, sends build errors to quickfix, and prompts for what to run in a terminal split. For projects with a Makefile, I use `Space mm` instead. `Ctrl-q` toggles quickfix and `Esc Esc` leaves Terminal mode without killing the shell.

## Where I change things

- [`init.lua`](init.lua) starts the editor and bootstraps lazy.nvim in my existing plugin directory.
- [`lua/oxvim/options.lua`](lua/oxvim/options.lua) and [`lua/oxvim/keymappings.lua`](lua/oxvim/keymappings.lua) are my editing defaults and general shortcuts.
- [`lua/oxvim/plugins.lua`](lua/oxvim/plugins.lua) is the plugin list and the place to change the theme, Explorer width, tabs, or statusline. Larger plugin setups live under [`lua/oxvim/core/`](lua/oxvim/core/).
- [`lua/oxvim/lsp/init.lua`](lua/oxvim/lsp/init.lua) has my server choices; [`lua/oxvim/lsp/format.lua`](lua/oxvim/lsp/format.lua) controls format on save.

I edit the Lua directly and restart Neovim. The old `config.lua` override file is no longer loaded. If you had edits there, move them into the corresponding files above.

## My machine setup

I use Neovim 0.12+, Git, ripgrep, and a Nerd Font. `:Lazy` manages plugins and `:Mason` manages language tools. Tools already on `PATH` take precedence over Mason. Telescope’s optional native fuzzy matcher builds with a C compiler. For Tree-sitter parsers I use the Tree-sitter CLI (0.26.1+), curl, and tar:

```vim
:TSInstall java groovy html css javascript typescript tsx json php
```

Run `:TSUpdate` after updating nvim-treesitter. `:checkhealth vim.lsp` shows what’s attaching, and `:LspSettings local <server>` opens the project’s JSON settings. Markdown uses Marksman for navigation and the HTML server for tag completion, not formatting. C, C++, and Rust debugging use a DAP-capable GDB on `PATH`.

My Java and Groovy setup assumes local tools. The paths in [`lua/oxvim/jvm.lua`](lua/oxvim/jvm.lua) are relative to `stdpath("data")` (usually `~/.local/share/nvim`):

| Tool | Path |
| --- | --- |
| JDT LS | `jvm/jdtls/bin/jdtls` |
| Java for JDT LS | `jvm/jdk25` |
| Groovy server | `jvm/jdk/bin/java` and `jvm/groovy.jar` |

This started with ideas from [LunarVim](https://github.com/LunarVim/LunarVim) and [tonybanters/nvim](https://github.com/tonybanters/nvim).
