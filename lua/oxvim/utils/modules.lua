local M = {}

function M.requireSafe(name)
  local ok, result = pcall(require, name)
  if ok then return result end
  return nil, result
end

function M.requireClean(name)
  local previous = package.loaded[name]
  package.loaded[name] = nil
  local result, err = M.requireSafe(name)
  if err then package.loaded[name] = previous end
  return result, err
end

function M.reload(name)
  local result, err = M.requireClean(name)
  if err then error(err, 2) end
  return result
end

return M
