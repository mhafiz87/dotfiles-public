-- Editor options (vim.opt / vim.g only).
-- Requirements accumulate here as the spec grows.

-- Leaders
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Indentation & whitespace
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.smartindent = true

-- Appearance
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.wrap = false
vim.opt.breakindent = true
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.winborder = "rounded"
vim.opt.smoothscroll = true
vim.opt.laststatus = 3
vim.opt.showmode = false

-- File browser (netrw)
-- netrw re-applies g:netrw_bufsettings via setl on every listing
-- refresh, and its default ("noma nomod nonu nobl nowrap ro nornu")
-- turns line numbers off in the directory listing. The variable is
-- only initialized when undefined, so setting it here wins; dropping
-- "nonu nornu" keeps number/relativenumber active across navigation.
vim.g.netrw_bufsettings = "noma nomod nobl nowrap ro"

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.inccommand = "split"

-- Completion
-- completeopt: insert mode only. Cmdline completion (: / ?) is
-- wildoptions; keep wildmode at its default "full" — list/longest
-- would bypass the popup menu.
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.wildoptions = { "pum", "tagfile", "fuzzy" }

-- Editing / files
vim.opt.undofile = true
vim.opt.swapfile = false
vim.opt.clipboard = "unnamedplus"
vim.opt.confirm = true
vim.opt.autoread = true
vim.opt.hidden = true
vim.opt.mouse = "a"
vim.opt.jumpoptions = "clean,stack"

-- Splits & responsiveness
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.updatetime = 200
vim.opt.timeoutlen = 300

-- Persistent undo directory: default undodir is stdpath("state")/undo,
-- which Neovim does not create on its own.
vim.fn.mkdir(vim.fn.stdpath("state") .. "/undo", "p")
