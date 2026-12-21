local M = {}

function M.config()
  return {
    active = true,
    event = "VimEnter",
    options = {
      options = { show_buffer_icons = true, diagnostics = "nvim_lsp" },
    },
  }
end

return M
