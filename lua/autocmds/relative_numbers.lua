local augroup = vim.api.nvim_create_augroup("RelativeNumbersOpenCodeOutput", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter" }, {
	group = augroup,
	pattern = "*",
	callback = function(event)
		if vim.bo[event.buf].filetype == "opencode_output" then
			vim.wo.relativenumber = true
		end
	end,
})

vim.api.nvim_create_autocmd({ "BufLeave" }, {
	group = augroup,
	pattern = "*",
	callback = function(event)
		if vim.bo[event.buf].filetype == "opencode_output" then
			vim.wo.relativenumber = false
		end
	end,
})
