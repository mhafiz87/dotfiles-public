# Neovim Specification.md

Natural-language specification for this Neovim configuration. This file is the source of truth: requirements written here drive the config tree below.

## Target structure

```text
neovim/
├── neovim-spec.md          # this file — source of truth
├── init.lua                # minimal entry: options → bootstrap lazy.nvim → wire config
├── lua/
│   ├── config/
│   │   ├── init.lua        # wiring: keymaps → autocmds → diagnostics → pydochide → lsp-hover
│   │   ├── lazy.lua        # lazy.nvim bootstrap + imports lua/plugins/*
│   │   ├── options.lua     # editor options (numbers, tabs, search, undo, ...)
│   │   ├── keymaps.lua     # global keymaps + leader conventions
│   │   ├── autocmds.lua    # autocommands (yank highlight, cursor restore, ...)
│   │   ├── diagnostics.lua # diagnostic signs / virtual text / floats
│   │   ├── pydochide.lua   # python docstring folding (:PyDocHide, <leader>pd)
│   │   └── lsp-hover.lua   # decode HTML entities in LSP hover content
│   ├── plugins/            # one file per concern; each file is a spec table
│   │   ├── init.lua        # tracked directory anchor; empty spec list for now
│   │   ├── colorscheme.lua
│   │   ├── completion.lua  # blink.cmp + colorful-menu
│   │   ├── lsp.lua         # nvim-lspconfig config pack + vim.lsp.enable servers
│   │   ├── treesitter.lua  # parsers, highlight, indent
│   │   ├── editor.lua      # which-key, flash, comment, surround, etc.
│   │   ├── files.lua       # fff file/content search picker
│   │   ├── git.lua         # gitsigns, diffview
│   │   ├── terminal.lua    # toggleterm
│   │   └── ui.lua          # mini.icons, mini.statusline, noice, dashboard
│   └── util.lua            # small helpers shared by config + plugins
├── lsp/
│   └── ryl.lua             # ryl (yaml) server config — no pack entry exists
├── after/
│   ├── ftplugin/           # filetype overrides (nvim loads these natively)
│   │   └── python.lua      # python buffer setup: folds, keywordprg, :Pydoc
│   └── queries/            # custom tree-sitter queries / injections
├── selene.toml             # Lua lint settings for this tree (std, globals)
├── vim.yml                 # selene std library: lua51 base + vim global
└── .emmyrc.json            # EmmyLua analyzer settings (LuaJIT runtime, vim globals)
```

## Conventions

- **Spec section → file:** an "Options" requirement maps to `lua/config/options.lua`; a plugin concern maps to `lua/plugins/<concern>.lua`.
- **Thin entry point:** `init.lua` only bootstraps lazy.nvim and calls `require("config")`.
- **Overrides live in `after/`:** filetype-specific tweaks and tree-sitter query overrides go in `after/ftplugin/` and `after/queries/`, not in `lua/`.
- **Symlink target:** the whole `neovim/` directory is linked (Windows junction / Linux symlink) to the Neovim config dir (`%LOCALAPPDATA%\nvim` on Windows, `~/.config/nvim` on Linux — see README), so `init.lua` must stay at `neovim/init.lua`. This spec and the lint configs ride along harmlessly.
- **Formatting:** the repo-root `luafmt.toml` governs `neovim/**/*.lua` (luafmt discovers config upward from each file). Do not add a nested one unless this tree needs a different style.
- **Lint config discovery (verified):** prek runs both tools from the repo root and they need explicit config paths — the selene hook passes `--config neovim/selene.toml`, the emmylua-check hook passes `-c neovim/.emmyrc.json`. selene reads config from `$PWD` only (no upward search); emmylua_check discovers config relative to cwd.
- **selene syntax ceiling:** the installed selene build has no `luajit` feature — it parses Lua 5.1 only. Avoid LuaJIT-only syntax (`//`, `goto`, bitwise ops) in files selene checks, or rebuild selene with the feature enabled.
- **EmmyLua setup:** `vim` is whitelisted via `diagnostics.globals` in `.emmyrc.json` — the same file the EmmyLuaLs editor picks up (root marker). Full `vim.api.*` typing (`workspace.library` → `$VIMRUNTIME`) is machine-specific and belongs in the editor's LSP settings, not the committed config.

## Requirements

### Options: editor defaults

- `lua/config/options.lua` sets the global defaults (`vim.opt` / `vim.g`
  only), loaded first in `init.lua` before lazy.nvim evaluates specs.
- Leaders: `mapleader` / `maplocalleader` = `<Space>`.
- Indentation: `expandtab`, `shiftwidth`/`tabstop`/`softtabstop` = 4,
  `smartindent`.
