local Box = {}
Box.__index = Box

function U.section(sub, column, title, iconName)
	title = tostring(title or "")
	local card = U.new("Frame", {
		Name = title,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = #sub.Sections + 1,
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Section" },
		Parent = column,
	}, { U.corner(11), U.stroke("Border"), U.list(0) })
	U.shade(card, Color3.new(1, 1, 1), Color3.fromRGB(224, 222, 216))
	local head = U.new("TextButton", {
		Name = "Head",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = 1,
		ZIndex = 4,
		Parent = card,
	})
	local hasIcon = Library:HasIcon(iconName)
	if hasIcon then
		U.icon(head, iconName, 15, { Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5,
			Theme = { ImageColor3 = "Accent" } })
	end
	local titleLabel = U.text({
		Name = "Title",
		Text = title,
		TextSize = 14,
		FontFace = U.Font.Semi,
		Position = UDim2.fromOffset(hasIcon and 37 or 14, 0),
		Size = UDim2.new(1, -(hasIcon and 37 or 14) - 40, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = head,
	})
	local fold = U.icon(head, "chevron-down", 14, { Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), ZIndex = 5,
		Theme = { ImageColor3 = "DimText" } })
	local rule = U.new("Frame", {
		Name = "Rule",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, 0),
		Size = UDim2.new(1, -28, 0, 1),
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Line" },
		Parent = head,
	})
	local clip = U.new("Frame", {
		Name = "Clip",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		ZIndex = 4,
		Parent = card,
	})
	local rows = U.new("Frame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = clip,
	}, { U.list(0), U.pad(3, 14, 7, 14) })
	local section = setmetatable({ Sub = sub, Title = title, Holder = card, Card = card, Rows = rows, count = 0, Folded = false }, Box)
	function section:SetFolded(folded)
		folded = folded and true or false
		if section.Folded == folded then
			return
		end
		section.Folded = folded
		U.play(fold, { Rotation = folded and -90 or 0 }, U.Ease.Smooth)
		U.play(rule, { BackgroundTransparency = folded and 1 or 0 })
		local full = rows.AbsoluteSize.Y / math.max(Library.Scale, 0.01)
		if folded then
			clip.AutomaticSize = Enum.AutomaticSize.None
			clip.Size = UDim2.new(1, 0, 0, full)
			U.play(clip, { Size = UDim2.new(1, 0, 0, 0) }, U.Ease.Smooth)
		else
			U.play(clip, { Size = UDim2.new(1, 0, 0, full) }, U.Ease.Smooth)
			task.delay(0.3, function()
				if not section.Folded and clip.Parent then
					clip.AutomaticSize = Enum.AutomaticSize.Y
				end
			end)
		end
	end
	U.connect(head.MouseButton1Click, function()
		U.closePopups()
		section:SetFolded(not section.Folded)
	end)
	U.connect(head.MouseEnter, function()
		U.play(fold, { ImageColor3 = Theme.Text })
	end)
	U.connect(head.MouseLeave, function()
		U.play(fold, { ImageColor3 = Theme.DimText })
	end)
	section.TitleLabel = titleLabel
	table.insert(sub.Sections, section)
	return section
end

function Box:_row(height, label, automatic, plain)
	self.count += 1
	local row = U.new("Frame", {
		Name = "Row",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, height),
		AutomaticSize = automatic and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		LayoutOrder = self.count,
		ZIndex = 4,
		Parent = self.Rows,
	})
	if self.count > 1 and not plain and not self.lastPlain then
		U.new("Frame", {
			Name = "Line",
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
			ZIndex = 4,
			Theme = { BackgroundColor3 = "Line" },
			Parent = row,
		})
	end
	self.lastPlain = plain == true
	if label and label ~= "" then
		table.insert(U.rows, { text = string.lower(label), label = label, row = row, sub = self.Sub, section = self.Title, box = self })
	end
	return row
end

function U.field(row, y, height)
	local field = U.new("TextButton", {
		Name = "Field",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(1, y),
		Size = UDim2.new(1, -2, 0, height or 36),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(9) })
	local stroke = U.stroke("Border")
	stroke.Parent = field
	U.shade(field, Color3.new(1, 1, 1), Color3.fromRGB(224, 222, 216))
	return field, stroke
