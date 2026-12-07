function U.option(id, kind, value)
	local option = { Type = kind, Value = value, Id = id, _callbacks = {} }
	function option:OnChanged(fn)
		table.insert(self._callbacks, fn)
		pcall(fn, self.Value)
	end
	function option:fire()
		for _, fn in ipairs(self._callbacks) do
			task.spawn(pcall, fn, self.Value)
		end
	end
	if id then
		Options[id] = option
		if kind == "Toggle" then
			Library.Toggles[id] = option
		end
	end
	return option
end

function U.typing()
	local ok, box = pcall(function()
		return UserInputService:GetFocusedTextBox()
	end)
	return ok and box ~= nil
end

function U.closePopups(except)
	for popup, close in pairs(U.popups) do
		if popup ~= except then
			pcall(close)
		end
	end
end

do
	local MODES = { "Toggle", "Hold", "Always" }
	function U.keybind(id, opts, host)
		opts = opts or {}
		local key = U.keyOf(opts.Default)
		local option = U.option(id, "KeyPicker", key and key.Name or "None")
		option.Mode = table.find(MODES, opts.Mode) and opts.Mode or "Toggle"
		option.Name = opts.Text or host.name
		option.Key = key
		option.Host = host
		option.Active = false
		function option:SetValue(value)
			local mode = nil
			if typeof(value) == "table" then
				value, mode = value[1], value[2]
			end
			local newKey = U.keyOf(value)
			self.Key = newKey
			self.Value = newKey and newKey.Name or "None"
			if table.find(MODES, mode) and not self.Press then
				self.Mode = mode
			end
			if self.Refresh then
				self.Refresh()
			end
			if self.Mode == "Always" then
				host.set(true)
			end
			U.refreshKeybindList()
			self:fire()
		end
		function option:CycleMode()
			if self.Press then
				return
			end
			self.Mode = MODES[(table.find(MODES, self.Mode) or 1) % #MODES + 1]
			if self.Mode == "Always" then
				host.set(true)
			end
			if self.Refresh then
				self.Refresh()
			end
			U.refreshKeybindList()
			self:fire()
		end
		table.insert(U.keybinds, option)
		return option
	end

	U.connect(UserInputService.InputBegan, function(input, processed)
		if Library.Unloaded then
			return
		end
		if U.capture then
			local capture = U.capture
			if input.UserInputType == Enum.UserInputType.Keyboard then
				U.capture = nil
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					capture(nil)
				else
					capture(input.KeyCode)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
				U.capture = nil
				capture(input.UserInputType)
			end
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and U.typing() then
			return
		end
		if input.KeyCode == Library.MenuKey and input.UserInputType == Enum.UserInputType.Keyboard then
			Library:Toggle()
			return
		end
		if processed and input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		for _, bind in ipairs(U.keybinds) do
			if bind.Key and U.inputMatches(input, bind.Key) then
				if bind.Mode == "Toggle" then
					bind.Host.set(not bind.Host.get())
				elseif bind.Mode == "Hold" then
					bind.Active = true
					bind.Host.set(true)
				end
			end
		end
	end)
	U.connect(UserInputService.InputEnded, function(input)
		if Library.Unloaded then
			return
		end
		for _, bind in ipairs(U.keybinds) do
			if bind.Mode == "Hold" and bind.Active and bind.Key and U.inputMatches(input, bind.Key) then
				bind.Active = false
				bind.Host.set(false)
			end
		end
	end)
end

function U.refreshKeybindList()
	if U.renderKeybindList then
		pcall(U.renderKeybindList)
	end
end

function U.pointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

function U.drag(handle, onMove, onStart, onStop)
	local active = nil
	U.connect(handle.InputBegan, function(input)
		if not U.pointer(input) or active then
			return
		end
		active = input
		if onStart then
			onStart(input)
		end
		onMove(input.Position)
		local moved, ended
		moved = UserInputService.InputChanged:Connect(function(changed)
			if changed.UserInputType == Enum.UserInputType.MouseMovement or changed == active then
				onMove(changed.Position)
			end
		end)
		ended = UserInputService.InputEnded:Connect(function(finished)
			if finished == active or (active.UserInputType == Enum.UserInputType.MouseButton1 and finished.UserInputType == Enum.UserInputType.MouseButton1) then
				active = nil
				moved:Disconnect()
				ended:Disconnect()
				if onStop then
					onStop()
				end
			end
		end)
	end)
end

function U.hover(button, target, normalKey, hoverKey, property)
	property = property or "BackgroundColor3"
	U.connect(button.MouseEnter, function()
		U.tween(target, { [property] = Theme[hoverKey] }, 0.12)
	end)
	U.connect(button.MouseLeave, function()
		U.tween(target, { [property] = Theme[normalKey] }, 0.16)
	end)
end

function U.ripple(button)
	button.ClipsDescendants = true
	U.connect(button.InputBegan, function(input)
		if not U.pointer(input) then
			return
		end
		local origin = button.AbsolutePosition
		local scale = math.max(Library.Scale, 0.01)
		local reach = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2 / scale
		local wave = U.new("Frame", {
			Name = "Wave",
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset((input.Position.X - origin.X) / scale, (input.Position.Y - origin.Y) / scale),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 0.7,
			ZIndex = button.ZIndex + 1,
			Parent = button,
		}, { U.new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		local grow = TweenService:Create(wave, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.fromOffset(reach, reach), BackgroundTransparency = 1 })
		grow.Completed:Connect(function()
			wave:Destroy()
		end)
		grow:Play()
	end)
end

function U.press(button, amount)
	local scale = U.new("UIScale", { Scale = 1, Parent = button })
	U.connect(button.InputBegan, function(input)
		if U.pointer(input) then
			U.play(scale, { Scale = amount or 0.97 }, U.Ease.Fast)
		end
	end)
	U.connect(button.InputEnded, function(input)
		if U.pointer(input) then
			U.play(scale, { Scale = 1 }, U.Ease.Spring)
		end
	end)
	U.connect(button.MouseLeave, function()
		if scale.Scale ~= 1 then
			U.play(scale, { Scale = 1 }, U.Ease.Base)
		end
	end)
	return scale
end

function U.sweep(parent, inset)
	local line = U.new("Frame", {
		Name = "Sweep",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(inset or 14, 0),
		Size = UDim2.new(1, -(inset or 14) * 2, 0, 1),
		ZIndex = (parent.ZIndex or 1) + 2,
		Theme = { BackgroundColor3 = "Accent" },
		Parent = parent,
	})
	local glow = U.new("UIGradient", {
		Offset = Vector2.new(-0.6, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = line,
	})
	local loop = TweenService:Create(glow, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Offset = Vector2.new(0.6, 0) })
	loop:Play()
	table.insert(U.loops, loop)
	return line
end

function U.shade(parent, top, bottom, rotation)
	return U.new("UIGradient", {
		Rotation = rotation or 90,
		Color = ColorSequence.new(top or Color3.new(1, 1, 1), bottom or Color3.fromRGB(215, 213, 207)),
		Parent = parent,
	})
end

local GLYPHS = "ABCDEFGHJKLMNPQRSTUVWXYZ0123456789#%&/<>"
local scrambling = setmetatable({}, { __mode = "k" })
function U.scramble(label, text)
	text = tostring(text or "")
	if label.Text == text and not scrambling[label] then
		return
	end
	local token = {}
	scrambling[label] = token
	local length = #text
	if length == 0 or length > 40 then
		label.Text = text
		scrambling[label] = nil
		return
	end
	task.spawn(function()
		local steps = math.min(length + 4, 14)
		for step = 1, steps do
			if scrambling[label] ~= token or Library.Unloaded then
				return
			end
			local shown = math.floor(length * step / steps)
			local out = table.create(length)
			for index = 1, length do
				local char = string.sub(text, index, index)
				if index <= shown or char == " " then
					out[index] = char
				else
					local pick = math.random(1, #GLYPHS)
					out[index] = string.sub(GLYPHS, pick, pick)
				end
			end
			label.Text = table.concat(out)
			task.wait(0.022)
		end
		if scrambling[label] == token then
			label.Text = text
			scrambling[label] = nil
		end
	end)
end
