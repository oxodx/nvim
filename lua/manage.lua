local M = {}
local plugDir = vim.fn.stdpath("data") .. "/plugins"

local function ensure(spec)
  local repo = type(spec) == "string" and spec or spec[1]
  local name = repo:match(".+/(.+)$")
  local path = plugDir .. "/" .. name

  if not vim.uv.fs_stat(path) then
    vim.fn.mkdir(plugDir, "p")
    local cmd = {"git", "clone", "--depth=1"}
    if spec.branch then
      table.insert(cmd, "-b")
      table.insert(cmd, spec.branch)
    end
    table.insert(cmd, "https://github.com/" .. repo)
    table.insert(cmd, path)
    print("Installing " .. name .. "...")
    local output = vim.fn.system(cmd)
    if vim.v.shell_error ~= 0 then
      vim.notify("Failed to install " .. name .. "\n" .. output, vim.log.levels.WARN)
      return
    end
  end

  vim.opt.rtp:prepend(path)
  vim.opt.rtp:append(path .. "/after")
  local luaPath = path .. "/lua"
  if vim.uv.fs_stat(luaPath) then
    package.path = package.path .. ";" .. luaPath .. "/?.lua;" 
        .. luaPath .. "/?/init.lua"
  end
end

function M.setup()
  for _, spec in ipairs(require("pluginList")) do
    ensure(spec)
  end
end

return M

