local baseDir = vim.env.NEOVIM_BASE_DIR
    or (function()
      local initPath = debug.getinfo(1, "S").source
      return initPath:sub(2):match("(.*[/\\])"):sub(1, -2)
    end)()

if not vim.tbl_contains(vim.opt.rtp:get(), baseDir) then
  vim.opt.rtp:prepend(baseDir)
end

if vim.g.lazy_did_setup then
  require("oxvim.config"):reload()
  return
end

require("oxvim.bootstrap"):init(baseDir)
local config = require "oxvim.config"
config:load()

local plugins = require "oxvim.plugins"
require("oxvim.pluginLoader").load({ plugins, oxvim.plugins })

config:apply()
require("oxvim.core.theme").setup()
