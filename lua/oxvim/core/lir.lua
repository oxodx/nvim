local M = {}

function M.setup()
  local actions = require("lir.actions")
  require("lir").setup({
    devicons = { enable = true },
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
end

return M
