return {
  debounce = 200,
  indent = { char = "▏" },
  exclude = {
    buftypes = { "terminal", "nofile", "quickfix", "prompt" },
    filetypes = { "help", "lazy", "NvimTree", "text" },
  },
  scope = {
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
}
