local M = {}

function M.config()
  return {
    active = true,
    terminals_defaults = {
      direction = "horizontal",
      horizontal_size = 0.3,
      vertical_size = 0.4,
    },
    terminals = {
      {
        keymap = "<M-1>",
        desc = "Horizontal terminal",
        direction = "horizontal",
      },
      { keymap = "<M-2>", desc = "Vertical terminal", direction = "vertical" },
      { keymap = "<M-3>", desc = "Floating terminal", direction = "float" },
      {
        keymap = "<leader>gg",
        desc = "LazyGit",
        cmd = "lazygit",
        size = 1,
        hidden = true,
      },
    },
    options = {
      size = 20,
      direction = "float",
      float_opts = { border = "rounded" },
    },
  }
end

local function toggle(options, size)
  local direction = options.direction
  if type(size) == "number" and size > 0 and size < 1 then
    if direction == "horizontal" then
      size = math.max(1, math.floor(vim.api.nvim_win_get_height(0) * size))
    elseif direction == "vertical" then
      size = math.max(1, math.floor(vim.api.nvim_win_get_width(0) * size))
    else
      size = nil
    end
  end
  local terminal =
    require("toggleterm.terminal").Terminal:new(vim.deepcopy(options))
  terminal:toggle(size, direction)
end

function M.keys(config)
  local keys = {
    { "<leader>ft", "<cmd>Flterm<CR>", desc = "Toggle floating terminal" },
  }
  local defaults = config.terminals_defaults
  for index, entry in ipairs(config.terminals) do
    local options = vim.deepcopy(entry)
    local lhs = options.keymap
    local desc = options.desc or options.cmd or "Toggle terminal"
    local size = options.size
    options.keymap, options.desc, options.size = nil, nil, nil
    options.count = options.count or (not options.id and 100 + index or nil)
    options.direction = options.direction or defaults.direction
    if size == 1 then
      size = nil
      options.direction = "float"
      options.float_opts = vim.tbl_extend("force", options.float_opts or {}, {
        relative = "editor",
        border = "none",
        row = 0,
        col = 0,
        width = function()
          return vim.o.columns
        end,
        height = function()
          return vim.o.lines
        end,
      })
    elseif size == nil then
      size = defaults[options.direction .. "_size"]
    end

    local binary = options.cmd and options.cmd:match("^%s*([^%s]+)")
    if
      lhs and (not options.cmd or (binary and vim.fn.executable(binary) == 1))
    then
      local leader = lhs:lower()
      local normalOnly = leader:find("<leader>", 1, true)
        or leader:find("<localleader>", 1, true)
        or leader:find("<space>", 1, true)
      keys[#keys + 1] = {
        lhs,
        function()
          toggle(options, size)
        end,
        mode = normalOnly and "n" or { "n", "t" },
        desc = desc,
      }
    end
  end
  return keys
end

return M
