local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }

return {
	-- TypeScript 7's own server. A project's tsgo wins over the global tsc.
	cmd = function(dispatchers, config)
		local cmd = "tsc"
		if config.root_dir then
			local local_tsgo = vim.fs.joinpath(config.root_dir, "node_modules/.bin/tsgo")
			if vim.fn.executable(local_tsgo) == 1 then
				cmd = local_tsgo
			end
		end
		return vim.lsp.rpc.start({ cmd, "--lsp", "--stdio" }, dispatchers)
	end,
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
	root_dir = function(bufnr, on_dir)
		-- The lockfile marks the root, so a monorepo gets one server.
		local root = vim.fs.root(bufnr, { lockfiles, ".git" })
		-- Leave the buffer alone when a deno project is nested deeper.
		local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
		local deno_lock_root = vim.fs.root(bufnr, { "deno.lock" })
		if deno_lock_root and (not root or #deno_lock_root > #root) then
			return
		end
		if deno_root and (not root or #deno_root >= #root) then
			return
		end
		on_dir(root or vim.fn.getcwd())
	end,
}
