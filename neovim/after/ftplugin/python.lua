-- Auto-fold docstrings when a python buffer opens. nvim sources ftplugins
-- natively (verified for .lua on 0.13), and init.lua already loaded the
-- module, so this require hits the package cache.
require("config.pydochide").fold()
