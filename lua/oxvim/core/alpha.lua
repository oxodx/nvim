local M = {}

function M.config()
  return {
    active = true,
    event = "VimEnter",
    options = { header = { "O X V I M" } },
  }
end

function M.setup(_, opts)
  local dashboard = require("alpha.themes.dashboard")
  dashboard.section.header.val = opts.header
  dashboard.section.buttons.val = {
    dashboard.button("f", "Find files", "<cmd>Telescope find_files<CR>"),
    dashboard.button("r", "Recent files", "<cmd>Telescope oldfiles<CR>"),
    dashboard.button("c", "OxVim config", "<cmd>OxvimConfig<CR>"),
    dashboard.button("e", "New file", "<cmd>enew<CR>"),
    dashboard.button("q", "Quit", "<cmd>qa<CR>"),
  }
  require("alpha").setup(dashboard.config)
end

return M
