<div align="center">
  <h1> [ neovim ] </h1>
</div>

<p align="center">
  <b>oxod's Neovim config</b>
</p>

<p align="center">
  <img src="https://img.shields.io/github/last-commit/oxodx/nvim?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B" />
  <img src="https://img.shields.io/github/stars/oxodx/nvim?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B" />
  <img src="https://img.shields.io/github/repo-size/oxodx/nvim?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B" />
</p>

---

A focused Neovim workspace built around a familiar IDE layout: Tokyo Night, an Explorer sidebar, buffer tabs, LSP breadcrumbs, project-wide search, and terminals that stay close at hand. The configuration is intentionally direct—plugins and behavior are defined in Lua rather than hidden behind a framework.

[Setup](#setup) · [Configuration](#configuration) · [Editing](#editing) · [Navigation](#search-and-navigation) · [Git](#git) · [Build and terminal](#build-and-terminal) · [LSP](#diagnostics-and-lsp) · [Completion](#completion) · [Servers](#language-servers)

## Setup

Requires Neovim 0.12+, Git, and `rg`; a Nerd Font is recommended for the icon set.

```sh
git clone https://github.com/oxodx/nvim.git ~/.config/nvim
nvim
```

[lazy.nvim](https://github.com/folke/lazy.nvim) bootstraps on first run. `:Lazy update` refreshes [the lockfile](lazy-lock.json); `:Lazy restore` reinstates its pinned revisions. `:Mason` installs language tools without taking precedence over system binaries.

Telescope’s native fzf sorter needs a C compiler. Installing Tree-sitter parsers needs `tree-sitter` 0.26.1+, `curl`, and `tar`. Run `:TSUpdate` after updating nvim-treesitter.

```vim
:TSInstall java groovy html css javascript typescript tsx json php
```

## Configuration

Configuration is kept in the Lua files below and applied on startup.

| File | Scope |
| --- | --- |
| [init.lua](init.lua) | Leader key and startup |
| [options.lua](lua/config/options.lua) | Editor options and diagnostics |
| [keymappings.lua](lua/config/keymappings.lua) | General editing shortcuts |
| [plugins.lua](lua/config/plugins.lua) | Plugin list, theme, Explorer width, tabs, and statusline |
| [lsp/init.lua](lua/config/lsp/init.lua) | Language server settings and shortcuts |
| [lsp/format.lua](lua/config/lsp/format.lua) | Format on save |

Theme: [Tokyo Night](https://github.com/folke/tokyonight.nvim), Night variant. Larger plugin setups live under [core/](lua/config/core/); local Tree-sitter queries are in [runtime/queries/](lua/config/runtime/queries).

## Editing

[Editor defaults](lua/config/options.lua) include relative line numbers, mouse support, smart-case search, persistent undo and a guide at column 80. Wrapping is off by default. Undo files and ShaDa history live in the Neovim cache directory. Yanks flash briefly, and visible whitespace marks tabs (`»`), trailing spaces (`·`) and nonbreaking spaces (`␣`).

[Indentation](lua/config/core/autocmds.lua) uses two spaces even when a filetype plugin or EditorConfig requests another width. Makefiles keep literal tabs for recipes.

The statusline is shared across splits and shows symbol breadcrumbs when the attached language server supports them. Indent guides highlight the current Tree-sitter scope where supported.

Leader is `Space`. `Space ?` opens WhichKey. Mappings are Normal mode unless noted.

| Key | Action |
| --- | --- |
| `Esc` | Clear search highlighting |
| `gcc` / `gbc` | Toggle a line or block comment where supported |
| `gc` / `gb` (Visual) | Comment the selection using the syntax at the cursor |
| `n` / `N` | Repeat search forward or backward relative to the last search and center the match |
| `Ctrl-d` / `Ctrl-u` | Scroll half a page down or up and center the cursor |
| `J` | Join lines while keeping the cursor in place |
| `J` / `K` (Visual) | Move the selection down or up and reindent |
| `Space s` | Start a substitution for the word under the cursor on this line |
| `Space d` (Normal or Visual) | Delete without replacing the clipboard |
| `Space p` (Visual) | Paste over a selection without losing the copied text |
| `Space y` (Normal or Visual) | Copy a motion or selection via OSC 52, including over SSH in supported terminals |
| `Space u` | Toggle Undotree |
| `Space x` | Make the current file executable |
| `Space dg` | Generate a doc comment for C, C++, Go, Rust or Python |
| `Space qq` | Split a simple parenthesized argument list across lines |
| `af` / `if` (Visual or operator-pending) | Select the whole function or its body where Tree-sitter queries support it |
| `Space th` / `Space tu` | Hide or show the enclosing function or class header |
| `Ctrl-c` (Insert) | Return to Normal mode |
| `Space qu` | Quit the current window with `:q` |

## Search and navigation

### File sidebar

`Space e` toggles [nvim-tree](lua/config/plugins.lua); `Space E` reveals the current file. `Space cd` opens netrw (`:Ex`).

| Key in the sidebar | Action |
| --- | --- |
| `Enter` | Open a file or expand and collapse a directory |
| `a` / `r` | Create a file or directory, or rename the selected entry |
| `H` / `R` | Toggle hidden files or refresh the tree |
| `g?` / `q` | Show all sidebar shortcuts or close the sidebar |

### Floating directory browser

`Space fd` opens Lir. Use `Enter` or `l` to open an entry, `h` to go up, `.` to toggle hidden files and `q` to close. Use `N` for a new file, `K` for a directory or `R` to rename.

### Telescope and Harpoon

Project switching is manual. Use `Space fr` to switch to the detected project root or `:AddProject` to register the current file’s directory. Reopen a recent project with `Space fp`.

| Key | Action |
| --- | --- |
| `Space ff` / `Space fo` | Find files or reopen recent files |
| `Space fb` / `Space fq` | Browse buffers or quickfix entries |
| `Space Space` | Search Ex commands in the command palette |
| `Space fg` | Search project text as you type |
| `Space fs` / `Space fc` | Search for the word under the cursor or the current filename without its extension |
| `Space fh` / `Space fm` | Browse Neovim help tags or local man pages |
| `Space fi` | Find files in `~/.config/nvim` |
| `Space a` | Add the current file to Harpoon |
| `Ctrl-e` / `Space fl` | Open the Harpoon menu or browse marks in Telescope |
| `Ctrl-p` / `Ctrl-n` | Jump to the previous or next Harpoon mark |

In a Telescope prompt, move with `Ctrl-j` and `Ctrl-k`. Press `Ctrl-q` to send selected entries, or all results if none are selected, to quickfix.

## Git

Gitsigns marks changes next to line numbers. Fugitive provides `:Git` for repository status and Git commands. In a Git worktree, none-ls also exposes Gitsigns actions through `F4`.

| Key | Action |
| --- | --- |
| `]h` / `[h` | Jump to the next or previous changed block |
| `Space gp` | Preview the change under the cursor |
| `Space gs` | Stage or unstage the current change |
| `Space gb` | Show who last changed the current line |

## Build and terminal

[Terminal mappings](lua/config/core/terminal.lua) keep separate shells for the bottom split, side split, and float. Debugging C, C++, and Rust requires a DAP-capable GDB on your `PATH`. Press `F5` and select a compiled executable with debug symbols.

`Space cc` saves and prompts for a compile command (`gcc -Wall` by default). Build errors go to quickfix; a successful build prompts for a run command and opens it in a terminal split. Both prompts retain the last command for the session.

| Key | Action |
| --- | --- |
| `Space mm` | Run `:make` in the working directory |
| `Space co` / `Space cl` | Open or close quickfix |
| `]q` / `[q` | Jump to the next or previous quickfix entry |
| `Ctrl-q` | Toggle quickfix |
| `Ctrl-h/j/k/l` | Move between windows in Normal or Terminal mode |
| `Ctrl` + arrows | Resize the window |
| `Alt-j/k` | Move a line or selection down or up |
| `F5` / `F9` | Start or continue debugging / toggle a breakpoint |
| `F10` / `F11` / `F12` | Step over / step into / toggle the debugger UI |
| `Space cn` / `Space cp` | Same next and previous quickfix jumps |
| `Space tt` | Toggle the same bottom shell as `Alt-1` (Normal mode) |
| `Space ft` | Toggle the same floating shell as `Alt-3` |
| `Alt-1` / `Alt-2` / `Alt-3` | Toggle a horizontal, vertical, or floating shell |
| `Space gg` | Toggle fullscreen LazyGit (if `lazygit` is installed) |
| `Esc Esc` (Terminal) | Return to Normal mode without ending the shell |

## Diagnostics and LSP

[Diagnostics](lua/config/core/autocmds.lua) refresh when you leave Insert mode. Pause in Normal mode to see details in a floating window. `Space q` opens the current buffer’s diagnostics in the window’s **location list**. Use `Space k` for the next entry and `Space j` for the previous one.

| Key | Action |
| --- | --- |
| `Space li` | Run `:checkhealth vim.lsp` |
| `K` / `gl` | Show hover documentation or diagnostics |
| `gd` / `gD` | Go to definition or declaration |
| `gi` / `go` | Go to implementation or type definition |
| `gr` / `gs` | Find references or show signature help |
| `F2` | Rename a symbol |
| `F3` or `<leader>v` (Normal or Visual) | Format the buffer or selection asynchronously |
| `F4` | Show code actions |

Symbol shortcuts depend on the attached server. [Format on save](lua/config/lsp/format.lua) prefers Prettier for JavaScript and TypeScript and Alejandra for Nix. Otherwise it uses the first attached formatter that doesn’t already handle saving through the LSP.

Lua formatting uses [EmmyLuaCodeStyle](https://github.com/CppCXY/EmmyLuaCodeStyle), built into `lua-language-server`. This config’s Lua style lives in [`.editorconfig`](.editorconfig); no separate formatter is needed.

## Completion

[nvim-cmp](lua/config/core/cmp.lua) suggests language server results, LuaSnip snippets, paths and buffer words. Friendly Snippets supplies templates and lazydev adds Lua module suggestions. Autopairs closes brackets and quotes. Completion also works in `:`, `/` and `?` prompts. Image filenames stay selectable without a file preview.

The optional `commit`, `vim-dadbot-completion`, and `cmp-tw2css` sources are inactive unless a plugin in [plugins.lua](lua/config/plugins.lua) provides them.

| Insert mode | Action |
| --- | --- |
| `Ctrl-Space` | Request suggestions |
| `Tab` / `Shift-Tab` | Move through suggestions or jump between snippet fields when the menu is closed |
| `Ctrl-n` / `Ctrl-p` | Select the next or previous suggestion |
| `Enter` / `Ctrl-e` | Accept the selected item or dismiss the menu |
| `Ctrl-f` / `Ctrl-u` | Scroll documentation down or up |

**Java and Groovy.** Completion applies server-supplied imports in Java, Groovy, and Groovy-based Gradle scripts.

**Markdown.** Marksman handles links and navigation. The HTML server supplies tag and attribute completion without formatting the Markdown file. HTML highlighting requires the HTML Tree-sitter parser. Use Enter, `o` or `O` to continue bullets and block quotes.

## Language servers

[lua/config/lsp/init.lua](lua/config/lsp/init.lua) uses Neovim’s native LSP configuration with nvim-lspconfig. Use `:LspInstall lua_ls` to install a server through Mason. Use `:LspSettings lua_ls` for global JSON settings or `:LspSettings local lua_ls` for project settings in `.nlsp-settings/`. Replace `lua_ls` with `buffer` to choose an attached server.

You can also install tools on your `PATH`. For example, these npm packages cover the web servers and PHP.

```sh
npm install -g vscode-langservers-extracted typescript-language-server intelephense
```

| Filetype | Server command |
| --- | --- |
| Markdown | `marksman server` and `vscode-html-language-server` |
| CSS, SCSS, Less | `vscode-css-language-server` |
| JSON, JSONC | `vscode-json-language-server` |
| JavaScript, TypeScript, JSX, TSX | `typescript-language-server` |
| PHP | `intelephense` |
| Lua | `lua-language-server` |
| C, C++, Objective-C, Objective-C++ | `clangd` |
| C3, D, Odin, Zig | `c3lsp`, `serve-d`, `ols`, `zls` respectively |
| Go, templ, Rust | `gopls`, `templ lsp`, `rust-analyzer` respectively |
| Nix, Haskell | `nixd`, `haskell-language-server-wrapper` respectively |
| Racket, Scheme | `racket -l racket-langserver` |
| QML, Quickshell | `qmlls` or `qmlls6` (Qt 6) |

### JavaScript and TypeScript

Prettier formats JavaScript, TypeScript, JSX, and TSX on save or with `F3` / `<leader>v`, even without a language server. Neovim prefers the project’s `node_modules/.bin/prettier`, then looks on `PATH`. Use `:MasonInstall prettier` for a fallback. If Prettier isn’t installed, formatting falls back to the attached language server.

`typescript-language-server` needs a TypeScript installation with `tsserver.js`. TypeScript 7 does not ship that file. The server prefers a compatible workspace version; for projects without one, install a Neovim-only fallback (adjust the prefix if `:echo stdpath('data')` differs):

```sh
npm install --prefix "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/typescript" typescript@5.9.3
```

### Nix

Alejandra formats `.nix` files on save or with `Space v` / `F3`, even without `nixd`. Install it with `nix profile add nixpkgs#alejandra` or add `pkgs.alejandra` to your NixOS or Home Manager packages.

### QML and Quickshell

- Run `:TSInstall qmljs qmldir` for Tree-sitter highlighting. QML uses Neovim’s built-in syntax highlighting if the parser isn’t installed.
- Put Qt 6’s `qmlls` or `qmlls6` on your `PATH` for completion, diagnostics, and formatting. If Quickshell’s QML modules are outside Qt’s default import directory, set `QML_IMPORT_PATH` to the directory containing `Quickshell/` before starting Neovim. The config passes `-E` when that variable is set; use Qt 6.8.2 or newer for this option.
- From a QML buffer, `:QuickshellRun` runs the nearest ancestor `shell.qml` in a terminal split. Install `quickshell` (or `qs`) on your `PATH`, and save your changes before running. In the terminal, press `i` then `Ctrl-C` to stop it.

### Local tool paths

Run `:lua print(vim.fn.stdpath("data"))` to find Neovim’s data directory. On Linux it defaults to `~/.local/share/nvim`. The paths below are relative to that directory.

| Tool | Expected path |
| --- | --- |
| Marksman fallback | `bin/marksman` |
| HTML server fallback | `html/node_modules/.bin/vscode-html-language-server` |
| Java | `jvm/jdtls/bin/jdtls` with `JAVA_HOME` set to `jvm/jdk25` |
| Groovy | `jvm/jdk/bin/java` running `jvm/groovy.jar` |

[The JVM config](lua/config/jvm.lua) uses a separate JDT LS workspace per project. For Gradle completion it reads the wrapper version, looks for cached Gradle API jars and falls back to `GRADLE_HOME/lib`. Without a wrapper version it looks for Gradle 9.1.0. Adjust the JVM paths there if your tools live elsewhere.

C3 uses `~/.local/c3/c3c` and `~/.local/c3/lib`. Adjust those paths in [lua/config/lsp/init.lua](lua/config/lsp/init.lua) if needed.

---

## Credits

- [**LunarVim**](https://github.com/LunarVim/LunarVim) — inspiration for some of the editor defaults, icons, and mappings
- [**tonybanters/nvim**](https://github.com/tonybanters/nvim)

---

<p align="center">
  <a href="https://github.com/oxodx/nvim/graphs/contributors">Contributors</a> &bull;
  <a href="LICENSE">MIT License</a>
</p>