end

local function slotKit(wrap, name, host, slots, reserve, onRender, render)
	local set = host.set
	function wrap:AddKeybind(keyId, keyOpts)
		keyOpts = keyOpts or {}
		local bind = U.keybind(keyId, keyOpts, host)
		wrap.Bind = bind
		local chip = U.new("TextButton", {
			Name = "Key",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			FontFace = U.Font.Semi,
			TextSize = 12,
			Text = "",
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 1,
			ZIndex = 7,
			Theme = { BackgroundColor3 = "ElementAlt", TextColor3 = "SubText" },
			Parent = slots,
		}, { U.corner(6), U.pad(0, 8, 0, 8) })
		local chipStroke = U.stroke("Border")
		chipStroke.Parent = chip
		reserve(52)
		local function refresh()
			chip.Text = bind.Mode == "Always" and "Always" or U.keyName(bind.Key, true)
		end
		bind.Refresh = refresh
		refresh()
		table.insert(onRender, function(on)
			U.paint(chipStroke, { Color = (on and bind.Key) and "Accent" or "Border" })
			U.paint(chip, { BackgroundColor3 = "ElementAlt", TextColor3 = (on and bind.Key) and "Text" or "SubText" })
		end)
		U.connect(chip.MouseButton1Click, function()
			chip.Text = "..."
			U.paint(chipStroke, { Color = "Accent" })
			U.capture = function(key)
				bind:SetValue(key)
				render(true)
			end
		end)
		U.connect(chip.MouseButton2Click, function()
			bind:CycleMode()
			chip.Text = bind.Mode
			task.delay(0.9, function()
				if chip.Parent and not U.capture then
					refresh()
				end
			end)
		end)
		U.hover(chip, chip, "ElementAlt", "ElementHover")
		U.press(chip, 0.94)
		if bind.Mode == "Always" then
			set(true)
		end
		render(true)
		return wrap
	end
	wrap.AddKeyPicker = wrap.AddKeybind
	function wrap:AddColorPicker(colorId, colorOpts)
		colorOpts = colorOpts or {}
		local colorOption = U.option(colorId, "ColorPicker", typeof(colorOpts.Default) == "Color3" and colorOpts.Default or Color3.new(1, 1, 1))
		wrap.Color = colorOption
		local dot = U.new("TextButton", {
			Name = "Color",
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			BackgroundColor3 = colorOption.Value,
			Size = UDim2.fromOffset(30, 18),
			LayoutOrder = 2,
			ZIndex = 7,
			Parent = slots,
		}, { U.corner(6), U.stroke("BorderLight") })
		U.press(dot, 0.92)
		reserve(30)
		local function setColor(color, silent)
			if typeof(color) ~= "Color3" then
				return
			end
			colorOption.Value = color
			dot.BackgroundColor3 = color
			if not silent then
				U.fire(colorOpts.Callback, color)
			end
			colorOption:fire()
		end
		function colorOption:SetValue(color)
			setColor(color)
		end
		U.connect(dot.MouseButton1Click, function()
			U.openColorPicker(dot, colorOption.Value, colorOpts.Text or (name .. " colour"), setColor)
		end)
		return wrap
	end
end

