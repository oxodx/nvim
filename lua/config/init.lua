local M = { didInit = false }

--- Load editor settings, plugins, and language servers once.
---@param config string Absolute path to this configuration directory.
function M.init(config)
  if vim.fn.has("nvim-0.12") == 0 then
    vim.api.nvim_echo({
      { "This config requires Neovim >= 0.12.0\n", "ErrorMsg" },
      { "Press any key to exit", "MoreMsg" },
    }, true, {})
    vim.fn.getchar()
    vim.cmd.quit()
  end

  if M.didInit then return end
  M.didInit = true

  local success, err = pcall(function()
    local join = vim.fs.joinpath
    vim.opt.rtp:prepend(join(config, "lua", "config", "runtime"))

    vim.g.mapleader = " "
    vim.g.maplocalleader = " "
    require("config.options")
    require("config.keymappings")
    require("config.core.autocmds")
    require("config.core.treesitter")

    local data = vim.fn.stdpath("data")
    local plugins = join(data, "site", "pack", "lazy", "opt")
    local lazy = join(plugins, "lazy.nvim")
    if not vim.uv.fs_stat(lazy) then
      local output = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazy,
      })
      assert(vim.v.shell_error == 0, output)
    end
    vim.opt.rtp:prepend(lazy)

    local mason = join(data, "mason", "bin")
    local sep = vim.fn.has("win32") == 1 and ";" or ":"
    local path = vim.env.PATH or ""
    if not vim.tbl_contains(vim.split(path, sep, { plain = true }), mason) then
      vim.env.PATH = path == "" and mason or path .. sep .. mason
    end

    require("lazy").setup(require("config.plugins"), {
      root = plugins,
      lockfile = join(config, "lazy-lock.json"),
      install = { colorscheme = { "habamax" } },
      ui = { border = "rounded" },
      performance = { rtp = { reset = false } },
    })

    require("config.lsp")
    require("config.core.context").setup()
  end)
  if not success then
    M.didInit = false
    error(err, 0)
  end
end

return M
