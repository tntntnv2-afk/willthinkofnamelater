function U.popup(anchor, width, height, onClose)
	U.closePopups()
	local layer = U.popupLayer
	local scale = Library.Scale
	local origin = anchor.AbsolutePosition - layer.AbsolutePosition
	local size = anchor.AbsoluteSize
	local view = layer.AbsoluteSize
	width = width or (size.X / scale)
	local x = math.clamp(origin.X, 4, math.max(4, view.X - width * scale - 4))
	local y = origin.Y + size.Y + 3
	if y + height * scale > view.Y - 4 and origin.Y - height * scale - 6 > 4 then
		y = origin.Y - height * scale - 3
	end
	local frame = U.new("TextButton", {
		Name = "Popup",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(width, height),
		ZIndex = 50,
		Theme = { BackgroundColor3 = "Popup" },
		Parent = layer,
	}, { U.corner(3), U.stroke("BorderLight"), U.new("UIScale", { Scale = scale }) })
	local closed = false
	local outside
	local function close()
		if closed then
			return
		end
		closed = true
		U.popups[frame] = nil
		if outside then
			outside:Disconnect()
		end
		pcall(onClose)
		frame:Destroy()
	end
	U.popups[frame] = close
	local function inside(gui, position)
		local p, s = gui.AbsolutePosition, gui.AbsoluteSize
		return position.X >= p.X and position.X <= p.X + s.X and position.Y >= p.Y and position.Y <= p.Y + s.Y
	end
	task.defer(function()
		if closed then
			return
		end
		outside = UserInputService.InputBegan:Connect(function(input)
			if not U.pointer(input) and input.UserInputType ~= Enum.UserInputType.MouseButton2 then
				return
			end
			local position = Vector2.new(input.Position.X, input.Position.Y)
			if frame.Parent and not inside(frame, position) and not inside(anchor, position) then
				close()
			end
		end)
		table.insert(U.connections, outside)
	end)
	return frame, close
end

function U.openColorPicker(anchor, color, title, apply, original)
	local frame = U.popup(anchor, 216, 222)
	local h, s, v = color:ToHSV()
	U.text({
		Text = tostring(title or "Colour"),
		TextSize = 13,
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -74, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 51,
		Theme = { TextColor3 = "SubText" },
		Parent = frame,
	})
	local square = U.new("TextButton", {
		Name = "Square",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		Position = UDim2.fromOffset(12, 32),
		Size = UDim2.fromOffset(192, 118),
		ZIndex = 51,
		Parent = frame,
	}, { U.corner(3) })
	local white = U.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 52, Parent = square },
		{ U.corner(3) })
	U.new("UIGradient", {
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
		Parent = white,
	})
	local black = U.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), ZIndex = 53, Parent = square },
		{ U.corner(3) })
	U.new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
		Parent = black,
	})
	local cursor = U.new("Frame", {
		Name = "Cursor",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 54,
		Parent = square,
	}, { U.corner(6), U.new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })
	local hue = U.new("TextButton", {
		Name = "Hue",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromOffset(12, 160),
		Size = UDim2.fromOffset(192, 12),
		ZIndex = 51,
		Parent = frame,
	}, { U.corner(6) })
	local stops = {}
	for index = 0, 6 do
		table.insert(stops, ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6, 1, 1)))
	end
	U.new("UIGradient", { Color = ColorSequence.new(stops), Parent = hue })
	local hueKnob = U.new("Frame", {
		Name = "Knob",
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(6, 16),
		ZIndex = 52,
		Parent = hue,
	}, { U.corner(3), U.new("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1 }) })
	local preview = U.new("Frame", {
		Name = "Preview",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(12, 184),
		Size = UDim2.fromOffset(28, 28),
		ZIndex = 51,
		Parent = frame,
	}, { U.corner(3), U.stroke("BorderLight") })
	local hexHolder = U.new("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(48, 184),
		Size = UDim2.fromOffset(156, 28),
		ZIndex = 51,
		Theme = { BackgroundColor3 = "Element" },
		Parent = frame,
	}, { U.corner(3), U.stroke("BorderLight") })
	local hexBox = U.new("TextBox", {
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = U.Font.Medium,
		TextSize = 13,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		ZIndex = 52,
		Theme = { TextColor3 = "Text" },
		Parent = hexHolder,
	})
	local reset = U.flatButton(frame, "Reset", { TextSize = 12, FontFace = U.Font.Medium, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(48, 18), Visible = original ~= nil, ZIndex = 52 })
	local function render(fromHex)
		local current = Color3.fromHSV(h, s, v)
		square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		cursor.Position = UDim2.fromScale(s, 1 - v)
		hueKnob.Position = UDim2.fromScale(h, 0.5)
		preview.BackgroundColor3 = current
		if not fromHex then
			hexBox.Text = "#" .. string.upper(current:ToHex())
		end
		if fromHex ~= "first" then
			apply(current)
		end
	end
	render("first")
	hexBox.Text = "#" .. string.upper(color:ToHex())
	reset.MouseButton1Click:Connect(function()
		h, s, v = original:ToHSV()
		render()
	end)
	U.drag(square, function(position)
		local size = square.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			s = math.clamp((position.X - square.AbsolutePosition.X) / size.X, 0, 1)
			v = 1 - math.clamp((position.Y - square.AbsolutePosition.Y) / size.Y, 0, 1)
			render()
		end
	end)
	U.drag(hue, function(position)
		local size = hue.AbsoluteSize
		if size.X > 0 then
			h = math.clamp((position.X - hue.AbsolutePosition.X) / size.X, 0, 1)
			render()
		end
	end)
	hexBox.FocusLost:Connect(function()
		local hex = hexBox.Text:gsub("[^%x]", "")
		if #hex == 6 then
			local ok, parsed = pcall(Color3.fromHex, hex)
			if ok and parsed then
				h, s, v = parsed:ToHSV()
				render(true)
			end
		end
		hexBox.Text = "#" .. string.upper(Color3.fromHSV(h, s, v):ToHex())
	end)
end