function Box:AddToggle(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Toggle")
	local row = self:_row(38, name)
	local option = U.option(id, "Toggle", opts.Default == true)
	option.Text = name
	local button = U.new("TextButton", {
		Name = "Hit",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
		Parent = row,
	})
	local check = U.new("Frame", {
		Name = "Check",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 1, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(5) })
	local checkStroke = U.stroke("BorderLight")
	checkStroke.Parent = check
	local fill = U.new("Frame", {
		Name = "Fill",
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = check,
	}, { U.corner(5) })
	U.shade(fill, Color3.new(1, 1, 1), Color3.fromRGB(214, 212, 206))
	local tick = U.icon(fill, "check", 13, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 7,
		Theme = { ImageColor3 = "OnAccent" } })
	local tickScale = U.new("UIScale", { Scale = 0, Parent = tick })
	local label = U.text({
		Name = "Label",
		Text = name,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -30, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Theme = { TextColor3 = "SubText" },
		Parent = row,
	})
	local slots = U.new("Frame", {
		Name = "Slots",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 6,
		Parent = row,
	}, { U.list(7, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center }) })
	local slotWidth = 0
	local function reserve(amount)
		slotWidth += amount + 7
		label.Size = UDim2.new(1, -30 - slotWidth, 1, 0)
	end
	local onRender = {}
	local hovered = false
	local NOW = TweenInfo.new(0)
	local function render(instant)
		local on = option.Value
		U.play(fill, { BackgroundTransparency = on and 0 or 1 }, instant and NOW or U.Ease.Base)
		U.play(tickScale, { Scale = on and 1 or 0 }, instant and NOW or (on and U.Ease.Spring or U.Ease.Fast))
		U.play(checkStroke, { Transparency = on and 1 or 0 }, instant and NOW or U.Ease.Base)
		U.paint(label, { TextColor3 = (on or hovered) and "Text" or "SubText" })
		for _, fn in ipairs(onRender) do
			fn(on)
		end
	end
	local function set(value, silent)
		value = value and true or false
		if option.Value == value then
			return
		end
		option.Value = value
		render()
		U.refreshKeybindList()
		if not silent then
			U.fire(opts.Callback, value)
		end
		option:fire()
	end
	function option:SetValue(value)
		set(value)
	end
	render(true)
	U.connect(button.MouseButton1Click, function()
		set(not option.Value)
	end)
	U.connect(button.MouseEnter, function()
		hovered = true
		U.play(check, { BackgroundColor3 = Theme.ElementHover })
		U.play(checkStroke, { Color = Theme.Accent })
		U.paint(label, { TextColor3 = "Text" })
	end)
	U.connect(button.MouseLeave, function()
		hovered = false
		U.play(check, { BackgroundColor3 = Theme.Element })
		U.play(checkStroke, { Color = Theme.BorderLight })
		U.paint(label, { TextColor3 = option.Value and "Text" or "SubText" })
	end)

	local wrap = { obj = option, Option = option }
	local host = { name = name, get = function()
		return option.Value
	end, set = set }
	slotKit(wrap, name, host, slots, reserve, onRender, render)
	return wrap
end

local function slotRow(box, name)
	local row = box:_row(38, name)
	local label = U.text({
		Name = "Label",
		Text = name,
		Position = UDim2.fromOffset(1, 0),
		Size = UDim2.new(1, -1, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Theme = { TextColor3 = "SubText" },
		Parent = row,
	})
	local slots = U.new("Frame", {
		Name = "Slots",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 6,
		Parent = row,
	}, { U.list(7, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center }) })
	local slotWidth = 0
	local function reserve(amount)
		slotWidth += amount + 7
		label.Size = UDim2.new(1, -1 - slotWidth, 1, 0)
	end
	return row, label, slots, reserve
end

