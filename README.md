# Vesper

A Roblox UI library: a compact window with tabs along the top, two columns of folding sections, toggles with keybinds and colour pickers, sliders, dropdowns, inputs, buttons, search across every tab, notifications, a keybind list, a watermark, a built-in settings page, saved configs, auto execute, and an ESP with one shared style.

Everything in this repo is our own code. The icons are from Lucide (ISC licence, see `assets/LUCIDE_LICENSE.txt`).

## Load

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/tntntnv2-afk/willthinkofnamelater/main/loader.lua"))()
```

The loader downloads the newest library on every start and keeps a copy in `Vesper/library_cache.lua`. If GitHub hasn't answered within 5 seconds it starts from that saved copy.

## Use

```lua
local Options = Library.Options
local Window = Library:CreateWindow({ Name = "Vesper", Folder = "Vesper/MyScript", Width = 760, Height = 540 })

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
- `AddSubTab(name, true)` makes a one-column page. With more than one sub-tab, a row of buttons shows under the tabs.
- Any control takes `Hint = "..."` (shown on hover) and `Under = "ToggleId"` (sits under that toggle and dims while it is off).
- `local A, B = Box:AddTabs({ "Settings", "Colours" })` puts small tabs inside a section.
- `examples/everything.lua` uses every control.

### Window options

| Option | What it does |
| --- | --- |
| `Name`, `Width`, `Height` | Title and starting size |
| `Folder` | Where configs and menu settings are saved |
| `AutoExecute = { Name, Universe, Loader }` | Adds an Auto Execute section that runs `Loader` again after a teleport in that game |
| `AutoSave = false` | "Remember my settings" starts off instead of on |
| `Performance = false` | Leaves out the Performance page |
| `IntroHold = true` | Shows "Loading" until `Window:EndIntro()`; `EndIntro("text")` leaves a message up instead |

### ESP

```lua
Library:AddStylePage(VisualsTab)

Library.Esp:OnFrame("players", function(origin)
	Library.Esp:Draw(model, { model = model, root = root, title = "Name", color = color, health = 80, maxHealth = 100, range = 1000, arrow = true })
end)

Library.Esp:Mark("chest", { position = position, title = "Chest", color = color, info = { "rare" } })
Library.Esp:Unmark("chest")
```

The box is fitted to the visible body. Without `root`, pass `cframe` and `size` instead.

`AddStylePage` adds the Style page: preview, presets, what to show, font, box, health bar, tracers, glow, arrows. The style is saved in `Vesper/style.json` and shared by every script that uses this library.

## Library

| Call | What it does |
| --- | --- |
| `Library:Notify(title, text, seconds)` | Card in the bottom right |
| `Library:SetToggleKey(key)` | Key that shows and hides the menu (default RightControl) |
| `Library:SetScale(number)` | Menu size, 1 is normal |
| `Library:SetKeybindList(on, showUnused)` | The keybind list panel |
| `Library:SetWatermark(on)` | The bar at the top of the screen |
| `Library:SetAccent(color)` | Accent colour for the whole menu |
| `Library:SetFolder(name)` | Folder for configs (default `Vesper`) |
| `Library:SaveConfig(name)`, `LoadConfig`, `DeleteConfig`, `ListConfigs` | Configs in `<folder>/configs` |
| `Library:SetAutoload(name)`, `GetAutoload()`, `LoadAutoload()` | Config that loads on start |
| `Library:OnUnload(fn)`, `Library:Unload()` | Clean up |

The Settings tab is built in: menu key, size, accent, watermark, keybind list, configs, auto execute and performance.

Keybind chips: left click to set a key (Escape clears it), right click to pick Toggle, Hold or Always. Sliders: right click to type a number, double click to reset.

## Build

The library is written in parts under `src/parts`. `python tools/build.py` joins them into `src/ui/Library.lua`, which is the file the loader downloads.
