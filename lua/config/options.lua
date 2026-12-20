local set = vim.opt

-- Line numbers
set.relativenumber = true
set.number = true

-- Indentation and tabs
set.tabstop = 2
set.softtabstop = 2
set.shiftwidth = 2
set.autoindent = true
set.expandtab = true

-- Search settings
set.ignorecase = true
set.smartcase = true

-- Appearance
set.termguicolors = true
set.background = "dark"
set.signcolumn = "yes"

-- Cursor line
set.cursorline = true

-- 80th column
set.colorcolumn = "80"

-- Clipboard
set.clipboard:append("unnamedplus")

-- Backspace
set.backspace = "indent,eol,start"

-- Split windows
set.splitbelow = true
set.splitright = true

-- dw/diw/ciw works on full-word
set.iskeyword:append("-")

-- Keep cursor at least 8 rows from top/bottom
set.scrolloff = 8

-- Undo dir settings
set.swapfile = false
set.backup = false
set.undodir = os.getenv("HOME") .. "/.vim/undodir"
set.undofile = true

-- Incremental search
set.incsearch = true

-- Faster cursor hold
set.updatetime = 50

vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function()
    local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
    local n = info.loclist == 1 and #vim.fn.getloclist(0) or #vim.fn.getqflist()
    local max = math.floor(vim.o.lines * 0.3)
    vim.cmd.resize(math.max(3, math.min(n, max)))
  end,
})

