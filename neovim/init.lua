-- Minimal entry point. All logic lives in lua/config/*.
-- Options (including leaders) load first: plugin specs are evaluated during
-- lazy.setup and may reference them.
require("config.options")
require("config.lazy")
require("config")
