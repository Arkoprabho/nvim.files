local toggleterm = {
	"akinsho/toggleterm.nvim",
	keys = {
		{
			"<C-\\>",
			function()
				-- Open at the current file's directory without touching nvim's global cwd
				local dir = vim.fn.expand("%:p:h")
				if dir == "" or vim.fn.isdirectory(dir) == 0 then
					dir = vim.uv.cwd()
				end
				vim.cmd(("ToggleTerm direction=float dir=%s"):format(vim.fn.fnameescape(dir)))
			end,
			desc = "Toggle floating terminal",
		},
	},
	opts = {
		size = 20,
		open_mapping = [[<C-\>]],
		direction = "float",
		shade_terminals = true,
		float_opts = {
			border = "curved",
		},
	},
}

return {
	toggleterm,
}
