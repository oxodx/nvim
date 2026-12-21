local M = {}

-- Fire each event once per session, including across config reloads.
local opened = {}
local function onOpen(args)
  local name = vim.api.nvim_buf_get_name(args.buf)
  if name == "" then
    return
  end
  local directory = vim.fn.isdirectory(name) == 1
  if not directory and vim.bo[args.buf].buftype ~= "" then
    return
  end
  local event = directory and "DirOpened" or "FileOpened"
  if not opened[event] then
    opened[event] = true
    vim.api.nvim_exec_autocmds(
      "User",
      { pattern = event, data = { buf = args.buf, path = name } }
    )
  end
  return opened.DirOpened and opened.FileOpened
end

function M.loadDefaults()
  local group = vim.api.nvim_create_augroup("oxvim.defaults", { clear = true })
  require("oxvim.core.filetypes").setup(group)
  if not (opened.DirOpened and opened.FileOpened) then
    vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "BufEnter" }, {
      group = group,
      nested = true,
      callback = onOpen,
    })
  end
  if vim.fn.has("clipboard") == 0 then
    -- Send yanks to the terminal without requesting clipboard reads on paste.
    vim.opt.clipboard:remove("unnamedplus")
    local copyToHost = require("vim.ui.clipboard.osc52").copy("+")
    vim.api.nvim_create_autocmd("TextYankPost", {
      group = group,
      callback = function()
        local event = vim.v.event
        if
          event.operator == "y"
          and event.regname == ""
          and #vim.api.nvim_list_uis() > 0
        then
          local lines = vim.deepcopy(event.regcontents)
          if event.regtype == "V" then
            table.insert(lines, "")
          end
          copyToHost(lines)
        end
      end,
    })
  end

  vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
      vim.hl.on_yank()
    end,
  })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "qf",
    callback = function()
      local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
      local n = info.loclist == 1 and #vim.fn.getloclist(0)
        or #vim.fn.getqflist()
      local max = math.floor(vim.o.lines * 0.3)
      vim.cmd.resize(math.max(3, math.min(n, max)))
    end,
  })
  vim.api.nvim_create_autocmd("CursorHold", {
    group = group,
    callback = function()
      vim.diagnostic.open_float(nil, { focus = false })
    end,
  })
  -- Restore our indentation after filetype plugins and EditorConfig run.
  vim.api.nvim_create_autocmd(
    { "FileType", "BufReadPost", "BufNewFile", "BufFilePost" },
    {
      group = group,
      callback = function(event)
        local opts = vim.bo[event.buf]
        if opts.buftype ~= "" then
          return
        end
        opts.tabstop = vim.go.tabstop
        opts.softtabstop = vim.go.softtabstop
        opts.shiftwidth = vim.go.shiftwidth
        opts.expandtab = opts.filetype ~= "make"
      end,
    }
  )
end

function M.setup(config)
  local group = vim.api.nvim_create_augroup("oxvim.config", { clear = true })
  if oxvim.reloadConfigOnSave then
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = group,
      pattern = config.configPath,
      callback = function()
        config:reload()
      end,
    })
  end

  for _, entry in ipairs(oxvim.autocommands) do
    local opts = vim.tbl_extend("force", entry[2], { group = group })
    vim.api.nvim_create_autocmd(entry[1], opts)
  end

  require("oxvim.lsp.utils").setupFormatOnSave()
end

return M
