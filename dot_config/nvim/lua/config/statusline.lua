-- The statusline, without a plugin. laststatus=3 shows a single line for the
-- whole screen, so there is no inactive state. StatusMode*, StatusText and
-- StatusDirectory are defined in plugins/colorscheme.lua, the look of the
-- diagnostics in vim.diagnostic.config (options.lua).
local M = {}

-- mode() -> letter and highlight; \22 is CTRL-V, \19 is CTRL-S
local modes = {
	n = { "N", "Normal" },
	v = { "V", "Visual" },
	V = { "V-L", "Visual" },
	["\22"] = { "V-B", "Visual" },
	s = { "S", "Visual" },
	S = { "S-L", "Visual" },
	["\19"] = { "S-B", "Visual" },
	i = { "I", "Insert" },
	R = { "R", "Replace" },
	c = { "C", "Command" },
	r = { "P", "Command" },
	["!"] = { "S", "Command" },
	t = { "T", "Command" },
}

local function hl(group, text)
	return "%#" .. group .. "#" .. text
end

-- Text from outside (paths, branches), where % must not start an item
local function escape(text)
	return (text:gsub("%%", "%%%%"))
end

-- Directory relative to cwd plus the modified/read-only icons. No file name,
-- the tab title already shows it.
local function directory()
	if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
		return ""
	end
	local parts = {}
	local dir = vim.fs.normalize(vim.fn.expand("%:.:h"))
	if dir ~= "." then
		table.insert(parts, hl("StatusDirectory", " " .. escape(dir)))
	end
	if vim.bo.modified then
		table.insert(parts, hl("StatusText", ""))
	end
	if vim.bo.readonly then
		table.insert(parts, hl("StatusText", ""))
	end
	return table.concat(parts, " ")
end

local function git()
	local head = vim.b.gitsigns_head or ""
	if head == "" then
		return ""
	end
	local changes = vim.b.gitsigns_status or ""
	return hl("StatusText", " " .. escape(head)) .. (changes ~= "" and hl("Comment", " " .. changes) or "")
end

-- With cmdheight=0 ui2 has nowhere to show [x/y]
local function search()
	if vim.v.hlsearch == 0 then
		return ""
	end
	local ok, count = pcall(vim.fn.searchcount, { maxcount = 0 })
	if not ok or (count.total or 0) == 0 then
		return ""
	end
	-- incomplete: the search timed out in a huge file
	return hl("Special", " " .. (count.incomplete == 1 and "?/?" or count.current .. "/" .. count.total))
end

local function lsp()
	local names = {}
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
		table.insert(names, escape((client.name:gsub("language.server", "ls"))))
	end
	return #names > 0 and hl("Comment", table.concat(names, ",")) or ""
end

-- Hides a section on a screen narrower than min_width
local function from(min_width, section)
	return vim.o.columns >= min_width and section() or ""
end

-- Three spaces between the sections that have something to show
local function join(sections)
	return table.concat(
		vim.tbl_filter(function(section)
			return section ~= ""
		end, sections),
		"   "
	)
end

function M.render()
	local mode = modes[vim.fn.mode()] or { "U", "Other" }
	-- Solid blocks in the mode color anchor both edges
	local block = "StatusMode" .. mode[2]
	return hl(block, " " .. mode[1] .. " ")
		.. hl("StatusLine", "  ")
		.. join({ directory(), from(120, git) })
		.. hl("StatusLine", "%=%<")
		.. join({ search(), from(75, vim.diagnostic.status), from(95, lsp) })
		.. hl("StatusLine", "  ")
		.. hl(block, "   %P / %L ")
end

vim.o.statusline = "%!v:lua.require'config.statusline'.render()"
-- The quickfix ftplugin would set its own
vim.g.qf_disable_statusline = 1

-- Events that change the content without a redraw of their own. Scheduled
-- because LspDetach fires while the client is still attached.
local group = vim.api.nvim_create_augroup("statusline", { clear = true })
local redraw = vim.schedule_wrap(function()
	vim.cmd.redrawstatus()
end)
vim.api.nvim_create_autocmd({ "ModeChanged", "LspAttach", "LspDetach" }, {
	group = group,
	callback = redraw,
})
vim.api.nvim_create_autocmd("User", { group = group, pattern = "GitSignsUpdate", callback = redraw })

return M
