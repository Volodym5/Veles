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

## Icons

Roblox `ImageLabel`s can only load Roblox asset ids or local files resolved with
`getcustomasset`; they cannot load an arbitrary HTTPS URL or an SVG. The library
therefore fetches each Lucide SVG on first use, rasterizes it to a white 96px
`EditableImage`, and renders it as a normal `ImageLabel` tinted with
`ImageColor3`. PNGs such as `icons/logo.png` are written to a local file and
loaded through `getcustomasset`. There is no prebuilt sheet or icon index.

## Tabs and subtabs

Pages switch with a single 0.20s move: the new page fades from 35% over 0.14s
while gliding 20px on a Quint ease-out, and the old page is hidden immediately
(no cross-fade). The glide is written with scale-based positions so it moves in
fractional pixels and the curve is visible instead of stepping 1px per frame.
Subtab rows and their icons are built during setup and hidden until the parent
tab is open, so expanding a tab only repositions rows — the first Visuals or
Inventory open does no network, raster or row-rebuild work.
