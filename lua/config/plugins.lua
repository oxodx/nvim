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

local defaultSnapshotPath = joinPaths(getNeovimBaseDir(), "snapshots",
  "default.json")
local content = vim.fn.readfile(defaultSnapshotPath)
local defaultSha1 = assert(vim.fn.json_decode(content))

local getShortName = function(longName)
  local name = longName:sub(-4) == ".git" and longName:sub(1, -5) or longName
  local slash = name:reverse():find("/", 1, true)
  return slash and name:sub(#name - slash + 2) or longName:gsub("%W+", "_")
end

local getDefaultSha1 = function(spec)
  local shortName = getShortName(spec[1])
  return defaultSha1[shortName] and defaultSha1[shortName].commit
end

if not vim.env.NEOVIM_DEV_MODE then
  for _, spec in ipairs(corePlugins) do
    spec["commit"] = getDefaultSha1(spec)
  end
end

return corePlugins
