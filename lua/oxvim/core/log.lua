local M = {}
local notify = vim.notify
local fallback = vim.log.new and vim.log.new { name = "oxvim" } or vim.lsp.log
local mapping

M.levels = {
  TRACE = 1,
  DEBUG = 2,
  INFO = 3,
  WARN = 4,
  ERROR = 5,
}

function M:getPath()
  return joinPaths(getCacheDir(), "oxvim.log")
end

function M:setLevel(level)
  self.level = self.levels[level:upper()] or self.levels.ERROR
  if fallback.filename then
    fallback.level = vim.log.levels[level:upper()] or vim.log.levels.ERROR
  end
  if self.__handle then
    for _, pipeline in ipairs(self.__handle.pipelines) do
      pipeline.level = self.level
    end
  end
end

function M:init()
  self:setLevel(oxvim.log.level)
  if self.__handle then
    return self.__handle
  end
  local ok, structlog = pcall(require, "structlog")
  if not ok then
    return
  end

  vim.fn.mkdir(getCacheDir(), "p")
  structlog.configure {
    oxvim = {
      pipelines = {
        {
          level = self.level,
          processors = { structlog.processors.Timestamper "%Y-%m-%d %H:%M:%S" },
          formatter = structlog.formatters.Format(
            "%s [%-5s] %s: %s",
            { "timestamp", "level", "logger_name", "msg" }
          ),
          sink = structlog.sinks.File(self:getPath()),
        },
      },
    },
  }
  self.__handle = structlog.get_logger "oxvim"
  return self.__handle
end

-- Bootstrap can log before lazy.nvim makes structlog available.
for name, level in pairs(M.levels) do
  local method = name:lower()
  M[method] = function(self, msg, event)
    if not self.__handle then
      return fallback[method](msg)
    end
    self.__handle:log(level, type(msg) == "string" and msg or vim.inspect(msg), event)
  end
end

function M.open()
  local viewer = oxvim.log.viewer
  local layout = viewer.layoutConfig
  local path = M.__handle and M:getPath() or fallback.filename or vim.lsp.log.get_filename()
  if vim.fn.filereadable(path) == 0 then
    vim.fn.writefile({}, path)
  end
  if #vim.api.nvim_list_uis() == 0 then
    return vim.cmd.view(vim.fn.fnameescape(path))
  end
  local cmd = vim.fn.executable(viewer.cmd) == 1 and { viewer.cmd, path } or { "less", "+F", path }

  if layout.direction == "float" then
    local width = math.floor(vim.o.columns * 0.8)
    local height = math.floor(vim.o.lines * 0.8)
    vim.api.nvim_open_win(
      vim.api.nvim_create_buf(false, true),
      true,
      vim.tbl_extend("force", {
        relative = "editor",
        border = "rounded",
        style = "minimal",
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        width = width,
        height = height,
      }, layout.floatOpts)
    )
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
  M:init()
  if mapping and mapping ~= "" then
    pcall(vim.keymap.del, "n", mapping)
  end
  mapping = oxvim.log.viewer.layoutConfig.openMapping
  if mapping ~= "" then
    vim.keymap.set("n", mapping, M.open)
  end
  vim.api.nvim_create_user_command("OxvimLog", M.open, { force = true })
  if oxvim.log.overrideNotify then
    vim.notify = function(msg, severity, opts)
      local level = vim.log.levels
      local write = severity == level.ERROR and M.error or severity == level.WARN and M.warn or M.info
      write(M, msg)
      return notify(msg, severity, opts)
    end
  else
    vim.notify = notify
  end
end

return M
