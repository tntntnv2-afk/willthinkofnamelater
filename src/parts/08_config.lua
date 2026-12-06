do
	local function shared()
		return Library.Folder .. "/configs"
	end
	local function dir()
		local player = game:GetService("Players").LocalPlayer
		return shared() .. "/" .. tostring(player and player.UserId or 0)
	end
	local migrated = false
	local function ensureDir()
		if not U.hasFiles() then
			return false
		end
		local ok = pcall(function()
			local fresh = not isfolder(shared())
			local mine = not isfolder(dir())
			U.ensureFolder(dir())
			if mine and not fresh and type(listfiles) == "function" then
				for _, path in ipairs(listfiles(shared())) do
					local name = tostring(path):match("([^/\\]+%.json)$")
					if name then
						writefile(dir() .. "/" .. name, readfile(path))
					end
				end
			end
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
					for item in pairs(option.Pending or {}) do
						table.insert(value, item)
					end
					table.sort(value, function(a, b)
						return tostring(a) < tostring(b)
					end)
				elseif option.Type == "Dropdown" and value == nil then
					value = option.Pending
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
		local count = 0
		for _ in pairs(data) do
			count += 1
		end
		data.__meta = { "Meta", { t = os.time(), n = count } }
		local encoded, body = pcall(function()
			return HttpService:JSONEncode(data)
		end)
		if not encoded then
			return false, "couldn't encode the config: " .. tostring(body)
		end
		local path = dir() .. "/" .. name .. ".json"
		local function written()
			local ok, back = pcall(readfile, path)
			return ok and back == body
		end
		local ok, why = pcall(writefile, path, body)
		if not ok then
			return false, why
		end
		if not written() then
			if type(delfile) == "function" then
				pcall(delfile, path)
			end
			pcall(writefile, path, body)
			if not written() then
				return false, "your executor didn't overwrite the file"
			end
		end
		Library.ActiveConfig = name
		return true
	end
	function Library:ConfigInfo(name)
		local info = { Name = clean(name) }
		pcall(function()
			local data = HttpService:JSONDecode(readfile(dir() .. "/" .. info.Name .. ".json"))
			local meta = type(data) == "table" and type(data.__meta) == "table" and data.__meta[2]
			if type(meta) == "table" then
				info.SavedAt, info.Count = tonumber(meta.t), tonumber(meta.n)
			elseif type(data) == "table" then
				local count = 0
				for _ in pairs(data) do
					count += 1
				end
				info.Count = count
			end
		end)
		return info
	end
	function Library:LoadConfig(name)
		name = clean(name)
		ensureDir()
		local ok, data = pcall(function()
			return HttpService:JSONDecode(readfile(dir() .. "/" .. name .. ".json"))
		end)
		if not ok or type(data) ~= "table" then
			return false
		end
		local toggles = {}
		for id, entry in pairs(data) do
			local option = Options[id]
			if option and option.SetValue and type(entry) == "table" and option.Type == entry[1] then
				local value = entry[2]
				if option.Type == "ColorPicker" and type(value) == "table" then
					value = Color3.new(value[1], value[2], value[3])
				end
				if option.Type == "Toggle" then
					toggles[option] = value == true
				else
					pcall(option.SetValue, option, value)
				end
			end
		end
		for option, value in pairs(toggles) do
			if option.Value ~= value then
				pcall(option.SetValue, option, value)
			end
		end
		Library.ActiveConfig = name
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
	local function autoloadFile()
		local player = game:GetService("Players").LocalPlayer
		return Library.Folder .. "/autoload_" .. tostring(player and player.UserId or 0) .. ".txt"
	end
	function Library:SetAutoload(name)
		ensureDir()
		pcall(writefile, autoloadFile(), clean(name))
	end
	function Library:GetAutoload()
		local name = ""
		pcall(function()
			if isfile(autoloadFile()) then
				name = readfile(autoloadFile())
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
	local function ago(stamp)
		if not stamp then
			return nil
		end
		local seconds = math.max(0, os.time() - stamp)
		if seconds < 60 then
			return "just now"
		elseif seconds < 3600 then
			return math.floor(seconds / 60) .. "m ago"
		elseif seconds < 86400 then
			return math.floor(seconds / 3600) .. "h ago"
		end
		return math.floor(seconds / 86400) .. "d ago"
	end
	local newRow = configs:_row(44, "New config", false, true)
	local newField, newStroke = U.field(newRow, 4, 36)
	local nameBox = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = "Name a new config",
		FontFace = U.Font.Semi,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -54, 1, 0),
		ZIndex = 6,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
		Parent = newField,
	})
	local addButton = U.new("TextButton", {
		Name = "Add",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		ZIndex = 7,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = newField,
	}, { U.corner(7) })
	U.icon(addButton, "plus", 15, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 8,
		Theme = { ImageColor3 = "OnAccent" } })
	U.press(addButton, 0.9)
	U.connect(nameBox.Focused, function()
		U.play(newStroke, { Color = Theme.Accent })
	end)

	local listRow = configs:_row(0, nil, true, true)
	local list = U.new("Frame", {
		Name = "Configs",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = listRow,
	}, { U.list(6), U.pad(2, 1, 4, 1) })
	local hint = configs:AddLabel("Click a config to load it. Star one to load it on start.")
	local refreshList

	local function iconButton(parent, iconName, offset, tint)
		local button = U.new("TextButton", {
			Name = iconName,
			AutoButtonColor = false,
			Text = "",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, offset, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 7,
			Theme = { BackgroundColor3 = "ElementHover" },
			Parent = parent,
		}, { U.corner(7) })
		local glyph = U.icon(button, iconName, 15, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 8,
			Theme = { ImageColor3 = tint or "DimText" } })
		U.connect(button.MouseEnter, function()
			U.tween(button, { BackgroundTransparency = 0 }, 0.12)
		end)
		U.connect(button.MouseLeave, function()
			U.tween(button, { BackgroundTransparency = 1 }, 0.16)
		end)
		U.press(button, 0.9)
		return button, glyph
	end

	local function configRow(name, order, starred)
		local info = Library:ConfigInfo(name)
		local active = Library.ActiveConfig == name
		local card = U.new("TextButton", {
			Name = "Config",
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 46),
			LayoutOrder = order,
			ZIndex = 5,
			Theme = { BackgroundColor3 = "Element" },
			Parent = list,
		}, { U.corner(9) })
		local stroke = U.stroke(active and "BorderLight" or "Border")
		stroke.Parent = card
		U.hover(card, card, "Element", "ElementHover")
		local starButton = U.new("TextButton", {
			Name = "Star",
			AutoButtonColor = false,
			Text = "",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(4, 6),
			Size = UDim2.fromOffset(34, 34),
			ZIndex = 7,
			Parent = card,
		})
		local star = U.star(starButton, 18, { Position = UDim2.fromScale(0.5, 0.5), ImageTransparency = starred and 0 or 0.78, ZIndex = 8 })
		local starScale = U.new("UIScale", { Scale = 1, Parent = star })
		local title = U.text({
			Name = "Name",
			Text = name,
			FontFace = U.Font.Semi,
			Position = UDim2.fromOffset(42, 7),
			Size = UDim2.new(1, -108, 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 6,
			Theme = { TextColor3 = active and "Text" or "SubText" },
			Parent = card,
		})
		local parts = {}
		if info.Count then
			table.insert(parts, info.Count .. (info.Count == 1 and " setting" or " settings"))
		end
		if starred then
			table.insert(parts, 1, "Loads on start")
		elseif ago(info.SavedAt) then
			table.insert(parts, ago(info.SavedAt))
		end
		local metaText = table.concat(parts, "  ·  ")
		local meta = U.text({
			Name = "Meta",
			Text = metaText,
			TextSize = 12,
			Position = UDim2.fromOffset(42, 24),
			Size = UDim2.new(1, -108, 0, 14),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 6,
			Theme = { TextColor3 = "DimText" },
			Parent = card,
		})
		local saveButton = iconButton(card, "save", -36)
		local trashButton, trashGlyph = iconButton(card, "trash-2", -7)
		U.connect(card.MouseButton1Click, function()
			local ok = Library:LoadConfig(name)
			Library:Notify("Configs", ok and ("Loaded " .. name .. ".") or ("Couldn't load " .. name .. "."), 3)
			refreshList()
		end)
		U.connect(starButton.MouseButton1Click, function()
			local on = Library:GetAutoload() ~= name
			Library:SetAutoload(on and name or "")
			if on then
				star.ImageTransparency = 0
				U.tween(star, { Rotation = star.Rotation + 90 }, 0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				starScale.Scale = 1.5
				U.tween(starScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				task.delay(0.5, refreshList)
			else
				refreshList()
			end
		end)
		U.connect(saveButton.MouseButton1Click, function()
			local ok, why = Library:SaveConfig(name)
			Library:Notify("Configs", ok and ("Saved over " .. name .. ".") or ("Couldn't save: " .. tostring(why)), 4)
			refreshList()
		end)
		local armed = 0
		U.connect(trashButton.MouseButton1Click, function()
			if os.clock() - armed < 2.5 then
				Library:DeleteConfig(name)
				if Library:GetAutoload() == name then
					Library:SetAutoload("")
				end
				if Library.ActiveConfig == name then
					Library.ActiveConfig = nil
				end
				refreshList()
				return
			end
			armed = os.clock()
			local mine = armed
			U.paint(trashGlyph, { ImageColor3 = "Bad" })
			U.paint(meta, { TextColor3 = "Bad" })
			meta.Text = "Click again to delete"
			task.delay(2.5, function()
				if armed == mine and card.Parent then
					U.paint(trashGlyph, { ImageColor3 = "DimText" })
					U.paint(meta, { TextColor3 = "DimText" })
					meta.Text = metaText
				end
			end)
		end)
	end

	refreshList = function()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local names = Library:ListConfigs()
		local starred = Library:GetAutoload()
		table.sort(names, function(a, b)
			if (a == starred) ~= (b == starred) then
				return a == starred
			end
			return string.lower(a) < string.lower(b)
		end)
		for order, name in ipairs(names) do
			configRow(name, order, name == starred)
		end
		hint:SetText(#names == 0 and "No configs yet. Name one above to save your current settings."
			or "Click a config to load it. Star one to load it on start.")
	end
	local function saveNew()
		local name = tostring(nameBox.Text or ""):gsub("[%c/\\:%*%?\"<>|]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" then
			Library:Notify("Configs", "Type a name first.", 3)
			return
		end
		local ok, why = Library:SaveConfig(name)
		Library:Notify("Configs", ok and ("Saved " .. name .. ".") or ("Couldn't save: " .. tostring(why)), 4)
		if ok then
			nameBox.Text = ""
		end
		refreshList()
	end
	U.connect(addButton.MouseButton1Click, saveNew)
	U.connect(nameBox.FocusLost, function(enter)
		U.play(newStroke, { Color = Theme.Border })
		if enter then
			saveNew()
		end
	end)
	refreshList()
	U.refreshConfigList = refreshList
	Library.RefreshConfigList = refreshList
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
