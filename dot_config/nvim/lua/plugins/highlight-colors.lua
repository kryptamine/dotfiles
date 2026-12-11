local filetypes = {
	"css",
	"scss",
	"sass",
	"less",
	"html",
	"javascriptreact",
	"typescriptreact",
	"lua",
}

-- It rescans the buffer on every TextChanged, so exclude_buffer keeps it to
-- buffers where colors actually appear ("bigfile" never matches, which keeps
-- minified files out).
vim.pack.add({ "https://github.com/brenoprata10/nvim-highlight-colors" })

require("nvim-highlight-colors").setup({
	render = "virtual",
	virtual_symbol = "●",
	exclude_buffer = function(buf)
		return not vim.tbl_contains(filetypes, vim.bo[buf].filetype)
	end,
})
