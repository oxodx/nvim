local M = {}

local root = vim.fn.expand("~/dev/nix-config")
local function available()
  return vim.bo.filetype == "nix"
    and vim.fn.executable("nix") == 1
    and vim.fs.root(0, "flake.nix") == root
end

local function prefix(before)
  return before:match("%f[%w_'-]lib%.([%w_'-]*)$")
end

-- nixd gives no results at the dot and truncates broad one-letter searches.
function M.preferLsp(_, ctx)
  local typed = prefix(ctx.cursor_before_line)
  return not typed or #typed >= 2 or not available()
end

function M.register(cmp)
  local items, pending

  cmp.register_source("nix_lib", {
    is_available = available,
    get_trigger_characters = function() return { "." } end,
    complete = function(_, params, callback)
      if not prefix(params.context.cursor_before_line) then
        return callback({ items = {} })
      end
      if items then return callback({ items = items }) end
      if pending then
        table.insert(pending, callback)
        return
      end

      pending = { callback }
      vim.system({
        "nix", "eval", "--impure", "--json", "--expr",
        "builtins.attrNames (builtins.getFlake (toString ./.)).inputs.nixpkgs.lib",
      }, { cwd = root, text = true, timeout = 5000 }, vim.schedule_wrap(function(result)
        if result.code == 0 then
          local ok, names = pcall(vim.json.decode, result.stdout)
          if ok then
            items = {}
            for _, name in ipairs(names) do
              if name:match("^[%a_][%w_'-]*$") then
                items[#items + 1] = {
                  label = name,
                  kind = vim.lsp.protocol.CompletionItemKind.Field,
                  sortText = (name:match("^mk%u") and "0" or "1") .. name,
                }
              end
            end
          end
        end
        local callbacks = pending
        pending = nil
        for _, done in ipairs(callbacks) do done({ items = items or {} }) end
      end))
    end,
  })
end

return M
