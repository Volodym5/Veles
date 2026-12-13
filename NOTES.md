# Veles UI

A near-black utility menu for Roblox, built as a self-contained Luau
library and matched to the reference CS2 menu: layered white-on-glass
overlays, 1px hairlines, a blue state accent, and a real UI-local backdrop
blur. Every tinted surface uses the same neutral near-black with only a faint
cool cast; the blue is reserved for the accent. Acrylic is opt-in: it
blurs the game behind the window through a camera-bound glass plate, and
nothing outside the window is blurred or dimmed. No control gradients, no
embossed knobs, no 3D bevels. The detailed target is recorded in
`ui_visual_spec.md`; this file documents how the implementation reaches it.

- `Veles.luau` — the library (single file, no dependencies beyond executor
  file APIs for configs and HTTP fetches for the Lucide SVG icons)
- `VelesDemo.luau` — a full Rage-page demo / visual test harness, plus Visuals
  and Inventory subtab examples
- `icons/` — the Lucide SVG catalog plus `logo.png`; every file is fetched on
  demand and converted at runtime, so there is no prebuilt sheet or index
- `references/` — the target reference captures used for layout and colour
  (local only, not part of the published tree)
- `ui_visual_spec.md` — the measured layout/material target

## Loading

```lua
-- demo (library + icons fetched at runtime)
loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/VelesDemo.luau"))()

-- library only
local Veles = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()
```

`readfile` paths are workspace-relative in most executors. Create the window
once; creating another one destroys the previous `VelesUI` and sweeps any
orphaned ScreenGui copies so reloads cannot stack two menus.

The Lucide icons live in the GitHub repo as individual 24×24 SVGs
(`icons/<name>.svg`). The first time an icon is drawn at a given size, the
library downloads its SVG, flattens the geometry and rasterizes a white glyph
at 2× the display size into an `EditableImage`; every use is a normal
`ImageLabel` tinted with `ImageColor3`. The raster and its geometry are
memoised in memory for the rest of the session; no sprite sheet or index is
needed and no SVG is written. A Roblox `Decal` is not an option here: it is a
3D face texture, and an `ImageLabel` needs a Roblox-hosted asset id. Runtime
Lucide SVGs have no asset id, so pre-uploading them would mean a hardcoded
asset table or sheet; parsing and rasterizing keeps the catalog data-driven.
`icons/logo.png` is downloaded once, written to a content-hashed file
and resolved through `getcustomasset` before it becomes the badge/header/footer
image; if the executor has no file APIs the badge keeps its `VL` monogram.

## Minimal example

```lua
local Veles = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()

local Window = Veles:CreateWindow({
    Title = "Veles",
    -- Logo = "", -- optional: override the default icons/logo.png
    Config = "Default",
    ConfigFolder = "Veles/configs",
    FooterTitle = "Veles",
    ToggleKey = Enum.KeyCode.RightShift,
    AutoSave = false,
})

local rage = Window:CreateTab({ Name = "Rage", Group = "AIMBOT", Icon = "crosshair" })
Window:CreateTab({ Name = "Legit", Group = "AIMBOT", Icon = "mouse" })
Window:CreateTab({ Name = "Visuals", Group = "COMMON", Icon = "image" })
Window:CreateTab({ Name = "Misc", Group = "COMMON", Icon = "sliders" })

local main = rage:CreateSection({ Name = "MAIN", Column = 1 })

main:CreateToggle({
    Name = "Enabled",
    Flag = "rage_enabled",
    Default = false,
    Callback = function(value)
        print("enabled", value)
    end,
})

main:CreateSlider({
    Name = "Field of View",
    Flag = "rage_fov",
    Min = 0, Max = 200, Default = 180, Decimals = 1, Suffix = "°",
})

Window:SelectTab(rage) -- optional; the first tab is selected automatically
```

## Window API

### `Veles:CreateWindow(options)`

| Option | Type | Default | Notes |
| --- | --- | --- | --- |
| `Title` | string | `Veles` | Header title |
| `Logo` | string | `icons/logo.png` | Optional badge image (URL, asset id, local path, or short text); empty or omitted uses `icons/logo.png` |
| `Config` | string | `Default` | Initial config name shown in the topbar |
| `ConfigFolder` | string | — | Enables `SaveConfig` / `LoadConfig` |
| `FooterTitle` | string | `Veles` | Footer button label |
| `ToggleKey` | Enum.KeyCode | `RightShift` | Shows/hides the menu |
| `AutoSave` | boolean | `false` | Save on control changes (debounced) |
| `Scale` | number or `"fit"` | fit-to-viewport | `1` = design size; clamped ≥ 0.4 |
| `Accent` | Color3 | `#506FC9` | Overrides the blue accent; `AccentIcon` is derived for thin icon strokes |
| `Acrylic` | boolean | `false` | Opt-in near-black glass fills, frost grain and a UI-local blurred backdrop |
| `Animations` | boolean | `true` | Tweens and popup pop-in |
| `ShowBadgeWhenHidden` | boolean | `true` | Small AE badge while hidden |
| `OnTabCreated`, `OnTabChanged`, `OnConfigLoaded` | function | — | Hooks |

### Methods

| Method | Description |
| --- | --- |
| `Window:CreateTab(config)` | Add a tab; returns the tab |
| `Window:GetTab(name)` | Find a tab, or a subtab by name / `"Tab/Sub"` |
| `Window:SelectTab(tabOrName)` | Switch pages (tab, subtab, or name), close popups |
| `Window:Toggle()` | Show/hide the window |
| `Window:Center()` | Re-center the window |
| `Window:SetAcrylic(bool)` | Toggle the blurred backdrop, dark glass fills and grain |
| `Window:Notify({ Title, Text })` | Toast notification |
| `Window:GetFlag(flag)` / `SetFlag(flag, value)` | Read/write a control |
| `Window:SaveConfig(name, silent)` | Write `ConfigFolder/<name>.json` |
| `Window:LoadConfig(name)` | Apply a saved config |
| `Window:ListConfigs()` | Names of configs in the folder |
| `Window:Destroy()` | Unload the menu and clear `getgenv().VelesUI` |

`Window.Controls[flag]` exposes every registered control; each has `Get()`,
`Set(value, silent?)`, and type-specific fields. Call them with a dot:
`Window.Controls.rage_fov.Set(120)`. These are plain functions, not methods —
`api:Set(120)` passes the api table itself as the value.

## Tabs and sections

```lua
local tab = Window:CreateTab({
    Name = "Rage",
    Group = "AIMBOT",
    Dim = false,            -- grey out the nav label
    Icon = "crosshair",     -- see below
})

local left  = tab:CreateSection({ Name = "MAIN", Column = 1 })
local right = tab:CreateSection({ Name = "OTHER", Column = 2 })
```

### Subtabs

A tab can own subtabs. They are full `Tab` objects with their own `page`,
sections and column geometry, but they are not listed as top-level tabs: when
their parent is selected the rail shows the parent lit and the subtabs nested
under it, indented 22px, 32px tall, with 15px icons and 15px text. Clicking a
parent that has subtabs opens its first subtab; the parent's own `page` stays
empty and unused.

```lua
local visuals = Window:CreateTab({ Name = "Visuals", Group = "COMMON", Icon = "image" })

local player = visuals:CreateSubTab({ Name = "Player", Icon = "user" })
local world  = visuals:CreateSubTab({ Name = "World", Icon = "globe", Dim = true })

-- subtabs take sections exactly like tabs
player:CreateSection({ Name = "ESP", Column = 1 })
world:CreateSection({ Name = "WORLD", Column = 1 })

Window:SelectTab(player)          -- works with the object
Window:SelectTab("Visuals/World") -- or by path
Window:SelectTab("World")         -- or by unique name
Window:GetTab("Visuals/World")    -- lookup (also finds subtabs)
```

