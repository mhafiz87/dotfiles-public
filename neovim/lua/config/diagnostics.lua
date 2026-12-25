-- Diagnostic UI (signs, virtual text, floats). Baseline only: LSP servers
-- publish diagnostics via vim.diagnostic; virtual text, underline,
-- and float style keep Neovim defaults. Sign glyphs are emoji; only
-- severity_sort is enabled, so errors surface before warnings/hints.

vim.diagnostic.config({
    severity_sort = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "💥",
            [vim.diagnostic.severity.WARN] = "⚠️",
            [vim.diagnostic.severity.INFO] = "💡",
            [vim.diagnostic.severity.HINT] = "🔍"
        }
    }
})

-- Jump to the next/previous diagnostic, then show its float. These feed
-- the ] / [ hydra loop. The float opens on a schedule with
-- close_events = {} and focus = false: jump's CursorMoved fires after
-- this function returns, and open_float closes on the next CursorMoved
-- — a default close_events would let that event kill the new float
-- (and, on repeated jumps, race the close of the previous float, so
-- floats appeared only every other jump); focus = false stops a
-- second call from focusing the existing float (focus_id reuse) and
-- instead closes it and opens a fresh one. A CursorMoved guard then
-- dismisses the float on the next real move: the deferred jump event
-- is ignored because the cursor is still at the jump target.
local float_close_group = nil

local function jump_and_show_float(count)
    local bufnr = vim.api.nvim_get_current_buf()
    vim.diagnostic.jump({ count = count })
    local target = vim.api.nvim_win_get_cursor(0)
    vim.schedule(function ()
        local _, winid = vim.diagnostic.open_float({
            scope = "line",
            close_events = {},
            focus = false
        })
        if not winid then
            return
        end
        if float_close_group then
            pcall(vim.api.nvim_del_augroup_by_name, float_close_group)
        end
        float_close_group = "diagnostic_float_close_" .. winid
        vim.api.nvim_create_autocmd("CursorMoved", {
            group = vim.api.nvim_create_augroup(float_close_group, { clear = true }),
            buffer = bufnr,
            callback = function ()
                local pos = vim.api.nvim_win_get_cursor(0)
                if pos[1] == target[1] and pos[2] == target[2] then
                    return -- deferred CursorMoved from the jump itself
                end
                pcall(vim.api.nvim_del_augroup_by_name, float_close_group)
                float_close_group = nil
                if vim.api.nvim_win_is_valid(winid) then
                    pcall(vim.api.nvim_win_close, winid, true)
                end
            end
        })
    end)
end

vim.keymap.set("n", "]d", function ()
    jump_and_show_float(1)
end, { desc = "Next Diagnostic (Float)" }
)

vim.keymap.set("n", "[d", function ()
    jump_and_show_float(-1)
end, { desc = "Prev Diagnostic (Float)" }
)

-- Show the current line's diagnostics in a floating window.
vim.keymap.set("n", "<leader>df", function ()
    vim.diagnostic.open_float({ scope = "line" })
end, { desc = "Show Diagnostic Float" }
)
