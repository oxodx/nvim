local corePlugins = {
  { "folke/lazy.nvim",      tag = "stable" },
  "nvim-lua/plenary.nvim",
  "nvim-tree/nvim-web-devicons",
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>",    desc = "Toggle file tree" },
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

-- Without an optional snapshot, lazy.nvim manages revisions via its lockfile.
local snapshotPath = joinPaths(getNeovimBaseDir(), "snapshots", "default.json")
if vim.env.NEOVIM_DEV_MODE or vim.fn.filereadable(snapshotPath) == 0 then
  return corePlugins
end

local snapshot = vim.json.decode(table.concat(vim.fn.readfile(snapshotPath), "\n"))
for index, spec in ipairs(corePlugins) do
  local plugin = type(spec) == "string" and { spec } or spec
  local name = plugin.name or vim.fs.basename(plugin[1]):gsub("%.git$", "")
  local revision = snapshot[name]
  if revision and revision.commit then
    plugin.commit = revision.commit
    corePlugins[index] = plugin
  end
end

return corePlugins
