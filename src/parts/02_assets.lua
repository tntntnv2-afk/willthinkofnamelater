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
