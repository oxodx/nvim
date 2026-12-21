local M = {}

if vim.fn.has("nvim-0.12") == 0 then
  vim.notify(
    "Please upgrade your Neovim base installation. This installation requires v0.12+",
    vim.log.levels.WARN
  )
  vim.wait(5000)
  vim.cmd.cquit()
end

local modules = require("oxvim.utils.modules")
_G.joinPaths = vim.fs.joinpath
_G.requireClean = modules.requireClean
_G.requireSafe = modules.requireSafe
_G.reload = modules.reload

local function resolveDir(kind, fallback)
  return vim.env["OXVIM_" .. kind .. "_DIR"] or vim.call("stdpath", fallback)
end

function _G.getRuntimeDir()
  return resolveDir("RUNTIME", "data")
end
function _G.getConfigDir()
  return resolveDir("CONFIG", "config")
end
function _G.getCacheDir()
  return resolveDir("CACHE", "cache")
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

  M:setupRuntimePaths(baseDir)

  require("oxvim.pluginLoader").init({
    installPath = self.lazyInstallDir,
  })

  require("oxvim.config"):init()

  local masonBin = joinPaths(vim.fn.stdpath("data"), "mason", "bin")
  local sep = vim.fn.has("win32") == 1 and ";" or ":"
  if
    not vim.tbl_contains(
      vim.split(vim.env.PATH, sep, { plain = true }),
      masonBin
    )
  then
    vim.env.PATH = vim.env.PATH .. sep .. masonBin
  end

  return self
end

function M:setupRuntimePaths(baseDir)
  -- Let Tree-sitter resolve bundled queries and their inherited rules.
  vim.opt.rtp:prepend(joinPaths(baseDir, "lua", "oxvim", "runtime"))

  if not vim.env.OXVIM_RUNTIME_DIR then
    return
  end

  ---@type vim.Option
  local rtp = vim.opt.rtp
  local data = vim.call("stdpath", "data")
  local config = vim.call("stdpath", "config")

  rtp:remove(joinPaths(data, "site"))
  rtp:remove(joinPaths(data, "site", "after"))
  rtp:append(joinPaths(self.runtimeDir, "site"))
  rtp:append(joinPaths(self.runtimeDir, "site", "after"))

  if config ~= baseDir then
    rtp:remove(config)
    rtp:remove(joinPaths(config, "after"))
  end

  rtp:prepend(self.configDir)
  rtp:append(joinPaths(self.configDir, "after"))

  vim.opt.packpath = rtp:get()
end

function M:update()
  local function onComplete(result)
    if result.code ~= 0 then
      vim.notify(result.stderr, vim.log.levels.ERROR)
      return
    end

    vim.loader.reset()
    vim.api.nvim_exec_autocmds("User", {
      pattern = "OxvimPostUpdate",
    })

    vim.notify("OxVim updated. Restart Neovim to load changes.")
  end

  require("oxvim.core.log"):info("Trying to update OxVim")
  vim.api.nvim_exec_autocmds("User", { pattern = "OxvimPreUpdate" })

  vim.system(
    { "git", "pull", "--ff-only" },
    { cwd = getNeovimBaseDir(), text = true },
    vim.schedule_wrap(onComplete)
  )
end

return M
