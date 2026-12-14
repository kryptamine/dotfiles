-- Postal's plugin from the local checkout, its Lua in the repository's own
-- lua/. Not installed by vim.pack, so it goes on 'runtimepath' directly.
local dir = vim.fn.expand("~/Work/postal")

if vim.fn.isdirectory(dir .. "/lua/postal") == 1 then
	vim.opt.runtimepath:append(dir)
	require("postal").setup()
end
