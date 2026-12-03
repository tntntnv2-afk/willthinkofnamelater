local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/tntntnv2-afk/willthinkofnamelater/main/loader.lua"))()
getgenv().VesperDemo = Library
local Options = Library.Options

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local connections = {}
local function track(connection)
	table.insert(connections, connection)
	return connection
end
local function humanoid()
	local character = LocalPlayer.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

Library:SetFolder("VesperDemo")
local Window = Library:CreateWindow({ Width = 860, Height = 560 })

local Player = Window:AddTab("Player", "Player")
local Movement = Player:AddSubTab("Movement")
local View = Player:AddSubTab("Camera")

local Speed = Movement:AddLeftGroupbox("Speed")
Speed:AddToggle("SpeedOn", { Text = "Walk speed", Default = false })
	:AddKeybind("SpeedKey", { Default = "LeftShift", Mode = "Hold", Text = "Walk speed" })
Speed:AddSlider("SpeedValue", { Text = "Speed", Min = 16, Max = 150, Default = 40, Rounding = 0 })
Speed:AddLabel("Hold the bind to run faster.")

local Jump = Movement:AddLeftGroupbox("Jump")
Jump:AddToggle("JumpOn", { Text = "Jump power", Default = false })
Jump:AddSlider("JumpValue", { Text = "Power", Min = 50, Max = 250, Default = 90, Rounding = 0 })
Jump:AddToggle("InfJump", { Text = "Infinite jump", Default = false })
	:AddKeybind("InfJumpKey", { Default = "None", Mode = "Toggle", Text = "Infinite jump" })

local Character = Movement:AddRightGroupbox("Character")
Character:AddToggle("Noclip", { Text = "Noclip", Default = false })
	:AddKeybind("NoclipKey", { Default = "N", Mode = "Toggle", Text = "Noclip" })
Character:AddInput("GotoName", { Text = "Go to player", Placeholder = "Username" })
Character:AddButton({ Text = "Teleport", Func = function()
	local wanted = string.lower(Options.GotoName.Value or "")
	if wanted == "" then
		Library:Notify("Teleport", "Type a username first.", 3)
		return
	end
	for _, other in ipairs(Players:GetPlayers()) do
		local root = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		local mine = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if other ~= LocalPlayer and root and mine and (string.find(string.lower(other.Name), wanted, 1, true)
			or string.find(string.lower(other.DisplayName), wanted, 1, true)) then
			mine.CFrame = root.CFrame * CFrame.new(0, 0, 4)
			Library:Notify("Teleport", "Moved to " .. other.Name .. ".", 3)
			return
		end
	end
	Library:Notify("Teleport", "Nobody here matches that name.", 4)
end })
Character:AddButton({ Text = "Reset character", Func = function()
	local hum = humanoid()
	if hum then
		hum.Health = 0
	end
end })

local Cam = View:AddLeftGroupbox("Field of view")
Cam:AddToggle("FovOn", { Text = "Custom FOV", Default = false })
Cam:AddSlider("FovValue", { Text = "FOV", Min = 40, Max = 120, Default = 90, Rounding = 0, Suffix = "°" })
local Zoom = View:AddRightGroupbox("Zoom")
Zoom:AddSlider("ZoomMax", { Text = "Max zoom out", Min = 15, Max = 1000, Default = 128, Rounding = 0, Suffix = " studs", Callback = function(value)
	LocalPlayer.CameraMaxZoomDistance = value
end })

local Visuals = Window:AddTab("Visuals", "Visuals")
local Esp = Visuals:AddSubTab("ESP")
local World = Visuals:AddSubTab("World")

local EspBox = Esp:AddLeftGroupbox("Players")
EspBox:AddToggle("EspOn", { Text = "Highlight players", Default = false })
	:AddKeybind("EspKey", { Default = "None", Mode = "Toggle", Text = "Player ESP" })
	:AddColorPicker("EspColor", { Default = Color3.fromRGB(237, 234, 226), Text = "Fill colour" })
EspBox:AddSlider("EspFill", { Text = "Fill", Min = 0, Max = 1, Default = 0.6, Rounding = 2 })
EspBox:AddDropdown("EspDepth", { Text = "Show", Values = { "Through walls", "Only when visible" }, Default = "Through walls" })
local EspInfo = Esp:AddRightGroupbox("Filter")
EspInfo:AddToggle("EspTeam", { Text = "Skip my team", Default = false })
EspInfo:AddSlider("EspRange", { Text = "Range", Min = 50, Max = 5000, Default = 1500, Rounding = 0, Suffix = " studs" })

