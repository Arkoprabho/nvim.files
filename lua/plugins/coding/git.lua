local fugitive = {
	"tpope/vim-fugitive",
	cmd = { "Git" },
	keys = {
		{ "<leader>gc", "<CMD>Git commit<CR>", desc = "Git commit" },
		{ "<leader>gC", "<CMD>Git commit --no-verify<CR>", desc = "Git commit (no verify)" },
		{ "<leader>gP", "<CMD>Git! push<CR>", desc = "Git push" },
	},
}

local gitsigns = {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		signs = {
			add = { text = "▎" },
			change = { text = "▎" },
			delete = { text = "" },
			topdelete = { text = "" },
			changedelete = { text = "▎" },
		},
		on_attach = function(bufnr)
			local gs = package.loaded.gitsigns
			local map = function(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
			end

			-- Navigation
			map("n", "]c", function()
				if vim.wo.diff then
					return "]c"
				end
				vim.schedule(gs.next_hunk)
			end, "Next Hunk")

			map("n", "[c", function()
				if vim.wo.diff then
					return "[c"
				end
				vim.schedule(gs.prev_hunk)
			end, "Prev Hunk")

			-- Actions
			map("n", "<leader>g", gs.refresh, "Refresh gitsigns")
			map("n", "<leader>gs", gs.stage_hunk, "Stage Hunk")
			map("n", "<leader>gr", gs.reset_hunk, "Reset Hunk")
			map("n", "<leader>gS", gs.stage_buffer, "Stage Buffer")
			map("n", "<leader>gu", gs.undo_stage_hunk, "Undo Stage Hunk")
			map("n", "<leader>gR", gs.reset_buffer, "Reset Buffer")
			map("n", "<leader>gp", gs.preview_hunk, "Preview Hunk")
			map("n", "<leader>gb", function()
				gs.blame_line({ full = true })
			end, "Blame Line")
			map("n", "<leader>gtb", gs.toggle_current_line_blame, "Toggle Line Blame")
			map("n", "<leader>gd", gs.diffthis, "Diff This")
			map("n", "<leader>gD", function()
				gs.diffthis("~")
			end, "Diff This (~)")
			map("n", "<leader>gtd", gs.toggle_deleted, "Toggle Deleted")
			map("n", "<leader>gwd", gs.toggle_word_diff, "Toggle Word Diff")

			-- Visual mode staging/reset
			map("v", "<leader>gs", function()
				gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Stage Selected Hunk")
			map("v", "<leader>gr", function()
				gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Reset Selected Hunk")
		end,
	},
}

local diffbandit = {
	"CoreyKaylor/diffbandit.nvim",
	cmd = {
		"DiffBandit",
		"DiffBanditBuffers",
		"DiffBanditFolderDiff",
		"DiffBanditGit",
		"DiffBanditGitCurrent",
		"DiffBanditCommitPanel",
		"DiffBanditGitMenu",
		"DiffBanditGitLog",
		"DiffBanditGitCommit",
		"DiffBanditGitCompare",
		"DiffBanditGitCheckout",
		"DiffBanditMerge",
	},
	keys = {
		{ "<leader>gv", "<CMD>DiffBanditGit<CR>", desc = "DiffBandit: Git changes" },
		{ "<leader>gF", "<CMD>DiffBanditGitCurrent<CR>", desc = "DiffBandit: current file" },
		{ "<leader>gL", "<CMD>DiffBanditGitLog<CR>", desc = "DiffBandit: Git log" },
		{ "<leader>gm", "<CMD>DiffBanditGitMenu<CR>", desc = "DiffBandit: Git menu" },
	},
	opts = {},
}

return {
	fugitive,
	gitsigns,
	diffbandit,
}
