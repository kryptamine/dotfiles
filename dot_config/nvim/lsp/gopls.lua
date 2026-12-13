local library_dirs

-- A file in the module cache or GOROOT (reached by go-to-definition) has no
-- workspace of its own, so it joins the running client's.
local function in_library(fname)
	if not library_dirs then
		local out = vim.system({ "go", "env", "GOMODCACHE", "GOROOT" }, { text = true }):wait()
		library_dirs = out.code == 0 and vim.split(vim.trim(out.stdout), "\n") or {}
	end
	for _, dir in ipairs(library_dirs) do
		if vim.fs.relpath(dir, fname) then
			return true
		end
	end
	return false
end

return {
	cmd = { "gopls" },
	filetypes = { "go", "gomod", "gowork", "gotmpl" },
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local clients = vim.lsp.get_clients({ name = "gopls" })
		if #clients > 0 and in_library(fname) then
			return on_dir(clients[#clients].config.root_dir)
		end
		on_dir(vim.fs.root(fname, "go.work") or vim.fs.root(fname, "go.mod") or vim.fs.root(fname, ".git"))
	end,
	settings = {
		gopls = {
			semanticTokens = true,
		},
	},
}
