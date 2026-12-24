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
	Library:DefineAsset("Logo", { Name = "logo_mark", Version = 3, Data = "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" })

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