- Appearance: `number` + `relativenumber`, `termguicolors`, `cursorline`,
  `signcolumn = "yes"`, `scrolloff`/`sidescrolloff` = 8, `wrap = false`
  (pinned — Neovim already defaults to off), `breakindent`,
  `list` with `listchars`, `winborder = "rounded"`, `smoothscroll`,
  `laststatus = 3`, `showmode = false` (statusline plugin shows the mode).
- netrw: line numbers stay on in directory listings. netrw re-applies
  `g:netrw_bufsettings` via `setl` on every listing refresh, and its
  default (`"noma nomod nonu nobl nowrap ro nornu"`) forces `nonu
  nornu`. The variable is only initialized when undefined, so setting
  it in options.lua — minus `nonu nornu` — wins and survives directory
  changes (an autocmd would be overwritten on the next refresh).
- Search: `ignorecase` + `smartcase`, `hlsearch`, `incsearch`,
  `inccommand = "split"`.
- Completion: `completeopt = "menu,menuone,noselect"` — insert-mode
  only (docs: "does not apply to cmdline-completion"); `menuone` shows
  the popup even for a single match, `noselect` keeps nothing
  pre-selected so `<CR>` never inserts a match blindly. Affects the
  built-in `<C-x>` family (incl. `<C-x><C-o>` LSP).
- Command-line completion (`:` / `/` / `?`) is governed by
  `wildoptions`, not `completeopt`. Set to `"pum,tagfile,fuzzy"`:
  `pum` + `tagfile` are the nvim 0.13 defaults (popup menu styled like
  insert completion; tag lists with kind/file); `fuzzy` adds
  subsequence matching sorted by best match — file/directory names
  keep wildcard expansion, fuzzy does not apply to them. Tab is the
  trigger (`wildchar`), `<C-p>`/`<C-n>`/arrows navigate. Keep
  `wildmode` at its default `"full"` — the docs say `list`/`longest`
  do not start wildmenu mode, which would bypass the popup.
- Files: `undofile` (persistent undo; the default `undodir`
  `stdpath("state")/undo` is created via `vim.fn.mkdir`), `swapfile = false`,
  `clipboard = "unnamedplus"`, `confirm`, `autoread`, `hidden`, `mouse = "a"`,
  `jumpoptions = "clean,stack"`.
- Splits & responsiveness: `splitright`, `splitbelow`, `updatetime = 200`,
  `timeoutlen = 300` (snappier which-key popups).

### Package manager: lazy.nvim

