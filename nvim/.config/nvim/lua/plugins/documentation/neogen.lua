return {
	"danymat/neogen",
	enabled = true,
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	event = { "BufNewFile ", "BufReadPre" },
	cmd = "Neogen",
	keys = {
		{
			"<leader>cn",
			function()
				require("neogen").generate()
			end,
			desc = "Generate annotations (Neogen)",
		},
	},
	opts = {
		-- snippet_engine = "luasnip",
		snippet_engine = "mini",
		input_after_comment = true,
		languages = {
			lua = {
				template = {
					annotation_convention = "emmylua",
				},
			},
			python = {
				template = {
					annotation_convention = "reST",
					-- annotation_convention = "numpydoc",
				},
			},
			c = {
				template = {
					annotation_convention = "doxygen",
				},
			},
			cpp = {
				template = {
					annotation_convention = "doxygen",
					doxygen = {
						{ nil, "/// @brief $1", { no_results = true, type = { "func", "class" } } },
						{ nil, "/// @brief $1", { no_results = true, type = { "type" } } },
						{ nil, "/// @file", { no_results = true, type = { "file" } } },
						{ nil, "/// @brief $1", { no_results = true, type = { "file" } } },

						{ nil, "/// @brief $1", { type = { "func", "class", "type" } } },
						{ "tparam", "/// @tparam %s $1" },
						{ "parameters", "/// @param %s $1" },
						{ "return_statement", "/// @return $1" },
					},
				},
			},
			rust = {
				template = {
					annotation_convention = "rustdoc",
				},
			},
			sh = {
				template = {
					annotation_convention = "google_bash",
				},
			},
		},
	},
}
