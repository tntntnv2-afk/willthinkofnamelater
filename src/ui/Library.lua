local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local genv = (type(getgenv) == "function" and getgenv()) or _G
pcall(function()
	if genv.Evenesce and genv.Evenesce.Unload then
		genv.Evenesce:Unload()
	end
end)
pcall(function()
	if genv.Vesper and genv.Vesper.Unload then
		genv.Vesper:Unload()
	end
end)

local Library = {
	Name = "Vesper",
	Version = "1.0.0",
	Repo = "https://raw.githubusercontent.com/tntntnv2-afk/willthinkofnamelater/main/",
	Folder = "Vesper",
	Options = {},
	Toggles = {},
	Unloaded = false,
	MenuKey = Enum.KeyCode.RightControl,
	Scale = 0.85,
	Theme = {
		Background = Color3.fromHex("0a0a0a"),
		Sidebar = Color3.fromHex("060606"),
		Section = Color3.fromHex("101010"),
		Element = Color3.fromHex("171716"),
		ElementAlt = Color3.fromHex("121212"),
		ElementHover = Color3.fromHex("20201f"),
		Selected = Color3.fromHex("181817"),
		Line = Color3.fromHex("1c1c1b"),
		Border = Color3.fromHex("272726"),
		BorderLight = Color3.fromHex("3b3a37"),
		Text = Color3.fromHex("edeae2"),
		SubText = Color3.fromHex("a8a59e"),
		DimText = Color3.fromHex("6b6963"),
		Accent = Color3.fromHex("edeae2"),
		AccentDark = Color3.fromHex("2a2927"),
		AccentSoft = Color3.fromHex("edeae2"),
		OnAccent = Color3.fromHex("0a0a0a"),
		Good = Color3.fromHex("3ddc84"),
		Warn = Color3.fromHex("ffbe5c"),
		Bad = Color3.fromHex("ff6868"),
		Shadow = Color3.fromHex("000000"),
	},
}
genv.Vesper = Library

local U = {
	connections = {},
	unload = {},
	painted = setmetatable({}, { __mode = "k" }),
	keybinds = {},
	rows = {},
	popups = {},
	loops = {},
}
local Theme = Library.Theme
local Options = Library.Options

local FAMILY = "rbxasset://fonts/families/BuilderSans.json"
U.Font = {
	Regular = Font.new(FAMILY, Enum.FontWeight.Regular),
	Medium = Font.new(FAMILY, Enum.FontWeight.Medium),
	Semi = Font.new(FAMILY, Enum.FontWeight.SemiBold),
	Bold = Font.new(FAMILY, Enum.FontWeight.Bold),
}

function U.paint(instance, map)
	U.painted[instance] = map
	for property, key in pairs(map) do
		instance[property] = Theme[key]
	end
	return instance
end

function U.new(class, props, children)
	local instance = Instance.new(class)
	local parent, theme = nil, nil
	for property, value in pairs(props or {}) do
		if property == "Parent" then
			parent = value
		elseif property == "Theme" then
			theme = value
		else
			instance[property] = value
		end
	end
	if theme then
		U.paint(instance, theme)
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

function U.corner(radius)
	return U.new("UICorner", { CornerRadius = UDim.new(0, radius) })
end

U.Ease = {
	Fast = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Base = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Out = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
}

function U.play(instance, goals, info)
	local tween = TweenService:Create(instance, info or U.Ease.Base, goals)
	tween:Play()
	return tween
end

function U.stroke(key, thickness, transparency)
	return U.new("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		Theme = { Color = key or "Border" },
	})
end

function U.pad(top, right, bottom, left)
	return U.new("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or top or 0),
		PaddingBottom = UDim.new(0, bottom or top or 0),
		PaddingLeft = UDim.new(0, left or right or top or 0),
	})
end

