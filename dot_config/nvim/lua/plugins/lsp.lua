local servers = {
	lua_ls = {
		settings = {
			Lua = {
				completion = {
					callSnippet = "Replace",
				},
			},
		},
	},
	clangd = {
		cmd = { "clangd", "--background-index" },
	},
	tsc = {
		cmd = function(dispatchers, config)
			local cmd = "tsc"
			local root_dir = (config or {}).root_dir
			if root_dir then
				local local_tsgo = vim.fs.joinpath(root_dir, "node_modules/.bin/tsgo")
				if vim.fn.executable(local_tsgo) == 1 then
					cmd = local_tsgo
				end
			end
			return vim.lsp.rpc.start({ cmd, "--lsp", "--stdio" }, dispatchers)
		end,
	},
	html = {},
	cssls = {},
	cssmodules_ls = {},
	eslint = {},
	gopls = {},
	ruff = {},
	intelephense = {},
	terraformls = {},
	tflint = {},
	rust_analyzer = {},
	stylua = {},
}

-- Non-LSP tools mason installs alongside the servers.
local tools = { "prettierd" }

vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	-- Translates the lspconfig names in ensure_installed to mason packages.
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end

		map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
		map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
		map("<leader>b", function()
			vim.lsp.buf.hover({ silent = true })
		end, "Display variable type")
	end,
})

for server_name, config in pairs(servers) do
	vim.lsp.config(server_name, config)
end
vim.lsp.enable(vim.tbl_keys(servers))

-- Servers run from mason's bin dir, which options.lua puts on PATH; mason only
-- installs or updates them, via :MasonToolsInstall.
require("mason").setup()
require("mason-lspconfig").setup({ automatic_enable = false })
require("mason-tool-installer").setup({
	ensure_installed = vim.list_extend(vim.tbl_keys(servers), tools),
	run_on_start = false,
})
