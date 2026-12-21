local corePlugins = {
  { "folke/lazy.nvim",       tag = "stable" },
  { "folke/tokyonight.nvim", priority = 1000 },
  "nvim-lua/plenary.nvim",
  "nvim-tree/nvim-web-devicons",
  { "Tastyep/structlog.nvim",             lazy = true },
  { "nvim-lualine/lualine.nvim",          opts = { options = { theme = "auto", icons_enabled = oxvim.useIcons } } },
  { "brenoprata10/nvim-highlight-colors", opts = {} },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    cmd = "WhichKey",
    keys = {
      { "<leader>?", function() require("which-key").show({ global = true }) end, desc = "Show keymaps" },
    },
    opts = {
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>l", group = "Language tools" },
      },
    },
  },

  -- Keep the local server settings in plugin/lsp.lua. Mason adds tools to PATH.
  "neovim/nvim-lspconfig",
  { "mason-org/mason.nvim", opts = { PATH = "append" } },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = { automatic_enable = { exclude = { "jdtls", "groovyls", "marksman" } } },
  },
  {
    "tamago324/nlsp-settings.nvim",
    dependencies = { "neovim/nvim-lspconfig" },
    config = function()
      require("nlspsettings").setup()
      require("oxvim.serverSettings").setupCommands()
    end,
  },
  { "folke/lazydev.nvim",   ft = "lua",                opts = {} },

  -- Completion sources register themselves in after/plugin.
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-path",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-cmdline",
  "saadparwaiz1/cmp_luasnip",
  { "rafamadriz/friendly-snippets", enabled = oxvim.builtin.luasnip.sources.friendlySnippets },
  {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load()
      require("luasnip.loaders.from_lua").lazy_load()
      require("luasnip.loaders.from_snipmate").lazy_load()
    end,
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup()
      require("cmp").event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
    end,
  },
  { "nvim-treesitter/nvim-treesitter", branch = "main",     lazy = false },
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    main = "ts_context_commentstring",
    opts = { enable_autocmd = false }
  },
  {
    "numToStr/Comment.nvim",
    main = "Comment",
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
    opts = function()
      return { pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook() }
    end,
  },

  "nvim-telescope/telescope.nvim",
  {
    "nvim-telescope/telescope-fzf-native.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    cond = vim.fn.executable("cc") == 1,
    build = vim.fn.executable("make") == 1 and "make"
        or "mkdir -p build && cc -O3 -fPIC -std=gnu99 -shared src/fzf.c -o build/libfzf.so",
  },
  {
    "ahmedkhalf/project.nvim",
    main = "project_nvim",
    opts = {
      manual_mode = true,
      detection_methods = { "pattern" },
      patterns = { ".git", "settings.gradle", "settings.gradle.kts", "pom.xml", "Makefile", "package.json" },
    },
  },
  { "ThePrimeagen/harpoon",            branch = "harpoon2", dependencies = { "nvim-lua/plenary.nvim" } },
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>",    desc = "Toggle file tree" },
      { "<leader>E", "<cmd>NvimTreeFindFile!<CR>", desc = "Reveal current file in tree" },
    },
    opts = {
      hijack_netrw = false,
      renderer = { icons = { show = {
        file = oxvim.useIcons, folder = oxvim.useIcons, git = oxvim.useIcons,
      } } },
    },
  },
  {
    "tamago324/lir.nvim",
    keys = {
      { "<leader>fd", function() require("lir.float").toggle() end, desc = "Browse directory" },
    },
    config = function()
      local actions = require("lir.actions")
      require("lir").setup({
        devicons = { enable = oxvim.useIcons },
        mappings = {
          ["<CR>"] = actions.edit,
          l = actions.edit,
          h = actions.up,
          q = actions.quit,
          ["."] = actions.toggle_show_hidden,
          ["<C-v>"] = actions.vsplit,
          ["<C-s>"] = actions.split,
          N = actions.newfile,
          K = actions.mkdir,
          R = actions.rename,
        },
      })
    end,
  },

  "tpope/vim-fugitive",
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(buf)
        local git = require("gitsigns")
        local function map(key, action, desc)
          vim.keymap.set("n", key, action, { buffer = buf, desc = desc })
        end
        map("]h", function() git.nav_hunk("next") end, "Next Git hunk")
        map("[h", function() git.nav_hunk("prev") end, "Previous Git hunk")
        map("<leader>gp", git.preview_hunk, "Preview hunk")
        map("<leader>gb", git.blame_line, "Blame line")
        map("<leader>gs", git.stage_hunk, "Stage or unstage hunk")
      end,
    },
  },
  {
    "nvimtools/none-ls.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "lewis6991/gitsigns.nvim" },
    config = function()
      local nullLs = require("null-ls")
      nullLs.setup({
        sources = { nullLs.builtins.code_actions.gitsigns },
        should_attach = function(buf)
          return vim.fs.root(buf, ".git") ~= nil
        end,
      })
    end,
  },
  "mbbill/undotree",
  "ojroques/vim-oscyank",
  "captbaritone/better-indent-support-for-php-with-html",
}

for index, spec in ipairs(corePlugins) do
  local plugin = type(spec) == "string" and { spec } or spec
  local name = plugin.name or vim.fs.basename(plugin[1])
  local overrides = oxvim.builtin[name]
  if overrides ~= nil then
    if type(overrides) == "boolean" then overrides = { enabled = overrides } end
    corePlugins[index] = vim.tbl_deep_extend("force", plugin, overrides)
  end
end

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
