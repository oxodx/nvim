local M = {}

function M.config()
  return { active = true, event = "InsertEnter", options = {} }
end

function M.setup(_, opts)
  require("nvim-autopairs").setup(opts)
  require("cmp").event:on(
    "confirm_done",
    require("nvim-autopairs.completion.cmp").on_confirm_done()
  )
end

return M
