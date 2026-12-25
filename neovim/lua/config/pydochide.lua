-- Python docstring folding. Reimplements pydochide.nvim natively (no plugin
-- dependency): module-, function-, and class-level docstrings are wrapped in
-- manual folds so code reads without documentation noise. Required from
-- init.lua at startup (defines :PyDocHide); after/ftplugin/python.lua calls
-- M.fold() when python buffers open; <leader>pd calls M.toggle() to show or
-- hide them on demand.

local M = {}

-- A docstring is the *first statement* of the module or of a function/class
-- body when that statement is a bare string. The "." anchors enforce
-- first-child position, so a trailing string literal is not mistaken for one
-- (verified on 0.13). `async def` produces the same function_definition
-- node, so async functions need no extra pattern.
local QUERY_SRC = [[
(module . (expression_statement (string) @doc))
(function_definition body: (block . (expression_statement (string) @doc)))
(class_definition body: (block . (expression_statement (string) @doc)))
]]

local query

-- Multi-line docstring fold ranges as 1-based {start, end} line pairs, or
-- nil when the buffer cannot be folded (not python, no parser, query
-- failure — each notifies instead of erroring). Single-line docstrings are
-- skipped: a one-line fold only swaps the text for a fold marker.
local function docstring_ranges()
    if vim.bo.filetype ~= "python" then
        vim.notify("[pydochide] not a python buffer", vim.log.levels.WARN)
        return nil
    end
    -- get_parser *errors* when the python parser is not installed — the same
    -- failure mode the treesitter spec pcall-guards around treesitter.start.
    local parser_ok, parser = pcall(vim.treesitter.get_parser, 0, "python")
    if not parser_ok then
        vim.notify("[pydochide] no python parser; run :TSInstall python", vim.log.levels.WARN)
        return nil
    end
    if not query then
        local ok, parsed = pcall(vim.treesitter.query.parse, "python", QUERY_SRC)
        if not ok then
            vim.notify("[pydochide] query failed: " .. tostring(parsed), vim.log.levels.ERROR)
            return nil
        end
        query = parsed
    end
    local tree = parser:parse()[1]
    if not tree then
        return nil
    end
    local ranges = {}
    for _, match in query:iter_matches(tree:root(), 0) do
        for _, captured in pairs(match) do
            local doc = type(captured) == "table" and captured[1] or captured
            local start_row, _, end_row = doc:range()
            if start_row < end_row then
                ranges[#ranges + 1] = { start_row + 1, end_row + 1 }
            end
        end
    end
    return ranges
end

-- Manual folds are window-local and do not track edits, so every run
-- rebuilds them from scratch (zE first) — that is what makes re-runs
-- idempotent. foldmethod is (re)set to manual: :fold only works there.
local function apply_folds(ranges)
    vim.wo.foldmethod = "manual"
    vim.cmd("normal! zE")
    for _, range in ipairs(ranges) do
        vim.cmd(string.format("%d,%dfold", range[1], range[2]))
    end
end

--- Hide docstrings: fold every multi-line docstring in the buffer.
function M.fold()
    local ranges = docstring_ranges()
    if ranges then
        apply_folds(ranges)
    end
end

--- Toggle docstrings. Any closed docstring fold means "hidden" — drop the
--- window's folds (show); otherwise re-fold (hide). The state is read from
--- the actual folds, not a remembered flag, so manual zo/zc or window
--- splits cannot desync it. Buffers without multi-line docstrings are a
--- no-op (unlike fold(), which always rebuilds).
function M.toggle()
    local ranges = docstring_ranges()
    if not ranges or #ranges == 0 then
        return
    end
    for _, range in ipairs(ranges) do
        if vim.fn.foldclosed(range[1]) ~= -1 then
            vim.cmd("normal! zE")
            return
        end
    end
    apply_folds(ranges)
end

if vim.fn.exists(":PyDocHide") == 0 then
    vim.api.nvim_create_user_command("PyDocHide", M.fold, {
        desc = "Fold python docstrings in the current buffer"
    })
end

return M
