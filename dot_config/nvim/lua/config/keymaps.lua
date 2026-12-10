local keymap = vim.keymap

-- <C-l> (CTRL-L-default) also clears multicursors
keymap.set("n", "<Esc>", "<C-l><cmd>redrawstatus<CR>", { remap = true })

-- [d/]d are built-in; diagnostic.config jump.on_jump opens the float
keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })

-- Use <leader><hl> to switch between windows (vertical navigation uses default <C-w>j/k)
keymap.set("n", "<leader>h", "<C-w><C-h>", { desc = "Move focus to the left window" })
keymap.set("n", "<leader>l", "<C-w><C-l>", { desc = "Move focus to the right window" })

-- Select all
keymap.set("n", "<C-a>", "gg<S-v>G")

-- Better H,J,K,L
keymap.set("n", "H", "^")
keymap.set("n", "J", "}")
keymap.set("n", "K", "{")
keymap.set("n", "L", "$")

local opts = { noremap = true, silent = true }

-- save buffer
keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Save current buffer" })

-- quit
keymap.set("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit" })

-- Better delete.
keymap.set({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })

-- Move lines up and down.
keymap.set("v", "J", ":m '>+1<CR>gv=gv", opts)
keymap.set("v", "K", ":m '<-2<CR>gv=gv", opts)

-- Record, I never use it and just always get trapped in it. q= (multicursor
-- follow mode) stays reachable.
keymap.set("n", "q", "<nop>")
keymap.set("n", "q=", "q=", { desc = "Toggle multicursor follow mode" })

-- Multicursor (:help multicursor). Built in: Q toggles a cursor, {Visual}Q puts
-- one on each line, zq{motion} at every target (zq* every match), ]C/[C jump
-- between cursors, gQ restores the last ones.
keymap.set("n", "<up>", "1Qk", { desc = "Add cursor and move up" })
keymap.set("n", "<down>", "1Qj", { desc = "Add cursor and move down" })
-- n/N skip a match
keymap.set("n", "<leader>n", "1Q*", { desc = "Add cursor and go to next match" })
keymap.set("n", "<leader>N", "1Q#", { desc = "Add cursor and go to previous match" })
keymap.set("n", "<left>", "[C", { desc = "Previous cursor" })
keymap.set("n", "<right>", "]C", { desc = "Next cursor" })

-- Paste options
keymap.set("v", "p", '"_dP', { desc = "Paste Without Overwriting" })

-- Change text without putting it into the vim register,
keymap.set("n", "c", '"_c')
keymap.set("x", "c", '"_c')

-- Open quickfixlist
keymap.set("n", "<leader>x", ":copen<CR>", opts)

-- Deleting without yanking empty line
keymap.set("n", "dd", function()
	local is_empty_line = vim.api.nvim_get_current_line():match("^%s*$")
	if is_empty_line then
		return '"_dd'
	else
		return "dd"
	end
end, { noremap = true, expr = true, desc = "Don't Yank Empty Line to Clipboard" })

-- Incremental selection
keymap.set({ "n", "x", "o" }, "<C-k>", function()
	if vim.treesitter.get_parser(nil, nil, { error = false }) then
		require("vim.treesitter._select").select_parent(vim.v.count1)
	else
		vim.lsp.buf.selection_range(vim.v.count1)
	end
end, { desc = "Select parent treesitter node or outer incremental lsp selections" })

keymap.set({ "n", "x", "o" }, "<C-j>", function()
	if vim.treesitter.get_parser(nil, nil, { error = false }) then
		require("vim.treesitter._select").select_child(vim.v.count1)
	else
		vim.lsp.buf.selection_range(-vim.v.count1)
	end
end, { desc = "Select child treesitter node or inner incremental lsp selections" })
