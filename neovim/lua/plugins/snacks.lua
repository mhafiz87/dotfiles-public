-- Snacks: small QoL modules only in the first pass. Early setup
-- (priority 1000, lazy = false) because some modules create autocmds at
-- setup. Modules not listed stay disabled by default; mini.icons
-- (ui.lua) provides icons. The picker is used only where fff does not
-- already cover it: buffers, diagnostics, jumps, keymaps, undo, LSP
-- symbols, and colorschemes. fff keeps <leader>ff / fg / fz / fw.

return {
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        opts = {
            bigfile = { enabled = true },
            indent = { enabled = true },
            input = { enabled = true },
            notifier = {
                enabled = true,
                timeout = 3000
            },
            picker = { enabled = true },
            words = { enabled = true }
        },
        keys = {
            {
                "<leader>,",
                function ()
                    require("snacks").picker.buffers()
                end,
                desc = "Buffers (snacks)"
            },
            {
                "<leader>sd",
                function ()
                    require("snacks").picker.diagnostics()
                end,
                desc = "Diagnostics (snacks)"
            },
            {
                "<leader>sD",
                function ()
                    require("snacks").picker.diagnostics_buffer()
                end,
                desc = "Buffer Diagnostics (snacks)"
            },
            {
                "<leader>sj",
                function ()
                    require("snacks").picker.jumps()
                end,
                desc = "Jumps (snacks)"
            },
            {
                "<leader>sk",
                function ()
                    require("snacks").picker.keymaps()
                end,
                desc = "Keymaps (snacks)"
            },
            {
                "<leader>su",
                function ()
                    require("snacks").picker.undo()
                end,
                desc = "Undo History (snacks)"
            },
            {
                "<leader>ss",
                function ()
                    require("snacks").picker.lsp_symbols()
                end,
                desc = "LSP Symbols (snacks)"
            },
            {
                "<leader>sS",
                function ()
                    require("snacks").picker.lsp_workspace_symbols()
                end,
                desc = "Workspace Symbols (snacks)"
            },
            {
                "<leader>uC",
                function ()
                    require("snacks").picker.colorschemes()
                end,
                desc = "Colorschemes (snacks)"
            },
            {
                "<leader>n",
                function ()
                    require("snacks").notifier.show_history()
                end,
                desc = "Notification History (snacks)"
            },
            {
                "<leader>un",
                function ()
                    require("snacks").notifier.hide()
                end,
                desc = "Dismiss All Notifications (snacks)"
            },
            {
                "]]",
                mode = { "n", "t" },
                function ()
                    require("snacks").words.jump(vim.v.count1)
                end,
                desc = "Next Reference (snacks)"
            },
            {
                "[[",
                mode = { "n", "t" },
                function ()
                    require("snacks").words.jump(-vim.v.count1)
                end,
                desc = "Prev Reference (snacks)"
            }
        }
    }
}
