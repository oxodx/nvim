local corePlugins = {
  { "folke/lazy.nvim", tag = "stable" },
  { "folke/tokyonight.nvim", priority = 1000 },
  { "lunarvim/lunar.nvim", lazy = oxvim.colorscheme ~= "lunar" },
  {
    "lunarvim/onedarker.nvim",
    branch = "freeze",
    lazy = oxvim.colorscheme ~= "onedarker",
  },
  { "b0o/schemastore.nvim", lazy = true },
  {
    "SmiteshP/nvim-navic",
    enabled = oxvim.builtin.breadcrumbs.active,
    opts = {
      highlight = true,
      icons = oxvim.useIcons and oxvim.icons.kind or { enabled = false },
    },
  },
  {
    "akinsho/bufferline.nvim",
    branch = "main",
    event = "VimEnter",
    enabled = oxvim.builtin.bufferline.active,
    opts = {
      options = { show_buffer_icons = oxvim.useIcons, diagnostics = "nvim_lsp" },
    },
  },
  {
    "goolord/alpha-nvim",
    cmd = "Alpha",
    event = "VimEnter",
    enabled = oxvim.builtin.alpha.active and #vim.api.nvim_list_uis() > 0,
    config = function()
      local dashboard = require("alpha.themes.dashboard")
      dashboard.section.header.val = { "O X V I M" }
      dashboard.section.buttons.val = {
        dashboard.button("f", "Find files", "<cmd>Telescope find_files<CR>"),
        dashboard.button("r", "Recent files", "<cmd>Telescope oldfiles<CR>"),
        dashboard.button("e", "New file", "<cmd>enew<CR>"),
        dashboard.button("q", "Quit", "<cmd>qa<CR>"),
      }
      require("alpha").setup(dashboard.config)
    end,
  },
  {
    "akinsho/toggleterm.nvim",
    branch = "main",
    enabled = oxvim.builtin.terminal.active,
    cmd = {
      "ToggleTerm",
      "TermExec",
      "ToggleTermToggleAll",
      "ToggleTermSendCurrentLine",
      "ToggleTermSendVisualLines",
      "ToggleTermSendVisualSelection",
    },
    init = function()
      vim.api.nvim_create_user_command("Flterm", function()
        vim.cmd("ToggleTerm direction=float")
      end, {})
    end,
    keys = {
      { "<leader>ft", "<cmd>Flterm<CR>", desc = "Toggle floating terminal" },
    },
    opts = { direction = "float", float_opts = { border = "rounded" } },
  },
  {
    "mfussenegger/nvim-dap",
    enabled = oxvim.builtin.dap.active,
    dependencies = {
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
    config = function()
      require("dapui").setup()
      if vim.fn.executable("gdb") == 1 then
        local dap = require("dap")
        dap.adapters.gdb =
          { type = "executable", command = "gdb", args = { "-i", "dap" } }
        for _, ft in ipairs({ "c", "cpp", "rust" }) do
          dap.configurations[ft] = {
            {
              name = "Launch with GDB",
              type = "gdb",
              request = "launch",
              program = function()
                return vim.fn.input(
                  "Executable: ",
                  vim.fn.getcwd() .. "/",
                  "file"
                )
              end,
              cwd = "${workspaceFolder}",
              stopAtBeginningOfMainSubprogram = true,
            },
          }
        end
      end
    end,
  },
  {
    "RRethy/vim-illuminate",
    enabled = oxvim.builtin.illuminate.active,
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("illuminate").configure({ delay = 100 })
    end,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    enabled = oxvim.builtin.indentlines.active,
    event = { "BufReadPost", "BufNewFile" },
    opts = { scope = { enabled = false } },
  },
  {
    "lunarvim/bigfile.nvim",
    enabled = oxvim.builtin.bigfile.active,
    event = { "FileReadPre", "BufReadPre" },
    opts = {
      filesize = oxvim.builtin.bigfile.config.maxBytes / (1024 * 1024),
      features = { "illuminate", "lsp", "treesitter", "syntax" },
    },
  },
  "nvim-lua/plenary.nvim",
  "nvim-tree/nvim-web-devicons",
  { "Tastyep/structlog.nvim", lazy = true },
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = { theme = "auto", icons_enabled = oxvim.useIcons },
      sections = {
        lualine_c = oxvim.builtin.breadcrumbs.active
            and { "filename", "navic" }
          or { "filename" },
      },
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
    enabled = oxvim.builtin.luasnip.sources.friendlySnippets,
  },
  {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      local vscode = require("luasnip.loaders.from_vscode")
      vscode.lazy_load()
      local snippets = joinPaths(getConfigDir(), "snippets")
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
    config = function()
      require("nvim-autopairs").setup()
      require("cmp").event:on(
        "confirm_done",
        require("nvim-autopairs.completion.cmp").on_confirm_done()
      )
    end,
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
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeOpen" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
      {
        "<leader>E",
        "<cmd>NvimTreeFindFile!<CR>",
        desc = "Reveal current file in tree",
      },
    },
    opts = {
      hijack_netrw = false,
      renderer = {
        icons = {
          show = {
            file = oxvim.useIcons,
            folder = oxvim.useIcons,
            git = oxvim.useIcons,
          },
        },
      },
    },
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
        map("]h", function()
          git.nav_hunk("next")
        end, "Next Git hunk")
        map("[h", function()
          git.nav_hunk("prev")
        end, "Previous Git hunk")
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

local snapshot = require("oxvim.pluginLoader").getSnapshot()
for index, spec in ipairs(corePlugins) do
  local plugin = type(spec) == "string" and { spec } or spec
  local name = plugin.name or vim.fs.basename(plugin[1]):gsub("%.git$", "")
  local overrides = oxvim.builtin[name]
  if type(overrides) == "boolean" then
    overrides = { enabled = overrides }
  end
  if overrides then
    plugin = vim.tbl_deep_extend("force", plugin, overrides)
  end

  local revision = snapshot[plugin.name or name]
  if revision and revision.commit then
    plugin.commit = revision.commit
  end
  corePlugins[index] = plugin
end

return corePlugins
