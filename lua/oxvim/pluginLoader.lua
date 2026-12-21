local pluginLoader = {}

local utils = require("oxvim.utils")
local log = require("oxvim.core.log")

local pluginsDir = joinPaths(getRuntimeDir(), "site", "pack", "lazy", "opt")
local initialized = false

-- Prefer lazy-lock.json unless a bundled snapshot pins core revisions.
function pluginLoader.getSnapshot()
  local path = joinPaths(getNeovimBaseDir(), "snapshots", "default.json")
  if
    vim.env.OXVIM_DEV_MODE
    or vim.env.NEOVIM_DEV_MODE
    or vim.fn.filereadable(path) == 0
  then
    return {}
  end
  return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
end

function pluginLoader.init(opts)
  opts = opts or {}
  if initialized or vim.g.lazy_did_setup then
    return
  end

  local lazyInstallDir = opts.installPath or joinPaths(pluginsDir, "lazy.nvim")

  if not utils.isDirectory(lazyInstallDir) then
    print("Initializing first time setup")
    local corePluginsDir = joinPaths(getNeovimBaseDir(), "plugins")
    if utils.isDirectory(joinPaths(corePluginsDir, "lazy.nvim")) then
      vim.fn.mkdir(pluginsDir, "p")
      for name, kind in vim.fs.dir(corePluginsDir) do
        local dest = joinPaths(pluginsDir, name)
        if kind == "directory" and not vim.uv.fs_stat(dest) then
          utils.fsCopy(joinPaths(corePluginsDir, name), dest)
        end
      end
    else
      local output = vim.fn.system({
        "git",
        "clone",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazyInstallDir,
      })
      if vim.v.shell_error ~= 0 then
        error(output)
      end

      local commit =
        vim.tbl_get(pluginLoader.getSnapshot(), "lazy.nvim", "commit")
      if commit then
        assert(commit:match("^%x+$"), "Invalid lazy.nvim snapshot commit")
        output =
          vim.fn.system({ "git", "-C", lazyInstallDir, "checkout", commit })
        if vim.v.shell_error ~= 0 then
          error(output)
        end
      end
    end
  end

  local rtp = vim.opt.rtp:get()
  local baseDir = vim.fs.normalize(getNeovimBaseDir())
  local idxBase = #rtp + 1
  for i, path in ipairs(rtp) do
    if vim.fs.normalize(path) == baseDir then
      idxBase = i + 1
      break
    end
  end
  table.insert(rtp, idxBase, lazyInstallDir)
  table.insert(rtp, idxBase + 1, joinPaths(pluginsDir, "*"))
  vim.opt.rtp = rtp

  pcall(function()
    local lazyCache = require("lazy.core.cache")
    lazyCache.path = joinPaths(getCacheDir(), "lazy", "luac")
  end)
  initialized = true
end

function pluginLoader.reload(spec, clean)
  local config = require("lazy.core.config")
  local lazy = require("lazy")
  local previous = config.plugins

  if not spec then
    package.loaded["oxvim.plugins"] = nil
    spec = { require("oxvim.plugins"), oxvim.plugins }
  end
  config.options.spec = spec

  require("lazy.core.plugin").load()

  local notInstalledPlugins = vim.tbl_filter(function(plugin)
    return not plugin._.installed
  end, config.plugins)

  require("lazy.manage").clear()

  if #notInstalledPlugins > 0 then
    lazy.install({ wait = true, lockfile = true })
  end

  local removed = vim.tbl_filter(function(plugin)
    local old = previous[plugin.name]
    return old and old.dir == plugin.dir and not config.plugins[plugin.name]
  end, config.to_clean)
  if clean ~= false and #removed > 0 then
    lazy.clean({ wait = true, show = false, plugins = removed })
  end
  vim.api.nvim_exec_autocmds(
    "User",
    { pattern = "LazyReload", modeline = false }
  )
end

function pluginLoader.load(configurations)
  if vim.g.lazy_did_setup then
    return
  end
  log:debug("loading plugins configuration")
  local lazyAvailable, lazy = pcall(require, "lazy")
  if not lazyAvailable then
    log:warn("skipping plugin configuration until lazy.nvim is installed")
    vim.notify(lazy, vim.log.levels.ERROR)
    return
  end

  vim.opt.runtimepath:remove(joinPaths(pluginsDir, "*"))

  local statusOk, err = xpcall(function()
    local opts = vim.deepcopy(oxvim.lazy.opts)
    if not vim.tbl_contains(opts.install.colorscheme, oxvim.colorscheme) then
      table.insert(opts.install.colorscheme, 1, oxvim.colorscheme)
    end
    lazy.setup(
      configurations or { require("oxvim.plugins"), oxvim.plugins },
      opts
    )
  end, debug.traceback)

  if not statusOk then
    log:warn("problems detected while loading plugin configurations")
    log:trace(err)
    vim.notify(err, vim.log.levels.ERROR)
  end
end

function pluginLoader.getCorePlugins()
  local names = {}
  for _, spec in ipairs(require("oxvim.plugins")) do
    if spec.enabled ~= false then
      names[#names + 1] = spec.name
        or vim.fs.basename(spec[1]):gsub("%.git$", "")
    end
  end
  return names
end

function pluginLoader.syncCorePlugins()
  local corePlugins = pluginLoader.getCorePlugins()
  log:trace(
    string.format("Syncing core plugins: [%s]", table.concat(corePlugins, ", "))
  )
  require("lazy").update({ wait = true, plugins = corePlugins })
end

function pluginLoader.ensurePlugins()
  log:debug("calling lazy.install()")
  require("lazy").install({ wait = true, lockfile = true })
end

return pluginLoader
