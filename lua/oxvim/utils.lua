local utils = {}
local uv = vim.loop

function utils.isDirectory(path)
  local stat = uv.fs_stat(path)
  return stat and stat.type == "directory" or false
end

utils.joinPaths = vim.fs.joinpath

function utils.fsCopy(source, destination)
  local sourceStats = assert(vim.loop.fs_stat(source))

  if sourceStats.type == "file" then
    assert(vim.loop.fs_copyfile(source, destination))
    return
  elseif sourceStats.type == "directory" then
    local handle = assert(vim.loop.fs_scandir(source))

    assert(vim.loop.fs_mkdir(destination, sourceStats.mode))

    while true do
      local name = vim.loop.fs_scandir_next(handle)
      if not name then break end
      utils.fsCopy(utils.joinPaths(source, name), utils.joinPaths(destination, name))
    end
  end
end

return utils
