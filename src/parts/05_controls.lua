local Box = {}
Box.__index = Box
local ROW, INDENT, SPLIT = 22, 16, 0.6

function U.section(sub, column, title, _)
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
	}, { U.corner(3), U.stroke("Border"), U.list(0) })
	local head = U.new("TextButton", {
		Name = "Head",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 24),
		LayoutOrder = 1,
		ZIndex = 4,
		Theme = { BackgroundColor3 = "Head" },
		Parent = card,
	}, { U.corner(3) })
	local fold = U.icon(head, "chevron-down", 13, { Position = UDim2.new(0, 7, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5,
		Theme = { ImageColor3 = "Text" } })
	local titleLabel = U.text({
		Name = "Title",
		Text = title,
		TextSize = 14,
		FontFace = U.Font.Bold,
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -34, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = head,
	})
	local rows = U.new("Frame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		ZIndex = 4,
		Parent = card,
	}, { U.list(3), U.pad(6, 8, 8, 8) })
	local section = setmetatable({ Sub = sub, Title = title, Holder = card, Card = card, Rows = rows, count = 0, Folded = false }, Box)
	function section:SetFolded(folded)
		folded = folded and true or false
		section.Folded = folded
		fold.Rotation = folded and -90 or 0
		rows.Visible = not folded
	end
	U.connect(head.MouseButton1Click, function()
		U.closePopups()
		section:SetFolded(not section.Folded)
	end)
	U.hover(head, head, "Head", "HeadHover")
	section.TitleLabel = titleLabel
	table.insert(sub.Sections, section)
	return section
end

function Box:AddTabs(names)
	local strip = self:_row(22)
	local picked, tabs = nil, {}
	local boxes = {}
	local function pick(index)
		U.closePopups()
		picked = index
		for order, tab in ipairs(tabs) do
			local on = order == index
			tab.rows.Visible = on
			U.paint(tab.button, { TextColor3 = on and "Text" or "DimText", BackgroundColor3 = on and "Selected" or "Section" })
			U.paint(tab.stroke, { Color = on and "AccentSoft" or "Border" })
		end
	end
	for index, name in ipairs(names) do
		local button = U.new("TextButton", {
			Name = name,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			FontFace = U.Font.Medium,
			TextSize = 13,
			Text = name,
			Position = UDim2.new((index - 1) / #names, 0, 0, 1),
			Size = UDim2.new(1 / #names, 0, 0, 20),
			ZIndex = 5,
			Theme = { BackgroundColor3 = "Section", TextColor3 = "DimText" },
			Parent = strip,
		}, { U.corner(3) })
		local stroke = U.stroke("Border")
		stroke.Parent = button
		self.count += 1
		local rows = U.new("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = self.count,
			ZIndex = 4,
			Parent = self.Rows,
		}, { U.list(3) })
		tabs[index] = { button = button, stroke = stroke, rows = rows }
		U.connect(button.MouseButton1Click, function()
			if picked ~= index then
				pick(index)
			end
		end)
		boxes[index] = setmetatable({ Sub = self.Sub, Title = self.Title, Rows = rows, count = 0, Owner = self, Reveal = function()
			pick(index)
		end }, Box)
	end
	pick(1)
	return table.unpack(boxes)
end

function Box:_row(height, label, automatic, _, opts)
	self.count += 1
	opts = opts or {}
	local row = U.new("Frame", {
		Name = "Row",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, height),
		AutomaticSize = automatic and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		LayoutOrder = self.count,
		ZIndex = 4,
		Parent = self.Rows,
	})
	if label and label ~= "" then
		table.insert(U.rows, { text = string.lower(label), label = label, row = row, sub = self.Sub, section = self.Title, box = self })
	end
	local parent = opts.Under and Options[opts.Under]
	if not parent then
		self.branch = nil
		return row
	end
	if self.branch then
		self.branch.Size = UDim2.new(0, 1, 1, 3)
	end
	self.branch = U.new("Frame", { Name = "Branch", BorderSizePixel = 0, Position = UDim2.fromOffset(6, -3), Size = UDim2.new(0, 1, 0.5, 3), ZIndex = 4,
		Theme = { BackgroundColor3 = "BorderLight" }, Parent = row })
	U.new("Frame", { Name = "Twig", BorderSizePixel = 0, Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(6, 1), ZIndex = 4,
		Theme = { BackgroundColor3 = "BorderLight" }, Parent = row })
	local inner = U.new("Frame", { Name = "Inner", BackgroundTransparency = 1, Position = UDim2.fromOffset(INDENT, 0), Size = UDim2.new(1, -INDENT, 1, 0),
		ZIndex = 4, Parent = row })
	local veil = U.new("Frame", { Name = "Veil", BorderSizePixel = 0, BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1), ZIndex = 20,
		Theme = { BackgroundColor3 = "Section" }, Parent = inner })
	parent:OnChanged(function(on)
		veil.Visible = not on
	end)
	return inner