`Tab:CreateSubTab(config)` accepts `Name`, `Icon` (any form from the section
below) and `Dim`, and returns the subtab; `Tab:GetSubTab(name)` finds one.
`Window.Tabs` still holds only top-level tabs, so iterating it is unchanged.
`Dim` fades the label and icon to 45% transparency without disabling the row —
the same visual state a top-level `Dim` tab has.

### `Icon`

`Icon` accepts a Lucide name, your own Roblox artwork, a local file, or a
builder function. All four forms are resolved by `Icons.build`, which the
sidebar uses; an unknown name falls back to the placeholder glyph instead of an
empty slot.

```lua
Icon = "mouse"                       -- Lucide name (case/space/underscore tolerant)
Icon = "arrow"                       -- alias -> arrow-right
Icon = "close"                       -- alias -> x
Icon = "arrow-right"                 -- any file in icons/<name>.svg
Icon = "card"                        -- alias -> credit-card
Icon = "grid"                        -- alias -> grid-3x3
Icon = "rbxassetid://1234567"        -- Roblox asset id, kept in its own colours
Icon = "1234567"                     -- same id as a string
Icon = 1234567                       -- same, as a number
Icon = "https://www.roblox.com/asset/?id=1234567"  -- pasted link, id extracted
Icon = "rbxasset://textures/ui/x.png"
Icon = "https://example.com/icon.png"
Icon = "myicons/aim.png"             -- local file (isfile + getcustomasset)
Icon = { Image = "rbxassetid://123", Tint = true }  -- tint with the theme colour
Icon = { Key = "swords" }
Icon = function(parent, color, size)  -- full control
    return myIconHolder
end
```

- **Names.** Any SVG in the catalog works: `crosshair target mouse keyboard
  gamepad image layers credit-card blocks sliders-horizontal grid-3x3 search save
  globe settings house user users bell chevron-down chevron-up chevron-left
  chevron-right arrow-up arrow-down arrow-left arrow-right ellipsis check x plus
  minus star heart eye eye-off lock lock-open shield swords skull ghost gift
  trophy folder file link download upload copy trash pencil monitor terminal cpu
  wifi code zap database clock calendar funnel refresh-cw power`. The file name is
  the key; the library fetches `icons/<key>.svg` on first draw and converts it.
- **Aliases.** Friendly words resolve to catalog files: `arrow` (arrow-right),
  `close` (x), `dots`/`more` (ellipsis), `cog`/`gear` (settings), `aim` (target),
  `aimbot` (crosshair), `account`/`profile` (user), `group`/`team` (users),
  `notification` (bell), `find` (search), `add` (plus), `bin`/`delete` (trash),
  `edit` (pencil), `hide` (eye-off), `show` (eye), `favourite` (star),
  `sword` (swords), `screen`/`desktop` (monitor), `console` (terminal),
  `chip` (cpu), `signal` (wifi), `reload`/`sync`/`refresh` (refresh-cw),
  `lightning` (zap), `picture`/`photo` (image), `payment`/`money`/`card`
  (credit-card), `stack` (layers), `puzzle`/`extensions` (blocks),
  `layout`/`grid` (grid-3x3), `house`/`home` (house), `url` (link),
  `duplicate` (copy), `time` (clock), `date` (calendar), `unlock`/`lockopen`
  (lock-open), `filter` (funnel), `sliders` (sliders-horizontal),
  `exit`/`shutdown` (power), `security`/`protect` (shield). Multi-word names are
  matched in any casing, with spaces, dashes or underscores: `Chevron Down`,
  `chevron_down`, `chevron-down`, `chevronDown` and `chevron` all hit the same
  icon, and a pasted `roblox.com/asset/?id=...` link is reduced to its id.
- **Tinting.** Generated icons are rasterized white images, so they take the nav
  colour through `ImageColor3` and fade through `ImageTransparency`. On clients
  without `EditableImage` they fall back to Frames/UIStrokes and use
  `BackgroundColor3`/`UIStroke.Color`. Custom images are `ImageLabel`s: they keep
  their own colours by default, and `Tint = true` (or the `VelesTint` attribute)
  makes them follow the theme instead. `_recolorIcon` skips custom art tagged
  `VelesTint = false`, while `_iconAlpha` still fades it.
- Custom images use `ScaleType = Fit`, so a non-square logo keeps its aspect;
  generated SVGs scale from the original 24×24 box to the requested size.


Omit `Column` to let the tab balance the two columns automatically. Sections are
stacked vertically in their column with a 16px gap. The page scrolls if the
content is taller than the page.

## Controls

Every control accepts `Name`, `Flag`, `Default`, `Callback`, and `Extras`.
Callbacks receive `(value, api)` except button callbacks, which receive `(api)`.

### Toggle

```lua
section:CreateToggle({ Name = "Silent Aim", Flag = "rage_silentaim", Default = true })
```

### Slider

```lua
section:CreateSlider({
    Name = "Field of View",
    Flag = "rage_fov",
    Min = 0, Max = 200,
    Default = 180,
    Decimals = 1,       -- 0 for integers; omit for auto
    Step = 1,           -- optional snap
    Suffix = "°",       -- appended to the value
    Format = function(v) return string.format("%.1f°", v) end, -- optional
})
```

Value boxes auto-size from the widest formatted range value with 12px of
padding, clamped to 40–96px so sliders keep a consistent track zone.

### Dropdown

```lua
section:CreateDropdown({
    Name = "History",
    Flag = "rage_history",
    Options = { "High", "Medium", "Low" },
    Default = "High",
})

section:CreateDropdown({
    Name = "Hitboxes",
    Flag = "rage_hitboxes",
    Multi = true,
    Options = { "Head", "Chest", "Stomach", "Arms", "Legs" },
    Default = { "Head", "Chest", "Stomach" },
})
```

`Options` may also be `{ { Text = "...", Value = ... }, ... }`.

### Button

```lua
section:CreateButton({
    Name = "Reset",
    Text = "Apply",
    Width = 120,
    Accent = true,
    Callback = function(api) end,
    Extras = { ... },
})
```

### Textbox

```lua
section:CreateTextbox({ Name = "Name", Flag = "name", Default = "", Placeholder = "type here" })
```

### Keybind

```lua
section:CreateKeybind({ Name = "Hold key", Flag = "hold_key", Default = Enum.KeyCode.E })
```

Click, then press a key. Escape clears it.

### Color picker

```lua
section:CreateColorPicker({ Name = "Color", Flag = "esp_color", Default = Color3.fromRGB(124, 132, 190) })
```

The row is a swatch filled edge to edge with the current colour and a single 1px
hairline — no dark inset frame around it. Clicking opens a 224×240 panel with an
SV square, a hue strip, an alpha (transparency) strip, a live preview and an
editable value field.

- **SV corners.** The white and black gradient layers are full rectangles clipped
  by the SV frame. Rounding them independently put a second radius over the
  parent's and left ragged corners where the base hue peeked through; the parent
  now owns the single radius and clips both.
- **Alpha.** A checkerboard sits under a colour→transparent gradient; dragging the
  knob sets `0..1` alpha. The same checkerboard shows through the swatch and the
  preview chip so a translucent colour reads as transparent. The colour API is
  unchanged (`Value`/`Get`/`Set` stay a `Color3`); alpha is separate:
  `Alpha`, `GetAlpha()`, `SetAlpha(a, silent)`, and `config.Alpha` seeds it.
- **Value field.** The hex is a real `TextBox`: type `#506FC9` (hash optional) and
  press Enter or click away to apply. Invalid text reverts to the current value.
