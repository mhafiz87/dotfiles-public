-- Wire the remaining config modules. Options are loaded by init.lua before
-- lazy.nvim evaluates plugin specs.
require("config.keymaps")
require("config.autocmds")
require("config.diagnostics")
require("config.pydochide")
require("config.lsp-hover")
