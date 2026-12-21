local M = {}

function M.config()
  return {
    active = true,
    event = "User DirOpened",
    options = {
      hijack_netrw = false,
      view = { width = 30 },
      renderer = {
        icons = {
          show = {
            file = true,
            folder = true,
            git = true,
          },
        },
      },
    },
  }
end

return M