function Box:AddKeybind(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Keybind")
	local _, _, slots, reserve = slotRow(self, name)
	local state = false
	local onRender = {}
	local function render()
		for _, fn in ipairs(onRender) do
			fn(state)
		end
	end
	local press = opts.Mode == "Press"
	local host = { name = name, get = function()
		return state
	end }
	function host.set(value)
		if press then
			if value then
				U.fire(opts.Callback)
			end
			return
		end
		value = value and true or false
		if state == value then
			return
		end
		state = value
		render()
		U.refreshKeybindList()
		U.fire(opts.Callback, state)
	end
	local wrap = {}
	slotKit(wrap, name, host, slots, reserve, onRender, render)
	local keyOpts = table.clone(opts)
	if press then
		keyOpts.Mode = "Toggle"
	end
	wrap:AddKeybind(id, keyOpts)
	local bind = wrap.Bind
	bind.Press = press
	if press or opts.ShowInList == false then
		bind.Hidden = true
	end
	return bind
end
Box.AddKeyPicker = Box.AddKeybind

function Box:AddColorPicker(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Colour")
	local _, _, slots, reserve = slotRow(self, name)
	local wrap = {}
	slotKit(wrap, name, { name = name, get = function()
		return false
	end, set = function() end }, slots, reserve, {}, function() end)
	wrap:AddColorPicker(id, opts)
	return wrap.Color
end

function Box:AddSlider(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Slider")
	local min, max = tonumber(opts.Min) or 0, tonumber(opts.Max) or 100
	if max <= min then
		max = min + 1
	end
	local rounding = math.max(0, math.floor(tonumber(opts.Rounding) or 0))
	local step = 1 / (10 ^ rounding)
	local suffix = tostring(opts.Suffix or "")
	local function snap(value)
		value = math.clamp(tonumber(value) or min, min, max)
		value = math.floor(value / step + 0.5) * step
		return tonumber(string.format("%." .. rounding .. "f", value))
	end
	local option = U.option(id, "Slider", snap(opts.Default or min))
	option.Text = name
	option.Min, option.Max = min, max
	local row = self:_row(54, name)
	local label = U.text({
		Name = "Label",
		Text = name,
		Position = UDim2.fromOffset(0, 8),
		Size = UDim2.new(1, -84, 0, 22),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Theme = { TextColor3 = "SubText" },
		Parent = row,
	})
	local valueHolder = U.new("Frame", {
		Name = "ValueBox",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -1, 0, 8),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = row,
	}, { U.corner(6), U.pad(0, 8, 0, 8) })
	local valueStroke = U.stroke("Border")
	valueStroke.Parent = valueHolder
	local valueBox = U.new("TextBox", {
		Name = "Value",
		BackgroundTransparency = 1,
		ClearTextOnFocus = true,
		FontFace = U.Font.Semi,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 7,
		Theme = { TextColor3 = "Text" },
		Parent = valueHolder,
	})
	U.new("UISizeConstraint", { MinSize = Vector2.new(22, 0), Parent = valueBox })
	local track = U.new("Frame", {
		Name = "Track",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(6, 39),
		Size = UDim2.new(1, -12, 0, 4),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(2), U.stroke("Border") })
	local fill = U.new("Frame", {
		Name = "Fill",
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
		ZIndex = 6,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = track,
	}, { U.corner(2) })
	U.shade(fill, Color3.fromRGB(189, 187, 181), Color3.new(1, 1, 1), 0)
	local knob = U.new("Frame", {
		Name = "Knob",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 7,
		Theme = { BackgroundColor3 = "Text" },
		Parent = track,
	}, { U.corner(6) })
	local knobStroke = U.new("UIStroke", { Thickness = 2, Theme = { Color = "Section" }, Parent = knob })
	local knobScale = U.new("UIScale", { Scale = 1, Parent = knob })
	local hit = U.new("TextButton", {
		Name = "Hit",
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 22),
		ZIndex = 8,
		Parent = row,
	})
	local function render(instant)
		local alpha = (option.Value - min) / (max - min)
		if not valueBox:IsFocused() then
			valueBox.Text = string.format("%." .. rounding .. "f", option.Value) .. suffix
		end
		if instant then
			fill.Size = UDim2.fromScale(alpha, 1)
			knob.Position = UDim2.fromScale(alpha, 0.5)
		else
			U.play(fill, { Size = UDim2.fromScale(alpha, 1) }, U.Ease.Fast)
			U.play(knob, { Position = UDim2.fromScale(alpha, 0.5) }, U.Ease.Fast)
		end
	end
	local function set(value, instant)
		value = snap(value)
		if option.Value == value then
			render(instant)
			return
		end
		option.Value = value
		render(instant)
		U.fire(opts.Callback, value)
		option:fire()
	end
	function option:SetValue(value)
		set(value)
	end
	render(true)
	local dragging, hovering = false, false
	local function paintKnob()
		local active = dragging or hovering
		U.play(knobScale, { Scale = dragging and 1.3 or (hovering and 1.15 or 1) }, U.Ease.Spring)
		U.play(knobStroke, { Thickness = active and 3 or 2 })
		U.paint(label, { TextColor3 = active and "Text" or "SubText" })
	end
	U.drag(hit, function(position)
		local span = track.AbsoluteSize.X
		if span > 0 then
			set(min + (max - min) * math.clamp((position.X - track.AbsolutePosition.X) / span, 0, 1), true)
		end
	end, function()
		dragging = true
		U.closePopups()
		paintKnob()
	end, function()
		dragging = false
		paintKnob()
	end)
	U.connect(hit.MouseEnter, function()
		hovering = true
		paintKnob()
	end)
	U.connect(hit.MouseLeave, function()
		hovering = false
		paintKnob()
	end)
	U.connect(valueBox.Focused, function()
		U.play(valueStroke, { Color = Theme.Accent })
	end)
	U.connect(valueBox.FocusLost, function()
		U.play(valueStroke, { Color = Theme.Border })
		local typed = tonumber((valueBox.Text:gsub("[^%d%.%-]", "")))
		if typed then
			set(typed)
		end
		render(true)
	end)
	return option
end

function Box:AddDropdown(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Dropdown")
	local multi = opts.Multi == true
	local option = U.option(id, "Dropdown", nil)
	option.Text = name
	option.Multi = multi
	option.Values = opts.Values or {}
	if multi then
		option.Value = U.toSet(opts.Default)
	else
		local default = opts.Default
		if type(default) == "number" and option.Values[default] ~= nil and not table.find(option.Values, default) then
			default = option.Values[default]
		end
		option.Value = default
	end
	local CLOSED = 44
	local page = self.Sub.Page
	local row = self:_row(CLOSED, name, false, true)
	row.ClipsDescendants = true
	local button, buttonStroke = U.field(row, 4, 36)
	button.Name = "Button"
	local labelWidth = math.min(U.textWidth(name, 14, U.Font.Medium), 150)
	U.text({
		Name = "Label",
		Text = name,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0, labelWidth + 4, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
		Theme = { TextColor3 = "SubText" },
		Parent = button,
	})
	local valueLabel = U.text({
		Name = "Value",
		FontFace = U.Font.Semi,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(labelWidth + 26, 0),
		Size = UDim2.new(1, -(labelWidth + 26) - 34, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
		Parent = button,
	})
	local badge = U.text({
		Name = "Count",
		TextSize = 12,
		FontFace = U.Font.Bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -32, 0.5, 0),
		Size = UDim2.fromOffset(20, 18),
		BackgroundTransparency = 0,
		Visible = false,
		ZIndex = 6,
		Theme = { TextColor3 = "OnAccent", BackgroundColor3 = "AccentSoft" },
		Parent = button,
	})
	U.corner(9).Parent = badge
	local chevron = U.icon(button, "chevron-down", 15, { Position = UDim2.new(1, -11, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), ZIndex = 6 })
	local panel = U.new("Frame", {
		Name = "List",
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(1, 44),
		Size = UDim2.new(1, -2, 0, 0),
		Visible = false,
		ZIndex = 5,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = row,
	}, { U.corner(9), U.stroke("Border") })
	local function render()
		if multi then
			local picked = {}
			for _, value in ipairs(option.Values) do
				if option.Value[tostring(value)] then
					table.insert(picked, tostring(value))
				end
			end
			valueLabel.Text = #picked > 0 and table.concat(picked, ", ") or "None"
			U.paint(valueLabel, { TextColor3 = #picked > 0 and "Text" or "DimText" })
			badge.Visible = #picked > 1
			badge.Text = tostring(#picked)
			valueLabel.Size = UDim2.new(1, -(labelWidth + 26) - (badge.Visible and 60 or 34), 1, 0)
		else
			valueLabel.Text = option.Value ~= nil and tostring(option.Value) or "None"
			U.paint(valueLabel, { TextColor3 = option.Value ~= nil and "Text" or "DimText" })
		end
	end
	local function changed()
		render()
		U.fire(opts.Callback, option.Value)
		option:fire()
	end
	local filter, build = "", nil
	local function panelHeight()
		local count = 0
		for _, value in ipairs(option.Values) do
			if filter == "" or string.find(string.lower(tostring(value)), filter, 1, true) then
				count += 1
			end
		end
		return math.min(math.max(count, 1), 6) * 30 + 8 + (#option.Values > 8 and 35 or 0)
	end
	local function resize(instant)
		local height = option.Open and panelHeight() or 0
		local info = instant and TweenInfo.new(0) or U.Ease.Smooth
		U.play(panel, { Size = UDim2.new(1, -2, 0, height) }, info)
		U.play(row, { Size = UDim2.new(1, 0, 0, option.Open and (CLOSED + height + 5) or CLOSED) }, info)
	end
	local function close(instant)
		if not option.Open then
			return
		end
		option.Open = false
		U.popups[row] = nil
		U.play(chevron, { Rotation = 0, ImageColor3 = Theme.SubText })
		U.play(buttonStroke, { Color = Theme.Border })
		resize(instant)
		task.delay(instant and 0 or 0.3, function()
			if not option.Open and panel.Parent then
				panel.Visible = false
			end
		end)
	end
	build = function()
		for _, child in ipairs(panel:GetChildren()) do
			if not child:IsA("UICorner") and not child:IsA("UIStroke") then
				child:Destroy()
			end
		end
		local searchable = #option.Values > 8
		local fill
		if searchable then
			U.icon(panel, "search", 14, { Position = UDim2.fromOffset(12, 10), ZIndex = 6, Theme = { ImageColor3 = "DimText" } })
			local box = U.new("TextBox", {
				Name = "Search",
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				Text = filter,
				PlaceholderText = "Search",
				FontFace = U.Font.Medium,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(34, 0),
				Size = UDim2.new(1, -44, 0, 34),
				ZIndex = 6,
				Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
				Parent = panel,
			})
			U.new("Frame", { Name = "Rule", BorderSizePixel = 0, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 1), ZIndex = 6,
				Theme = { BackgroundColor3 = "Line" }, Parent = panel })
			box:GetPropertyChangedSignal("Text"):Connect(function()
				local wanted = string.lower(box.Text)
				if wanted ~= filter then
					filter = wanted
					local list = panel:FindFirstChild("Items")
					if list then
						list:Destroy()
					end
					fill()
					resize()
				end
			end)
		end
		fill = function()
			local top = searchable and 35 or 0
			local list = U.new("ScrollingFrame", {
				Name = "Items",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(4, top + 4),
				Size = UDim2.new(1, -8, 1, -(top + 8)),
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ZIndex = 6,
				Theme = { ScrollBarImageColor3 = "BorderLight" },
				Parent = panel,
			}, { U.list(0) })
			local shown = 0
			for index, value in ipairs(option.Values) do
				local textValue = tostring(value)
				if filter == "" or string.find(string.lower(textValue), filter, 1, true) then
					shown += 1
					local function isOn()
						if multi then
							return option.Value[textValue] == true
						end
						return option.Value == value
					end
					local item = U.new("TextButton", {
						Name = textValue,
						AutoButtonColor = false,
						Text = "",
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 30),
						LayoutOrder = index,
						ZIndex = 7,
						Theme = { BackgroundColor3 = "Element" },
						Parent = list,
					}, { U.corner(7) })
					local mark, tick
					if multi then
						mark = U.new("Frame", {
							Name = "Check",
							BorderSizePixel = 0,
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, 9, 0.5, 0),
							Size = UDim2.fromOffset(16, 16),
							ZIndex = 8,
							Parent = item,
						}, { U.corner(5), U.stroke("BorderLight") })
						tick = U.icon(mark, "check", 12, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9,
							Theme = { ImageColor3 = "OnAccent" } })
					else
						mark = U.new("Frame", {
							Name = "Bar",
							BorderSizePixel = 0,
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, 2, 0.5, 0),
							Size = UDim2.fromOffset(0, 0),
							BackgroundTransparency = 1,
							ZIndex = 8,
							Theme = { BackgroundColor3 = "Accent" },
							Parent = item,
						}, { U.corner(2) })
						tick = U.icon(item, "check", 14, { Position = UDim2.new(1, -10, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), ZIndex = 8,
							Theme = { ImageColor3 = "Accent" } })
					end
					local label = U.text({
						Text = textValue,
						Position = UDim2.fromOffset(multi and 34 or 14, 0),
						Size = UDim2.new(1, multi and -42 or -44, 1, 0),
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 8,
						Parent = item,
					})
					local hovered = false
					local function paintItem()
						local on = isOn()
						U.paint(label, { TextColor3 = (on or hovered) and "Text" or "SubText" })
						item.BackgroundTransparency = hovered and 0 or ((on and not multi) and 0.35 or 1)
						if multi then
							U.paint(mark, { BackgroundColor3 = on and "Accent" or "Element" })
							tick.Visible = on
						else
							mark.Visible = on
							tick.Visible = on
						end
					end
					paintItem()
					item.MouseEnter:Connect(function()
						hovered = true
						paintItem()
					end)
					item.MouseLeave:Connect(function()
						hovered = false
						paintItem()
					end)
					item.MouseButton1Click:Connect(function()
						if multi then
							local set = table.clone(option.Value)
							set[textValue] = (not set[textValue]) or nil
							option.Value = set
							paintItem()
							changed()
						else
							option.Value = value
							option.Pending = nil
							changed()
							close()
						end
					end)
				end
			end
			if shown == 0 then
				U.text({
					Text = #option.Values == 0 and "Nothing to pick" or "No matches",
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Center,
					Size = UDim2.new(1, 0, 0, 30),
					ZIndex = 7,
					Theme = { TextColor3 = "DimText" },
					Parent = list,
				})
			end
		end
		fill()
	end
	local function open()
		if option.Open then
			return
		end
		U.closePopups()
		option.Open = true
		U.popups[row] = function()
			close()
		end
		filter = ""
		build()
		panel.Visible = true
		U.play(chevron, { Rotation = 180, ImageColor3 = Theme.Accent })
		U.play(buttonStroke, { Color = Theme.Accent })
		resize()
		task.delay(0.32, function()
			if not option.Open or not row.Parent then
				return
			end
			pcall(function()
				local over = (row.AbsolutePosition.Y + row.AbsoluteSize.Y) - (page.AbsolutePosition.Y + page.AbsoluteSize.Y)
				if over > 0 then
					U.play(page, { CanvasPosition = Vector2.new(0, page.CanvasPosition.Y + over / math.max(Library.Scale, 0.01) + 10) }, U.Ease.Smooth)
				end
			end)
		end)
	end
	function option:SetValue(value)
		if multi then
			local wanted = U.toSet(value)
			local set = {}
			for _, item in ipairs(option.Values) do
				if wanted[tostring(item)] then
					set[tostring(item)] = true
					wanted[tostring(item)] = nil
				end
			end
			option.Value = set
			option.Pending = next(wanted) ~= nil and wanted or nil
		elseif value ~= nil and table.find(option.Values, value) then
			option.Value = value
			option.Pending = nil
		elseif value == nil then
			option.Value = nil
			option.Pending = nil
		else
			option.Pending = value
		end
		render()
		option:fire()
		if option.Open then
			build()
		end
	end
	function option:SetValues(list)
		option.Values = list or {}
		local restored = false
		if multi then
			local wanted = table.clone(option.Value)
			for name in pairs(option.Pending or {}) do
				wanted[name] = true
			end
			local set = {}
			for _, item in ipairs(option.Values) do
				local name = tostring(item)
				if wanted[name] then
					restored = restored or not option.Value[name]
					set[name] = true
					wanted[name] = nil
				end
			end
			option.Value = set
			option.Pending = next(wanted) ~= nil and wanted or nil
		else
			if option.Value ~= nil and not table.find(option.Values, option.Value) then
				option.Pending = option.Pending == nil and option.Value or option.Pending
				option.Value = nil
			end
			if option.Pending ~= nil and table.find(option.Values, option.Pending) then
				option.Value, option.Pending, restored = option.Pending, nil, true
			end
		end
		render()
		if restored then
			option:fire()
		end
		if option.Open then
			build()
			resize()
		end
	end
	render()
	U.connect(button.MouseButton1Click, function()
		if option.Open then
			close()
		else
			open()
		end
	end)
	U.hover(button, button, "Element", "ElementHover")
	return option
end

function Box:AddInput(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Input")
	local option = U.option(id, "Input", tostring(opts.Default or ""))
	option.Text = name
	local row = self:_row(44, name, false, true)
	local holder, stroke = U.field(row, 4, 36)
	local labelWidth = math.min(U.textWidth(name, 14, U.Font.Medium), 150)
	U.text({
		Name = "Label",
		Text = name,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0, labelWidth + 4, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
		Theme = { TextColor3 = "SubText" },
		Parent = holder,
	})
	local box = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = option.Value,
		PlaceholderText = tostring(opts.Placeholder or ""),
		FontFace = U.Font.Semi,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Right,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(labelWidth + 26, 0),
		Size = UDim2.new(1, -(labelWidth + 26) - 12, 1, 0),
		ZIndex = 6,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
		Parent = holder,
	})
	local function clean(value)
		value = tostring(value or "")
		if opts.Numeric then
			value = value:gsub("[^%d]", "")
		end
		return value
	end
	local function set(value, silent)
		value = clean(value)
		if box.Text ~= value then
			box.Text = value
		end
		if option.Value == value then
			return
		end
		option.Value = value
		if not silent then
			U.fire(opts.Callback, value)
		end
		option:fire()
	end
	function option:SetValue(value)
		set(value)
	end
	U.connect(holder.MouseButton1Click, function()
		box:CaptureFocus()
	end)
	U.connect(box.Focused, function()
		U.play(stroke, { Color = Theme.Accent })
	end)
	U.connect(box.FocusLost, function()
		U.play(stroke, { Color = Theme.Border })
		set(box.Text)
	end)
	if opts.Numeric then
		U.connect(box:GetPropertyChangedSignal("Text"), function()
			local cleaned = clean(box.Text)
			if cleaned ~= box.Text then
				box.Text = cleaned
			end
		end)
	end
	return option
