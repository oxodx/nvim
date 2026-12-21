<div align="center">
  <h1> [ neovim ] </h1>
</div>

<p align="center">
  <b>oxod's neovim configuration.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/github/last-commit/oxodx/nvim?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B" />
  <img src="https://img.shields.io/github/stars/oxodx/nvim?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B" />
  <img src="https://img.shields.io/github/repo-size/oxodx/nvim?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B" />
</p>

---

I use this Neovim setup across my machines. **Space** is the leader key. Press `Space ff` to find a file, `Space fg` to search the project, or `Space ft` to open a floating terminal.

[Setup](#setup) · [Editing](#editing) · [Search and navigation](#search-and-navigation) · [Build and terminal](#build-and-terminal) · [Diagnostics and LSP](#diagnostics-and-lsp) · [Completion](#completion) · [Language servers](#language-servers)

## Setup

Start with Neovim 0.12 or newer, Git and ripgrep (`rg`). If you already have a Neovim config, back it up before cloning.

```sh
git clone https://github.com/oxodx/nvim.git ~/.config/nvim
nvim
```

On first launch, [the bootstrap](lua/oxvim/pluginLoader.lua) installs [folke/lazy.nvim](https://github.com/folke/lazy.nvim). It downloads the plugins in [plugins.lua](lua/oxvim/plugins.lua) using the versions in [lazy-lock.json](lazy-lock.json).

Open `:Lazy` to manage plugins. Use `:Lazy update` to update plugins and the lockfile, or `:Lazy restore` to return to the versions in the lockfile.

| Command | Action |
| --- | --- |
| `:OxvimUpdate` | Fast-forward the OxVim checkout from its Git upstream, then restart Neovim manually |
| `:OxvimSettings [path]` | Export settings to Lua (defaults to `oxvim-settings.lua`). Use `!` to overwrite |
| `:PluginsList` | List enabled plugins from `lua/oxvim/plugins.lua` |
| `:PluginsReload` | Reread the plugin list and install missing plugins |
| `:PluginsInstall` | Install missing plugins using locked versions when available |
| `:PluginsUpdate` | Update the listed plugins, leaving lazy.nvim itself alone |

After editing the plugin list, run `:PluginsReload` to refresh it. Restart Neovim to apply changes to loaded plugins and their keymaps. Reload also cleans previously managed plugins removed from the list.

Use `:Mason` to install language tools and `:checkhealth vim.lsp` to see which servers attach. Existing tools on your `PATH` take priority over Mason installs.

OxVim stores its [Tree-sitter queries](lua/oxvim/runtime/queries) under the runtime directory registered by [bootstrap.lua](lua/oxvim/bootstrap.lua).

For native fuzzy matching, Telescope builds fzf with a C compiler and uses Make when available. Tree-sitter parser installation also needs the Tree-sitter CLI (0.26.1+), curl and tar. Install the parsers you use, then run `:TSUpdate` after updating nvim-treesitter.

```vim
:TSInstall java groovy html css javascript typescript tsx json php
```

## OxVim settings

On first launch, OxVim copies [the example](utils/installer/config.example.lua) to `config.lua` alongside `init.lua` if the file is missing. Edit it to override [the defaults](lua/oxvim/config/defaults.lua). For example, to enable a transparent background and format Lua files on save, use

```lua
oxvim.transparentWindow = true
oxvim.formatOnSave.enabled = true
oxvim.formatOnSave.pattern = "*.lua"
oxvim.keys.normalMode["<leader>ol"] = "<cmd>OxvimLog<CR>"
```

Press `Space oo` (or run `:Oxvim`) to open the command center for files, keymaps, themes, plugin management, and configuration. It’s also available from the startup dashboard. Run `:checkhealth oxvim` to check your setup and see which optional tools are available. Press `Space o` and pause to see individual OxVim shortcuts in WhichKey.

| Shortcut | Command | Action |
| --- | --- | --- |
| `Space oc` | `:OxvimConfig` | Edit your config |
| `Space or` | `:OxvimReload` | Reload your config |
| `Space oi` | `:OxvimInfo` | Show loaded plugins, filetype, attached servers and format status |
| `Space of` | `:OxvimToggleFormatOnSave` | Toggle formatting until the next reload or restart |

Save `config.lua` or press `Space rl` to reload the theme, formatting, custom keymaps, autocommands and plugin list. Set `oxvim.reloadConfigOnSave = false` for manual reloading. The `OxvimPreReload` and `OxvimPostReload` User events run before and after a successful reload. Restart Neovim for leader changes, loaded plugin setup or language server changes.

[Key mappings](lua/oxvim/keymappings.lua) accept named modes like `normalMode` and short modes like `n`. Set a mapping to `false` to remove it. Use `OXVIM_CONFIG_DIR`, `OXVIM_RUNTIME_DIR` and `OXVIM_CACHE_DIR` to override the default directories. Plugins calling `vim.fn.stdpath()` or `vim.api.nvim_call_function()` from Lua see the config and cache overrides. Neovim's `stdpath("data")` is unchanged.

Run `:Alpha` to reopen the startup dashboard. Set `oxvim.builtin.alpha.active = false` to disable it. The same switch works for `bufferline`, `breadcrumbs`, `terminal`, `dap`, `illuminate`, `indentlines` and `bigfile`. The dashboard header, buttons, and footer are configurable under `oxvim.builtin.alpha.options`. Tokyo Night remains the default. Press `Space ot` (or run `:OxvimTheme`) to try a bundled theme until the next config reload or restart. Set `oxvim.colorscheme` in `config.lua` to keep your choice.

JSON completion uses SchemaStore with `jsonls`. Debugging C, C++ and Rust requires a DAP-capable GDB on your PATH. Press `F5` and select a compiled executable with debug symbols.

The [built-in registry](lua/oxvim/core/builtins.lua) loads plugin defaults before `config.lua`. For example, these settings change the sidebar width and dashboard heading, and turn off automatic pairs.

```lua
oxvim.builtin.nvimtree.options.view.width = 36
oxvim.builtin.alpha.options.header = { "OxVim" }
oxvim.builtin.autopairs.active = false
```

To change when a built-in plugin loads, set `oxvim.builtin.<name>.event` in `config.lua` and restart Neovim. This accepts a lazy.nvim event string or list and is available for `alpha`, `autopairs`, `bigfile`, `bufferline`, `illuminate`, `indentlines`, `nvimtree`, and `whichKey`. Other triggers, such as commands and keys, still work.

```lua
oxvim.builtin.bufferline.event = "VeryLazy"
oxvim.builtin.indentlines.event = { "BufReadPost", "BufNewFile" }
```

The `User FileOpened` and `User DirOpened` events fire once per session on the first named file and directory respectively. Use them as lazy.nvim triggers for built-in or extra plugins. The event data includes `buf` and `path`.

Add lazy.nvim specs to `oxvim.plugins`, override core specs by name in `oxvim.builtin`, and set native LSP overrides by server name in `oxvim.lang`. Use `:OxvimLog` to open the log.

## Editing

[Editor defaults](lua/oxvim/config/settings.lua) include relative line numbers, mouse support, smart-case search, persistent undo and a guide at column 80. Wrapping is off by default. Undo files and ShaDa history live in the Neovim cache directory. Yanks flash briefly, and visible whitespace marks tabs (`»`), trailing spaces (`·`) and nonbreaking spaces (`␣`).

[Indentation](lua/oxvim/core/autocmds.lua) uses two spaces even when a filetype plugin or EditorConfig requests another width. Makefiles keep literal tabs for recipes.

The statusline is shared across splits. Set `oxvim.builtin.lualine.options.options.globalstatus = false` to restore one statusline per window.

Indent guides highlight the current Tree-sitter scope where supported. Set `oxvim.builtin.indentlines.options.scope.enabled = false` to keep the guides without scope highlighting.

Pause after a leader key to see WhichKey suggestions, or use `Space ?` to browse mappings. WhichKey uses the classic preset with a single-border popup; customize its appearance in `oxvim.builtin.whichKey.options`. Keys below use Normal mode unless marked otherwise. `Space ff` means press Space, then `f` twice.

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
| `Space rl` / `Space Space` | Reload OxVim settings or source the current file |
| `Space qu` | Quit the current window with `:q` |

## Search and navigation

### File sidebar

Press `Space e` to load and toggle [nvim-tree](lua/oxvim/plugins.lua) on the left. Press `Space E` to open the sidebar and focus the current file, changing the tree root if needed. `Space cd` still opens the built-in netrw explorer (`:Ex`).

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
| `Space fg` | Enter a project search term |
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

Add named terminal mappings to `oxvim.builtin.terminal.terminals` in `config.lua` and restart Neovim:

```lua
table.insert(oxvim.builtin.terminal.terminals, {
  keymap = "<M-4>",
  cmd = "htop",
  desc = "System monitor",
  direction = "vertical",
  size = 0.4,
})
```

A fractional `size` sets the split size relative to the current window; `size = 1` opens a fullscreen float. Set fallback values in `oxvim.builtin.terminal.terminals_defaults` (`direction`, `horizontal_size`, `vertical_size`). Omit `cmd` to use your shell. Mappings for missing executables are skipped, and leader mappings are only active in Normal mode.

`Space cc` saves the file and prompts for a compile command. The first suggestion uses `gcc -Wall`. A failed build opens quickfix. A successful build prompts for a run command and opens it in a terminal split. Both prompts remember the last command for the session.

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
| `Space ft` | Toggle the floating terminal (`:Flterm`) |
| `Alt-1` / `Alt-2` / `Alt-3` | Toggle a horizontal, vertical, or floating shell |
| `Space gg` | Toggle fullscreen LazyGit (if `lazygit` is installed) |
| `Esc Esc` (Terminal) | Return to Normal mode without ending the shell |

## Diagnostics and LSP

[Diagnostics](lua/oxvim/core/autocmds.lua) refresh when you leave Insert mode. Pause in Normal mode to see details in a floating window. `Space q` opens the current buffer’s diagnostics in the window’s **location list**. Use `Space k` for the next entry and `Space j` for the previous one.

| Key | Action |
| --- | --- |
| `Space li` | Run `:checkhealth vim.lsp` |
| `K` / `gl` | Show hover documentation or diagnostics |
| `gd` / `gD` | Go to definition or declaration |
| `gi` / `go` | Go to implementation or type definition |
| `gr` / `gs` | Find references or show signature help |
| `F2` | Rename a symbol |
| `F3` (Normal or Visual) | Format the buffer or selection asynchronously |
| `F4` | Show code actions |

Symbol and formatting shortcuts depend on the attached server. Format on save is off by default. When enabled, OxVim uses the first attached formatting client accepted by `oxvim.formatOnSave.filter`. Set the filter in `config.lua` to choose a specific client, for example:

```lua
oxvim.formatOnSave.enabled = true
oxvim.formatOnSave.pattern = "*.lua"
oxvim.formatOnSave.filter = function(client)
  return client.name == "lua_ls"
end
```

This filter applies only to format on save. Use `F3` for manual formatting.

## Completion

[nvim-cmp](lua/oxvim/core/cmp.lua) suggests language server results, LuaSnip snippets, paths and buffer words. Friendly Snippets supplies templates and lazydev adds Lua module suggestions. Autopairs closes brackets and quotes. Completion also works in `:`, `/` and `?` prompts. Image filenames stay selectable without a file preview.

OxVim also lists the optional `commit`, `vim-dadbot-completion`, and `cmp-tw2css` sources. They are inactive unless you install a plugin that provides them through `oxvim.plugins` in `config.lua`.

| Insert mode | Action |
| --- | --- |
| `Ctrl-Space` | Request suggestions |
| `Tab` / `Shift-Tab` | Move through suggestions or jump between snippet fields when the menu is closed |
| `Ctrl-n` / `Ctrl-p` | Select the next or previous suggestion |
| `Enter` / `Ctrl-e` | Accept the selected item or dismiss the menu |
| `Ctrl-f` / `Ctrl-u` | Scroll documentation down or up |

**Java and Groovy.** Type `ArrayLis` in Java, select `ArrayList` from `java.util` and press Enter. Completion applies the import when the server supplies it. The same workflow works in Groovy and Groovy-based `.gradle` scripts.

**Markdown.** Marksman handles links and navigation. The HTML server supplies tag and attribute completion without formatting the Markdown file. HTML highlighting requires the HTML Tree-sitter parser. Use Enter, `o` or `O` to continue bullets and block quotes.

## Language servers

[lua/oxvim/lsp/init.lua](lua/oxvim/lsp/init.lua) uses Neovim’s native LSP configuration with nvim-lspconfig. Use `:LspInstall lua_ls` to install a server through Mason. Use `:LspSettings lua_ls` for global JSON settings or `:LspSettings local lua_ls` for project settings in `.nlsp-settings/`. Replace `lua_ls` with `buffer` to choose an attached server.

You can also install tools on your `PATH`. For example, these npm packages cover the web servers and PHP.

```sh
npm install -g vscode-langservers-extracted typescript-language-server typescript intelephense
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

### Local tool paths

Run `:lua print(vim.fn.stdpath("data"))` to find Neovim’s data directory. On Linux it defaults to `~/.local/share/nvim`. The paths below are relative to that directory.

| Tool | Expected path |
| --- | --- |
| Marksman fallback | `bin/marksman` |
| HTML server fallback | `html/node_modules/.bin/vscode-html-language-server` |
| Java | `jvm/jdtls/bin/jdtls` with `JAVA_HOME` set to `jvm/jdk25` |
| Groovy | `jvm/jdk/bin/java` running `jvm/groovy.jar` |

[The JVM config](lua/oxvim/jvm.lua) uses a separate JDT LS workspace per project. For Gradle completion it reads the wrapper version, looks for cached Gradle API jars and falls back to `GRADLE_HOME/lib`. Without a wrapper version it looks for Gradle 9.1.0. Adjust the JVM paths there if your tools live elsewhere.

C3 uses `~/.local/c3/c3c` and `~/.local/c3/lib`. Adjust those paths in [lua/oxvim/lsp/init.lua](lua/oxvim/lsp/init.lua) if needed.

---

## Credits

OxVim is heavily inspired by [LunarVim](https://github.com/LunarVim/LunarVim), especially its bootstrap, plugin loader, configuration lifecycle, built-in modules, first-open events, commands, editor defaults, icons and key mappings.

- [**tonybanters/nvim**](https://github.com/tonybanters/nvim)

---

<p align="center">
  <a href="https://github.com/oxodx/nvim/graphs/contributors">Contributors</a> &bull;
  <a href="LICENSE">MIT License</a>
</p>
