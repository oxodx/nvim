-- Minimal sticky context header. Replaces nvim-treesitter-context.
-- Shows the first line of the enclosing function/class pinned to the
-- top of the window when that line has scrolled offscreen above.
--
-- One level of context only (innermost enclosing). Extend CONTEXT_TYPES
-- to support more languages or richer node kinds.
--
-- Toggle:
--   <leader>th  hide
--   <leader>tu  unhide

local M = { enabled = true }
local ctxBuf, ctxWin

local CONTEXT_TYPES = {
  -- C / PHP
  function_definition = true,
  method_declaration = true,
  class_declaration = true,
  -- Lua
  function_declaration = true,
  -- Rust
  function_item = true,
  impl_item = true,
  trait_item = true,
  -- Go (function_declaration shared)
  -- JS
  method_definition = true,
  arrow_function = true,
  -- Zig
  fn_proto = true,
  -- Nix
  function_expression = true,
}

local function closeCtx()
  if ctxWin and vim.api.nvim_win_is_valid(ctxWin) then
    vim.api.nvim_win_close(ctxWin, true)
  end
  ctxWin = nil
end

local function updateCtx()
  if not M.enabled then
    closeCtx()
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local node = vim.treesitter.get_node()
  if not node then
    closeCtx()
    return
  end

  while node and not CONTEXT_TYPES[node:type()] do
    node = node:parent()
  end
  if not node then
    closeCtx()
    return
  end

  local sr = node:start()
  local topVisible = vim.fn.line("w0") - 1
  if sr >= topVisible then
    closeCtx()
    return
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, sr, sr + 1, false)
  if #lines == 0 then
    closeCtx()
    return
  end

  if not ctxBuf or not vim.api.nvim_buf_is_valid(ctxBuf) then
    ctxBuf = vim.api.nvim_create_buf(false, true)
    vim.bo[ctxBuf].buftype = "nofile"
  end
  vim.api.nvim_buf_set_lines(ctxBuf, 0, -1, false, lines)
  vim.bo[ctxBuf].filetype = vim.bo[bufnr].filetype

  local config = {
    relative = "win",
    win = vim.api.nvim_get_current_win(),
    row = 0,
    col = 0,
    width = vim.api.nvim_win_get_width(0),
    height = 1,
    focusable = false,
    style = "minimal",
    zindex = 20,
  }
  if ctxWin and vim.api.nvim_win_is_valid(ctxWin) then
    vim.api.nvim_win_set_config(ctxWin, config)
  else
    ctxWin = vim.api.nvim_open_win(ctxBuf, false, config)
    vim.wo[ctxWin].winhighlight = "Normal:OxContext,NormalFloat:OxContext"
  end
end

--- Register the sticky context header and its toggle mappings.
function M.setup()
  vim.api.nvim_set_hl(0, "OxContext", { link = "NormalFloat", default = true })

  local group = vim.api.nvim_create_augroup("OxContext", { clear = true })
  vim.api.nvim_create_autocmd(
    { "CursorMoved", "CursorMovedI", "WinScrolled", "BufEnter" },
    {
      group = group,
      callback = updateCtx,
    }
  )
  vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave" }, {
    group = group,
    callback = closeCtx,
  })

  vim.keymap.set("n", "<leader>th", function()
    M.enabled = false
    closeCtx()
  end, { desc = "Hide context header" })

  vim.keymap.set("n", "<leader>tu", function()
    M.enabled = true
    updateCtx()
  end, { desc = "Unhide context header" })
end

return M
