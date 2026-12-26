local function terminal(opts, size)
  return function()
    require("toggleterm.terminal").Terminal
      :new(vim.deepcopy(opts))
      :toggle(size and size())
  end
end

local bottom = terminal({ id = 101, direction = "horizontal" }, function()
  return math.max(1, math.floor(vim.api.nvim_win_get_height(0) * 0.3))
end)
local float = terminal({ id = 103, direction = "float" })
local keys = {
  { "<leader>tt", bottom, desc = "Bottom terminal" },
  { "<leader>ft", float, desc = "Floating terminal" },
  { "<M-1>", bottom, mode = { "n", "t" }, desc = "Bottom terminal" },
  {
    "<M-2>",
    terminal({ id = 102, direction = "vertical" }, function()
      return math.max(1, math.floor(vim.api.nvim_win_get_width(0) * 0.4))
    end),
    mode = { "n", "t" },
    desc = "Side terminal",
  },
  { "<M-3>", float, mode = { "n", "t" }, desc = "Floating terminal" },
}

if vim.fn.executable("lazygit") == 1 then
  keys[#keys + 1] = {
    "<leader>gg",
    terminal({
      id = 104,
      cmd = "lazygit",
      direction = "float",
      hidden = true,
      float_opts = {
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
      },
    }),
    desc = "LazyGit",
  }
end

return { keys = keys }
