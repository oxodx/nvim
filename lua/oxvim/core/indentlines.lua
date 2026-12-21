local M = {}

function M.config()
  return {
    active = true,
    event = "User FileOpened",
    options = { scope = { enabled = false } },
  }
end

return M
