-- Force terraform filetypes explicitly; some tools/plugins detect *.tf as
-- the short name "tf" instead of the "terraform" that terraformls,
-- treesitter, and null-ls all expect.
vim.filetype.add({
	extension = {
		tf = "terraform",
		tfvars = "terraform-vars",
	},
})
