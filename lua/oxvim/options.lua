-- Line numbers
vim.opt.relativenumber = true
vim.opt.number = true

-- Enable mouse mode
vim.opt.mouse = "a"

-- Indentation and tabs
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.autoindent = true
vim.opt.expandtab = true
vim.opt.breakindent = true

-- Search settings
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Appearance
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.signcolumn = "yes"

-- Keep signcolumn by default
vim.opt.signcolumn = "yes"

-- Cursor line
vim.opt.cursorline = true

-- 80th column
vim.opt.colorcolumn = "80"

-- Clipboard
vim.opt.clipboard:append("unnamedplus")
local clipboardGroup = vim.api.nvim_create_augroup("hostClipboard", { clear = true })
if vim.fn.has("clipboard") == 0 then
  -- Send yanks to the terminal without requesting clipboard reads on paste.
  vim.opt.clipboard:remove("unnamedplus")
  local copyToHost = require("vim.ui.clipboard.osc52").copy("+")
  vim.api.nvim_create_autocmd("TextYankPost", {
    group = clipboardGroup,
    callback = function()
      local event = vim.v.event
      if event.operator == "y" and event.regname == "" and #vim.api.nvim_list_uis() > 0 then
        local lines = vim.deepcopy(event.regcontents)
        if event.regtype == "V" then table.insert(lines, "") end
        copyToHost(lines)
      end
    end,
  })
end

-- Backspace
vim.opt.backspace = "indent,eol,start"

-- Split windows
vim.opt.splitbelow = true
vim.opt.splitright = true

-- dw/diw/ciw works on full-word
vim.opt.iskeyword:append("-")

-- Keep cursor at least 8 rows from top/bottom
vim.opt.scrolloff = 8

-- Undo dir settings
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true

-- Incremental search
vim.opt.incsearch = true

-- Faster cursor hold
vim.opt.updatetime = 50

-- Sets how neovim will display certain whitespace characters in the editor
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Highlight when yanking text
-- Try it with 'yap' in normal mode
-- See ':help vim.highlight.on_yank()'
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function()
    local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
    local n = info.loclist == 1 and #vim.fn.getloclist(0) or #vim.fn.getqflist()
    local max = math.floor(vim.o.lines * 0.3)
    vim.cmd.resize(math.max(3, math.min(n, max)))
  end,
})
