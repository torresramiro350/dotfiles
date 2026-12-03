-- tasks whose compiler output should land in quickfix, relative to their build dir
local build_dirs = {
	build = "build",
	["build-debug"] = "build-debug",
}

local function is_pixi_project(dir)
	if vim.uv.fs_stat(dir .. "/pixi.toml") then
		return true
	end
	local f = io.open(dir .. "/pyproject.toml")
	if not f then
		return false
	end
	local text = f:read("*a")
	f:close()
	return text:find("%[tool%.pixi") ~= nil
end

-- `pixi task list --json` → environments[].features[].tasks[].name, deduped
local function task_names(json)
	local ok, envs = pcall(vim.json.decode, json)
	if not ok or type(envs) ~= "table" then
		return {}
	end
	local seen, names = {}, {}
	for _, env in ipairs(envs) do
		for _, feature in ipairs(env.features or {}) do
			for _, task in ipairs(feature.tasks or {}) do
				if task.name and not seen[task.name] then
					seen[task.name] = true
					names[#names + 1] = task.name
				end
			end
		end
	end
	table.sort(names)
	return names
end

local function make_template(dir, name)
	return {
		name = name,
		builder = function()
			local components = {
				{ "unique", replace = true }, -- replaces running tasks
			}
			if build_dirs[name] then
				table.insert(components, {
					"on_output_quickfix",
					open_on_exit = "failure",
					relative_file_root = dir .. "/" .. build_dirs[name],
				})
			else
				table.insert(components, { "open_output", on_start = "never", on_complete = "failure", focus = false })
			end
			table.insert(components, "default")
			return {
				cmd = { "pixi", "run", name },
				cwd = dir,
				components = components,
			}
		end,
	}
end

return {
	generator = function(search, cb)
		local dir = vim.fs.root(search.dir, { "pixi.toml", "pyproject.toml" })
		if not dir or not is_pixi_project(dir) or vim.fn.executable("pixi") == 0 then
			cb({})
			return
		end
		vim.system({ "pixi", "task", "list", "--json" }, { cwd = dir, text = true }, function(out)
			local names = out.code == 0 and task_names(out.stdout) or {}
			vim.schedule(function()
				cb(vim.tbl_map(function(name)
					return make_template(dir, name)
				end, names))
			end)
		end)
	end,
}
