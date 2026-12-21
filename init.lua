assert(vim.fn.has("nvim-0.12") == 1, "This config needs Neovim 0.12 or newer")

local config =
  vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, "S").source:sub(2)))
local join = vim.fs.joinpath
vim.opt.rtp:prepend(config)
vim.opt.rtp:prepend(join(config, "lua", "oxvim", "runtime"))

vim.g.mapleader = " "
vim.g.maplocalleader = " "
require("oxvim.options")
require("oxvim.keymappings")
require("oxvim.core.autocmds")
require("oxvim.core.treesitter")

-- Keep my existing plugin directory and give system tools priority over Mason.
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

require("lazy").setup(require("oxvim.plugins"), {
  root = plugins,
  lockfile = join(config, "lazy-lock.json"),
  install = { colorscheme = { "tokyonight-night" } },
  ui = { border = "rounded" },
  performance = { rtp = { reset = false } },
})

require("oxvim.lsp")
require("oxvim.core.context")
