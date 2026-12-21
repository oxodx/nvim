local M = {}

function M.config()
  return {
    active = true,
    options = {
      size = 20,
      direction = "float",
      float_opts = { border = "rounded" },
    },
  }
end

return M
