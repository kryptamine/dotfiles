vim.pack.add({
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
})

require("nvim-treesitter-textobjects").setup({
	select = {
		lookahead = true,
		selection_modes = {
			["@function.outer"] = "V",
			["@class.outer"] = "V",
		},
	},
})

local function select(target)
	return function()
		require("nvim-treesitter-textobjects.select").select_textobject(target, "textobjects")
	end
end

local function swap(target, previous)
	return function()
		local method = previous and "swap_previous" or "swap_next"
		require("nvim-treesitter-textobjects.swap")[method](target, "textobjects")
	end
end

local function swapn(target)
	return swap(target, false)
end

local function swapp(target)
	return swap(target, true)
end

local function move(target, previous, group)
	return function()
		local method = string.format([[goto_%s_start]], previous and "previous" or "next")
		require("nvim-treesitter-textobjects.move")[method](target, group or "textobjects")
	end
end

local function moven(target, locals)
	return move(target, false, locals)
end

local function movep(target, locals)
	return move(target, true, locals)
end

local function map(modes, lhs, rhs)
	vim.keymap.set(vim.split(modes, ""), lhs, rhs)
end

-- Select
map("ox", "af", select("@function.outer"))
map("ox", "if", select("@function.inner"))
map("ox", "ac", select("@class.outer"))
map("ox", "ic", select("@class.inner"))
map("ox", "aa", select("@parameter.outer"))
map("ox", "ia", select("@parameter.inner"))
-- Swap
map("n", "]a", swapn("@parameter.inner"))
map("n", "[a", swapp("@parameter.inner"))
-- Move
map("nxo", "]f", moven("@function.outer"))
map("nxo", "[f", movep("@function.outer"))
map("nxo", "]c", moven("@class.outer"))
map("nxo", "[c", movep("@class.outer"))
map("nxo", "]s", moven("@local.scope", "locals"))
map("nxo", "[s", movep("@local.scope", "locals"))
