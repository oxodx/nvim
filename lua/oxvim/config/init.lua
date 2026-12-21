local M = {}

local userConfigDir = getConfigDir()
local userConfigFile = joinPaths(userConfigDir, "config.lua")
local mappings = {}

function M:getUserConfigPath()
  return userConfigFile
end

function M:init()
  local previous = _G.oxvim
  _G.oxvim = vim.deepcopy(require "oxvim.config.defaults")
  if vim.fn.filereadable(userConfigFile) == 1 then
    local ok, overrides = pcall(dofile, userConfigFile)
    if not ok then
      _G.oxvim = previous or vim.deepcopy(require "oxvim.config.defaults")
      vim.notify(overrides, vim.log.levels.ERROR)
      return false
    end
    if type(overrides) == "table" then
      oxvim = vim.tbl_deep_extend("force", oxvim, overrides)
    end
  end
  if not previous then
    vim.g.mapleader = oxvim.leader == "space" and " " or oxvim.leader
    vim.g.maplocalleader = vim.g.mapleader
  end
  return true
end

function M:apply()
  local group = vim.api.nvim_create_augroup("oxvim.config", { clear = true })
  if oxvim.reloadConfigOnSave then
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = group,
      pattern = userConfigFile,
      callback = function()
        if self:init() then
          self:apply()
          vim.cmd.runtime "after/plugin/colors.lua"
        end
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
  require("oxvim.log").setup()
  local signs = oxvim.icons.diagnostics
  vim.diagnostic.config {
    signs = { text = {
      [vim.diagnostic.severity.ERROR] = oxvim.useIcons and signs.Error or "E",
      [vim.diagnostic.severity.WARN] = oxvim.useIcons and signs.Warn or "W",
      [vim.diagnostic.severity.HINT] = oxvim.useIcons and signs.Hint or "H",
      [vim.diagnostic.severity.INFO] = oxvim.useIcons and signs.Info or "I",
    } },
  }
end

return M
