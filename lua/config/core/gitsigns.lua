local M = {}

--- Install buffer-local Git mappings when Gitsigns attaches.
---@param buf integer Buffer number.
function M.onAttach(buf)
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
end

return M
