do
	local function dir()
		return Library.Folder .. "/configs"
	end
	local migrated = false
	local function ensureDir()
		if not U.hasFiles() then
			return false
		end
		local ok = pcall(function()
			local fresh = not isfolder(dir())
			U.ensureFolder(dir())
			if fresh and not migrated and Library.Folder == "Vesper" and isfolder("Tempest/configs") and type(listfiles) == "function" then
				for _, path in ipairs(listfiles("Tempest/configs")) do
					local name = tostring(path):match("([^/\\]+%.json)$")
					if name then
						writefile(dir() .. "/" .. name, readfile(path))
					end
				end
				if isfile("Tempest/autoload.txt") and not isfile("Vesper/autoload.txt") then
					writefile("Vesper/autoload.txt", readfile("Tempest/autoload.txt"))
				end
			end
			migrated = true
		end)
		return ok
	end
	local function clean(name)
		name = tostring(name or ""):gsub("[%c/\\:%*%?\"<>|]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return name
	end
	function Library:SetFolder(folder)
		if type(folder) == "string" and folder ~= "" then
			Library.Folder = folder
		end
	end
	function Library:SaveConfig(name)
		name = clean(name)
		if name == "" or not ensureDir() then
			return false, "no config name or no file access"
		end
		local data = {}
		for id, option in pairs(Options) do
			if type(id) == "string" and id:sub(1, 8) ~= "__vesper" then
				local value = option.Value
				if option.Type == "Dropdown" and option.Multi then
					value = U.toList(value)
				elseif option.Type == "ColorPicker" and typeof(value) == "Color3" then
					value = { value.R, value.G, value.B }
				elseif option.Type == "KeyPicker" then
					value = { option.Value, option.Mode }
				end
				if type(value) ~= "userdata" then
					data[id] = { option.Type, value }
				end
			end
		end
		return pcall(writefile, dir() .. "/" .. name .. ".json", HttpService:JSONEncode(data))
	end
	function Library:LoadConfig(name)
		name = clean(name)
		local ok, data = pcall(function()
			return HttpService:JSONDecode(readfile(dir() .. "/" .. name .. ".json"))
		end)
		if not ok or type(data) ~= "table" then
			return false
		end
		for id, entry in pairs(data) do
			local option = Options[id]
			if option and option.SetValue and type(entry) == "table" and option.Type == entry[1] then
				local value = entry[2]
				if option.Type == "ColorPicker" and type(value) == "table" then
					value = Color3.new(value[1], value[2], value[3])
				end
				pcall(option.SetValue, option, value)
			end
		end
		return true
	end
	function Library:ListConfigs()
		local out = {}
		pcall(function()
			ensureDir()
			for _, path in ipairs(listfiles(dir())) do
				local name = tostring(path):match("([^/\\]+)%.json$")
				if name then
					table.insert(out, name)
				end
			end
		end)
		table.sort(out)
		return out
	end
	function Library:DeleteConfig(name)
		return pcall(delfile, dir() .. "/" .. clean(name) .. ".json")
	end
	function Library:SetAutoload(name)
		ensureDir()
		pcall(writefile, Library.Folder .. "/autoload.txt", clean(name))
	end
	function Library:GetAutoload()
		local name = ""
		pcall(function()
			if isfile(Library.Folder .. "/autoload.txt") then
				name = readfile(Library.Folder .. "/autoload.txt")
			end
		end)
		return name
	end
	function Library:LoadAutoload()
		local name = Library:GetAutoload()
		if name ~= "" then
			return Library:LoadConfig(name)
		end
		return false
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

function U.buildSettings(Window)
	local tab = Window:AddTab("Settings", "settings", true)
	local page = tab:AddSubTab("Interface")
	local saved = U.readMenu()
	local previous = nil
	function U.openSettings()
		if Window.Current == tab then
			if previous then
				Window:SelectTab(previous)
			end
			return
		end
		previous = Window.Current
		Window:SelectTab(tab)
	end

	local menu = page:AddLeftGroupbox("Menu")
	local keyButton
	keyButton = menu:AddButton({ Text = "Menu key: " .. U.keyName(Library.MenuKey), Func = function()
		keyButton:SetText("Press a key...")
		U.capture = function(key)
			if key and key.EnumType == Enum.KeyCode then
				Library:SetToggleKey(key)
				U.writeMenu("key", key.Name)
			end
			keyButton:SetText("Menu key: " .. U.keyName(Library.MenuKey))
		end
	end })
	local SCALES = { "70%", "75%", "85%", "90%", "100%", "110%", "125%" }
	menu:AddDropdown("__vesper_scale", { Text = "Menu size", Values = SCALES, Default = "85%", Callback = function(value)
		local number = tonumber((tostring(value):gsub("%%", "")))
		if number then
			Library:SetScale(number / 100)
			U.writeMenu("scale", number)
		end
	end })
	menu:AddToggle("__vesper_watermark", { Text = "Watermark", Default = true, Callback = function(on)
		Library:SetWatermark(on)
		U.writeMenu("watermark", on)
	end })
	menu:AddToggle("__vesper_stars", { Text = "Stars", Default = true, Callback = function(on)
		Library.Stars = on
		U.writeMenu("stars", on)
	end })
	menu:AddToggle("__vesper_binds", { Text = "Keybind list", Default = false, Callback = function(on)
		Library:SetKeybindList(on)
		U.writeMenu("binds", on)
	end })
	menu:AddToggle("__vesper_pinned", { Text = "Show unused keybinds", Default = false, Callback = function(on)
		Library:SetKeybindList(Library.KeybindListEnabled, on)
		U.writeMenu("pinned", on)
	end })
	local defaultAccent = Theme.Accent
	local accentColor = defaultAccent
	menu:AddToggle("__vesper_accent", { Text = "Custom accent colour", Default = false, Callback = function(on)
		Library:SetAccent(on and accentColor or defaultAccent)
		U.writeMenu("accentOn", on)
	end }):AddColorPicker("__vesper_accentColor", { Text = "Accent colour", Default = defaultAccent, Callback = function(color)
		accentColor = color
		U.writeMenu("accent", { color.R, color.G, color.B })
		if Options.__vesper_accent.Value then
			Library:SetAccent(color)
		end
	end })
	menu:AddButton({ Text = "Unload", Func = function()
		Library:Unload()
	end })

	local configs = page:AddRightGroupbox("Configs")
	local status = configs:AddLabel("")
	local function refreshStatus()
		local name = Library:GetAutoload()
		status:SetText(name ~= "" and ("Loads <b>" .. name .. "</b> on start") or "No config loads on start")
	end
	configs:AddInput("__vesper_configName", { Text = "Config name", Placeholder = "my config" })
	local picker = configs:AddDropdown("__vesper_configList", { Text = "Saved configs", Values = Library:ListConfigs() })
	local function refreshList()
		picker:SetValues(Library:ListConfigs())
		refreshStatus()
	end
	local function chosen()
		local typed = Options.__vesper_configName.Value
		if typed ~= "" then
			return typed
		end
		return picker.Value
	end
	configs:AddButton({ Text = "Save", Func = function()
		local name = chosen()
		if not name or name == "" then
			Library:Notify("Configs", "Type a name or pick a saved config first.", 4)
			return
		end
		local ok = Library:SaveConfig(name)
		Library:Notify("Configs", ok and ("Saved " .. name .. ".") or "Couldn't save: your executor has no file access.", 4)
		refreshList()
		if ok then
			picker:SetValue(name)
		end
	end })
	configs:AddButton({ Text = "Load", Func = function()
		local name = picker.Value or chosen()
		if not name or name == "" then
			Library:Notify("Configs", "Pick a saved config first.", 4)
			return
		end
		Library:Notify("Configs", Library:LoadConfig(name) and ("Loaded " .. name .. ".") or ("Couldn't load " .. tostring(name) .. "."), 4)
	end })
	configs:AddButton({ Text = "Delete", Func = function()
		local name = picker.Value
		if not name then
			Library:Notify("Configs", "Pick a saved config first.", 4)
			return
		end
		Library:DeleteConfig(name)
		if Library:GetAutoload() == name then
			Library:SetAutoload("")
		end
		Library:Notify("Configs", "Deleted " .. name .. ".", 4)
		refreshList()
	end })
	configs:AddButton({ Text = "Load on start", Func = function()
		local name = picker.Value
		if not name then
			Library:Notify("Configs", "Pick a saved config first.", 4)
			return
		end
		Library:SetAutoload(name)
		refreshStatus()
	end })
	configs:AddButton({ Text = "Stop loading on start", Func = function()
		Library:SetAutoload("")
		refreshStatus()
	end })
	refreshStatus()
	U.refreshConfigList = refreshList
	if U.buildPerformance then
		U.buildPerformance(tab, saved)
	end

	task.defer(function()
		if saved.key then
			Library:SetToggleKey(saved.key)
			keyButton:SetText("Menu key: " .. U.keyName(Library.MenuKey))
		end
		if tonumber(saved.scale) and table.find(SCALES, tostring(saved.scale) .. "%") then
			Options.__vesper_scale:SetValue(tostring(saved.scale) .. "%")
			Library:SetScale(saved.scale / 100)
		end
		if saved.stars == false then
			Options.__vesper_stars:SetValue(false)
			Library.Stars = false
		end
		if saved.watermark == false then
			Options.__vesper_watermark:SetValue(false)
		end
		if saved.pinned == true then
			Options.__vesper_pinned:SetValue(true)
		end
		if saved.binds == true then
			Options.__vesper_binds:SetValue(true)
		end
		if type(saved.accent) == "table" and tonumber(saved.accent[1]) then
			accentColor = Color3.new(saved.accent[1], saved.accent[2], saved.accent[3])
			Options.__vesper_accentColor:SetValue(accentColor)
		end
		if saved.accentOn == true then
			Options.__vesper_accent:SetValue(true)
		end
	end)
end

function Library:Unload()
	if Library.Unloaded then
		return
	end
	Library.Unloaded = true
	Library.unloaded = true
	for _, fn in ipairs(U.unload) do
		pcall(fn)
	end
	U.capture = nil
	for _, loop in ipairs(U.loops) do
		pcall(function()
			loop:Cancel()
		end)
	end
	for _, close in pairs(U.popups) do
		pcall(close)
	end
	for _, connection in ipairs(U.connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	if U.gui then
		pcall(function()
			U.gui:Destroy()
		end)
	end
	if U.notifyGui then
		pcall(function()
			U.notifyGui:Destroy()
		end)
	end
	if genv.Vesper == Library then
		genv.Vesper = nil
	end
end

return Library
