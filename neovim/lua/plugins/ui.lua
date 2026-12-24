-- UI plugins: icons, statusline, dashboard, ...
-- (neovim-spec.md groups UI plugins in this file.)

-- LSP statusline section: icon + names of clients attached to the current
-- buffer. mini.statusline's built-in section shows only a '+' count per
-- server; names are more informative. Hidden on narrow windows (same
-- trunc_width as the built-in section).
local function lsp_section()
    local ms = require("mini.statusline")
    if ms.is_truncated(75) then
        return ""
    end
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    if #clients == 0 then
        return ""
    end
    local names = {}
    for _, client in ipairs(clients) do
        table.insert(names, client.name)
    end
    return "󰰎 " .. table.concat(names, ", ")
end

-- Statusline content for the active window: mini.statusline's default
-- composition with the LSP section replaced by lsp_section().
local function statusline_active()
    local ms = require("mini.statusline")
    local mode, mode_hl = ms.section_mode({ trunc_width = 120 })
    local git = ms.section_git({ trunc_width = 40 })
    local diff = ms.section_diff({ trunc_width = 75 })
    local diagnostics = ms.section_diagnostics({ trunc_width = 75 })
    local lsp = lsp_section()
    local filename = ms.section_filename({ trunc_width = 140 })
    local fileinfo = ms.section_fileinfo({ trunc_width = 120 })
    local location = ms.section_location({ trunc_width = 75 })
    local search = ms.section_searchcount({ trunc_width = 75 })

    return ms.combine_groups({
        { hl = mode_hl, strings = { mode } },
        { hl = "MiniStatuslineDevinfo", strings = { git, diff, diagnostics, lsp } },
        "%<", -- Mark general truncate point
        { hl = "MiniStatuslineFilename", strings = { filename } },
        "%=", -- End left alignment
        { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
        { hl = mode_hl, strings = { search, location } }
    })
end

return {
    {
        -- Icon provider; which-key detects it at setup, so load at startup.
        -- version = "*" tracks the stable channel; see neovim-spec.md.
        "nvim-mini/mini.icons",
        version = "*",
        opts = {}
    },
    {
        -- Statusline; uses mini.icons for file-type icons.
        -- version = "*" tracks the stable channel; see neovim-spec.md.
        "nvim-mini/mini.statusline",
        version = "*",
        dependencies = { "nvim-mini/mini.icons" },
        opts = {
            content = {
                active = statusline_active
            }
        }
    }
}
