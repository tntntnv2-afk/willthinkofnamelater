do
	local notifyList, order = nil, 0
	local function ensureNotify()
		if notifyList and notifyList.Parent then
			return notifyList
		end
		local gui = U.gui
		if not gui then
			gui = U.new("ScreenGui", { Name = "VesperNotify", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 1000,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = U.guiParent() })
			U.notifyGui = gui
		end
		notifyList = U.new("Frame", {
			Name = "Notifications",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -14, 1, -14),
			Size = UDim2.fromOffset(230, 600),
			ZIndex = 80,
			Parent = gui,
		}, { U.list(6, false, { VerticalAlignment = Enum.VerticalAlignment.Bottom }) })
		return notifyList
	end
	function Library:Notify(title, text, duration)
		if type(title) == "table" then
			title, text, duration = title.Title, title.Description or title.Text, title.Time or title.Duration
		end
		duration = tonumber(duration) or 4
		title, text = tostring(title or Library.Name), tostring(text or "")
		pcall(function()
			local list = ensureNotify()
			order += 1
			local textHeight = 0
			if text ~= "" then
				local ok, bounds = pcall(function()
					local params = Instance.new("GetTextBoundsParams")
					params.Text = text
					params.Size = 12
					params.Font = U.Font.Medium
					params.Width = 182
					return TextService:GetTextBoundsAsync(params)
				end)
				textHeight = ok and bounds and math.max(14, math.ceil(bounds.Y)) or 14
			end
			local height = text == "" and 34 or math.max(40, 24 + textHeight + 10)
			local slot = U.new("Frame", {
				Name = "Slot",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(230, height),
				LayoutOrder = order,
				ZIndex = 80,
				Parent = list,
			})
			local card = U.new("Frame", {
				Name = "Card",
				BorderSizePixel = 0,
				BackgroundTransparency = 0.04,
				Position = UDim2.fromOffset(260, 0),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 80,
				Theme = { BackgroundColor3 = "Background" },
				Parent = slot,
			}, { U.corner(9), U.stroke("Line") })
			U.logo(card, 18, { Position = UDim2.fromOffset(10, 9), ZIndex = 81 })
			U.text({
				Name = "Title",
				Text = title,
				FontFace = U.Font.Bold,
				TextSize = 13,
				Position = UDim2.fromOffset(36, 8),
				Size = UDim2.new(1, -46, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 81,
				Parent = card,
			})
			U.text({
				Name = "Body",
				Text = text,
				TextSize = 12,
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.fromOffset(36, 24),
				Size = UDim2.new(1, -46, 0, textHeight),
				ZIndex = 81,
				Theme = { TextColor3 = "SubText" },
				Parent = card,
			})
			local bar = U.new("Frame", {
				Name = "Timer",
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 9, 1, -1),
				Size = UDim2.new(1, -18, 0, 2),
				ZIndex = 81,
				Theme = { BackgroundColor3 = "Accent" },
				Parent = card,
			}, { U.corner(2) })
			U.tween(card, { Position = UDim2.new() }, 0.35, Enum.EasingStyle.Back)
			U.tween(bar, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear)
			task.delay(duration, function()
				if not card.Parent then
					return
				end
				U.tween(card, { Position = UDim2.fromOffset(260, 0) }, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				task.wait(0.3)
				slot:Destroy()
			end)
		end)
	end
end

function U.buildExtras(gui)
	local mark = U.new("Frame", {
		Name = "Watermark",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 60,
		Theme = { BackgroundColor3 = "Background" },
		Parent = gui,
	}, { U.corner(11), U.stroke("Line"), U.pad(0, 14, 0, 12),
		U.list(10, true, { VerticalAlignment = Enum.VerticalAlignment.Center }) })
	U.logo(mark, 18, { LayoutOrder = 1, ZIndex = 61 })
	local markName = U.text({ Text = Library.Name, FontFace = U.Font.Bold, TextSize = 14, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2, ZIndex = 61, Parent = mark })
	local cells = {}
	local function cell(index)
		U.new("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(1, 16), LayoutOrder = index * 2 + 1, ZIndex = 61,
			Theme = { BackgroundColor3 = "Line" }, Parent = mark })
		local label = U.text({ TextSize = 13, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = index * 2 + 2,
			ZIndex = 61, Theme = { TextColor3 = "SubText" }, Parent = mark })
		cells[index] = label
		return label
	end
	local gameLabel, fpsLabel, pingLabel, timeLabel = cell(1), cell(2), cell(3), cell(4)
	local gameName = "Roblox"
	task.spawn(function()
		local ok, product = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		if ok and type(product) == "table" and type(product.Name) == "string" then
			gameName = product.Name
			if #gameName > 26 then
				gameName = gameName:sub(1, 25) .. "…"
			end
			if gameLabel.Parent then
				gameLabel.Text = gameName
			end
		end
	end)
	local frames, since, started = 0, 0, os.clock()
	function U.refreshWatermark(force)
		markName.Text = Library.Name
		if force then
			gameLabel.Text = gameName
		end
	end
	gameLabel.Text = gameName
	fpsLabel.Text, pingLabel.Text, timeLabel.Text = "60 fps", "0 ms", "00:00:00"
	U.connect(RunService.RenderStepped, function(dt)
		frames += 1
		since += dt
		if since < 1 or not mark.Visible then
			return
		end
		fpsLabel.Text = math.floor(frames / since + 0.5) .. " fps"
		frames, since = 0, 0
		local ok, ping = pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		pingLabel.Text = (ok and math.floor(ping + 0.5) or 0) .. " ms"
		local elapsed = math.floor(os.clock() - started)
		timeLabel.Text = string.format("%02d:%02d:%02d", elapsed // 3600, (elapsed // 60) % 60, elapsed % 60)
	end)
	Library.WatermarkEnabled = true
	function Library:SetWatermark(enabled)
		Library.WatermarkEnabled = enabled and true or false
		mark.Visible = Library.WatermarkEnabled
	end

	local panel = U.new("Frame", {
		Name = "Keybinds",
		BorderSizePixel = 0,
		Position = UDim2.new(0, 18, 0.5, -80),
		Size = UDim2.fromOffset(210, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 60,
		Theme = { BackgroundColor3 = "Background" },
		Parent = gui,
	}, { U.corner(11), U.stroke("Line"), U.pad(10, 12, 10, 12), U.list(6) })
	local panelHead = U.new("TextButton", {
		Name = "Head",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 20),
		LayoutOrder = 0,
		ZIndex = 61,
		Parent = panel,
	})
	U.icon(panelHead, "keyboard", 15, { Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 62,
		Theme = { ImageColor3 = "Accent" } })
	U.text({ Text = "Keybinds", FontFace = U.Font.Semi, TextSize = 14, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0),
		ZIndex = 62, Parent = panelHead })
	local panelRows = U.new("Frame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		ZIndex = 61,
		Parent = panel,
	}, { U.list(4) })
	do
		local origin, start
		U.drag(panelHead, function(position)
			if origin then
				local delta = position - start
				panel.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
			end
		end, function(input)
			origin, start = panel.Position, input.Position
		end, function()
			origin = nil
		end)
	end
	Library.KeybindListEnabled = false
	Library.KeybindListPinned = false
	function U.renderKeybindList()
		for _, child in ipairs(panelRows:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		local shown = 0
		for index, bind in ipairs(U.keybinds) do
			local on = bind.Host.get()
			if bind.Key or bind.Mode == "Always" then
				if Library.KeybindListPinned or on then
					shown += 1
					local row = U.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = index, ZIndex = 61,
						Parent = panelRows })
					U.text({ Text = tostring(bind.Name), TextSize = 13, Size = UDim2.new(1, -64, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 62, Theme = { TextColor3 = on and "Text" or "DimText" }, Parent = row })
					U.text({ Text = bind.Mode == "Always" and "Always" or U.keyName(bind.Key, true), TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
						Size = UDim2.new(0, 60, 1, 0), ZIndex = 62, Theme = { TextColor3 = on and "Accent" or "DimText" }, Parent = row })
				end
			end
		end
		panel.Visible = Library.KeybindListEnabled and (shown > 0 or Library.KeybindListPinned)
	end
	function Library:SetKeybindList(enabled, pinned)
		Library.KeybindListEnabled = enabled and true or false
		if pinned ~= nil then
			Library.KeybindListPinned = pinned and true or false
		end
		U.renderKeybindList()
	end

	local float = U.new("TextButton", {
		Name = "Float",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 70),
		Size = UDim2.fromOffset(46, 46),
		Visible = false,
		ZIndex = 60,
		Theme = { BackgroundColor3 = "Background" },
		Parent = gui,
	}, { U.corner(23), U.stroke("Line") })
	U.logo(float, 24, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 61 })
	local moved = false
	do
		local origin, start
		U.drag(float, function(position)
			if origin then
				local delta = position - start
				if delta.Magnitude > 6 then
					moved = true
				end
				if moved then
					float.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
				end
			end
		end, function(input)
			moved = false
			origin, start = float.Position, input.Position
		end, function()
			origin = nil
			if not moved then
				Library:Toggle()
			end
		end)
	end
	function U.refreshFloat()
		local touch = false
		pcall(function()
			touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		end)
		float.Visible = touch or (Library.FloatButton == true) or (U.window and not U.window.Visible and Library.FloatButton ~= false)
	end
	U.refreshFloat()
	function Library:SetFloatButton(enabled)
		Library.FloatButton = enabled
		U.refreshFloat()
	end

	local resultsFrame, resultsClose
	function U.runSearch(query, anchor)
		query = string.lower(tostring(query or "")):gsub("^%s+", ""):gsub("%s+$", "")
		if resultsClose then
			resultsClose()
		end
		if query == "" then
			return
		end
		local found = {}
		for _, entry in ipairs(U.rows) do
			if entry.row.Parent and not entry.sub.Tab.Hidden and string.find(entry.text, query, 1, true) then
				table.insert(found, entry)
				if #found >= 8 then
					break
				end
			end
		end
		local height = math.max(#found, 1) * 40 + 12
		local frame, close = U.popup(anchor, 300, height, function()
			resultsFrame, resultsClose = nil, nil
		end)
		resultsFrame, resultsClose = frame, close
		local list = U.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), ZIndex = 51,
			Parent = frame }, { U.list(0) })
		if #found == 0 then
			U.text({ Text = "Nothing matches \"" .. query .. "\"", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.new(1, 0, 0, 40), ZIndex = 52, Theme = { TextColor3 = "DimText" }, Parent = list })
			return
		end
		for index, entry in ipairs(found) do
			local item = U.new("TextButton", {
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 40),
				LayoutOrder = index,
				ZIndex = 52,
				Theme = { BackgroundColor3 = "Element" },
				Parent = list,
			}, { U.corner(7) })
			U.text({ Text = entry.label, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 53, Parent = item })
			U.text({ Text = entry.sub.Tab.Name .. "  ›  " .. entry.sub.Name .. "  ›  " .. entry.section, TextSize = 12,
				Position = UDim2.fromOffset(10, 21), Size = UDim2.new(1, -20, 0, 15), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 53,
				Theme = { TextColor3 = "DimText" }, Parent = item })
			item.MouseEnter:Connect(function()
				U.tween(item, { BackgroundTransparency = 0 }, 0.1)
			end)
			item.MouseLeave:Connect(function()
				U.tween(item, { BackgroundTransparency = 1 }, 0.12)
			end)
			item.MouseButton1Click:Connect(function()
				close()
				U.window:SelectSub(entry.sub)
				task.defer(function()
					local page, row = entry.sub.Page, entry.row
					pcall(function()
						local offset = row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
						page.CanvasPosition = Vector2.new(0, math.max(0, offset / Library.Scale - 60))
					end)
					local flash = U.new("Frame", { BorderSizePixel = 0, BackgroundTransparency = 0.75, Position = UDim2.fromOffset(-8, 2),
						Size = UDim2.new(1, 16, 1, -4), ZIndex = 4, Theme = { BackgroundColor3 = "Accent" }, Parent = row }, { U.corner(7) })
					U.tween(flash, { BackgroundTransparency = 1 }, 1.1, Enum.EasingStyle.Quad)
					task.delay(1.2, function()
						flash:Destroy()
					end)
				end)
			end)
		end
	end
end
