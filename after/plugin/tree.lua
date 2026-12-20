require("nvim-tree").setup({
  hijack_netrw = false, -- Keep Space cd available for :Ex.
})

vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file tree" })
vim.keymap.set("n", "<leader>E", "<cmd>NvimTreeFindFile!<CR>", { desc = "Reveal current file in tree" })
