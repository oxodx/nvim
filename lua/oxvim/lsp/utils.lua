local utils = {}

function utils.formatFilter(client)
  return not client:supports_method "textDocument/willSaveWaitUntil"
end

function utils.setupFormatOnSave()
  local group = vim.api.nvim_create_augroup("oxvim.format", { clear = true })
  local opts = oxvim.formatOnSave
  if not opts.enabled then return end

  vim.api.nvim_create_autocmd("BufWritePre", {
    group = group,
    pattern = opts.pattern,
    callback = function(event)
      local buf = event.buf
      if vim.bo[buf].buftype ~= "" then return end
      local clients = vim.lsp.get_clients {
        bufnr = buf,
        method = "textDocument/formatting",
      }
      for _, client in ipairs(clients) do
        if not opts.filter or opts.filter(client) then
          vim.lsp.buf.format {
            bufnr = buf,
            id = client.id,
            timeout_ms = opts.timeout,
          }
          return
        end
      end
    end,
  })
end

return utils