- **HEX / RGB switch.** The small button beside the field toggles the format. In
  RGB mode the field shows `rgb(80, 111, 201)` and accepts both that form and a
  bare `80, 111, 201`.
- **Crosshair tracking.** The SV crosshair and hue/alpha knobs follow the cursor
  exactly because `_toDesignMouse` subtracts `GuiService:GetGuiInset()` (see
  *Drag coordinates*).
- **Closing.** The overlay closes on `MouseButton1Down`, not on click, so
  releasing a drag that ends outside the panel never dismisses the picker
  mid-gesture. `close()` clears `Window.ColorPopup` itself, so the swatch always
  reopens the panel on the first click.
- **Presses inside the panel.** The panel is `Active`, so a press on its body is
  consumed instead of falling through to the dismiss overlay. The overlay
  handler also ignores any point inside the panel rectangle
  (`Window:_insideGui`), so clicking the SV square, hue strip, field or mode
  button always selects instead of closing.
- **Tracking.** SV, hue and alpha drags sample `GetMouseLocation()` on
  `RenderStepped` — one fresh point per frame — and stop on release, window focus
  loss or panel close. Reading the cursor from `InputChanged` gave every event in
  a frame the same end-of-frame point, which made fast drags stutter.

### Label / navigation row

```lua
section:CreateLabel({ Text = "Status: idle", TextSize = 15, Color = Color3.fromRGB(139, 141, 155) })
section:CreateNav({ Name = "Pitch", Tab = nil, Callback = function() end })
```

### Popup row

A popup row is a whole-row settings entry: clicking anywhere on it opens an
option panel instead of toggling something. Pitch/Yaw-style groups use this.

```lua
antiaim:CreatePopup({
    Name = "Pitch",
    Flag = "aa_pitch",            -- prefix; options become aa_pitch_<option>
    Options = {
        { Type = "Dropdown", Name = "Mode", Options = { "Off", "Down", "Up" }, Default = "Down" },
        { Type = "Slider", Name = "Angle", Min = -89, Max = 89, Default = -89, Suffix = "°" },
        { Type = "Toggle", Name = "Randomize", Default = false },
    },
})
```

`CreatePopup` takes the same option types as `Extras` (`Toggle`, `Slider`,
`Dropdown`, `Button`) and returns the same API table. The handle is also stored
in `Window.Popups[name]`, so `Window.Popups.Pitch:Open()` reopens it in code.
Feature popups have no title or caption: the row name already identifies the
group, so the panel opens straight into its options with only the close button
in the top strip. The row chevron sits at the far right, nudges on hover, and
turns accent while the panel is open.

## Extras (three-dot option panel)

Set `Extras` on any toggle, slider, dropdown, button, textbox or keybind. The
three-dot button opens a popup with the feature's own options; it is not a reset
shortcut.

```lua
main:CreateToggle({
    Name = "Enabled",
    Flag = "rage_enabled",
    Default = false,
    Extras = {
        Options = {
            { Type = "Slider", Name = "Smoothness", Min = 0, Max = 100, Default = 35, Decimals = 0, Suffix = "%" },
            { Type = "Toggle", Name = "Auto wall", Default = false },
            { Type = "Dropdown", Name = "Priority", Options = { "Head", "Nearest", "Damage" }, Default = "Head" },
        },
    },
})
```

- Extras popups have no title or caption: the control name already identifies
  them, so the panel opens straight into the options.
- Supported extra types: `Toggle`, `Slider`, `Dropdown`, `Button`.
- Extras flags are derived as `<main_flag>_<slug of name>`, e.g.
  `rage_enabled_smoothness`. Set an explicit `Flag` on an extra to override it.
- Extras register in `Window.Controls` and persist in configs like any control.
- There is no reset row: the panel only edits the feature's own options.
- Legacy `Extras = { { Text = "Action", Callback = fn }, ... }` still opens a
  simple action menu.

The panel auto-flips above the button when it would overflow the window bottom,
and is clamped horizontally. Opening another popup, selecting a tab, scrolling
the page, or clicking anywhere outside closes it. The `...` trigger is invisible
until the row is hovered.

## Menu settings

Clicking the footer (`Veles`) opens **Menu Settings**:

- Acrylic effects on/off
- Animations on/off
- Menu scale (40–100%)
- Toggle key — click to cycle through a curated key list
- Center window
- Unload menu
- Version footer (`Veles UI v1.0.0`)

## Configs

```lua
Window:SaveConfig("legit")   -- writes Veles/configs/legit.json
Window:LoadConfig("legit")
Window:ListConfigs()
```

A config is a JSON map of `flag -> value`; loading applies each value through its
control's `Set`. Color3/Enum values fall back to the raw flag store because JSON
cannot represent them directly (serialize those yourself if you need them).

The config pill's menu lists saved configs (with the active one checked) and
always ends with an accent **Save current** row — even when the folder is empty.

## Design system

The menu reproduces the reference's layered glass: a near-black window, a rail
that shares the page's tint, and group boxes, fields and hover states built by
stacking small amounts of white on top rather than switching to grey fills.
Depth comes from those overlay steps plus a single 1px hairline — never from
gradients or shading. Every surface uses a neutral near-black with only a faint
cool cast; the rail and page differ by 5% transparency (13% vs 8%) and at most
1/255 colour, at the stated limit, so the two regions read as one material. The
only saturated surface colour is the blue state accent; red and green are
semantic only. `ui_visual_spec.md` records the measured target.

### Surfaces

| Token | Value | Use |
| --- | --- | --- |
| `Window` | `#0A0B0D` | window base |
| `WindowTop/Bottom` | `#0A0B0D` → `#07080A` | window glass gradient; acrylic 0.90 |
| `ContentTop/Bottom` | `#090A0C` → `#0A0B0D` | page behind the cards; acrylic 0.08 |
| `Sidebar` | `#090A0C` | rail, same tint as the page top; acrylic 0.13 |
| `Card` | `#0D0E10` | card token; group boxes are the page + 3.5% white |
| `PopupSurface` | `#080917` | floating-panel base: page tint + the backdrop's cool cast |
| `PopupTop/Bottom` | `#0D0E10` → `#0A0B0D` | legacy popup tokens, aligned with the card surface |
| `Tooltip` | `#090A0C` | tooltip panel |
| `Control` | `#0F1012` | fallback chip tone |
| `ControlHover` | `#1F2227` | hovered fields |
| `NavActive` | white @ 7% (`OVERLAY_SELECTED 0.93`) | selected rail row |
| `ToggleOff` | `#0D0E10` | off toggle track |
| `Track` | `#2B2F35` | empty slider track |
| `KnobOff` | `#8F9297` | off-toggle knob |
| `ToggleKnobOn` | `#F2F5F7` | lit knob |
| `ValueText` | `#E6EAEE` | slider numbers |

White overlays: cards 3.5% (`OVERLAY_CARD 0.965`), fields 4.5%
(`OVERLAY_INPUT 0.955`), field hover 6% (`OVERLAY_INPUT_HOVER 0.94`), row hover
4% (`OVERLAY_HOVER 0.96`), selected nav 7% (`OVERLAY_SELECTED 0.93`), dividers
5.5% (`OVERLAY_DIVIDER 0.945`). Borders are 1px white at 6%
(`BORDER_TRANSPARENCY = 0.94`); the window edge is 0.86. There are no coloured
borders. Card rows are divided by the same hairline at 5.5%, edge to edge.

### Text and colour

