local snippets = {
	"L3MON4D3/LuaSnip",
	build = "make install_jsregexp", -- optional: for advanced regex snippets
	dependencies = {
		{
			"rafamadriz/friendly-snippets",
		},
	},
	config = function()
		local luasnip = require("luasnip")

		-- Load VSCode-style snippets from friendly-snippets
		require("luasnip.loaders.from_vscode").lazy_load()

		-- Optional: load custom snippets per language
		require("luasnip.loaders.from_lua").lazy_load({
			paths = vim.fn.stdpath("config") .. "/lua/snippets",
		})

		-- Snippet expand/jump is handled by blink.cmp's <Tab>/<S-Tab> keymaps
		-- (snippet_forward / snippet_backward); only choice cycling lives here.
		vim.keymap.set("i", "<C-l>", function()
			if luasnip.choice_active() then
				luasnip.change_choice(1)
			end
		end, { desc = "LuaSnip next choice" })
	end,
}

return {
	snippets,
}
