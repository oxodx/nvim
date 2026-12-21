vim.cmd.colorscheme(oxvim.colorscheme)
if oxvim.transparentWindow then
  for _, name in ipairs { "Directory", "SignColumn", "Normal", "NormalFloat", "LineNr" } do
    vim.cmd.highlight(name .. " guibg=NONE")
  end
end
