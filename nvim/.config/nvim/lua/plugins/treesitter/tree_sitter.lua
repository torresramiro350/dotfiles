local function has_parser(ft)
	local lang = vim.treesitter.language.get_lang(ft) or ft
	return (pcall(vim.treesitter.language.add, lang))
end

local function is_diff_change_key(key)
	return vim.wo.diff and (key == "]c" or key == "[c" or key == "]C" or key == "[C")
end

local function describe_move(method, queries)
	local list = type(queries) == "table" and queries or { queries }
	local parts = {}
	for _, q in ipairs(list) do
		local name = q:gsub("^@", ""):gsub("%..*$", "")
		parts[#parts + 1] = name:sub(1, 1):upper() .. name:sub(2)
	end
	local dir = method:find("_next", 1, true) and "Next" or "Prev"
	local pos = method:find("_end", 1, true) and "End" or "Start"
	return ("%s %s %s"):format(dir, table.concat(parts, " or "), pos)
end

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		version = false,
		lazy = false,
		build = ":TSUpdate",
		opts_extended = { "ensure_installed" },
		opts = {
			highlight = { enable = true },
			indent = { enable = true },
			folds = { enable = true },
			auto_install = true,
			ensure_installed = {
				"bash",
				"bibtex",
				"c",
				"cpp",
				"csv",
				"cmake",
				"diff",
				"dockerfile",
				"doxygen",
				"fish",
				"html",
				"go",
				"git_config",
				"git_rebase",
				"gitattributes",
				"gitcommit",
				"gitignore",
				"json",
				"just",
				"kitty",
				"llvm",
				"lua",
				"luadoc",
				"luap",
				"make",
				"markdown",
				"markdown_inline",
				"ninja",
				"ocaml",
				"rst",
				"python",
				"printf",
				"requirements",
				"rust",
				"ssh_config",
				"sql",
				"regex",
				"toml",
				"typst",
				"vim",
				"vimdoc",
				"yaml",
			},
		},
		config = function(_, opts)
			local TS = require("nvim-treesitter")
			TS.setup(opts)
			TS.install(opts.ensure_installed)
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
				callback = function()
					if not has_parser(vim.bo.filetype) then
						return
					end
					if vim.tbl_get(opts, "highlight", "enable") then
						pcall(vim.treesitter.start)
					end
					if vim.tbl_get(opts, "indent", "enable") then
						vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end
					if vim.tbl_get(opts, "folds", "enable") then
						vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		event = "VeryLazy",
		opts = { mode = "cursor", max_lines = 3, multiline_threshold = 3 },
		config = function(_, opts)
			local tsc = require("treesitter-context")
			tsc.setup(opts)
			Snacks.toggle({
				name = "Treesitter context",
				get = tsc.enabled,
				set = function(state)
					if state then
						tsc.enable()
					else
						tsc.disable()
					end
				end,
			}):map("<leader>ut")
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		event = "VeryLazy",
		opts = {
			move = {
				enable = true,
				set_jumps = true,
				keys = {
					-- stylua: ignore start
					goto_next_start = { ["]f"] = "@function.outer", ["]c"] = "@class.outer", ["]a"] = "@parameter.inner" },
					goto_next_end = { ["]F"] = "@function.outer", ["]C"] = "@class.outer", ["]A"] = "@parameter.inner" },
					goto_previous_start = { ["[f"] = "@function.outer", ["[c"] = "@class.outer", ["[a"] = "@parameter.inner" },
					goto_previous_end = { ["[F"] = "@function.outer", ["[C"] = "@class.outer", ["[A"] = "@parameter.inner" },
					-- stylua: ignore end
				},
			},
		},
		config = function(_, opts)
			local TS = require("nvim-treesitter-textobjects")
			if not TS.setup then
				vim.notify(
					"nvim-treesitter-textobjects: please update via your plugin manager (`main` branch required)",
					vim.log.levels.ERROR
				)
				return
			end
			TS.setup(opts)

			local function has_textobjects(ft)
				local lang = vim.treesitter.language.get_lang(ft) or ft
				local ok, query = pcall(vim.treesitter.query.get, lang, "textobjects")
				return ok and query ~= nil
			end

			local function attach(buf)
				local ft = vim.bo[buf].filetype
				if not (vim.tbl_get(opts, "move", "enable") and has_textobjects(ft)) then
					return
				end

				for method, keymaps in pairs(vim.tbl_get(opts, "move", "keys") or {}) do
					for key, query in pairs(keymaps) do
						vim.keymap.set({ "n", "x", "o" }, key, function()
							if is_diff_change_key(key) then
								return vim.cmd("normal! " .. key)
							end
							require("nvim-treesitter-textobjects.move")[method](query, "textobjects")
						end, {
							buffer = buf,
							desc = describe_move(method, query),
							silent = true,
						})
					end
				end
			end

			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("treesitter_textobjects_moves", { clear = true }),
				callback = function(ev)
					attach(ev.buf)
				end,
			})
			for _, buf in ipairs(vim.api.nvim_list_bufs()) do
				if vim.api.nvim_buf_is_valid(buf) then
					attach(buf)
				end
			end
		end,
	},
}
