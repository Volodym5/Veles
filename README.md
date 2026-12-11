# Veles UI

A self-contained Roblox UI library: a near-black utility menu with layered
white-on-glass surfaces, 1px hairlines, a blue state accent, and an optional
UI-local acrylic blur that only affects the area behind the window.

## Files

- `Veles.luau` — the library (single file; each icon SVG and the logo are fetched from GitHub at runtime, configs use executor file APIs)
- `VelesDemo.luau` — a full Rage-page demo, plus Visuals and Inventory subtab examples
- `NOTES.md` — implementation notes and design decisions
- `ui_visual_spec.md` — measured layout and material target

## Quick start

Inject the demo directly — it fetches the library and icons itself:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/VelesDemo.luau"))()
```

The library alone:

```lua
local Veles = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()

local Window = Veles:CreateWindow({
    Title = "Veles",
    Subtitle = "Utility Suite",
    ConfigFolder = "Veles",
    ToggleKey = Enum.KeyCode.RightShift,
    Acrylic = true,
})

local Tab = Window:CreateTab({ Name = "Rage", Group = "AIMBOT", Icon = "crosshair" })
local Main = Tab:CreateSection({ Name = "MAIN" })
Main:CreateToggle({ Name = "Enabled", Flag = "enabled", Default = false })
Window:Show()
```

Toggle the menu with `RightShift` and drag it by the top bar. Run
`VelesDemo.luau` for the complete example.
