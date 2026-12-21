local pluginLoader = require("oxvim.pluginLoader")
local M = {}

local function exportSettings(args)
  local path = args.args ~= "" and args.args or "oxvim-settings.lua"
  local utils = require("oxvim.utils")
  if not args.bang and vim.uv.fs_lstat(path) then
    return vim.notify(
      "File exists. Use :OxvimSettings! to overwrite.",
      vim.log.levels.WARN
    )
  end
  utils.generateSettings(path)
end

local function showInfo()
  local clients = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    table.insert(clients, client.name)
  end
  local stats = require("lazy").stats()
  local lines = {
    "OxVim · Neovim " .. tostring(vim.version()),
    "Config: " .. require("oxvim.config").configPath,
    "Plugins loaded: " .. stats.loaded .. "/" .. stats.count,
    "Filetype: " .. (vim.bo.filetype ~= "" and vim.bo.filetype or "none"),
    "LSP: " .. (#clients > 0 and table.concat(clients, ", ") or "none"),
    "Format on save: " .. (oxvim.formatOnSave.enabled and "on" or "off"),
  }
  if #vim.api.nvim_list_uis() == 0 then
    vim.notify(table.concat(lines, "\n"))
  else
    vim.lsp.util.open_floating_preview(
      lines,
      "text",
      { focus_id = "oxvim.info" }
    )
  end
end

local function toggleFormat()
  local format = oxvim.formatOnSave
  format.enabled = not format.enabled
  require("oxvim.lsp.utils").setupFormatOnSave()
  vim.notify("Format on save " .. (format.enabled and "enabled" or "disabled"))
end

local function pickTheme()
  vim.ui.select({ "tokyonight", "lunar", "onedarker" }, {
    prompt = "OxVim theme (this session)",
  }, function(theme)
    if not theme then
      return
    end
    local previous = oxvim.colorscheme
    oxvim.colorscheme = theme
    local ok, err = pcall(require("oxvim.core.theme").setup)
    if not ok then
      oxvim.colorscheme = previous
      vim.notify(tostring(err), vim.log.levels.ERROR)
    end
  end)
end

local function showHub()
  local actions = {
    { "Find a file", "Telescope find_files" },
    { "Browse recent files", "Telescope oldfiles" },
    { "Browse keymaps", "Telescope keymaps" },
    { "Choose a theme", "OxvimTheme" },
    { "Install language tools", "Mason" },
    { "Manage plugins", "Lazy" },
    { "Check OxVim health", "checkhealth oxvim" },
    { "Edit configuration", "OxvimConfig" },
    { "Reload configuration", "OxvimReload" },
  }
  vim.ui.select(actions, {
    prompt = "OxVim command center",
    format_item = function(action)
      return action[1]
    end,
  }, function(action)
    if action then
      vim.cmd(action[2])
    end
  end)
end

M.defaults = {
  Oxvim = { showHub, "Open the OxVim command center" },
  OxvimTheme = { pickTheme, "Choose a bundled theme for this session" },
  PluginsReload = {
    function()
      pluginLoader.reload()
    end,
    "Refresh plugin specs and install missing plugins",
  },
  PluginsInstall = {
    pluginLoader.ensurePlugins,
    "Install missing plugins from the lockfile",
  },
  PluginsUpdate = { pluginLoader.syncCorePlugins, "Update core plugins" },
  PluginsList = {
    function()
      vim.notify(table.concat(pluginLoader.getCorePlugins(), "\n"))
    end,
    "List enabled core plugins",
  },
  OxvimConfig = {
    function()
      vim.cmd.edit({ args = { require("oxvim.config").configPath } })
    end,
    "Edit OxVim configuration",
  },
  OxvimReload = {
    function()
      require("oxvim.config"):reload()
    end,
    "Reload OxVim configuration",
  },
  OxvimUpdate = {
    function()
      require("oxvim.bootstrap"):update()
    end,
    "Fast-forward OxVim from its Git upstream",
  },
  OxvimSettings = {
    exportSettings,
    "Export OxVim settings",
    { nargs = "?", complete = "file", bang = true },
  },
  OxvimToggleFormatOnSave = { toggleFormat, "Toggle format on save" },
  OxvimInfo = { showInfo, "Show OxVim and current buffer information" },
}

function M.load(commands)
  for name, command in pairs(commands) do
    local opts =
      vim.tbl_extend("force", { desc = command[2] }, command[3] or {})
    vim.api.nvim_create_user_command(name, command[1], opts)
  end
end

return M
