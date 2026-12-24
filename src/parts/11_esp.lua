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
