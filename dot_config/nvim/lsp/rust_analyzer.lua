-- A dependency or std source (reached by go-to-definition) has no workspace
-- of its own, so it joins the running client's.
local function library_root(fname)
	local cargo_home = vim.env.CARGO_HOME or vim.fs.joinpath(vim.env.HOME, ".cargo")
	local rustup_home = vim.env.RUSTUP_HOME or vim.fs.joinpath(vim.env.HOME, ".rustup")
	local dirs = {
		vim.fs.joinpath(rustup_home, "toolchains"),
		vim.fs.joinpath(cargo_home, "registry/src"),
		vim.fs.joinpath(cargo_home, "git/checkouts"),
	}
	for _, dir in ipairs(dirs) do
		if vim.fs.relpath(dir, fname) then
			local clients = vim.lsp.get_clients({ name = "rust_analyzer" })
			return #clients > 0 and clients[#clients].config.root_dir or nil
		end
	end
end

local workspace_roots = {} ---@type table<string, string>

return {
	cmd = { "rust-analyzer" },
	filetypes = { "rust" },
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local reused = library_root(fname)
		if reused then
			return on_dir(reused)
		end

		local crate_dir = vim.fs.root(fname, { "Cargo.toml" })
		if not crate_dir then
			return on_dir(vim.fs.root(fname, { "rust-project.json", ".git" }))
		end
		if workspace_roots[crate_dir] then
			return on_dir(workspace_roots[crate_dir])
		end

		-- A crate inside a workspace is served from the workspace root.
		local cmd = {
			"cargo",
			"metadata",
			"--no-deps",
			"--format-version",
			"1",
			"--manifest-path",
			vim.fs.joinpath(crate_dir, "Cargo.toml"),
		}
		vim.system(cmd, { text = true }, function(out)
			local root = crate_dir
			if out.code == 0 then
				local ok, metadata = pcall(vim.json.decode, out.stdout)
				if ok and metadata.workspace_root then
					root = vim.fs.normalize(metadata.workspace_root)
				end
			end
			workspace_roots[crate_dir] = root
			on_dir(root)
		end)
	end,
	before_init = function(init_params, config)
		-- rust-analyzer takes its settings as initializationOptions.
		if config.settings and config.settings["rust-analyzer"] then
			init_params.initializationOptions = config.settings["rust-analyzer"]
		end
	end,
	on_attach = function(client, bufnr)
		vim.api.nvim_buf_create_user_command(bufnr, "LspCargoReload", function()
			client:request("rust-analyzer/reloadWorkspace", nil, function(err)
				if err then
					error(tostring(err))
				end
				vim.notify("Cargo workspace reloaded")
			end, bufnr)
		end, { desc = "Reload current cargo workspace" })
	end,
}
