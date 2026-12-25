-- Git: gitsigns (gutter signs, blame, hunk staging) + diffview
-- (side-by-side diffs, file history). Commit/branch/push stay in the
-- terminal; mini.statusline already shows branch/diff and fff shows git
-- status, so no full git client (Neogit/fugitive) is wired up.
-- gitsigns keys are buffer-local (set in on_attach); diffview is lazy
-- on its commands.

return {
    {
        "lewis6991/gitsigns.nvim",
        event = "BufReadPost",
        opts = {
            on_attach = function (bufnr)
                local gs = package.loaded.gitsigns
                local function map(mode, lhs, rhs, opts)
                    opts = opts or {}
                    opts.buffer = bufnr
                    vim.keymap.set(mode, lhs, rhs, opts)
                end
                map("n", "]h", function ()
                    if not gs.next_hunk() then
                        vim.cmd.normal({ ">", "zz" })
                    end
                end, { desc = "Next Hunk" }
                )
                map("n", "[h", function ()
                    if not gs.prev_hunk() then
                        vim.cmd.normal({ "<", "zz" })
                    end
                end, { desc = "Prev Hunk" }
                )
                map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage Hunk" })
                map("n", "<leader>hr", gs.reset_hunk, { desc = "Reset Hunk" })
                map("n", "<leader>hS", gs.stage_buffer, { desc = "Stage Buffer" })
                map("n", "<leader>hR", gs.reset_buffer, { desc = "Reset Buffer" })
                map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview Hunk" })
                map("n", "<leader>hb", gs.blame, { desc = "Blame Line" })
                map("n", "<leader>hd", gs.diffthis, { desc = "Diff This" })
                map("n", "<leader>hD", function ()
                    gs.diffthis({ staged = true })
                end, { desc = "Diff This (Staged)" }
                )
                map("n", "<leader>ht", gs.toggle_deleted, { desc = "Toggle Deleted" })
            end
        }
    },
    {
        "sindrets/diffview.nvim",
        cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
        keys = {
            {
                "<leader>gd",
                function ()
                    vim.cmd.DiffviewOpen()
                end,
                desc = "Open Diff View"
            },
            {
                "<leader>gh",
                function ()
                    vim.cmd("DiffviewFileHistory " .. vim.fn.expand("%"))
                end,
                desc = "File History (Diffview)"
            },
            {
                "<leader>gq",
                function ()
                    vim.cmd.DiffviewClose()
                end,
                desc = "Close Diff View"
            }
        }
    }
}
