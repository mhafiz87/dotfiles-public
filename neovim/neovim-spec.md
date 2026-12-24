# Neovim Specification.md

Natural-language specification for this Neovim configuration. This file is the source of truth: requirements written here drive the config tree below.

## Target structure

```text
neovim/
├── neovim-spec.md          # this file — source of truth
├── init.lua                # minimal entry: bootstrap lazy.nvim, then require("config")
├── lua/
│   ├── config/
│   │   ├── init.lua        # wiring: options → keymaps → autocmds → diagnostics
│   │   ├── lazy.lua        # lazy.nvim bootstrap + imports lua/plugins/*
│   │   ├── options.lua     # editor options (numbers, tabs, search, undo, ...)
│   │   ├── keymaps.lua     # global keymaps + leader conventions
│   │   ├── autocmds.lua    # autocommands (yank highlight, rescans, ...)
│   │   └── diagnostics.lua # diagnostic signs / virtual text / floats
│   ├── plugins/            # one file per concern; each file is a spec table
│   │   ├── colorscheme.lua
│   │   ├── completion.lua  # blink.cmp or nvim-cmp
│   │   ├── lsp.lua         # mason + lspconfig/blink capabilities + servers
│   │   ├── treesitter.lua  # parsers, highlight, indent
│   │   ├── editor.lua      # which-key, comment, surround, etc.
│   │   ├── files.lua       # neo-tree/oil + fzf-lua/telescope
│   │   ├── git.lua         # gitsigns, diffview
│   │   ├── terminal.lua    # toggleterm
│   │   └── ui.lua          # lualine, noice, dashboard
│   └── util.lua            # small helpers shared by config + plugins
├── after/
│   ├── ftplugin/           # filetype overrides (nvim loads these natively)
│   └── queries/            # custom tree-sitter queries / injections
├── selene.toml             # Lua lint settings for this tree (std, globals)
└── .emmyrc.json            # EmmyLua analyzer settings (neovim runtime, vim globals)
```

## Conventions

- **Spec section → file:** an "Options" requirement maps to `lua/config/options.lua`; a plugin concern maps to `lua/plugins/<concern>.lua`.
- **Thin entry point:** `init.lua` only bootstraps lazy.nvim and calls `require("config")`.
- **Overrides live in `after/`:** filetype-specific tweaks and tree-sitter query overrides go in `after/ftplugin/` and `after/queries/`, not in `lua/`.
- **Symlink target:** the whole `neovim/` directory is linked (Windows junction / Linux symlink) to the Neovim config dir (`%LOCALAPPDATA%\nvim` on Windows, `~/.config/nvim` on Linux — see README), so `init.lua` must stay at `neovim/init.lua`. This spec and the lint configs ride along harmlessly.
- **Formatting:** the repo-root `luafmt.toml` governs `neovim/**/*.lua` (luafmt discovers config upward from each file). Do not add a nested one unless this tree needs a different style.
- **Lint config discovery:** verify at implementation time that `selene` and `emmylua_check` (run by prek from the repo root) pick up the nested `selene.toml` / `.emmyrc.json`; fallback is root-level configs or per-hook args.
