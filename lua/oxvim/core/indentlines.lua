local M = {}

function M.config()
  return {
    active = true,
    event = "User FileOpened",
    options = {
      debounce = 200,
      indent = { char = "▏" },
      exclude = {
        buftypes = { "terminal", "nofile", "quickfix", "prompt" },
        filetypes = {
          "alpha",
          "dashboard",
          "help",
          "lazy",
          "neogitstatus",
          "NvimTree",
          "startify",
          "text",
          "Trouble",
        },
      },
      scope = {
        enabled = true,
        char = "▏",
        show_start = true,
        show_end = true,
        exclude = {
          node_type = {
            ["*"] = { "source_file", "program" },
            lua = { "chunk" },
            python = { "module" },
          },
        },
      },
    },
  }
end

return M
