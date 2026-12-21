local M = {}

if vim.fn.has "nvim-0.12" ~= 1 then
  vim.notify("Please upgrade your Neovim base installation. This installation requires v0.12+", vim.log.levels.WARN)
  vim.wait(5000, function()
    ---@diagnostic disable-next-line: redundant-return-value
    return false
  end)
  vim.cmd("cquit")
end

local uv = vim.loop
local pathSep = uv.os_uname().version:match "Windows" and "\\" or "/"

function _G.joinPaths(...)
  local result = table.concat({ ... }, pathSep)
  return result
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

function M:init(baseDir)
  self.runtimeDir = getRuntimeDir()
  self.configDir = getConfigDir()
  self.cacheDir = getCacheDir()
  self.packDir = joinPaths(self.runtimeDir, "site", "pack")
  self.lazyInstallDir = joinPaths(self.packDir, "lazy", "opt", "lazy.nvim")

  vim.fn.stdpath = function(what)
    if what == "cache" then
      return _G.getCacheDir()
    end
    return vim.call("stdpath", what)
  end

  function _G.getNeovimBaseDir()
    return baseDir
  end

  if os.getenv("NVIM_RUNTIME_DIR") then
    vim.opt.rtp:remove(joinPaths(vim.call("stdpath", "data"), "site"))
    vim.opt.rtp:remove(joinPaths(vim.call("stdpath", "data"), "site", "after"))
    vim.opt.rtp:append(joinPaths(self.runtimeDir, "site"))
    vim.opt.rtp:append(joinPaths(self.runtimeDir, "site", "after"))
    vim.opt.rtp:remove(vim.call("stdpath", "config"))
    vim.opt.rtp:remove(joinPaths(vim.call("stdpath", "config"), "after"))
    vim.opt.rtp:prepend(self.configDir)
    vim.opt.rtp:append(joinPaths(self.configDir, "after"))
    vim.opt.packpath = vim.opt.rtp:get()
  end

  require("oxvim.pluginLoader").init({
    packageRoot = self.packDir,
    installPath = self.lazyInstallDir,
  })

  require("oxvim.config"):init()

  return self
end

return M
