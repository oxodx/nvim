local M = {}
local utils = require "oxvim.utils"
local joinPaths = utils.joinPaths

function M.loadDefaultOptions()
  local undoDir = joinPaths(getCacheDir(), "undo")
  if not utils.isDirectory(undoDir) then
    vim.fn.mkdir(undoDir, "p")
  end

  local defaultOptions = {
    autoindent = true,
    background = "dark",
    backspace = "indent,eol,start",
    backup = false,
    breakindent = true,
    clipboard = "unnamedplus",
    cmdheight = 1,
    colorcolumn = "80",
    completeopt = { "menuone", "noselect" },
    conceallevel = 0,
    cursorline = true,
    expandtab = true,
    fileencoding = "utf-8",
    foldmethod = "manual",
    foldexpr = "",
    hidden = true,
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
    timeoutlen = 1000,
    title = true,
    undodir = undoDir,
    undofile = true,
    updatetime = 100,
    wrap = false,
    writebackup = false,
  }

  -- Respect an explicit -i argument, including -i NONE.
  if vim.o.shadafile == "" then
    defaultOptions.shadafile = joinPaths(getCacheDir(), "oxvim.shada")
  end

  for key, value in pairs(defaultOptions) do
    vim.opt[key] = value
  end
  vim.opt.spelllang:append "cjk"
  vim.opt.shortmess:append "cI"
  vim.opt.whichwrap:append "<,>,[,],h,l"
  vim.opt.iskeyword:append "-"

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
    group = vim.api.nvim_create_augroup("oxvim.quickfix", { clear = true }),
    pattern = "qf",
    callback = function()
      local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
      local n = info.loclist == 1 and #vim.fn.getloclist(0) or #vim.fn.getqflist()
      local max = math.floor(vim.o.lines * 0.3)
      vim.cmd.resize(math.max(3, math.min(n, max)))
    end,
  })
end

function M.loadDiagnostics()
  vim.diagnostic.enable(true)
  local signs = oxvim.icons.diagnostics
  vim.diagnostic.config {
    virtual_text = true,
    update_in_insert = false,
    underline = true,
    severity_sort = true,
    float = {
      focusable = true,
      style = "minimal",
      border = "rounded",
      source = "always",
      header = "",
      prefix = "",
    },
    signs = { text = {
      [vim.diagnostic.severity.ERROR] = oxvim.useIcons and signs.Error or "E",
      [vim.diagnostic.severity.WARN] = oxvim.useIcons and (signs.Warn or signs.Warning) or "W",
      [vim.diagnostic.severity.HINT] = oxvim.useIcons and signs.Hint or "H",
      [vim.diagnostic.severity.INFO] = oxvim.useIcons and (signs.Info or signs.Information) or "I",
    } },
  }
end

function M.loadHeadlessOptions()
  vim.opt.shortmess = ""
  vim.opt.more = false
  vim.opt.cmdheight = 9999
  vim.opt.columns = 9999
  vim.opt.swapfile = false
end

function M.loadDefaults()
  vim.o.errorformat = [[%-G%f:%l:%c: note: %m,%f:%l:%c: %t%*[^:]: %m,%-G%.%#]]
  vim.filetype.add {
    extension = { tex = "tex", zir = "zir", cr = "crystal" },
    pattern = { ["[jt]sconfig.*%.json"] = "jsonc" },
  }
  -- Keep editing behavior consistent in scripts and interactive sessions.
  M.loadDefaultOptions()
  if #vim.api.nvim_list_uis() == 0 then M.loadHeadlessOptions() end
end

return M