end

function Box:AddButton(opts, func)
	if type(opts) == "string" then
		opts = { Text = opts, Func = func }
	end
	opts = opts or {}
	local name = tostring(opts.Text or "Button")
	local row = self:_row(44, name, false, true)
	local button = U.new("TextButton", {
		Name = "Button",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		FontFace = U.Font.Semi,
		TextSize = 14,
		Text = name,
		Position = UDim2.fromOffset(1, 4),
		Size = UDim2.new(1, -2, 0, 36),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element", TextColor3 = "Text" },
		Parent = row,
	}, { U.corner(9) })
	local stroke = U.stroke("Border")
	stroke.Parent = button
	U.shade(button, Color3.new(1, 1, 1), Color3.fromRGB(218, 216, 210))
	U.ripple(button)
	U.press(button, 0.98)
	U.connect(button.MouseEnter, function()
		U.play(button, { BackgroundColor3 = Theme.ElementHover })
		U.play(stroke, { Color = Theme.BorderLight })
	end)
	U.connect(button.MouseLeave, function()
		U.play(button, { BackgroundColor3 = Theme.Element })
		U.play(stroke, { Color = Theme.Border })
	end)
	U.connect(button.MouseButton1Click, function()
		U.fire(opts.Func or opts.Callback)
	end)
	local api = { Instance = button }
	function api:SetText(text)
		button.Text = tostring(text)
	end
	return api
end

function Box:AddLabel(text)
	local row = self:_row(0, nil, true)
	local label = U.text({
		Name = "Text",
		Text = tostring(text or ""),
		TextSize = 13,
		TextWrapped = true,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(0, 10),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
		Theme = { TextColor3 = "SubText" },
		Parent = row,
	})
	U.new("UIPadding", { PaddingBottom = UDim.new(0, 10), Parent = row })
	local api = { Instance = label }
	function api:SetText(value)
		pcall(function()
			label.Text = tostring(value)
		end)
	end
	return api
end

function Box:AddDivider()
	self.lastPlain = false
end

function Box:AddRow(height)
	local row = self:_row(tonumber(height) or 40, nil)
	return row
end
