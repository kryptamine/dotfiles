-- v2 (unreleased, main). The fuzzy matcher is built with cargo by the build
-- hook in config/pack.lua: v2 has no prebuilt binaries for main.
vim.pack.add({
	"https://github.com/saghen/blink.lib",
	{ src = "https://github.com/saghen/blink.cmp", version = "main" },
})

require("blink.cmp").setup({
	keymap = {
		["<CR>"] = { "select_and_accept", "fallback" },
		["<C-p>"] = { "select_prev", "fallback" },
		["<C-n>"] = { "select_next", "fallback" },
		["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
		["<C-e>"] = { "hide" },
	},
	cmdline = {
		keymap = {
			preset = "cmdline",
			-- fallback keeps <C-j> as Enter and <C-k> as digraph when the menu is closed
			["<C-j>"] = { "select_next", "fallback" },
			["<C-k>"] = { "select_prev", "fallback" },
			-- the cmdline menu only opens on <Tab>, so j/k navigate after <Tab>
			-- and are typed as usual otherwise
			["j"] = {
				function(cmp)
					return cmp.is_menu_visible() and cmp.select_next()
				end,
				"fallback",
			},
			["k"] = {
				function(cmp)
					return cmp.is_menu_visible() and cmp.select_prev()
				end,
				"fallback",
			},
		},
	},
	completion = {
		accept = {
			auto_brackets = {
				enabled = false,
			},
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 300,
		},
		menu = {
			border = "single",
			scrolloff = 1,
			scrollbar = false,
			draw = {
				columns = {
					{ "kind_icon" },
					{ "label", "label_description" },
					{ "kind" },
				},
				-- Icons and colors from mini.icons, as in oil and fzf-lua
				components = {
					kind_icon = {
						text = function(ctx)
							return (require("mini.icons").get("lsp", ctx.kind))
						end,
						highlight = function(ctx)
							local _, hl = require("mini.icons").get("lsp", ctx.kind)
							return hl
						end,
					},
					kind = {
						highlight = function(ctx)
							local _, hl = require("mini.icons").get("lsp", ctx.kind)
							return hl
						end,
					},
				},
			},
		},
	},
	signature = {
		enabled = true,
	},
})
