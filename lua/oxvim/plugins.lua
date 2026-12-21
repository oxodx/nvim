return {
  -- The workbench: Tokyo Night, editor tabs, breadcrumbs, and a left Explorer.
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    opts = {
      style = "night",
      styles = {
        keywords = { italic = true },
        sidebars = "dark",
        floats = "dark",
      },
      on_highlights = function(hl, colors)
        hl.IblScope = { fg = colors.dark5 }
        hl["@constructor"] = { fg = colors.blue1 }
        hl["@tag.delimiter"] = { fg = colors.dark5 }
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight-night")
    end,
  },
  { "b0o/schemastore.nvim", lazy = true },
  {
    "SmiteshP/nvim-navic",
    opts = { highlight = true, icons = require("oxvim.icons").kind },
  },
  {
    "akinsho/bufferline.nvim",
    branch = "main",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        diagnostics = "nvim_lsp",
        offsets = {
          {
            filetype = "NvimTree",
            text = "EXPLORER",
            text_align = "left",
            separator = true,
          },
        },
      },
    },
  },
  {
    "akinsho/toggleterm.nvim",
    branch = "main",
    cmd = {
      "ToggleTerm",
      "TermExec",
      "ToggleTermToggleAll",
      "ToggleTermSendCurrentLine",
      "ToggleTermSendVisualLines",
      "ToggleTermSendVisualSelection",
    },
    keys = require("oxvim.core.terminal").keys,
    opts = { direction = "float", float_opts = { border = "rounded" } },
  },
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "mason-lspconfig.nvim",
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
    },
    keys = {
      {
        "<F5>",
        function()
          require("dap").continue()
        end,
        desc = "Start or continue debugging",
      },
      {
        "<F9>",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "Toggle breakpoint",
      },
      {
        "<F10>",
        function()
          require("dap").step_over()
        end,
        desc = "Step over",
      },
      {
        "<F11>",
        function()
          require("dap").step_into()
        end,
        desc = "Step into",
      },
      {
        "<F12>",
        function()
          require("dapui").toggle()
        end,
        desc = "Toggle debugger UI",
      },
    },
    config = require("oxvim.core.dap").setup,
  },
  {
    "RRethy/vim-illuminate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("illuminate").configure({ delay = 100 })
    end,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = require("oxvim.core.indentlines"),
  },
  {
    "lunarvim/bigfile.nvim",
    event = { "FileReadPre", "BufReadPre" },
    opts = {
      filesize = 2,
      features = { "illuminate", "lsp", "treesitter", "syntax" },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons", "SmiteshP/nvim-navic" },
    opts = {
      options = { globalstatus = true },
      sections = { lualine_c = { "filename", "navic" } },
    },
  },
  { "brenoprata10/nvim-highlight-colors", opts = {} },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    cmd = "WhichKey",
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = true })
        end,
        desc = "Show keymaps",
      },
    },
    opts = {
      preset = "classic",
      win = { border = "single", padding = { 2, 2 }, wo = { winblend = 0 } },
      sort = { "local", "order", "group", "alphanum", "mod", "lower", "icase" },
      expand = 1,
      spec = {
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>l", group = "Language tools" },
      },
    },
  },

  -- Keep the local server settings in lua/oxvim/lsp/init.lua. Mason adds tools to PATH.
  "neovim/nvim-lspconfig",
  { "mason-org/mason.nvim", opts = { PATH = "skip" } },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = {
      automatic_enable = { exclude = { "jdtls", "groovyls", "marksman" } },
    },
  },
  {
    "tamago324/nlsp-settings.nvim",
    dependencies = { "neovim/nvim-lspconfig" },
    config = function()
      require("nlspsettings").setup()
      require("oxvim.serverSettings").setupCommands()
    end,
  },
  { "folke/lazydev.nvim", ft = "lua", opts = {} },

  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "LuaSnip",
      "cmp-path",
      "cmp-buffer",
      "cmp-cmdline",
      "cmp_luasnip",
      "cmp-nvim-lsp",
    },
    config = function()
      require("oxvim.core.cmp").setup()
    end,
  },
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-path",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-cmdline",
  "saadparwaiz1/cmp_luasnip",
  {
    "rafamadriz/friendly-snippets",
    lazy = true,
  },
  {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      local vscode = require("luasnip.loaders.from_vscode")
      vscode.lazy_load()
      local snippets = vim.fs.joinpath(vim.fn.stdpath("config"), "snippets")
      if vim.fn.isdirectory(snippets) == 1 then
        vscode.lazy_load({ paths = { snippets } })
      end
      require("luasnip.loaders.from_lua").lazy_load()
      require("luasnip.loaders.from_snipmate").lazy_load()
    end,
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = require("oxvim.core.autopairs").setup,
  },
  { "nvim-treesitter/nvim-treesitter", branch = "main", lazy = false },
  {
    "JoosepAlviste/nvim-ts-context-commentstring",
    main = "ts_context_commentstring",
    opts = { enable_autocmd = false },
  },
  {
    "numToStr/Comment.nvim",
    main = "Comment",
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
    opts = function()
      return {
        pre_hook = require(
          "ts_context_commentstring.integrations.comment_nvim"
        ).create_pre_hook(),
      }
    end,
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "plenary.nvim",
      "project.nvim",
      "telescope-fzf-native.nvim",
    },
    config = function()
      require("oxvim.core.telescope").setup()
    end,
  },
  {
    "nvim-telescope/telescope-fzf-native.nvim",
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
      patterns = {
        ".git",
        "settings.gradle",
        "settings.gradle.kts",
        "pom.xml",
        "Makefile",
        "package.json",
      },
    },
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "plenary.nvim" },
    config = function()
      require("oxvim.core.harpoon").setup()
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
      {
        "<leader>E",
        "<cmd>NvimTreeFindFile!<CR>",
        desc = "Reveal current file in tree",
      },
    },
    opts = { hijack_netrw = false, view = { width = 30 } },
  },
  {
    "tamago324/lir.nvim",
    keys = {
      {
        "<leader>fd",
        function()
          require("lir.float").toggle()
        end,
        desc = "Browse directory",
      },
    },
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = require("oxvim.core.lir").setup,
  },

  "tpope/vim-fugitive",
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = require("oxvim.core.gitsigns").onAttach,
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