| Token | Hex |
| --- | --- |
| `Text` (labels) | `#E6EAEE` |
| `TextBright` (active rows, values) | `#F2F5F7` |
| `TextMuted` (inactive nav, secondary) | `#8B939C` |
| `TextDim` (placeholders, disabled) | `#646D78` |
| `SectionLabel` (uppercase section headers) | `#4F5762` |
| `GroupLabel` / `GroupLabelActive` | `#4F5762` |
| `Accent` (on/active only) | `#506FC9` |
| `AccentIcon` (active icons) | `#6084DE` |
| `AccentSoft` (secondary blue) | `#7FA0F0` |
| `Red` (destructive only) | `#E5576A` |
| `Green` (success only) | `#74B98C` |
| `Link` | `#5C86FF` |
| `Tooltip` | `#090A0C` |

The accent is deep blue (`#506FC9`) and is used only for things that are on or
active: toggle fill, slider fill, focus ring and menu checks. Icons use the
lifted `AccentIcon` (`#6084DE`) because a thin antialiased stroke reads about
15% dimmer than a solid accent fill; the hue is the same. Red and green are
reserved for destructive/success meaning and never tint a surface. Active and
inactive sidebar group headers share the same tertiary tone — the reference
brightens the active *row*, not the group caps. The lit toggle knob is off-white
(`#F2F5F7`), matching the reference's soft thumb.

### Geometry

Everything sits on a 4/8 grid. Three radii: window 16, section cards 14,
controls/popups 8.

- Window radius **16** (`RADIUS_WINDOW`), section cards **14**
  (`RADIUS_CARD`), controls and popup rows **8** (`RADIUS_CONTROL`)
- Row height **48**, control height **30**, toggle **40×24** with a **20**px
  knob inset **2**px, matching the reference's ~0.8 knob-to-track ratio
- Sidebar rows **40** tall at x **13**, width **189**, 6px apart; subtabs
  **32** tall, indented **22**px, **15**px labels with **15**px icons
- Card vertical padding **8**, page padding **16**, section gap **26**, column
  gap **16**, section header gap **10**
- Control zone and slider zone **168**, gap between value box and track **12**
- Slider value box **56**, slider track **100**, track bar **4**px, knob **15**px
- Row label inset **16**, control right pad **16**, row label size **16**
- Section header **12** high; 12px tracked GothamMedium caps
- Top bar **68** tall; config pill **200×36** at x12, search button **28×28**
- Icons are raster Lucide cells, so their stroke is the artwork's own 2/24 weight
  (1.5px at 18px, 1.25px at 15px, 1px at 12px) instead of a fixed bar
- Footer profile block **197×52** with a **34**px logo

Right-side controls share the same right edge (`AnchorPoint = 1`), row height and
width zones, so all dropdowns line up with each other and all sliders line up
with each other. Section headers are the only typographic exception: 12px
uppercase, letter-spaced and tertiary. Nav entries are 16px, subtab labels 15px,
dropdown values 16px, slider value chips 16px, buttons / keybinds / textboxes
16px. There are no per-row icons.

### Less on screen

- Labels only by default; `Tooltip`/`Description` supplies the explanation.
- One hairline between card rows; sections are separated by 26px of empty page.
- Cards are capped at 5–6 rows; larger groups are split or moved to a page.
- Extras (`...`) rest dim and brighten on hover.
- Slider values rest in `ValueText` (light grey) and brighten on row hover.
- Multi-dropdowns join the selected labels (`Damage, Hit Chance`) and let the
  clipped field truncate them, matching the reference summary.

## Tooltips and focus

Any row control accepts a tooltip:

```lua
section:CreateToggle({
    Name = "Silent Aim",
    Flag = "rage_silentaim",
    Default = true,
    Tooltip = "Hits the target without moving your view.",
})
```

`Description` is accepted as an alias. Tooltips wait 0.4s after hover, then
fade and slide 4px in over 0.14s; they are clamped inside the window and flip
above the anchor near the bottom edge. The panel is `#090A0C` with a 1px
hairline, 12px text and 8px rounding. Moving off the target dismisses it with a
0.1s fade.

For panels that want a hint on demand:

```lua
Window:_presentTooltip("Text", anchorObject) -- returns the tooltip frame
Window:_dismissTooltip()
```

Clicking a slider value box, focusing a textbox, listening on a keybind, or
opening a dropdown adds an accent focus ring by recolouring the control's shared
`UIStroke` (`Window:_focus(obj, true/false)`).

## Motion

One shared vocabulary lives at the top of the file as `ANIM` and every control
goes through `Window:_anim(object, properties, kind)`, which uses Quint ease-out
by default, Cubic for `Hover` (so feedback lands inside the gesture), Sine for
`Slide` (the gentlest curve, so slider travel reads as a smooth sweep), and
Quart for `Page` and `Nav` (crisp fast-then-settle moves that finish before the
eye starts waiting). No bounce, no elastic, no back. Ease-out only; nothing
idles.

**No control ever animates its size.** Growing a thumb on hover or shrinking a
knob on press is a resize, and any resize reads as a bounce even when the tween
itself is a clean ease-out. Feedback is colour, transparency and position only.
The two exceptions are the slider fill (its width *is* the value) and the shared
nav highlight (its box follows a uniform row).

| Kind | Time | Used for |
| --- | --- | --- |
| `Hover` | 0.12s | row wash, tints, icon/arrow colour, dots, menus, toggle knob |
| `Slide` | 0.24s | slider fill + thumb on programmatic sets (Sine out) |
| `Open` | 0.24s | window fade-in |
| `Close` | 0.20s | window fade-out |
| `Page` | 0.16s | page rise on tab/subtab switches (Quart out), 0.12s fade |
| `Nav` | 0.18s | nav highlight glide, sidebar row/heading reflow (Quart out) |
| `Stagger` | 0.035s | per-card delay on reopen |

- **Window** — a `CanvasGroup` named `Fade` holds the window. Show fades
  `1 → 0` over 0.24s and nothing else; 0.18s after Show the cards stagger in,
  each sliding up 6px (35ms apart). Hide fades out over 0.2s, then hides the
  root. There is deliberately no open/close zoom: scaling the whole panel
  resamples every label and is the largest resize in the UI. With no drop
  shadow on the window, the whole panel fades as one layer.
- **Tabs** — each page is a `CanvasGroup`, but only one page ever animates.
  The outgoing page is hidden in the same frame the swap happens, so there is no
  two-page cross-fade ghosting (two live `CanvasGroups` over the same area was
  the real cost, not tween length). The incoming page starts at
  `GroupTransparency 0.5`, 10px low, fades to 0 over 0.12s, and rises to rest
  over 0.16s on **Quart** ease-out. The move is written as a **scale** position,
  not an offset: `UDim2` offsets are integer pixels, so an offset tween stepped
  1px at a time and made every curve read as linear. Scale interpolates
  fractionally, so the fast-start/slow-settle curve is actually visible.
  Hidden pages get `_stopTweens` before being hidden, so a stale tween can't
  keep writing start values. The rail and scroll reset happen *before* the tween
  starts, so a sidebar update can never eat the first frame of the move.
