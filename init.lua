local source = debug.getinfo(1, "S").source:sub(2)
local config = vim.fs.dirname(vim.fs.abspath(source))
vim.opt.rtp:prepend(config)
require("config.init").init(config)
