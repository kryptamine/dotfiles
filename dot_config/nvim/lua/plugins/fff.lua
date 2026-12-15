-- The binary is downloaded by the build hook in config/pack.lua.
vim.pack.add({ "https://github.com/dmtrKovalenko/fff.nvim" })

require("fff").setup({
	title = "Find Files",
	prompt = "❯ ",
	-- List-only float size, shared with oil (see oil.lua)
	layout = {
		width = 0.5,
		height = 0.6,
	},
	preview = {
		enabled = false,
	},
	-- Same roles as the fzf-lua pickers: yellow title and matches, and their
	-- current row
	hl = {
		title = "FloatTitle",
		matched = "PmenuMatch",
		grep_match = "PmenuMatch",
		cursor = "FzfLuaCursorLine",
	},
})

vim.keymap.set("n", "<leader><space>", function()
	require("fff").find_files()
end, { desc = "Open file picker" })
vim.keymap.set("n", "<leader>sg", function()
	require("fff").live_grep()
end, { desc = "LiFFFe grep" })