function U.list(gap, horizontal, props)
	local layout = U.new("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for property, value in pairs(props or {}) do
		layout[property] = value
	end
	return layout
end

function U.text(props)
	local label = U.new("TextLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = U.Font.Medium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
	})
	local theme = props.Theme or { TextColor3 = "Text" }
	props.Theme = nil
	for property, value in pairs(props) do
		if property ~= "Parent" then
			label[property] = value
		end
	end
	U.paint(label, theme)
	if props.Parent then
		label.Parent = props.Parent
	end
	return label
end

function U.tween(instance, goals, duration, style, direction)
	local tween = TweenService:Create(instance,
		TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out), goals)
	tween:Play()
	return tween
end

function U.connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(U.connections, connection)
	return connection
end

function U.fire(fn, ...)
	if type(fn) == "function" then
		task.spawn(function(...)
			local ok, err = pcall(fn, ...)
			if not ok then
				warn("[Vesper] callback error: " .. tostring(err))
			end
		end, ...)
	end
end

function U.textWidth(value, size, font)
	local ok, bounds = pcall(function()
		local params = Instance.new("GetTextBoundsParams")
		params.Text = tostring(value)
		params.Size = size or 14
		params.Font = font or U.Font.Medium
		params.Width = 2000
		return TextService:GetTextBoundsAsync(params)
	end)
	if ok and bounds and bounds.X > 0 then
		return math.ceil(bounds.X)
	end
	return math.ceil(#tostring(value) * (size or 14) * 0.56)
end

function U.keyOf(value)
	if typeof(value) == "EnumItem" then
		return value
	end
	if value ~= nil and type(value) ~= "string" and type(value) ~= "number" and type(value) ~= "boolean" then
		local ok, kind = pcall(function()
			return value.EnumType
		end)
		if ok and (kind == Enum.KeyCode or kind == Enum.UserInputType) then
			return value
		end
	end
	if type(value) == "string" and value ~= "" and value ~= "None" then
		local ok, key = pcall(function()
			return Enum.KeyCode[value]
		end)
		if ok and key then
			return key
		end
		local okMouse, button = pcall(function()
			return Enum.UserInputType[value]
		end)
		if okMouse and button then
			return button
		end
	end
	return nil
end

U.KeyShort = {
	LeftControl = "LCtrl", RightControl = "RCtrl", LeftShift = "LShift", RightShift = "RShift", LeftAlt = "LAlt",
	RightAlt = "RAlt", MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3", Backquote = "`",
	CapsLock = "Caps", Return = "Enter", Escape = "Esc", Insert = "Ins", Delete = "Del", PageUp = "PgUp",
	PageDown = "PgDn", Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6",
	Seven = "7", Eight = "8", Nine = "9",
}

function U.keyName(key, short)
	if not key then
		return "None"
	end
	local name = typeof(key) == "EnumItem" and key.Name or tostring(key)
	return short and (U.KeyShort[name] or name) or name
end

function U.inputMatches(input, key)
	if not key then
		return false
	end
	if key.EnumType == Enum.KeyCode then
		return input.KeyCode == key
	end
	return input.UserInputType == key
end

function U.toSet(value)
	local set = {}
	if type(value) == "table" then
		for k, x in pairs(value) do
			if type(k) == "number" then
				set[tostring(x)] = true
			elseif x == true then
				set[k] = true
			end
		end
	end
	return set
end

function U.toList(value)
	local list = {}
	if type(value) == "table" then
		for k, x in pairs(value) do
			if type(k) == "number" then
				table.insert(list, x)
			elseif x == true then
				table.insert(list, k)
			end
		end
	end
	return list
end

function U.hasFiles()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
		and type(isfolder) == "function" and type(makefolder) == "function"
end

function U.ensureFolder(path)
	local built = ""
	for part in tostring(path):gmatch("[^/]+") do
		built = built == "" and part or (built .. "/" .. part)
		if not isfolder(built) then
			makefolder(built)
		end
	end
end

function U.guiParent()
	local ok, hidden = pcall(function()
		return type(gethui) == "function" and gethui() or nil
	end)
	if ok and hidden then
		return hidden
	end
	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

function Library:SetTheme(changes)
	for key, value in pairs(changes or {}) do
		if typeof(value) == "Color3" then
			Theme[key] = value
		end
	end
	for instance, map in pairs(U.painted) do
		if instance.Parent then
			for property, key in pairs(map) do
				pcall(function()
					instance[property] = Theme[key]
				end)
			end
		end
	end
	for _, fn in ipairs(U.onTheme or {}) do
		pcall(fn)
	end
end

function Library:SetAccent(color)
	if typeof(color) ~= "Color3" then
		return
	end
	local h, s, v = color:ToHSV()
	Library:SetTheme({
		Accent = color,
		AccentDark = Color3.fromHSV(h, s, v * 0.3),
		AccentSoft = color,
		OnAccent = (color.R * 0.299 + color.G * 0.587 + color.B * 0.114) > 0.55 and Color3.fromHex("0a0a0a") or Color3.fromHex("ffffff"),
	})
end

function Library:OnUnload(fn)
	table.insert(U.unload, fn)
end

do
	local Assets, cache, loading = {}, {}, {}
	local function isImage(data)
		if type(data) ~= "string" or #data < 8 then
			return false
		end
		return data:sub(2, 4) == "PNG" or data:sub(1, 2) == "\255\216"
	end
	function Library:DefineAsset(name, spec)
		Assets[name] = spec
		cache[name] = nil
		return spec
	end
	function Library:GetAsset(name)
		local spec = Assets[name]
		if not spec then
			return nil
		end
		while loading[name] do
			task.wait()
		end
		if cache[name] ~= nil then
			return cache[name] or nil
		end
		cache[name] = false
		local getAsset = getcustomasset or getsynasset
		if type(getAsset) ~= "function" or not U.hasFiles() then
			cache[name] = spec.Fallback or false
			return cache[name] or nil
		end
		loading[name] = true
		local ok, id = pcall(function()
			if spec.File then
				return isfile(spec.File) and getAsset(spec.File) or nil
			end
			local source = spec.Path or spec.Url or name
			local extension = source:match("%.(%w+)$") or "png"
			local base = source:match("([^/]+)%.%w+$") or name
			local folder = "Vesper/assets"
			local file = string.format("%s/%s_v%s.%s", folder, base, tostring(spec.Version or 1), extension)
			local cached = isfile(file) and readfile(file) or ""
			if not isImage(cached) then
				local data = game:HttpGet(spec.Url or (Library.Repo .. spec.Path))
				if not isImage(data) then
					return nil
				end
				U.ensureFolder(folder)
				writefile(file, data)
			end
			return getAsset(file)
		end)
		loading[name] = nil
		if ok and type(id) == "string" and id ~= "" then
			cache[name] = id
		else
			cache[name] = spec.Fallback or false
		end
		return cache[name] or nil
	end
	Library:DefineAsset("Icons", { Path = "assets/icons.png", Version = 1 })
	Library:DefineAsset("Logo", { Path = "assets/logo.png", Version = 2 })
	Library:DefineAsset("MarkV", { Path = "assets/mark_v.png", Version = 1 })
	Library:DefineAsset("MarkStar", { Path = "assets/mark_star.png", Version = 1 })

	local ICON_NAMES = { "sprout", "sword", "swords", "crosshair", "map-pin", "layout-grid", "settings", "star", "search", "x", "minus", "chevron-down", "chevron-right", "chevron-up", "chevron-left", "check", "eye", "eye-off", "user", "users", "zap", "shield", "target", "flame", "skull", "coins", "clock", "trophy", "package", "gem", "heart", "bell", "info", "triangle-alert", "lock", "lock-open", "refresh-cw", "play", "pause", "square", "plus", "copy", "trash-2", "folder", "save", "download", "upload", "palette", "monitor", "keyboard", "mouse-pointer-2", "wand-sparkles", "bot", "ghost", "footprints", "wind", "axe", "hammer", "compass", "globe", "server", "wifi", "activity", "chart-column", "list", "sliders-horizontal", "toggle-right", "sparkles", "moon", "sun", "droplet", "fish", "tree-pine", "mountain", "cloud", "store", "shopping-cart", "gift", "crown", "medal", "book-open", "scroll-text", "message-square", "link", "external-link", "log-out", "power", "rotate-ccw", "maximize-2", "minimize-2", "grip-vertical", "menu", "filter", "house", "circle-help", "circle-check", "circle-x", "flag", "bomb", "rocket", "pickaxe", "backpack", "dices", "sparkle", "shirt", "car", "plane", "anchor", "bug", "code", "terminal", "command", "fingerprint", "radar", "scan", "locate", "navigation", "route", "timer", "hourglass", "calendar", "award", "badge-check", "box", "boxes", "shuffle", "repeat", "infinity", "skip-forward", "fast-forward", "mic", "volume-2", "volume-x", "image", "camera", "video", "music", "gamepad-2", "joystick", "layout-dashboard", "wrench", "circle", "pin", "pin-off", "folder-open", "settings-2", "chevrons-up-down", "moon-star", "mouse-pointer-click", "type", "hash", "text-cursor-input", "circle-dot", "grip-horizontal", "panel-left", "bolt", "layers", "badge-info", "circle-alert", "undo-2", "pencil", "check-check", "globe-lock", "gauge", "signal" }
	local ICON_INDEX = {}
	for index, name in ipairs(ICON_NAMES) do
		ICON_INDEX[name] = index
	end
	local ALIASES = { home = "house", gear = "settings", close = "x", farm = "sprout", farms = "swords", combat = "crosshair",
		teleport = "map-pin", travel = "map-pin", misc = "wrench", main = "layout-dashboard", visuals = "eye", player = "user",
		safety = "shield", credits = "star", tornado = "wind" }
	local CELL, COLUMNS = 64, 16
	local function rectOf(name)
		if type(name) ~= "string" then
			return nil
		end
		local key = string.lower(name)
		local index = ICON_INDEX[key] or ICON_INDEX[ALIASES[key] or ""]
		if not index then
			return nil
		end
		return Vector2.new(((index - 1) % COLUMNS) * CELL, math.floor((index - 1) / COLUMNS) * CELL)
	end
	function U.setIcon(image, name)
		local rect = rectOf(name)
		image.Visible = rect ~= nil
		if rect then
			image.ImageRectOffset = rect
			image.ImageRectSize = Vector2.new(CELL, CELL)
		end
	end
	function U.icon(parent, name, size, props)
		props = props or {}
		local image = U.new("ImageLabel", {
			Name = "Icon",
			BackgroundTransparency = 1,
			Image = "",
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(size or 16, size or 16),
			Position = props.Position or UDim2.new(),
			AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
			LayoutOrder = props.LayoutOrder or 0,
			ZIndex = props.ZIndex or 1,
			Theme = props.Theme or { ImageColor3 = "SubText" },
			Parent = parent,
		})
		U.setIcon(image, name)
		task.spawn(function()
			local id = Library:GetAsset("Icons")
			if id and image.Parent then
				image.Image = id
			end
		end)
		return image
	end
	function Library:HasIcon(name)
		return rectOf(name) ~= nil
	end
	function Library:Icon(parent, name, size, props)
		return U.icon(parent, name, size, props)
	end
	local STAR_Y, STAR_SIZE = 58 / 256, 96 / 256
	local function markImage(holder, name, asset, props)
		props.Name = name
		props.BackgroundTransparency = 1
		props.ScaleType = Enum.ScaleType.Fit
		props.Image = Library.MarkImages and Library.MarkImages[asset] or ""
		props.ZIndex = props.ZIndex or holder.ZIndex
		props.Parent = holder
		local image = U.new("ImageLabel", props)
		if image.Image == "" then
			task.spawn(function()
				local id = Library:GetAsset(asset)
				if id then
					Library.MarkImages = Library.MarkImages or {}
					Library.MarkImages[asset] = id
					if image.Parent then
						image.Image = id
					end
				end
			end)
		end
		return image
	end
	function U.star(parent, size, props)
		props = props or {}
		props.Size = UDim2.fromOffset(size, size)
		props.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
		props.Rotation = props.Rotation or 0
		return markImage(parent, "Sparkle", "MarkStar", props)
	end
	function U.starfield(parent, count, life, active, look)
		look = look or {}
		local alive = true
		local function spawn()
			local size = math.random(4, 9)
			local star = U.star(parent, size, {
				Position = UDim2.fromScale(0.06 + math.random() * 0.9, 0.12 + math.random() * 0.76),
				ImageTransparency = 1,
				Rotation = math.random(0, 89),
				ZIndex = parent.ZIndex,
			})
			local glow = (look.Glow or 0.45) + math.random() * 0.35
			local rise = (look.Rise or 0.5) + math.random() * (look.Rise or 0.5) * 1.2
			U.tween(star, { ImageTransparency = glow, Rotation = star.Rotation + 45 }, rise, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			task.delay(rise, function()
				if star.Parent then
					U.tween(star, { ImageTransparency = 1, Rotation = star.Rotation + 45 }, rise, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
					task.wait(rise + 0.05)
					star:Destroy()
				end
			end)
		end
		task.spawn(function()
			local stopAt = life and (os.clock() + life) or math.huge
			for _ = 1, math.max(1, math.floor(count / 2)) do
				spawn()
			end
			while alive and parent.Parent and not Library.Unloaded and os.clock() < stopAt do
				task.wait(0.18 + math.random() * 0.3)
				if alive and parent.Parent and Library.LogoMotion ~= false and (not active or active()) then
					local shown = 0
					for _, child in ipairs(parent:GetChildren()) do
						if child.Name == "Sparkle" then
							shown += 1
						end
					end
					for _ = 1, math.min(look.Burst or 1, count - shown) do
						spawn()
					end
				end
			end
		end)
		return function()
			alive = false
		end
	end
	function Library:Starfield(parent, count, active, look)
		return U.starfield(parent, tonumber(count) or 8, nil, active, look)
	end
	function Library:Logo(parent, size, props)
		return U.logo(parent, size or 18, props)
	end
	function U.logo(parent, size, props)
		props = props or {}
		local holder = U.new("Frame", {
			Name = "Logo",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Position = props.Position or UDim2.new(),
			AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
			LayoutOrder = props.LayoutOrder or 0,
			ZIndex = props.ZIndex or 1,
			Parent = parent,
		})
		local body = markImage(holder, "V", "MarkV", { Size = UDim2.fromScale(1, 1) })
		local star = markImage(holder, "Star", "MarkStar", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, STAR_Y),
			Size = UDim2.fromScale(STAR_SIZE, STAR_SIZE),
		})
		local starScale = U.new("UIScale", { Scale = 1, Parent = star })
		local api = { Holder = holder, V = body, Star = star }
		function api:Fade(transparency, info)
			U.play(body, { ImageTransparency = transparency }, info)
			U.play(star, { ImageTransparency = transparency }, info)
		end
		function api:Twinkle()
			if not star.Parent then
				return
			end
			star.Rotation = 0
			U.tween(star, { Rotation = 90 }, 0.9, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
			U.tween(starScale, { Scale = 1.45 }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			task.delay(0.3, function()
				if star.Parent then
					U.tween(starScale, { Scale = 1 }, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				end
			end)
		end
		function api:Enter()
			body.ImageTransparency = 1
			body.Position = UDim2.fromScale(0, 0.12)
			star.ImageTransparency = 1
			star.Position = UDim2.fromScale(0.5, STAR_Y - 0.6)
			star.Rotation = -180
			starScale.Scale = 0.4
			U.tween(body, { ImageTransparency = 0, Position = UDim2.new() }, 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			task.delay(0.18, function()
				if not star.Parent then
					return
				end
				U.tween(star, { ImageTransparency = 0, Position = UDim2.fromScale(0.5, STAR_Y), Rotation = 0 }, 0.55,
					Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				U.tween(starScale, { Scale = 1 }, 0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end)
		end
		if props.Animate ~= false then
			task.spawn(function()
				task.wait(props.Delay or (1.2 + math.random() * 1.5))
				while holder.Parent and not Library.Unloaded do
					if Library.LogoMotion ~= false and star.ImageTransparency < 0.5 then
						api:Twinkle()
					end
					task.wait(3.6 + math.random() * 1.8)
				end
			end)
		end
		return holder, api
	end
end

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

function U.popup(anchor, width, height, onClose)
	U.closePopups()
	local layer = U.popupLayer
	local scale = Library.Scale
	local origin = anchor.AbsolutePosition - layer.AbsolutePosition
	local size = anchor.AbsoluteSize
	local view = layer.AbsoluteSize
	width = width or (size.X / scale)
	local x = math.clamp(origin.X, 4, math.max(4, view.X - width * scale - 4))
	local y = origin.Y + size.Y + 6
	if y + height * scale > view.Y - 4 and origin.Y - height * scale - 6 > 4 then
		y = origin.Y - height * scale - 6
	end
	local frame = U.new("TextButton", {
		Name = "Popup",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(width, height),
		ZIndex = 50,
		Theme = { BackgroundColor3 = "ElementAlt" },
		Parent = layer,
	}, { U.corner(10), U.stroke("Line"), U.new("UIScale", { Scale = scale }) })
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

function U.openColorPicker(anchor, color, title, apply)
	local frame = U.popup(anchor, 216, 222)
	local h, s, v = color:ToHSV()
	U.text({
		Text = tostring(title or "Colour"),
		TextSize = 13,
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -24, 0, 18),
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
	}, { U.corner(8) })
	local white = U.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 52, Parent = square },
		{ U.corner(8) })
	U.new("UIGradient", {
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
		Parent = white,
	})
	local black = U.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), ZIndex = 53, Parent = square },
		{ U.corner(8) })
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
	}, { U.corner(7), U.stroke("Line") })
	local hexHolder = U.new("Frame", {
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(48, 184),
		Size = UDim2.fromOffset(156, 28),
		ZIndex = 51,
		Theme = { BackgroundColor3 = "Element" },
		Parent = frame,
	}, { U.corner(7), U.stroke("Line") })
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
		task.spawn(pcall, function()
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
			local sky = U.new("Frame", {
				Name = "Sky",
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 80,
				Parent = card,
			})
			U.starfield(sky, 7, math.max(0.5, duration - 0.6))
			U.tween(card, { Position = UDim2.new() }, 0.35, Enum.EasingStyle.Back)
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
			if not bind.Hidden and (bind.Key or bind.Mode == "Always") then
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

function U.buildPerformance(tab, saved)
	local Lighting = game:GetService("Lighting")
	local page = tab:AddSubTab("Performance")
	local originals = setmetatable({}, { __mode = "k" })
	local function remember(instance, property)
		local store = originals[instance]
		if not store then
			store = {}
			originals[instance] = store
		end
		if store[property] == nil then
			local ok, value = pcall(function()
				return instance[property]
			end)
			if ok then
				store[property] = { value }
			end
		end
	end
	local function change(instance, property, value)
		remember(instance, property)
		pcall(function()
			instance[property] = value
		end)
	end
	local function restore(instance, property)
		local store = originals[instance]
		local kept = store and store[property]
		if kept then
			store[property] = nil
			pcall(function()
				instance[property] = kept[1]
			end)
		end
	end

	local EMITTERS = { ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true }
	local EFFECTS = { BloomEffect = true, BlurEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true }
	local rules = {
		particles = { on = false, match = function(instance)
			return EMITTERS[instance.ClassName] == true
		end, props = { Enabled = false } },
		materials = { on = false, match = function(instance)
			return instance:IsA("BasePart") and not instance:IsA("Terrain")
		end, props = { Material = Enum.Material.SmoothPlastic, Reflectance = 0 } },
		textures = { on = false, match = function(instance)
			return instance:IsA("Decal") or instance:IsA("Texture")
		end, props = { Transparency = 1 } },
		effects = { on = false, match = function(instance)
			return EFFECTS[instance.ClassName] == true
		end, props = { Enabled = false } },
	}
	local function applyRule(rule, instance)
		for property, value in pairs(rule.props) do
			change(instance, property, value)
		end
	end
	local function undoRule(rule, instance)
		for property in pairs(rule.props) do
			restore(instance, property)
		end
	end
	local function roots(name)
		if name == "effects" then
			return { Lighting, workspace.CurrentCamera }
		end
		return { workspace }
	end
	local runId = {}
	local function sweep(name, enable)
		local rule = rules[name]
		runId[name] = (runId[name] or 0) + 1
		local mine = runId[name]
		task.spawn(function()
			for _, root in ipairs(roots(name)) do
				if root then
					local count = 0
					for _, instance in ipairs(root:GetDescendants()) do
						if runId[name] ~= mine or Library.Unloaded then
							return
						end
						local ok, hit = pcall(rule.match, instance)
						if ok and hit then
							if enable then
								applyRule(rule, instance)
							else
								undoRule(rule, instance)
							end
						end
						count += 1
						if count % 1500 == 0 then
							task.wait()
						end
					end
				end
			end
		end)
	end
	local function onAdded(instance)
		for name, rule in pairs(rules) do
			if rule.on and (name ~= "effects") then
				local ok, hit = pcall(rule.match, instance)
				if ok and hit then
					applyRule(rule, instance)
				end
			end
		end
	end
	U.connect(workspace.DescendantAdded, onAdded)
	U.connect(Lighting.DescendantAdded, function(instance)
		local rule = rules.effects
		if rule.on then
			local ok, hit = pcall(rule.match, instance)
			if ok and hit then
				applyRule(rule, instance)
			end
		end
	end)
	local function setRule(name, enable)
		rules[name].on = enable
		sweep(name, enable)
	end

	local focused = true
	local capChoice = "Game default"
	local lowUnfocused, hideUnfocused, hideAlways = false, false, false
	local canCap = type(setfpscap) == "function"
	local function capNumber()
		if capChoice == "Unlimited" then
			return 0
		end
		return tonumber(capChoice) or 60
	end
	local function applyCap()
		if not canCap then
			return
		end
		if lowUnfocused and not focused then
			pcall(setfpscap, 15)
		elseif capChoice ~= "Game default" or lowUnfocused then
			pcall(setfpscap, capNumber())
		end
	end
	local function applyRender()
		local draw = not hideAlways and not (hideUnfocused and not focused)
		pcall(function()
			RunService:Set3dRenderingEnabled(draw)
		end)
	end
	U.connect(UserInputService.WindowFocusReleased, function()
		focused = false
		applyCap()
		applyRender()
	end)
	U.connect(UserInputService.WindowFocused, function()
		focused = true
		applyCap()
		applyRender()
	end)

	local quality = { on = false }
	local function setQuality(enable)
		quality.on = enable
		pcall(function()
			local rendering = settings().Rendering
			if enable then
				change(rendering, "QualityLevel", Enum.QualityLevel.Level01)
			else
				restore(rendering, "QualityLevel")
			end
		end)
	end
	local function setShadows(enable)
		if enable then
			change(Lighting, "GlobalShadows", false)
		else
			restore(Lighting, "GlobalShadows")
		end
	end
	local function setWater(enable)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if not terrain then
			return
		end
		for property, value in pairs({ WaterWaveSize = 0, WaterWaveSpeed = 0, WaterReflectance = 0, WaterTransparency = 1 }) do
			if enable then
				change(terrain, property, value)
			else
				restore(terrain, property)
			end
		end
		pcall(function()
			if type(sethiddenproperty) == "function" then
				sethiddenproperty(terrain, "Decoration", not enable)
			end
		end)
	end

	local toggles = {}
	local function toggle(box, key, text, apply)
		local id = "__vesper_perf_" .. key
		box:AddToggle(id, { Text = text, Default = false, Callback = function(on)
			apply(on)
			U.writeMenu("perf_" .. key, on)
		end })
		table.insert(toggles, { id = id, key = key })
	end

	local frames = page:AddLeftGroupbox("Frame rate", "gauge")
	local CAPS = { "Game default", "30", "60", "120", "144", "240", "Unlimited" }
	frames:AddDropdown("__vesper_perf_cap", { Text = "FPS limit", Values = CAPS, Default = "Game default", Callback = function(value)
		capChoice = value or "Game default"
		U.writeMenu("perf_cap", capChoice)
		if not canCap and capChoice ~= "Game default" then
			Library:Notify("Performance", "Your executor can't change the FPS limit.", 5)
			return
		end
		applyCap()
	end })
	toggle(frames, "lowUnfocused", "15 FPS while tabbed out", function(on)
		lowUnfocused = on
		if on and not canCap then
			Library:Notify("Performance", "Your executor can't change the FPS limit.", 5)
		end
		applyCap()
	end)
	toggle(frames, "hideUnfocused", "Stop drawing while tabbed out", function(on)
		hideUnfocused = on
		applyRender()
	end)
	toggle(frames, "hideAlways", "Stop drawing the game", function(on)
		hideAlways = on
		applyRender()
	end)
	frames:AddLabel("Stop drawing blanks the game view but keeps scripts and this menu running. It is the biggest saving for AFK farming.")

	local graphics = page:AddRightGroupbox("Graphics", "layers")
	toggle(graphics, "quality", "Lowest graphics quality", setQuality)
	toggle(graphics, "shadows", "No shadows", setShadows)
	toggle(graphics, "effects", "No bloom, blur or sun rays", function(on)
		setRule("effects", on)
	end)
	toggle(graphics, "particles", "No particles or trails", function(on)
		setRule("particles", on)
	end)
	toggle(graphics, "materials", "Flat materials", function(on)
		setRule("materials", on)
	end)
	toggle(graphics, "textures", "Hide decals and textures", function(on)
		setRule("textures", on)
	end)
	toggle(graphics, "water", "Flat water, no grass", setWater)
	graphics:AddButton({ Text = "Turn everything off", Func = function()
		for _, entry in ipairs(toggles) do
			if Options[entry.id].Value then
				Options[entry.id]:SetValue(false)
			end
		end
		Options.__vesper_perf_cap:SetValue("Game default")
		capChoice = "Game default"
		U.writeMenu("perf_cap", capChoice)
	end })

	Library:OnUnload(function()
		for name, rule in pairs(rules) do
			if rule.on then
				rule.on = false
				runId[name] = (runId[name] or 0) + 1
				for _, root in ipairs(roots(name)) do
					if root then
						for _, instance in ipairs(root:GetDescendants()) do
							local ok, hit = pcall(rule.match, instance)
							if ok and hit then
								undoRule(rule, instance)
							end
						end
					end
				end
			end
		end
		setQuality(false)
		setShadows(false)
		setWater(false)
		pcall(function()
			RunService:Set3dRenderingEnabled(true)
		end)
	end)

	task.defer(function()
		if type(saved.perf_cap) == "string" and table.find(CAPS, saved.perf_cap) and saved.perf_cap ~= "Game default" then
			capChoice = saved.perf_cap
			Options.__vesper_perf_cap:SetValue(saved.perf_cap)
			applyCap()
		end
		for _, entry in ipairs(toggles) do
			if saved["perf_" .. entry.key] == true then
				Options[entry.id]:SetValue(true)
			end
		end
	end)
end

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
