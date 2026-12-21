local M = {}

function M.config()
  return { active = true, options = {} }
end

function M.setup(_, opts)
  local actions = require("lir.actions")
  require("lir").setup(vim.tbl_deep_extend("force", {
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
  }, opts))
end

return M
