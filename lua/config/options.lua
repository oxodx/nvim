local undo = vim.fs.joinpath(vim.fn.stdpath("cache"), "undo")
vim.fn.mkdir(undo, "p")

local options = {
  autoindent = true,
  background = "dark",
  backspace = "indent,eol,start",
  backup = false,
  breakindent = true,
  clipboard = "unnamedplus",
  colorcolumn = "80",
  completeopt = { "menuone", "noselect" },
  cursorline = true,
  expandtab = true,
  hlsearch = true,
  ignorecase = true,
  incsearch = true,
  laststatus = 3,
  list = true,
  listchars = { tab = "» ", trail = "·", nbsp = "␣" },
  mouse = "a",
  number = true,
  numberwidth = 4,
  pumheight = 10,
  relativenumber = true,
  ruler = false,
  scrolloff = 8,
  shiftwidth = 2,
  showcmd = false,
  showmode = false,
  sidescrolloff = 8,
  signcolumn = "yes",
  smartcase = true,
  softtabstop = 2,
  splitbelow = true,
  splitright = true,
  swapfile = false,
  tabstop = 2,
  termguicolors = true,
  title = true,
  undodir = undo,
  undofile = true,
  updatetime = 100,
  wrap = false,
  writebackup = false,
}
for key, value in pairs(options) do
  vim.opt[key] = value
end
vim.opt.spelllang:append("cjk")
vim.opt.shortmess:append("cI")
vim.opt.whichwrap:append("<,>,[,],h,l")
vim.opt.iskeyword:append("-")

-- Keep my existing history, but honor `nvim -i`.
if vim.o.shadafile == "" then
  vim.o.shadafile = vim.fs.joinpath(vim.fn.stdpath("cache"), "config.shada")
end
vim.o.errorformat = [[%-G%f:%l:%c: note: %m,%f:%l:%c: %t%*[^:]: %m,%-G%.%#]]
vim.filetype.add({
  extension = { tex = "tex", zir = "zir", cr = "crystal" },
  pattern = { ["[jt]sconfig.*%.json"] = "jsonc" },
})

local severity = vim.diagnostic.severity
local signs = require("config.icons").diagnostics
vim.diagnostic.config({
  virtual_text = true,
  update_in_insert = false,
  underline = true,
  severity_sort = true,
  float = { border = "rounded", source = "always", header = "", prefix = "" },
  signs = {
    text = {
      [severity.ERROR] = signs.Error,
      [severity.WARN] = signs.Warning,
      [severity.HINT] = signs.Hint,
      [severity.INFO] = signs.Information,
    },
  },
})
