local M = {}

M.config = function()
  oxvim.builtin.theme = require("oxvim.utils").applyDefaults(oxvim.builtin.theme, {
    name = "tokyonight",
    tokyonight = {
      options = {
        on_highlights = function(hl, c)
          hl.IblScope = {
            fg = c.dark5,
          }
          hl["@constructor"] = {
            fg = c.blue1,
          }
          hl["@tag.delimiter"] = {
            fg = c.dark5,
          }
        end,
        style = "night",
        transparent = oxvim.transparentWindow,
        terminal_colors = true,
        styles = {
          comments = { italic = true },
          keywords = { italic = true },
          functions = {},
          variables = {},
          sidebars = "dark",
          floats = "dark",
        },
        day_brightness = 0.3,
        dim_inactive = false,
        lualine_bold = false,
      },
    },
  })
end

function M.setup()
  M.config()
  local theme = oxvim.builtin.theme
  if vim.startswith(oxvim.colorscheme, theme.name) and theme[theme.name] then
    require(theme.name).setup(theme[theme.name].options)
  end

  vim.cmd.colorscheme(oxvim.colorscheme)
  if oxvim.transparentWindow then
    for _, name in ipairs { "Directory", "SignColumn", "Normal", "NormalFloat", "LineNr" } do
      vim.cmd.highlight(name .. " guibg=NONE")
    end
  end
end

return M
