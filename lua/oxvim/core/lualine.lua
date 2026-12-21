local M = {}

function M.config()
  return {
    active = true,
    options = {
      options = { theme = "auto", icons_enabled = true },
      sections = {
        lualine_c = { "filename", "navic" },
      },
    },
  }
end

return M
