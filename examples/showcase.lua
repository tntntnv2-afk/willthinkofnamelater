local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/tntntnv2-afk/willthinkofnamelater/main/loader.lua"))()
getgenv().VesperShowcase = Library
local Options = Library.Options

local Window = Library:CreateWindow({ Width = 860, Height = 560 })

local Main = Window:AddTab("Main", "Main")
local Combat = Main:AddSubTab("Combat")
local Farming = Main:AddSubTab("Farming")
local Notes = Main:AddSubTab("Notes", true)

local Aimbot = Combat:AddLeftGroupbox("Aimbot")
Aimbot:AddToggle("AimbotOn", { Text = "Enable aimbot", Default = true })
	:AddKeybind("AimbotKey", { Default = "Q", Mode = "Toggle", Text = "Aimbot" })
	:AddColorPicker("AimbotColor", { Default = Color3.fromRGB(237, 234, 226), Text = "FOV colour" })
Aimbot:AddSlider("AimbotFov", { Text = "FOV size", Min = 10, Max = 400, Default = 120, Rounding = 0, Suffix = "px" })
Aimbot:AddSlider("AimbotSmooth", { Text = "Smoothing", Min = 0, Max = 1, Default = 0.35, Rounding = 2 })
Aimbot:AddDropdown("AimbotPart", { Text = "Target part", Values = { "Head", "Torso", "Closest" }, Default = "Head" })

local Hitbox = Combat:AddLeftGroupbox("Hitbox")
Hitbox:AddToggle("HitboxOn", { Text = "Enable hitbox", Default = false })
Hitbox:AddSlider("HitboxSize", { Text = "Expand amount", Min = 1, Max = 20, Default = 8, Rounding = 0, Suffix = " studs" })

local Trigger = Combat:AddRightGroupbox("Triggerbot")
Trigger:AddToggle("TriggerOn", { Text = "Enable triggerbot", Default = false }):AddKeybind("TriggerKey", { Default = "None", Mode = "Hold" })
Trigger:AddSlider("TriggerDelay", { Text = "Delay", Min = 0, Max = 500, Default = 120, Rounding = 0, Suffix = "ms" })
Trigger:AddInput("Whitelist", { Text = "Whitelist player", Placeholder = "Username" })
Trigger:AddButton({ Text = "Add to whitelist", Func = function()
	Library:Notify("Whitelist", "Added " .. (Options.Whitelist.Value ~= "" and Options.Whitelist.Value or "nobody") .. ".", 4)
end })

local Assist = Combat:AddRightGroupbox("Assistance")
Assist:AddToggle("Recoil", { Text = "Recoil control", Default = true })
Assist:AddDropdown("AssistParts", { Text = "Apply to", Values = { "Rifles", "Pistols", "Shotguns", "Snipers", "SMGs", "LMGs", "Bows", "Launchers", "Melee", "Throwables" },
	Multi = true, Default = { "Rifles", "Pistols" } })
Assist:AddLabel("Hold the bind to keep assistance on only while you are aiming.")

local Farm = Farming:AddLeftGroupbox("Auto farm")
Farm:AddToggle("FarmOn", { Text = "Auto farm", Default = false })
Farm:AddDropdown("FarmMob", { Text = "Target", Values = { "Bandit", "Wolf", "Golem" }, Default = "Wolf" })
local Loot = Farming:AddRightGroupbox("Loot")
Loot:AddToggle("LootOn", { Text = "Pick up loot", Default = true })
Loot:AddInput("LootRange", { Text = "Range", Default = "60", Numeric = true })

local About = Notes:AddLeftGroupbox("About")
About:AddLabel("This page uses one wide column. Use it for long text, previews or tables.")

local Visuals = Window:AddTab("Visuals", "Visuals")
local Esp = Visuals:AddSubTab("ESP")
local EspBox = Esp:AddLeftGroupbox("Players")
EspBox:AddToggle("EspOn", { Text = "Player ESP", Default = true }):AddColorPicker("EspColor", { Default = Color3.fromRGB(255, 104, 104) })
EspBox:AddToggle("EspNames", { Text = "Names", Default = true })
EspBox:AddToggle("EspHealth", { Text = "Health bars", Default = false })

local Player = Window:AddTab("Player", "Player")
local Move = Player:AddSubTab("Movement")
local Speed = Move:AddLeftGroupbox("Speed")
Speed:AddToggle("SpeedOn", { Text = "Speed", Default = false }):AddKeybind("SpeedKey", { Default = "LeftShift", Mode = "Hold" })
Speed:AddSlider("SpeedValue", { Text = "Walk speed", Min = 16, Max = 120, Default = 32, Rounding = 0 })

Window:AddTab("Safety", "Safety"):AddSubTab("General"):AddLeftGroupbox("Safety"):AddToggle("AntiAfk", { Text = "Anti AFK", Default = true })
Window:AddTab("Misc", "Misc"):AddSubTab("General"):AddLeftGroupbox("Misc"):AddButton({ Text = "Rejoin", Func = function() end })

Library:Notify("Vesper", "Loaded. Press RightControl to hide the menu.", 5)
