function U.hover(button, target, normalKey, hoverKey, property)
	property = property or "BackgroundColor3"
	U.connect(button.MouseEnter, function()
		U.tween(target, { [property] = Theme[hoverKey] }, 0.08)
	end)
	U.connect(button.MouseLeave, function()
		U.tween(target, { [property] = Theme[normalKey] }, 0.1)
	end)
end

function U.press()
end

function U.shade()
end

function U.ripple()
end

do
	local tip, label, token = nil, nil, 0
	function U.hideHint()
		token += 1
		if tip then
			tip.Visible = false
		end
	end
	local function show(text)
		local layer = U.gui
		if not layer or not layer.Parent then
			return
		end
		if not tip then
			tip = U.new("Frame", {
				Name = "Hint",
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 90,
				Theme = { BackgroundColor3 = "Popup" },
				Parent = layer,
			}, { U.corner(3), U.stroke("BorderLight") })
			label = U.text({
				Name = "Text",
				TextSize = 13,
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.fromOffset(8, 5),
				ZIndex = 91,
				Theme = { TextColor3 = "SubText" },
				Parent = tip,
			})
		end
		local width, height = 240, 16
		local ok, bounds = pcall(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text = text
			params.Size = 13
			params.Font = U.Font.Medium
			params.Width = 240
			return TextService:GetTextBoundsAsync(params)
		end)
		if ok and bounds and bounds.X > 0 then
			width, height = math.ceil(bounds.X) + 1, math.ceil(bounds.Y)
		end
		label.Text = text
		label.Size = UDim2.fromOffset(width, height + 2)
		tip.Size = UDim2.fromOffset(width + 16, height + 12)
		return width + 16, height + 12
	end
	function U.hint(target, text)
		if type(text) ~= "string" or text == "" then
			return
		end
		U.connect(target.MouseEnter, function()
			token += 1
			local mine = token
			task.delay(0.45, function()
				if token ~= mine or Library.Unloaded or not target.Parent then
					return
				end
				local width, height = show(text)
				if not width or token ~= mine then
					return
				end
				local mouse, view = UserInputService:GetMouseLocation(), U.gui.AbsoluteSize
				local y = mouse.Y + 18
				if y + height > view.Y - 4 then
					y = mouse.Y - height - 8
				end
				tip.Position = UDim2.fromOffset(math.clamp(mouse.X + 12, 4, math.max(4, view.X - width - 4)), y)
				tip.Visible = true
			end)
		end)
		U.connect(target.MouseLeave, U.hideHint)
	end
end

local TOPBAR, FOOTER = 34, 42

function U.iconButton(parent, iconName, position, onClick)
	local button = U.new("TextButton", {
		Name = iconName,
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = position,
		Size = UDim2.fromOffset(22, 22),
		ZIndex = 6,
		Theme = { BackgroundColor3 = "ElementHover" },
		Parent = parent,
	}, { U.corner(3) })
	local glyph = U.icon(button, iconName, 14, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 7 })
	U.connect(button.MouseEnter, function()
		button.BackgroundTransparency = 0
		glyph.ImageColor3 = Theme.Text
	end)
	U.connect(button.MouseLeave, function()
		button.BackgroundTransparency = 1
		glyph.ImageColor3 = Theme[U.painted[glyph].ImageColor3]
	end)
	U.connect(button.MouseButton1Click, function()
		U.fire(onClick)
	end)
	return button, glyph
end

function U.flatButton(parent, name, props)
	local button = U.new("TextButton", {
		Name = "Button",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		FontFace = U.Font.Semi,
		TextSize = 14,
		Text = name,
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = parent,
	}, { U.corner(3), U.stroke("Border") })
	for key, value in pairs(props or {}) do
		button[key] = value
	end
	U.hover(button, button, "Element", "ElementHover")
	return button
end

