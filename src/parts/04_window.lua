local SIDEBAR = 204
local TOPBAR = 58
local CRUMBS = 34
local TAB_TOP = 116
local TAB_PITCH = 40

function U.buildGrid(parent, width, height)
	local gw, gh = width + 320, height + 260
	local grid = U.new("Frame", {
		Name = "Grid",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(gw, gh),
		ZIndex = 0,
		Parent = parent,
	})
	local function line(x, y, vertical, alpha)
		local frame = U.new("Frame", {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1 - 0.04 * alpha,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(x, y),
			Size = vertical and UDim2.new(0, 1, 1, 0) or UDim2.new(1, 0, 0, 1),
			ZIndex = 0,
			Parent = grid,
		})
		U.new("UIGradient", {
			Rotation = vertical and 90 or 0,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = frame,
		})
	end
	for x = 0, gw, 40 do
		local alpha = math.clamp(1 - math.abs((x - gw / 2) / (gw / 2)), 0, 1)
		if alpha > 0.05 then
			line(x, 0, true, alpha)
		end
	end
	for y = 0, gh, 40 do
		local alpha = math.clamp(1 - math.abs((y - gh / 2) / (gh / 2)), 0, 1)
		if alpha > 0.05 then
			line(0, y, false, alpha)
		end
	end
	return grid
end

function U.iconButton(parent, iconName, position, onClick)
	local button = U.new("TextButton", {
		Name = iconName,
		AutoButtonColor = false,
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = position,
		Size = UDim2.fromOffset(32, 32),
		BorderSizePixel = 0,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = parent,
	}, { U.corner(9), U.stroke("Border") })
	local glyph = U.icon(button, iconName, 16, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2 })
	U.connect(button.MouseEnter, function()
		U.play(button, { BackgroundColor3 = Theme.ElementHover })
		U.play(glyph, { ImageColor3 = Theme.Text })
	end)
	U.connect(button.MouseLeave, function()
		U.play(button, { BackgroundColor3 = Theme.ElementAlt })
		U.play(glyph, { ImageColor3 = Theme.SubText })
	end)
	U.press(button, 0.93)
	U.connect(button.MouseButton1Click, function()
		U.fire(onClick)
	end)
	return button, glyph
end

