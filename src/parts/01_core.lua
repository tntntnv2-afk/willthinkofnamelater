if not game:IsLoaded() then
	game.Loaded:Wait()
end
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
	Scale = 1,
	Theme = {
		Background = Color3.fromHex("0a0a0a"),
		Sidebar = Color3.fromHex("0a0a0a"),
		Section = Color3.fromHex("0f0f0e"),
		Head = Color3.fromHex("1a1918"),
		HeadHover = Color3.fromHex("232220"),
		Element = Color3.fromHex("191918"),
		ElementAlt = Color3.fromHex("141413"),
		ElementHover = Color3.fromHex("262523"),
		Selected = Color3.fromHex("292825"),
		Popup = Color3.fromHex("121211"),
		Line = Color3.fromHex("1e1d1c"),
		Border = Color3.fromHex("272624"),
		BorderLight = Color3.fromHex("45423d"),
		Text = Color3.fromHex("ece9e2"),
		SubText = Color3.fromHex("aca89f"),
		DimText = Color3.fromHex("7d7971"),
		Accent = Color3.fromHex("ece9e2"),
		AccentDark = Color3.fromHex("45433e"),
		AccentSoft = Color3.fromHex("88857f"),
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
	local function tint(base, amount)
		return Color3.fromHex(base):Lerp(color, amount)
	end
	Library:SetTheme({
		Accent = color,
		AccentSoft = tint("0f0f0e", 0.55),
		AccentDark = tint("0f0f0e", 0.24),
		Head = tint("0f0f0e", 0.05),
		HeadHover = tint("0f0f0e", 0.12),
		Selected = tint("0f0f0e", 0.12),
		OnAccent = (color.R * 0.299 + color.G * 0.587 + color.B * 0.114) > 0.6 and Color3.fromHex("0a0a0a") or Color3.fromHex("ffffff"),
	})
end

function Library:OnUnload(fn)
	table.insert(U.unload, fn)
end
