do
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
	local function pathOf(name)
		return dir() .. "/" .. name .. ".json"
	end
	local function userId()
		local player = game:GetService("Players").LocalPlayer
		return tostring(player and player.UserId or 0)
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
	function Library:SaveConfig(name)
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
			U.ensureFolder(dir())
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
		Library.ActiveConfig = name
		refresh()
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
			if name then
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
	function Library:LoadAutoload()
		local name = Library:GetAutoload()
		if name == "" then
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
			local ok, why = Library:LoadConfig(name)
			Library:Notify("Configs", ok and ("Loaded " .. name .. ".") or ("Couldn't load " .. name .. ": " .. tostring(why)), 4)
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
