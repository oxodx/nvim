local M = {}

function M.config()
  return {
    active = true,
    options = {
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>o", group = "OxVim" },
        { "<leader>l", group = "Language tools" },
      },
    },
  }
end

return M
