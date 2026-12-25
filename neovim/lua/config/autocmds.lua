-- Autocommands. Requirements accumulate here as the spec grows.
-- Prefer vim.api.nvim_create_autocmd / vim.api.nvim_create_augroup with
-- descriptive group names. Plugin-specific autocmds stay in their plugin
-- specs (treesitter FileType, blink ColorScheme, LSP lazy-load triggers).

-- Flash the yanked region briefly, like Vim's visual yank highlight.
-- vim.hl.hl_op replaces the deprecated vim.hl.on_yank (vim.highlight alias).
vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("yank_highlight", { clear = true }),
    callback = function ()
        vim.hl.hl_op({ higroup = "IncSearch", timeout = 200 })
    end
})

-- Restore the cursor to the last position (' mark) when a file is read.
-- Guarded: only jump when the mark is set and still within the buffer;
-- pcall guards a mark whose column no longer fits the (edited) line.
vim.api.nvim_create_autocmd("BufReadPost", {
    group = vim.api.nvim_create_augroup("restore_cursor", { clear = true }),
    callback = function (args)
        local mark = vim.api.nvim_buf_get_mark(args.buf, "'")
        if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end
})

-- Window-local tweaks by filetype: spellchecking for prose-like buffers,
-- and wrapping for commit messages. spell and wrap are window-local
-- options, so they go through vim.wo (the window displaying the buffer);
-- vim.bo[buf] errors for window-local options — that broke LSP hover
-- previews, which open as markdown buffers. Python is handled by
-- after/ftplugin/python.lua, not here.
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("filetype_tweaks", { clear = true }),
    pattern = { "markdown", "text", "gitcommit" },
    callback = function (args)
        vim.wo.spell = true
        if args.match == "gitcommit" then
            vim.wo.wrap = true
        end
    end
})

-- Highlight the current line only in the active window; options.lua
-- enables cursorline globally, so this refines it per window.
vim.api.nvim_create_autocmd("WinEnter", {
    group = vim.api.nvim_create_augroup("cursorline_active_window", { clear = true }),
    callback = function ()
        vim.wo.cursorline = true
    end
})
vim.api.nvim_create_autocmd("WinLeave", {
    group = vim.api.nvim_create_augroup("cursorline_active_window", { clear = true }),
    callback = function ()
        vim.wo.cursorline = false
    end
})

-- Strip trailing whitespace before saving (modifiable buffers only).
-- The view is saved and restored so the substitution does not move
-- the cursor or scroll position.
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("trim_trailing_whitespace", { clear = true }),
    callback = function (args)
        if not vim.bo[args.buf].modifiable then
            return
        end
        local view = vim.fn.winsaveview()
        vim.api.nvim_buf_call(args.buf, function ()
            vim.cmd([[ silent %s/\s\+$//e ]])
        end)
        vim.fn.winrestview(view)
    end
})

-- Reload buffers changed externally. Pairs with autoread in
-- options.lua: without it, checktime would only prompt.
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, {
    group = vim.api.nvim_create_augroup("checktime_on_focus", { clear = true }),
    callback = function ()
        vim.cmd("checktime")
    end
})
