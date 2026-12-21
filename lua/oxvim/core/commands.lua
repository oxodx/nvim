local pluginLoader = require("oxvim.pluginLoader")

vim.api.nvim_create_user_command("PluginsReload", function()
  pluginLoader.reload()
end, { desc = "Refresh plugin specs and install missing plugins" })
vim.api.nvim_create_user_command(
  "PluginsInstall",
  pluginLoader.ensurePlugins,
  { desc = "Install missing plugins from the lockfile" }
)
vim.api.nvim_create_user_command(
  "PluginsUpdate",
  pluginLoader.syncCorePlugins,
  { desc = "Update plugins listed in lua/oxvim/plugins.lua" }
)
vim.api.nvim_create_user_command("PluginsList", function()
  vim.notify(table.concat(pluginLoader.getCorePlugins(), "\n"))
end, { desc = "List enabled core plugins" })

vim.api.nvim_create_user_command("OxvimUpdate", function()
  require("oxvim.bootstrap"):update()
end, { desc = "Fast-forward OxVim from its Git upstream" })

vim.api.nvim_create_user_command("OxvimSettings", function(args)
  local path = args.args ~= "" and args.args or "oxvim-settings.lua"
  local utils = require("oxvim.utils")
  if not args.bang and vim.uv.fs_lstat(path) then
    return vim.notify(
      "File exists. Use :OxvimSettings! to overwrite.",
      vim.log.levels.WARN
    )
  end
  utils.generateSettings(path)
end, {
  nargs = "?",
  complete = "file",
  bang = true,
  desc = "Export OxVim settings",
})
