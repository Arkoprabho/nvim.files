local icons = require("globals.icons")
local nvim_devicons = {
	"nvim-tree/nvim-web-devicons",
	config = function()
		require("nvim-web-devicons").setup({})
		-- Override YAML icon (U+E8EB doesn't exist in Nerd Fonts v3)
		-- Use md-code_braces (U+F0169) instead
		require("nvim-web-devicons").set_icon({
			yaml = { icon = "󰅩", color = "#D70000", cterm_color = "160", name = "Yaml" },
			yml = { icon = "󰅩", color = "#D70000", cterm_color = "160", name = "Yml" },
		})
	end,
}

local kanagawa = {
	"rebelot/kanagawa.nvim",
	-- load eagerly with high priority so the colorscheme applies before the UI draws
	lazy = false,
	priority = 1000,
	config = function()
		require("kanagawa").setup({
			compile = false,
			undercurl = true,
			commentStyle = { italic = true },
			functionStyle = {},
			keywordStyle = { italic = true },
			statementStyle = { bold = true },
			typeStyle = {},
			transparent = false,
			dimInactive = false,
			terminalColors = true,
			colors = {
				palette = {},
				theme = { wave = {}, lotus = {}, dragon = {}, all = {} },
			},
			overrides = function(colors)
				local ui = colors.theme.ui
				return {
					Normal = { bg = "NONE" },
					-- keep floating windows opaque
					NormalFloat = { bg = ui.float.bg },
					FloatBorder = { fg = ui.float.fg_border, bg = ui.float.bg_border },
					FloatTitle = { fg = ui.special, bg = ui.float.bg_border, bold = true },
				}
			end,
			theme = "dragon",
			background = {
				dark = "dragon",
				light = "lotus",
			},
		})
		vim.cmd.colorscheme("kanagawa")
	end,
}

local bufferline = {
	"akinsho/bufferline.nvim",
	dependencies = "nvim-tree/nvim-web-devicons",
	event = "VeryLazy",
	keys = {
		-- bufferline runs in tabs mode, so these all act on tab pages
		{ "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", desc = "Toggle Pin" },
		{ "<leader>bP", "<Cmd>BufferLineGroupClose ungrouped<CR>", desc = "Close Non-Pinned Tabs" },
		{ "<leader>br", "<Cmd>BufferLineCloseRight<CR>", desc = "Close Tabs to the Right" },
		{ "<leader>bl", "<Cmd>BufferLineCloseLeft<CR>", desc = "Close Tabs to the Left" },
		{ "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Tab" },
		{ "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Tab" },
		{ "[b", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Tab" },
		{ "]b", "<cmd>BufferLineCycleNext<cr>", desc = "Next Tab" },
		{ "[B", "<cmd>BufferLineMovePrev<cr>", desc = "Move Tab Left" },
		{ "]B", "<cmd>BufferLineMoveNext<cr>", desc = "Move Tab Right" },
		{ "<leader>1", "<CMD>BufferLineGoToBuffer 1<CR>", desc = "Go to Tab 1" },
		{ "<leader>2", "<CMD>BufferLineGoToBuffer 2<CR>", desc = "Go to Tab 2" },
		{ "<leader>3", "<CMD>BufferLineGoToBuffer 3<CR>", desc = "Go to Tab 3" },
		{ "<leader>4", "<CMD>BufferLineGoToBuffer 4<CR>", desc = "Go to Tab 4" },
		{ "<leader>5", "<CMD>BufferLineGoToBuffer 5<CR>", desc = "Go to Tab 5" },
		{ "<leader>6", "<CMD>BufferLineGoToBuffer 6<CR>", desc = "Go to Tab 6" },
		{ "<leader>7", "<CMD>BufferLineGoToBuffer 7<CR>", desc = "Go to Tab 7" },
		{ "<leader>8", "<CMD>BufferLineGoToBuffer 8<CR>", desc = "Go to Tab 8" },
		{ "<leader>C", "<CMD>tabclose<CR>", desc = "Close Tab" },
	},
	opts = {
		options = {
			mode = "tabs",
			buffer_close_icon = icons.ui.Close,
			diagnostics = "nvim_lsp",
			modified_icon = icons.ui.Circle .. " ",
			-- slope separators need a solid tab bg to render; use thin ones on a transparent bar
			separator_style = "thick",
		},
	},
	config = function(_, opts)
		require("bufferline").setup(opts)
		-- make every BufferLine* highlight transparent, keeping its fg
		local function transparent()
			for name in pairs(vim.api.nvim_get_hl(0, {})) do
				if name:find("^BufferLine") then
					local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
					hl.bg = "NONE"
					vim.api.nvim_set_hl(0, name, hl)
				end
			end
		end
		transparent()
		vim.api.nvim_create_autocmd("ColorScheme", { callback = transparent })
	end,
}

local windows = {
	"anuvyklack/windows.nvim",
	dependencies = {
		{
			"anuvyklack/animation.nvim",
		},
		{
			"anuvyklack/middleclass",
		},
	},
	keys = {
		{ "<C-w>z", "<Cmd>WindowsMaximize<CR>", desc = "Expand the current split" },
	},
	config = function()
		vim.o.winwidth = 10
		vim.o.winminwidth = 10
		vim.o.equalalways = false
		require("windows").setup()
	end,
}

local snacks = {
	"folke/snacks.nvim",
	priority = 1000,
	lazy = false,
	opts = {
		bigfile = { enabled = true },
		-- dashboard conflicts with the mksession auto-restore in autocmds/session.lua
		dashboard = { enabled = false },
		-- mini.files is the explorer (see plugins/files/mini_files.lua)
		explorer = { enabled = false },
		indent = { enabled = false },
		input = { enabled = true },
		picker = { enabled = true },
		notifier = { enabled = true },
		quickfile = { enabled = true },
		scope = { enabled = true },
		scroll = { enabled = false },
		statuscolumn = { enabled = true },
		words = { enabled = true },
	},
	keys = {
		{
			"<leader>n",
			function()
				Snacks.picker.notifications()
			end,
			desc = "Notification History",
		},
	},
}
return {
	snacks,
	nvim_devicons,
	kanagawa,
	bufferline,
	windows,
}