- Use [lazy.nvim](https://github.com/folke/lazy.nvim) as the plugin manager.
- `lua/config/lazy.lua` bootstraps it: when missing, clone
  `--branch=stable --filter=blob:none` into `stdpath("data")/lazy/lazy.nvim`,
  prepend it to the runtimepath, then
  `require("lazy").setup({ spec = { { import = "plugins" } } })`.
- Plugin specs live in `lua/plugins/<concern>.lua` — one file per concern,
  each returning a spec table; `lua/plugins/init.lua` is the tracked
  directory anchor (empty spec list until the first plugin).
- Options and leaders load before lazy.nvim evaluates specs (init.lua order),
  so specs may reference `<leader>`.

### Which-key: keymap discovery

- Use [which-key.nvim](https://github.com/folke/which-key.nvim) for keymap
  discovery and group hints.
- Spec lives in `lua/plugins/editor.lua` (editor-utility plugins group
  there); loads on the `VeryLazy` event.
- Layout preset: `"helix"` — narrow side panel in the top-right corner.
- Register `<leader>?` to show buffer-local keymaps.
- `].` / `[.` open the looping hydra menus for `]` / `[` (which-key
  `show({ keys = ..., loop = true })`): the popup stays open until
  `<esc>`, letting you chain next/prev actions (buffers, diagnostics,
  quickfix, ...) without re-triggering. The trigger mappings are hidden
  from the popup itself.
- Every mapping defined anywhere in the config sets a `desc` field so
  which-key can display it.
- Leader group labels (in `opts.spec`, rendered as `+<name>`):
  `<leader>h` → `+hunk` (gitsigns), `<leader>g` → `+diffview`,
  `<leader>f` → `+find` (fff), `<leader>p` → `+python` (pydochide),
  `<leader>d` → `+diagnostics` (native `vim.diagnostic`),
  `<leader><leader>` → `+flash` (flash.nvim).

### Navigation: flash

- Use [flash.nvim](https://github.com/folke/flash.nvim) for labelled
  jumps, enhanced `f`/`t`/`F`/`T` motions, and treesitter selection.
  Spec lives in `lua/plugins/editor.lua` (editor-utility plugins group
  there); loads on the `VeryLazy` event.
- No `opts`: upstream defaults apply — char motions enabled,
  multi-window jumps, `modes.search.enabled = false` (labels appear
  during `/` / `?` only when toggled with `<c-s>`), so existing
  `n` / `N` + `hlsearch` behaviour is untouched.
- Keys use a double-leader prefix so bare `s`/`S`/`r`/`R` keep their
  built-in meanings: `<leader><leader>s` (`n`/`x`/`o`) jump,
  `<leader><leader>S` (`n`/`x`/`o`) treesitter, `<leader><leader>r`
  (`o`) remote, `<leader><leader>R` (`o`/`x`) treesitter search, and
  `<c-s>` (`c`) toggles search labels. All use `function()`
  rhs (never `:lua` / `<cmd>lua`) so dot-repeat works.
- `S` / `R` need a treesitter parser for the filetype; files without
  one fall back gracefully. No `<C-Space>` treesitter binding — that
  would collide with blink.cmp's super-tab trigger.

### Keymaps: global ergonomics

- `lua/config/keymaps.lua` holds the global mappings; every one sets a
  `desc` for which-key.
- `jk` exits insert and command-line mode (`<Esc>`); it relies on
  `timeoutlen` so literal "jk" text isn't eaten.
- `n` / `N` cycle search matches centered, opening folds around the match
  (`nzzzv` / `Nzzzv`).
- Visual-mode `<` / `>` indent/outdent and re-select the region (`<gv` /
  `>gv`) so repeated indentation doesn't need re-selection.
- Visual-mode `y` yanks the selection and keeps the cursor where it was
  (Vim's default jumps to the start of the yanked region); it parks the
  corner in mark `z` and jumps back.
- `<A-j>` / `<A-k>` move the current line (normal/insert) or the visual
  selection down/up and re-indent (`==` / `gv=`); insert-mode variants
  return to insert mode with `gi`. Alt sequences depend on the terminal.
- Normal-mode `~` toggles case and keeps the cursor on the character
  (Vim's default steps right one); the count is passed through.

### Diagnostics: baseline

- No diagnostic plugin: diagnostics come from the LSP servers
  (ruff, basedpyright, emmylua_ls, ryl, markdown_oxide) via native
  `vim.diagnostic`.
- `lua/config/diagnostics.lua` sets `severity_sort = true` and emoji
  sign glyphs (`💥` error, `⚠️` warning, `💡` info, `🔍` hint);
  virtual text, underline, and float style keep Neovim defaults.
- Keymaps (normal mode, `function()` rhs, `desc` for which-key):
  `]d` / `[d` jump to the next/previous diagnostic via
  `vim.diagnostic.jump({ count = ±1 })` and then show its float via
  `vim.diagnostic.open_float({ scope = "line", close_events = {},
  focus = false })` on a schedule — `CursorMoved` fires only after
  the jump returns, and `open_float` closes on the next
  `CursorMoved`, so a default `close_events` would kill the new
  float (and, on repeated jumps, race the close of the previous
  float, showing floats only every other jump); `focus = false`
  stops a second call from focusing the existing float (`focus_id`
  reuse) and instead closes it and opens a fresh one; a
  `CursorMoved` guard dismisses the float on the next real move,
  ignoring the deferred jump event (cursor still at the jump
  target) (feeding the `]` / `[` hydra loop), `<leader>df` shows
  the current line's diagnostics in a floating window via
  `vim.diagnostic.open_float({ scope = "line" })`.

### Autocmds: general buffer behaviour

- `lua/config/autocmds.lua` holds the general autocmds; plugin-specific
  ones stay in their plugin specs (treesitter `FileType`, blink
  `ColorScheme`, LSP lazy-load triggers). Each uses a descriptive
  `nvim_create_augroup` with `clear = true`.
- `TextYankPost` flashes the yanked region via `vim.hl.hl_op`
  (`IncSearch`, 200ms) — the replacement for the deprecated
  `vim.hl.on_yank` / `vim.highlight` alias.
- `BufReadPost` restores the cursor to the last position (`'` mark),
  guarded to a set mark still within the buffer and `pcall`-guarded
  against a column that no longer fits the edited line.
- `FileType`: `spell` for markdown / text / gitcommit, plus `wrap` for
  gitcommit, set via `vim.wo` — both are window-local options, so
  `vim.bo[buf]` errors (this broke LSP hover previews, which open as
  markdown buffers). Python is handled by `after/ftplugin/python.lua`.
- `WinEnter` / `WinLeave` set `cursorline` only in the active window
  (refining the global `cursorline` in options.lua).
- `BufWritePre` strips trailing whitespace in modifiable buffers only,
  saving/restoring the window view so cursor and scroll position are
  preserved.
- `BufEnter` / `FocusGained` run `checktime`, relying on `autoread` in
  options.lua to reload externally changed files without prompting.

### Colorscheme: tokyonight

- Use [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) as the
  colorscheme, `moon` style. Spec lives in `lua/plugins/colorscheme.lua`.
- `lazy = false` + `priority = 1000`: loads before all other plugins so
  everything is themed from startup — no flicker, no default-colorscheme
  flash.
- `opts = { style = "moon" }` with a `config` that calls `setup(opts)`
  then `vim.cmd.colorscheme("tokyonight")` — the README requires the
  configuration to be set BEFORE loading the colorscheme. Upstream's
  default style is already `moon`, but pinning it explicitly keeps the
  intent if that ever changes.
- Styles: `storm`, `moon`, `night`, `day`. Each also exists as its own
  colorscheme name (`:colorscheme tokyonight-moon`), which works without
  any setup if you prefer the plugin defaults.
- Auto plugin integration: under lazy.nvim, tokyonight themes managed
  plugins automatically (`plugins.auto = true`) — which-key,
  mini.statusline, mini.icons, and completion engines (blink.cmp /
  nvim-cmp) are all in its supported table, so no per-plugin theme
  config is needed. Treesitter uses core highlight groups that every
  colorscheme defines.
- Requires nvim ≥ 0.8; tracks the default `main` branch.

### Icons: mini.icons

- Use [mini.icons](https://github.com/nvim-mini/mini.icons) as the icon
  provider (which-key `icons.*` plus future UI plugins).
- Spec lives in `lua/plugins/ui.lua`; tracks the stable channel
  (`version = "*"`) and loads at startup so which-key detects it during
  its `VeryLazy` setup. `opts = {}` makes lazy.nvim call
  `require("mini.icons").setup()` automatically.
- Switch to the main branch (`version = false`) only if a requirement
  needs an unreleased feature.

### Statusline: mini.statusline

- Use [mini.statusline](https://github.com/nvim-mini/mini.statusline) as the
  statusline. Spec lives in `lua/plugins/ui.lua`; tracks the stable channel
  (`version = "*"`) and depends on mini.icons for file-type icons.
- Content: custom `content.active` mirroring mini.statusline's default
  composition (mode, git branch, diff, diagnostics, LSP, filename with
  icon, file info, location, search count), with the LSP section replaced
  by a local helper showing attached clients' *names* (e.g.
  `󰰎 emmylua_ls`) instead of the built-in '+' count. The mode section
  compensates for `showmode = false` in options.lua.
- Global statusline (`laststatus = 3`) is already set in options.lua.

### UI: snacks.nvim

- Use [snacks.nvim](https://github.com/folke/snacks.nvim) for small QoL
  modules only in the first pass. Spec lives in `lua/plugins/snacks.lua`;
  `priority = 1000`, `lazy = false` (setup creates autocmds). Modules
  not listed stay disabled by default — explicit `enabled = true` is
  required per module. mini.icons (ui.lua) provides icons.
- Enabled first pass: `bigfile` (large files), `indent` (guides),
  `input` (better `vim.ui.input`), `notifier` (pretty `vim.notify`,
  `timeout = 3000`), `picker`, and `words` (LSP reference navigation).
- Picker keys only where fff does not already cover it: `<leader>,`
  buffers, `<leader>sd` / `<leader>sD` diagnostics,
  `<leader>sj` jumps, `<leader>sk` keymaps, `<leader>su` undo,
  `<leader>ss` / `<leader>sS` LSP symbols, `<leader>uC` colorschemes.
  fff keeps `<leader>ff` / `fg` / `fz` / `fw`. `<leader>s` gets a
  `+search` group label in `lua/plugins/editor.lua`.
- `]]` / `[[` jump to the next/previous LSP reference via
  `require("snacks").words.jump(±vim.v.count1)` (normal/terminal mode).
  `<leader>n` shows notification history; `<leader>un` dismisses all.
- Deliberately off for now: `explorer` (duplicates fff/netrw),
  `terminal` / `lazygit` / `git` / `gh` / `gitbrowse` (git stays
  minimal — gitsigns + diffview, terminal for commit/push),
  `dashboard`, `quickfile`, `statuscolumn`, `scroll`, `scope`,
  `dim`, `zen`, `bufdelete`, `scratch`, `toggle`. Enable one at a
  time in later passes.

### LSP: nvim-lspconfig config pack

- Use [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) as a
  *config pack*: its server configs live in the plugin's `lsp/` directory
  and `vim.lsp.config` discovers them automatically. The legacy
  `require("lspconfig")` framework is deprecated upstream — never use it;
  configure with `vim.lsp.config()` and activate with `vim.lsp.enable()`.
- Spec lives in `lua/plugins/lsp.lua`; lazy-loads on `BufReadPre` /
  `BufNewFile`, and its `config` calls `vim.lsp.enable(...)`.
- Server 1: `emmylua_ls` (EmmyLuaLs). The pack's config assumes the
  binary is on PATH and uses `.emmyrc.json` as a root marker, so this
  repo's `.emmyrc.json` drives in-editor diagnostics (same file the prek
  `emmylua_check` hook reads) — no overrides needed.
- Server 2: `markdown_oxide` ([Obsidian-compatible PKM LSP](https://github.com/Feel-ix-343/markdown-oxide)).
  The pack's config assumes the binary is on PATH; root markers are
  `.git` / `.obsidian` / `.moxide.toml`. Its `on_attach` adds the
  `:LspToday` / `:LspTomorrow` / `:LspYesterday` daily-note commands.
- Server 3: `ruff` — Ruff's built-in Rust LSP (stable since v0.5.3; the
  standalone `ruff-lsp` is deprecated). Linting, code actions, and
  formatting for python; `cmd = { "ruff", "server" }`, binary from
  `pip install ruff`. Root markers: `pyproject.toml`, `ruff.toml`,
  `.ruff.toml`, `.git`. Settings go through
  `vim.lsp.config("ruff", { init_options = { settings = ... } })`;
  project rules live in `pyproject.toml` (`[tool.ruff]`).
- Server 4: `basedpyright` — a [pyright](https://detachhead.github.io/basedpyright)
  fork; type checking, completion, hover, and navigation for python.
  `cmd = { "basedpyright-langserver", "--stdio" }`, binary from
  `npm install -g basedpyright`. Root markers: `pyrightconfig.json`,
  `pyproject.toml`, `setup.py`, `setup.cfg`, `requirements.txt`,
  `Pipfile`, `.git`. Its `on_attach` adds the buffer commands
  `:LspPyrightOrganizeImports` and `:LspPyrightSetPythonPath`.
- Server 5: `ryl` — a fast YAML linter/formatter with a built-in LSP mode
  ([owenlamont/ryl](https://github.com/owenlamont/ryl), `ryl server`).
  The pack has no config for it (ryl's editor-integration docs say to
  register it manually until one exists), so the config lives in the
  repo's own `lsp/ryl.lua`: `vim.lsp.config` discovers `lsp/<name>.lua`
  from anywhere on the runtimepath, and this config dir is on it via the
  junction/symlink. `cmd = { "ryl", "server" }`, `filetypes = { "yaml" }`
  (markdown embedded-YAML support deliberately not wired up yet), root
  markers `.ryl.toml` / `ryl.toml` / `.git` per ryl's docs. Two
  caveats: ryl enables no lint rules without configuration (diagnostics
  need a `.ryl.toml` or user-global config; formatting works regardless),
  and it is meant to run alongside a schema server
  (Red Hat's `yaml-language-server`), which is not installed here.
- Per-filetype attach: every pack config declares `filetypes`, so
  `vim.lsp.enable` alone starts each server when a matching buffer
  loads — no manual FileType autocmd. ruff + basedpyright both declare
  `{ "python" }` and attach to the same buffer (ruff = lint/format,
  basedpyright = types); the statusline shows both client names.
- Servers are installed system-wide (PATH); Mason is not used.
- Per-server customization: `vim.lsp.config(name, {...})` in the spec, or
  `after/lsp/<name>.lua` once overrides grow (the latter wins over the
  pack's config by runtimepath priority).
- Adding a language: one `vim.lsp.enable` entry plus an optional override
  block. Servers must be reachable on PATH — no machine-specific absolute
  paths in this public repo.

### Completion: blink.cmp + colorful-menu

- Use [blink.cmp](https://github.com/saghen/blink.cmp) for insert-mode
  completion; spec lives in `lua/plugins/completion.lua`, loads on
  `InsertEnter`.
- Pinned `version = "1.*"`: V2 is under active development with breaking
  changes; v1 is the stable line (docs: [cmp.saghen.dev](https://cmp.saghen.dev)).
- No Rust toolchain required: at a release tag blink downloads a prebuilt
  fuzzy-matcher binary (needs curl + git); the default
  `fuzzy.implementation = "prefer_rust_with_warning"` falls back to the
  pure-Lua matcher when the binary is unavailable.
- Snippets run through blink's native `vim.snippet` engine (nvim 0.13),
  which loads [friendly-snippets](https://github.com/rafamadriz/friendly-snippets)
  directly — that dependency is data only; no LuaSnip/mini.snippets.
- Keymap preset `super-tab`, with Tab/S-Tab and `<CR>` overridden:
  Tab cycles next / S-Tab previous while the menu is visible,
  otherwise they jump snippet placeholders, falling back to a
  literal tab; `<CR>` accepts. (The preset alone makes Tab accept
  and S-Tab snippet-only.) `<C-e>` hides, `<C-j>`/`<C-k>` scroll
  the docs popup, `<C-Space>` trigger/show-docs/hide-docs (a
  command chain), plus a `<C-S-2>` alias with the same chain for
  terminals that send Ctrl+Space as `<C-S-2>`. Preset mappings
  register buffer-locally on `InsertEnter`, so they win over
  other insert-mode mappings (e.g. autopairs) without clobbering
  them.
- Sources: the blink default `{ "lsp", "path", "snippets", "buffer" }`,
  kept explicit in the spec for discoverability.
- Documentation popup `auto_show = true` (opens 500ms after selection);
  signature help enabled (experimental, opt-in in v1). The popup depends
  on the server providing documentation via `completionItem/resolve`
  (verified headless on 0.13): emmylua_ls returns markdown docstrings and
  the popup opens; basedpyright's resolve response carries no
  `documentation`/`detail` at all, so for python the popup stays closed
  until the server changes — `K` hover is unaffected (basedpyright serves
  docstrings there).
- [colorful-menu.nvim](https://github.com/xzbdmw/colorful-menu.nvim)
  renders the menu labels: the `label` component comes from
  `blink_components_text` / `blink_components_highlight`, and the columns
  are `{ kind_icon }` + `{ label }` (the description column is dropped —
  colorful-menu merges label and label_description into the label).
  Coverage: basedpyright has built-in query support; `lua_ls` is supported
  but this stack runs emmylua_ls, and yaml/toml/json have no built-in
  queries — those fall back to kind-based highlighting. It leans on
  treesitter queries, so installing parsers makes it richer over time.
- `BlinkCmpLabelMatch` is set to bold-only (no fg color) per
  colorful-menu's recommendation, re-applied on `ColorScheme` so the
  theme cannot override it.
- No LSP capability wiring needed: nvim ≥ 0.11's native `vim.lsp.config`
  merges blink's capabilities automatically.
- `completeopt` is already `"menu,menuone,noselect"` (options.lua) —
  blink's requirement; cmdline completion stays native (`wildoptions`).

### File search: fff

- Use [fff](https://github.com/dmtrKovalenko/fff) (`dmtrKovalenko/fff`, not
  the old `fff.nvim` name) for fuzzy file picking and live content grep.
  Spec lives in `lua/plugins/files.lua`; it replaces the planned
  fzf-lua/telescope picker — a file *tree* (neo-tree/oil) is still not
  wired up.
- `build` runs `require("fff.download").download_or_build_binary()`: it
  downloads a prebuilt native binary per platform (curl on PATH) and falls
  back to `cargo build --release -p fff-nvim` only if the download fails.
  `lazy = false`: the plugin lazy-initialises itself on `UIEnter`, so no
  event trigger is needed.
- No `opts`: upstream defaults apply — `lazy_sync = true`, frecency and
  history DBs under `stdpath("cache")` / `stdpath("data")`, git status
  refreshed while the picker is open, and the picker border follows the
  global `winborder = "rounded"`. The debug scoring panel stays off by
  default (`:FFFDebug` / `<F2>` in the picker toggles it).
- Keys (all with `desc` for which-key): `<leader>ff` find files,
  `<leader>fg` live grep, `<leader>fz` live grep with fuzzy/plain modes
  only, `<leader>fw` (normal + visual) grep the word under the cursor /
  selection.
- The persistent mapped index (`vim.g.fff` `base_path`/`mapped_index` plus
  a `VimLeavePre` save autocmd) is deliberately *not* wired up: it
  disables the background watcher, so new/deleted files stay stale until
  the project's `.fff` file is deleted and the project is reopened.
- Commands: `:FFFScan` (rescan), `:FFFRefreshGit`, `:FFFHealth`,
  `:FFFDebug [on|off|toggle]`, `:FFFOpenLog`.

### Git: gitsigns + diffview

- Use [gitsigns](https://github.com/lewis6991/gitsigns.nvim) for gutter
  signs, blame, and hunk staging, and
  [diffview](https://github.com/sindrets/diffview.nvim) for side-by-side
  diffs and file history. Spec lives in `lua/plugins/git.lua`.
- Minimal on purpose: commit/branch/push stay in the terminal, and no
  full git client (Neogit/fugitive) is wired up. `mini.statusline`
  already shows branch/diff and fff already shows git status, so no
  plugin is needed just for status display.
- gitsigns loads on `BufReadPost` with default opts; its keys are
  buffer-local, set in `on_attach`: `]h` / `[h` next/prev hunk,
  `<leader>hs` stage hunk, `<leader>hr` reset hunk, `<leader>hS` /
  `<leader>hR` stage/reset buffer, `<leader>hp` preview hunk,
  `<leader>hb` blame line, `<leader>hd` / `<leader>hD` diff this
  (index / staged), `<leader>ht` toggle deleted sections.
- diffview is lazy on its commands (`DiffviewOpen`, `DiffviewClose`,
  `DiffviewFileHistory`) with default opts: `<leader>gd` open,
  `<leader>gh` file history for the current file, `<leader>gq` close.

### Treesitter: nvim-treesitter

- Use [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
  for parser management, syntax highlighting, and indentation. Spec lives in
  `lua/plugins/treesitter.lua`.
- Branch: `main` — the active rewrite (requires nvim 0.12+). `master` is
  frozen for nvim 0.11, and the old `require("nvim-treesitter.configs")`
  API does not exist on `main`. Chosen over alternatives (e.g.
  tree-sitter-manager) because it is the upstream project the others borrow
  queries from, the only one shipping indent queries, and actively
  maintained.
- `lazy = false`: the plugin registers filetype→language mappings when it
  loads, and lazy.nvim does not support lazy-loading it.
- `build = ":TSUpdate"`: refreshes installed parsers after a plugin update;
  a no-op until parsers are installed.
- Wiring (in the spec's `config`): a `FileType` autocmd calls
  `vim.treesitter.start()` — pcall-guarded, because it *errors* (rather
  than returning false) when no parser exists for the filetype — and on
  success sets `indentexpr` to
  `v:lua.require'nvim-treesitter'.indentexpr()`.
- Autocmd ordering (verified on 0.13): core registers its `filetypeplugin`
  and `filetypeindent` FileType autocmds before plugins load, so this
  autocmd runs after them — when a parser exists, its `indentexpr` wins
  over a core indent script (e.g. `GetVimIndent`); when none exists the
  core value (or `smartindent`) stays. A `syntaxset` autocmd runs last and
  falls back to legacy syntax only when treesitter highlighting is not
  active (`b:ts_highlight`, set by the highlighter).
- Bundled parsers: nvim 0.13 ships eight parsers **and** their queries out
  of the box — `c`, `diff`, `lua`, `markdown`, `markdown_inline`, `query`,
  `vim`, `vimdoc` — so these highlight with no plugin and no compiler.
  Everything else needs an install.
- Installing languages: `:TSInstall <name>` (async; `!` forces). Requires
  tree-sitter-cli ≥ 0.26.1, tar, curl, and a C compiler on PATH — without
  a compiler only the bundled parsers work.
- Parser-name discovery: `:TSInstall <Tab>` completes all available parser
  names (the filter is a substring match, not prefix); Lua API
  `require("nvim-treesitter").get_available()` / `.get_installed()` (the
  latter only sees plugin-installed parsers, never bundled ones);
  `vim.api.nvim_get_runtime_file("parser/*", true)` lists every parser on
  the runtimepath; [SUPPORTED_LANGUAGES.md](https://github.com/nvim-treesitter/nvim-treesitter/blob/main/SUPPORTED_LANGUAGES.md)
  is the canonical list (tier + query coverage);
  `:checkhealth nvim-treesitter`.
- `jsonc` files: no jsonc parser exists; the plugin maps the `jsonc`
  filetype to the `json` parser, so installing `json` covers `.jsonc`.
- Custom query overrides go in `after/queries/` (see Conventions), not in
  the plugin spec.

### Python: docstring folding

- Module-, function-, and class-level docstrings are wrapped in manual folds
  when a python buffer opens, so the code reads without documentation noise;
  `za` / `zo` / `zc` behave as usual.
- Native reimplementation of
  [pydochide.nvim](https://github.com/camAtGitHub/pydochide.nvim) (itself a
  Lua rewrite of yhat/vim-docstring) — no plugin dependency, and two of its
  rough edges are fixed here: the parser lookup is pcall-guarded (upstream
  lets `get_parser` error when the python parser is missing) and module
  docstrings are folded too (the rewrite dropped them; the original
  vim-docstring had them).
- Files: `lua/config/pydochide.lua` holds the logic and defines `:PyDocHide`
  (required from `init.lua` at startup, so the command always exists);
  `after/ftplugin/python.lua` — the first file under `after/` — triggers the
  fold when python buffers open (nvim sources ftplugins natively; verified it
  loads `.lua` ftplugins on 0.13); `<leader>pd` in `keymaps.lua` toggles
  show/hide on demand. Outside python buffers the command and keymap warn
  instead of folding.
- Detection is one declarative treesitter query instead of a recursive tree
  walk: the `.` anchors make *first child* mandatory, so only a string that
  is the first statement of the module or of a `function_definition` /
  `class_definition` body counts — a trailing string literal is not folded
  (both behaviors verified on 0.13). `async def` produces the same
  `function_definition` node, so async functions need no extra pattern.
- Single-line docstrings stay unfolded: a one-line fold only swaps the text
  for a fold marker (upstream skips them too).
- Folds are manual and window-local (`zE` clears the current window, then
  `:fold` per docstring) and do not track edits. `:PyDocHide` always
  rebuilds them (hide). `<leader>pd` toggles: when any docstring fold is
  closed it clears the window's folds (show), otherwise it re-folds (hide).
  The state is read from the actual folds rather than a remembered flag, so
  manual `zo` / `zc` or window splits cannot desync it, and a buffer without
  multi-line docstrings is a no-op. Each fold run clears first, making
  re-runs idempotent.
- `foldmethod` is set to `manual` for the python window. Trade-off: this
  would override a future treesitter `foldexpr` setup for python; revisit if
  that is ever wanted.
- Requires the python treesitter parser (`:TSInstall python`); without it the
  fold notifies and does nothing rather than erroring.

### Python: hover and pydoc

- `K` shows the LSP hover popup in python buffers, exactly as in lua
  buffers: nvim 0.13 installs a buffer-local `K → vim.lsp.buf.hover()`
  mapping when a hover-capable client attaches (`lsp._set_defaults`), but
  only when `keywordprg` is empty or "default".
- nvim's python ftplugin sets `keywordprg = python3 -m pydoc` (else
  `python`), which would make `K` run pydoc in a terminal window — and it
  also blocks the automatic mapping on Windows: the "is it default?" check
  compares the setting script's runtimepath name (forward slashes) against
  `expand('$VIMRUNTIME')` (backslashes on Windows), so a ftplugin-set
  `keywordprg` never counts as default (verified on 0.13). The same
  mismatch would block it for any ftplugin that sets `keywordprg` (go,
  perl, ruby, sh, ...); python is the only one in this stack.
- Fix: `after/ftplugin/python.lua` resets `vim.bo.keywordprg = ""`, so the
  first check passes and basedpyright's attach installs the native mapping.
  The ftplugin phase runs before LSP attach (verified), so the reset lands
  in time; `keywordprg` is buffer-local, so other filetypes are untouched.
  Until basedpyright attaches (its node startup takes a few seconds), `K`
  is a silent no-op — same as lua before emmylua_ls attaches.
- `:Pydoc [name]` keeps pydoc available after the reset: runs
  `python3 -m pydoc` (or `python`, mirroring nvim's ftplugin executable
  choice) for the word under the cursor or the given name, in a terminal
  window. Defined in the same ftplugin (guarded against re-runs), so it
  exists in python buffers.

### LSP: hover entity decoding

- basedpyright sends markdown docstrings with `&nbsp;` entities for
  indentation (verified on 0.13), and nothing in nvim's render pipeline
  decodes HTML entities — the hover float shows `&nbsp;` literally where
  spaces were intended. emmylua_ls sends no entities, so lua hovers are
  unaffected.
- The hook is `vim.lsp.util.open_floating_preview`, not the registered
  `vim.lsp.handlers["textDocument/hover"]`: `vim.lsp.buf.hover()` (what
  `K` calls) aggregates client responses itself via `buf_request_all`
  with an explicit callback, and `Client:request` only falls back to the
  registered handler when none is given (verified on 0.13) — a handler
  wrapper never sees the K flow. Every float preview, hover included,
  renders through `open_floating_preview`: the single choke point. The
  wrapper decodes each line before the original runs, which also covers
  signature help and any other preview float.
- Decoded entities: the six predefined ones — `&nbsp;` → space, `&amp;`,
  `&lt;`, `&gt;`, `&quot;`, `&apos;`. Unknown entities are left as-is;
  numeric entities (`&#160;`) are not handled (no server in this stack
  sends them). `&nbsp;` becomes a plain space, not U+00A0: the float is
  read-only text and non-breaking semantics do not matter there.
- Required from `config/init.lua` at startup, so the wrapper is in place
  before any client attaches.

## Tips

### Check which LSPs are active

- Clients attached to the current buffer:
  `:lua vim.print(vim.lsp.get_clients({ bufnr = 0 }))` — prints each
  client's name, id, and root directory. Drop `bufnr` to list all running
  clients.
- `:checkhealth lsp` — overview of every enabled server: which are
  configured, which attached to the current buffer, and why any failed.
- The statusline (mini.statusline default content) shows the active LSP
  names for the current buffer at a glance.
