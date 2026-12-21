local function caseDirective(transform)
    return function(match, _, bufnr, pred, metadata)
        local id = pred[2]
        if type(id) ~= "number" then return end
        local nodes = match[id]
        if not nodes or #nodes == 0 then return end
        local node = nodes[1]
        local text = vim.treesitter.get_node_text(node, bufnr, { metadata = metadata[id] }) or ""
        if not metadata[id] then metadata[id] = {} end
        metadata[id].text = transform(text)
    end
end
vim.treesitter.query.add_directive("downcase!", caseDirective(string.lower), { force = true })
vim.treesitter.query.add_directive("upcase!", caseDirective(string.upper), { force = true })

vim.treesitter.language.register("tsx", "typescriptreact")

vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        local bigfile = oxvim.builtin.bigfile
        local stat = bigfile.active and vim.uv.fs_stat(vim.api.nvim_buf_get_name(args.buf))
        if stat and stat.size > bigfile.config.maxBytes then return end
        pcall(vim.treesitter.start, args.buf)
    end,
})

-- smallest @function.outer / @function.inner range containing the cursor.
local function selectFunction(capture)
    local bufnr = vim.api.nvim_get_current_buf()
    local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
    if not ok or not parser then return end

    local lang = parser:lang()
    local query = vim.treesitter.query.get(lang, "textobjects")
    if not query then return end

    local tree = parser:parse()[1]
    if not tree then return end
    local root = tree:root()

    local cur = vim.api.nvim_win_get_cursor(0)
    local crow, ccol = cur[1] - 1, cur[2]

    local best, best_size
    for _, match in query:iter_matches(root, bufnr, 0, -1, { all = true }) do
        local startRow, startCol, endRow, endCol
        for id, nodes in pairs(match) do
            if query.captures[id] == capture then
                if type(nodes) ~= "table" then nodes = { nodes } end
                for _, node in ipairs(nodes) do
                    local sr, sc, er, ec = node:range()
                    if not startRow or sr < startRow or (sr == startRow and sc < startCol) then
                        startRow, startCol = sr, sc
                    end
                    if not endRow or er > endRow or (er == endRow and ec > endCol) then
                        endRow, endCol = er, ec
                    end
                end
            end
        end
        if startRow then
            local contains = (startRow < crow or (startRow == crow and startCol <= ccol))
                and (endRow > crow or (endRow == crow and endCol >= ccol))
            if contains then
                local size = (endRow - startRow) * 1e6 + (endCol - startCol)
                if not best_size or size < best_size then
                    best_size = size
                    best = { startRow, startCol, endRow, endCol }
                end
            end
        end
    end

    if not best then return end
    local sr, sc, er, ec = best[1], best[2], best[3], best[4]

    local mode = vim.fn.mode()
    if mode == "v" or mode == "V" or mode == "\22" then
        vim.api.nvim_feedkeys(
            vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    end

    vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
    vim.cmd("normal! v")
    vim.api.nvim_win_set_cursor(0, { er + 1, math.max(0, ec - 1) })
end

vim.keymap.set({ "x", "o" }, "af", function() selectFunction("function.outer") end,
    { desc = "around function" })
vim.keymap.set({ "x", "o" }, "if", function() selectFunction("function.inner") end,
    { desc = "inside function" })

