local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/tntntnv2-afk/willthinkofnamelater/main/loader.lua"))()

local Window = Library:CreateWindow({
	Name = "Vesper",
	Folder = "Vesper/Example",
	Width = 760,
	Height = 540,
})

local Combat = Window:AddTab("Combat")
local Visuals = Window:AddTab("Visuals")

local Main = Combat:AddSubTab("Main")
local Extra = Combat:AddSubTab("Extra")
local Esp = Visuals:AddSubTab("ESP")

local Box = Main:AddLeftGroupbox("Toggles")
Box:AddToggle("Feature", { Text = "Enable feature", Default = false, Hint = "Shows when you hover over it.", Callback = function(on)
	print("Feature", on)
end }):AddKeybind("FeatureKey", { Default = "F", Mode = "Toggle", Text = "Feature" })
Box:AddToggle("FeatureSmart", { Text = "Setting under it", Under = "Feature", Default = true })
Box:AddSlider("FeatureRange", { Text = "Range", Under = "Feature", Min = 0, Max = 100, Default = 25, Rounding = 0, Suffix = " st" })
Box:AddToggle("Glow", { Text = "Toggle with a colour", Default = true }):AddColorPicker("GlowColour", { Text = "Glow colour", Default = Color3.fromRGB(120, 200, 255) })
Box:AddKeybind("Dash", { Text = "Press a key to do something", Mode = "Press", Callback = function()
	Library:Notify("Example", "Pressed", 3)
end })

local Pick = Main:AddRightGroupbox("Pick and type")
Pick:AddDropdown("Mode", { Text = "Mode", Values = { "Fast", "Normal", "Slow" }, Default = "Normal" })
Pick:AddDropdown("Targets", { Text = "Targets", Multi = true, Values = { "Mobs", "Bosses", "Players" }, Default = { "Mobs", "Bosses" } })
Pick:AddInput("Name", { Text = "Name", Placeholder = "Type here", Default = "" })
Pick:AddDivider()
Pick:AddLabel("Text that explains something.")
Pick:AddButton({ Text = "Button", Func = function()
	Library:Notify("Example", "Mode is " .. Library.Options.Mode.Value, 3)
end })

local Tabbed = Extra:AddLeftGroupbox("Tabs in a section")
local First, Second = Tabbed:AddTabs({ "Settings", "Colours" })
First:AddToggle("Outline", { Text = "Outline", Default = true })
First:AddSlider("Size", { Text = "Size", Min = 10, Max = 20, Default = 13 })
Second:AddColorPicker("Main", { Text = "Main colour", Default = Color3.fromRGB(255, 170, 90) })

local Players = Esp:AddLeftGroupbox("Players")
Players:AddToggle("PlayerEsp", { Text = "Player ESP", Default = false })
Players:AddColorPicker("PlayerColour", { Text = "Colour", Under = "PlayerEsp", Default = Color3.fromRGB(120, 200, 255) })
Players:AddSlider("PlayerRange", { Text = "Max Distance", Under = "PlayerEsp", Min = 50, Max = 3000, Default = 1000, Suffix = "m" })
Players:AddToggle("SpotEsp", { Text = "Show a marker", Default = false }).Option:OnChanged(function(on)
	if on then
		Library.Esp:Mark("spot", { position = Vector3.new(0, 10, 0), title = "Spawn", color = Color3.fromRGB(255, 170, 90), info = { "example" } })
	else
		Library.Esp:Unmark("spot")
	end
end)
Library:AddStylePage(Visuals)

Library.Esp:OnFrame("players", function(origin)
	if not Library.Options.PlayerEsp.Value then
		return
	end
	local range = Library.Options.PlayerRange.Value
	for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
		local model = player.Character
		local root = model and model:FindFirstChild("HumanoidRootPart")
		local humanoid = model and model:FindFirstChildOfClass("Humanoid")
		if root and humanoid and player ~= game:GetService("Players").LocalPlayer and (root.Position - origin).Magnitude <= range then
			Library.Esp:Draw(model, {
				model = model,
				root = root,
				title = player.DisplayName,
				color = Library.Options.PlayerColour.Value,
				health = humanoid.Health,
				maxHealth = humanoid.MaxHealth,
				range = range,
				arrow = true,
			})
		end
	end
end)

Library.Options.Feature:OnChanged(function(on)
	print("Feature is now", on)
end)
Library:OnUnload(function()
	print("Unloaded")
end)

Library:LoadAutoload()
Library:Notify("Vesper", "Example loaded", 4)
