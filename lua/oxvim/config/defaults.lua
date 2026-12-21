return {
  leader = "space",
  reloadConfigOnSave = true,
  colorscheme = "tokyonight",
  transparentWindow = false,
  formatOnSave = {
    ---@usage boolean: format on save (Default: false)
    enabled = false,
    ---@usage pattern string pattern used for the autocommand (Default: '*')
    pattern = "*",
    ---@usage timeout number timeout in ms for the format request (Default: 1000)
    timeout = 1000,
    ---@usage filter func to select client
    filter = require("oxvim.lsp.utils").formatFilter,
  },
  keys = require("oxvim.keymappings").emptyKeys(),
  useIcons = true,
  icons = require("oxvim.icons"),
  builtin = {
    breadcrumbs = { active = true },
    bufferline = { active = true },
    alpha = { active = true },
    terminal = { active = true },
    dap = { active = true },
    illuminate = { active = true },
    indentlines = { active = true },
    luasnip = { sources = { friendlySnippets = true } },
    bigfile = { active = true, config = { maxBytes = 2 * 1024 * 1024 } },
  },
  plugins = {},
  lazy = {
    opts = {
      install = {
        missing = true,
        colorscheme = { "tokyonight" },
      },
      ui = {
        border = "rounded",
      },
      root = joinPaths(getRuntimeDir(), "site", "pack", "lazy", "opt"),
      git = {
        timeout = 120,
      },
      lockfile = joinPaths(getConfigDir(), "lazy-lock.json"),
      performance = {
        rtp = {
          reset = false,
        },
      },
      defaults = {
        lazy = false,
        version = nil,
      },
      readme = {
        root = joinPaths(getRuntimeDir(), "lazy", "readme"),
      },
    },
  },
  autocommands = {},
  lang = {},
  log = {
    ---@usage can be { "trace", "debug", "info", "warn", "error", "fatal" },
    level = "info",
    viewer = {
      ---@usage this will fallback on "less +F" if not found
      cmd = "lnav",
      layoutConfig = {
        ---@usage direction = 'vertical' | 'horizontal' | 'window' | 'float'.
        direction = "horizontal",
        openMapping = "",
        size = 40,
        floatOpts = {},
      },
    },
    overrideNotify = false,
  },
}
