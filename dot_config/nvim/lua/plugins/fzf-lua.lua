vim.pack.add({ "https://github.com/ibhagwan/fzf-lua" })

-- Loaded on the first picker instead of at startup (~10ms).
local fzf
local function get()
	if fzf then
		return fzf
	end
	fzf = require("fzf-lua")
	fzf.setup({
		-- Mirrors the Snacks picker "default" layout these mappings used to
		-- open: 80% float, prompt on top, preview on the right half, and a
		-- stacked layout once the editor is narrower than 120 columns.
		winopts = {
			width = 0.8,
			height = 0.8,
			row = 0.5,
			col = 0.5,
			border = "single",
			title_pos = "center",
			-- No gray "h"/"i" chips after the title for hidden/ignored toggles
			title_flags = false,
			-- The backdrop dims with black, a no-op on the theme's black background
			backdrop = false,
			preview = {
				border = "single",
				layout = "flex",
				-- Compared against the picker width, not the editor's: 95 is
				-- 80% of 120 columns.
				flip_columns = 95,
				horizontal = "right:50%",
				vertical = "down:40%",
				title_pos = "center",
				scrollbar = false,
			},
		},
		fzf_opts = {
			["--layout"] = "reverse",
			-- Match count at the end of the prompt line with a rule under it,
			-- like the Snacks input window.
			["--info"] = "inline-right",
			["--input-border"] = "bottom",
		},
		fzf_colors = {
			true,
			["input-border"] = { "fg", "FzfLuaBorder" },
			["separator"] = { "fg", "FzfLuaBorder" },
		},
		defaults = {
			file_icons = "mini",
			-- File name ahead of its directory, so long paths never push the
			-- name out of the list window.
			formatter = "path.filename_first",
			-- Same prompt as starship and fff
			prompt = "❯ ",
		},
		keymap = {
			builtin = {
				true,
				["<C-f>"] = "preview-page-down",
				["<C-b>"] = "preview-page-up",
			},
			fzf = {
				true,
				["ctrl-d"] = "half-page-down",
				["ctrl-u"] = "half-page-up",
				["ctrl-q"] = "select-all+accept",
			},
		},
		grep = {
			hidden = true,
			prompt = "❯ ",
			-- The stock flags plus a .git exclude, which `hidden` otherwise
			-- drags into the results. fzf-lua blanks RIPGREP_CONFIG_PATH, so
			-- the palette colors from ripgrep/config are repeated here: paths
			-- niagara, line and column gray, matches yellow, nothing bold.
			rg_opts = "--column --line-number --no-heading --color=always --smart-case "
				.. "--colors=path:fg:0x9f,0xb2,0xd6 --colors=path:style:nobold "
				.. "--colors=line:fg:0x8c,0x8c,0x8c --colors=column:fg:0x8c,0x8c,0x8c "
				.. "--colors=match:fg:0xef,0xd4,0x5b --colors=match:style:nobold "
				.. "--max-columns=4096 -g '!.git' -e",
		},
		lsp = {
			jump1 = true,
			ignore_current_line = true,
		},
	})
	return fzf
end

local function map(mode, lhs, picker, desc, opts)
	vim.keymap.set(mode, lhs, function()
		get()[picker]()
	end, vim.tbl_extend("force", { desc = desc }, opts or {}))
end

map("n", "<leader>sb", "buffers", "Open Buffers")

-- LSP
map("n", "gd", "lsp_definitions", "Goto Definition")
map("n", "gD", "lsp_declarations", "Goto Declaration")
map("n", "gr", "lsp_references", "References", { nowait = true })
map("n", "gI", "lsp_implementations", "Goto Implementation")
map("n", "gy", "lsp_typedefs", "Goto T[y]pe Definition")
map("n", "<leader>ss", "lsp_document_symbols", "LSP Symbols")
map("n", "<leader>sS", "lsp_live_workspace_symbols", "LSP Workspace Symbols")
map("n", "<leader>sw", "grep_cword", "Visual selection or word")
map("x", "<leader>sw", "grep_visual", "Visual selection or word")
map("n", "<leader>sr", "resume", "Resume")

-- git
map("n", "<leader>gs", "git_status", "Git Status")
