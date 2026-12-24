-- Editor-utility plugins: which-key, comment, surround, ...
-- (neovim-spec.md groups the small editor utilities in this file.)

return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix"
        },
        keys = {
            {
                "<leader>?",
                function ()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer Local Keymaps (which-key)"
            }
        }
    }
}
