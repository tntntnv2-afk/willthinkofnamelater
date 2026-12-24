function U.buildSettings(Window)
	local tab = Window:AddTab("Settings", "settings", "last")
	local page = tab:AddSubTab("Interface")
	local saved = U.readMenu()
	local built = Theme.Accent
	Library.HidePopups = saved.hidePopups == true
	Library.HideFloat = saved.hideFloat == true
	Library.AutoSave = saved.autosave == true or (saved.autosave == nil and U.autoSaveDefault ~= false)
	if saved.hideOnLoad == true then
		Window.Visible = false
		U.shell.Visible = false
	end
	U.refreshFloat()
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
	local keyRow = menu:_row(22, "Menu key")
	U.text({ Name = "Label", Text = "Menu key", Size = UDim2.new(1, -110, 1, 0), ZIndex = 5, Parent = keyRow })
	local keyButton = U.flatButton(keyRow, "", { Name = "Key", TextSize = 12, FontFace = U.Font.Medium, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(104, 18), ZIndex = 7 })
	local function showKey()
		keyButton.Text = U.keyName(Library.MenuKey)
	end
	U.refreshKeyHint = showKey
	showKey()
	U.connect(keyButton.MouseButton1Click, function()
		if U.cancelCapture then
			U.cancelCapture()
		end
		keyButton.Text = "Press a key"
		U.cancelCapture = showKey
		U.capture = function(key)
			U.cancelCapture = nil
			if key and key.EnumType == Enum.KeyCode then
				Library:SetToggleKey(key)
				U.writeMenu("key", key.Name)
			end
			showKey()
		end
	end)
	local SCALES = { "70%", "80%", "90%", "100%", "110%", "125%", "140%" }
	menu:AddDropdown("__vesper_scale", { Text = "Menu size", Values = SCALES, Default = "100%", Callback = function(value)
		local number = tonumber((tostring(value):gsub("%%", "")))
		if number then
			Library:SetScale(number / 100)
			U.writeMenu("size", number)
		end
	end })
	menu:AddColorPicker("__vesper_accentColor", { Text = "Accent colour", Default = built, Callback = function(color)
		Library:SetAccent(color)
		U.writeMenu("accent", { color.R, color.G, color.B })
		U.writeMenu("accentOn", true)
	end })
	menu:AddToggle("__vesper_watermark", { Text = "Watermark", Default = true, Hint = "The small bar at the top with your fps, ping and time.", Callback = function(on)
		Library:SetWatermark(on)
		U.writeMenu("watermark", on)
	end })
	menu:AddToggle("__vesper_binds", { Text = "Keybind list", Default = false, Hint = "Shows which keybinds are on. Drag it by its title.", Callback = function(on)
		Library:SetKeybindList(on)
		U.writeMenu("binds", on)
	end })
	menu:AddToggle("__vesper_pinned", { Text = "Also show ones that are off", Under = "__vesper_binds", Default = false, Callback = function(on)
		Library:SetKeybindList(Library.KeybindListEnabled, on)
		U.writeMenu("pinned", on)
	end })
	menu:AddToggle("__vesper_hidepopups", { Text = "Hide popups", Default = saved.hidePopups == true, Hint = "Turns off the messages in the bottom right corner.", Callback = function(on)
		Library.HidePopups = on and true or false
		U.writeMenu("hidePopups", Library.HidePopups)
	end })
	menu:AddToggle("__vesper_hideonload", { Text = "Start hidden", Default = saved.hideOnLoad == true, Hint = "The menu stays closed when the script loads. Press the menu key to open it.", Callback = function(on)
		U.writeMenu("hideOnLoad", on and true or false)
	end })
	menu:AddToggle("__vesper_hidefloat", { Text = "Hide menu button", Default = saved.hideFloat == true, Hint = "The round logo button that shows while the menu is closed.", Callback = function(on)
		Library.HideFloat = on and true or false
		U.writeMenu("hideFloat", Library.HideFloat)
		U.refreshFloat()
	end })

	if type(Library.AutoExecute) == "table" then
		local auto = Library.AutoExecute
		local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
		local function code()
			local key
			pcall(function()
				key = genv.script_key or script_key
			end)
			return table.concat({
				"repeat task.wait() until game:IsLoaded()",
				string.format("if game.GameId ~= %d then return end", auto.Universe),
				"local env = (getgenv and getgenv()) or _G",
				string.format("local ok, saved = pcall(function() return game:GetService(\"HttpService\"):JSONDecode(readfile(%q)) end)", Library.Folder .. "/menu.json"),
				"if not ok or saved.autoexec ~= true or env.VesperAutoRan == game.JobId then return end",
				"env.VesperAutoRan = game.JobId",
				type(key) == "string" and key ~= "" and string.format("env.script_key = %q", key) or "",
				string.format("loadstring(game:HttpGet(%q))()", auto.Loader),
			}, "\n")
		end
		local function arm()
			if genv.VesperQueued == game.JobId then
				return true
			end
			local ok = type(queue) == "function" and U.hasFiles() and pcall(queue, code())
			if ok then
				genv.VesperQueued = game.JobId
			end
			return ok
		end
		local box = page:AddLeftGroupbox("Auto Execute")
		box:AddToggle("__vesper_autoexec", { Text = "Auto execute", Default = saved.autoexec == true,
			Hint = "Runs " .. auto.Name .. " again by itself when you change servers or get teleported.", Callback = function(on)
			U.writeMenu("autoexec", on and true or false)
			if on and not arm() then
				Library:Notify("Auto execute", "Your executor can't run scripts after a teleport.", 6)
			end
		end })
		if saved.autoexec == true then
			arm()
		end
	end

	local configs = page:AddRightGroupbox("Configs")
	configs:AddToggle("__vesper_autosave", { Text = "Remember my settings", Default = Library.AutoSave,
		Hint = "Saves every change by itself and loads it next time. A starred config loads instead if you have one.", Callback = function(on)
		Library.AutoSave = on and true or false
		U.writeMenu("autosave", Library.AutoSave)
		if on then
			U.touched()
		end
	end })
	local newRow = configs:_row(24, "New config")
	local newField, newStroke = U.field(newRow, 1, 22)
	newField.Size = UDim2.new(1, -64, 0, 22)
	local nameBox = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = "New config name",
		FontFace = U.Font.Medium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(1, -14, 1, 0),
		ZIndex = 6,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
		Parent = newField,
	})
	local addButton = U.flatButton(newRow, "Save", { Name = "Add", TextSize = 13, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(58, 22) })
	U.connect(nameBox.Focused, function()
		U.paint(newStroke, { Color = "Accent" })
	end)

	local listRow = configs:_row(0, nil, true)
	local list = U.new("Frame", {
		Name = "Configs",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = listRow,
	}, { U.list(3) })
	local hint = configs:AddLabel("")
	local refreshList

	local function configRow(name, order, starred)
		local active = Library.ActiveConfig == name
		local card = U.new("TextButton", {
			Name = "Config",
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 26),
			LayoutOrder = order,
			ZIndex = 5,
			Theme = { BackgroundColor3 = "Element" },
			Parent = list,
		}, { U.corner(3), U.stroke(active and "Accent" or "Border") })
		U.hover(card, card, "Element", "ElementHover")
		local starButton, star = U.iconButton(card, "star", UDim2.new(0, 25, 0.5, 0), function()
			Library:SetAutoload(starred and "" or name)
			refreshList()
		end)
		U.paint(star, { ImageColor3 = starred and "Warn" or "DimText" })
		U.hint(starButton, starred and "Loads on start. Click to stop." or "Load this one on start")
		local title = U.text({
			Name = "Name",
			Text = name,
			TextSize = 13,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -86, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 6,
			Theme = { TextColor3 = active and "Text" or "SubText" },
			Parent = card,
		})
		local saveButton = U.iconButton(card, "save", UDim2.new(1, -27, 0.5, 0), function()
			local ok, why = Library:SaveConfig(name)
			Library:Notify("Configs", ok and ("Saved over " .. name .. ".") or ("Couldn't save: " .. tostring(why)), 4)
			refreshList()
		end)
		U.hint(saveButton, "Save my settings over this one")
		local armed = 0
		local trashButton, trash
		trashButton, trash = U.iconButton(card, "trash-2", UDim2.new(1, -3, 0.5, 0), function()
			if os.clock() - armed < 2.5 then
				Library:DeleteConfig(name)
				refreshList()
				return
			end
			armed = os.clock()
			local mine = armed
			U.paint(trash, { ImageColor3 = "Bad" })
			title.Text = "Click again to delete"
			task.delay(2.5, function()
				if armed == mine and card.Parent then
					U.paint(trash, { ImageColor3 = "SubText" })
					title.Text = name
				end
			end)
		end)
		U.connect(card.MouseButton1Click, function()
			local ok, why = Library:LoadConfig(name)
			Library:Notify("Configs", ok and ("Loaded " .. name .. ".") or ("Couldn't load " .. name .. ": " .. tostring(why)), 4)
			refreshList()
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
		hint:SetText(#names == 0 and "No configs yet. Name one above to keep your current settings."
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
		U.paint(newStroke, { Color = "Border" })
		if enter then
			saveNew()
		end
	end)
	refreshList()
	if U.showPerformance ~= false then
		U.buildPerformance(tab, saved)
	end
	U.refreshConfigList = refreshList
	Library.RefreshConfigList = refreshList

	task.defer(function()
		if saved.key then
			Library:SetToggleKey(saved.key)
		end
		if tonumber(saved.size) and table.find(SCALES, tostring(saved.size) .. "%") then
			Options.__vesper_scale:SetValue(tostring(saved.size) .. "%")
			Library:SetScale(saved.size / 100)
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
		if saved.accentOn == true and type(saved.accent) == "table" and tonumber(saved.accent[1]) then
			Options.__vesper_accentColor:SetValue(Color3.new(saved.accent[1], saved.accent[2], saved.accent[3]))
		end
	end)
end
