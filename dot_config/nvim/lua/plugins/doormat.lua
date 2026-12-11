-- Opens on VimEnter
vim.pack.add({ "https://github.com/kryptamine/doormat.nvim" })

require("doormat").setup({
	items = {
		"restore",
		{
			key = "f",
			label = "find",
			action = function()
				require("fff").find_files()
			end,
		},
		{
			key = "g",
			label = "grep",
			action = function()
				require("fff").live_grep()
			end,
		},
		"quit",
	},
})