end

function U.field(row, y, height)
	local field = U.new("TextButton", {
		Name = "Field",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.new(1, 0, 0, height or 22),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(3) })
	local stroke = U.stroke("Border")
	stroke.Parent = field
	return field, stroke
end

local function controlRow(box, name, opts)
	local tall = U.textWidth(name, 14, U.Font.Medium) > 138
	local row = box:_row(tall and ROW * 2 - 2 or ROW, name, false, false, opts)
	U.text({
		Name = "Label",
		Text = name,
		Position = tall and UDim2.new() or UDim2.new(SPLIT, 8, 0, 0),
		Size = tall and UDim2.new(1, 0, 0, ROW - 2) or UDim2.new(1 - SPLIT, -8, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	return U.new("Frame", {
		Name = "Control",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, tall and ROW - 2 or 0),
		Size = UDim2.new(tall and 1 or SPLIT, 0, 0, ROW),
		ZIndex = 5,
		Parent = row,
	})
end

function U.pickMode(anchor, bind)
	local modes = { { "Toggle", "Press to turn on or off" }, { "Hold", "On while held" }, { "Always", "Always on" } }
	local frame, close = U.popup(anchor, 190, #modes * 22 + 8)
	for index, mode in ipairs(modes) do
		local item = U.new("TextButton", { Name = mode[1], AutoButtonColor = false, Text = "", BorderSizePixel = 0, Position = UDim2.fromOffset(4, 4 + (index - 1) * 22),
			Size = UDim2.new(1, -8, 0, 22), ZIndex = 51, Theme = { BackgroundColor3 = bind.Mode == mode[1] and "Selected" or "Popup" }, Parent = frame }, { U.corner(3) })
		U.text({ Text = mode[1], TextSize = 13, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0, 50, 1, 0), ZIndex = 52, Parent = item })
		U.text({ Text = mode[2], TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -60, 1, 0),
			ZIndex = 52, Theme = { TextColor3 = "DimText" }, Parent = item })
		U.hover(item, item, bind.Mode == mode[1] and "Selected" or "Popup", "ElementHover")
		item.MouseButton1Click:Connect(function()
			bind:SetValue({ bind.Value, mode[1] })
			close()
		end)
	end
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
			FontFace = U.Font.Medium,
			TextSize = 12,
			Text = "",
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 7,
			Theme = { BackgroundColor3 = "Element", TextColor3 = "SubText" },
			Parent = slots,
		}, { U.corner(3), U.pad(0, 7, 0, 7) })
		U.new("UISizeConstraint", { MinSize = Vector2.new(36, 0), Parent = chip })
		local chipStroke = U.stroke("Border")
		chipStroke.Parent = chip
		reserve(52)
		local boundAt = -1
		local function refresh()
			chip.Text = bind.Mode == "Always" and "Always" or (U.keyName(bind.Key, true) .. (bind.Key and bind.Mode == "Hold" and " (hold)" or ""))
			U.paint(chip, { TextColor3 = (bind.Key or bind.Mode == "Always") and "Text" or "DimText" })
			U.paint(chipStroke, { Color = "Border" })
		end
		bind.Refresh = refresh
		refresh()
		U.connect(chip.MouseButton1Click, function()
			if U.cancelCapture then
				U.cancelCapture()
			end
			U.hideHint()
			chip.Text = "Press a key"
			U.paint(chipStroke, { Color = "Accent" })
			U.cancelCapture = refresh
			U.capture = function(key)
				U.cancelCapture = nil
				boundAt = os.clock()
				bind:SetValue(key)
				refresh()
			end
		end)
		U.connect(chip.MouseButton2Click, function()
			if not U.capture and not host.press and os.clock() - boundAt > 0.4 then
				U.hideHint()
				U.pickMode(chip, bind)
			end
		end)
		U.hover(chip, chip, "Element", "ElementHover")
		U.hint(chip, host.press and "Click, then press a key. Esc clears it." or "Click, then press a key. Esc clears it. Right-click for hold or always on.")
		if bind.Mode == "Always" then
			set(true)
		end
		render()
		return wrap
	end
	wrap.AddKeyPicker = wrap.AddKeybind
	function wrap:AddColorPicker(colorId, colorOpts)
		colorOpts = colorOpts or {}
		local first = typeof(colorOpts.Default) == "Color3" and colorOpts.Default or Color3.new(1, 1, 1)
		local colorOption = U.option(colorId, "ColorPicker", first)
		wrap.Color = colorOption
		local dot = U.new("TextButton", {
			Name = "Color",
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			BackgroundColor3 = colorOption.Value,
			Size = UDim2.fromOffset(26, 14),
			LayoutOrder = 1,
			ZIndex = 7,
			Parent = slots,
		}, { U.corner(3), U.stroke("BorderLight") })
		reserve(26)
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
			U.openColorPicker(dot, colorOption.Value, colorOpts.Text or (name .. " colour"), setColor, first)
		end)
		return wrap
	end
