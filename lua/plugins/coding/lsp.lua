local mason = {
	"mason-org/mason.nvim",
	build = ":MasonUpdate",
	config = true,
}

local mason_lsp_config = {
	"mason-org/mason-lspconfig.nvim",
	dependencies = {
		{ "mason-org/mason.nvim" },
		{ "neovim/nvim-lspconfig" },
		{ "saghen/blink.cmp" },
	},
	config = function()
		-- Advertise blink.cmp capabilities to every LSP server
		vim.lsp.config("*", {
			capabilities = require("blink.cmp").get_lsp_capabilities(),
		})

		require("mason-lspconfig").setup({
			ensure_installed = { "lua_ls", "gopls", "yamlls", "terraformls" },
		})
	end,
}

local nvim_lspconfig = {
	"neovim/nvim-lspconfig",
	config = function()
		-- Per-server settings; servers are enabled by mason-lspconfig
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					diagnostics = {
						globals = {
							"vim",
							"Snacks",
						},
					},
				},
			},
		})

		-- nvim-lspconfig's terraformls config calls vim.lsp.codelens.enable in
		-- its on_attach, which only exists on Neovim 0.12+; guard it so attach
		-- does not error on 0.11.
		vim.lsp.config("terraformls", {
			on_attach = function(_, bufnr)
				if vim.lsp.codelens and vim.lsp.codelens.enable then
					vim.lsp.codelens.enable(true, { bufnr = bufnr })
				end
			end,
		})

		vim.lsp.config("yamlls", {
			settings = {
				yaml = {
					schemas = {
						["https://raw.githubusercontent.com/yannh/kubernetes-json-schema/refs/heads/master/v1.33.1-standalone-strict/deployment.json"] = "**deployment.yaml",
						-- Optional: map specific patterns
						["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
						["https://json.schemastore.org/github-action.json"] = "/.github/action.{yml,yaml}",
					},
				},
			},
		})
	end,
}