local Light = World:AddLeftGroupbox("Lighting")
Light:AddToggle("Fullbright", { Text = "Fullbright", Default = false })
Light:AddToggle("TimeOn", { Text = "Set time of day", Default = false })
Light:AddSlider("TimeValue", { Text = "Hour", Min = 0, Max = 24, Default = 14, Rounding = 1 })
local Fog = World:AddRightGroupbox("Fog")
Fog:AddToggle("NoFog", { Text = "Remove fog", Default = false })

local Controls = Window:AddTab("Controls", "Misc")
local Gallery = Controls:AddSubTab("Gallery")
local Wide = Controls:AddSubTab("Wide page", true)

local Pick = Gallery:AddLeftGroupbox("Dropdowns")
Pick:AddDropdown("DemoSingle", { Text = "Single", Values = { "Low", "Medium", "High", "Ultra" }, Default = "Medium" })
Pick:AddDropdown("DemoMulti", { Text = "Multi", Values = { "Swords", "Bows", "Staffs", "Daggers", "Axes" }, Multi = true, Default = { "Swords" } })
local names = {}
for i = 1, 30 do
	names[i] = "Item " .. i
end
Pick:AddDropdown("DemoSearch", { Text = "With search", Values = names, Default = "Item 1" })
Pick:AddDropdown("DemoPlayers", { Text = "Players", Values = {}, Default = nil })
Pick:AddButton({ Text = "Refresh player list", Func = function()
	local list = {}
	for _, other in ipairs(Players:GetPlayers()) do
		table.insert(list, other.Name)
	end
	Options.DemoPlayers:SetValues(list)
	Library:Notify("Players", #list .. " in this server.", 3)
end })

local Other = Gallery:AddRightGroupbox("Everything else")
Other:AddToggle("DemoToggle", { Text = "Toggle with a bind and a colour", Default = true })
	:AddKeybind("DemoKey", { Default = "G", Mode = "Toggle", Text = "Demo toggle" })
	:AddColorPicker("DemoColor", { Default = Color3.fromRGB(255, 104, 104) })
Other:AddSlider("DemoSlider", { Text = "Slider", Min = 0, Max = 100, Default = 35, Rounding = 0, Suffix = "%" })
Other:AddInput("DemoInput", { Text = "Text", Placeholder = "Type here" })
Other:AddInput("DemoNumber", { Text = "Number", Default = "60", Numeric = true })
Other:AddDivider()
Other:AddButton({ Text = "Send a notification", Func = function()
	Library:Notify("Hello", "Slider is at " .. Options.DemoSlider.Value .. "%, text is \"" .. tostring(Options.DemoInput.Value) .. "\".", 5)
end })
Other:AddLabel("Labels take <b>rich text</b> and wrap onto more lines when they need to.")

local Notes = Wide:AddLeftGroupbox("One column")
Notes:AddLabel("A sub tab made with AddSubTab(name, true) uses one wide column. Good for long text, lists and previews.")
Notes:AddDropdown("DemoAccent", { Text = "Accent", Values = { "Bone", "Blue", "Violet", "Mint", "Amber", "Rose" }, Default = "Bone", Callback = function(value)
	local colors = {
		Bone = Color3.fromRGB(237, 234, 226),
		Blue = Color3.fromRGB(61, 139, 255),
		Violet = Color3.fromRGB(139, 108, 255),
		Mint = Color3.fromRGB(64, 201, 162),
		Amber = Color3.fromRGB(240, 170, 60),
		Rose = Color3.fromRGB(240, 96, 130),
	}
	Library:SetAccent(colors[value] or colors.Bone)
end })
Notes:AddButton({ Text = "Unload the demo", Func = function()
	Library:Unload()
end })

local original = {
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	GlobalShadows = Lighting.GlobalShadows,
	ClockTime = Lighting.ClockTime,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
	Fov = Camera and Camera.FieldOfView or 70,
	Zoom = LocalPlayer.CameraMaxZoomDistance,
}
local baseSpeed, baseJump = nil, nil
local highlights = {}
local collided = {}

local function clearHighlight(other)
	if highlights[other] then
		highlights[other]:Destroy()
		highlights[other] = nil
	end
end

track(UserInputService.JumpRequest:Connect(function()
	local hum = humanoid()
	if Options.InfJump.Value and hum then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end))
track(Players.PlayerRemoving:Connect(clearHighlight))

local lit, timed, fogged, fovSet = false, false, false, false
track(RunService.Stepped:Connect(function()
	local character = LocalPlayer.Character
	if Options.Noclip.Value and character then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				collided[part] = true
				part.CanCollide = false
			end
		end
	elseif next(collided) then
		for part in pairs(collided) do
			if part.Parent then
				part.CanCollide = true
			end
		end
		collided = {}
	end
end))
track(RunService.Heartbeat:Connect(function()
	local hum = humanoid()
	if hum then
		if Options.SpeedOn.Value then
			baseSpeed = baseSpeed or hum.WalkSpeed
			hum.WalkSpeed = Options.SpeedValue.Value
		elseif baseSpeed then
			hum.WalkSpeed = baseSpeed
			baseSpeed = nil
		end
		if Options.JumpOn.Value then
			baseJump = baseJump or hum.JumpPower
			hum.UseJumpPower = true
			hum.JumpPower = Options.JumpValue.Value
		elseif baseJump then
			hum.JumpPower = baseJump
			baseJump = nil
		end
	end

	Camera = workspace.CurrentCamera
	if Camera then
		if Options.FovOn.Value then
			fovSet = true
			Camera.FieldOfView = Options.FovValue.Value
		elseif fovSet then
			fovSet = false
			Camera.FieldOfView = original.Fov
		end
	end

	if Options.Fullbright.Value then
		lit = true
		Lighting.Ambient = Color3.new(1, 1, 1)
		Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		Lighting.Brightness = 2
		Lighting.GlobalShadows = false
	elseif lit then
		lit = false
		Lighting.Ambient = original.Ambient
		Lighting.OutdoorAmbient = original.OutdoorAmbient
		Lighting.Brightness = original.Brightness
		Lighting.GlobalShadows = original.GlobalShadows
	end
	if Options.TimeOn.Value then
		timed = true
		Lighting.ClockTime = Options.TimeValue.Value
	elseif timed then
		timed = false
		Lighting.ClockTime = original.ClockTime
	end
	if Options.NoFog.Value then
		fogged = true
		Lighting.FogStart = 1e6
		Lighting.FogEnd = 1e6
	elseif fogged then
		fogged = false
		Lighting.FogStart = original.FogStart
		Lighting.FogEnd = original.FogEnd
	end

	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	for _, other in ipairs(Players:GetPlayers()) do
		local character = other.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local show = Options.EspOn.Value and other ~= LocalPlayer and root ~= nil
			and not (Options.EspTeam.Value and other.Team ~= nil and other.Team == LocalPlayer.Team)
			and (not myRoot or (root.Position - myRoot.Position).Magnitude <= Options.EspRange.Value)
		if show then
			local mark = highlights[other]
			if not mark or mark.Parent ~= character then
				clearHighlight(other)
				mark = Instance.new("Highlight")
				mark.Name = "VesperDemo"
				mark.Parent = character
				highlights[other] = mark
			end
			local color = Options.EspColor.Value
			mark.FillColor = color
			mark.OutlineColor = color
			mark.FillTransparency = 1 - Options.EspFill.Value
			mark.DepthMode = Options.EspDepth.Value == "Through walls" and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		else
			clearHighlight(other)
		end
	end
end))

Library:OnUnload(function()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	for other in pairs(highlights) do
		clearHighlight(other)
	end
	for part in pairs(collided) do
		if part.Parent then
			part.CanCollide = true
		end
	end
	local hum = humanoid()
	if hum then
		if baseSpeed then
			hum.WalkSpeed = baseSpeed
		end
		if baseJump then
			hum.JumpPower = baseJump
		end
	end
	if Camera then
		Camera.FieldOfView = original.Fov
	end
	LocalPlayer.CameraMaxZoomDistance = original.Zoom
	Lighting.Ambient = original.Ambient
	Lighting.OutdoorAmbient = original.OutdoorAmbient
	Lighting.Brightness = original.Brightness
	Lighting.GlobalShadows = original.GlobalShadows
	Lighting.ClockTime = original.ClockTime
	Lighting.FogStart = original.FogStart
	Lighting.FogEnd = original.FogEnd
end)

Library:SetKeybindList(true)
Library:Notify("Vesper demo", "Loaded. Press RightControl to hide the menu.", 5)