function Library:CreateWindow(info)
	info = info or {}
	if U.window then
		return U.window
	end
	local width, height = tonumber(info.Width) or 760, tonumber(info.Height) or 560
	Library.Name = tostring(info.Name or info.Title or Library.Name)
	if info.Folder then
		Library:SetFolder(info.Folder)
	end
	if type(info.AutoExecute) == "table" then
		Library.AutoExecute = info.AutoExecute
	end
	U.autoSaveDefault = info.AutoSave ~= false
	U.showPerformance = info.Performance ~= false
	local saved = U.readMenu()

	local gui = U.new("ScreenGui", {
		Name = "Vesper",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	pcall(function()
		if type(protectgui) == "function" then
			protectgui(gui)
		elseif syn and type(syn.protect_gui) == "function" then
			syn.protect_gui(gui)
		end
	end)
	gui.Parent = U.guiParent()
	Library.ScreenGui = gui
	U.gui = gui

	local shell = U.new("Frame", {
		Name = "Shell",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, height),
		Parent = gui,
	})
	local place = type(saved.window) == "table" and saved.window or {}
	if tonumber(place.w) and tonumber(place.h) then
		shell.Size = UDim2.fromOffset(math.clamp(place.w, 600, 1600), math.clamp(place.h, 340, 1200))
	end
	if tonumber(place.x) and tonumber(place.y) then
		shell.Position = UDim2.new(0.5, place.x, 0.5, place.y)
	end
	local scale = U.new("UIScale", { Scale = Library.Scale, Parent = shell })
	U.shell, U.shellScale = shell, scale
	local main = U.new("Frame", {
		Name = "Main",
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
		Theme = { BackgroundColor3 = "Background" },
		Parent = shell,
	}, { U.corner(4), U.stroke("Border") })
	U.main = main
	U.new("TextButton", {
		Name = "Sink",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Parent = main,
	})

	local top = U.new("TextButton", {
		Name = "Top",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TOPBAR),
		ZIndex = 3,
		Parent = main,
	})
	U.logo(top, 24, { Position = UDim2.new(0, 8, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 4 })
	local nameWidth = U.textWidth(Library.Name, 16, U.Font.Bold)
	local nameLabel = U.text({
		Name = "Title",
		Text = Library.Name,
		FontFace = U.Font.Bold,
		TextSize = 16,
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(0, nameWidth + 4, 1, -1),
		ZIndex = 4,
		Parent = top,
	})
	local tabRow = U.new("ScrollingFrame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Position = UDim2.fromOffset(nameWidth + 52, 6),
		Size = UDim2.new(1, -nameWidth - 52 - 190, 1, -6),
		ZIndex = 4,
		Parent = top,
	}, { U.list(2, true) })
	U.new("Frame", { Name = "Rule", BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), ZIndex = 5,
		Theme = { BackgroundColor3 = "AccentSoft" }, Parent = top })

	local search = U.new("Frame", {
		Name = "Search",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -34, 0.5, -1),
		Size = UDim2.fromOffset(150, 22),
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Element" },
		Parent = top,
	}, { U.corner(3) })
	local searchStroke = U.stroke("Border")
	searchStroke.Parent = search
	U.icon(search, "search", 12, { Position = UDim2.new(0, 7, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5,
		Theme = { ImageColor3 = "DimText" } })
	local searchBox = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = "Search",
		FontFace = U.Font.Medium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.new(1, -30, 1, 0),
		ZIndex = 5,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
		Parent = search,
	})
	U.connect(searchBox.Focused, function()
		U.paint(searchStroke, { Color = "Accent" })
	end)
	U.connect(searchBox.FocusLost, function()
		U.paint(searchStroke, { Color = "Border" })
	end)

	local pages = U.new("Frame", {
		Name = "Pages",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(0, TOPBAR),
		Size = UDim2.new(1, 0, 1, -TOPBAR - FOOTER),
		ZIndex = 3,
		Parent = main,
	})
	local popups = U.new("Frame", {
		Name = "Popups",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 50,
		Parent = gui,
	})
	U.popupLayer = popups

	local Window = { Tabs = {}, Visible = true, Width = width, Height = height }
	U.window = Window
	Library.Window = Window

	function Library:SetStatus()
	end
	function Library:SetTitle(text)
		Library.Name = tostring(text)
		nameLabel.Text = Library.Name
		if U.refreshWatermark then
			U.refreshWatermark(true)
		end
	end
	function U.refreshKeyHint()
	end
	local waiting = nil
	if info.IntroHold then
		waiting = U.new("TextLabel", {
			Name = "Loading",
			BorderSizePixel = 0,
			FontFace = U.Font.Medium,
			TextSize = 15,
			Text = "Loading",
			Size = UDim2.fromScale(1, 1),
			ZIndex = 15,
			Theme = { BackgroundColor3 = "Background", TextColor3 = "SubText" },
			Parent = pages,
		})
	end
	function Window:EndIntro(message)
		if not waiting then
			if message then
				Library:Notify(Library.Name, tostring(message), 8)
			end
		elseif message then
			waiting.Text = tostring(message)
			U.paint(waiting, { BackgroundColor3 = "Background", TextColor3 = "Text" })
		else
			waiting:Destroy()
			waiting = nil
		end
	end

	function Window:SelectSub(sub)
		local tab = sub.Tab
		if Window.Current ~= tab then
			Window:SelectTab(tab, sub)
			return
		end
		U.closePopups()
		tab.Current = sub
		for _, other in ipairs(tab.Subs) do
			local on = other == sub
			other.Page.Visible = on
			U.paint(other.Button, { TextColor3 = on and "Text" or "DimText", BackgroundColor3 = on and "Selected" or "Section" })
			U.paint(other.Stroke, { Color = on and "AccentSoft" or "Border" })
		end
	end

	function Window:SelectTab(tab, wantSub)
		U.closePopups()
		Window.Current = tab
		for _, other in ipairs(Window.Tabs) do
			local on = other == tab
			other.Holder.Visible = on
			for _, sub in ipairs(other.Subs) do
				sub.Page.Visible = on and sub == (wantSub or other.Current or other.Subs[1])
			end
			if other.Button then
				U.paint(other.Button, { BackgroundColor3 = on and "Selected" or "Background", TextColor3 = on and "Text" or "SubText" })
			end
		end
		local sub = wantSub or tab.Current or tab.Subs[1]
		if sub then
			Window:SelectSub(sub)
		end
	end

	function Window:AddTab(name, _, hidden)
		name = tostring(name)
		local last = hidden == "last"
		local tab = { Name = name, Subs = {}, Hidden = hidden == true, Window = Window }
		tab.Holder = U.new("Frame", { Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 3, Parent = pages })
		tab.Strip = U.new("Frame", { Name = "Strip", BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 22),
			Visible = false, ZIndex = 4, Parent = tab.Holder })
		if not tab.Hidden then
			local button = U.new("TextButton", {
				Name = name,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				FontFace = U.Font.Semi,
				TextSize = 14,
				Text = name,
				Size = UDim2.new(0, U.textWidth(name, 14, U.Font.Semi) + 22, 0, TOPBAR - 7),
				LayoutOrder = last and 1000 or #Window.Tabs + 1,
				ZIndex = 5,
				Theme = { BackgroundColor3 = "Background", TextColor3 = "SubText" },
				Parent = tabRow,
			}, { U.corner(3) })
			tab.Button = button
			U.connect(button.MouseButton1Click, function()
				Window:SelectTab(tab)
			end)
			U.connect(button.MouseEnter, function()
				button.TextColor3 = Theme.Text
			end)
			U.connect(button.MouseLeave, function()
				button.TextColor3 = Theme[Window.Current == tab and "Text" or "SubText"]
			end)
		end
		table.insert(Window.Tabs, tab)

		function tab:AddSubTab(subName, oneColumn)
			local sub = { Name = tostring(subName), Tab = tab, OneColumn = oneColumn == true, Sections = {} }
			table.insert(tab.Subs, sub)
			sub.Button = U.new("TextButton", {
				Name = sub.Name,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				FontFace = U.Font.Medium,
				TextSize = 13,
				Text = sub.Name,
				ZIndex = 5,
				Theme = { BackgroundColor3 = "Section", TextColor3 = "DimText" },
				Parent = tab.Strip,
			}, { U.corner(3) })
			sub.Stroke = U.stroke("Border")
			sub.Stroke.Parent = sub.Button
			U.connect(sub.Button.MouseButton1Click, function()
				Window:SelectSub(sub)
			end)
			local page = U.new("ScrollingFrame", {
				Name = sub.Name,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Visible = false,
				ZIndex = 3,
				Theme = { ScrollBarImageColor3 = "Accent" },
				Parent = tab.Holder,
			}, { U.pad(8, 0, 8, 0) })
			sub.Page = page
			U.connect(page:GetPropertyChangedSignal("CanvasPosition"), function()
				U.hideHint()
				if next(U.popups) then
					U.closePopups()
				end
			end)
			local many = #tab.Subs > 1
			tab.Strip.Visible = many
			for index, other in ipairs(tab.Subs) do
				other.Button.Position = UDim2.new((index - 1) / #tab.Subs, index > 1 and 3 or 0, 0, 0)
				other.Button.Size = UDim2.new(1 / #tab.Subs, (index == 1 or index == #tab.Subs) and -3 or -6, 1, 0)
				other.Page.Position = UDim2.fromOffset(0, many and 30 or 0)
				other.Page.Size = UDim2.new(1, 0, 1, many and -30 or 0)
			end
			local columns = U.new("Frame", {
				Name = "Columns",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -16, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
				Parent = page,
			})
			sub.Left = U.new("Frame", {
				Name = "Left",
				BackgroundTransparency = 1,
				Size = sub.OneColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -4, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
				Parent = columns,
			}, { U.list(8) })
			sub.Right = sub.OneColumn and sub.Left or U.new("Frame", {
				Name = "Right",
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 4, 0, 0),
				Size = UDim2.new(0.5, -4, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
				Parent = columns,
			}, { U.list(8) })
			local api = { Sub = sub }
			function api:AddLeftGroupbox(groupTitle, groupIcon)
				return U.section(sub, sub.Left, groupTitle, groupIcon)
			end
			function api:AddRightGroupbox(groupTitle, groupIcon)
				return U.section(sub, sub.Right, groupTitle, groupIcon)
			end
			function api:Select()
				Window:SelectSub(sub)
			end
			if Window.Current == tab then
				Window:SelectSub(tab.Current or sub)
			elseif not Window.Current and not hidden then
				Window:SelectTab(tab)
			end
			return api
		end
		function tab:Select()
			Window:SelectTab(tab)
		end
		if not Window.Current and not hidden then
			Window:SelectTab(tab)
		end
		return tab
	end

	local function remember()
		U.writeMenu("window", { w = shell.Size.X.Offset, h = shell.Size.Y.Offset, x = shell.Position.X.Offset, y = shell.Position.Y.Offset })
	end
	do
		local origin, start
		U.drag(top, function(position)
			if origin then
				local delta = position - start
				shell.Position = UDim2.new(0.5, math.floor(origin.X.Offset + delta.X), 0.5, math.floor(origin.Y.Offset + delta.Y))
			end
		end, function(input)
			U.closePopups()
			origin, start = shell.Position, input.Position
		end, function()
			origin = nil
			remember()
		end)
		local grip = U.new("TextButton", {
			Name = "Grip",
			AutoButtonColor = false,
			Text = "",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(16, 16),
			ZIndex = 12,
			Parent = main,
		})
		for index, length in ipairs({ 11, 5 }) do
			U.new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(8 + index * 2 - 1, 8 + index * 2 - 1),
				Size = UDim2.fromOffset(length, 1), Rotation = -45, ZIndex = 13, Theme = { BackgroundColor3 = "DimText" }, Parent = grip })
		end
		U.hint(grip, "Drag to resize")
		local size, at, from
		U.drag(grip, function(position)
			if size then
				local delta = position - from
				local w = math.clamp(math.floor(size.X.Offset + delta.X / Library.Scale), 600, 1600)
				local h = math.clamp(math.floor(size.Y.Offset + delta.Y / Library.Scale), 340, 1200)
				shell.Size = UDim2.fromOffset(w, h)
				shell.Position = UDim2.new(0.5, at.X.Offset + (w - size.X.Offset) * Library.Scale / 2, 0.5, at.Y.Offset + (h - size.Y.Offset) * Library.Scale / 2)
			end
		end, function(input)
			U.closePopups()
			size, at, from = shell.Size, shell.Position, input.Position
		end, function()
			size = nil
			remember()
		end)
	end

	function Library:SetVisible(visible)
		visible = visible and true or false
		if Window.Visible == visible then
			return
		end
		Window.Visible = visible
		U.closePopups()
		U.hideHint()
		shell.Visible = visible
		if U.refreshFloat then
			U.refreshFloat()
		end
	end
	function Library:Toggle()
		Library:SetVisible(not Window.Visible)
	end

	U.iconButton(top, "x", UDim2.new(1, -7, 0.5, -1), function()
		Library:SetVisible(false)
		if not U.toldClose then
			U.toldClose = true
			Library:Notify(Library.Name, "Hidden. Press " .. U.keyName(Library.MenuKey) .. " to open the menu again.", 5)
		end
	end)

	U.searchBox = searchBox
	U.connect(searchBox:GetPropertyChangedSignal("Text"), function()
		if U.runSearch then
			U.runSearch(searchBox.Text, search)
		end
	end)

	local bottom = U.new("Frame", {
		Name = "Bottom",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 1, -FOOTER + 4),
		Size = UDim2.new(1, -16, 0, 30),
		ZIndex = 4,
		Parent = main,
	})
	local reset = U.flatButton(bottom, "Reset settings", { Size = UDim2.new(0.5, -4, 1, 0) })
	U.hint(reset, "Puts every setting back to normal. Your keybinds stay.")
	local armed = 0
	U.connect(reset.MouseButton1Click, function()
		if os.clock() - armed < 2.5 then
			armed = 0
			reset.Text = "Reset settings"
			Library:ResetSettings()
			return
		end
		armed = os.clock()
		local mine = armed
		reset.Text = "Click again to reset"
		task.delay(2.5, function()
			if armed == mine and reset.Parent then
				reset.Text = "Reset settings"
			end
		end)
	end)
	local unload = U.flatButton(bottom, "Unload", { Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0) })
	U.connect(unload.MouseButton1Click, function()
		Library:Unload()
	end)

	if U.buildExtras then
		U.buildExtras(gui)
	end
	if U.buildSettings then
		U.buildSettings(Window)
	end

	task.defer(function()
		local camera = workspace.CurrentCamera
		local view = camera and camera.ViewportSize
		if not view or view.X <= 0 then
			return
		end
		local w, h = shell.Size.X.Offset, shell.Size.Y.Offset
		if view.X < w * Library.Scale + 20 or view.Y < h * Library.Scale + 20 then
			Library:SetScale(math.clamp(math.min((view.X - 20) / w, (view.Y - 20) / h), 0.45, Library.Scale))
		end
		local x, y = shell.Position.X.Offset, shell.Position.Y.Offset
		local reachX, reachY = view.X / 2 - 60, view.Y / 2 - 20
		if math.abs(x) - w * Library.Scale / 2 > reachX or y - h * Library.Scale / 2 > reachY or y - h * Library.Scale / 2 < -view.Y / 2 then
			shell.Position = UDim2.fromScale(0.5, 0.5)
		end
	end)
	return Window
end

function Library:SetScale(value)
	value = math.clamp(tonumber(value) or 1, 0.45, 1.6)
	Library.Scale = value
	if U.shellScale then
		U.shellScale.Scale = value
	end
end

function Library:SetToggleKey(key)
	local resolved = U.keyOf(key)
	if resolved and resolved.EnumType == Enum.KeyCode then
		Library.MenuKey = resolved
		if U.refreshKeyHint then
			U.refreshKeyHint()
		end
	end
end
