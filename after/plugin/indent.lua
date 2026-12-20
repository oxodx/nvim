-- Restore our indentation after filetype plugins and EditorConfig run.
vim.api.nvim_create_autocmd({ "FileType", "BufReadPost", "BufNewFile", "BufFilePost" }, {
  group = vim.api.nvim_create_augroup("my.indent", {}),
  callback = function(event)
    local opts = vim.bo[event.buf]
    if opts.buftype ~= "" then return end
    opts.tabstop = vim.go.tabstop
    opts.softtabstop = vim.go.softtabstop
    opts.shiftwidth = vim.go.shiftwidth
    opts.expandtab = opts.filetype ~= "make"
  end,
})
