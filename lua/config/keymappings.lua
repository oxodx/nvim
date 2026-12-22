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
    ["<C-c>"] = { "<Esc>", { desc = "Exit insert mode" } },
    ["<A-j>"] = { "<Esc>:m .+1<CR>==gi", { desc = "Move line down" } },
    ["<A-k>"] = { "<Esc>:m .-2<CR>==gi", { desc = "Move line up" } },
    ["<A-Up>"] = { "<C-\\><C-N><C-w>k", { desc = "Focus window above" } },
    ["<A-Down>"] = { "<C-\\><C-N><C-w>j", { desc = "Focus window below" } },
    ["<A-Left>"] = { "<C-\\><C-N><C-w>h", { desc = "Focus window left" } },
    ["<A-Right>"] = { "<C-\\><C-N><C-w>l", { desc = "Focus window right" } },
  },
  n = {
    ["<Esc>"] = { "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" } },
    J = { "mzJ`z", { desc = "Join lines without moving the cursor" } },
    ["<C-d>"] = { "<C-d>zz", { desc = "Scroll down and center" } },
    ["<C-u>"] = { "<C-u>zz", { desc = "Scroll up and center" } },
    n = { "nzzzv", { desc = "Center next search match" } },
    N = { "Nzzzv", { desc = "Center previous search match" } },
    Q = { "<nop>", { desc = "Disable replay of the last macro" } },
    ["<leader>cd"] = { vim.cmd.Ex, { desc = "Open file explorer" } },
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
    ["<leader>qu"] = { "<cmd>quit<CR>", { desc = "Quit window" } },
    ["<leader>d"] = { [["_d]], { desc = "Delete without yanking" } },
    ["<leader>k"] = { "<cmd>lnext<CR>zz", { desc = "Next location" } },
    ["<leader>j"] = { "<cmd>lprev<CR>zz", { desc = "Previous location" } },
    ["<leader>cc"] = { compileAndRun, { desc = "Compile and run" } },
    ["<leader>cl"] = { "<cmd>cclose<CR>", { desc = "Close quickfix" } },
    ["<leader>co"] = { "<cmd>copen<CR>", { desc = "Open quickfix" } },
    ["<leader>cn"] = { "<cmd>cnext<CR>zz", { desc = "Next quickfix item" } },
    ["<leader>cp"] = { "<cmd>cprev<CR>zz", { desc = "Previous quickfix" } },
    ["<leader>s"] = {
      [[:s/\<<C-r><C-w>\>//gI<Left><Left><Left>]],
      { desc = "Substitute word on current line" },
    },
    ["<leader>x"] = { "<cmd>!chmod +x %<CR>", { desc = "Make executable" } },
    ["<leader>y"] = {
      "<Plug>OSCYankOperator",
      { desc = "Yank to host clipboard" },
    },

    ["<leader>u"] = { "<cmd>UndotreeToggle<CR>", { desc = "Toggle Undotree" } },
    ["<leader>li"] = {
      "<cmd>checkhealth vim.lsp<CR>",
      { desc = "Check LSP health" },
    },
    ["<leader>mm"] = { "<cmd>make<CR>", { desc = "Run make" } },
    ["<C-h>"] = { "<C-w>h", { desc = "Focus window left" } },
    ["<C-j>"] = { "<C-w>j", { desc = "Focus window below" } },
    ["<C-k>"] = { "<C-w>k", { desc = "Focus window above" } },
    ["<C-l>"] = { "<C-w>l", { desc = "Focus window right" } },
    ["<C-Up>"] = { "<cmd>resize -2<CR>", { desc = "Shrink window height" } },
    ["<C-Down>"] = { "<cmd>resize +2<CR>", { desc = "Grow window height" } },
    ["<C-Left>"] = {
      "<cmd>vertical resize -2<CR>",
      { desc = "Narrow window" },
    },
    ["<C-Right>"] = {
      "<cmd>vertical resize +2<CR>",
      { desc = "Widen window" },
    },
    ["<A-j>"] = { ":m .+1<CR>==", { desc = "Move line down" } },
    ["<A-k>"] = { ":m .-2<CR>==", { desc = "Move line up" } },
    ["]q"] = { "<cmd>cnext<CR>zz", { desc = "Next quickfix item" } },
    ["[q"] = { "<cmd>cprev<CR>zz", { desc = "Previous quickfix item" } },
    ["<C-q>"] = { toggleQuickfix, { desc = "Toggle quickfix" } },
  },
  t = {
    ["<Esc><Esc>"] = { "<C-\\><C-n>", { desc = "Exit terminal mode" } },
    ["<C-h>"] = { "<C-\\><C-N><C-w>h", { desc = "Focus window left" } },
    ["<C-j>"] = { "<C-\\><C-N><C-w>j", { desc = "Focus window below" } },
    ["<C-k>"] = { "<C-\\><C-N><C-w>k", { desc = "Focus window above" } },
    ["<C-l>"] = { "<C-\\><C-N><C-w>l", { desc = "Focus window right" } },
  },
  v = {
    ["<"] = { "<gv", { desc = "Unindent and reselect" } },
    [">"] = { ">gv", { desc = "Indent and reselect" } },
    J = { ":m '>+1<CR>gv=gv", { desc = "Move selection down" } },
    K = { ":m '<-2<CR>gv=gv", { desc = "Move selection up" } },
    ["<leader>d"] = { [["_d]], { desc = "Delete without yanking" } },
    ["<leader>y"] = {
      "<Plug>OSCYankVisual",
      { desc = "Yank to host clipboard" },
    },
  },
  x = {
    ["<leader>p"] = { [["_dP]], { desc = "Paste without replacing register" } },
    ["<A-j>"] = { ":m '>+1<CR>gv=gv", { desc = "Move selection down" } },
    ["<A-k>"] = { ":m '<-2<CR>gv=gv", { desc = "Move selection up" } },
  },
  c = {
    ["<C-j>"] = {
      [[pumvisible() ? "\<C-n>" : "\<C-j>"]],
      { expr = true, desc = "Next command-line completion" },
    },
    ["<C-k>"] = {
      [[pumvisible() ? "\<C-p>" : "\<C-k>"]],
      { expr = true, desc = "Previous command-line completion" },
    },
  },
}

if vim.fn.has("mac") == 1 then
  for _, arrow in ipairs({ "Up", "Down", "Left", "Right" }) do
    mappings.n["<A-" .. arrow .. ">"] = mappings.n["<C-" .. arrow .. ">"]
  end
end

for _, mode in ipairs({ "n", "i", "t", "v", "x", "c" }) do
  for lhs, mapping in pairs(mappings[mode]) do
    local opts = vim.tbl_extend("force", { silent = true }, mapping[2])
    vim.keymap.set(mode, lhs, mapping[1], opts)
  end
end
