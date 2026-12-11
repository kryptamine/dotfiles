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

-- The plugin draws the colors, also in css where cssls would add its own
-- documentColor highlights on top (on by default since 0.12).
vim.lsp.document_color.enable(false)

require("nvim-highlight-colors").setup({
	render = "virtual",
	virtual_symbol = "●",
	exclude_buffer = function(buf)
		return not vim.tbl_contains(filetypes, vim.bo[buf].filetype)
	end,
})
