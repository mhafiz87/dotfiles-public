-- Auto-fold docstrings when a python buffer opens. nvim sources ftplugins
-- natively (verified for .lua on 0.13), and init.lua already loaded the
-- module, so this require hits the package cache.
require("config.pydochide").fold()

-- Restore nvim's automatic K -> vim.lsp.buf.hover() for python buffers.
-- The runtime ftplugin sets keywordprg to `python3 -m pydoc`, which would
-- make K run pydoc in a terminal — and it also blocks the automatic
-- mapping: nvim only installs it when keywordprg is empty or "default",
-- and that check compares the setting script's runtimepath name (forward
-- slashes) against expand('$VIMRUNTIME') (backslashes on Windows), so a
-- ftplugin-set keywordprg never counts as default (verified on 0.13).
-- An empty keywordprg passes the first check, so basedpyright's attach
-- installs the buffer-local K mapping — same as lua buffers, where
-- keywordprg stays unset. The ftplugin phase runs before LSP attach
-- (verified), so this reset lands in time. pydoc lives on as :Pydoc.
vim.bo.keywordprg = ""

-- pydoc for the word under the cursor (or the given name), in a terminal
-- window — the old keywordprg behavior, kept as an explicit command. The
-- executable choice mirrors nvim's ftplugin (python3, else python).
-- Guarded: ftplugins can re-run (e.g. :doautocmd FileType).
if vim.fn.exists(":Pydoc") == 0 then
    vim.api.nvim_create_user_command(
        "Pydoc",
        function (cmd)
            local name = cmd.args ~= "" and cmd.args or vim.fn.expand("<cword>")
            local py = vim.fn.executable("python3") == 1 and "python3" or "python"
            vim.cmd("terminal " .. py .. " -m pydoc " .. vim.fn.shellescape(name))
        end,
        {
            nargs = "?",
            desc = "Python documentation via pydoc (word under cursor or name)"
        }
    )
end
