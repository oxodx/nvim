local M = {}

function M.setup()
  local cmp = require("cmp")
  local snippets = require("luasnip")
  local kinds = require("config.icons").kind

  -- Keep image paths selectable without opening the files for a text preview.
  local path = require("cmp_path")
  local resolve = path.resolve
  local images = {
    png = true,
    jpg = true,
    jpeg = true,
    gif = true,
    svg = true,
    webp = true,
    bmp = true,
    ico = true,
    avif = true,
    tif = true,
    tiff = true,
    heic = true,
    jxl = true,
  }
  function path:resolve(item, callback)
    local ext = item.label:lower():match("%.(%w+)$")
    if images[ext] then
      return callback(item)
    end
    return resolve(self, item, callback)
  end

  -- Filter only the documentation popup, leaving completion edits untouched.
  local entry = require("cmp.entry")
  local documentation = entry.get_documentation
  function entry:get_documentation()
    local lines = {}
    local fenced = false
    for _, line in ipairs(documentation(self)) do
      if line:match("^%s*```") then
        fenced = not fenced
      elseif not fenced then
        local clean = line
          :gsub("!%[([^%]]*)%]%b()", "%1")
          :gsub("!%[([^%]]*)%]%b[]", "%1")
          :gsub("<[Ii][Mm][Gg]%s[^>]*>", "")
        if clean ~= line and not clean:find("%S") then
          clean = nil
        end
        line = clean
      end
      if line then
        table.insert(lines, line)
      end
    end
    return lines
  end

  cmp.setup({
    snippet = {
      expand = function(args)
        snippets.lsp_expand(args.body)
      end,
    },
    preselect = cmp.PreselectMode.Item,
    completion = {
      completeopt = "menu,menuone,noinsert",
      autocomplete = { cmp.TriggerEvent.TextChanged },
    },
    window = { documentation = cmp.config.window.bordered() },
    formatting = {
      format = function(_, item)
        if kinds[item.kind] then
          item.kind = kinds[item.kind] .. " " .. item.kind
        end
        local maxMenuWidth = 40
        if item.menu and vim.fn.strchars(item.menu) > maxMenuWidth then
          item.menu = vim.fn.strcharpart(item.menu, 0, maxMenuWidth - 1)
            .. "..."
        end
        return item
      end,
    },
    mapping = cmp.mapping.preset.insert({
      ["<CR>"] = cmp.mapping.confirm({ select = false }),
      ["<C-e>"] = cmp.mapping.abort(),
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<C-n>"] = cmp.mapping.select_next_item({
        behavior = cmp.SelectBehavior.Select,
      }),
      ["<C-p>"] = cmp.mapping.select_prev_item({
        behavior = cmp.SelectBehavior.Select,
      }),
      ["<C-f>"] = cmp.mapping.scroll_docs(4),
      ["<C-u>"] = cmp.mapping.scroll_docs(-4),
      ["<Tab>"] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_next_item()
        elseif snippets.locally_jumpable(1) then
          snippets.jump(1)
        else
          fallback()
        end
      end, { "i", "s" }),
      ["<S-Tab>"] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.select_prev_item()
        elseif snippets.locally_jumpable(-1) then
          snippets.jump(-1)
        else
          fallback()
        end
      end, { "i", "s" }),
    }),
    sources = {
      { name = "lazydev", group_index = 0 },
      { name = "nvim_lsp" },
      { name = "luasnip" },
      { name = "path" },
      { name = "buffer", keyword_length = 3 },
      -- Optional sources supplied by user-installed completion plugins.
      { name = "commit" },
      { name = "vim-dadbot-completion" },
      { name = "cmp-tw2css" },
    },
  })

  local nixLib = require("config.core.nixLibCompletion")
  nixLib.register(cmp)

  -- Keep nixd's earlier candidates from lingering as fuzzy matches.
  cmp.setup.filetype("nix", {
    matching = {
      disallow_fuzzy_matching = true,
      disallow_partial_matching = true,
      disallow_prefix_unmatching = true,
    },
    sources = cmp.config.sources(
      { { name = "nvim_lsp", entry_filter = nixLib.preferLsp } },
      { { name = "nix_lib" } },
      { { name = "path" } }
    ),
  })

  cmp.setup.cmdline({ "/", "?" }, {
    mapping = cmp.mapping.preset.cmdline(),
    sources = { { name = "buffer" } },
  })
  cmp.setup.cmdline(":", {
    mapping = cmp.mapping.preset.cmdline(),
    sources = cmp.config.sources(
      { { name = "path" } },
      { { name = "cmdline" } }
    ),
  })
end

return M
