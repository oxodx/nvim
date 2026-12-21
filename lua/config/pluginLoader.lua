local pluginLoader = {}
local utils = require("config.utils")
local joinPaths = utils.joinPaths
local options

local function git(args)
  local output = vim.fn.system(vim.list_extend({ "git" }, args))
  if vim.v.shell_error ~= 0 then
    error("lazy.nvim bootstrap failed: " .. output)
  end
end

local function bootstrap(path, snapshot)
  if vim.fn.filereadable(joinPaths(path, "lua", "lazy", "init.lua")) == 1 then return end

  local commit
  if vim.fn.filereadable(snapshot) == 1 then
    local lock = vim.json.decode(table.concat(vim.fn.readfile(snapshot), "\n"))
    commit = vim.tbl_get(lock, "lazy.nvim", "commit")
    if commit then
      assert(commit:match("^%x+$"), "Invalid lazy.nvim commit in " .. snapshot)
    end
  end

  local bundled = joinPaths(getNeovimBaseDir(), "plugins", "lazy.nvim")
  if utils.isDirectory(bundled) then
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    utils.fsCopy(bundled, path)
  else
    git({ "clone", "--filter=blob:none", "--branch=stable",
      "https://github.com/folke/lazy.nvim.git", path })
    if commit then git({ "-C", path, "checkout", "--detach", commit }) end
  end
end

function pluginLoader.init(opts)
  if vim.g.lazy_did_setup then return end
  opts = opts or {}
  local root = opts.packageRoot or joinPaths(getRuntimeDir(), "lazy")
  local path = opts.installPath or joinPaths(root, "lazy.nvim")
  local lockfile = opts.lockfile or joinPaths(getConfigDir(), "lazy-lock.json")
  bootstrap(path, opts.snapshot or lockfile)
  vim.opt.rtp:prepend(path)
  options = {
    root = root,
    lockfile = lockfile,
    install = { colorscheme = { "tokyonight" } },
  }
end

function pluginLoader.load(spec)
  if vim.g.lazy_did_setup then return end
  if not options then pluginLoader.init() end
  require("lazy").setup(spec or require("config.plugins"), options)
end

function pluginLoader.ensurePlugins()
  require("lazy").install({ wait = true, lockfile = true })
end

function pluginLoader.reload(spec)
  if not spec then
    package.loaded["config.plugins"] = nil
    spec = require("config.plugins")
  end
  -- Refresh the spec using lazy's own reload path, without running setup twice.
  local config = require("lazy.core.config")
  config.options.spec = spec
  require("lazy.core.plugin").load()
  for _, plugin in pairs(config.plugins) do
    if not plugin._.installed then
      pluginLoader.ensurePlugins()
      break
    end
  end
  vim.api.nvim_exec_autocmds("User", { pattern = "LazyReload", modeline = false })
end

function pluginLoader.getCorePlugins()
  local config = require("lazy.core.config")
  local getName = require("lazy.core.plugin").Spec.get_name
  local names = {}
  for _, spec in ipairs(require("config.plugins")) do
    local name = type(spec) == "string" and getName(spec) or spec.name or getName(spec[1])
    if config.plugins[name] then table.insert(names, name) end
  end
  return names
end

function pluginLoader.syncCorePlugins()
  require("lazy").update({ wait = true, plugins = pluginLoader.getCorePlugins() })
end

return pluginLoader
