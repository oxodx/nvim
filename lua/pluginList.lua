return {
  "nvim-lua/plenary.nvim",
  "nvim-tree/nvim-web-devicons",
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
      { "<leader>E", "<cmd>NvimTreeFindFile!<CR>", desc = "Reveal current file in tree" },
    },
    opts = { hijack_netrw = false },
  },
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-path",
  "hrsh7th/cmp-buffer",
  "nvim-telescope/telescope.nvim",
  { "ThePrimeagen/harpoon", branch = "harpoon2", dependencies = { "nvim-lua/plenary.nvim" } },
  "folke/tokyonight.nvim",
  "nvim-lualine/lualine.nvim",
  "brenoprata10/nvim-highlight-colors",
  "tpope/vim-fugitive",
  "mbbill/undotree",
  "ojroques/vim-oscyank",
  "captbaritone/better-indent-support-for-php-with-html",
}

