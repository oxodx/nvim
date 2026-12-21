local M = {}

function M.check()
  local health = vim.health
  health.start("OxVim setup")

  if vim.fn.has("nvim-0.12") == 1 then
    health.ok("Neovim " .. tostring(vim.version()))
  else
    health.error("OxVim requires Neovim 0.12 or newer")
  end

  local config = package.loaded["oxvim.config"]
  if
    config
    and config.configPath
    and vim.fn.filereadable(config.configPath) == 1
  then
    health.ok("Configuration: " .. config.configPath)
  else
    health.warn(
      "No readable OxVim config loaded",
      "Start Neovim with OxVim's init.lua"
    )
  end

  if vim.g.lazy_did_setup then
    health.ok("lazy.nvim is initialized")
  else
    health.warn("lazy.nvim is not initialized")
  end

  if vim.fn.executable("git") == 1 then
    health.ok("git is available")
  else
    health.error("git is required to install and update plugins")
  end

  health.start("Optional tools")
  for _, tool in ipairs({
    { "rg", "project text search" },
    { "fd", "fast file discovery" },
    { "lazygit", "the LazyGit terminal mapping" },
  }) do
    if vim.fn.executable(tool[1]) == 1 then
      health.ok(tool[1] .. " is available")
    else
      health.info(tool[1] .. " is not installed (" .. tool[2] .. ")")
    end
  end
end

return M
