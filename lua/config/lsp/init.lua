local formatter = require("config.lsp.format")

vim.lsp.config("*", {
  root_markers = { ".git" },
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  before_init = function(_, config)
    local root = config.root_dir or vim.fn.getcwd()
    local defaults = config.settings or {}
    if config.name == "nixd" and root == vim.fn.expand("~/dev/nix-config") then
      local flake = ("(builtins.getFlake %s)"):format(vim.json.encode(root))
      defaults = vim.tbl_deep_extend("force", defaults, {
        nixd = {
          nixpkgs = { expr = "import " .. flake .. ".inputs.nixpkgs {}" },
          options = {
            nixos = { expr = flake .. ".nixosConfigurations.laptop.options" },
          },
        },
      })
    end
    local settings = require("nlspsettings").get_settings(root, config.name)
    config.settings = vim.tbl_deep_extend("force", defaults, settings)
  end,
})

local orig = vim.lsp.util.open_floating_preview
---@diagnostic disable-next-line: duplicate-set-field
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  opts.border = opts.border or "rounded"
  opts.max_width = opts.max_width or 80
  opts.max_height = opts.max_height or 24
  opts.wrap = opts.wrap ~= false
  return orig(contents, syntax, opts, ...)
end

local function phpViewVar(client, fallback, onExtracted)
  local word = vim.fn.expand("<cword>")
  local inView = vim.api.nvim_buf_get_name(0):find("/views/", 1, true)
  if
    not inView
    or not client.root_dir
    or not vim.fn.expand("<cWORD>"):find("$" .. word, 1, true)
  then
    return fallback()
  end
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request("textDocument/definition", params, function(err, result)
    if err or (result and (result.uri or result.targetUri or #result > 0)) then
      return fallback()
    end
    onExtracted(word)
  end, 0)
end

local function showHits(word, hits)
  if #hits == 0 then
    return vim.notify("Nothing found for $" .. word)
  end
  vim.fn.setqflist(
    {},
    " ",
    { title = "$" .. word, lines = hits, efm = "%f:%l:%c:%m" }
  )
  if #hits == 1 then
    vim.cmd("cfirst")
  else
    require("telescope.builtin").quickfix()
  end
end

local function rg(pattern, dir)
  local hits = vim.fn.systemlist({ "rg", "--vimgrep", pattern, dir })
  return vim.v.shell_error == 0 and hits or {}
end

local function phpViewDefinition(client)
  phpViewVar(client, vim.lsp.buf.definition, function(word)
    showHits(
      word,
      rg("'" .. word .. "'\\s*=>", client.root_dir .. "/controllers")
    )
  end)
end

local function phpViewReferences(client)
  phpViewVar(client, vim.lsp.buf.references, function(word)
    local hits = rg("'" .. word .. "'\\s*=>", client.root_dir .. "/controllers")
    vim.list_extend(
      hits,
      rg("\\$" .. word .. "\\b", client.root_dir .. "/views")
    )
    showHits(word, hits)
  end)
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", { clear = true }),
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
    local buf = event.buf

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    if client.name == "null-ls" then
      map("n", "<F4>", vim.lsp.buf.code_action, "Code actions")
      return
    end

    map("n", "K", vim.lsp.buf.hover, "Show hover documentation")
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
    map("n", "go", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "gr", vim.lsp.buf.references, "Find references")
    map("n", "gs", vim.lsp.buf.signature_help, "Show signature help")
    map("n", "gl", vim.diagnostic.open_float, "Show diagnostics")
    map("n", "<F2>", vim.lsp.buf.rename, "Rename symbol")

    for _, lhs in ipairs({ "<F3>", "<leader>v" }) do
      map({ "n", "x" }, lhs, formatter.manual, "Format")
    end
    map("n", "<F4>", vim.lsp.buf.code_action, "Code actions")

    if client.name == "intelephense" then
      map("n", "gd", function()
        phpViewDefinition(client)
      end, "Go to definition")
      map("n", "gr", function()
        phpViewReferences(client)
      end, "Find references")
    end

    if
      client:supports_method("textDocument/documentSymbol")
      and not vim.b[buf].navic_client_id
    then
      require("nvim-navic").attach(client, buf)
    end
  end,
})
require("config.jvm")()

