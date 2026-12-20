-- Set <space> as the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

vim.keymap.set("n", "<leader>cd", vim.cmd.Ex)

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

-- Diagnostic keymaps
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist,
  { desc = "Open diagnostic [Q]uickfix list" })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not someone will guess without a bit more experience.
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Make it easy to quit vim (Do not consider whether save files or not)
vim.keymap.set('n', '<leader>qu', ':q<CR>')

-- Paste and don't replace clipboard over deleted text
vim.keymap.set("x", "<leader>p", [["_dP]])
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- Sometimes in insert mode, control-c doesn't exactly work like escape
vim.keymap.set("i", "<C-c>", "<Esc>")

-- Add binds for Control J/K to scroll thru quickfix list
vim.keymap.set("n", "<C-j>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-k>", "<cmd>cprev<CR>zz")

-- What the heck is Ex mode?
vim.keymap.set("n", "Q", "<nop>")

vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

vim.keymap.set("n", "<leader>cc", function()
  vim.cmd.write()
  local exe = vim.fn.expand("%:.:r")
  local src = vim.fn.expand("%:.")
  local default = vim.g.last_compile_cmd
      or string.format("gcc -Wall -o %s %s", exe, src)

  local cmd = vim.fn.input({
    prompt = "Compile: ",
    default = default,
    cancelreturn = vim.NIL
  })
  if cmd == vim.NIL or cmd == "" then return end
  vim.g.last_compile_cmd = cmd

  local output = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    vim.fn.setqflist({}, " ", {
      title = cmd,
      lines = output,
      efm = vim.o.errorformat
    })
    vim.cmd.copen()
    return
  end

  local runDefault = vim.g.last_run_cmd or ("./" .. exe)
  local run = vim.fn.input({
    prompt = "Run: ",
    default = runDefault,
    cancelreturn = vim.NIL
  })
  if run == vim.NIL or run == "" then return end
  vim.g.last_run_cmd = run

  vim.cmd("botright 15split | terminal " .. run)
  vim.cmd.startinsert()
end, { desc = "compile + run / qflist on error" })

-- Replace all instances of whatever is under cursor (on line)
vim.keymap.set("n", "<leader>s", [[:s/\<<C-r><C-w>\>//gI<Left><Left><Left>]])

-- Make file executable
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- Yank into clipboard even if on ssh
vim.keymap.set("n", "<leader>y", "<Plug>OSCYankOperator")
vim.keymap.set("v", "<leader>y", "<Plug>OSCYankVisual")

-- Reload without exiting vim
vim.keymap.set("n", "<leader>rl", "<cmd>source ~/.config/nvim/init.lua<cr>")

vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)

-- Quickfix list stuff
vim.keymap.set("n", "<leader>cl", ":cclose<CR>", { silent = true })
vim.keymap.set("n", "<leader>co", ":copen<CR>", { silent = true })
vim.keymap.set("n", "<leader>cn", ":cnext<CR>zz")
vim.keymap.set("n", "<leader>cp", ":cprev<CR>zz")
vim.keymap.set("n", "<leader>li", ":checkhealth vim.lsp<CR>",
  { desc = "LSP Info" })

-- Run make in current working directory
vim.keymap.set("n", "<leader>mm", "<cmd>make<CR>")

-- Source file
vim.keymap.set("n", "<leader><leader>", function()
  vim.cmd("so")
end)
