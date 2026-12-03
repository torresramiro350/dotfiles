return {
	"rose-pine/neovim",
	name = "rose-pine",
	enabled = false,
	opts = {
		variant = "auto",
		dark_variant = "main",
		highlight_groups = {
			CurSearch = { fg = "base", bg = "leaf", inherit = false },
			Search = { fg = "text", bg = "leaf", blend = 20, inherit = false },
		},
		styles = {
			bold = true,
			italic = true,
			transparency = false,
		},
		before_highlight = function(group, highlight, palette)
			local no_bold_groups = {
				"^Type$",
				"^@type",
				"^@lsp%.type%.type",
				"^@lsp%.type%.class",
				"^@lsp%.type%.enum",
				"^@lsp%.type%.interface",
				"^@lsp%.type%.struct",
				"^@function%.call",
				"^@function%.method%.call",
				"^@lsp%.type%.function",
				"^@lsp%.type%.method",
				"^@function%.builtin",
				"^@variable%.builtin",
				"^@constant%.builtin",
				"^@lsp%.typemod%.method",
			}

			for _, pattern in ipairs(no_bold_groups) do
				if group:match(pattern) and highlight.bold then
					highlight.bold = false
					break
				end
			end
		end,
	},
	config = function(_, opts)
		require("rose-pine").setup(opts)
		vim.cmd("colorscheme rose-pine")
	end,
}
