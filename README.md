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
`getcustomasset`; they cannot take an HTTPS URL or an SVG. A `Decal` is a 3D
surface texture, not a 2D UI element. The library therefore fetches each Lucide
SVG on first use, parses its real path data, rasterizes it to a white glyph at
twice the display size, and renders it as an `ImageLabel` tinted with
`ImageColor3`. A fixed 96px texture is avoided: ImageLabels downsample with a
2×2 sample, so a 96px glyph at 15px skipped most texels and looked pixelated,
while 2× keeps the anti-aliased edges intact. Pre-uploading every icon would
need a hardcoded asset table or sheet; the runtime route keeps the catalog
data-driven. PNGs such as `icons/logo.png` are written to a local file and
loaded through `getcustomasset`. There is no prebuilt sheet or icon index.

## Tabs and subtabs

Pages switch with a single short move: the new page fades in from half
transparency over 0.12s while rising 10px on a 0.16s Quart ease-out, and the old page is hidden
immediately (no cross-fade). The move is written with scale-based positions so
it travels in fractional pixels and the curve is visible instead of stepping
1px per frame. Opening a tab also animates the rail: headings and rows glide to
their new Y on the same 0.18s timing while the subtab block fades out and the
new one fades in. Subtab rows and their icons are built during setup and hidden
until the parent tab is open, so expanding a tab only tweens rows — the first
Visuals or Inventory open does no network, raster or row-rebuild work.
