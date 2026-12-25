-- Completion: blink.cmp (stable v1) + colorful-menu for menu labels.
-- Pinned to version = "1.*": V2 is under development with breaking changes.
-- At a release tag blink downloads a prebuilt fuzzy-matcher binary (curl +
-- git), so no Rust toolchain is needed; the default
-- "prefer_rust_with_warning" implementation falls back to pure Lua when the
-- binary is unavailable. Snippets run through blink's native vim.snippet
-- engine, which loads friendly-snippets directly — no LuaSnip.

return {
    {
        "saghen/blink.cmp",
        version = "1.*",
        event = "InsertEnter",
        dependencies = {
            "rafamadriz/friendly-snippets", -- data only, loaded by vim.snippet
            "xzbdmw/colorful-menu.nvim"
        },
        opts = {
            -- Tab/S-Tab cycle the menu when it is visible, otherwise
            -- jump snippet placeholders (fallback inserts a tab when
            -- neither applies); <CR> accepts, <C-e> hides,
            -- <C-j>/<C-k> scroll the docs popup. The super-tab preset
            -- alone would make Tab accept and S-Tab snippet-only.
            -- <C-Space> shows the menu / docs; <C-S-2> is the alias
            -- for terminals that send Ctrl+Space as <C-S-2>, with
            -- the same command chain.
            keymap = {
                preset = "super-tab",
                ["<C-S-2>"] = { "show", "show_documentation", "hide_documentation" },
                ["<CR>"] = { "accept", "fallback" },
                ["<Tab>"] = {
                    function (cmp)
                        if cmp.is_menu_visible() then
                            return cmp.select_next()
                        end
                        return cmp.snippet_forward()
                    end,
                    "fallback"
                },
                ["<S-Tab>"] = {
                    function (cmp)
                        if cmp.is_menu_visible() then
                            return cmp.select_prev()
                        end
                        return cmp.snippet_backward()
                    end,
                    "fallback"
                }
            },
            completion = {
                documentation = { auto_show = true },
                menu = {
                    draw = {
                        -- colorful-menu merges label + label_description into
                        -- the label, so the description column is dropped.
                        columns = { { "kind_icon" }, { "label", gap = 1 } },
                        components = {
                            label = {
                                text = function (ctx)
                                    return require("colorful-menu").blink_components_text(ctx)
                                end,
                                highlight = function (ctx)
                                    return require("colorful-menu").blink_components_highlight(ctx)
                                end
                            }
                        }
                    }
                }
            },
            signature = { enabled = true },
            sources = { default = { "lsp", "path", "snippets", "buffer" } }
        },
        config = function (_, opts)
            require("blink.cmp").setup(opts)
            -- colorful-menu recommends a bold-only match highlight (no fg
            -- color) so its treesitter colors stay readable; re-apply on
            -- colorscheme changes so the theme cannot override it.
            local function style_matches()
                vim.api.nvim_set_hl(0, "BlinkCmpLabelMatch", { bold = true })
            end
            style_matches()
            vim.api.nvim_create_autocmd("ColorScheme", { callback = style_matches })
        end
    }
}
