vim.pack.add({
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/stevearc/oil.nvim",
})

require("mini.icons").setup()

local oil = require("oil")
oil.setup({
	default_file_explorer = true,
	skip_confirm_for_simple_edits = true,
	columns = { "icon" },
	keymaps = {
		["<Esc><Esc>"] = "actions.close",
		["q"] = "actions.close",
		["<C-v>"] = "actions.select_vsplit",
		["<C-s>"] = false,
	},
	view_options = {
		show_hidden = true,
		natural_order = true,
		is_always_hidden = function(name, _)
			return name == ".." or name == ".git" or name == ".DS_Store"
		end,
	},
	float = {
		-- Same size as the fff picker: list-only floats are 50%x60%, pickers
		-- with a preview (fzf-lua) 80%x80%
		padding = 2,
		max_width = 0.5,
		max_height = 0.6,
		border = "single",
		win_options = {
			wrap = true,
			winblend = 0,
			-- A directory listing needs no line numbers
			number = false,
			relativenumber = false,
		},
		-- Centered title, like the fzf-lua pickers
		-- The window opens untitled and oil sets the path title right after;
		-- a placeholder title is needed for nvim to accept title_pos, which
		-- then survives oil's update
		override = function(conf)
			conf.title = conf.title or " "
			conf.title_pos = "center"
			return conf
		end,
	},
	confirmation = {
		border = "single",
	},
	lsp_file_methods = {
		-- Time to wait for LSP file operations to complete before skipping
		timeout_ms = 5000,
		-- Set to true to autosave buffers that are updated with LSP willRenameFiles
		-- Set to "unmodified" to only save unmodified buffers
		autosave_changes = true,
	},
})

-- Open parent directory in current window
vim.keymap.set("n", "-", require("oil").toggle_float, { desc = "Open oil" })
