-- [[ Plugins via the built-in `vim.pack` ]]
--    See `:help vim.pack`. Update with `:packupdate`, versions are pinned in
--    nvim-pack-lock.json next to init.lua.

-- Oil replaces the built-in directory browser (dir.lua) and netrw.
vim.g.loaded_nvim_dir_plugin = true
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_gzip = 1
vim.g.loaded_matchit = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_nvim_zip_plugin = true

-- Build steps. Registered before the first vim.pack.add() so they also run
-- when plugins are installed from the lockfile on a fresh machine.
local builds = {
	["nvim-treesitter"] = function(kind)
		if kind == "update" then
			require("nvim-treesitter").update()
		end
	end,
	["blink.cmp"] = function()
		-- After an update the old version is still in package.loaded.
		for name in pairs(package.loaded) do
			if name:match("^blink%.") then
				package.loaded[name] = nil
			end
		end
		require("blink.cmp").build():pwait()
	end,
	["fff.nvim"] = function()
		require("fff.download").download_or_build_binary()
	end,
}

vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("pack_build", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		local build = builds[name]
		if not build or kind == "delete" then
			return
		end
		-- On install the plugin isn't on 'runtimepath' yet.
		vim.cmd.packadd({ name, bang = true })
		build(kind)
	end,
})

-- The colorscheme goes first so the other plugins pick up its highlights.
require("plugins.colorscheme")

local files = vim.fn.globpath(vim.fn.stdpath("config"), "lua/plugins/*.lua", false, true)
table.sort(files)
for _, file in ipairs(files) do
	local module = vim.fn.fnamemodify(file, ":t:r")
	if module ~= "colorscheme" then
		require("plugins." .. module)
	end
end
