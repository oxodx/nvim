local utils = require "oxvim.utils"
local settings = require "oxvim.config.settings"
local log = require "oxvim.log"

local M = {}
local userConfigFile = utils.joinPaths(getConfigDir(), "config.lua")
local mappings = {}

---Get the full path to the user configuration file.
---@return string
function M:getUserConfigPath()
  return userConfigFile
end

---Initialize OxVim defaults before applying user overrides.
function M:init()
  _G.oxvim = vim.deepcopy(require "oxvim.config.defaults")
  settings.loadDefaults()
  require "oxvim.diagnostics"
end

local function readConfig(path)
  if not vim.uv.fs_lstat(path) then
    local example = utils.joinPaths(
      getNeovimBaseDir(), "utils", "installer", "config.example.lua"
    )
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    assert(vim.uv.fs_copyfile(example, path, { excl = true }))
    vim.schedule(function()
      vim.notify_once("Created an example OxVim configuration in " .. path)
    end)
  end

  local overrides = dofile(path)
  if type(overrides) == "table" then
    oxvim = vim.tbl_deep_extend("force", oxvim, overrides)
  end
end

---Apply the user configuration over a fresh copy of the defaults.
---@param configPath? string
function M:load(configPath)
  configPath = configPath or self:getUserConfigPath()
  local previous = oxvim
  _G.oxvim = vim.deepcopy(require "oxvim.config.defaults")
  local ok, err = pcall(readConfig, configPath)
  if not ok then
    _G.oxvim = previous
    vim.schedule(function()
      vim.notify("Invalid OxVim configuration: " .. tostring(err), vim.log.levels.WARN)
    end)
    if vim.g.lazy_did_setup then return false end
  end

  self.configPath = configPath
  if not vim.g.lazy_did_setup then
    vim.g.mapleader = oxvim.leader == "space" and " " or oxvim.leader
    vim.g.maplocalleader = vim.g.mapleader
    require "oxvim.keybinds"
  end
  log.setup()
  settings.loadDiagnostics()
  return true
end

---Apply mappings after plugin setup so user mappings take precedence.
function M:apply()
  local group = vim.api.nvim_create_augroup("oxvim.config", { clear = true })
  if oxvim.reloadConfigOnSave then
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = group,
      pattern = self.configPath,
      callback = function()
        self:reload()
      end,
    })
  end

  for _, key in ipairs(mappings) do
    pcall(vim.keymap.del, key[1], key[2])
  end
  mappings = {}
  for mode, keys in pairs(oxvim.keys) do
    for lhs, rhs in pairs(keys) do
      vim.keymap.set(mode, lhs, rhs)
      table.insert(mappings, { mode, lhs })
    end
  end
  for _, entry in ipairs(oxvim.autocommands) do
    local opts = vim.tbl_extend("force", entry[2], { group = group })
    vim.api.nvim_create_autocmd(entry[1], opts)
  end

  require("oxvim.lsp.utils").setupFormatOnSave()
end

---Reload user settings, plugin specs and the theme on the main loop.
function M:reload()
  vim.schedule(function()
    vim.api.nvim_exec_autocmds("User", { pattern = "OxvimPreReload" })
    if not self:load(self.configPath) then return end
    self:apply()
    require("oxvim.pluginLoader").reload(nil, false)
    vim.cmd.runtime "after/plugin/colors.lua"
    vim.api.nvim_exec_autocmds("User", { pattern = "OxvimPostReload" })
  end)
end

return M
