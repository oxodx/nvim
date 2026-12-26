local M = {}

M.formattersByFiletype = {
  javascript = { "prettier" },
  javascriptreact = { "prettier" },
  ["javascript.jsx"] = { "prettier" },
  typescript = { "prettier" },
  typescriptreact = { "prettier" },
  ["typescript.tsx"] = { "prettier" },
  nix = { "alejandra" },
}

local function conformFor(buf)
  if not M.formattersByFiletype[vim.bo[buf].filetype] then return end
  local conform = require("conform")
  if #conform.list_formatters(buf) > 0 then return conform end
end

function M.manual()
  local buf = vim.api.nvim_get_current_buf()
  local conform = conformFor(buf)
  if conform then
    conform.format({ bufnr = buf, async = true })
    return
  end
  vim.lsp.buf.format({ async = true })
end

function M.setup()
  local group = vim.api.nvim_create_augroup("my.format", { clear = true })

  -- Make the formatting shortcuts work even without a language server.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = vim.tbl_keys(M.formattersByFiletype),
    callback = function(event)
      for _, lhs in ipairs({ "<F3>", "<leader>v" }) do
        vim.keymap.set({ "n", "x" }, lhs, M.manual, {
          buffer = event.buf,
          desc = "Format",
        })
      end
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePre", {
    group = group,
    callback = function(event)
      local buf = event.buf
      if vim.bo[buf].buftype ~= "" then return end

      local conform = conformFor(buf)
      if conform then
        conform.format({ bufnr = buf, timeout_ms = 2000 })
        return
      end

      -- Use the first attached formatter that does not handle saving itself.
      local clients = vim.lsp.get_clients({
        bufnr = buf,
        method = "textDocument/formatting",
      })
      for _, client in ipairs(clients) do
        if not client:supports_method("textDocument/willSaveWaitUntil", buf) then
          vim.lsp.buf.format({ bufnr = buf, id = client.id, timeout_ms = 1000 })
          return
        end
      end
    end,
  })
end

return M
