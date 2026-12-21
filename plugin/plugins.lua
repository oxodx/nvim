local pluginLoader = require("config.pluginLoader")

vim.api.nvim_create_user_command("PluginsReload", function() pluginLoader.reload() end,
  { desc = "Refresh plugin specs and install missing plugins" })
vim.api.nvim_create_user_command("PluginsInstall", pluginLoader.ensurePlugins,
  { desc = "Install missing plugins from the lockfile" })
vim.api.nvim_create_user_command("PluginsUpdate", pluginLoader.syncCorePlugins,
  { desc = "Update plugins listed in lua/config/plugins.lua" })
vim.api.nvim_create_user_command("PluginsList", function()
  vim.notify(table.concat(pluginLoader.getCorePlugins(), "\n"))
end, { desc = "List enabled core plugins" })