function Library:CreateWindow(info)
	info = info or {}
	if U.window then
		return U.window
	end
	local width, height = tonumber(info.Width) or 860, tonumber(info.Height) or 560
	local title = tostring(info.Name or info.Title or Library.Name)
	Library.Name = title
	pcall(function()
		if type(info.LogoFile) == "string" and U.hasFiles() and isfile(info.LogoFile) then
			local getAsset = getcustomasset or getsynasset
			if type(getAsset) == "function" then
				Library.LogoImage = getAsset(info.LogoFile)
			end
		end
	end)
	if type(info.Logo) == "string" and info.Logo ~= "" then
		Library.LogoImage = info.Logo
	end
	Library.logo = Library.LogoImage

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
	local scale = U.new("UIScale", { Scale = Library.Scale, Parent = shell })
	U.shell, U.shellScale = shell, scale
	local main = U.new("Frame", {
		Name = "Main",
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
		Theme = { BackgroundColor3 = "Background" },
		Parent = shell,
	}, { U.corner(14), U.stroke("Border") })
	U.shade(main, Color3.new(1, 1, 1), Color3.fromRGB(208, 206, 200))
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

	local sky = U.new("Frame", {
		Name = "Sky",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.new(1, -8, 1, -8),
		ZIndex = 19,
		Parent = main,
	})
	if info.Stars ~= false then
		U.starfield(sky, tonumber(info.Stars) or 26, nil, function()
			return shell.Visible and Library.Stars ~= false
		end, { Glow = 0.5, Rise = 1.3, Burst = 3 })
	end

	local rim = U.new("Frame", {
		Name = "Rim",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 20,
		Parent = main,
	}, { U.corner(14) })
	local rimStroke = U.new("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = 1.5,
		Theme = { Color = "Accent" },
		Parent = rim,
	})
	local rimGradient = U.new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.38, 1), NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.62, 1), NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = rimStroke,
	})

	local sidebar = U.new("Frame", {
		Name = "Sidebar",
		BorderSizePixel = 0,
		Size = UDim2.new(0, SIDEBAR, 1, 0),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = main,
	}, { U.corner(14) })
	U.new("Frame", {
		Name = "Square",
		BorderSizePixel = 0,
		Position = UDim2.new(1, -16, 0, 0),
		Size = UDim2.new(0, 16, 1, 0),
		ZIndex = 2,
		Theme = { BackgroundColor3 = "Sidebar" },
		Parent = sidebar,
	})
	U.new("Frame", {
		Name = "Edge",
		BorderSizePixel = 0,
		Position = UDim2.new(1, -1, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Line" },
		Parent = sidebar,
	})

	local header = U.new("Frame", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TOPBAR),
		ZIndex = 3,
		Parent = sidebar,
	})
	local badge = U.new("Frame", {
		Name = "Badge",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.fromOffset(34, 34),
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Element" },
		Parent = header,
	}, { U.corner(10), U.stroke("Border") })
	U.shade(badge, Color3.new(1, 1, 1), Color3.fromRGB(186, 184, 178))
	U.logo(badge, 22, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5 })
	local nameLabel = U.text({
		Name = "Title",
		Text = title,
		FontFace = U.Font.Bold,
		TextSize = 18,
		Position = UDim2.fromOffset(58, 11),
		Size = UDim2.new(1, -66, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = header,
	})
	local tagLabel = U.text({
		Name = "Tag",
		Text = tostring(info.Tag or info.SubTitle or ("v" .. Library.Version)),
		TextSize = 12,
		Position = UDim2.fromOffset(58, 30),
		Size = UDim2.new(1, -66, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Theme = { TextColor3 = "DimText" },
		Parent = header,
	})

	local search = U.new("Frame", {
		Name = "Search",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, TOPBAR + 6),
		Size = UDim2.new(1, -25, 0, 34),
		ZIndex = 3,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = sidebar,
	}, { U.corner(9) })
	local searchStroke = U.stroke("Border")
	searchStroke.Parent = search
	local searchIcon = U.icon(search, "search", 15, { Position = UDim2.new(0, 11, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 4,
		Theme = { ImageColor3 = "DimText" } })
	local searchBox = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = "Search",
		FontFace = U.Font.Medium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -42, 1, 0),
		ZIndex = 4,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
		Parent = search,
	})
	U.connect(searchBox.Focused, function()
		U.play(searchStroke, { Color = Theme.Accent })
		U.play(searchIcon, { ImageColor3 = Theme.Accent })
	end)
	U.connect(searchBox.FocusLost, function()
		U.play(searchStroke, { Color = Theme.Border })
		U.play(searchIcon, { ImageColor3 = Theme.DimText })
	end)

	local tabList = U.new("ScrollingFrame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, TAB_TOP),
		Size = UDim2.new(1, -1, 1, -(TAB_TOP + 44)),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 3,
		Parent = sidebar,
	})
	local tabGlow = U.new("Frame", {
		Name = "Active",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(10, 2),
		Size = UDim2.new(1, -20, 0, TAB_PITCH - 4),
		Visible = false,
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Selected" },
		Parent = tabList,
	}, { U.corner(9), U.stroke("Border") })
	U.shade(tabGlow, Color3.new(1, 1, 1), Color3.fromRGB(212, 210, 204), 0)
	U.new("Frame", {
		Name = "Bar",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -1, 0.5, 0),
		Size = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = tabGlow,
	}, { U.corner(2) })

	local footer = U.new("Frame", {
		Name = "Footer",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, -1, 0, 40),
		ZIndex = 3,
		Parent = sidebar,
	})
	U.new("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), ZIndex = 3, Theme = { BackgroundColor3 = "Line" }, Parent = footer })
	local statusDot = U.new("Frame", {
		Name = "Dot",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		Visible = false,
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Good" },
		Parent = footer,
	}, { U.corner(3) })
	local statusGlow = U.new("UIStroke", { Thickness = 2, Transparency = 0.65, Theme = { Color = "Good" }, Parent = statusDot })
	local pulse = TweenService:Create(statusGlow, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.92, Thickness = 3.5 })
	pulse:Play()
	table.insert(U.loops, pulse)
	local statusLabel = U.text({
		Name = "Status",
		Text = "",
		Visible = false,
		TextSize = 12,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -112, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Theme = { TextColor3 = "DimText" },
		Parent = footer,
	})
	local keyChip = U.new("Frame", {
		Name = "Key",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 4,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = footer,
	}, { U.corner(6), U.stroke("Border"), U.pad(0, 8, 0, 8) })
	local keyHint = U.text({
		Name = "Text",
		TextSize = 12,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		ZIndex = 5,
		Theme = { TextColor3 = "SubText" },
		Parent = keyChip,
	})
	function U.refreshKeyHint()
		keyHint.Text = U.keyName(Library.MenuKey, true)
	end
	U.refreshKeyHint()

	local top = U.new("Frame", {
		Name = "Top",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(SIDEBAR, 0),
		Size = UDim2.new(1, -SIDEBAR, 0, TOPBAR),
		ZIndex = 3,
		Parent = main,
	})
	U.new("Frame", { Name = "Rule", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1), ZIndex = 3, Theme = { BackgroundColor3 = "Line" }, Parent = top })
	local dragHandle = U.new("TextButton", {
		Name = "Drag",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TOPBAR),
		ZIndex = 2,
		Parent = main,
	})
	local pills = U.new("ScrollingFrame", {
		Name = "Pills",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(16, 11),
		Size = UDim2.new(1, -16 - 96, 0, 36),
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ZIndex = 4,
		Parent = top,
	})
	local track = U.new("Frame", {
		Name = "Track",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.fromOffset(10, 34),
		Visible = false,
		ZIndex = 4,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = pills,
	}, { U.corner(10), U.stroke("Border") })
	local indicator = U.new("Frame", {
		Name = "Indicator",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(10, 26),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "AccentSoft" },
		Parent = track,
	}, { U.corner(7) })
	U.shade(indicator, Color3.new(1, 1, 1), Color3.fromRGB(191, 189, 183))

	local crumbs = U.new("Frame", {
		Name = "Crumbs",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(SIDEBAR + 18, TOPBAR + 2),
		Size = UDim2.new(1, -SIDEBAR - 36, 0, CRUMBS),
		ZIndex = 3,
		Parent = main,
	}, { U.list(7, true, { VerticalAlignment = Enum.VerticalAlignment.Center }) })
	local crumbIcon = U.icon(crumbs, "circle", 14, { LayoutOrder = 0, ZIndex = 4, Theme = { ImageColor3 = "Accent" } })
	local crumbTab = U.text({ Name = "Tab", TextSize = 13, FontFace = U.Font.Semi, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 1, ZIndex = 4, Parent = crumbs })
	local crumbArrow = U.icon(crumbs, "chevron-right", 12, { LayoutOrder = 2, ZIndex = 4, Theme = { ImageColor3 = "DimText" } })
	local crumbSub = U.text({ Name = "Sub", TextSize = 13, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
		LayoutOrder = 3, ZIndex = 4, Theme = { TextColor3 = "SubText" }, Parent = crumbs })

	local pages = U.new("Frame", {
		Name = "Pages",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(SIDEBAR, TOPBAR + CRUMBS + 2),
		Size = UDim2.new(1, -SIDEBAR, 1, -(TOPBAR + CRUMBS + 2) - 6),
		ZIndex = 3,
		Parent = main,
	})
	local cover = U.new("Frame", {
		Name = "Cover",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
		Theme = { BackgroundColor3 = "Background" },
		Parent = pages,
	})
	local function reveal(page)
		cover.BackgroundTransparency = 0.05
		U.play(cover, { BackgroundTransparency = 1 }, U.Ease.Smooth)
		page.Position = UDim2.fromOffset(0, 12)
		U.play(page, { Position = UDim2.new() }, U.Ease.Smooth)
	end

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

	function Library:SetStatus(text, state)
		statusLabel.Text = tostring(text or "")
		statusLabel.Visible = statusLabel.Text ~= ""
		statusDot.Visible = statusLabel.Visible
		local key = state == "bad" and "Bad" or state == "warn" and "Warn" or "Good"
		U.paint(statusDot, { BackgroundColor3 = key })
		U.paint(statusGlow, { Color = key })
	end
	function Library:SetTitle(text, tag)
		Library.Name = tostring(text)
		nameLabel.Text = Library.Name
		if tag ~= nil then
			tagLabel.Text = tostring(tag)
		end
		if U.refreshWatermark then
			U.refreshWatermark(true)
		end
	end

	local function layoutPills(tab)
		for _, child in ipairs(track:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		local x = 4
		for _, sub in ipairs(tab.Subs) do
			local w = U.textWidth(sub.Name, 14, U.Font.Medium) + 28
			local button = U.new("TextButton", {
				Name = sub.Name,
				AutoButtonColor = false,
				Text = "",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(x, 4),
				Size = UDim2.fromOffset(w, 26),
				ZIndex = 6,
				Parent = track,
			})
			local label = U.text({
				Name = "Label",
				Text = sub.Name,
				TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 7,
				Theme = { TextColor3 = "SubText" },
				Parent = button,
			})
			sub.Pill = { x = x, w = w, label = label, button = button }
			U.connect(button.MouseButton1Click, function()
				Window:SelectSub(sub)
			end)
			U.connect(button.MouseEnter, function()
				if tab.Current ~= sub then
					U.play(label, { TextColor3 = Theme.Text })
				end
			end)
			U.connect(button.MouseLeave, function()
				if tab.Current ~= sub then
					U.play(label, { TextColor3 = Theme.SubText })
				end
			end)
			x += w + 2
		end
		local total = x + 2
		track.Size = UDim2.fromOffset(total, 34)
		track.Visible = #tab.Subs > 0
		pills.CanvasSize = UDim2.fromOffset(total + 2, 0)
	end

	local function placeIndicator(tab, instant)
		local sub = tab.Current
		if not (sub and sub.Pill) then
			return
		end
		for _, other in ipairs(tab.Subs) do
			local pill = other.Pill
			if pill then
				local on = other == sub
				U.paint(pill.label, { TextColor3 = on and "OnAccent" or "SubText" })
				pill.label.FontFace = on and U.Font.Semi or U.Font.Medium
			end
		end
		local goal = { Position = UDim2.fromOffset(sub.Pill.x, 4), Size = UDim2.fromOffset(sub.Pill.w, 26) }
		if instant then
			indicator.Position, indicator.Size = goal.Position, goal.Size
		else
			U.play(indicator, goal, U.Ease.Smooth)
		end
	end

	function Window:SelectSub(sub, instant)
		local tab = sub.Tab
		if Window.Current ~= tab then
			Window:SelectTab(tab, sub)
			return
		end
		U.closePopups()
		local previous = tab.Current
		tab.Current = sub
		for _, other in ipairs(tab.Subs) do
			other.Page.Visible = other == sub
		end
		placeIndicator(tab, instant or previous == nil)
		U.scramble(crumbTab, tab.Name)
		U.scramble(crumbSub, sub.Name)
		crumbArrow.Visible = true
		if previous ~= sub and not instant then
			reveal(sub.Page)
		end
	end

	local function placeTabGlow(tab, animate)
		if tab.Hidden then
			U.play(tabGlow, { BackgroundTransparency = 1 })
			tabGlow.Visible = false
			return
		end
		local y = (tab.Order - 1) * TAB_PITCH + 2
		if animate and tabGlow.Visible then
			U.play(tabGlow, { Position = UDim2.fromOffset(10, y) }, U.Ease.Smooth)
		else
			tabGlow.Position = UDim2.fromOffset(10, y)
		end
		tabGlow.Visible = true
	end

	function Window:SelectTab(tab, wantSub)
		U.closePopups()
		local changed = Window.Current ~= tab
		Window.Current = tab
		for _, other in ipairs(Window.Tabs) do
			local on = other == tab
			for _, sub in ipairs(other.Subs) do
				sub.Page.Visible = on and sub == (wantSub or other.Current or other.Subs[1])
			end
			if not other.Hidden then
				U.paint(other.Label, { TextColor3 = on and "Text" or "SubText" })
				U.paint(other.Glyph, { ImageColor3 = on and "Accent" or "DimText" })
				other.Label.FontFace = on and U.Font.Semi or U.Font.Medium
			end
		end
		placeTabGlow(tab, changed)
		U.setIcon(crumbIcon, tab.Icon or "circle")
		layoutPills(tab)
		local sub = wantSub or tab.Current or tab.Subs[1]
		tab.Current = nil
		if sub then
			Window:SelectSub(sub, true)
			if changed then
				reveal(sub.Page)
			end
		else
			crumbTab.Text = tab.Name
			crumbSub.Text = ""
			crumbArrow.Visible = false
		end
	end

	local visibleTabs = 0
	function Window:AddTab(name, iconName, hidden)
		name = tostring(name)
		local tab = { Name = name, Subs = {}, Hidden = hidden == true, Window = Window }
		tab.Icon = (Library:HasIcon(iconName) and iconName) or (Library:HasIcon(name) and name) or "circle"
		if not tab.Hidden then
			visibleTabs += 1
			tab.Order = visibleTabs
			local button = U.new("TextButton", {
				Name = name,
				AutoButtonColor = false,
				Text = "",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, (visibleTabs - 1) * TAB_PITCH + 2),
				Size = UDim2.new(1, -20, 0, TAB_PITCH - 4),
				ZIndex = 4,
				Parent = tabList,
			}, { U.corner(9) })
			tab.Back = U.new("Frame", {
				Name = "Hover",
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
				Theme = { BackgroundColor3 = "Selected" },
				Parent = button,
			}, { U.corner(9) })
			tab.Glyph = U.icon(button, tab.Icon, 17, { Position = UDim2.new(0, 13, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5,
				Theme = { ImageColor3 = "DimText" } })
			tab.Label = U.text({
				Name = "Label",
				Text = name,
				TextSize = 14,
				Position = UDim2.fromOffset(42, 0),
				Size = UDim2.new(1, -50, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
				Theme = { TextColor3 = "SubText" },
				Parent = button,
			})
			tab.Button = button
			U.connect(button.MouseButton1Click, function()
				Window:SelectTab(tab)
			end)
			U.connect(button.MouseEnter, function()
				if Window.Current ~= tab then
					U.play(tab.Back, { BackgroundTransparency = 0.45 })
					U.play(tab.Label, { TextColor3 = Theme.Text })
				end
			end)
			U.connect(button.MouseLeave, function()
				U.play(tab.Back, { BackgroundTransparency = 1 })
				if Window.Current ~= tab then
					U.play(tab.Label, { TextColor3 = Theme.SubText })
				end
			end)
			U.press(button, 0.98)
		end
		table.insert(Window.Tabs, tab)

		function tab:AddSubTab(subName, oneColumn)
			local sub = { Name = tostring(subName), Tab = tab, OneColumn = oneColumn == true, Sections = {} }
			local page = U.new("ScrollingFrame", {
				Name = sub.Name,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Visible = false,
				ZIndex = 3,
				Theme = { ScrollBarImageColor3 = "BorderLight" },
				Parent = pages,
			}, { U.pad(2, 0, 14, 0) })
			sub.Page = page
			local columns = U.new("Frame", {
				Name = "Columns",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(16, 0),
				Size = UDim2.new(1, -32, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
				Parent = page,
			})
			sub.Left = U.new("Frame", {
				Name = "Left",
				BackgroundTransparency = 1,
				Size = sub.OneColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
				Parent = columns,
			}, { U.list(12) })
			sub.Right = sub.OneColumn and sub.Left or U.new("Frame", {
				Name = "Right",
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 6, 0, 0),
				Size = UDim2.new(0.5, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ZIndex = 3,
				Parent = columns,
			}, { U.list(12) })
			table.insert(tab.Subs, sub)
			local api = {}
			function api:AddLeftGroupbox(groupTitle, groupIcon)
				return U.section(sub, sub.Left, groupTitle, groupIcon)
			end
			function api:AddRightGroupbox(groupTitle, groupIcon)
				return U.section(sub, sub.Right, groupTitle, groupIcon)
			end
			function api:Select()
				Window:SelectSub(sub)
			end
			api.Sub = sub
			if Window.Current == tab then
				layoutPills(tab)
				if not tab.Current then
					Window:SelectSub(sub, true)
				else
					placeIndicator(tab, true)
				end
			elseif not Window.Current and not tab.Hidden then
				Window:SelectTab(tab)
			end
			return api
		end
		function tab:Select()
			Window:SelectTab(tab)
		end
		if not Window.Current and not tab.Hidden then
			Window:SelectTab(tab)
		end
		return tab
	end

	do
		local origin, start
		U.drag(dragHandle, function(position)
			if origin then
				local delta = position - start
				shell.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
			end
		end, function(input)
			U.closePopups()
			origin, start = shell.Position, input.Position
		end, function()
			origin = nil
		end)
	end

	function Library:SetVisible(visible)
		visible = visible and true or false
		if Window.Visible == visible then
			return
		end
		Window.Visible = visible
		U.closePopups()
		if visible then
			shell.Visible = true
			scale.Scale = Library.Scale * 0.94
			U.play(scale, { Scale = Library.Scale }, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
		else
			U.play(scale, { Scale = Library.Scale * 0.95 }, U.Ease.Out)
			task.delay(0.16, function()
				if not Window.Visible then
					shell.Visible = false
				end
			end)
		end
		if U.refreshFloat then
			U.refreshFloat()
		end
	end
	function Library:Toggle()
		Library:SetVisible(not Window.Visible)
	end

	U.iconButton(top, "x", UDim2.new(1, -14, 0.5, 0), function()
		Library:SetVisible(false)
		if not U.toldClose then
			U.toldClose = true
			Library:Notify(Library.Name, "Hidden. Press " .. U.keyName(Library.MenuKey) .. " to open the menu again.", 5)
		end
	end)
	Window.SettingsButton = U.iconButton(top, "settings", UDim2.new(1, -52, 0.5, 0), function()
		if U.openSettings then
			U.openSettings()
		end
	end)

	local spin = 0
	U.connect(RunService.Heartbeat, function(dt)
		if Window.Visible and shell.Visible then
			spin = (spin + dt * 64) % 360
			rimGradient.Rotation = spin
		end
	end)

	U.searchBox = searchBox
	U.connect(searchBox:GetPropertyChangedSignal("Text"), function()
		if U.runSearch then
			U.runSearch(searchBox.Text, search)
		end
	end)

	if U.buildExtras then
		U.buildExtras(gui)
	end
	if U.buildSettings then
		U.buildSettings(Window)
	end

	if info.Intro ~= false then
		local curtain = U.new("Frame", {
			Name = "Curtain",
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 30,
			Theme = { BackgroundColor3 = "Background" },
			Parent = main,
		}, { U.corner(14) })
		local mark, markApi = U.logo(curtain, 64, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 31, Animate = false })
		markApi:Enter()
		local markScale = U.new("UIScale", { Scale = 0.6, Parent = mark })
		scale.Scale = Library.Scale * 0.92
		U.play(scale, { Scale = Library.Scale }, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out))
		U.play(markScale, { Scale = 1 }, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
		local shownAt, ended = os.clock(), false
		local function lift()
			if not curtain.Parent then
				return
			end
			U.play(markScale, { Scale = 1.25 }, U.Ease.Smooth)
			markApi:Fade(1, U.Ease.Smooth)
			U.play(curtain, { BackgroundTransparency = 1 }, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
			task.wait(0.42)
			curtain:Destroy()
		end
		function Window:EndIntro(message)
			if ended or not curtain.Parent then
				return
			end
			ended = true
			if message then
				U.new("TextLabel", {
					Name = "Message",
					BackgroundTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0.5, 48),
					Size = UDim2.fromOffset(320, 22),
					Font = Enum.Font.GothamMedium,
					Text = tostring(message),
					TextSize = 15,
					ZIndex = 31,
					Theme = { TextColor3 = "Text" },
					Parent = curtain,
				})
				return
			end
			task.delay(math.max(0, 1.05 - (os.clock() - shownAt)), lift)
		end
		if not info.IntroHold then
			Window:EndIntro()
		end
	else
		function Window:EndIntro()
		end
	end

	task.defer(function()
		local camera = workspace.CurrentCamera
		local view = camera and camera.ViewportSize
		if view and view.X > 0 and (view.X < width + 40 or view.Y < height + 40) then
			Library:SetScale(math.clamp(math.min((view.X - 20) / width, (view.Y - 20) / height), 0.45, 1))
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
