local M = {}

local modeAdapters = {
  insertMode = "i",
  normalMode = "n",
  termMode = "t",
  visualMode = "v",
  visualBlockMode = "x",
  commandMode = "c",
  operatorPendingMode = "o",
}

local function toggleQuickfix()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
    vim.cmd.cclose()
  else
    vim.cmd.copen()
  end
end

local defaults = {
  insertMode = {
    ["<A-j>"] = "<Esc>:m .+1<CR>==gi",
    ["<A-k>"] = "<Esc>:m .-2<CR>==gi",
    ["<A-Up>"] = "<C-\\><C-N><C-w>k",
    ["<A-Down>"] = "<C-\\><C-N><C-w>j",
    ["<A-Left>"] = "<C-\\><C-N><C-w>h",
    ["<A-Right>"] = "<C-\\><C-N><C-w>l",
  },
  normalMode = {
    ["<C-h>"] = "<C-w>h",
    ["<C-j>"] = "<C-w>j",
    ["<C-k>"] = "<C-w>k",
    ["<C-l>"] = "<C-w>l",
    ["<C-Up>"] = "<cmd>resize -2<CR>",
    ["<C-Down>"] = "<cmd>resize +2<CR>",
    ["<C-Left>"] = "<cmd>vertical resize -2<CR>",
    ["<C-Right>"] = "<cmd>vertical resize +2<CR>",
    ["<A-j>"] = ":m .+1<CR>==",
    ["<A-k>"] = ":m .-2<CR>==",
    ["]q"] = "<cmd>cnext<CR>zz",
    ["[q"] = "<cmd>cprev<CR>zz",
    ["<C-q>"] = { toggleQuickfix, { desc = "Toggle quickfix" } },
  },
  termMode = {
    ["<C-h>"] = "<C-\\><C-N><C-w>h",
    ["<C-j>"] = "<C-\\><C-N><C-w>j",
    ["<C-k>"] = "<C-\\><C-N><C-w>k",
    ["<C-l>"] = "<C-\\><C-N><C-w>l",
  },
  visualMode = { ["<"] = "<gv", [">"] = ">gv" },
  visualBlockMode = {
    ["<A-j>"] = ":m '>+1<CR>gv=gv",
    ["<A-k>"] = ":m '<-2<CR>gv=gv",
  },
  commandMode = {
    ["<C-j>"] = { [[pumvisible() ? "\<C-n>" : "\<C-j>"]], { expr = true } },
    ["<C-k>"] = { [[pumvisible() ? "\<C-p>" : "\<C-k>"]], { expr = true } },
  },
}

if vim.fn.has "mac" == 1 then
  for _, arrow in ipairs { "Up", "Down", "Left", "Right" } do
    defaults.normalMode["<A-" .. arrow .. ">"] = defaults.normalMode["<C-" .. arrow .. ">"]
  end
end

function M.getDefaults()
  return vim.deepcopy(defaults)
end

function M.setKeymaps(mode, key, value)
  mode = modeAdapters[mode] or mode
  local opts = { silent = true }
  if type(value) == "table" then
    opts = vim.tbl_extend("force", opts, value[2] or {})
    value = value[1]
  end
  if value then
    vim.keymap.set(mode, key, value, opts)
  else
    pcall(vim.keymap.del, mode, key, { buffer = opts.buffer })
  end
end

function M.loadMode(mode, keymaps)
  for key, value in pairs(keymaps) do
    M.setKeymaps(mode, key, value)
  end
end

function M.load(keymaps)
  for mode, mappings in pairs(keymaps or {}) do
    M.loadMode(mode, mappings)
  end
end

function M.clear(keymaps)
  for mode, mappings in pairs(keymaps) do
    for key in pairs(mappings) do
      M.setKeymaps(mode, key, false)
    end
  end
end

function M.loadDefaults()
  require "oxvim.keybinds"
  M.load(defaults)
end

function M.emptyKeys()
  local keys = {}
  for mode in pairs(modeAdapters) do keys[mode] = {} end
  return keys
end

return M
