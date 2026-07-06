local icons = require("globals.icons")

vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
			[vim.diagnostic.severity.WARN] = icons.diagnostics.Warning,
			[vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
			[vim.diagnostic.severity.INFO] = icons.diagnostics.Information,
		},
	},
})

vim.keymap.set("n", "<leader>d", function()
	vim.diagnostic.open_float(nil, {
		scope = "line", -- "line", "cursor" or "buffer"
		source = true, -- show source name (LSP, etc.)
		border = "rounded", -- nice border
	})
end, { desc = "Show diagnostics in popup" })
