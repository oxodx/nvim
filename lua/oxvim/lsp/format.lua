-- Format on save with one attached formatter, unless it already formats on save.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("my.format", { clear = true }),
  callback = function(event)
    local buf = event.buf
    if vim.bo[buf].buftype ~= "" then
      return
    end
    for _, client in
      ipairs(
        vim.lsp.get_clients({ bufnr = buf, method = "textDocument/formatting" })
      )
    do
      if not client:supports_method("textDocument/willSaveWaitUntil", buf) then
        vim.lsp.buf.format({ bufnr = buf, id = client.id, timeout_ms = 1000 })
        return
      end
    end
  end,
})
