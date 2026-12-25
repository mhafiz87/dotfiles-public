-- Editor-utility plugins: which-key, comment, surround, ...
-- (neovim-spec.md groups the small editor utilities in this file.)

return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix",
            spec = {
                -- hide the hydra triggers themselves from the popup
                { "].", hidden = true },
                { "[.", hidden = true },
                -- leader group labels (rendered as +hunk, +diffview, ...)
                { "<leader>h", group = "hunk" },
                { "<leader>g", group = "diffview" },
                { "<leader>f", group = "find" },
                { "<leader>p", group = "python" }
            }
        },
        keys = {
            {
                "<leader>?",
                function ()
                    require("which-key").show({ global = false })
                end,
                desc = "Buffer Local Keymaps (which-key)"
            },
            {
                "].",
                function ()
                    require("which-key").show({ keys = "]", loop = true })
                end,
                desc = "Next Hydra Mode (which-key)"
            },
            {
                "[.",
                function ()
                    require("which-key").show({ keys = "[", loop = true })
                end,
                desc = "Prev Hydra Mode (which-key)"
            }
        }
    }
}
