local coloriser = {
	"catgoose/nvim-colorizer.lua",
	event = "BufReadPre",
	opts = {
		filetypes = { "*" }, -- Apply to all filetypes
		user_default_options = {
			RGB = true,
			RRGGBB = true,
			RRGGBBAA = false,
			names = false,
		},
	},
}

return {
	coloriser,
}
