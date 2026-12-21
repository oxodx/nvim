local baseDir = vim.env.OXVIM_BASE_DIR
  or vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))

if not vim.tbl_contains(vim.opt.rtp:get(), baseDir) then
  vim.opt.rtp:prepend(baseDir)
end

local bootstrap = require("oxvim.bootstrap")
local config = require("oxvim.config")

if vim.g.lazy_did_setup then
  config:reload()
  return
end

bootstrap:init(baseDir)

config:load()
require("oxvim.pluginLoader").load()

-- Register built-ins once, before applying user mappings.
local commands = require("oxvim.core.commands")
commands.load(commands.defaults)
require("oxvim.lsp")
require("oxvim.core.treesitter")
require("oxvim.core.context")

config:apply()

require("oxvim.core.log"):debug("Starting OxVim")
