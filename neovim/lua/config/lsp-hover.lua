-- Decode HTML entities in LSP float previews (hover, signature help, ...).
--
-- basedpyright sends markdown docstrings with `&nbsp;` entities for
-- indentation (verified on 0.13), and nothing in nvim's render pipeline
-- decodes entities — the hover float shows `&nbsp;` literally where
-- spaces were intended. emmylua_ls sends no entities, so lua hovers are
-- unaffected.
--
-- The obvious hook — wrapping vim.lsp.handlers["textDocument/hover"] —
-- does not work for the K flow: vim.lsp.buf.hover() aggregates client
-- responses itself via buf_request_all with an explicit callback, and
-- Client:request only falls back to the registered handler when no
-- explicit handler is given (verified on 0.13). Every float preview,
-- hover included, renders through vim.lsp.util.open_floating_preview,
-- so the decode wraps that instead.

local ENTITIES = { nbsp = " ", amp = "&", lt = "<", gt = ">", quot = '"', apos = "'" }

-- gsub with a table replacement leaves unknown entities (&foo;) as-is.
-- Numeric entities (&#160;) are not handled: no server in this stack
-- sends them. &nbsp; becomes a plain space, not U+00A0 — the float is
-- read-only text and non-breaking semantics do not matter there.
local function decode(text)
    return (text:gsub("&(%a+);", ENTITIES))
end

local original = vim.lsp.util.open_floating_preview
vim.lsp.util.open_floating_preview = function (contents, syntax, opts)
    if type(contents) ~= "table" then
        return original(contents, syntax, opts)
    end
    local decoded = {}
    for i, line in ipairs(contents) do
        decoded[i] = (type(line) == "string") and decode(line) or line
    end
    return original(decoded, syntax, opts)
end
