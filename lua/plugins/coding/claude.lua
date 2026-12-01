local toggle_key = "<C-,>"
local claude = {
	"coder/claudecode.nvim",
	dependencies = { "folke/snacks.nvim" },
	config = true,
	-- `cmd` lets lazy.nvim create command stubs that load the plugin on first use,
	-- so `:ClaudeCode` and friends work on a fresh start. Without it, a keys-only
	-- spec defers loading until a <leader>a* mapping is pressed and the commands
	-- would not exist yet.
	cmd = {
		"ClaudeCode",
		"ClaudeCodeFocus",
		"ClaudeCodeSelectModel",
		"ClaudeCodeAdd",
		"ClaudeCodeSend",
		"ClaudeCodeTreeAdd",
		"ClaudeCodeStatus",
		"ClaudeCodeStart",
		"ClaudeCodeStop",
		"ClaudeCodeOpen",
		"ClaudeCodeClose",
		"ClaudeCodeDiffAccept",
		"ClaudeCodeDiffDeny",
		"ClaudeCodeCloseAllDiffs",
	},
	keys = {
		{
			toggle_key,
			"<cmd>ClaudeCodeFocus<cr>",
			desc = "Claude Code",
			mode = { "n", "x" },
		},
		{ "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
		{ "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
		{ "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
		{ "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
		{ "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
		{ "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
		{ "<leader>aS", "<cmd>ClaudeCodeAdd %<cr><cmd>ClaudeCodeSend<cr>", desc = "Send current file to Claude" },
		{
			"<leader>as",
			"<cmd>ClaudeCodeSend<cr>",
			mode = "v",
			desc = "Send to Claude",
		},
		-- Diff management
		{ "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
		{ "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
	},
	opts = {
		terminal = {
			---@module "snacks"
			---@type snacks.win.Config|{}
			snacks_win_opts = {
				position = "right",
				-- snacks maps Normal to SnacksNormal (-> NormalFloat, now opaque); use Normal for a transparent split
				wo = {
					winhighlight = "Normal:Normal,NormalNC:Normal,WinBar:SnacksWinBar,WinBarNC:SnacksWinBarNC",
				},
				keys = {
					claude_hide = {
						toggle_key,
						function(self)
							self:hide()
						end,
						mode = "t",
						desc = "Hide",
					},
					nav_left = {
						"<C-h>",
						function()
							vim.cmd("wincmd h")
						end,
						mode = "t",
						desc = "Navigate left",
					},
					nav_right = {
						"<C-l>",
						function()
							vim.cmd("wincmd l")
						end,
						mode = "t",
						desc = "Navigate right",
					},
					nav_up = {
						"<C-k>",
						function()
							vim.cmd("wincmd k")
						end,
						mode = "t",
						desc = "Navigate up",
					},
					nav_down = {
						"<C-j>",
						function()
							vim.cmd("wincmd j")
						end,
						mode = "t",
						desc = "Navigate down",
					},
				},
			},
		},
	},
}

return {
	claude,
}
