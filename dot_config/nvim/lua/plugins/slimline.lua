vim.pack.add({ "https://github.com/sschleemilch/slimline.nvim" })

require("slimline").setup({
	-- Flat colored text on the black background, no powerline blocks: the
	-- same quiet look as the prompt and the sharp float borders
	style = "fg",
	components = {
		left = { "mode", "path", "git" },
		center = {},
		-- searchcount: with cmdheight=0 ui2 has nowhere to show [x/y]
		right = { "searchcount", "diagnostics", "filetype_lsp", "progress" },
	},
	spaces = {
		components = "  ",
		left = " ",
		right = " ",
	},
	sep = {
		hide = {
			first = true,
			last = true,
		},
		left = "",
		right = "",
	},
	configs = {
		-- The mode letter in a palette color per mode (StatusMode* groups in
		-- colorscheme.lua); progress follows it
		mode = {
			hl = {
				normal = "StatusModeNormal",
				insert = "StatusModeInsert",
				visual = "StatusModeVisual",
				replace = "StatusModeReplace",
				command = "StatusModeCommand",
				other = "StatusModeOther",
			},
		},
		path = {
			trunc_width = 40,
			-- Full dir relative to cwd (project root), untruncated
			directory = true,
			truncate = false,
		},
	},
})
