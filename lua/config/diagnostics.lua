vim.diagnostic.config({
  update_in_insert = true,
  virtual_text = true,
  float = {
    focusable = false,
    border = "rounded",
  },
})

vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end,
})
