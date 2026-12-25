-- Global keymaps. Requirements accumulate here as the spec grows.
-- Conventions: <leader> and <localleader> are set in options.lua; prefer
-- <leader> for user-facing mappings and which-key-style group prefixes once
-- a plugin spec defines them.

-- Exit insert / command-line mode with a two-key sequence.
vim.keymap.set({ "i", "c" }, "jk", "<Esc>", { desc = "Exit Insert/Command-Line Mode" })

-- Cycle search matches with the cursor centered; 'zv' opens folds around
-- the match so context stays visible.
vim.keymap.set("n", "n", "nzzzv", { desc = "Next Match (Centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Prev Match (Centered)" })

-- Re-select the region after indenting so it can be adjusted again.
vim.keymap.set("v", "<", "<gv", { desc = "Outdent and Re-select" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent and Re-select" })

-- Yank the visual selection without resetting the cursor: Vim's default
-- moves it to the start of the yanked region. Park the corner in mark z,
-- yank, then jump back (non-recursive, so the RHS 'y' stays built-in).
vim.keymap.set("v", "y", "mzy`z", { desc = "Yank Selection (Keep Cursor)" })

-- Move the current line (normal/insert) or visual selection down/up and
-- re-indent. Insert-mode variants return to insert mode at the old spot
-- ('gi'). Alt sequences need the terminal to send Alt as escape codes.
vim.keymap.set("n", "<A-j>", "<Cmd>m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("n", "<A-k>", "<Cmd>m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("i", "<A-j>", "<Esc><Cmd>m .+1<CR>==gi", { desc = "Move Line Down" })
vim.keymap.set("i", "<A-k>", "<Esc><Cmd>m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })

-- Toggle case without the cursor drifting right: remember the position,
-- run the built-in ~ (count passed via vim.v.count1), then restore.
vim.keymap.set("n", "~", function ()
    local pos = vim.api.nvim_win_get_cursor(0)
    vim.cmd("normal! " .. vim.v.count1 .. "~")
    vim.api.nvim_win_set_cursor(0, pos)
end, { desc = "Toggle Case (Keep Cursor)" }
)

-- Toggle python docstrings between hidden (folded) and shown. The state is
-- detected from the actual folds, so manual zo/zc cannot desync it. Python
-- buffers fold automatically via after/ftplugin/python.lua; :PyDocHide
-- always re-folds. Outside python buffers it warns instead.
vim.keymap.set("n", "<leader>pd", function ()
    require("config.pydochide").toggle()
end, { desc = "Toggle Python Docstrings" }
)
