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
	Library:DefineAsset("Logo", { Path = "assets/logo.png", Version = 1 })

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
	function U.logo(parent, size, props)
		props = props or {}
		local image = U.new("ImageLabel", {
			Name = "Logo",
			BackgroundTransparency = 1,
			Image = Library.LogoImage or "",
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(size, size),
			Position = props.Position or UDim2.new(),
			AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
			LayoutOrder = props.LayoutOrder or 0,
			ZIndex = props.ZIndex or 1,
			Parent = parent,
		})
		if not Library.LogoImage then
			task.spawn(function()
				local id = Library:GetAsset("Logo")
				if id then
					Library.LogoImage = Library.LogoImage or id
				end
				if image.Parent and Library.LogoImage then
					image.Image = Library.LogoImage
				end
			end)
		end
		return image
	end
end
