vim.g.zero_start = vim.uv.hrtime()

local use = require("lib.use")
require("lib.prelude")
require("packs")

use("themes")
require("theme")

require("globals")
require("options")
require("keybinds")
require("diagnostics")
require("tabline")

use("autocmds/ui")
use("autocmds/formatting")
use("autocmds/treesitter")

use("plugins/ui")
use("plugins/coding")
use("plugins/editor")
use("plugins/lsp")
use("plugins/util")
