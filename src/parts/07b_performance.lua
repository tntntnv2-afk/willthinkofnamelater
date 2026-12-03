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
