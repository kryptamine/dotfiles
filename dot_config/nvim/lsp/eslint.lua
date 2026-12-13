local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }

local config_files = {
	".eslintrc",
	".eslintrc.js",
	".eslintrc.cjs",
	".eslintrc.yaml",
	".eslintrc.yml",
	".eslintrc.json",
	"eslint.config.js",
	"eslint.config.mjs",
	"eslint.config.cjs",
	"eslint.config.ts",
	"eslint.config.mts",
	"eslint.config.cts",
}

return {
	cmd = { "vscode-eslint-language-server", "--stdio" },
	filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte", "astro" },
	workspace_required = true,
	root_dir = function(bufnr, on_dir)
		if vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" }) then
			return
		end
		local root = vim.fs.root(bufnr, { lockfiles, ".git" }) or vim.fn.getcwd()
		-- Only start in projects that have an ESLint config.
		local has_config = vim.fs.find(config_files, {
			path = vim.api.nvim_buf_get_name(bufnr),
			type = "file",
			limit = 1,
			upward = true,
			stop = vim.fs.dirname(root),
		})[1]
		if has_config then
			on_dir(root)
		end
	end,
	-- https://github.com/Microsoft/vscode-eslint#settings-options
	-- The server reads these without defaults of its own.
	settings = {
		validate = "on",
		useESLintClass = false,
		experimental = {},
		codeActionOnSave = { enable = false, mode = "all" },
		format = true,
		quiet = false,
		onIgnoredFiles = "off",
		rulesCustomizations = {},
		run = "onType",
		problems = { shortenToSingleLine = false },
		nodePath = "",
		workingDirectory = { mode = "auto" },
		codeAction = {
			disableRuleComment = { enable = true, location = "separateLine" },
			showDocumentation = { enable = true },
		},
	},
	before_init = function(_, config)
		-- A VSCode concept: how far up the server looks for the ESLint config.
		if config.root_dir then
			config.settings.workspaceFolder = {
				uri = vim.uri_from_fname(config.root_dir),
				name = vim.fs.basename(config.root_dir),
			}
		end
	end,
	on_attach = function(client, bufnr)
		vim.api.nvim_buf_create_user_command(bufnr, "LspEslintFixAll", function()
			client:request_sync("workspace/executeCommand", {
				command = "eslint.applyAllFixes",
				arguments = {
					{ uri = vim.uri_from_bufnr(bufnr), version = vim.lsp.util.buf_versions[bufnr] },
				},
			}, nil, bufnr)
		end, { desc = "Fix all ESLint problems" })
	end,
	handlers = {
		["eslint/openDoc"] = function(_, result)
			if result then
				vim.ui.open(result.url)
			end
			return {}
		end,
		["eslint/confirmESLintExecution"] = function(_, result)
			if result then
				return 4 -- approved
			end
		end,
		["eslint/probeFailed"] = function()
			vim.notify("ESLint probe failed.", vim.log.levels.WARN)
			return {}
		end,
		["eslint/noLibrary"] = function()
			vim.notify("Unable to find ESLint library.", vim.log.levels.WARN)
			return {}
		end,
	},
}