- **Sidebar** — the shared `NavHighlight` glides and resizes over `Nav` (0.18s
  Quart), so the indicator lands with a snap rather than a lazy float. Switching
  groups also animates the rail itself: `_layoutSidebar(true)` glides headings
  and top-level rows to their new Y on the same `Nav` timing while the closing
  subtab block fades out over 0.07s and the opening one fades in over 0.12s.
  Subtab rows are wrapped in per-row `CanvasGroups` so the fade applies to the
  row, icon and text as one unit. `TargetPosition` records the pre-tween
  destination on every row, so the highlight and the scroll target never chase a
  row that is still moving.
  There is no accent spine and no label shift any more: the selected row is a
  white-7% glass pill (`NavActive` drawn at `OVERLAY_SELECTED`) and the label
  swaps from `TextMuted` to `TextBright` while the icon takes `AccentIcon` and
  the active subtab dot takes `Accent`. Icons never move or scale; only their
  colour tweens through `Window:_recolorIcon`. Subtabs reuse the same highlight
  (they are rows in the same scrolling rail), so opening a subtab slides the
  pill from the parent down into the nested row. Every subtab row (and its icon)
  is built when the subtab is created and simply hidden while its parent is
  closed; `_layoutSidebar(animate)` only repositions rows and toggles visibility
  when the open group changes. Expanding a tab therefore does no HTTP, no
  rasterization and no row rebuild — the first Visuals/Inventory open is
  instant instead of rebuilding the whole rail.
- **Popups** — menus, option panels and search are `CanvasGroups`. They fade
  in from `GroupTransparency 1 → 0` while sliding 4px into place; dropdown
  chevrons rotate 0 → 180°. Closing destroys the popup. Their surface is the
  card recipe: the flat `PopupSurface` (`#080917`) at `0.02` transparency with
  the same 3.5% white frost, hairline `0.95`, and no popup grain or matte
  dressing.
- **Tooltips** — 0.4s delay, then fade + 4px slide; dismiss 0.1s. Every focus
  loss, tab switch, hide and show also force-dismisses them.
- **Hover** — nothing scales and nothing flashes on click. Rows, nav entries and
  subtabs wash with white at 4% (`OVERLAY_HOVER 0.96`). A Control-coloured wash
  was mathematically present but invisible on the dark rail, so the base
  colour is pure white and only the transparency moves. Boxes (dropdowns,
  buttons, slider values) tint to `ControlHover` and back. There is deliberately
  no press state: brightening a container on mouse-down and fading it on release
  reads as a blink under the control, so the click is communicated by the control
  itself (the knob slides, the fill moves, the menu opens).
  `Window:_pressable(source, rest, hover, target)` is the single hover wiring for
  all of them. Row arrows nudge 2px right and brighten from `TextDim` to `Text`.
- **Toggles** — the whole row is the button, so clicking the label, the empty
  space or the switch all toggle it. The track is 40×24 and the knob a fixed
  20px that slides 2 → 18px while the track fades to accent over `Hover`; hover
  lifts an off knob toward `Text` (colour only). No press wash, no knob resize,
  and no bloom: the lit state is the accent track plus the `#F2F5F7` knob.
- **Sliders** — the thumb is a fixed 15px at all times; the value label
  brightens from `ValueText` to `Text`. While dragging the thumb and fill are
  positioned directly (no tween) and re-sampled on `RenderStepped`, one fresh
  cursor point per frame, so the thumb follows the pointer without the uneven
  jumps that `InputChanged` produced; the loop stops on release, window focus
  loss or row destruction. **Dragging renders from the raw cursor fraction**, not
  the rounded value: `trackW` is not a multiple of the range, so an integer value
  maps to ~0.94px and rounding produced an irregular 1px/2px crawl. Fill width
  and thumb position use scale-based `UDim2`, which resolves sub-pixel, so travel
  is continuous and 1:1 with the pointer. Programmatic sets glide over `Slide`
  (0.24s, **Sine** ease-out — the gentlest curve, so the travel is evenly spaced
  instead of jumping 45% in the first frame), from the rounded value. Starting a
  drag cancels any in-flight Slide tween on the fill and thumb (`_stopTweens`)
  before writing directly, so a programmatic set followed immediately by a drag
  never jitters.
- **Dots** — the three-dot button rests at 38% opacity and brightens to full
  over `Hover` on row hover. `Window:_hideAllDots()` runs on
  `WindowFocusReleased`, Show, Hide and SelectTab so they can never stick
  bright.
- **Toasts** — the `Notifications` layer is anchored to the content area's
  bottom-right (`SIDEBAR_W + PAGE_W - 16 - 280`, full height) and stacks toasts
  upward with a `UIListLayout` (`VerticalAlignment.Bottom`), so new toasts
  never reflow the page. Each toast is a `Popup` surface with a hairline, two soft
  shadow layers, a 3px status rail (accent / green / red), a 16px title and a
  12px wrapped body, plus a quiet Lucide `x` that brightens on hover and
  dismisses on click. The shadow lives in the same layout slot but behind the
  card, so it can spill outside without painting over the fill. The layer
  sits at ZIndex 250 — above open menus (200), below tooltips (300). Fade in
  0.18s, fade out 0.16s; instant when animations are off. Toasts auto-dismiss
  after `Duration` (default 4s).

Nothing animates unless the user acts: no idle loops, and at most one large
move (window, page, or popup) plus one small one at a time.


## Acrylic

Acrylic is **opt-in and off by default**. `CreateWindow` only enables this
system when `Acrylic = true` (or `Window:SetAcrylic(true)` is called later).
When it is off, every registered surface renders opaque, the matte sheens are
hidden, and no plate or post-effect exists.

Roblox still has no usable per-panel blur: `UIBlur` exists as a class here
(only `Enabled` and `Transparency` survive reflection) but does not render in
this client, and `BlurEffect` is global, which is the wrong scope. The supplied
glass-plate technique therefore supplies the real, UI-local backdrop blur:

- **Plate + near DOF.** A camera-parented Glass plate sits on a plane just past
  `NearPlaneZ`, and a `DepthOfFieldEffect` (`VelesUIBlur`) under `Lighting`
  (post effects must live there) focuses just past the plate with
  `NearIntensity = 1`, `FarIntensity = 0`, `InFocusRadius = 0` and
  `FocusDistance = 0.25 - camera.NearPlaneZ` (about 0.35). Only the plate's
  pixels are in the near-blur zone, so the menu blurs and the rest of the screen
  stays sharp. There is no `BlurEffect` and no dimming veil. By default the
  plate is a runtime `EditableMesh` rounded-rectangle fan
  (`AssetService:CreateEditableMesh` → `CreateMeshPartAsync`) whose boundary
  vertices are fitted to the window's rounded outline, 12px inside it. The
  near-DOF blur spills about 8px past the glass edge, so that fringe blurs the
  rim band, with the last few pixels under the hairline and window shade; nothing
  outside the border is blurred. A camera-facing 0.01-stud Glass `Part` with
  `BlockMesh` offset/scale is the fallback when `EditableMesh` is unavailable.
- **Material limit / glint.** The plate must be `Glass`; `SmoothPlastic`
  produces no refraction and therefore no blur. At near-full transparency Glass
  `Part.Color` does not tint the refracted image, so the plate cannot double as
  a blue filter or recolour its own edge. The plate cannot be made opaque: that hides the scene instead of
  blurring it. The engine exposes no intensity/reflection control for the glass
  blur itself.
