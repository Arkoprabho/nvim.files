local surround = {
	"echasnovski/mini.surround",
	keys = {
		{ "yd", desc = "Delete surrounding" },
		{ "yr", desc = "Replace surrounding" },
		{ "yf", desc = "Find surrounding (to the right)" },
		{ "yF", desc = "Find surrounding (to the left)" },
		{ "yh", desc = "Highlight surrounding" },
		{ "ys", desc = "Surround with" },
	},
	opts = {
		-- You can customize mappings here if you want different keys
		mappings = {
			add = "ys", -- Add surrounding
			delete = "yd", -- Delete surrounding
			find = "yf", -- Find surrounding (to the right)
			find_left = "yF", -- Find surrounding (to the left)
			highlight = "yh", -- Highlight surrounding
			replace = "yr", -- Replace surrounding
			update_n_lines = "yn", -- Update `n_lines`
		},
		highlight_duration = 500,
	},
}

return {
	surround,
}
