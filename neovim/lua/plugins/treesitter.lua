-- Treesitter plugins: parser management, highlighting, indentation.
-- (neovim-spec.md groups treesitter plugins in this file.)

return {
    {
        -- Parser manager + query provider. `main` is the active branch
        -- (requires nvim 0.12+); `master` is frozen for nvim 0.11 and its
        -- `require("nvim-treesitter.configs")` API is gone. No lazy-loading:
        -- the plugin maps filetypes to languages when it loads.
        -- `build` refreshes installed parsers after a plugin update; it is
        -- a no-op until parsers are installed with :TSInstall.
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function ()
            -- Start highlighting + tree-sitter indentation for every buffer
            -- whose filetype has an installed parser. The pcall skips
            -- filetypes without one (verified: start() errors, not returns
            -- false). nvim 0.13 bundles c, diff, lua, markdown,
            -- markdown_inline, query, vim, vimdoc out of the box.
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
                callback = function ()
                    if pcall(vim.treesitter.start) then
                        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end
            })
        end
    }
}