- **Glint.** A camera-facing glass plane reflects the bright sky behind the
  player as a broad sheen in the window's middle. The Studio Material Manager
  recipe (`MaterialVariant` + white roughness map) cannot fix it. The variant
  path is closed before the map is even read: this client silently rejects
  `BaseMaterial = Glass` (the variant stays `Plastic`, and
  `MaterialService:GetMaterialVariant(Enum.Material.Glass, name)` returns nil),
  and a Plastic-based variant assigned to a Glass part is ignored. The only
  way to supply a roughness map is `SurfaceAppearance`, and any
  `SurfaceAppearance` on the plate replaces the Glass shader: roughness-only,
  ColorMap-only, ColorMap+roughness and even a fully transparent alpha-0
  ColorMap all made the plate sharp (inside-edge sharpness `7.12–19.77` vs
  Glass `0.92–1.14`), so a white map removes the glint by removing the blur.
  The other material levers are inert too: `Lighting.EnvironmentSpecularScale = 0`
  changes nothing (A/B diff 0.13/255), `Part.Color` is inert at near-full
  transparency, `Reflectance` ±0.5/±10 is inert (NaN renders the plate black),
  and Glass `Transparency = 1` stops the blur (`0.99` keeps it). Non-glass
  materials (`SmoothPlastic`, `Ice`, `ForceField`, `Water`) do not blur at all.
  Geometric vertex-normal roughness keeps the blur and lowers the mean sheen
  (`99.6,116.6,75.0 → 90.1,108.6,63.5`) but visibly swirls/frosts the backdrop.
  A black-tinted plate at `0.92` preserves the blur and matches the no-glass
  mean, but the UI-visible diff only improves `6.1 → 5.5` and the acrylic loses
  brightness; a white tint at the same transparency is inert. DOF
  `FocusDistance` deltas (`+0.2`, `+0.4`) leave the menu visually identical
  (max `1/255` difference) because the blur is already at `NearIntensity = 1`,
  so focus is not a sheen lever. The working lever is the plate's angle: the plane is pitched
  `BLUR_TILT = 20°` so its reflection points at the darker ground behind the
  player instead of the sunlit horizon. A frozen-camera A/B with the plate off
  measured the sheen dropping from `p99 = 10` to `p99 = 3` (raw, window middle)
  with the acrylic visually unchanged. The plate distance
  (`0.05 - NearPlaneZ`) and `FocusDistance` (`0.25 - NearPlaneZ`) leave every
  corner of the pitched plane inside the near-blur range.
- **Exact tilted silhouette.** Pitching the plate makes its screen-space
  preimage a trapezoid, so a tilted rectangular mesh cannot cover the window
  without spilling: fitting the old bounding `BlockMesh` to the window rectangle
  left a blurred triangle past the right edge (measured corners `TL 292,182`,
  `TR 1628,182`, `BL 486,899`, `BR 1435,899` against the real inset
  `485.5,181.5–1434.5,898.5`). The fix is the runtime fan: every frame the
  `MeshPart.CFrame` follows the pitched plane, and when the window rect/scale,
  FOV, viewport or distance changes the boundary vertices are set to where the
  window-edge rays cross that plane. The boundary is the window's rounded
  rectangle inset 12px (`PLATE_CORNER_SEGMENTS = 8` per corner, radius
  `RADIUS_WINDOW * scale - BLUR_INSET`), so the projected edge lands on the
  inset outline within `0.2px`. The ~8px near-DOF fringe blurs the rim band; the
  last few pixels sit under the hairline and window shade, and nothing crosses
  the border. The corners do not show wedges, and the glass still refracts/
  blurs. Vertex edits are keyed; only the `CFrame` updates per frame.
- **Edge inset.** `BLUR_INSET = 12` balances the two failure modes: at 1px the
  ~8px near-DOF fringe crossed the border and blurred the game outside the menu,
  while at 24px the glass stopped too far inside and left a sharp, unblurred
  rim band — visible through the translucent sidebar and page as clear game
  imagery. At 12px the glass edge stays hidden under the fills and the fringe
  still blurs the rim right up to the border with no spill outside. Alignment
  adds `GuiService:GetGuiInset()` because `AbsolutePosition` excludes the top
  bar while `ViewportPointToRay` works in screen space.
- **Quality.** Near DOF only renders at higher quality tiers. Acrylic raises a
  lower setting to `Level10` (the tested minimum where the plate blurs) and
  never lowers a client already above it; `SetAcrylic(false)` and `Destroy()`
  restore the saved value.
- **Lifecycle.** Hiding sets `Root.Visible = false`, `DOF.Enabled = false` and
  the plate transparency to 1; showing restores both. Turning acrylic off or
  destroying the window disconnects the render loop, destroys the `DOF`, the
  `MeshPart`/`Part` and the `EditableMesh` source object; constructing a new
  window also sweeps stale `VelesUIBlur`/`VelesUIPlate` copies left by older
  windows.

The rest is layered translucent fill plus grain:

- **Translucent density.** The window base is `0.90`; inside it the rail is
  `0.13` and the page `0.08`, so the blurred backdrop reads through as near-black
  glass without its detail fighting the labels. Rail and page share the
  `#090A0C` tint and sit 5 transparency points apart — at the 5%
  colour/transparency limit — so the tab area and content area read as one
  material while the rail stays visibly more open. The window base moved
  `0.92 → 0.90` so ~25% more of the plate blur reaches every sheet without
  changing the hue — the engine's blur strength itself is fixed (NearIntensity
  clamps at 1 and neither extra plates nor a second DOF stack). Cards and fields
  are not separate translucent fills: they are white overlays (3.5–6%) stacked
  on the page, which keeps their tint stable over any backdrop. Toasts keep
  their own slightly translucent fill. Densities were chosen by comparison:
  `0.18/0.10` showed slightly more blur but let a faint cloud/sun smear back into
  the rail; `0.14/0.08` kept the blur but made the rail visibly more open than
  the page. The current `0.13/0.08` pair is the requested 2-point increase over
  `0.11/0.08` and stays exactly at the limit.
- **Frost grain.** A 128×128 tileable noise image is embedded as base64
  (`VelesFrost_2CF7CF340C24.png`, written once per session and resolved with
  `getcustomasset`). It is drawn as an `ImageLabel` with `ScaleType = Tile`
  (`TileSize` 220–300): 3% over the window base, 1.5% over the rail and page.
  It gives the fills the etched texture of frosted glass and hides banding.
  Popups no longer carry grain: they use the page tint under the card frost so
  the two read as the same material. Tooltip and toast grain fade in/out with the existing tweens;
  if the executor cannot resolve files the grain is skipped and the glass fills
  remain.
- **No dimming veil.** Nothing is painted outside the window. The DOF lives in
  `Lighting` only because post effects must; its near focus restricts it to the
  plate, so the game keeps its real brightness and sharpness outside the menu.
- **No decorative shading.** The diagonal glare, content glow, top shade,
  sidebar seam and topbar rule are removed. `matteFinish` keeps only a ~2–2.5%
  top catch-light and an inner bottom shade on the window/page/cards, which is
  effectively invisible and hidden while acrylic is off.
- **Window drop shadow.** Six stacked black rounded frames under `Root` (behind
  the sheet) expand from 4px to 40px and are nudged a few px down, with a few
  percent of black each. They overlap into a smooth falloff — about 27% black at
  the edge fading to 0 over ~40px — without the stepped outline a single pair of
  layers leaves on bright floors. They fade in/out with the window in
  `Show`/`Hide`, and are set instantly when animations are off. This is a local
  lift under the menu, not a full-screen dimming veil. Cards and controls stay
  flat; popups and toasts keep their own small shadows.
- **Acrylic toggle.** `SetAcrylic(false)` returns every registered window surface
  to opaque, hides the matte sheens, and removes the plate/DOF; `SetAcrylic(true)`
  applies the densities above live and rebuilds the blur. Gradients stay
  enabled (turning one off would expose the white frost layer). Popups keep the
  fixed card density in both states, matching the cards. The window default is
  `self.Acrylic = options.Acrylic == true`. Tooltips and toasts are always
  slightly translucent glass, independent of the toggle.

## Implementation notes

- `ScreenGui` lives in `gethui()` when available, otherwise `CoreGui`, with
  `IgnoreGuiInset = true`; one `UIScale` fits the design canvas to the viewport.
- `UIGradient` tints every descendant, so gradients only live on childless
  `Frost` layers; containers with controls never carry one.
