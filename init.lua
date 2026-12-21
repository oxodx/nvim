local baseDir = vim.env.NEOVIM_BASE_DIR
  or (function()
    local initPath = debug.getinfo(1, "S").source
    return initPath:sub(2):match("(.*[/\\])"):sub(1, -2)
  end)()

if not vim.tbl_contains(vim.opt.rtp:get(), baseDir) then
  vim.opt.rtp:prepend(baseDir)
end

if vim.fn.has "nvim-0.10" ~= 1 then
  vim.notify("Please upgrade your Neovim base installation. This installation requires v0.10+", vim.log.levels.WARN)
  vim.wait(5000, function()
    ---@diagnostic disable-next-line: redundant-return-value
    return false
  end)
  vim.cmd("cquit")
end

vim.diagnostic.enable(true)
vim.o.errorformat = [[%-G%f:%l:%c: note: %m,%f:%l:%c: %t%*[^:]: %m,%-G%.%#]]
require("config.options")
require("config.keybinds")
require("config.diagnostics")

local uv = vim.loop
local pathSep = uv.os_uname().version:match "Windows" and "\\" or "/"

function _G.joinPaths(...)
  local result = table.concat({...}, pathSep)
  return result
end

function _G.getNeovimBaseDir()
  return baseDir
end

function _G.getRuntimeDir()
  local runtimeDir = os.getenv("NVIM_RUNTIME_DIR")
  if not runtimeDir then
    return vim.call("stdpath", "data")
  end
  return runtimeDir
end

function _G.getConfigDir()
  local configDir = os.getenv("NVIM_CONFIG_DIR")
  if not configDir then
    return vim.call("stdpath", "config")
  end
  return configDir
end

function _G.getCacheDir()
  local cacheDir = os.getenv("NVIM_CACHE_DIR")
  if not cacheDir then
    return vim.call("stdpath", "cache")
  end
  return cacheDir
end

local pluginLoader = require("config.pluginLoader")
pluginLoader.init()
pluginLoader.load()
