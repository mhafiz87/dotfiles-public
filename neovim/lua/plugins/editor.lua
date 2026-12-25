-- Editor-utility plugins: which-key, flash, comment, surround, ...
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
                { "<leader>p", group = "python" },
                { "<leader>d", group = "diagnostics" },
                { "<leader>s", group = "search" },
                { "<leader><leader>", group = "flash" }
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
    },
    {
        -- Jump navigation with search labels. No opts: upstream defaults
        -- apply (char motions f/t/F/T enabled, search-mode labels off
        -- until toggled with <c-s>, multi-window jumps). Keys are
        -- double-leader so bare s/S/r/R keep their built-in meanings.
        -- No <C-Space> treesitter binding: that collides with blink.cmp's
        -- super-tab trigger.
        "folke/flash.nvim",
        event = "VeryLazy",
        opts = {},
        keys = {
            {
                "<leader><leader>s",
                mode = { "n", "x", "o" },
                function ()
                    require("flash").jump()
                end,
                desc = "Flash"
            },
            {
                "<leader><leader>S",
                mode = { "n", "x", "o" },
                function ()
                    require("flash").treesitter()
                end,
                desc = "Flash Treesitter"
            },
            {
                "<leader><leader>r",
                mode = { "o" },
                function ()
                    require("flash").remote()
                end,
                desc = "Remote Flash"
            },
            {
                "<leader><leader>R",
                mode = { "o", "x" },
                function ()
                    require("flash").treesitter_search()
                end,
                desc = "Treesitter Search"
            },
            {
                "<c-s>",
                mode = { "c" },
                function ()
                    require("flash").toggle()
                end,
                desc = "Toggle Flash Search"
            }
        }
    }
}
