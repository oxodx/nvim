local M = {}

function M.config()
  return {
    active = true,
    options = {
      options = {
        theme = "auto",
        icons_enabled = true,
        globalstatus = true,
        disabled_filetypes = { statusline = { "alpha" } },
      },
      sections = {
        lualine_c = { "filename", "navic" },
      },
    },
  }
end

return M
