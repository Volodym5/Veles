# Veles UI

A self-contained Roblox UI library: a near-black utility menu with layered
white-on-glass surfaces, 1px hairlines, a blue state accent, and an optional
UI-local acrylic blur that only affects the area behind the window.

## Files

- `Veles.luau` — the library (single file; configs and icons use executor file APIs)
- `VelesDemo.luau` — a full Rage-page demo, plus Visuals and Inventory subtab examples
- `NOTES.md` — implementation notes and design decisions
- `ui_visual_spec.md` — measured layout and material target

## Quick start

Place `Veles.luau` in the executor workspace, then:

```lua
local Veles = loadstring(readfile("Veles.luau"))()

local Window = Veles:CreateWindow({
    Title = "Veles",
    Subtitle = "Utility Suite",
    ConfigFolder = "Veles",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Tab = Window:CreateTab({ Name = "Rage", Group = "AIMBOT", Icon = "crosshair" })
local Main = Tab:CreateSection({ Name = "MAIN" })
Main:CreateToggle({ Name = "Enabled", Flag = "enabled", Default = false })
```

Toggle the menu with `RightShift` and drag it by the top bar. Run
`VelesDemo.luau` for the complete example.
