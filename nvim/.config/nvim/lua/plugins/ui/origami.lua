return {
	"chrisgrieser/nvim-origami",
	event = "VeryLazy",
	enabled = false,
	opts = {},
	init = function()
		vim.opt.foldlevel = 99
		vim.opt.foldlevelstart = 99
	end,
	config = function(_, opts)
		require("origami").setup(opts)
	end,
}
