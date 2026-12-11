vim.pack.add({ "https://github.com/supermaven-inc/supermaven-nvim" })

require("supermaven-nvim").setup({
	ignore_filetypes = { "oil", "fff_input" },
	keymaps = {
		accept_suggestion = "<c-a>",
	},
	log_level = "off",
})
