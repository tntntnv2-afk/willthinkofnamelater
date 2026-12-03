# Vesper

A Roblox UI library: a sidebar window with sub-tab pills, two-column sections, toggles with keybinds and colour pickers, sliders, dropdowns with search, inputs, buttons, labels, notifications, a keybind list, a watermark, a built-in settings page, and saved configs with autoload.

Everything in this repo is our own code. The icons are from Lucide (ISC licence, see `assets/LUCIDE_LICENSE.txt`).

## Load

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/tntntnv2-afk/willthinkofnamelater/main/loader.lua"))()
```

The loader downloads the newest library on every start and keeps a copy in `Vesper/library_cache.lua`. If GitHub hasn't answered within 5 seconds it starts from that saved copy.

## Use

```lua
local Options = Library.Options
local Window = Library:CreateWindow({ Width = 860, Height = 560 })

local Main = Window:AddTab("Main", "Main")
local Combat = Main:AddSubTab("Combat")
local Box = Combat:AddLeftGroupbox("Aimbot")

Box:AddToggle("AimbotOn", { Text = "Enable aimbot", Default = false })
	:AddKeybind("AimbotKey", { Default = "Q", Mode = "Toggle" })
	:AddColorPicker("AimbotColor", { Default = Color3.fromRGB(61, 139, 255) })
Box:AddSlider("Fov", { Text = "FOV size", Min = 10, Max = 400, Default = 120, Rounding = 0, Suffix = "px" })
Box:AddDropdown("Part", { Text = "Target part", Values = { "Head", "Torso" }, Default = "Head" })
Box:AddDropdown("Guns", { Text = "Apply to", Values = { "Rifles", "Pistols" }, Multi = true, Default = { "Rifles" } })
Box:AddInput("Name", { Text = "Whitelist player", Placeholder = "Username" })
Box:AddButton({ Text = "Add", Func = function() end })
Box:AddLabel("Plain text. <b>Rich text</b> works.")

Options.AimbotOn:OnChanged(function(on) end)
Options.Fov:SetValue(200)
```

- `Options[id].Value`, `:SetValue(value)`, `:OnChanged(fn)`; dropdowns also have `:SetValues(list)`.
- A multi dropdown's value is a set: `{ Rifles = true }`.
- `AddSubTab(name, true)` makes a one-column page.
- Tab icons are Lucide names (`"swords"`, `"eye"`, `"shield"`), or one of `Main`, `Visuals`, `Farms`, `Player`, `Safety`, `Misc`, `Settings`, `Travel`, `Combat`.

## Library

| Call | What it does |
| --- | --- |
| `Library:Notify(title, text, seconds)` | Card in the bottom right with a countdown bar |
| `Library:SetToggleKey(key)` | Key that shows and hides the menu (default RightControl) |
| `Library:SetScale(number)` | Menu size, 1 is normal |
| `Library:SetKeybindList(on, showUnused)` | The keybind list panel |
| `Library:SetWatermark(on)` | The bar at the top of the screen |
| `Library:SetAccent(color)` | Accent colour for the whole menu |
| `Library:SetStatus(text, "good" / "warn" / "bad")` | Shows a status line at the bottom of the sidebar (hidden until you call it; pass "" to hide) |
| `Library:SetFolder(name)` | Folder for configs (default `Vesper`) |
| `Library:SaveConfig(name)`, `LoadConfig`, `DeleteConfig`, `ListConfigs` | Configs in `<folder>/configs` |
| `Library:SetAutoload(name)`, `GetAutoload()`, `LoadAutoload()` | Config that loads on start |
| `Library:OnUnload(fn)`, `Library:Unload()` | Clean up |

The gear button opens a built-in settings page (menu key, size, watermark, keybind list, accent, configs).

Keybind chips: left click to set a key (Escape clears it), right click to switch between Toggle, Hold and Always.

## Coming from Tempest

The options API is the same one `tempest_ui.lua` exposed, so the hub script only needs its UI line pointed at the loader above. Configs saved under `Tempest/configs` are copied into `Vesper/configs` the first time Vesper runs.

## Build

The library is written in parts under `src/parts`. `python tools/build.py` joins them into `src/ui/Library.lua`, which is the file the loader downloads.
