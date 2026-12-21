local M = {}

if vim.fn.has "nvim-0.12" ~= 1 then
  vim.notify("Please upgrade your Neovim base installation. This installation requires v0.12+", vim.log.levels.WARN)
  vim.wait(5000, function()
    ---@diagnostic disable-next-line: redundant-return-value
    return false
  end)
  vim.cmd("cquit")
end

local modules = require "oxvim.utils.modules"
_G.joinPaths = vim.fs.joinpath
_G.requireClean = modules.requireClean
_G.requireSafe = modules.requireSafe
_G.reload = modules.reload

function _G.getRuntimeDir()
  local runtimeDir = (vim.env.OXVIM_RUNTIME_DIR or vim.env.NVIM_RUNTIME_DIR)
  if not runtimeDir then
    return vim.call("stdpath", "data")
  end
  return runtimeDir
end

function _G.getConfigDir()
  local configDir = (vim.env.OXVIM_CONFIG_DIR or vim.env.NVIM_CONFIG_DIR)
  if not configDir then
    return vim.call("stdpath", "config")
  end
  return configDir
end

function _G.getCacheDir()
  local cacheDir = (vim.env.OXVIM_CACHE_DIR or vim.env.NVIM_CACHE_DIR)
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

  if (vim.env.OXVIM_RUNTIME_DIR or vim.env.NVIM_RUNTIME_DIR) then
    vim.opt.rtp:remove(joinPaths(vim.call("stdpath", "data"), "site"))
    vim.opt.rtp:remove(joinPaths(vim.call("stdpath", "data"), "site", "after"))
    vim.opt.rtp:append(joinPaths(self.runtimeDir, "site"))
    vim.opt.rtp:append(joinPaths(self.runtimeDir, "site", "after"))
    if vim.call("stdpath", "config") ~= baseDir then
      vim.opt.rtp:remove(vim.call("stdpath", "config"))
      vim.opt.rtp:remove(joinPaths(vim.call("stdpath", "config"), "after"))
    end
    vim.opt.rtp:prepend(self.configDir)
    vim.opt.rtp:append(joinPaths(self.configDir, "after"))
    vim.opt.packpath = vim.opt.rtp:get()
  end

  require("oxvim.pluginLoader").init({
    packageRoot = self.packDir,
    installPath = self.lazyInstallDir,
  })

  require("oxvim.config"):init()

  -- Make Mason tools available before the LSP configs resolve executables.
  local masonBin = joinPaths(vim.fn.stdpath("data"), "mason", "bin")
  local sep = vim.fn.has "win32" == 1 and ";" or ":"
  if not vim.tbl_contains(vim.split(vim.env.PATH, sep, { plain = true }), masonBin) then
    vim.env.PATH = vim.env.PATH .. sep .. masonBin
  end

  return self
end

---Fast-forward the configured upstream and refresh Neovim's module cache.
function M:update()
  local base = getNeovimBaseDir()
  require("oxvim.log").logger.info "Trying to update OxVim"
  vim.api.nvim_exec_autocmds("User", { pattern = "OxvimPreUpdate" })
  vim.system({ "git", "pull", "--ff-only" }, { cwd = base, text = true },
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.notify(result.stderr, vim.log.levels.ERROR)
        return
      end
      vim.loader.reset()
      vim.api.nvim_exec_autocmds("User", { pattern = "OxvimPostUpdate" })
      vim.notify("OxVim updated. Restart Neovim to load changes.")
    end))
end

return M
