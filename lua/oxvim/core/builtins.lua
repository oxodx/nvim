local M = {}

local modules = {
  "alpha",
  "autopairs",
  "breadcrumbs",
  "bufferline",
  "dap",
  "indentlines",
  "lir",
  "lualine",
  "nvimtree",
  "terminal",
  "whichKey",
}

-- Build defaults before config.lua runs, without loading plugin code.
function M.config()
  local builtin = {
    illuminate = {
      active = true,
      event = "User FileOpened",
      options = { delay = 100 },
    },
    luasnip = { sources = { friendlySnippets = true } },
    bigfile = {
      active = true,
      event = { "FileReadPre", "BufReadPre" },
      config = { maxBytes = 2 * 1024 * 1024 },
    },
  }
  for _, name in ipairs(modules) do
    builtin[name] = require("oxvim.core." .. name).config()
  end
  return builtin
end

-- Resolve cross-plugin defaults after applying the user's settings.
function M.resolve()
  local builtin = oxvim.builtin
  local navic = builtin.breadcrumbs.options
  if not navic.icons then
    navic.icons = oxvim.useIcons and oxvim.icons.kind or { enabled = false }
  end
  if not builtin.breadcrumbs.active then
    local sections = builtin.lualine.options.sections
    sections.lualine_c = vim.tbl_filter(function(item)
      return item ~= "navic"
    end, sections.lualine_c)
  end
  if not oxvim.useIcons then
    builtin.bufferline.options.options.show_buffer_icons = false
    builtin.lualine.options.options.icons_enabled = false
    local show = builtin.nvimtree.options.renderer.icons.show
    show.file, show.folder, show.git = false, false, false
  end
end

return M
