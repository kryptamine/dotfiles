-- `:TSUpdate` on plugin update runs from the build hook in config/pack.lua.
vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

local parsers = {
	"bash",
	"c",
	"html",
	"lua",
	"luadoc",
	"markdown",
	"markdown_inline",
	"query",
	"vim",
	"vimdoc",
	"json",
	"javascript",
	"typescript",
	"tsx",
	"python",
	"rust",
	"go",
	"toml",
	"yaml",
	"css",
	"scss",
	"groovy",
	"terraform",
	"fish",
}

local ts = require("nvim-treesitter")
local installed = ts.get_installed("parsers")
-- Queries are symlinks into the plugin dir, which dangle once it moves (as
-- after leaving lazy.nvim): the parser is still there but nothing highlights.
-- Such a language is reinstalled, its dead link removed first.
local queries_dir = require("nvim-treesitter.config").get_install_dir("queries")
local to_install, broken = {}, false
for _, lang in ipairs(parsers) do
	local queries = vim.fs.joinpath(queries_dir, lang)
	if not vim.tbl_contains(installed, lang) then
		table.insert(to_install, lang)
	elseif vim.fn.isdirectory(queries) == 0 then
		os.remove(queries)
		table.insert(to_install, lang)
		broken = true
	end
end
if #to_install > 0 then
	ts.install(to_install, { force = broken })
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
	callback = function(args)
		local buf, filetype = args.buf, args.match

		local language = vim.treesitter.language.get_lang(filetype)
		if not language then
			return
		end

		-- check if parser exists and load it
		if not vim.treesitter.language.add(language) then
			return
		end
		-- enables syntax highlighting and other treesitter features
		vim.treesitter.start(buf, language)

		-- enables treesitter based indentation
		vim.bo[buf].indentexpr = function()
			return require("nvim-treesitter").indentexpr()
		end
	end,
})
