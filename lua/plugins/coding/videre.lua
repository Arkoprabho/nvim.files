local videre = {
	"Owen-Dechow/videre.nvim",
	cmd = "Videre",
	dependencies = {
		"Owen-Dechow/graph_view_yaml_parser", -- YAML support
		"Owen-Dechow/graph_view_toml_parser", -- TOML support
	},
	opts = {
		box_style = "sharp",
	},
}

return {
	videre,
}
