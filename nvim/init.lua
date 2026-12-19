vim.g.zero_start = vim.uv.hrtime()
local use = require("lib.use")

require("packs")
require("theme")
require("globals")
require("options")
require("keybinds")
require("diagnostics")
require("tabline")

use("autocmds")
use("plugins")
