-- UI plugins: icons, statusline, dashboard, ...
-- (neovim-spec.md groups UI plugins in this file.)

return {
    {
        -- Icon provider; which-key detects it at setup, so load at startup.
        -- version = "*" tracks the stable channel; see neovim-spec.md.
        "nvim-mini/mini.icons",
        version = "*",
        opts = {}
    }
}
