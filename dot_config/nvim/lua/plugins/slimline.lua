vim.pack.add({ "https://github.com/sschleemilch/slimline.nvim" })

-- Directory relative to cwd plus the modified/read-only icons. The built-in
-- path component can't drop the file name, which the tab title already shows.
local function directory(active)
	if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
		return ""
	end
	local slimline = require("slimline")
	local icons = slimline.config.configs.path.icons
	-- slimline creates groups only for its named components; git has the same
	-- default colors as path
	local hls = slimline.highlights.hls
	local colors = hls.components.git
	local parts = {}
	local dir = vim.fs.normalize(vim.fn.expand("%:.:h"))
	if dir ~= "." then
		table.insert(parts, "%#" .. colors.secondary.text .. "#" .. icons.folder .. dir:gsub("%%", "%%%%"))
	end
	local flags = {}
	if vim.bo.modified then
		table.insert(flags, icons.modified)
	end
	if vim.bo.readonly then
		table.insert(flags, icons.read_only)
	end
	if #flags > 0 then
		local hl = colors[active and "primary" or "secondary"].text
		table.insert(parts, "%#" .. hl .. "#" .. table.concat(flags, " "))
	end
	if #parts == 0 then
		return ""
	end
	-- Padded by a space on each side like the built-in components, so the gaps
	-- between components come out equal
	return " " .. table.concat(parts, " ") .. " %#" .. (active and hls.base or hls.base_inactive) .. "#"
end

-- Attached LSP servers. The built-in filetype_lsp component can't drop the
-- filetype, which is obvious from the code itself.
local function lsp(active)
	-- Function components have no trunc_width; same limit as filetype_lsp
	if vim.o.columns < 95 then
		return ""
	end
	local names = {}
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
		local name = client.name:gsub("language.server", "ls"):gsub("%%", "%%%%")
		table.insert(names, name)
	end
	if #names == 0 then
		return ""
	end
	local hls = require("slimline").highlights.hls
	local text = "%#" .. hls.components.git.secondary.text .. "# " .. table.concat(names, ",")
	return text .. " %#" .. (active and hls.base or hls.base_inactive) .. "#"
end

require("slimline").setup({
	-- Flat colored text between two solid blocks in the mode color (mode and
	-- progress, see configs) that anchor the edges of the line
	style = "fg",
	-- The theme's statusline background (a shade off black) instead of
	-- Normal, so the line doesn't merge with the buffer above it
	hl = {
		base = "StatusLine",
		base_inactive = "StatusLine",
	},
	components = {
		left = { "mode", directory, "git" },
		center = {},
		-- searchcount: with cmdheight=0 ui2 has nowhere to show [x/y]
		right = { "searchcount", "diagnostics", lsp, "progress" },
	},
	spaces = {
		-- Each component pads itself by a space, so this makes a gap of three
		components = " ",
		-- The edge blocks touch the screen edges
		left = "",
		right = "",
	},
	sep = {
		hide = {
			first = true,
			last = true,
		},
		left = "",
		right = "",
	},
	configs = {
		-- The mode letter in a palette color per mode (StatusMode* groups in
		-- colorscheme.lua); progress follows it
		mode = {
			style = "bg",
			hl = {
				normal = "StatusModeNormal",
				insert = "StatusModeInsert",
				visual = "StatusModeVisual",
				replace = "StatusModeReplace",
				command = "StatusModeCommand",
				other = "StatusModeOther",
			},
		},
		progress = {
			style = "bg",
		},
	},
})
