vim.pack.add({ "https://github.com/kryptamine/gruber-darker-renaissance" })

local opts = {
	bold = false,
	undercurl = true,
	underline = true,
	invert = {
		signs = false,
		tabline = false,
		visual = false,
	},
	italic = {
		strings = false,
		comments = false,
		operators = false,
		folds = true,
	},
	on_highlights = function(hl, c)
		hl["@punctuation.delimiter.jsdoc"] = { fg = c.green }
		-- Float titles as yellow text on the border, like oil's, instead of
		-- black-on-yellow blocks
		hl.FzfLuaTitle = { fg = c.yellow, bg = c.bg }
		hl.FzfLuaPreviewTitle = { fg = c.yellow, bg = c.bg }
		-- The query in live pickers (grep) is pink by default; plain text as in
		-- the other pickers and shell fzf
		hl.FzfLuaLivePrompt = { fg = c.fg }
		hl.FzfLuaFzfQuery = { fg = c.fg }
		-- Statusline mode colors (config/statusline.lua): yellow like the
		-- prompt's ❯, insert green, visual wisteria, replace red, command niagara
		hl.StatusModeNormal = { fg = c.bg_statusline, bg = c.yellow }
		hl.StatusModeInsert = { fg = c.bg_statusline, bg = c.green }
		hl.StatusModeVisual = { fg = c.bg_statusline, bg = c.wisteria }
		hl.StatusModeReplace = { fg = c.bg_statusline, bg = c.red }
		hl.StatusModeCommand = { fg = c.bg_statusline, bg = c.niagara }
		hl.StatusModeOther = { fg = c.bg_statusline, bg = c.brown }
		-- The file's directory in the statusline, niagara as in eza and starship
		hl.StatusDirectory = { fg = c.niagara }
		hl.StatusText = { fg = c.fg }
	end,
}

require("gruber-darker-renaissance").setup(opts)
vim.cmd.colorscheme("gruber-darker-renaissance")

-- Reload the theme from disk while developing it
vim.api.nvim_create_user_command("ThemeReload", function()
	for name in pairs(package.loaded) do
		if name:match("^gruber%-darker%-renaissance") then
			package.loaded[name] = nil
		end
	end
	require("gruber-darker-renaissance").setup(opts)
	vim.cmd.colorscheme("gruber-darker-renaissance")
end, { desc = "Reload gruber-darker-renaissance colorscheme" })