- The window's `Fade` and each tab's `page` are `CanvasGroups`. `Frame` has no
  `GroupTransparency`, and fading was requested for the window and tab
  switches, so `CanvasGroup` is the right tool here. Pages are sized to
  `CanvasHeight` so content is not clipped while the group is active.
- The popup layer (ZIndex 200) and tooltip layer (ZIndex 300) are children of
  the window frame, so popups/tooltips fade with the window and never outlive
  it. `_closeMenu`/`_closeOptionPanel` destroy their frames and unregister
  their surfaces.
- Flat pass: sliders use a 4px track with a plain off-white 15px knob; value
  boxes and dropdowns are flat white-overlay fills with the shared hairline.
  There is no glow anywhere — the lit toggle is just the accent track and its
  off-white knob.
- **Icons.** Every glyph is the real Lucide artwork, not a reconstruction. The
  repo stores each icon as its original 24×24 SVG (round caps/joins, 2/24
  stroke). On first use the library downloads `icons/<name>.svg`, parses the
  supported primitives (`line`, `circle`, `ellipse`, `rect`, `polyline`,
  `polygon`, `path` including arcs and Béziers) and flattens them under a
  Ramer–Douglas–Peucker pass. The geometry is then drawn into an
  `EditableImage` as a white glyph (parallel 1px anti-aliased lines plus round
  caps/joins) and exposed through `Content.fromObject` as an `ImageLabel`
  `ImageContent`, tinted per instance with `ImageColor3`. The raster is built at
  **2× the display size** rather than one fixed 96px texture: `ImageLabel`
  minification samples a 2×2 footprint, so a 96px glyph shown at 15–20px skipped
  most of its texels and read as pixelated. At 2× the footprint maps one-to-one
  and the anti-aliased stroke edges survive the downscale. That keeps each icon
  a real, engine-filtered image: it no longer shimmers when the window moves or
  the surrounding `CanvasGroup` is resampled. Rasters are cached in memory per
  icon and raster size, so all uses of the same size share one image; nothing
  is written to disk, no sprite sheet or cell index is involved, and new icons
  ship by adding an SVG to the repo. Subtab rows exist from setup (hidden until
  their parent opens), so their SVGs are fetched and rasterized during injection
  rather than during the first click. If `EditableImage`/`ImageContent` is
  unavailable, the library falls back to the same geometry drawn as Frames and
  UIStrokes.
  `Icons` uses an `__index` metatable, so any catalog name is reachable directly
  (`Icons["arrow-right"]`) even when this library predates it.
  `Icons.build(parent, spec, color, size)` resolves a name (with aliases and
  space/underscore tolerance), a Roblox asset id/URL, a local image file, a
  table (`{ Image, Tint }` / `{ Key }`) or a builder function, and returns the
  same transparent holder the old builders did. Generated glyphs tint through
  `ImageColor3` and fade through `ImageTransparency`; custom artwork stays an
  `ImageLabel` with `ScaleType = Fit` and keeps its own colours unless
  `Tint = true`. `_recolorIcon` skips custom art tagged `VelesTint = false`;
  `_iconAlpha` still fades it. The sidebar calls
  `Icons.build(iconHolder, tab.Icon, ...)`, so any accepted `Icon` form works
  without touching the library. `blocks` (stacked modules) is used for the
  Extensions tab; `Icons.puzzle` remains as an alias. The small marks are the
  real `chevron-down`, `ellipsis`, `check` and `x` SVGs; because Lucide's
  chevron fills only half of its 24-unit box, it renders at 1.5× and is centred
  inside the original-size holder. A failed fetch draws the placeholder glyph
  and warns once per name.
