return {
	"nvim-neotest/neotest",
	dependencies = {
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		"nvim-neotest/neotest-python",
	},
	ft = { "python" },
	keys = {
		-- stylua: ignore start
		{ "<leader>tt", function() require("neotest").run.run() end, desc = "Run Nearest Test" },
		{ "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File Tests" },
		{ "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run Last Test" },
		{ "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug Nearest Test" },
		{ "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test Summary" },
		{ "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Test Output" },
		{ "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop Tests" },
		-- stylua: ignore end
	},
	config = function()
		-- neotest.setup wants adapter objects, not a table keyed by name
		require("neotest").setup({
			adapters = { require("neotest-python")({ runner = "pytest" }) },
		})
	end,
}
