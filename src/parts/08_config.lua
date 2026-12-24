do
	local AUTO = "Autosave"
	local RESERVED = { CON = true, PRN = true, AUX = true, NUL = true }
	for index = 1, 9 do
		RESERVED["COM" .. index] = true
		RESERVED["LPT" .. index] = true
	end
	local function clean(name)
		local cleaned = tostring(name or ""):gsub("[%c/\\:%*%?\"<>|]", "")
		cleaned = cleaned:gsub("^[%s%.]+", ""):gsub("[%s%.]+$", "")
		if RESERVED[string.upper(cleaned)] then
			return ""
		end
		return cleaned
	end
	local function hasFiles()
		return U.hasFiles() and type(listfiles) == "function"
	end
	local function exists(path)
		local ok, found = pcall(isfile, path)
		return ok and found == true
	end
	local function dir()
		return Library.Folder .. "/configs"
	end
	local function userId()
		local player = game:GetService("Players").LocalPlayer
		return tostring(player and player.UserId or 0)
	end
	local function pathOf(name)
		if name == AUTO then
			return Library.Folder .. "/accounts/" .. userId() .. ".autosave.json"
		end
		return dir() .. "/" .. name .. ".json"
	end
	local function autoloadPath()
		return Library.Folder .. "/accounts/" .. userId() .. ".autoload.txt"
	end
	local moved = false
	local function migrate()
		if moved or not hasFiles() then
			return
		end
		moved = true
		pcall(function()
			U.ensureFolder(dir())
			local mine = dir() .. "/" .. userId()
			if isfolder(mine) then
				for _, path in ipairs(listfiles(mine)) do
					local name = tostring(path):match("([^/\\]+%.json)$")
					if name and not exists(dir() .. "/" .. name) then
						writefile(dir() .. "/" .. name, readfile(path))
					end
				end
			end
			local old = Library.Folder .. "/autoload_" .. userId() .. ".txt"
			if exists(old) and not exists(autoloadPath()) then
				U.ensureFolder(Library.Folder .. "/accounts")
				writefile(autoloadPath(), readfile(old))
			end
		end)
	end
	local function refresh()
		if type(Library.RefreshConfigList) == "function" then
			pcall(Library.RefreshConfigList)
		end
	end
	local function saves(id)
		return type(id) == "string" and id:sub(1, 8) ~= "__vesper"
	end
	local function fits(option, value)
		local kind = option.Type
		if kind == "Toggle" then
			return type(value) == "boolean"
		elseif kind == "Slider" then
			return type(value) == "number" and value == value
		elseif kind == "Input" then
			return type(value) == "string" or type(value) == "number"
		elseif kind == "KeyPicker" then
			return type(value) == "string" or type(value) == "table"
		elseif kind == "ColorPicker" then
			return type(value) == "table"
		elseif kind == "Dropdown" then
			if option.Multi then
				return type(value) == "table"
			end
			return value == false or type(value) == "string" or type(value) == "number"
		end
		return true
	end
	local function snapshot(text)
		local ok, data = pcall(function()
			return HttpService:JSONDecode(text)
		end)
		if not ok or type(data) ~= "table" or type(data.objects) ~= "table" then
			return nil
		end
		local map = {}
		for _, object in ipairs(data.objects) do
			if type(object) == "table" and object.idx ~= nil then
				local okValue, value = pcall(function()
					return HttpService:JSONEncode({ object.value })
				end)
				map[tostring(object.idx)] = okValue and value or "?"
			end
		end
		return map
	end
	local function same(a, b)
		if not (a and b) then
			return false
		end
		for key, value in pairs(a) do
			if b[key] ~= value then
				return false
			end
		end
		for key in pairs(b) do
			if a[key] == nil then
				return false
			end
		end
		return true
	end

	function Library:SetFolder(folder)
		if type(folder) == "string" and folder ~= "" then
			Library.Folder = folder
		end
	end
	function Library:SaveConfig(name, quiet)
		if not hasFiles() then
			return false, "Your executor can't save files."
		end
		name = clean(name)
		if name == "" then
			return false, "Enter a config name first."
		end
		migrate()
		local objects, skipped = {}, {}
		for id, option in pairs(Options) do
			if saves(id) then
				local value, plain = option.Value, true
				if option.Type == "KeyPicker" then
					value = { tostring(option.Value or "None"), option.Mode }
				elseif option.Type == "ColorPicker" then
					value = typeof(value) == "Color3" and { value.R, value.G, value.B } or nil
					plain = value ~= nil
				elseif option.Type == "Dropdown" and option.Multi then
					local list = U.toList(value)
					for item in pairs(option.Pending or {}) do
						table.insert(list, item)
					end
					table.sort(list, function(x, y)
						return tostring(x) < tostring(y)
					end)
					value = list
				elseif option.Type == "Dropdown" then
					if option.Pending ~= nil then
						value = option.Pending
					end
					if value == nil then
						value = false
					end
				end
				local kind = type(value)
				if kind ~= "string" and kind ~= "number" and kind ~= "boolean" and kind ~= "table" then
					plain = false
				end
				local okValue = plain and pcall(function()
					return HttpService:JSONEncode({ value })
				end)
				if okValue then
					table.insert(objects, { type = option.Type, idx = id, value = value })
				else
					table.insert(skipped, tostring(id))
				end
			end
		end
		table.sort(objects, function(x, y)
			return tostring(x.idx) < tostring(y.idx)
		end)
		local okEncode, encoded = pcall(function()
			return HttpService:JSONEncode({ objects = objects, saved = os.time() })
		end)
		if not okEncode then
			return false, "Couldn't encode the config: " .. tostring(encoded)
		end
		local path = pathOf(name)
		local want = snapshot(encoded)
		local function written()
			local okRead, back = pcall(readfile, path)
			if not okRead or type(back) ~= "string" then
				return false
			end
			return back == encoded or same(want, snapshot(back))
		end
		local ok, err = pcall(function()
			U.ensureFolder(name == AUTO and Library.Folder .. "/accounts" or dir())
			writefile(path, encoded)
		end)
		if not ok then
			return false, "Couldn't write the file: " .. tostring(err)
		end
		if not written() then
			if type(delfile) == "function" then
				pcall(delfile, path)
			end
			pcall(writefile, path, encoded)
			if not written() then
				pcall(writefile, path, encoded)
			end
			if not written() then
				return false, "Your executor didn't overwrite the file (it still has the old settings)."
			end
		end
		if not quiet then
			Library.ActiveConfig = name
			refresh()
		end
		return true, name, #objects, skipped
	end
	function Library:ConfigInfo(name)
		local info = { Name = clean(name) }
		pcall(function()
			local data = HttpService:JSONDecode(readfile(pathOf(info.Name)))
			if type(data) ~= "table" then
				return
			end
			if type(data.objects) == "table" then
				info.SavedAt, info.Count = tonumber(data.saved), #data.objects
				return
			end
			local meta = type(data.__meta) == "table" and data.__meta[2]
			local count = 0
			for _ in pairs(data) do
				count += 1
			end
			info.SavedAt, info.Count = type(meta) == "table" and tonumber(meta.t) or nil, type(meta) == "table" and tonumber(meta.n) or count
		end)
		return info
	end
	function Library:LoadConfig(name)
		if not hasFiles() then
			return false, "Your executor can't read files."
		end
		migrate()
		name = clean(name)
		local path = pathOf(name)
		if name == "" or not exists(path) then
			return false, "Config not found."
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(readfile(path))
		end)
		if not ok or type(data) ~= "table" then
			return false, "That config file is corrupted."
		end
		local entries, kinds = {}, {}
		if type(data.objects) == "table" then
			for _, object in ipairs(data.objects) do
				if type(object) == "table" and object.idx ~= nil then
					entries[object.idx] = object.value
					kinds[object.idx] = object.type
				end
			end
		else
			for id, entry in pairs(data) do
				if type(entry) == "table" and type(entry[1]) == "string" and id ~= "__meta" then
					local value = entry[2]
					if value == nil and entry[1] == "Dropdown" then
						value = false
					end
					entries[id], kinds[id] = value, entry[1]
				end
			end
		end
		local toggles, binds, applied, skipped = {}, {}, 0, 0
		Library.ApplyingConfig = true
		for id, value in pairs(entries) do
			local option = Options[id]
			if option and option.SetValue and saves(id) then
				if (kinds[id] ~= nil and kinds[id] ~= option.Type) or not fits(option, value) then
					skipped += 1
				elseif option.Type == "Toggle" then
					toggles[id] = value
				elseif option.Type == "KeyPicker" then
					binds[id] = value
				else
					if option.Type == "ColorPicker" then
						value = Color3.new(tonumber(value[1]) or 0, tonumber(value[2]) or 0, tonumber(value[3]) or 0)
					elseif option.Type == "Dropdown" and not option.Multi and value == false then
						value = nil
					end
					pcall(option.SetValue, option, value)
					applied += 1
				end
			end
		end
		Library.ApplyingConfig = nil
		for _, late in ipairs({ toggles, binds }) do
			for id, value in pairs(late) do
				pcall(Options[id].SetValue, Options[id], value)
				applied += 1
			end
		end
		Library.ActiveConfig = name
		return true, applied, skipped
	end
	function Library:ListConfigs()
		if not hasFiles() then
			return {}
		end
		migrate()
		local ok, files = pcall(function()
			return isfolder(dir()) and listfiles(dir()) or {}
		end)
		if not ok or type(files) ~= "table" then
			return {}
		end
		local names = {}
		for _, path in ipairs(files) do
			local name = type(path) == "string" and path:match("([^/\\]+)%.json$")
			if name and name ~= AUTO then
				table.insert(names, name)
			end
		end
		table.sort(names)
		return names
	end
	function Library:DeleteConfig(name)
		if not hasFiles() or type(delfile) ~= "function" then
			return false, "Your executor can't delete files."
		end
		name = clean(name)
		local path = pathOf(name)
		if name == "" or not exists(path) then
			return false, "Config not found."
		end
		local wasAutoload = Library:GetAutoload() == name
		local ok, err = pcall(delfile, path)
		if not ok then
			return false, tostring(err)
		end
		if wasAutoload then
			Library:SetAutoload("")
		end
		if Library.ActiveConfig == name then
			Library.ActiveConfig = nil
		end
		refresh()
		return true
	end
	function Library:SetAutoload(name)
		if not hasFiles() then
			return false
		end
		local ok = pcall(function()
			U.ensureFolder(Library.Folder .. "/accounts")
			writefile(autoloadPath(), (name == nil or name == "") and "" or clean(name))
		end)
		return ok
	end
	function Library:GetAutoload()
		if not hasFiles() then
			return ""
		end
		migrate()
		local ok, name = pcall(function()
			return exists(autoloadPath()) and readfile(autoloadPath()) or nil
		end)
		if not ok or type(name) ~= "string" then
			return ""
		end
		name = name:gsub("[\r\n]", "")
		local trimmed = name:gsub("^%s+", ""):gsub("%s+$", "")
		for _, candidate in ipairs({ name, trimmed }) do
			if candidate ~= "" and exists(pathOf(candidate)) then
				return candidate
			end
		end
		return ""
	end
	local ready, queued, last = false, false, nil
	local function current()
		local parts = {}
		for id, option in pairs(Options) do
			if saves(id) then
				local value = option.Value
				if type(value) == "table" then
					value = U.toList(value)
					table.sort(value, function(x, y)
						return tostring(x) < tostring(y)
					end)
					value = table.concat(value, ",")
				end
				table.insert(parts, tostring(id) .. "=" .. tostring(value) .. tostring(option.Mode or ""))
			end
		end
		table.sort(parts)
		return table.concat(parts, "\n")
	end
	function U.saveNow()
		if not ready or not Library.AutoSave then
			return
		end
		local now = current()
		if now ~= last and Library:SaveConfig(AUTO, true) then
			last = now
		end
	end
	function U.touched(id)
		if queued or not ready or not Library.AutoSave or Library.Unloaded or (id ~= nil and not saves(id)) then
			return
		end
		queued = true
		task.delay(1.5, function()
			queued = false
			if not Library.Unloaded then
				pcall(U.saveNow)
			end
		end)
	end
	function Library:ResetSettings()
		for id, option in pairs(Options) do
			if saves(id) and option.Type ~= "KeyPicker" and option.SetValue then
				local value = option.Default
				if type(value) == "table" then
					value = table.clone(value)
				end
				pcall(option.SetValue, option, value)
			end
		end
	end
	function Library:LoadAutoload()
		task.delay(1, function()
			ready = true
		end)
		local name = Library:GetAutoload()
		if name == "" then
			if Library.AutoSave and hasFiles() and exists(pathOf(AUTO)) then
				local ok = Library:LoadConfig(AUTO)
				Library.ActiveConfig = nil
				return ok
			end
			return false
		end
		local ok, result, skipped = Library:LoadConfig(name)
		if ok then
			local note = type(skipped) == "number" and skipped > 0 and (" " .. skipped .. " settings didn't fit and were skipped.") or ""
			Library:Notify("Vesper", "Auto loaded config \"" .. name .. "\"." .. note, 5)
			refresh()
		elseif result == "Config not found." then
			Library:SetAutoload("")
			Library:Notify("Vesper", "Autoload config \"" .. name .. "\" is gone, so autoload was turned off.", 6)
		else
			Library:Notify("Vesper", "Failed to load autoload config \"" .. name .. "\": " .. tostring(result), 6)
		end
		return ok
	end

	local function menuPath()
		return Library.Folder .. "/menu.json"
	end
	function U.readMenu()
		local ok, data = pcall(function()
			return isfile(menuPath()) and HttpService:JSONDecode(readfile(menuPath())) or {}
		end)
		return ok and type(data) == "table" and data or {}
	end
	function U.writeMenu(key, value)
		if not U.hasFiles() then
			return
		end
		pcall(function()
			local data = U.readMenu()
			data[key] = value
			U.ensureFolder(Library.Folder)
			writefile(menuPath(), HttpService:JSONEncode(data))
		end)
	end
end