- **Drag coordinates.** `UserInputService:GetMouseLocation()` is reported in
  screen space (y=0 is the top of the display, above Roblox's top bar), while
  `GuiObject.AbsolutePosition` is reported in inset-excluded viewport space. On
  this machine the GUI inset is 58px, so the two differ by exactly that amount
  (`GetMouseLocation().Y = 570` vs the legacy `Mouse.Y = 512`). `_toDesignMouse()`
  therefore subtracts `GuiService:GetGuiInset()` as well as
  `Root.AbsolutePosition`, then divides by scale. Without the inset every
  hit-test — slider thumbs, tooltip hit-tests and the colour-picker crosshair —
  lands 58px above the cursor. `Root.Position` sits 58px lower than
  `AbsolutePosition`, so drag/clamp math uses `_windowPosition()` (built from
  `Position` + `AnchorPoint` + `AbsoluteSize`) instead of copying
  `AbsolutePosition` back. `_setWindowPosition()` also rounds the final
  top-left to whole pixels, so the window's `CanvasGroup`s are not resampled
  at fractional offsets while dragging.

## Verification

Live-tested in the executor at 1920×1080 with the Rage demo. Values below were
sampled from captures and checked against `ui_visual_spec.md` and the reference
screenshots, not judged by eye alone.

- **Surfaces** — live token samples after the brightness pass: rail `0.13` at
  `9,10,12`, page `0.08` at `9,10,12 → 10,11,13`, window base `0.90` at
  `10,11,13 → 7,8,10`, cards `13,14,16`. Rail and page share the same tint and
  differ by 5 transparency points, at the 5% colour/transparency limit. The
  window glass is `#0A0B0D → #07080A`, the page `#090A0C → #0A0B0D` and the
  rail `#090A0C`.
- **Neutral only** — every translucent fill is a neutral near-black with a faint
  cool cast; the captures show no cyan, purple or strong blue cast. The only
  saturated colour is the `#506FC9` accent on on/active controls; red/green stay
  reserved for destructive/success meaning.
- **Popups** — settings, config menus, option panels, dropdown menus, search
  and the colour picker use the exact card recipe: the page tint
  (`#080917`, the content tone plus the acrylic backdrop's cool cast) under the
  usual 3.5% white frost, hairline `0.95`, no grain or matte. A floating panel
  and a group box both sample `16,17,31` / `17,17,31` on the live capture, so
  the popup melts into the card material instead of reading as a flat grey
  patch. The fill is flat rather than a gradient because near-black UIGradient
  keypoints colour-shift sharply in this client. The 98% base keeps labels
  behind them from ghosting through. Tooltips keep the quieter `#090A0C`
  panel.
- **UI-local blur** — with acrylic on, the game behind the window is blurred
  while the same scenery outside stays sharp; there is no whole-screen blur or
  dimming. The plate follows the window's rounded outline 12px inside it; its
  ~8px near-DOF fringe blurs the rim band, the last few pixels stay under the
  hairline and window shade, and no blur crosses the border. The glass edge
  stays hidden under the fills. The `GuiService:GetGuiInset()` offset is added
  before `ViewportPointToRay`, so the silhouette is projected onto the window
  correctly. The window base at `0.90` lets ~25% more blurred backdrop read
  through the rail/page than the previous `0.92`, with no tint change.
- **Window shadow** — six black rounded layers expand 4–40px under `Root` and
  overlap into a ~27% edge shade that fades to zero over ~40px; the floor
  capture shows a smooth halo with no stepped second outline. `Hide` drives all
  six back to transparency 1 (and `Root.Visible = false`); `Show` restores
  `0.920–0.975`. The animations-off path sets the same values instantly.
- **Glint suppression** — the plane is pitched 20° so its mirror reflection of
  the bright sky behind the player falls outside the window, and the plate
  follows the window's rounded outline 12px inside it; the 8px fringe blurs the
  rim instead of leaving a sharp border band, with no spill outside. Glass
  cannot tint or disable its own refraction, `SmoothPlastic` does not blur,
  neither material variants nor `EnvironmentSpecularScale` affect the glass
  sheen, and any `SurfaceAppearance` roughness map removes the glass blur
  itself.
- **Blur lifecycle** — hiding the window sets the DOF `Enabled = false` and the
  plate transparency to 1; showing restores both. `SetAcrylic(false)` removes
  `VelesUIBlur`/`VelesUIPlate`, `SetAcrylic(true)` rebuilds them, and
  `Destroy()` leaves neither behind. Quality is saved and restored:
  `Level21` stayed `Level21` on/off, and only a client below `Level10` is raised
  while acrylic is on.
- **Top bar** — config pill `200×36` at `(12,16)`; the measured pill-to-window
  ratio (`0.196 × 0.046`) matches the reference (`0.196 × 0.046`). Icons,
  separators, labels and chevrons are centred on the 36px height, and the
  search icon shares the same axis.
- **Caps labels** — active and inactive group headers both sample `#4F5762`
  (`79,87,98`), matching the reference's uniform tertiary caps; section headers
  use the same token.
- **Colour picker** — opened through its own callback for the capture: the
  `224×240` panel renders a clean SV square, 4px hue/alpha strips, hex field and
  swatch with the same dark glass as the other popups.
- **Cards and rows** — first Rage card 368 wide at `(16,38)`, radius 14, six
  48px rows with 5.5% dividers; labels and values `#E6EAEE`, section caps
  `#4F5762`.
- **Controls** — toggle 40×24 with a 20px knob; slider bar 4px with a 15px knob
  and a 56px value chip; fields and dropdowns are white-4.5% overlays with the
  1px hairline and 8px radius.
- **Structure** — acrylic off by default: every registered surface renders
  opaque, the matte sheens are hidden, and no plate or post-effect exists. With
  acrylic on there is exactly one `VelesUIBlur` under `Lighting` and one
  `VelesUIPlate` under the camera. The sidebar rows are 40px, subtabs 32px, the
  topbar 68px, and the two 368px columns plus a 16px gap fill the 784px page.
- **Subtabs** — Visuals/Inventory each expose two subtabs with Lucide icons;
  selecting a parent opens its first subtab, the parent row stays lit, the pill
  lands on the nested row, and `GetTab("Visuals/Player")` /
  `SelectTab("Visuals/World")` both resolve.
- **Tab/subtab switching** — the first Visuals open takes under 1ms and reuses
  the same nav-row instances (subtab icons are fetched during injection); twelve
  rapid switches measured 0.6–1.2ms each with exactly one page visible at the
  end and a worst frame of 9.4ms (no frame over 25ms). The page rise samples as
  fractional absolute positions — `177.50 → 175.44 → 174.44 → 173.04 → 172.01 →
  171.24 → 170.47 → 169.76 → 169.24 → 168.81 … 167.50` — covering 6.3px in the
  first 35ms and under 0.3px per frame over the last stretch, so the easing is a
  real Quart curve rather than integer-pixel stepping. The rail reflow is real
  motion too: the Misc row travels `260 → 273 → 279 → 288 → 294 → 299 → 304 →
  309 → 313 → 316 → 319 → 321 → 323 → 324 → 325 → 326 → 327 → 328` over ~132ms,
  and the closing subtab block fades `0 → 0.41 → 0.81 → 0.97 → 1.00` in ~70ms
  before hiding.
- **Tooltips** — the demo's Silent Aim, Field of View and Delay Shot rows carry
  `Tooltip` strings; hover delay is 0.4s, the panel is `#090A0C` with a
  hairline, and it dismisses on leave, focus loss, tab switch or hide.
- **Row extras** — the three-dot button rests dim, brightens on row hover, and
  returns to rest on leave or focus loss.
- **Multi-dropdown** — zero selections show the placeholder; one or more join
  the labels with commas and clip to the field (`Damage, Hit Chan…`).
- **Focus ring** — slider value edit, textbox focus, keybind listening and an
  open dropdown turn the shared 1px stroke deep blue (`#506FC9`) and restore
  the white hairline on blur/close.
- **Pointer hit-test** — with the cursor warped onto the Silent Aim row,
  `_pointerOver(row)` reports `true` and the tooltip presents; moving 260px away
  flips it to `false` and the tooltip fades with `_tipOwner` cleared.
- **Colour-picker mapping** — a screen point at the SV square's centre maps back
  exactly onto the square's centre (`MAP_OFFSET 100 70` = half of the 200×140
  square), confirming the 58px `GetGuiInset()` correction.
- **Colour-picker field** — `rgb(80, 111, 201)` fits inside the 120px field, so
  RGB mode never clips; typed hex and RGB values apply, and the mode button
  flips between `HEX`/`RGB`.
- **Colour-picker close** — firing the overlay's `MouseButton1Click` leaves the
  panel open; `MouseButton1Down` closes it and clears `Window.ColorPopup`; the
  next swatch click reopens on the first try.
- **Colour-picker press routing** — a press inside the panel keeps it open while
  a press outside closes it; SV and hue presses still apply colour.
- **Colour alpha** — `SetAlpha(0.35)` sets `GetAlpha() 0.35`; the swatch fill and
  preview go to `BackgroundTransparency 0.65`, and a drag to 50% reports `0.502`
  with the checkerboard visible through the chip.
- **Slider drag cadence** — with the window shifted mid-drag, the value
  re-samples every frame and the fill width matches the cursor fraction exactly;
  programmatic sets glide on `Slide` and an immediate drag cancels the tween.
- **Icons** — every tab glyph is real Lucide artwork fetched as an SVG and
  rasterized to a 2×-display-size `EditableImage` at runtime, then rendered as a
  tinted `ImageLabel`; the active crosshair reads deep blue while muted rows
  stay `TextMuted`, and zoomed 12–18px captures show smooth curves and round
  caps. Rasters are cached in memory per name and size, so repeated draws
  perform no HTTP request and no redraw.
- **Unload** — `Window:Destroy()` clears the ScreenGui and `getgenv()`; the
  `VelesUIPlate` and `VelesUIBlur` are destroyed and the saved quality level
  is restored.
## Demo

`VelesDemo.luau` reproduces the reference Rage page and is the live-reload entry used
during development. It uses the full extras schema (Aimbot, Aim Through Walls,
Refine Shot, Delay Shot, Quick Peek, FOV, Hit Chance, Quick Stop, Anti-Aim) and
keeps `AutoSave` off so reloads start clean. Defaults mirror the reference:
Silent Aim / Automatic Fire / Aim Through Walls on, Refine Shot / Duck Peek /
Quick Peek / Double Tap off, and the multi-dropdown reads `Damage, Hit Chance`.

It also exercises the subtab rail: **Visuals** nests Player (`user`) and World
(`globe`), and **Inventory** nests Weapons (`target`) and Skins (`swords`). Each
subtab owns its own sections and controls, so the demo doubles as a check that
subtab pages reflow, scroll and switch exactly like top-level pages.

The **Elements** tab is a flat showcase of every control type — toggle,
dropdown, multi dropdown, slider (free + stepped), color picker and buttons
(default, accent, danger) — so each one can be exercised without hunting
through the themed pages. Buttons fire a toast so their callbacks are visible.

## Wiring into a game script

The library only draws UI. To use it in `Game/Arsenal/arsenal_esp.luau`:

1. Load `Veles.luau` beside the Arsenal script.
2. Replace the existing menu construction with `CreateWindow` / `CreateTab` /
   `CreateSection` calls that mirror the current feature groups.
3. Point each control's `Callback` at the existing feature setter; keep the
   ESP/aimbot logic untouched and never touch game remotes.
4. Use `Flag` names for persistence, and `Extras` for per-feature tuning
   (smoothing, FOV, prediction, ESP colors, etc.).
5. Reload the menu on rejoin: `getgenv()` is wiped, so re-run the bootstrap.
