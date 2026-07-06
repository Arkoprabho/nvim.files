local lines = {
	"nvim-lualine/lualine.nvim",
	commit = "a94fc68960665e54408fe37dcf573193c4ce82c9",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
		"rebelot/kanagawa.nvim",
	},
	event = "VeryLazy",
	config = function()
		local colors = require("globals.colors")
		local icons = require("globals.icons")
		local window_width_limit = 100

		local function diff_source()
			local gitsigns = vim.b.gitsigns_status_dict
			if gitsigns then
				return {
					added = gitsigns.added,
					modified = gitsigns.changed,
					removed = gitsigns.removed,
				}
			end
		end
		local lualine_functions = {
			diff_source = diff_source,
		}

		local conditions = {
			buffer_not_empty = function()
				return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
			end,
			hide_in_width = function()
				return vim.o.columns > window_width_limit
			end,
			-- check_git_workspace = function()
			--   local filepath = vim.fn.expand "%:p:h"
			--   local gitdir = vim.fn.finddir(".git", filepath .. ";")
			--   return gitdir and #gitdir > 0 and #gitdir < #filepath
			-- end,
		}

		local lualine_components = {
			mode = {
				function()
					return " " .. icons.misc.Mode .. " "
				end,
				padding = { left = 0, right = 0 },
				color = {},
				cond = nil,
			},
			branch = {
				"b:gitsigns_head",
				icon = icons.git.Branch,
				color = { gui = "bold" },
			},
			filename = {
				"filename",
				color = {},
				cond = nil,
			},
			diff = {
				"diff",
				source = lualine_functions.diff_source,
				symbols = {
					added = icons.git.Add .. " ",
					modified = icons.git.Mod .. " ",
					removed = icons.git.Remove .. " ",
				},
				padding = { left = 2, right = 1 },
				diff_color = {
					added = { fg = colors.green },
					modified = { fg = colors.yellow },
					removed = { fg = colors.red },
				},
				cond = nil,
			},
			diagnostics = {
				"diagnostics",
				sources = { "nvim_diagnostic" },
				symbols = { error = " ", warn = " ", info = " ", hint = " " },
				-- cond = conditions.hide_in_width,
			},
			lsp = {
				function()
					local seen, names = {}, {}
					local function add(name)
						if not seen[name] then
							seen[name] = true
							table.insert(names, name)
						end
					end

					-- attached LSP clients
					for _, client in pairs(vim.lsp.get_clients({ bufnr = 0 })) do
						if client.name ~= "null-ls" then
							add(client.name)
						end
					end

					-- null-ls formatters/linters for this filetype
					local ok, sources = pcall(require, "null-ls.sources")
					if ok then
						for _, source in ipairs(sources.get_available(vim.bo.filetype)) do
							add(source.name)
						end
					end

					if #names == 0 then
						return "LS Inactive"
					end
					return "[" .. table.concat(names, ", ") .. "]"
				end,
				separator = icons.separator.hollow_left,
				color = { gui = "bold" },
				cond = conditions.hide_in_width,
			},
			treesitter = {
				function()
					return ""
				end,
				color = function()
					local buf = vim.api.nvim_get_current_buf()
					local ts = vim.treesitter.highlighter.active[buf]
					return { fg = ts and not vim.tbl_isempty(ts) and colors.green or colors.red }
				end,
				cond = conditions.hide_in_width,
			},
			location = { "location" },
			progress = {
				"progress",
				fmt = function()
					return "%P/%L"
				end,
				color = {},
			},

			spaces = {
				function()
					local shiftwidth = vim.bo.shiftwidth
					return " " .. shiftwidth
				end,
				separator = icons.separator.hollow_left,
				padding = 1,
			},
			encoding = {
				"o:encoding",
				fmt = string.upper,
				color = {},
				cond = conditions.hide_in_width,
			},
			filetype = { "filetype", cond = nil, padding = { left = 1, right = 1 } },
			scrollbar = {
				function()
					local current_line = vim.fn.line(".")
					local total_lines = vim.fn.line("$")
					local chars =
						{ "__", "▁▁", "▂▂", "▃▃", "▄▄", "▅▅", "▆▆", "▇▇", "██" }
					local line_ratio = current_line / total_lines
					local index = math.ceil(line_ratio * #chars)
					return chars[index]
				end,
				padding = { left = 0, right = 0 },
				color = "SLProgress",
				cond = nil,
			},
			opencode = {
				function()
					-- Only show once opencode has actually been loaded (require would
					-- trigger lazy.nvim's autoload and defeat the lazy `keys` spec)
					local oc = package.loaded["opencode"]
					if oc and type(oc.statusline) == "function" then
						return oc.statusline() or ""
					end
					return ""
				end,
			},
		}

		require("lualine").setup({
			options = {
				theme = "kanagawa",
				globalstatus = true,
				component_separators = { left = icons.separator.hollow_right, right = icons.separator.hollow_left },
				section_separators = {
					left = icons.separator.curved_filled_right,
					right = icons.separator.curved_filled_left,
				},
			},
			extensions = {
				"nvim-tree",
				"toggleterm",
			},
			sections = {
				lualine_a = { lualine_components.mode },
				lualine_b = { lualine_components.branch, lualine_components.diff },
				lualine_c = { lualine_components.filename, lualine_components.diagnostics },
				lualine_x = {
					lualine_components.lsp,
					lualine_components.spaces,
					lualine_components.filetype,
				},
				lualine_y = { lualine_components.progress },
				lualine_z = { lualine_components.location, lualine_components.opencode },
			},
			inactive_sections = {
				lualine_a = {},
				lualine_b = {},
				lualine_c = { lualine_components.filename },
				lualine_x = { lualine_components.location },
				lualine_y = {},
				lualine_z = {},
			},
		})
	end,
}

return {
	lines,
}
