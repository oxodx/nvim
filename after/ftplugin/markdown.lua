-- Continue list markers and block quotes on Enter, o and O.
vim.opt_local.comments = "b:*,b:-,b:+,n:>"
vim.opt_local.formatoptions:append({ "r", "o" })
vim.opt_local.formatoptions:remove("t")
vim.opt_local.suffixesadd:append(".md")
