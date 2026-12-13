-- [[ LSP via the built-in client ]]
--    A server is lsp/<name>.lua next to init.lua: adding the file enables it.
--    The binaries come from ~/.Brewfile, the node-based ones from
--    lsp-servers/package.json in the data dir. See `:help lsp-config`, `:lsp`.

-- Only nvim has it on PATH: the directory also holds the bins of every
-- dependency. conform finds prettierd here too.
local node_bin = vim.fs.joinpath(vim.fn.stdpath("data"), "lsp-servers/node_modules/.bin")
vim.env.PATH = node_bin .. ":" .. vim.env.PATH

local servers = {}
for _, file in ipairs(vim.fn.globpath(vim.fn.stdpath("config"), "lsp/*.lua", false, true)) do
	servers[#servers + 1] = vim.fn.fnamemodify(file, ":t:r")
end
vim.lsp.enable(servers)

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buf = event.buf, desc = "LSP: " .. desc })
		end

		map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
		map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
		map("<leader>b", function()
			vim.lsp.buf.hover({ silent = true })
		end, "Display variable type")
	end,
})
