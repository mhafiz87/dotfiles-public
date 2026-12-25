-- Colorscheme: tokyonight, moon style.
-- priority = 1000 + lazy = false: loads before all other plugins so
-- everything (which-key, mini.*) is themed from startup. tokyonight
-- auto-integrates with lazy.nvim-managed plugins, so no per-plugin
-- theme config is needed.

return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = { style = "moon" },
        config = function (_, opts)
            -- README: configuration must be set BEFORE :colorscheme.
            require("tokyonight").setup(opts)
            vim.cmd.colorscheme("tokyonight")
        end
    }
}
