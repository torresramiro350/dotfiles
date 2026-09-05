return {
	"everviolet/nvim",
	name = "evergarden",
	priority = 1000,
	enabled = false,
	opts = {
		theme = {
			variant = "winter", -- 'winter'|'fall'|'spring'|'summer'
			accent = "green",
		},
		editor = {
			transparent_background = false,
			sign = { color = "none" },
			float = {
				color = "mantle",
				solid_border = false,
			},
			completion = {
				color = "surface0",
			},
		},
	},
	config = function(_, opts)
		require("evergarden").setup(opts)
		vim.cmd("colorscheme evergarden")
	end,
}
