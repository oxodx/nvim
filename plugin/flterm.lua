if not oxvim.builtin.terminal.active then return end

vim.api.nvim_create_user_command("Flterm", function()
  vim.cmd("ToggleTerm direction=float")
end, {})
vim.keymap.set("n", "<leader>ft", "<cmd>Flterm<CR>", { silent = true, desc = "Toggle floating terminal" })
