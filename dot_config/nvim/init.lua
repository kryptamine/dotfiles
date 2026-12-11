-- Byte-compile and cache Lua modules (off by default)
vim.loader.enable()

require("config.options")
require("config.keymaps")
require("config.autocmd")
require("config.terminal")
require("config.words")
require("config.pack")