local blink = {
	"saghen/blink.cmp",
	-- Pin to a release so the prebuilt fuzzy-matcher binary can be downloaded
	version = "1.*",
	event = "InsertEnter",
	dependencies = {
		"L3MON4D3/LuaSnip",
		"rafamadriz/friendly-snippets",
	},
	---@module "blink.cmp"
	---@type blink.cmp.Config
	opts = {
		keymap = {
			preset = "none",
			["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
			["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
			["<CR>"] = { "accept", "fallback" },
			["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
			["<C-e>"] = { "hide", "fallback" },
			["<C-b>"] = { "scroll_documentation_up", "fallback" },
			["<C-f>"] = { "scroll_documentation_down", "fallback" },
		},
		snippets = { preset = "luasnip" },
		sources = {
			default = { "lsp", "snippets", "buffer", "path" },
		},
		completion = {
			-- Match nvim-cmp's `confirm({ select = false })`: <CR> only accepts an
			-- item the user has explicitly selected.
			list = { selection = { preselect = false, auto_insert = false } },
			documentation = { auto_show = true, auto_show_delay_ms = 200 },
			ghost_text = { enabled = true },
		},
		-- lsp_signature.nvim already provides signature help; avoid two popups
		signature = { enabled = false },
		fuzzy = { implementation = "prefer_rust_with_warning" },
	},
	opts_extend = { "sources.default" },
}
local none_ls = {
	"nvimtools/none-ls.nvim",
	dependencies = { "jay-babu/mason-null-ls.nvim", "mason-org/mason.nvim" },
	config = function()
		local null_ls = require("null-ls")
		local helpers = require("null-ls.helpers")
		local methods = require("null-ls.methods")

		-- tflint is not a none-ls builtin (it never was), so register it as a
		-- custom diagnostics source that shells out to the tflint binary.
		local tflint = {
			name = "tflint",
			method = methods.internal.DIAGNOSTICS,
			filetypes = { "terraform" },
			generator = helpers.generator_factory({
				command = "tflint",
				args = { "--format=json", "--chdir=$DIRNAME" },
				to_stdin = false,
				from_stderr = false,
				format = "json",
				-- 0 = clean, 2 = issues found; anything else is a real failure
				check_exit_code = function(code)
					return code == 0 or code == 2
				end,
				on_output = function(params)
					local severities = {
						error = 1,
						warning = 2,
						notice = 3,
						info = 3,
					}
					local diagnostics = {}
					local issues = (params.output or {}).issues or {}
					for _, issue in ipairs(issues) do
						local rule = issue.rule or {}
						local range = issue.range or {}
						local start = range.start or {}
						local finish = range["end"] or {}
						table.insert(diagnostics, {
							row = start.line,
							col = start.column,
							end_row = finish.line,
							end_col = finish.column,
							source = "tflint",
							message = issue.message,
							code = rule.name,
							severity = severities[(rule.severity or ""):lower()] or 2,
						})
					end
					return diagnostics
				end,
			}),
		}

		null_ls.setup({
			sources = {
				-- Lua
				null_ls.builtins.formatting.stylua,

				-- Go
				null_ls.builtins.formatting.gofumpt,

				-- YAML
				null_ls.builtins.formatting.yamlfmt,
				null_ls.builtins.diagnostics.yamllint,

				-- Terraform
				null_ls.builtins.formatting.terraform_fmt,
				tflint,
			},
		})

		-- Autoformat on save; prefer null-ls when it has a formatter for the filetype
		vim.api.nvim_create_autocmd("BufWritePre", {
			group = vim.api.nvim_create_augroup("format_on_save", { clear = true }),
			callback = function(event)
				local null_ls_can_format = #require("null-ls.sources").get_available(
					vim.bo[event.buf].filetype,
					"NULL_LS_FORMATTING"
				) > 0
				vim.lsp.buf.format({
					bufnr = event.buf,
					async = false,
					filter = function(client)
						if null_ls_can_format then
							return client.name == "null-ls"
						end
						return true
					end,
				})
			end,
		})
	end,
}
local mason_none_ls = {
	"jay-babu/mason-null-ls.nvim",
	dependencies = { "mason-org/mason.nvim", "nvimtools/none-ls.nvim" },
	config = function()
		require("mason-null-ls").setup({
			-- Only real null-ls source names belong here. tflint is a custom
			-- source (see none_ls above); install its binary with
			-- :MasonInstall tflint.
			ensure_installed = {
				"stylua", -- Lua
				"gofumpt", -- Go
				"yamlfmt", -- YAML
				"yamllint", -- YAML
				"terraform_fmt", -- Terraform
			},
			automatic_installation = true,
		})
	end,
}
local trouble = {
	"folke/trouble.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	cmd = "Trouble",
	opts = {},
	keys = {
		{ "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
		{ "<leader>xw", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
		{ "<leader>xl", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
		{ "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
	},
}
local lsp_signature = {
	"ray-x/lsp_signature.nvim",
	event = "LspAttach",
	opts = {
		bind = true,
		handler_opts = {
			border = "rounded",
		},
		hint_enable = true,
		hint_prefix = " ",
		floating_window = true, -- set to true if you prefer a popup
	},
	config = function(_, opts)
		require("lsp_signature").setup(opts)
	end,
}
local lspsaga = {
	"nvimdev/lspsaga.nvim",
	event = "LspAttach",
	config = function()
		require("lspsaga").setup({
			ui = {
				border = "rounded",
				devicon = true,
				title = true,
			},
			symbol_in_winbar = {
				enable = true, -- disable if you use navic or want clean winbar
			},
			lightbulb = {
				enable = true,
				enable_in_insert = false,
			},
			outline = {
				win_width = 40,
			},
			implement = {
				enable = true,
			},
		})

		-- Make winbar backgrounds transparent
		vim.api.nvim_set_hl(0, "WinBar", { bg = "NONE", fg = "#cdd6f4" }) -- current buffer
		vim.api.nvim_set_hl(0, "WinBarNC", { bg = "NONE", fg = "#6c7086" }) -- unfocused buffers

		-- Keymaps
		local keymap = vim.keymap.set
		keymap("n", "<leader>lgh", "<cmd>Lspsaga finder<CR>", { desc = "LSP Finder" })
		keymap("n", "<leader>lgd", "<cmd>Lspsaga peek_definition<CR>", { desc = "Peek Definition" })
		keymap("n", "<leader>lrn", "<cmd>Lspsaga rename ++project<CR>", { desc = "Rename" })
		keymap("n", "K", "<cmd>Lspsaga hover_doc<CR>", { desc = "Hover Doc" })
		keymap("n", "<leader>lca", "<cmd>Lspsaga code_action<CR>", { desc = "Code Action" })
		keymap("n", "<leader>la", "<cmd>Lspsaga outline<CR>", { desc = "Outline" })
		keymap("n", "<leader>tli", "<cmd>Telescope lsp_implementations<CR>", { desc = "Outline" })
		-- Call hierarchy
		keymap("n", "<leader>loc", "<cmd>Lspsaga outgoing_calls<CR>", { desc = "Peek Definition" })
		keymap("n", "<leader>lic", "<cmd>Lspsaga incoming_calls<CR>", { desc = "Peek Definition" })

		-- Auto command to avoid folding
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "sagaoutline",
			command = "setlocal nofoldenable",
		})
	end,
	dependencies = {
		"nvim-treesitter/nvim-treesitter", -- for syntax highlighting inside saga windows
		"nvim-tree/nvim-web-devicons", -- for icons
	},
}

return {
	-- Mason (LSP/DAP/Tools installer)
	mason,
	-- Mason LSPConfig (LSP server management)
	mason_lsp_config,
	-- blink.cmp completion + snippets
	blink,
	-- null-ls for Formatters/Linters
	none_ls,
	-- Mason integration for null-ls
	mason_none_ls,
	trouble,
	lsp_signature,
	nvim_lspconfig,
	lspsaga,
}
