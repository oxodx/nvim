local M = {}

function M.config()
  return {
    active = true,
    event = "VimEnter",
    options = {
      header = { "O X V I M", "Your Neovim workspace" },
      buttons = {
        { "e", "New file", "enew" },
        { "f", "Find files", "Telescope find_files" },
        { "r", "Recent files", "Telescope oldfiles" },
        { "o", "Command center", "Oxvim" },
        { "c", "OxVim config", "OxvimConfig" },
        { "q", "Quit", "qa" },
      },
      footer = function()
        local stats = require("lazy").stats()
        return ("Neovim %s  ·  %d plugins configured"):format(
          vim.version(),
          stats.count
        )
      end,
    },
  }
end

function M.setup(_, opts)
  local dashboard = require("alpha.themes.dashboard")
  dashboard.section.header.val = opts.header
  dashboard.section.buttons.val = vim.tbl_map(function(button)
    return dashboard.button(
      button[1],
      button[2],
      "<cmd>" .. button[3] .. "<CR>"
    )
  end, opts.buttons)
  dashboard.section.footer.val = opts.footer or ""
  require("alpha").setup(dashboard.config)
end

return M
