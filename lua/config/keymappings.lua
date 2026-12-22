local function toggleQuickfix()
  if vim.fn.getqflist({ winid = 0 }).winid ~= 0 then
    vim.cmd.cclose()
  else
    vim.cmd.copen()
  end
end

local function compileAndRun()
  vim.cmd.write()
  local exe = vim.fn.expand("%:.:r")
  local src = vim.fn.expand("%:.")
  local default = vim.g.last_compile_cmd
      or string.format("gcc -Wall -o %s %s", exe, src)

  local cmd = vim.fn.input({
    prompt = "Compile: ",
    default = default,
    cancelreturn = vim.NIL,
  })
  if cmd == vim.NIL or cmd == "" then
    return
  end
  vim.g.last_compile_cmd = cmd

  local output = vim.fn.systemlist(cmd)
  if vim.v.shell_error ~= 0 then
    vim.fn.setqflist({}, " ", {
      title = cmd,
      lines = output,
      efm = vim.o.errorformat,
    })
    vim.cmd.copen()
    return
  end

  local runDefault = vim.g.last_run_cmd or ("./" .. exe)
  local run = vim.fn.input({
    prompt = "Run: ",
    default = runDefault,
    cancelreturn = vim.NIL,
  })
  if run == vim.NIL or run == "" then
    return
  end
  vim.g.last_run_cmd = run

  vim.cmd("botright 15split | terminal " .. run)
  vim.cmd.startinsert()
end

local mappings = {
  i = {
    ["<C-c>"] = "<Esc>",
    ["<A-j>"] = "<Esc>:m .+1<CR>==gi",
    ["<A-k>"] = "<Esc>:m .-2<CR>==gi",
    ["<A-Up>"] = "<C-\\><C-N><C-w>k",
    ["<A-Down>"] = "<C-\\><C-N><C-w>j",
    ["<A-Left>"] = "<C-\\><C-N><C-w>h",
    ["<A-Right>"] = "<C-\\><C-N><C-w>l",
  },
  n = {
    ["<Esc>"] = "<cmd>nohlsearch<CR>",
    ["J"] = "mzJ`z",
    ["<C-d>"] = "<C-d>zz",
    ["<C-u>"] = "<C-u>zz",
    ["n"] = "nzzzv",
    ["N"] = "Nzzzv",
    ["Q"] = "<nop>",
    ["<leader>cd"] = vim.cmd.Ex,
    ["<leader>q"] = {
      vim.diagnostic.setloclist,
      { desc = "Buffer diagnostics" },
    },
    ["<leader>dg"] = {
      function()
        require("config.core.docGen").generateDoc()
      end,
      { desc = "Generate documentation" },
    },
    ["<leader>qq"] = {
      function()
        require("config.core.quickFormat")()
      end,
      { desc = "Split arguments across lines" },
    },
    ["<leader>qu"] = "<cmd>quit<CR>",
    ["<leader>d"] = [["_d]],
    ["<leader>k"] = "<cmd>lnext<CR>zz",
    ["<leader>j"] = "<cmd>lprev<CR>zz",
    ["<leader>cc"] = { compileAndRun, { desc = "Compile and run" } },
    ["<leader>cl"] = "<cmd>cclose<CR>",
    ["<leader>co"] = "<cmd>copen<CR>",
    ["<leader>cn"] = "<cmd>cnext<CR>zz",
    ["<leader>cp"] = "<cmd>cprev<CR>zz",
    ["<leader>s"] = [[:s/\<<C-r><C-w>\>//gI<Left><Left><Left>]],
    ["<leader>x"] = "<cmd>!chmod +x %<CR>",
    ["<leader>y"] = "<Plug>OSCYankOperator",

    ["<leader>u"] = "<cmd>UndotreeToggle<CR>",
    ["<leader>li"] = "<cmd>checkhealth vim.lsp<CR>",
    ["<leader>mm"] = "<cmd>make<CR>",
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
  t = {
    ["<Esc><Esc>"] = { "<C-\\><C-n>", { desc = "Exit terminal mode" } },
    ["<C-h>"] = "<C-\\><C-N><C-w>h",
    ["<C-j>"] = "<C-\\><C-N><C-w>j",
    ["<C-k>"] = "<C-\\><C-N><C-w>k",
    ["<C-l>"] = "<C-\\><C-N><C-w>l",
  },
  v = {
    ["<"] = "<gv",
    [">"] = ">gv",
    ["J"] = ":m '>+1<CR>gv=gv",
    ["K"] = ":m '<-2<CR>gv=gv",
    ["<leader>d"] = [["_d]],
    ["<leader>y"] = "<Plug>OSCYankVisual",
  },
  x = {
    ["<leader>p"] = [["_dP]],
    ["<A-j>"] = ":m '>+1<CR>gv=gv",
    ["<A-k>"] = ":m '<-2<CR>gv=gv",
  },
  c = {
    ["<C-j>"] = { [[pumvisible() ? "\<C-n>" : "\<C-j>"]], { expr = true } },
    ["<C-k>"] = { [[pumvisible() ? "\<C-p>" : "\<C-k>"]], { expr = true } },
  },
}

if vim.fn.has("mac") == 1 then
  for _, arrow in ipairs({ "Up", "Down", "Left", "Right" }) do
    mappings.n["<A-" .. arrow .. ">"] = mappings.n["<C-" .. arrow .. ">"]
  end
end

for _, mode in ipairs({ "n", "i", "t", "v", "x", "c" }) do
  for lhs, rhs in pairs(mappings[mode]) do
    local opts = { silent = true }
    if type(rhs) == "table" then
      opts = vim.tbl_extend("force", opts, rhs[2])
      rhs = rhs[1]
    end
    vim.keymap.set(mode, lhs, rhs, opts)
  end
end
