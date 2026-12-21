local M = {}

function M.setup()
  local actions = require("telescope.actions")
  local telescope = require("telescope")
  telescope.setup({
    defaults = {
      mappings = {
        i = {
          ["<C-k>"] = actions.move_selection_previous,
          ["<C-j>"] = actions.move_selection_next,
          ["<C-q>"] = actions.smart_send_to_qflist + actions.open_qflist,
        },
      },
    },
  })

  telescope.load_extension("projects")
  if vim.fn.executable("cc") == 1 then
    telescope.load_extension("fzf")
  end
  vim.keymap.set(
    "n",
    "<leader>fp",
    telescope.extensions.projects.projects,
    { desc = "Recent projects" }
  )
  vim.keymap.set(
    "n",
    "<leader>fr",
    "<cmd>ProjectRoot<CR>",
    { desc = "Switch to project root" }
  )

  local builtin = require("telescope.builtin")
  vim.keymap.set("n", "<leader><leader>", function()
    builtin.commands(
      require("telescope.themes").get_dropdown({
        prompt_title = "Command Palette",
      })
    )
  end, { desc = "Command palette" })
  vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
  vim.keymap.set("n", "<leader>fo", builtin.oldfiles, { desc = "Recent files" })
  vim.keymap.set(
    "n",
    "<leader>fq",
    builtin.quickfix,
    { desc = "Find quickfix entries" }
  )
  vim.keymap.set(
    "n",
    "<leader>fh",
    builtin.help_tags,
    { desc = "Telescope help tags" }
  )
  vim.keymap.set("n", "<leader>fm", function()
    local actionSet = require("telescope.actions.set")
    local actionState = require("telescope.actions.state")
    local apropos =
      require("telescope.make_entry").gen_from_apropos({ sections = { "ALL" } })
    builtin.man_pages({
      sections = { "ALL" },
      -- mandoc can open pages even when its apropos index is empty.
      man_cmd = {
        "sh",
        "-c",
        [[
      apropos "" 2>/dev/null && exit 0
      for page in /usr/share/man/man*/*; do
        [ -f "$page" ] || continue
        name=${page##*/}
        case "$name" in *.gz|*.xz|*.bz2|*.zst) name=${name%.*} ;; esac
        printf '%s (%s) - local manual\n' "${name%.*}" "${name##*.}"
      done
    ]],
      },
      entry_maker = function(line)
        local entry = apropos(line)
        if entry and entry.section then
          entry.ordinal = entry.value
            .. entry.section
            .. " "
            .. entry.value
            .. "("
            .. entry.section
            .. ")"
        end
        return entry
      end,
      attach_mappings = function(promptBufnr)
        actionSet.select:replace(function()
          local entry = actionState.get_selected_entry()
          if
            not entry
            or type(entry.value) ~= "string"
            or entry.value == ""
          then
            return
          end
          local args = { entry.value }
          if entry.section and entry.section ~= "" then
            table.insert(args, 1, entry.section)
          end
          actions.close(promptBufnr)
          vim.cmd.Man({ args = args, mods = { hide = true } })
        end)
        return true
      end,
    })
  end, { desc = "Telescope man pages" })
  vim.keymap.set(
    "n",
    "<leader>fb",
    builtin.buffers,
    { desc = "Telescope buffers" }
  )
  vim.keymap.set(
    "n",
    "<leader>fg",
    builtin.live_grep,
    { desc = "Search project text" }
  )
  vim.keymap.set("n", "<leader>fc", function()
    builtin.grep_string({ search = vim.fn.expand("%:t:r") })
  end, { desc = "Find current file" })
  vim.keymap.set("n", "<leader>fs", function()
    builtin.grep_string({})
  end, { desc = "Find current string" })
  vim.keymap.set("n", "<leader>fi", function()
    builtin.find_files({ cwd = vim.fn.stdpath("config") })
  end, { desc = "Find config files" })
end

return M
