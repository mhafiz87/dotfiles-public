-- LSP: nvim-lspconfig as a config pack + native vim.lsp.config/enable.
-- The pack's server configs live in its lsp/ directory and are discovered
-- by vim.lsp.config automatically; the legacy require("lspconfig")
-- framework is deprecated upstream — never use it.
-- Servers are managed outside Neovim (system installs on PATH); no Mason.

return {
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        config = function ()
            -- emmylua_ls: the pack's config assumes the `emmylua_ls` binary
            -- is on PATH and uses .emmyrc.json as a root marker, so this
            -- repo's analyzer config drives the in-editor diagnostics.
            -- markdown_oxide: Obsidian-compatible PKM LSP; the pack's config
            -- assumes the binary is on PATH (.git is a root marker here).
            -- ruff + basedpyright: python lint/format + types; both pack
            -- configs declare filetypes = { "python" }, so enable() alone
            -- starts them on python buffers. Binaries: pip install ruff /
            -- npm install -g basedpyright (system PATH, no Mason).
            -- ryl: yaml lint/format LSP; the pack has no config for it, so
            -- the repo's own lsp/ryl.lua supplies one (runtimepath
            -- discovery — see the comment in that file).
            vim.lsp.enable({ "emmylua_ls", "markdown_oxide", "ruff", "basedpyright", "ryl" })
        end
    }
}