-- Use HTML completion alongside Marksman without formatting prose as HTML.
local html = vim.fn.exepath("vscode-html-language-server")
if html == "" then
  html = vim.fn.stdpath("data")
    .. "/html/node_modules/.bin/vscode-html-language-server"
end
vim.lsp.config.markdown_html = {
  cmd = { html, "--stdio" },
  filetypes = { "markdown" },
  init_options = { provideFormatter = false, embeddedLanguages = {} },
  on_init = function(client)
    local server = client.server_capabilities
    client.server_capabilities = {
      textDocumentSync = server.textDocumentSync,
      completionProvider = server.completionProvider,
    }
  end,
}

local marksman = vim.fn.exepath("marksman")
vim.lsp.config.marksman = {
  cmd = {
    marksman ~= "" and marksman or vim.fn.stdpath("data") .. "/bin/marksman",
    "server",
  },
  filetypes = { "markdown" },
  root_markers = { ".marksman.toml", ".git" },
}

vim.lsp.config.lua_ls = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git", ".editorconfig" },
  settings = {
    Lua = {
      format = { enable = true }, -- EmmyLuaCodeStyle, built into LuaLS
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = {
        checkThirdParty = false,
      },
      telemetry = { enable = false },
    },
  },
}

local function phpViewDiagnostics(err, result, ctx)
  local client = vim.lsp.get_client_by_id(ctx.client_id)
  local root = client and client.root_dir
  if result and root and result.uri:find("/views/", 1, true) then
    local passed = { current_user = true }
    local keys = vim.fn.systemlist({
      "rg",
      "-o",
      "--no-filename",
      "-r",
      "$1",
      "'(\\w+)'\\s*=>",
      root .. "/controllers",
      root .. "/lib/render.php",
    })
    for _, k in ipairs(keys) do
      passed[k] = true
    end
    result.diagnostics = vim.tbl_filter(function(d)
      local name = d.message:match("^Undefined variable '%$([%w_]+)'")
      return not (name and passed[name])
    end, result.diagnostics)
  end
  vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
end

vim.lsp.config.intelephense = {
  cmd = { "intelephense", "--stdio" },
  filetypes = { "php" },
  root_markers = { "composer.json", ".git", "justfile" },
  handlers = { ["textDocument/publishDiagnostics"] = phpViewDiagnostics },
  settings = {
    intelephense = {
      files = {
        maxSize = 5000000, -- default 5MB
      },
    },
  },
}

local tsserver = vim.fs.joinpath(
  vim.fn.stdpath("data"),
  "typescript/node_modules/typescript/lib/tsserver.js"
)

vim.lsp.config.ts_ls = {
  cmd = { "typescript-language-server", "--stdio" },
  init_options = {
    -- Use the workspace TypeScript first if it provides tsserver.js.
    tsserver = {
      fallbackPath = vim.fn.filereadable(tsserver) == 1 and tsserver or nil,
    },
  },
  filetypes = {
    "javascript",
    "javascriptreact",
    "javascript.jsx",
    "typescript",
    "typescriptreact",
    "typescript.tsx",
  },
  root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
  settings = {
    completions = {
      completeFunctionCalls = true,
    },
  },
}

local qmlls = vim.fn.exepath("qmlls")
if qmlls == "" then
  qmlls = vim.fn.exepath("qmlls6")
