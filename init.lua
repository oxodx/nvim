local baseDir = vim.env.NEOVIM_BASE_DIR
    or (function()
      local initPath = debug.getinfo(1, "S").source
      return initPath:sub(2):match("(.*[/\\])"):sub(1, -2)
    end)()

if not vim.tbl_contains(vim.opt.rtp:get(), baseDir) then
  vim.opt.rtp:prepend(baseDir)
end

require("oxvim.bootstrap"):init(baseDir)

vim.diagnostic.enable(true)
vim.o.errorformat = [[%-G%f:%l:%c: note: %m,%f:%l:%c: %t%*[^:]: %m,%-G%.%#]]
require("oxvim.options")
require("oxvim.keybinds")
require("oxvim.diagnostics")

local pluginLoader = require("oxvim.pluginLoader")
if vim.g.lazy_did_setup then
  vim.cmd.runtime "after/plugin/colors.lua"
else
  pluginLoader.load()
end
require("oxvim.config"):apply()
