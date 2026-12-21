local M = {}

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
  if self.__handle then
    for _, pipeline in ipairs(self.__handle.pipelines) do
      pipeline.level = self.level
    end
  end
end

function M:init()
  self:setLevel(oxvim.log.level)
  if self.__handle then return self.__handle end
  local ok, structlog = pcall(require, "structlog")
  if not ok then return end

  vim.fn.mkdir(getCacheDir(), "p")
  structlog.configure({
    oxvim = {
      pipelines = {
        {
          level = self.level,
          processors = { structlog.processors.Timestamper("%Y-%m-%d %H:%M:%S") },
          formatter = structlog.formatters.Format(
            "%s [%-5s] %s: %s", { "timestamp", "level", "logger_name", "msg" }
          ),
          sink = structlog.sinks.File(self:getPath()),
        },
      },
    },
  })
  self.__handle = structlog.get_logger("oxvim")
  return self.__handle
end

function M:getLogger()
  return self.__handle or self:init()
end

function M:addEntry(level, msg, event)
  local logger = self:getLogger()
  if logger then
    logger:log(level, type(msg) == "string" and msg or vim.inspect(msg), event)
  end
end

function M:trace(msg, event)
  self:addEntry(self.levels.TRACE, msg, event)
end

function M:debug(msg, event)
  self:addEntry(self.levels.DEBUG, msg, event)
end

function M:info(msg, event)
  self:addEntry(self.levels.INFO, msg, event)
end

function M:warn(msg, event)
  self:addEntry(self.levels.WARN, msg, event)
end

function M:error(msg, event)
  self:addEntry(self.levels.ERROR, msg, event)
end

return M
