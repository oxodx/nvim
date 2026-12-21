local M = {}
local notify = vim.notify
local core = require "oxvim.core.log"
local fallback = vim.log.new and vim.log.new { name = "oxvim" } or vim.lsp.log
local active
local logger = {}
for _, name in ipairs({ "trace", "debug", "info", "warn", "error" }) do
  logger[name] = function(msg, event)
    if active then return active[name](active, msg, event) end
    return fallback[name](msg)
  end
end
local mapping

function M.open()
  local viewer = oxvim.log.viewer
  local layout = viewer.layoutConfig
  local path = active and core:getPath() or fallback.filename or vim.lsp.log.get_filename()
  if vim.fn.filereadable(path) == 0 then vim.fn.writefile({}, path) end
  if #vim.api.nvim_list_uis() == 0 then
    return vim.cmd.view(vim.fn.fnameescape(path))
  end
  local cmd = vim.fn.executable(viewer.cmd) == 1 and { viewer.cmd, path }
    or { "less", "+F", path }

  if layout.direction == "float" then
    local width = math.floor(vim.o.columns * 0.8)
    local height = math.floor(vim.o.lines * 0.8)
    vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), true,
      vim.tbl_extend("force", {
        relative = "editor", border = "rounded", style = "minimal",
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        width = width, height = height,
      }, layout.floatOpts))
  elseif layout.direction == "window" then
    vim.cmd.enew()
  else
    local split = layout.direction == "vertical" and "vnew" or "new"
    vim.cmd("botright " .. layout.size .. split)
  end

  if vim.fn.executable(cmd[1]) == 1 then
    vim.fn.jobstart(cmd, { term = true })
    vim.cmd.startinsert()
  else
    vim.cmd.view(vim.fn.fnameescape(path))
  end
end

function M.setup()
  local level = vim.log.levels[oxvim.log.level:upper()] or vim.log.levels.ERROR
  active = core:init()
  if fallback.filename then fallback.level = level end
  if mapping and mapping ~= "" then pcall(vim.keymap.del, "n", mapping) end
  mapping = oxvim.log.viewer.layoutConfig.openMapping
  if mapping ~= "" then vim.keymap.set("n", mapping, M.open) end
  vim.api.nvim_create_user_command("OxvimLog", M.open, { force = true })
  if oxvim.log.overrideNotify then
    vim.notify = function(msg, severity, opts)
      local write = logger.info
      if severity == vim.log.levels.WARN then write = logger.warn end
      if severity == vim.log.levels.ERROR then write = logger.error end
      write(msg)
      return notify(msg, severity, opts)
    end
  else
    vim.notify = notify
  end
end

M.logger = logger
return M
