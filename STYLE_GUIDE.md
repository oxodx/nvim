# Neovim Lua Style Guide

Conventions for this [Neovim configuration](README.md). Use them for new code and
for code you touch. Match nearby code when a style-only change would distract
from the fix.

[At a glance](#at-a-glance) · [Formatting](#formatting) · [Names and scope](#names-and-scope) · [Functions and tables](#functions-and-tables) · [Modules](#modules-and-layout) · [Neovim integration](#neovim-integration) · [Documentation and errors](#documentation-and-errors) · [Review checklist](#review-checklist)

## At a glance

| Topic | Convention |
| --- | --- |
| Whitespace | Two spaces, LF line endings, no trailing whitespace, final newline |
| Line length | Aim for 80 columns; don't split a URL or command just to fit |
| Names | `camelCase` for locals and functions, `PascalCase` for classes |
| Strings and calls | Double quotes by default; always use call parentheses |
| Tables | Trailing commas in multiline constructors; dot notation for named fields |
| Modules | Keep reusable code local, expose a small API, and make setup explicit |

## Formatting

[`.editorconfig`](.editorconfig) sets the Lua editing defaults and the rules
LuaLS applies when formatting. The 80-column target is not a hard limit.
Review statement layout, unnecessary semicolons, comment spacing, naming, and
module structure by hand. The formatter leaves semicolons alone because some
are needed to separate statements, and it leaves comment spacing alone to
preserve LuaLS annotations.

- Put one statement per line and omit semicolons. Short guard clauses such
  as `if not path then return end` are fine; expand anything more involved.
- Put spaces around binary operators and after commas, and a space after
  `--` in ordinary comments. Keep parentheses tight: `notify(message)`.
- Indent multiline arguments, tables, and callbacks one level from the line
  that opens them. Don't pad names or values to line up columns.
- Use double quotes unless single quotes avoid escaping embedded double
  quotes. Use parentheses even for a single string or table argument:
  `require("config.options")`, not `require "config.options"`.
- Leave a blank line between function definitions and between distinct steps
  in a longer function.

```lua
local markers = { ".git", ".editorconfig" }

vim.keymap.set("n", "<leader>cr", function()
  local root = vim.fs.root(0, markers)
  vim.notify(root or "No project root found")
end, { desc = "Show project root" })
```

## Names and scope

- Use `local` by default and declare values close to their first use. Set
  globals only when Neovim or a plugin explicitly expects them.
- Name values for their role: `projectRoot` is clearer than `dir` when several
  directories are in scope. Use `i` for loop indices and `_` for ignored values.
- Name predicates like questions: `isScratchBuffer`, `hasFormatter`,
  `canRename`. Use `UPPER_SNAKE_CASE` sparingly for fixed constants.
- Use `PascalCase` for class tables, treating acronyms as words (`XmlDocument`).
  Use `camelCase` for methods. Keep names required by Neovim, plugins, and
  external APIs exactly as defined, even when they use `snake_case`.

```lua
for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
  print(client.name)
end
```

## Functions and tables

- Use `local function name(...)` for named helpers and anonymous functions for
  short callbacks. Validate inputs early and use guard clauses to limit nesting.
- Construct tables with their initial fields in one place. Use `.field` for
  named fields and brackets for indices, computed keys, or keys that aren't
  Lua identifiers: `client.name`, `clients[1]`, `clientsByName[name]`.
- Declare public functions below the module table. Keep metamethods together
  in a local metatable. Use `:` when calling a method that takes `self`.
- Use explicit conversions (`tostring`, `tonumber`) instead of relying on
  coercion. Don't rely on garbage collection to close files or other handles.

Only `nil` and `false` are falsy in Lua. Use `or` for a default only if both
should select that default. The `a and b or c` idiom isn't a true ternary:
use an explicit branch if `b` can be `false` or `nil`.

```lua
local function resolveWrap(wrap)
  if wrap == nil then
    return vim.wo.wrap
  end

  return wrap
end
```

## Modules and layout

| Path | What belongs there |
| --- | --- |
| [`init.lua`](init.lua) | Thin entry point for the configuration |
| [`lua/config/init.lua`](lua/config/init.lua) | Startup order and plugin bootstrap |
| [`lua/config/options.lua`](lua/config/options.lua) | Editor options and diagnostics |
| [`lua/config/keymappings.lua`](lua/config/keymappings.lua) | General editing shortcuts |
| [`lua/config/plugins.lua`](lua/config/plugins.lua) | Plugin specs and small plugin setups |
| [`lua/config/core/`](lua/config/core/) | Larger feature and plugin setups |
| [`lua/config/lsp/`](lua/config/lsp/) | Language servers, LSP mappings, and formatting |
| [`lua/config/runtime/queries/`](lua/config/runtime/queries/) | Local Tree-sitter queries |

Prefer lowercase filenames for new modules. Bind imports locally and use a
name that makes the dependency recognizable: `local telescope = require("telescope")`.
Use `local M = {}` for a module with a public API, keep helpers private, and
return `M` at the end.

A reusable module should not register mappings, autocmds, or change options on
`require`. Put that work in an explicit `setup()` or `init()` function. Startup
files such as `options.lua` are intentionally loaded for their side effects.
When multiple independent instances are needed, expose a constructor rather
than sharing mutable module state.

```lua
local M = {}

local function isFileBuffer(bufnr)
  return vim.bo[bufnr].buftype == ""
end

function M.canFormat(bufnr)
  if not isFileBuffer(bufnr) then
    return false
  end

  return #vim.lsp.get_clients({
    bufnr = bufnr,
    method = "textDocument/formatting",
  }) > 0
end

return M
```

## Neovim integration

- Use `vim.keymap.set()` with a short `desc` so mappings are easy to find in
  WhichKey. Scope LSP- or filetype-specific mappings to their buffers.
- Register related autocmds in a named augroup. Use `{ clear = true }` when
  recreating a group owned by the feature, so re-sourcing doesn't duplicate
  callbacks. Use `event.buf` when the action targets the buffer that fired it.
- Keep plugin-specific setup in the relevant plugin spec or feature module.
  Load plugin dependencies within the appropriate lazy.nvim callback when
  they aren't needed during startup.

```lua
local group = vim.api.nvim_create_augroup("my.cursorline", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "help",
  desc = "Enable cursorline in help windows",
  callback = function()
    vim.wo.cursorline = true
  end,
})
```

## Documentation and errors

Use [LuaLS annotations](https://luals.github.io/wiki/annotations/) for public
functions and helpers whose types or return values aren't obvious. Describe
what the caller needs to know: defaults, side effects, and failure behavior.
Mark an optional parameter with `?` after its name and a nullable return type
with `|nil`.

```lua
--- Find the project root for a buffer.
---@param bufnr? integer Buffer to inspect; defaults to the current buffer.
---@return string|nil root # Project root, or nil if no marker is found.
local function projectRoot(bufnr)
  return vim.fs.root(bufnr or 0, { ".git", ".editorconfig" })
end
```

- Explain *why* when a workaround or constraint isn't obvious from the code.
  Use `TODO:` for planned work and `FIXME:` for a known problem; say what needs
  to change.
- For expected failures such as I/O errors, return `nil, message` (and an error
  code if useful). For programmer mistakes or broken invariants, use `assert`
  or `error`. When an action was triggered by the user, report actionable
  failures at the command or mapping boundary.

## Review checklist

- [ ] Format changed Lua with LuaLS. With `lua_ls` attached, use `Space v` or
      `F3`; see [Diagnostics and LSP](README.md#diagnostics-and-lsp).
- [ ] Review LuaLS diagnostics and run `git diff --check`.
- [ ] Open Neovim and exercise the feature you changed. Check the relevant
      filetype, buffer, or plugin, not just whether startup succeeds.
- [ ] Keep unrelated formatting out of the diff. If a shortcut or behavior
      changed, update the [README](README.md) with it.