end

local function slotHolder(row)
	return U.new("Frame", {
		Name = "Slots",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 6,
		Parent = row,
	}, { U.list(6, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center }) })
end

function Box:AddToggle(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Toggle")
	local row = self:_row(ROW, name, false, false, opts)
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
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(3) })
	local checkStroke = U.stroke("BorderLight")
	checkStroke.Parent = check
	local tick = U.icon(check, "check", 12, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 7,
		Theme = { ImageColor3 = "OnAccent" } })
	local label = U.text({
		Name = "Label",
		Text = name,
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.new(1, -22, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Theme = { TextColor3 = "SubText" },
		Parent = row,
	})
	local slots = slotHolder(row)
	local slotWidth = 0
	local function reserve(amount)
		slotWidth += amount + 7
		label.Size = UDim2.new(1, -22 - slotWidth, 1, 0)
	end
	local hovered = false
	local function render()
		local on = option.Value
		U.paint(check, { BackgroundColor3 = on and "Accent" or (hovered and "ElementHover" or "Element") })
		U.paint(checkStroke, { Color = (on or hovered) and "Accent" or "BorderLight" })
		U.paint(label, { TextColor3 = (on or hovered) and "Text" or "SubText" })
		tick.Visible = on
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
	render()
	U.connect(button.MouseButton1Click, function()
		set(not option.Value)
	end)
	U.connect(button.MouseEnter, function()
		hovered = true
		render()
	end)
	U.connect(button.MouseLeave, function()
		hovered = false
		render()
	end)
	U.hint(button, opts.Hint)
	local wrap = { obj = option, Option = option }
	local host = { name = name, get = function()
		return option.Value
	end, set = set }
	slotKit(wrap, name, host, slots, reserve, nil, render)
	return wrap
end

local function slotRow(box, name, opts)
	local row = box:_row(ROW, name, false, false, opts)
	local label = U.text({
		Name = "Label",
		Text = name,
		Size = UDim2.fromScale(1, 1),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	local slots = slotHolder(row)
	local slotWidth = 0
	U.hint(row, opts and opts.Hint)
	return row, label, slots, function(amount)
		slotWidth += amount + 7
		label.Size = UDim2.new(1, -slotWidth, 1, 0)
	end
end

function Box:AddKeybind(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Keybind")
	local _, _, slots, reserve = slotRow(self, name, opts)
	local state = false
	local press = opts.Mode == "Press"
	local host = { name = name, press = press, get = function()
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
		U.refreshKeybindList()
		U.fire(opts.Callback, state)
	end
	local wrap = {}
	slotKit(wrap, name, host, slots, reserve, nil, function() end)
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
	local _, _, slots, reserve = slotRow(self, name, opts)
	local wrap = {}
	slotKit(wrap, name, { name = name, get = function()
		return false
	end, set = function() end }, slots, reserve, nil, function() end)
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
	local first = snap(opts.Default or min)
	local option = U.option(id, "Slider", first)
	option.Text = name
	option.Min, option.Max = min, max
	local row = controlRow(self, name, opts)
	local bar = U.new("TextButton", {
		Name = "Bar",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 1, -6),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(3) })
	local stroke = U.stroke("Border")
	stroke.Parent = bar
	local fill = U.new("Frame", {
		Name = "Fill",
		BorderSizePixel = 0,
		ZIndex = 6,
		Theme = { BackgroundColor3 = "AccentDark" },
		Parent = bar,
	}, { U.corner(3) })
	local grab = U.new("Frame", {
		Name = "Grab",
		BorderSizePixel = 0,
		Size = UDim2.new(0, 8, 1, 0),
		ZIndex = 7,
		Theme = { BackgroundColor3 = "AccentSoft" },
		Parent = bar,
	}, { U.corner(3) })
	local value = U.text({
		Name = "Value",
		TextStrokeColor3 = Color3.new(0, 0, 0),
		TextStrokeTransparency = 0.35,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
		Parent = bar,
	})
	local typing = U.new("TextBox", {
		Name = "Type",
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = "",
		FontFace = U.Font.Medium,
		TextSize = 13,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 9,
		Theme = { TextColor3 = "Text", BackgroundColor3 = "Element" },
		Parent = bar,
	}, { U.corner(3) })
	local zero = min < 0 and max > 0 and -min / (max - min) or 0
	local function render()
		local alpha = (option.Value - min) / (max - min)
		value.Text = string.format("%." .. rounding .. "f", option.Value) .. suffix
		local from, to = math.min(alpha, zero), math.max(alpha, zero)
		fill.Position = UDim2.new(from, -8 * from + (from > 0 and 4 or 0), 0, 0)
		fill.Size = UDim2.new(to - from, -8 * (to - from) + 4, 1, 0)
		grab.Position = UDim2.new(alpha, -8 * alpha, 0, 0)
	end
	local function set(wanted)
		wanted = snap(wanted)
		if option.Value == wanted then
			return
		end
		option.Value = wanted
		render()
		U.fire(opts.Callback, wanted)
		option:fire()
	end
	function option:SetValue(wanted)
		set(wanted)
	end
	render()
	local hovering, dragging, lastDown, frozen = false, false, 0, false
	local function paint()
		U.paint(stroke, { Color = (hovering or dragging) and "Accent" or "Border" })
	end
	U.drag(bar, function(position)
		local span = bar.AbsoluteSize.X - 8 * Library.Scale
		if span > 0 and not frozen then
			set(min + (max - min) * math.clamp((position.X - bar.AbsolutePosition.X - 4 * Library.Scale) / span, 0, 1))
		end
	end, function()
		U.closePopups()
		U.hideHint()
		dragging = true
		frozen = os.clock() - lastDown < 0.3
		lastDown = frozen and 0 or os.clock()
		if frozen then
			set(first)
		end
		paint()
	end, function()
		dragging, frozen = false, false
		paint()
	end)
	U.connect(bar.MouseEnter, function()
		hovering = true
		paint()
	end)
	U.connect(bar.MouseLeave, function()
		hovering = false
		paint()
	end)
	U.connect(bar.MouseButton2Click, function()
		U.hideHint()
		typing.Text = tostring(option.Value)
		typing.Visible = true
		typing:CaptureFocus()
		pcall(function()
			typing.SelectionStart, typing.CursorPosition = 1, #typing.Text + 1
		end)
	end)
	U.connect(typing.FocusLost, function()
		typing.Visible = false
		local typed = tonumber((typing.Text:gsub("[^%d%.%-]", "")))
		if typed then
			set(typed)
		end
	end)
	U.hint(bar, (opts.Hint and opts.Hint .. "\n" or "") .. "Right-click to type a number. Double-click to reset.")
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
		option.Default = table.clone(option.Value)
	else
		local default = opts.Default
		if type(default) == "number" and option.Values[default] ~= nil and not table.find(option.Values, default) then
			default = option.Values[default]
		end
		option.Value = default
		option.Default = default
	end
	local row = controlRow(self, name, opts)
	local button = U.new("TextButton", {
		Name = "Button",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 1),
		Size = UDim2.new(1, 0, 1, -2),
		ZIndex = 5,
		Theme = { BackgroundColor3 = "Element" },
		Parent = row,
	}, { U.corner(3) })
	local stroke = U.stroke("Border")
	stroke.Parent = button
	local valueLabel = U.text({
		Name = "Value",
		TextSize = 13,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(1, -31, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
		Parent = button,
	})
	local arrow = U.new("Frame", { Name = "Arrow", BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 20, 1, 0), ZIndex = 6, Theme = { BackgroundColor3 = "ElementHover" }, Parent = button }, { U.corner(3) })
	U.icon(arrow, "chevron-down", 13, { Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 7,
		Theme = { ImageColor3 = "Accent" } })
	local function render()
		local text
		if multi then
			local picked = {}
			for _, value in ipairs(option.Values) do
				if option.Value[tostring(value)] then
					table.insert(picked, tostring(value))
				end
			end
			text = #picked == 0 and "None" or (#picked == #option.Values and #picked > 1 and "All") or table.concat(picked, ", ")
		else
			text = option.Value ~= nil and tostring(option.Value) or "None"
		end
		valueLabel.Text = text
		U.paint(valueLabel, { TextColor3 = text == "None" and "DimText" or "Text" })
	end
	local function changed()
		render()
		U.fire(opts.Callback, option.Value)
		option:fire()
	end
	local close, refill
	local function open()
		U.hideHint()
		local tall = #option.Values > 8
		local extra = (tall and 26 or 0) + (multi and 26 or 0)
		local height = math.min(math.max(#option.Values, 1), 10) * 22 + 8 + extra
		local width = math.max(150, button.AbsoluteSize.X / math.max(Library.Scale, 0.01))
		local frame
		frame, close = U.popup(button, width, height, function()
			option.Open, close, refill = false, nil, nil
			U.paint(stroke, { Color = "Border" })
		end)
		option.Open = true
		U.paint(stroke, { Color = "Accent" })
		local filter, y, items = "", 4, {}
		if tall then
			local box = U.new("TextBox", {
				Name = "Search",
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				Text = "",
				PlaceholderText = "Search",
				FontFace = U.Font.Medium,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(4, 4),
				Size = UDim2.new(1, -8, 0, 22),
				ZIndex = 52,
				Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText", BackgroundColor3 = "Element" },
				Parent = frame,
			}, { U.corner(3), U.pad(0, 6, 0, 6) })
			box:GetPropertyChangedSignal("Text"):Connect(function()
				filter = string.lower(box.Text)
				if refill then
					refill()
				end
			end)
			y += 26
		end
		if multi then
			for index, word in ipairs({ "All", "None" }) do
				local pick = U.flatButton(frame, word, { TextSize = 13, Position = UDim2.new((index - 1) / 2, index == 1 and 4 or 2, 0, y),
					Size = UDim2.new(0.5, -6, 0, 20), ZIndex = 52 })
				pick.MouseButton1Click:Connect(function()
					local set = index == 1 and table.clone(option.Value) or {}
					for _, value in ipairs(option.Values) do
						local key = tostring(value)
						local match = filter == "" or string.find(string.lower(key), filter, 1, true) ~= nil
						if index == 1 and match then
							set[key] = true
						elseif index == 2 and not match then
							set[key] = option.Value[key]
						end
					end
					option.Value = set
					changed()
					for _, item in ipairs(items) do
						item()
					end
				end)
			end
			y += 26
		end
		local list = U.new("ScrollingFrame", {
			Name = "Items",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(4, y),
			Size = UDim2.new(1, -8, 1, -y - 4),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ZIndex = 52,
			Theme = { ScrollBarImageColor3 = "Accent" },
			Parent = frame,
		}, { U.list(0) })
		refill = function()
			table.clear(items)
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			for index, value in ipairs(option.Values) do
				local key = tostring(value)
				if filter == "" or string.find(string.lower(key), filter, 1, true) then
					local item = U.new("TextButton", { Name = key, AutoButtonColor = false, Text = "", BorderSizePixel = 0, Size = UDim2.new(1, -4, 0, 22),
						LayoutOrder = index, ZIndex = 53, Theme = { BackgroundColor3 = "Popup" }, Parent = list }, { U.corner(3) })
					local mark = multi and U.new("Frame", { Name = "Check", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0),
						Size = UDim2.fromOffset(12, 12), ZIndex = 54, Parent = item }, { U.corner(3), U.stroke("BorderLight") })
					local label = U.text({ Text = key, TextSize = 13, Position = UDim2.fromOffset(multi and 25 or 7, 0), Size = UDim2.new(1, multi and -29 or -11, 1, 0),
						TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 54, Parent = item })
					local hovered = false
					local function paint()
						local on
						if multi then
							on = option.Value[key] == true
							U.paint(mark, { BackgroundColor3 = on and "Accent" or "Element" })
						else
							on = option.Value == value
						end
						U.paint(label, { TextColor3 = (on or hovered) and "Text" or "SubText" })
						U.paint(item, { BackgroundColor3 = hovered and "ElementHover" or (on and not multi and "Selected" or "Popup") })
					end
					paint()
					table.insert(items, paint)
					item.MouseEnter:Connect(function()
						hovered = true
						paint()
					end)
					item.MouseLeave:Connect(function()
						hovered = false
						paint()
					end)
					item.MouseButton1Click:Connect(function()
						if multi then
							local set = table.clone(option.Value)
							set[key] = (not set[key]) or nil
							option.Value = set
							paint()
							changed()
						else
							option.Value = value
							option.Pending = nil
							changed()
							if close then
								close()
							end
						end
					end)
				end
			end
			if #items == 0 then
				U.text({ Text = #option.Values == 0 and "Nothing to pick" or "No matches", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
					Size = UDim2.new(1, 0, 0, 22), ZIndex = 53, Theme = { TextColor3 = "DimText" }, Parent = list })
			end
		end
		refill()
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
		if refill then
			refill()
		end
	end
	function option:SetValues(list)
		option.Values = list or {}
		local restored = false
		if multi then
			local wanted = table.clone(option.Value)
			for key in pairs(option.Pending or {}) do
				wanted[key] = true
			end
			local set = {}
			for _, item in ipairs(option.Values) do
				local key = tostring(item)
				if wanted[key] then
					restored = restored or not option.Value[key]
					set[key] = true
					wanted[key] = nil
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
		if refill then
			refill()
		end
	end
	render()
	U.connect(button.MouseButton1Click, function()
		if close then
			close()
		else
			open()
		end
	end)
	U.hover(button, button, "Element", "ElementHover")
	U.hint(button, opts.Hint)
	return option
end

function Box:AddInput(id, opts)
	opts = opts or {}
	local name = tostring(opts.Text or id or "Input")
	local option = U.option(id, "Input", tostring(opts.Default or ""))
	option.Text = name
	local row = controlRow(self, name, opts)
	local holder, stroke = U.field(row, 1, 20)
	holder.Size = UDim2.new(1, 0, 1, -2)
	local box = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = option.Value,
		PlaceholderText = tostring(opts.Placeholder or ""),
		FontFace = U.Font.Medium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(1, -14, 1, 0),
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
		U.paint(stroke, { Color = "Accent" })
	end)
	U.connect(box.FocusLost, function()
		U.paint(stroke, { Color = "Border" })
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
	U.hint(holder, opts.Hint)
	return option
end

function Box:AddButton(opts, func)
	if type(opts) == "string" then
		opts = { Text = opts, Func = func }
	end
	opts = opts or {}
	local name = tostring(opts.Text or "Button")
	local row = self:_row(24, name, false, true, opts)
	local button = U.flatButton(row, name, { TextSize = 13, FontFace = U.Font.Medium, Position = UDim2.fromOffset(0, 1), Size = UDim2.new(1, 0, 1, -2) })
	U.connect(button.MouseButton1Click, function()
		U.fire(opts.Func or opts.Callback)
	end)
	U.hint(button, opts.Hint)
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
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
		Theme = { TextColor3 = "DimText" },
		Parent = row,
	})
	U.new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), Parent = row })
	local api = { Instance = label }
	function api:SetText(value)
		pcall(function()
			label.Text = tostring(value)
		end)
	end
	return api
end

function Box:AddDivider()
	U.new("Frame", { Name = "Line", BorderSizePixel = 0, Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), ZIndex = 4,
		Theme = { BackgroundColor3 = "Border" }, Parent = self:_row(7) })
end

function Box:AddRow(height)
	return self:_row(tonumber(height) or 40)
end
