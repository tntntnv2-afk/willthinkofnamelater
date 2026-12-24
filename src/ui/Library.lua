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

do
	local Assets, cache, loading = {}, {}, {}
	local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local function decode(text)
		local value, bits, bytes = 0, 0, {}
		for index = 1, #text do
			local found = string.find(LETTERS, string.sub(text, index, index), 1, true)
			if found then
				value = value * 64 + found - 1
				bits += 6
				if bits >= 8 then
					bits -= 8
					local part = 2 ^ bits
					table.insert(bytes, string.char(value // part))
					value %= part
				end
			end
		end
		return table.concat(bytes)
	end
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
			local source = spec.Name or spec.Path or spec.Url or name
			local extension = source:match("%.(%w+)$") or "png"
			local base = source:match("([^/]+)%.%w+$") or spec.Name or name
			local folder = "Vesper/assets"
			local file = string.format("%s/%s_v%s.%s", folder, base, tostring(spec.Version or 1), extension)
			local cached = isfile(file) and readfile(file) or ""
			if not isImage(cached) then
				local data = spec.Data and decode(spec.Data) or game:HttpGet(spec.Url or (Library.Repo .. spec.Path))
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
	Library:DefineAsset("Logo", { Name = "logo_mark", Version = 3, Data = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAIXUlEQVR42u1di23cOBClhWuAV4KuBLoEpYRNCbslaEvQlhCVYJVglRCWEJVwLMHnBSiA4JHiSCuJQ3IGEBA7iS2bb/5vhm9fX1+MpFyp6FdAACApWP468GvX+uHG5yb9KPrV5wmA54Ffvp+r/rNP5PfTfz8DgSGuvO0YBLb64Sv+z/PwHxoMBIREAfDU9I/vR7zwNZ6Hf9MWgSShIPB5+J8vHj7TVuNDWxCSRAAwH1q94/t0+iFJAADtDprv+7pXOhrcMcBT6/8c+F7PmOBdp4wkCC3A0RrKKR7ADYDmhHe7rEwpSU4CAD/I98f6PgSADQdzljR0RGUDgFwAQgCcWbKt6YjKBgD1B5AC4Kz8nOoASNNASQAoGwBnde1GOiKcABhP8M+SLABeAChN4jhSejoehpoQwnVDiB+k/e90PLjbwU8rcD8o9bvR0aTBCOo1p29PuZ2YZTBiBb8ud4PI8WrK95MOH1waV5gGQ+768KaNJv+hfT4d/v8P/KJ5l/86ng/NzeAYaOHzCzf6pRvPi82VRKnTSWICMy/ppl3RD+m1IqqYAHABYp4OMkvIVONniw2wX8BW+KQVaNqaOr/RdDAqEQCmtUt55thJYZoNJGGryS8fC/7cd8Cz25XYhkNJ1ms+D3RgzeFaZXxeYQkCSbbFSb8XzP7zgH8c1Reh/QDxJeTz70c2xQgA8VO9JtATGVIZDyfZv5n282gAVAhLnKVIaJeCPKNIViEoenRaE5rCtP+KgQ8RywUI/Qu4FsoB6ALNs2fQ9w9LfEmUD/WNBgB3gOJSQG8AjfafDYArYPlDdxLfMKaEhl7VmUpQIWyEXAsI/liAcT2VvCiyzTgraADt3b70TaE84z1BLYBuL2lVbHjRJEu04dNgo8LHBsC0MG72i+VX9oWQO4oFALei/yaj4tDM7UM3CFMhywCkIy0sJfUrEgAK4DcvLP/gL9qu5CqSuTfN/GhZgSkzK3DFlvphsgDcOnAXAOrErQCqwg82C+ADhcrECnSYtf9sAKiF4G+y/L60yJApWgFI00fGXoJxtgVQnjhAAqxBlxnhA8UOhLNjAAm0DqZV4AlaAYj2Kwyt7ypi4QcaDJp/bjPTfkUWwJ0OuoJBBaynp6D9aFbgxAaAaeZdDKHJAZAuA+0fsSzAiu0C1IqP+YquGkNOaOlLvTlUWVbArP+73IDp/4Xx923C2q8w7T+MUQkcPX6eA7IBZYBFJKz9qmQAyICZVwvBoEAcC7TAIthQ+uXRckHLXW5AeFLCBhFrSAS0X8WifGEEwOTI+ccFC2BrkEBYF+iAZfCero9fjgNcRaGlYBDDxVICMOErsAV/sQEgF/z8JeAmzI8xXC8H1X6UN6VjsACzPx8CnUM7C5AG4YJH5PlDtB/t8usqIhl0Ami4LxhcS7iMpf2zlZJYl2DGZARJoIb7gkHTarSRtF8EDr/Gvvo+JgBGQEOILVgBHpk21gEALrC0fVMAgLA+JzxWgnn+TXcyzVsEAr8ac/CHAQCTw6fbWq0C62Rs3kCLRPtH7MEfFlZwyApwwD4hEyhnZARr5hbRBn9YAeCaE4AUYuRJ+wU4cMJ3Tg0fjOV9Y8jeAOBWtM83bBm7ItB+jrXyh3E0bEs2EMMKQLRfWqmfIgCw1ZdQbt18LQ62AhCyRxK5PzYAjAdcHL03bawGzvfX2Dh/KQBgcmj8ZYMbUCtn8o7QfpFK8IdtP8Cw4NPXAECtXMi0l/YrAyBTSnceYwWAryEUOqjpACvQAfP95LQfEwBCbkAetJmD7bygQqW26RTTiphhoTsItQb2mhn+YjDYAYNYkULdPzUAmLEAB/5i+Y7B4JpMgqdo/rEBYHJoUAMgjLJAACk2zhCs9f1DKqkf5kWR48JcQP3ChpHrhtihAYy4mdF/z1h5t4cf4QYmx2EMK3sDdit5bTDYAg7fLPvKlFI/zABQjhaqz/TLFQBYwxu8AKleZuXvwRIVjLuCXZG0b3/AtOIeoutO2m8f/pTyJRcYASAd16QKwKwAA9DHGkAAKQDdvjHVwk8q28KlY6mUb4eg2nFhcwegeKtctB8zAEYr2HINjzDjavo9yJwCEPnPrWqT8aMIAMcFg8rBDlIHrW1vAc0eZb1H8hdcYb46djDM7eRICfekdYXmCqQRh4iUGD8pA2Cyom4zDtjbCmzR/gfLQLBfHt17pofHHQDAgTWCyaH991yutsMOgNE6ANfsAHtxl19olkA4CB/ZXG6ZwvXxD8eMwJ5W4LqB8KEIAOf3B+qFfQJsI9XrA9BkMrVfptr0SRkAvvt0mh2sQAMMRrOo+jFEt4dv8dl/HL76xo69Xm6yFln9yA0AVSLv6bMCtWf/sNrx+9ZG5M8IAHGDQRfRo3+RTQwZ9Hhgn/ItAQAuK8AdVkDtNCKujJbzg2UqVWLv67MCjxU8gbXaf88p7UsdAD4rALl/cO2EEddfc2AZS5XgO/uswOBZP7tF++fq341lLikCYKkuMOwwX2hy/KfcAZBKHcBVF/jtqOL91HUBk6p93chIemcFSJXoe/vasa1lHbYum7ixQqRK+N17B4VcGLeNbg0G+1xz/twAYGqqWkgL18YCihUkqQNAOqxAbXEG6gMaRBQEIgsIP7XmNi82iua+/9+lWIIqg5/BDAhVoE8AvdyaM3IBScng2M0jPPuI2QJBhJcWB1QZ/Sx3R2OoBQJgDFQaCQCJuIKbZ9XsEPD7cwPpzjLt+5cAgPkwXVtGZECre135G1lhkkMW4JIPi+s/B4qdBZbReIqUXAEwp4bCivJHg1I+lWbuSwLAHNV/WoWg2RKMJZV7S4oB7Lz+3QgA52neng6/DAsA2R5GACgIACSFuQASAgBJSP4D1QSbdahW2nAAAAAASUVORK5CYII=" })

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
	function U.starfield()
		return function() end
	end
	function Library:Starfield()
		return function() end
	end
	function U.logo(parent, size, props)
		props = props or {}
		local image = U.new("ImageLabel", {
			Name = "Logo",
			BackgroundTransparency = 1,
			Image = "",
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(size, size),
			Position = props.Position or UDim2.new(),
			AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
			LayoutOrder = props.LayoutOrder or 0,
			ZIndex = props.ZIndex or 1,
			Theme = { ImageColor3 = "Text" },
			Parent = parent,
		})
		task.spawn(function()
			local id = Library:GetAsset("Logo")
			if id and image.Parent then
				image.Image = id
			end
		end)
		local api = { Holder = image, V = image, Star = image }
		function api:Fade(transparency, info)
			U.play(image, { ImageTransparency = transparency }, info)
		end
		function api:Twinkle()
		end
		function api:Enter()
		end
		return image, api
	end
	function Library:Logo(parent, size, props)
		return U.logo(parent, size or 18, props)
	end
end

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
		if Library.HidePopups then
			return
		end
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
								Position = UDim2.fromOffset(260, 0),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 80,
				Theme = { BackgroundColor3 = "Background" },
				Parent = slot,
			}, { U.corner(3), U.stroke("BorderLight") })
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
			U.tween(card, { Position = UDim2.new() }, 0.18)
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
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 60,
		Theme = { BackgroundColor3 = "Background" },
		Parent = gui,
	}, { U.corner(3), U.stroke("Border"), U.pad(0, 10, 0, 8),
		U.list(8, true, { VerticalAlignment = Enum.VerticalAlignment.Center }) })
	U.logo(mark, 17, { LayoutOrder = 1, ZIndex = 61 })
	local markName = U.text({ Text = Library.Name, FontFace = U.Font.Bold, TextSize = 13, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2, ZIndex = 61, Parent = mark })
	local cells = {}
	local function cell(index)
		U.new("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(1, 12), LayoutOrder = index * 2 + 1, ZIndex = 61,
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
		Size = UDim2.fromOffset(180, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 60,
		Theme = { BackgroundColor3 = "Background" },
		Parent = gui,
	}, { U.corner(3), U.stroke("Border"), U.pad(6, 8, 7, 8), U.list(4) })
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
	U.text({ Text = "Keybinds", FontFace = U.Font.Semi, TextSize = 13, Size = UDim2.fromScale(1, 1),
		ZIndex = 62, Parent = panelHead })
	local panelRows = U.new("Frame", {
		Name = "Rows",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		ZIndex = 61,
		Parent = panel,
	}, { U.list(2) })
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
	}, { U.corner(23), U.stroke("Border") })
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
		float.Visible = Library.HideFloat ~= true and (touch or (Library.FloatButton == true) or (U.window and not U.window.Visible and Library.FloatButton ~= false))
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
			if entry.row.Parent and not entry.sub.Tab.Hidden and (string.find(string.lower(entry.section), query, 1, true) or string.find(entry.text, query, 1, true)) then
				table.insert(found, entry)
				if #found >= 10 then
					break
				end
			end
		end
		local height = math.max(#found, 1) * 24 + 8
		local frame, close = U.popup(anchor, 330, height, function()
			resultsFrame, resultsClose = nil, nil
		end)
		resultsFrame, resultsClose = frame, close
		local list = U.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), ZIndex = 51,
			Parent = frame }, { U.list(0) })
		if #found == 0 then
			U.text({ Text = "Nothing matches \"" .. query .. "\"", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.new(1, 0, 0, 24), ZIndex = 52, Theme = { TextColor3 = "DimText" }, Parent = list })
			return
		end
		for index, entry in ipairs(found) do
			local item = U.new("TextButton", {
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 24),
				LayoutOrder = index,
				ZIndex = 52,
				Theme = { BackgroundColor3 = "Element" },
				Parent = list,
			}, { U.corner(3) })
			U.text({ Text = entry.label, TextSize = 13, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0.58, -10, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 53, Parent = item })
			U.text({ Text = entry.sub.Tab.Name .. " / " .. entry.section, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
				Position = UDim2.fromScale(0.58, 0), Size = UDim2.new(0.42, -8, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 53,
				Theme = { TextColor3 = "DimText" }, Parent = item })
			item.MouseEnter:Connect(function()
				U.tween(item, { BackgroundTransparency = 0 }, 0.1)
			end)
			item.MouseLeave:Connect(function()
				U.tween(item, { BackgroundTransparency = 1 }, 0.12)
			end)
			item.MouseButton1Click:Connect(function()
				close()
				U.searchBox.Text = ""
				U.window:SelectSub(entry.sub)
				local box = entry.box
				if box.Reveal then
					box.Reveal()
					box = box.Owner
				end
				if box.SetFolded then
					box:SetFolded(false)
				end
				task.defer(function()
					local page, row = entry.sub.Page, entry.row
					pcall(function()
						local offset = row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
						page.CanvasPosition = Vector2.new(0, math.max(0, offset / Library.Scale - 60))
					end)
					local flash = U.new("Frame", { BorderSizePixel = 0, BackgroundTransparency = 0.75, Position = UDim2.fromOffset(-4, 0),
						Size = UDim2.new(1, 8, 1, 0), ZIndex = 4, Theme = { BackgroundColor3 = "Accent" }, Parent = row }, { U.corner(3) })
					U.tween(flash, { BackgroundTransparency = 1 }, 1.1, Enum.EasingStyle.Quad)
					task.delay(1.2, function()
						flash:Destroy()
					end)
				end)
			end)
		end
	end
end

do
	local AUTO = "Autosave"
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
	local function userId()
		local player = game:GetService("Players").LocalPlayer
		return tostring(player and player.UserId or 0)
	end
	local function pathOf(name)
		if name == AUTO then
			return Library.Folder .. "/accounts/" .. userId() .. ".autosave.json"
		end
		return dir() .. "/" .. name .. ".json"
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
	function Library:SaveConfig(name, quiet)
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
			U.ensureFolder(name == AUTO and Library.Folder .. "/accounts" or dir())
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
		if not quiet then
			Library.ActiveConfig = name
			refresh()
		end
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
			if name and name ~= AUTO then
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
	local ready, queued, last = false, false, nil
	local function current()
		local parts = {}
		for id, option in pairs(Options) do
			if saves(id) then
				local value = option.Value
				if type(value) == "table" then
					value = U.toList(value)
					table.sort(value, function(x, y)
						return tostring(x) < tostring(y)
					end)
					value = table.concat(value, ",")
				end
				table.insert(parts, tostring(id) .. "=" .. tostring(value) .. tostring(option.Mode or ""))
			end
		end
		table.sort(parts)
		return table.concat(parts, "\n")
	end
	function U.saveNow()
		if not ready or not Library.AutoSave then
			return
		end
		local now = current()
		if now ~= last and Library:SaveConfig(AUTO, true) then
			last = now
		end
	end
	function U.touched(id)
		if queued or not ready or not Library.AutoSave or Library.Unloaded or (id ~= nil and not saves(id)) then
			return
		end
		queued = true
		task.delay(1.5, function()
			queued = false
			if not Library.Unloaded then
				pcall(U.saveNow)
			end
		end)
	end
	function Library:ResetSettings()
		for id, option in pairs(Options) do
			if saves(id) and option.Type ~= "KeyPicker" and option.SetValue then
				local value = option.Default
				if type(value) == "table" then
					value = table.clone(value)
				end
				pcall(option.SetValue, option, value)
			end
		end
	end
	function Library:LoadAutoload()
		task.delay(1, function()
			ready = true
		end)
		local name = Library:GetAutoload()
		if name == "" then
			if Library.AutoSave and hasFiles() and exists(pathOf(AUTO)) then
				local ok = Library:LoadConfig(AUTO)
				Library.ActiveConfig = nil
				return ok
			end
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

function U.buildSettings(Window)
	local tab = Window:AddTab("Settings", "settings", "last")
	local page = tab:AddSubTab("Interface")
	local saved = U.readMenu()
	local built = Theme.Accent
	Library.HidePopups = saved.hidePopups == true
	Library.HideFloat = saved.hideFloat == true
	Library.AutoSave = saved.autosave == true or (saved.autosave == nil and U.autoSaveDefault ~= false)
	if saved.hideOnLoad == true then
		Window.Visible = false
		U.shell.Visible = false
	end
	U.refreshFloat()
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
	local keyRow = menu:_row(22, "Menu key")
	U.text({ Name = "Label", Text = "Menu key", Size = UDim2.new(1, -110, 1, 0), ZIndex = 5, Parent = keyRow })
	local keyButton = U.flatButton(keyRow, "", { Name = "Key", TextSize = 12, FontFace = U.Font.Medium, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(104, 18), ZIndex = 7 })
	local function showKey()
		keyButton.Text = U.keyName(Library.MenuKey)
	end
	U.refreshKeyHint = showKey
	showKey()
	U.connect(keyButton.MouseButton1Click, function()
		if U.cancelCapture then
			U.cancelCapture()
		end
		keyButton.Text = "Press a key"
		U.cancelCapture = showKey
		U.capture = function(key)
			U.cancelCapture = nil
			if key and key.EnumType == Enum.KeyCode then
				Library:SetToggleKey(key)
				U.writeMenu("key", key.Name)
			end
			showKey()
		end
	end)
	local SCALES = { "70%", "80%", "90%", "100%", "110%", "125%", "140%" }
	menu:AddDropdown("__vesper_scale", { Text = "Menu size", Values = SCALES, Default = "100%", Callback = function(value)
		local number = tonumber((tostring(value):gsub("%%", "")))
		if number then
			Library:SetScale(number / 100)
			U.writeMenu("size", number)
		end
	end })
	menu:AddColorPicker("__vesper_accentColor", { Text = "Accent colour", Default = built, Callback = function(color)
		Library:SetAccent(color)
		U.writeMenu("accent", { color.R, color.G, color.B })
		U.writeMenu("accentOn", true)
	end })
	menu:AddToggle("__vesper_watermark", { Text = "Watermark", Default = true, Hint = "The small bar at the top with your fps, ping and time.", Callback = function(on)
		Library:SetWatermark(on)
		U.writeMenu("watermark", on)
	end })
	menu:AddToggle("__vesper_binds", { Text = "Keybind list", Default = false, Hint = "Shows which keybinds are on. Drag it by its title.", Callback = function(on)
		Library:SetKeybindList(on)
		U.writeMenu("binds", on)
	end })
	menu:AddToggle("__vesper_pinned", { Text = "Also show ones that are off", Under = "__vesper_binds", Default = false, Callback = function(on)
		Library:SetKeybindList(Library.KeybindListEnabled, on)
		U.writeMenu("pinned", on)
	end })
	menu:AddToggle("__vesper_hidepopups", { Text = "Hide popups", Default = saved.hidePopups == true, Hint = "Turns off the messages in the bottom right corner.", Callback = function(on)
		Library.HidePopups = on and true or false
		U.writeMenu("hidePopups", Library.HidePopups)
	end })
	menu:AddToggle("__vesper_hideonload", { Text = "Start hidden", Default = saved.hideOnLoad == true, Hint = "The menu stays closed when the script loads. Press the menu key to open it.", Callback = function(on)
		U.writeMenu("hideOnLoad", on and true or false)
	end })
	menu:AddToggle("__vesper_hidefloat", { Text = "Hide menu button", Default = saved.hideFloat == true, Hint = "The round logo button that shows while the menu is closed.", Callback = function(on)
		Library.HideFloat = on and true or false
		U.writeMenu("hideFloat", Library.HideFloat)
		U.refreshFloat()
	end })

	if type(Library.AutoExecute) == "table" then
		local auto = Library.AutoExecute
		local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
		local function code()
			local key
			pcall(function()
				key = genv.script_key or script_key
			end)
			return table.concat({
				"repeat task.wait() until game:IsLoaded()",
				string.format("if game.GameId ~= %d then return end", auto.Universe),
				"local env = (getgenv and getgenv()) or _G",
				string.format("local ok, saved = pcall(function() return game:GetService(\"HttpService\"):JSONDecode(readfile(%q)) end)", Library.Folder .. "/menu.json"),
				"if not ok or saved.autoexec ~= true or env.VesperAutoRan == game.JobId then return end",
				"env.VesperAutoRan = game.JobId",
				type(key) == "string" and key ~= "" and string.format("env.script_key = %q", key) or "",
				string.format("loadstring(game:HttpGet(%q))()", auto.Loader),
			}, "\n")
		end
		local function arm()
			if genv.VesperQueued == game.JobId then
				return true
			end
			local ok = type(queue) == "function" and U.hasFiles() and pcall(queue, code())
			if ok then
				genv.VesperQueued = game.JobId
			end
			return ok
		end
		local box = page:AddLeftGroupbox("Auto Execute")
		box:AddToggle("__vesper_autoexec", { Text = "Auto execute", Default = saved.autoexec == true,
			Hint = "Runs " .. auto.Name .. " again by itself when you change servers or get teleported.", Callback = function(on)
			U.writeMenu("autoexec", on and true or false)
			if on and not arm() then
				Library:Notify("Auto execute", "Your executor can't run scripts after a teleport.", 6)
			end
		end })
		if saved.autoexec == true then
			arm()
		end
	end

	local configs = page:AddRightGroupbox("Configs")
	configs:AddToggle("__vesper_autosave", { Text = "Remember my settings", Default = Library.AutoSave,
		Hint = "Saves every change by itself and loads it next time. A starred config loads instead if you have one.", Callback = function(on)
		Library.AutoSave = on and true or false
		U.writeMenu("autosave", Library.AutoSave)
		if on then
			U.touched()
		end
	end })
	local newRow = configs:_row(24, "New config")
	local newField, newStroke = U.field(newRow, 1, 22)
	newField.Size = UDim2.new(1, -64, 0, 22)
	local nameBox = U.new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		Text = "",
		PlaceholderText = "New config name",
		FontFace = U.Font.Medium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(1, -14, 1, 0),
		ZIndex = 6,
		Theme = { TextColor3 = "Text", PlaceholderColor3 = "DimText" },
		Parent = newField,
	})
	local addButton = U.flatButton(newRow, "Save", { Name = "Add", TextSize = 13, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(58, 22) })
	U.connect(nameBox.Focused, function()
		U.paint(newStroke, { Color = "Accent" })
	end)

	local listRow = configs:_row(0, nil, true)
	local list = U.new("Frame", {
		Name = "Configs",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = listRow,
	}, { U.list(3) })
	local hint = configs:AddLabel("")
	local refreshList

	local function configRow(name, order, starred)
		local active = Library.ActiveConfig == name
		local card = U.new("TextButton", {
			Name = "Config",
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 26),
			LayoutOrder = order,
			ZIndex = 5,
			Theme = { BackgroundColor3 = "Element" },
			Parent = list,
		}, { U.corner(3), U.stroke(active and "Accent" or "Border") })
		U.hover(card, card, "Element", "ElementHover")
		local starButton, star = U.iconButton(card, "star", UDim2.new(0, 25, 0.5, 0), function()
			Library:SetAutoload(starred and "" or name)
			refreshList()
		end)
		U.paint(star, { ImageColor3 = starred and "Warn" or "DimText" })
		U.hint(starButton, starred and "Loads on start. Click to stop." or "Load this one on start")
		local title = U.text({
			Name = "Name",
			Text = name,
			TextSize = 13,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -86, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 6,
			Theme = { TextColor3 = active and "Text" or "SubText" },
			Parent = card,
		})
		local saveButton = U.iconButton(card, "save", UDim2.new(1, -27, 0.5, 0), function()
			local ok, why = Library:SaveConfig(name)
			Library:Notify("Configs", ok and ("Saved over " .. name .. ".") or ("Couldn't save: " .. tostring(why)), 4)
			refreshList()
		end)
		U.hint(saveButton, "Save my settings over this one")
		local armed = 0
		local trashButton, trash
		trashButton, trash = U.iconButton(card, "trash-2", UDim2.new(1, -3, 0.5, 0), function()
			if os.clock() - armed < 2.5 then
				Library:DeleteConfig(name)
				refreshList()
				return
			end
			armed = os.clock()
			local mine = armed
			U.paint(trash, { ImageColor3 = "Bad" })
			title.Text = "Click again to delete"
			task.delay(2.5, function()
				if armed == mine and card.Parent then
					U.paint(trash, { ImageColor3 = "SubText" })
					title.Text = name
				end
			end)
		end)
		U.connect(card.MouseButton1Click, function()
			local ok, why = Library:LoadConfig(name)
			Library:Notify("Configs", ok and ("Loaded " .. name .. ".") or ("Couldn't load " .. name .. ": " .. tostring(why)), 4)
			refreshList()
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
		hint:SetText(#names == 0 and "No configs yet. Name one above to keep your current settings."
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
		U.paint(newStroke, { Color = "Border" })
		if enter then
			saveNew()
		end
	end)
	refreshList()
	if U.showPerformance ~= false then
		U.buildPerformance(tab, saved)
	end
	U.refreshConfigList = refreshList
	Library.RefreshConfigList = refreshList

	task.defer(function()
		if saved.key then
			Library:SetToggleKey(saved.key)
		end
		if tonumber(saved.size) and table.find(SCALES, tostring(saved.size) .. "%") then
			Options.__vesper_scale:SetValue(tostring(saved.size) .. "%")
			Library:SetScale(saved.size / 100)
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
		if saved.accentOn == true and type(saved.accent) == "table" and tonumber(saved.accent[1]) then
			Options.__vesper_accentColor:SetValue(Color3.new(saved.accent[1], saved.accent[2], saved.accent[3]))
		end
	end)
end

do
	local FILE = "Vesper/style.json"
	local SHOWS = { "Name", "Health", "Distance", "Box", "Health bar", "Tracer", "Glow" }
	local PRESETS = {
		Vesper = {
			show = { "Name", "Health", "Distance", "Box", "Health bar" }, oneColour = false, colour = "ece9e2",
			font = "Plex", size = 13, outline = true, ownText = false, textColour = "ece9e2", infoColour = "cdcac3",
			box = "Corners", thickness = 1, fill = 0, edge = true, bar = "Bottom",
			tracer = "Bottom", glow = 20, arrows = true, arrowRadius = 85, fade = true,
		},
		Minimal = {
			show = { "Name", "Distance" }, oneColour = false, colour = "ece9e2",
			font = "Plex", size = 12, outline = true, ownText = false, textColour = "ece9e2", infoColour = "cdcac3",
			box = "Corners", thickness = 1, fill = 0, edge = false, bar = "Bottom",
			tracer = "Bottom", glow = 20, arrows = false, arrowRadius = 85, fade = true,
		},
		Bold = {
			show = { "Name", "Health", "Distance", "Box", "Health bar", "Glow" }, oneColour = false, colour = "ece9e2",
			font = "UI", size = 15, outline = true, ownText = true, textColour = "ffffff", infoColour = "e6e3dc",
			box = "Full", thickness = 2, fill = 15, edge = true, bar = "Left",
			tracer = "Bottom", glow = 35, arrows = true, arrowRadius = 85, fade = false,
		},
	}
	local COLOURS = { colour = true, textColour = true, infoColour = true }
	local CHOICES = {
		font = { "Plex", "UI", "System", "Mono" },
		box = { "Corners", "Full", "3D" },
		bar = { "Bottom", "Left" },
		tracer = { "Bottom", "Middle", "Mouse" },
	}
	local LIMITS = { size = { 9, 22 }, thickness = { 1, 4 }, fill = { 0, 80 }, glow = { 0, 100 }, arrowRadius = { 20, 100 } }

	local Style = {}
	Library.Style = Style
	local function accept(key, value)
		local base = PRESETS.Vesper[key]
		if base == nil then
			return
		end
		if key == "show" then
			if type(value) == "table" then
				Style.show = U.toSet(value)
			end
		elseif COLOURS[key] then
			if typeof(value) == "Color3" then
				Style[key] = value
			elseif type(value) == "string" then
				local ok, colour = pcall(Color3.fromHex, value)
				if ok and colour then
					Style[key] = colour
				end
			end
		elseif CHOICES[key] then
			if table.find(CHOICES[key], value) then
				Style[key] = value
			end
		elseif LIMITS[key] then
			if type(value) == "number" and value == value then
				Style[key] = math.clamp(value, LIMITS[key][1], LIMITS[key][2])
			end
		elseif type(value) == type(base) then
			Style[key] = value
		end
	end
	for key, value in pairs(PRESETS.Vesper) do
		accept(key, value)
	end
	Style.preset = "Vesper"
	pcall(function()
		if U.hasFiles() and isfile(FILE) then
			local data = HttpService:JSONDecode(readfile(FILE))
			for key, value in pairs(data) do
				accept(key, value)
			end
			if PRESETS[data.preset] or data.preset == "Custom" then
				Style.preset = data.preset
			end
		end
	end)
	local writing, unsaved = false, false
	local function writeStyle()
		unsaved = false
		pcall(function()
			local data = { preset = Style.preset }
			for key in pairs(PRESETS.Vesper) do
				local value = Style[key]
				if key == "show" then
					value = U.toList(value)
					table.sort(value)
				elseif COLOURS[key] then
					value = value:ToHex()
				end
				data[key] = value
			end
			U.ensureFolder("Vesper")
			writefile(FILE, HttpService:JSONEncode(data))
		end)
	end
	local function saveStyle()
		if not U.hasFiles() then
			return
		end
		unsaved = true
		if writing then
			return
		end
		writing = true
		task.delay(0.6, function()
			writing = false
			if unsaved then
				writeStyle()
			end
		end)
	end

	local Esp = { Supported = type(Drawing) == "table" and type(Drawing.new) == "function" }
	Library.Esp = Esp
	local LAYERS = { tracer = 0, fill = 1, shade = 1, frameShade = 1, barBack = 1, arrowShade = 1, name = 3, info = 3 }
	local FONTS = { UI = 0, System = 1, Plex = 2, Mono = 3 }
	local SHADOW = Color3.fromRGB(8, 8, 12)
	local EDGES = { { 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 }, { 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 } }
	local pool, seen, marks, hooks, errors = {}, {}, {}, {}, {}
	local sizes = setmetatable({}, { __mode = "k" })
	local Camera, origin, glows, running = workspace.CurrentCamera, nil, 0, false

	local function part(entry, name, kind)
		local object = entry.parts[name]
		if object == nil then
			local ok, made = pcall(Drawing.new, kind)
			object = ok and made or false
			entry.parts[name] = object
			if object then
				object.Visible = false
				pcall(function()
					object.ZIndex = LAYERS[(name:gsub("%d", ""))] or 2
				end)
			end
		end
		return object or nil
	end
	local function line(entry, name, from, to, colour, alpha, thickness)
		local object = part(entry, name, "Line")
		if object then
			object.From, object.To, object.Color, object.Transparency, object.Thickness, object.Visible = from, to, colour, alpha, thickness, true
		end
	end
	local function square(entry, name, x, y, w, h, colour, alpha, filled, thickness)
		local object = part(entry, name, "Square")
		if object then
			object.Position, object.Size, object.Color, object.Transparency = Vector2.new(x, y), Vector2.new(w, h), colour, alpha
			object.Filled, object.Thickness, object.Visible = filled, thickness or 1, true
		end
	end
	local function write(entry, name, value, x, y, size, colour, alpha)
		local object = part(entry, name, "Text")
		if object then
			object.Text, object.Font, object.Size, object.Center = value, FONTS[Style.font] or 2, size, true
			object.Outline, object.OutlineColor = Style.outline, SHADOW
			object.Color, object.Transparency, object.Position, object.Visible = colour, alpha, Vector2.new(x, y), true
		end
	end
	local function hide(entry)
		for _, object in pairs(entry.parts) do
			if object then
				object.Visible = false
			end
		end
	end
	local function drop(key)
		local entry = pool[key]
		if not entry then
			return
		end
		pool[key] = nil
		for _, object in pairs(entry.parts) do
			if object then
				pcall(object.Remove, object)
			end
		end
		if entry.glow then
			entry.glow:Destroy()
		end
	end
	local function begin(key)
		local entry = pool[key]
		if not entry then
			entry = { parts = {} }
			pool[key] = entry
		end
		hide(entry)
		seen[key] = true
		return entry
	end

	local function healthColour(fraction)
		if fraction > 0.5 then
			return Color3.fromRGB(255, 196, 64):Lerp(Color3.fromRGB(96, 230, 130), (fraction - 0.5) * 2)
		end
		return Color3.fromRGB(240, 72, 72):Lerp(Color3.fromRGB(255, 196, 64), fraction * 2)
	end
	local function colourOf(item)
		return Style.oneColour and Style.colour or item.color or Style.colour
	end
	local function detailsOf(item, distance)
		local parts = {}
		if Style.show.Health and item.health and item.maxHealth then
			table.insert(parts, string.format("%d / %d", math.ceil(item.health), math.floor(item.maxHealth)))
		end
		for _, value in ipairs(item.info or {}) do
			table.insert(parts, tostring(value))
		end
		if Style.show.Distance and distance then
			table.insert(parts, math.floor(distance) .. "m")
		end
		return table.concat(parts, "  ·  ")
	end
	local function alphaOf(item, distance)
		local alpha = item.faded and 0.55 or 1
		if Style.fade and item.range and item.range > 0 then
			alpha *= 1 - math.clamp(distance / item.range, 0, 1) * 0.5
		end
		return alpha
	end
	local LIMBS = {}
	for name in string.gmatch("Head,Torso,Left Arm,Right Arm,Left Leg,Right Leg,UpperTorso,LowerTorso,LeftUpperArm,LeftLowerArm,LeftHand,RightUpperArm,RightLowerArm,RightHand,LeftUpperLeg,LeftLowerLeg,LeftFoot,RightUpperLeg,RightLowerLeg,RightFoot", "[^,]+") do
		LIMBS[name] = true
	end
	local HELD = { "sword", "nodachi", "katana", "axe", "blade", "club", "mace", "hammer", "halberd", "scythe", "spear", "staff", "shield", "buckler",
		"sheath", "whip", "cape", "weapon", "hitbox", "hurtbox" }
	local function isHeld(name)
		name = string.lower(name)
		for _, word in ipairs(HELD) do
			if string.find(name, word, 1, true) then
				return true
			end
		end
		return string.find(name, "^bow[_%d]") ~= nil or name == "bow"
	end
	local function measure(root, list)
		local frame, low, high = root.CFrame, nil, nil
		for _, piece in ipairs(list) do
			local at, half = frame:ToObjectSpace(piece.CFrame), piece.Size / 2
			local right, up, look = at.RightVector, at.UpVector, at.LookVector
			local reach = Vector3.new(
				math.abs(right.X) * half.X + math.abs(up.X) * half.Y + math.abs(look.X) * half.Z,
				math.abs(right.Y) * half.X + math.abs(up.Y) * half.Y + math.abs(look.Y) * half.Z,
				math.abs(right.Z) * half.X + math.abs(up.Z) * half.Y + math.abs(look.Z) * half.Z)
			local from, to = at.Position - reach, at.Position + reach
			low = low and Vector3.new(math.min(low.X, from.X), math.min(low.Y, from.Y), math.min(low.Z, from.Z)) or from
			high = high and Vector3.new(math.max(high.X, to.X), math.max(high.Y, to.Y), math.max(high.Z, to.Z)) or to
		end
		return high - low, CFrame.new((low + high) / 2)
	end
	local function bodyOf(model, root)
		local cached, now = sizes[model], os.clock()
		if cached and now < cached.stale then
			return cached
		end
		local limbs, body, held = {}, {}, {}
		for _, child in ipairs(model:GetChildren()) do
			if LIMBS[child.Name] and child:IsA("BasePart") then
				table.insert(limbs, child)
			end
		end
		if #limbs < 4 then
			limbs = {}
			for _, piece in ipairs(model:GetDescendants()) do
				if piece:IsA("BasePart") and piece.Transparency < 0.95 and piece.Name ~= "HumanoidRootPart" then
					local owner = piece.Parent
					if isHeld(piece.Name) or (owner ~= model and owner and (owner:IsA("Accessory") or owner:IsA("Tool"))) then
						table.insert(held, piece)
					else
						table.insert(body, piece)
					end
				end
			end
			limbs = #body > 0 and body or held
			if #limbs > 48 then
				local volume = {}
				for _, piece in ipairs(limbs) do
					volume[piece] = piece.Size.Magnitude
				end
				table.sort(limbs, function(a, b)
					return volume[a] > volume[b]
				end)
				for index = #limbs, 49, -1 do
					limbs[index] = nil
				end
			end
		end
		cached = { list = limbs, stale = now + 0.4 + math.random() * 0.2 }
		if #limbs > 0 and root then
			cached.size, cached.offset = measure(root, limbs)
		end
		sizes[model] = cached
		return cached
	end
	local function fitParts(list)
		local view, frame = Camera.ViewportSize, Camera.CFrame
		local eye, right, up, look = frame.Position, frame.RightVector, frame.UpVector, frame.LookVector
		local scale = view.Y / 2 / math.tan(math.rad(Camera.FieldOfView) / 2)
		local left, top, wide, tall = math.huge, math.huge, -math.huge, -math.huge
		for _, piece in ipairs(list) do
			local at, half = piece.CFrame, piece.Size / 2
			local from = at.Position - eye
			local depth = from:Dot(look)
			if depth > 0.5 then
				local x, y, z = at.RightVector, at.UpVector, at.LookVector
				local across = math.abs(x:Dot(right)) * half.X + math.abs(y:Dot(right)) * half.Y + math.abs(z:Dot(right)) * half.Z
				local down = math.abs(x:Dot(up)) * half.X + math.abs(y:Dot(up)) * half.Y + math.abs(z:Dot(up)) * half.Z
				local zoom = scale / depth
				local px, py = view.X / 2 + from:Dot(right) * zoom, view.Y / 2 - from:Dot(up) * zoom
				left, wide = math.min(left, px - across * zoom), math.max(wide, px + across * zoom)
				top, tall = math.min(top, py - down * zoom), math.max(tall, py + down * zoom)
			end
		end
		return left, top, wide, tall
	end
	local function fitBox(frame, size)
		local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
		for x = -0.5, 0.5 do
			for y = -0.5, 0.5 do
				for z = -0.5, 0.5 do
					local spot = Camera:WorldToViewportPoint((frame * CFrame.new(size.X * x, size.Y * y, size.Z * z)).Position)
					if spot.Z > 0.5 then
						left, right = math.min(left, spot.X), math.max(right, spot.X)
						top, bottom = math.min(top, spot.Y), math.max(bottom, spot.Y)
					end
				end
			end
		end
		return left, top, right, bottom
	end

	local function arrow(entry, screen, colour, alpha)
		local view = Camera.ViewportSize
		local middle = view / 2
		local direction = Vector2.new(screen.X, screen.Y) - middle
		if screen.Z < 0 then
			direction = -direction
		end
		direction = direction.Magnitude < 1 and Vector2.new(0, -1) or direction.Unit
		local tip = middle + direction * (math.min(view.X, view.Y) / 2 * Style.arrowRadius / 100)
		local side = Vector2.new(-direction.Y, direction.X)
		for _, spec in ipairs({ { "arrowShade", false, SHADOW, alpha * 0.7 }, { "arrow", true, colour, alpha } }) do
			local object = part(entry, spec[1], "Triangle")
			if object then
				object.PointA, object.PointB, object.PointC = tip, tip - direction * 14 + side * 8, tip - direction * 14 - side * 8
				object.Filled, object.Thickness, object.Color, object.Transparency, object.Visible = spec[2], 2, spec[3], spec[4], true
			end
		end
	end
	local function tracer(entry, to, colour, alpha)
		local view, from = Camera.ViewportSize, nil
		if Style.tracer == "Mouse" then
			from = UserInputService:GetMouseLocation()
		elseif Style.tracer == "Middle" then
			from = view / 2
		else
			from = Vector2.new(view.X / 2, view.Y - 2)
		end
		line(entry, "tracer", from, to, colour, alpha * 0.55, Style.thickness)
	end
	local function corners(entry, left, top, wide, tall, colour, alpha)
		local arm = math.clamp(math.min(wide, tall) * 0.25, 3, 16)
		local index = 0
		for _, spot in ipairs({ { left, top, 1, 1 }, { left + wide, top, -1, 1 }, { left, top + tall, 1, -1 }, { left + wide, top + tall, -1, -1 } }) do
			local at = Vector2.new(spot[1], spot[2])
			for _, reach in ipairs({ Vector2.new(arm * spot[3], 0), Vector2.new(0, arm * spot[4]) }) do
				index += 1
				if Style.edge then
					line(entry, "shade" .. index, at, at + reach, SHADOW, alpha * 0.6, Style.thickness + 2)
				end
				line(entry, "corner" .. index, at, at + reach, colour, alpha, Style.thickness)
			end
		end
	end
	local function cube(entry, frame, size, colour, alpha)
		local points, half = {}, size / 2
		for _, x in ipairs({ -1, 1 }) do
			for _, y in ipairs({ -1, 1 }) do
				for _, z in ipairs({ -1, 1 }) do
					local screen = Camera:WorldToViewportPoint((frame * CFrame.new(half.X * x, half.Y * y, half.Z * z)).Position)
					if screen.Z <= 0 then
						return
					end
					table.insert(points, Vector2.new(screen.X, screen.Y))
				end
			end
		end
		for index, pair in ipairs(EDGES) do
			line(entry, "edge" .. index, points[pair[1]], points[pair[2]], colour, alpha, Style.thickness)
		end
	end
	local function glow(entry, model, colour)
		local on = Style.show.Glow and glows < 28
		local light = entry.glow
		if not on then
			if light then
				light.Enabled = false
			end
			return
		end
		glows += 1
		if not light or light.Parent == nil then
			light = Instance.new("Highlight")
			light.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			light.Parent = Camera
			entry.glow = light
		end
		light.Adornee = model
		light.FillColor, light.OutlineColor = colour, colour
		light.FillTransparency, light.OutlineTransparency = 1 - Style.glow / 100, 0.15
		light.Enabled = true
	end

	function Esp:Draw(key, item)
		if not Esp.Supported then
			return
		end
		local entry = begin(key)
		local model = item.model
		local root = item.root or (model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart))
		local body = model and bodyOf(model, root) or nil
		local size, pivot = item.size, item.cframe
		if body and body.size and root then
			size, pivot = body.size, root.CFrame * body.offset
		elseif not (size and pivot) then
			if not root then
				return
			end
			size, pivot = Vector3.new(4, 5.5, 2), root.CFrame
		end
		local distance = item.distance or (origin and (pivot.Position - origin).Magnitude) or 0
		local colour, alpha = colourOf(item), alphaOf(item, distance)
		if model then
			glow(entry, model, colour)
		end
		local left, above, right, under
		if body and #body.list > 0 then
			left, above, right, under = fitParts(body.list)
		else
			left, above, right, under = fitBox(pivot, size)
		end
		local view = Camera.ViewportSize
		if right <= left or right < 0 or left > view.X or under < 0 or above > view.Y then
			if item.arrow and Style.arrows then
				arrow(entry, Camera:WorldToViewportPoint(pivot.Position), colour, alpha)
			end
			return
		end
		local show = Style.show
		left, above = math.floor(left) - 0.5, math.floor(above) - 0.5
		local wide, tall = math.max(math.ceil(right - left), 4), math.max(math.ceil(under - above), 4)
		local middle = math.floor(left + wide / 2)
		if show.Box then
			if Style.fill > 0 then
				square(entry, "fill", left, above, wide, tall, colour, alpha * Style.fill / 100, true)
			end
			if Style.box == "3D" then
				cube(entry, pivot, size, colour, alpha)
			elseif Style.box == "Full" then
				if Style.edge then
					square(entry, "frameShade", left, above, wide, tall, SHADOW, alpha * 0.6, false, Style.thickness + 2)
				end
				square(entry, "frame", left, above, wide, tall, colour, alpha, false, Style.thickness)
			else
				corners(entry, left, above, wide, tall, colour, alpha)
			end
		end
		if show.Name and item.title and item.title ~= "" then
			write(entry, "name", item.title, middle, above - Style.size - 4, Style.size, Style.ownText and Style.textColour or colour, alpha)
		end
		local below = above + tall + 3
		if show["Health bar"] and item.health and item.maxHealth and item.maxHealth > 0 then
			local fraction = math.clamp(item.health / item.maxHealth, 0, 1)
			if Style.bar == "Left" then
				local x, full = left - 6 - Style.thickness, math.max(tall * fraction, 1)
				square(entry, "barBack", x - 1, above - 1, 5, tall + 2, SHADOW, alpha * 0.8, true)
				square(entry, "bar", x, above + tall - full, 3, full, healthColour(fraction), alpha, true)
			else
				local span = math.max(wide, 34)
				local x = math.floor(middle - span / 2) + 0.5
				square(entry, "barBack", x - 1, below - 1, span + 2, 5, SHADOW, alpha * 0.8, true)
				square(entry, "bar", x, below, math.max(span * fraction, 1), 3, healthColour(fraction), alpha, true)
				below += 7
			end
		end
		local details = detailsOf(item, distance)
		if details ~= "" then
			write(entry, "info", details, middle, below, math.max(Style.size - 2, 9), Style.infoColour, alpha)
		end
		if show.Tracer then
			tracer(entry, Vector2.new(middle, above + tall), colour, alpha)
		end
	end

	local function drawMark(key, item)
		if item.model and seen[item.model] then
			return
		end
		local at = item.part and item.part.Position or item.position
		if not at or (item.part and item.part.Parent == nil) then
			return
		end
		local distance = origin and (at - origin).Magnitude or 0
		local entry = begin(key)
		local colour, alpha = colourOf(item), alphaOf(item, distance)
		local spot, visible = Camera:WorldToViewportPoint(at + Vector3.new(0, item.lift or 3, 0))
		if not visible or spot.Z <= 0 then
			if item.arrow and Style.arrows then
				arrow(entry, spot, colour, alpha)
			end
			return
		end
		local x, y = math.floor(spot.X), math.floor(spot.Y)
		if Style.show.Name then
			write(entry, "name", item.title or "", x, y - Style.size - 2, Style.size, Style.ownText and Style.textColour or colour, alpha)
		end
		local details = detailsOf(item, distance)
		if details ~= "" then
			write(entry, "info", details, x, y, math.max(Style.size - 2, 9), Style.infoColour, alpha)
		end
		if Style.show.Tracer then
			tracer(entry, Vector2.new(x, y + Style.size), colour, alpha)
		end
	end

	local function guard(name, fn, ...)
		local ok, problem = pcall(fn, ...)
		if not ok and errors[name] ~= tostring(problem) then
			errors[name] = tostring(problem)
			if Esp.OnError then
				pcall(Esp.OnError, name, errors[name])
			else
				warn("[Vesper] ESP " .. tostring(name) .. ": " .. errors[name])
			end
		end
	end
	local function start()
		if running or not Esp.Supported then
			return
		end
		running = true
		U.connect(RunService.RenderStepped, function()
			Camera = workspace.CurrentCamera
			if not Camera then
				return
			end
			table.clear(seen)
			glows = 0
			local character = LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			origin = root and root.Position or Camera.CFrame.Position
			for name, fn in pairs(hooks) do
				guard(name, fn, origin)
			end
			for key, item in pairs(marks) do
				guard("mark", drawMark, key, item)
			end
			for key, entry in pairs(pool) do
				if not seen[key] then
					if marks[key] == nil and (typeof(key) ~= "Instance" or key.Parent == nil) then
						drop(key)
					else
						hide(entry)
						if entry.glow then
							entry.glow.Enabled = false
						end
					end
				end
			end
		end)
	end
	function Esp:OnFrame(name, fn)
		hooks[name] = fn
		start()
	end
	function Esp:Mark(key, item)
		marks[key] = item
		start()
	end
	function Esp:Unmark(key)
		marks[key] = nil
	end
	function Esp:Keep(prefix, keep)
		for key in pairs(marks) do
			if type(key) == "string" and key:sub(1, #prefix) == prefix and not keep[key] then
				marks[key] = nil
			end
		end
	end
	Library:OnUnload(function()
		if unsaved then
			writeStyle()
		end
		table.clear(marks)
		table.clear(hooks)
		for key in pairs(pool) do
			drop(key)
		end
	end)

	local FACES = { UI = "Arimo", System = "SourceSansPro", Plex = "RobotoMono", Mono = "Inconsolata" }
	local function preview(row)
		local scene = U.new("Frame", { Name = "Preview", BorderSizePixel = 0, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = 5,
			Theme = { BackgroundColor3 = "ElementAlt" }, Parent = row }, { U.corner(3), U.stroke("Border") })
		local W, H = 80, 104
		local function draw()
			for _, child in ipairs(scene:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			local colour, show = Style.oneColour and Style.colour or Color3.fromRGB(255, 170, 90), Style.show
			local middle = U.new("Frame", { Name = "Middle", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 2),
				Size = UDim2.fromOffset(W, H), ZIndex = 5, Parent = scene })
			local function block(x, y, w, h, tint, clear, layer, round, turn)
				return U.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = tint, BackgroundTransparency = clear, AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(x + w / 2, y + h / 2), Size = UDim2.fromOffset(w, h), Rotation = turn or 0, ZIndex = layer, Parent = middle },
					{ round and U.corner(round) or nil })
			end
			local function stroke(x1, y1, x2, y2, tint, clear, thick, layer)
				local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
				block((x1 + x2) / 2 - length / 2, (y1 + y2) / 2 - thick / 2, length, thick, tint, clear, layer, nil, math.deg(math.atan2(y2 - y1, x2 - x1)))
			end
			local function words(value, y, size, tint)
				local label = U.new("TextLabel", { BackgroundTransparency = 1, Text = value, TextSize = size, TextColor3 = tint,
					FontFace = Font.new("rbxasset://fonts/families/" .. FACES[Style.font] .. ".json"),
					Position = UDim2.fromOffset(W / 2 - 110, y), Size = UDim2.fromOffset(220, size), ZIndex = 10, Parent = middle })
				if Style.outline then
					U.new("UIStroke", { Color = SHADOW, Thickness = 1, Parent = label })
				end
			end
			local body = show.Glow and colour:Lerp(Theme.BorderLight, 1 - math.max(Style.glow, 10) / 100) or Theme.BorderLight
			for _, shape in ipairs({ { 32, 10, 16, 16, 8 }, { 27, 29, 26, 32, 3 }, { 19, 29, 6, 30, 3 }, { 55, 29, 6, 30, 3 }, { 28, 63, 11, 32, 3 }, { 41, 63, 11, 32, 3 } }) do
				local limb = block(shape[1], shape[2], shape[3], shape[4], body, 0, 6, shape[5])
				if show.Glow then
					U.new("UIStroke", { Color = colour, Thickness = 1, Transparency = 0.15, Parent = limb })
				end
			end
			local thick = Style.thickness
			local function rect(x, y, tint, clear, width, layer)
				stroke(x, y, x + W, y, tint, clear, width, layer)
				stroke(x, y + H, x + W, y + H, tint, clear, width, layer)
				stroke(x, y, x, y + H, tint, clear, width, layer)
				stroke(x + W, y, x + W, y + H, tint, clear, width, layer)
			end
			if show.Box then
				if Style.fill > 0 then
					block(0, 0, W, H, colour, 1 - Style.fill / 100, 7)
				end
				if Style.box == "Full" then
					if Style.edge then
						rect(0, 0, SHADOW, 0.4, thick + 2, 8)
					end
					rect(0, 0, colour, 0, thick, 9)
				elseif Style.box == "3D" then
					rect(-6, 5, colour, 0, thick, 9)
					rect(6, -5, colour, 0, thick, 9)
					for _, spot in ipairs({ { 0, 0 }, { W, 0 }, { 0, H }, { W, H } }) do
						stroke(spot[1] - 6, spot[2] + 5, spot[1] + 6, spot[2] - 5, colour, 0, thick, 9)
					end
				else
					for _, spot in ipairs({ { 0, 0, 1, 1 }, { W, 0, -1, 1 }, { 0, H, 1, -1 }, { W, H, -1, -1 } }) do
						for _, reach in ipairs({ { 16 * spot[3], 0 }, { 0, 16 * spot[4] } }) do
							if Style.edge then
								stroke(spot[1], spot[2], spot[1] + reach[1], spot[2] + reach[2], SHADOW, 0.4, thick + 2, 8)
							end
							stroke(spot[1], spot[2], spot[1] + reach[1], spot[2] + reach[2], colour, 0, thick, 9)
						end
					end
				end
			end
			if show.Name then
				words("Enemy", -Style.size - 5, Style.size, Style.ownText and Style.textColour or colour)
			end
			local below = H + 4
			if show["Health bar"] then
				if Style.bar == "Left" then
					local x = -6 - thick
					block(x - 1, -1, 5, H + 2, SHADOW, 0.2, 8)
					block(x, H * 0.3, 3, H * 0.7, healthColour(0.7), 0, 9)
				else
					block(-1, below - 1, W + 2, 5, SHADOW, 0.2, 8)
					block(0, below, W * 0.7, 3, healthColour(0.7), 0, 9)
					below += 7
				end
			end
			local details = detailsOf({ health = 70, maxHealth = 100 }, 42)
			if details ~= "" then
				words(details, below, math.max(Style.size - 2, 9), Style.infoColour)
			end
			if show.Tracer then
				if Style.tracer == "Bottom" then
					stroke(W / 2, H, W / 2, H + 60, colour, 0.45, thick, 4)
				else
					stroke(W / 2, H, W / 2 + 160, H / 2, colour, 0.45, thick, 4)
				end
			end
		end
		return draw
	end

	function Library:AddStylePage(tab)
		local page = tab:AddSubTab("Style")
		local controls, busy, draw = {}, true, nil
		local function bind(key, control)
			controls[key] = control
			control:OnChanged(function(value)
				if busy == true then
					return
				end
				accept(key, value)
				if busy ~= "preset" then
					if Style.preset ~= "Custom" then
						Style.preset = "Custom"
						controls.preset:SetValue("Custom")
					end
					draw()
				end
				saveStyle()
			end)
			return control
		end
		local ID = "__vesper_style_"

		local look = page:AddLeftGroupbox("Preview")
		draw = preview(look:AddRow(178))
		controls.preset = look:AddDropdown(ID .. "preset", { Text = "Preset", Values = { "Vesper", "Minimal", "Bold", "Custom" }, Default = Style.preset,
			Hint = "A starting point. Changing anything below makes it Custom." })
		controls.preset:OnChanged(function(name)
			if busy or not PRESETS[name] then
				return
			end
			Style.preset = name
			busy = "preset"
			for key, value in pairs(PRESETS[name]) do
				accept(key, value)
				controls[key]:SetValue(key == "show" and value or Style[key])
			end
			busy = false
			draw()
			saveStyle()
		end)
		bind("show", look:AddDropdown(ID .. "show", { Text = "Show", Multi = true, Values = SHOWS, Default = Style.show }))
		local one = look:AddToggle(ID .. "oneColour", { Text = "One colour for everything", Default = Style.oneColour, Hint = "Ignores the colour of each type and uses this one." })
		one:AddColorPicker(ID .. "colour", { Text = "Colour", Default = Style.colour })
		bind("oneColour", one.Option)
		bind("colour", one.Color)

		local extras = page:AddLeftGroupbox("Extras")
		bind("tracer", extras:AddDropdown(ID .. "tracer", { Text = "Tracers From", Values = CHOICES.tracer, Default = Style.tracer }))
		bind("glow", extras:AddSlider(ID .. "glow", { Text = "Glow Strength", Min = 0, Max = 100, Default = Style.glow, Suffix = "%" }))
		bind("fade", extras:AddToggle(ID .. "fade", { Text = "Fade With Distance", Default = Style.fade }).Option)
		bind("arrows", extras:AddToggle(ID .. "arrows", { Text = "Off-screen Arrows", Default = Style.arrows, Hint = "Arrows that point at players and bosses you can't see." }).Option)
		bind("arrowRadius", extras:AddSlider(ID .. "arrowRadius", { Text = "Arrow Distance", Under = ID .. "arrows", Min = 20, Max = 100, Default = Style.arrowRadius, Suffix = "%",
			Hint = "How far from the middle of your screen they sit." }))

		local words = page:AddRightGroupbox("Text")
		bind("font", words:AddDropdown(ID .. "font", { Text = "Font", Values = CHOICES.font, Default = Style.font }))
		bind("size", words:AddSlider(ID .. "size", { Text = "Text Size", Min = 9, Max = 22, Default = Style.size }))
		bind("outline", words:AddToggle(ID .. "outline", { Text = "Text Outline", Default = Style.outline }).Option)
		local own = words:AddToggle(ID .. "ownText", { Text = "Own name colour", Default = Style.ownText, Hint = "Off: names use the colour of their type." })
		own:AddColorPicker(ID .. "textColour", { Text = "Name colour", Default = Style.textColour })
		bind("ownText", own.Option)
		bind("textColour", own.Color)
		bind("infoColour", words:AddColorPicker(ID .. "infoColour", { Text = "Details Colour", Default = Style.infoColour }))

		local shape = page:AddRightGroupbox("Box")
		bind("box", shape:AddDropdown(ID .. "box", { Text = "Box Style", Values = CHOICES.box, Default = Style.box }))
		bind("thickness", shape:AddSlider(ID .. "thickness", { Text = "Line Thickness", Min = 1, Max = 4, Default = Style.thickness }))
		bind("fill", shape:AddSlider(ID .. "fill", { Text = "Box Fill", Min = 0, Max = 80, Default = Style.fill, Suffix = "%" }))
		bind("edge", shape:AddToggle(ID .. "edge", { Text = "Dark Edge", Default = Style.edge, Hint = "A dark line around the box so it's easy to see on bright maps." }).Option)
		bind("bar", shape:AddDropdown(ID .. "bar", { Text = "Health Bar", Values = CHOICES.bar, Default = Style.bar }))
		busy = false
		draw()
		return page
	end
end

function Library:Unload()
	if Library.Unloaded then
		return
	end
	pcall(U.saveNow)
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

Library.Kit = U
return Library