end
if qmlls ~= "" then
  local cmd = { qmlls }
  if vim.env.QML_IMPORT_PATH and vim.env.QML_IMPORT_PATH ~= "" then
    cmd[#cmd + 1] = "-E"
  end
  vim.lsp.config("qmlls", {
    cmd = cmd,
    filetypes = { "qml" },
    root_markers = { ".qmlls.ini", "shell.qml", "CMakeLists.txt", ".git" },
    on_init = function(client)
      -- Request full semantic tokens instead of applying qmlls delta edits.
      local tokens = client.server_capabilities.semanticTokensProvider
      if tokens and type(tokens.full) == "table" then
        tokens.full.delta = false
      end
    end,
  })
  vim.lsp.enable("qmlls")
end

vim.lsp.config.zls = {
  cmd = { "zls" },
  filetypes = { "zig", "zir" },
  root_markers = { "zls.json", "build.zig", ".git" },
  settings = {
    zls = {
      enable_build_on_save = true,
      build_on_save_step = "install",
      warn_style = false,
      enable_snippets = true,
    },
  },
}

vim.lsp.config.ols = {
  cmd = { "ols" },
  filetypes = { "odin" },
  root_markers = { "ols.json", ".git" },
  init_options = {
    enable_snippets = true,
    enable_procedure_snippet = true,
  },
}

vim.lsp.config.nixd = {
  cmd = { "nixd" },
  cmd_env = vim.uv.getuid() == 0 and { NIX_REMOTE = "daemon" } or nil,
  filetypes = { "nix" },
  root_markers = { "flake.nix", "default.nix", ".git" },
  settings = {
    nixd = {
      formatting = {
        command = { "alejandra" },
      },
    },
  },
}

vim.lsp.config.rust_analyzer = {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", "rust-project.json", ".git" },
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true },
      formatting = {
        command = { "rustfmt" },
      },
    },
  },
}

-- C / C++ via clangd
vim.lsp.config.clangd = {
  cmd = { "clangd" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = {
    "compile_commands.json",
    ".clangd",
    "configure.ac",
    "Makefile",
    ".git",
  },
}

vim.lsp.config.c3lsp = {
  cmd = {
    "c3lsp",
    "-c3c-path",
    vim.fn.expand("~/.local/c3/c3c"),
    "-stdlib-path",
    vim.fn.expand("~/.local/c3/lib"),
  },
  filetypes = { "c3" },
  root_markers = { "project.json", ".git" },
}

vim.lsp.config("jsonls", {
  root_markers = { "package.json", ".git", "config.jsonc" },
  settings = {
    json = {
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.config.hls = {
  cmd = { "haskell-language-server-wrapper", "--lsp" },
  filetypes = { "haskell", "lhaskell" },
  root_markers = {
    "stack.yaml",
    "cabal.project",
    "package.yaml",
    "*.cabal",
    "hie.yaml",
    ".git",
  },
  settings = {
    haskell = {
      formattingProvider = "fourmolu",
      plugin = {
        semanticTokens = { globalOn = false },
      },
    },
  },
}

vim.lsp.config.gopls = {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_markers = { "go.mod", "go.work", ".git" },
  settings = {
    gopls = {
      analyses = {
        unusedparams = false,
        ST1003 = false,
        ST1000 = false,
      },
      staticcheck = true,
    },
  },
}

vim.lsp.config.racket_langserver = {
  cmd = { "racket", "-l", "racket-langserver" },
  filetypes = { "racket", "scheme" },
  root_markers = { "info.rkt", ".git", "justfile" },
}

vim.filetype.add({
  extension = {
    h = "c",
    c3 = "c3",
    d = "d",
    templ = "templ",
  },
})

formatter.setup()

-- Use nvim-lspconfig defaults for servers without local overrides.
vim.lsp.enable({
  "markdown_html",
  "marksman",
  "lua_ls",
  "cssls",
  "intelephense",
  "ts_ls",
  "zls",
  "ols",
  "nixd",
  "rust_analyzer",
  "clangd",
  "c3lsp",
  "serve_d",
  "jsonls",
  "hls",
  "gopls",
  "racket_langserver",
  "templ",
  "jdtls",
  "groovyls",
})
