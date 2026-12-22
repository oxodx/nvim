local M = {}

--- Adapt nlsp-settings buffer commands to Neovim's native LSP clients.
function M.setupCommands()
  -- The plugin's buffer commands still call vim.lsp.buf_get_clients on 0.13.
  local command = require("nlspsettings.command")
  -- Native LSP clients already know their root. Avoid legacy lspconfig.setup().
  command.open_local_config = function(name)
    local client = vim.lsp.get_clients({ bufnr = 0, name = name })[1]
    local root = client and client.root_dir or vim.fs.root(0, ".git")
    if not root then return vim.notify("No project root found") end
    if not name:match("^[%w_.-]+$") then
      return vim.notify("Invalid server name")
    end

    local dir = vim.fs.joinpath(root, ".nlsp-settings")
    vim.fn.mkdir(dir, "p")
    vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(dir, name .. ".json")))
  end

  local function selectServer(open)
    local names = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
      if client.name ~= "null-ls" then
        table.insert(names, client.name)
      end
    end

    if #names == 0 then return vim.notify("No language server attached") end
    if #names == 1 then return open(names[1]) end
    vim.ui.select(names, { prompt = "Language server" }, function(name)
      if name then
        open(name)
      end
    end)
  end

  command.open_buf_config = function()
    selectServer(command.open_config)
  end

  command.open_local_buf_config = function()
    selectServer(command.open_local_config)
  end
end

return M
