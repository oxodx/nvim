local M = {}

function M.config()
  return { active = true, options = { ui = {} } }
end

function M.setup(_, opts)
  require("dapui").setup(opts.ui)
  if vim.fn.executable("gdb") == 1 then
    local dap = require("dap")
    dap.adapters.gdb =
      { type = "executable", command = "gdb", args = { "-i", "dap" } }
    for _, ft in ipairs({ "c", "cpp", "rust" }) do
      dap.configurations[ft] = {
        {
          name = "Launch with GDB",
          type = "gdb",
          request = "launch",
          program = function()
            return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopAtBeginningOfMainSubprogram = true,
        },
      }
    end
  end
end

return M
