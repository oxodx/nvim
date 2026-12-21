local M = {}

function M.config()
  return {
    active = true,
    event = "VeryLazy",
    options = {
      preset = "classic",
      win = { border = "single", padding = { 2, 2 }, wo = { winblend = 0 } },
      sort = { "local", "order", "group", "alphanum", "mod", "lower", "icase" },
      expand = 1,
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
