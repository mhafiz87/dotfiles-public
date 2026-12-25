-- ryl: fast YAML linter/formatter with a built-in LSP mode
-- (`ryl server`). No nvim-lspconfig entry exists for it yet (ryl's
-- editor-integration docs say to register it manually until one does),
-- so the config lives here: vim.lsp.config discovers `lsp/<name>.lua`
-- from anywhere on the runtimepath, and this config dir is on it via
-- the junction/symlink (see README).
--
-- Root markers per ryl's editor-integration docs. Note: ryl enables no
-- lint rules without configuration — diagnostics need a `.ryl.toml` (or
-- user-global config); formatting works regardless. It is meant to run
-- alongside a schema server (Red Hat's yaml-language-server), which is
-- not installed here, so schema completion is out of scope.

return {
    cmd = { "ryl", "server" },
    filetypes = { "yaml" },
    root_markers = { ".ryl.toml", "ryl.toml", ".git" }
}
