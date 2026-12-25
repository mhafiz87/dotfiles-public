-- File search: fff.nvim (fuzzy file picker + live content grep).
-- The build hook downloads a prebuilt native binary (curl) and falls back to
-- a cargo build if the download fails. lazy = false: the plugin
-- lazy-initialises itself on UIEnter, so no event trigger is needed.
-- No opts: upstream defaults apply (lazy_sync, frecency/history DBs under
-- stdpath, git status refreshed while the picker is open, picker border
-- follows the global winborder).

return {
    {
        "dmtrKovalenko/fff",
        build = function ()
            require("fff.download").download_or_build_binary()
        end,
        lazy = false,
        keys = {
            {
                "<leader>ff",
                function ()
                    require("fff").find_files()
                end,
                desc = "Find Files (fff)"
            },
            {
                "<leader>fg",
                function ()
                    require("fff").live_grep()
                end,
                desc = "Live Grep (fff)"
            },
            {
                "<leader>fz",
                function ()
                    require("fff").live_grep({ grep = { modes = { "fuzzy", "plain" } } })
                end,
                desc = "Live Grep Fuzzy Only (fff)"
            },
            {
                "<leader>fw",
                function ()
                    require("fff").live_grep_under_cursor()
                end,
                mode = { "n", "x" },
                desc = "Grep Word Under Cursor (fff)"
            }
        }
    }
}
