local M = {}
local uv = vim.uv
M.joinPaths = vim.fs.joinpath

function M.applyDefaults(config, defaultConfig)
  return vim.tbl_deep_extend("keep", {}, config or {}, defaultConfig or {})
end

function M.isFile(path)
  local stat = uv.fs_stat(path)
  return stat ~= nil and stat.type == "file"
end

function M.isDirectory(path)
  local stat = uv.fs_stat(path)
  return stat ~= nil and stat.type == "directory"
end

function M.writeFile(path, txt, flag)
  local data = type(txt) == "string" and txt or vim.inspect(txt)
  local file = assert(io.open(path, flag or "w"))
  local ok, err = file:write(data)
  assert(file:close())
  assert(ok, err)
end

-- Export settings as Lua assignments without redirecting stdout.
function M.generateSettings(path)
  path = path or "oxvim-settings.lua"
  local lines, seen = {}, {}
  local function inspect(value, key)
    if type(value) == "table" and not seen[value] then
      seen[value] = true
      table.insert(lines, key .. " = " .. key .. " or {}")
      local keys = vim.tbl_keys(value)
      table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
      for _, field in ipairs(keys) do
        local suffix = type(field) == "number" and ("[%d]"):format(field)
          or ("[%q]"):format(field)
        inspect(value[field], key .. suffix)
      end
      seen[value] = nil
    elseif type(value) == "string" then
      table.insert(lines, key .. " = " .. string.format("%q", value))
    elseif type(value) == "number" or type(value) == "boolean" then
      table.insert(lines, key .. " = " .. tostring(value))
    else
      table.insert(lines, "-- " .. key .. " = <" .. type(value) .. ">")
    end
  end
  inspect(oxvim, "oxvim")
  M.writeFile(path, table.concat(lines, "\n") .. "\n")
  return path
end

function M.fsCopy(source, destination)
  local stat = assert(uv.fs_lstat(source))
  if stat.type == "file" then
    assert(uv.fs_copyfile(source, destination))
  elseif stat.type == "link" then
    assert(uv.fs_symlink(assert(uv.fs_readlink(source)), destination))
  elseif stat.type == "directory" then
    assert(uv.fs_mkdir(destination, stat.mode))
    for name in vim.fs.dir(source) do
      M.fsCopy(M.joinPaths(source, name), M.joinPaths(destination, name))
    end
  end
end

return M
