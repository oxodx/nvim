local M = {}

function M.setup()
  local harpoon = require("harpoon")
  harpoon:setup()

  vim.keymap.set("n", "<leader>a", function()
    harpoon:list():add()
  end, { desc = "Add file to Harpoon" })
  vim.keymap.set("n", "<C-e>", function()
    harpoon.ui:toggle_quick_menu(harpoon:list())
  end, { desc = "Toggle Harpoon menu" })
  vim.keymap.set("n", "<C-p>", function()
    harpoon:list():prev()
  end, { desc = "Previous Harpoon file" })
  vim.keymap.set("n", "<C-n>", function()
    harpoon:list():next()
  end, { desc = "Next Harpoon file" })

  vim.keymap.set("n", "<leader>fl", function()
    local conf = require("telescope.config").values
    local themes = require("telescope.themes")
    local finders = require("telescope.finders")
    local filePaths = {}
    for _, item in ipairs(harpoon:list().items) do
      table.insert(filePaths, item.value)
    end
    require("telescope.pickers")
      .new(
        themes.get_ivy({
          prompt_title = "Working List",
        }),
        {
          finder = finders.new_table({ results = filePaths }),
          previewer = conf.file_previewer({}),
          sorter = conf.generic_sorter({}),
        }
      )
      :find()
  end, { desc = "Open harpoon window" })
end

return M
