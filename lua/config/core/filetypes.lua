local M = {}

local function markdown()
  -- Continue list markers and block quotes on Enter, o and O.
  vim.opt_local.comments = "b:*,b:-,b:+,n:>"
  vim.opt_local.formatoptions:append({ "r", "o" })
  vim.opt_local.formatoptions:remove("t")
  vim.opt_local.suffixesadd:append(".md")
end

local function man()
  vim.opt_local.wrap = true
  vim.opt_local.linebreak = true
  vim.opt_local.conceallevel = 0
end

local function manSyntax()
  local section = vim.b.man_sect
  if not tostring(section):match("^[0237]") then
    return
  end

  -- Neovim enables C syntax only for sections 0, 2 and 3.
  if tostring(section):match("^7") then
    vim.b.current_syntax = nil
    vim.cmd.syntax("clear")
    vim.b.man_sect = "2"
    local ok, err =
      pcall(vim.cmd.source, vim.env.VIMRUNTIME .. "/syntax/man.vim")
    vim.b.man_sect = section
    if not ok then
      error(err)
    end
  end

  vim.cmd([[
    syntax region manCStruct start='^\s\+struct \h\w* {$' end='^\s\+};\=$' keepend contains=@c,manCFuncDefinition
  ]])
end

--- Register Markdown and man-page handlers in the editor's augroup.
---@param group integer Autocommand group ID.
function M.setup(group)
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "markdown",
    callback = markdown,
  })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "man",
    callback = man,
  })

  -- Register after SynSet, which clears existing syntax rules.
  local function registerSyntax()
    vim.api.nvim_clear_autocmds({
      group = group,
      event = "Syntax",
      pattern = "man",
    })
    vim.api.nvim_create_autocmd("Syntax", {
      group = group,
      pattern = "man",
      callback = manSyntax,
    })
  end
  if vim.g.syntax_on then
    registerSyntax()
  end
  vim.api.nvim_create_autocmd("SourcePost", {
    group = group,
    pattern = "*/syntax/synload.vim",
    callback = registerSyntax,
  })
end

return M
