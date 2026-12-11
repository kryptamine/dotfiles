-- Postal's plugin as `make install` put it, else the local checkout. Not a
-- git plugin, so it goes on 'runtimepath' directly instead of vim.pack.
local installed = vim.fn.expand("~/.local/share/postal/nvim")
local dir = vim.fn.isdirectory(installed) == 1 and installed or vim.fn.expand("~/Work/postal/nvim")

if vim.fn.isdirectory(dir .. "/lua/postal") == 1 then
	vim.opt.runtimepath:append(dir)
	require("postal").setup()
end
