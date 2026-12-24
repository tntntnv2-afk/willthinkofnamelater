function U.touched()
end

function U.option(id, kind, value)
	local option = { Type = kind, Value = value, Default = value, Id = id, _callbacks = {} }
	function option:OnChanged(fn)
		table.insert(self._callbacks, fn)
		pcall(fn, self.Value)
	end
	function option:fire()
		U.touched(id)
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
