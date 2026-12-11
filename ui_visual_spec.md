# UI Visual Spec: Dark Glass Menu (v2, from 11 screenshots)

A component-by-component breakdown of the menu's look, for rebuilding it as a Roblox UI library.

**Scale note:** unless stated, sizes are in "ref px", measured from screenshots where the whole window is ~800 x 610. That is close to a real Roblox menu size, so you can use these numbers 1:1 and scale from there. Colors are eyeballed hex values: tune by eye.

---

## 1. Style Summary

- Dark, cool, desaturated blue-black interface on a frosted-glass material.
- Depth comes from stacked translucent surfaces that differ only slightly in brightness, plus very faint hairlines. Almost no hard borders, almost no shadows.
- One accent color, **themeable** (default muted teal, also seen as blue). Everything "on" uses it.
- Medium-radius corners, medium-weight sans text, comfortable row height, soft contrast.
- Hierarchy is done with 3 grey levels, not bold weights.
- Every popup/menu uses the same glass material as the window, just more opaque.

---

## 2. Glass / Blur Material

- **Type:** backdrop blur (frosted glass). Gaussian-style, very smooth, strong (~25-35px equivalent). Whatever is behind turns into soft color blobs.
- **Tint:** dark blue-black overlay. Opacity differs by region:
  - Sidebar: lightest tint (~70-78% opaque). Slightly more of the backdrop bleeds through here.
  - Content area (behind the group boxes): ~88-92% opaque.
  - Popups / menus: ~93-96% opaque, so text on top stays crisp.
- **Desaturation:** color showing through is muted, so the menu always reads neutral dark.
- **Edge:** 1px inner stroke, white ~6-8%, slightly brighter at the top edge. Plus a very large, very soft dark shadow around window and popups (blur 40-60, black ~40%).
- Optional: faint grain over the glass to hide banding.

Layer stack (back to front):
1. Blurred backdrop
2. Dark tint (per-region opacity above)
3. Very subtle vertical gradient (top `#10161C` to bottom `#0A0E12`)
4. 1px white 6-8% stroke
5. Content

---

## 3. Layout

Window ~798 x 610.

```
+----------------------------------------------------------------+
| SIDEBAR (~170w) |  TOP BAR (h ~55)                              |
|  logo+title     |  [save | Unnamed v] [Global v]        search  |
|  AIMBOT         |---------------------------------------------- |
|   Rage          |  VIEW (caps)            |  HUD (caps)          |
|   Legit         |  +-----------------+    |  +----------------+  |
|  COMMON         |  | rows            |    |  | rows           |  |
|   Visuals       |  +-----------------+    |  +----------------+  |
|    Players      |  SECTION (caps)         |  SECTION (caps)      |
|    World        |  +-----------------+    |  +----------------+  |
|   Inventory     |                                                |
|   Misc          |                                                |
|  [user footer]  |                                                |
+----------------------------------------------------------------+
```

- Sidebar is a full-height column on the left, with its own darker/lighter-tint region and a faint vertical edge line on its right (white ~4%).
- Content is a **two-column grid** of "sections". Each section = caps label + rounded group box.
- Column width ~295, column gap ~14, content padding ~12-14 from the sidebar and window edge.
- Section gap (vertical) ~22 between the bottom of one group box and the next caps label.
- Pages with one wide section (Players) use the left column for settings and the right area for a preview/another card.
- A right-hand "card" (like ESP Items) is just a larger group box: darker fill, radius ~12, padding ~16, with sub-headers and chip grids inside.

---

## 4. Colors

### Surfaces
| Layer | Color | Opacity |
|---|---|---|
| Window base | `#0B1015` | ~88% |
| Sidebar | `#0A0E13` | ~75% |
| Group box | `#FFFFFF` overlay ~3-4% on top of base (reads as `#11171D`) | |
| Group box stroke | `#FFFFFF` 5% | |
| Row divider (inside group box) | `#FFFFFF` 4-5%, 1px, inset ~14 from sides | |
| Popup / menu | `#0C1217` | ~95% |
| Popup stroke | `#FFFFFF` 7% | |
| Input fill (dropdown, value box, top-bar fields) | `#FFFFFF` 4-5% | |
| Hover overlay | `#FFFFFF` 4-6% | |
| Selected overlay (sidebar pill) | `#FFFFFF` 6-7% | |

### Text
| Role | Color |
|---|---|
| Primary | `#E6EAEE` (never pure white) |
| Secondary | `#8B939C` |
| Tertiary (caps labels, sub-lines) | `#4F5762` |
| Disabled (row label + controls) | primary/secondary at ~35-40% opacity |
| Destructive (Reset / Delete) | `#E5576A` icon + text |
| Link ("Renew") | `#5C86FF` |

### Accent (themeable)
The accent is a user setting ("Style" in the profile menu). Everything below swaps together.

| Use | Teal theme (default) | Blue theme |
|---|---|---|
| Toggle ON track | `#5FB8A8` | `#4C7DFF` |
| Slider filled part | `#5FB8A8` | `#4C7DFF` |
| Selected top tab fill (12%) + text | `#8FE9F2` | `#7FA2FF` |
| Selected list item check | `#E6EAEE` (white check, not accent) | same |

Toggle ON knob: `#F2F5F7`. Toggle OFF track: `#13181D`, OFF knob `#8A9097`.
Value-tooltip bubble: dark fill `#0C1217`, accent-tinted text.
Color-picker UI itself is always neutral; only the picked color is colorful.

### Swatch palette seen
periwinkle `#8E9BFF`, aqua `#6FF2F0`, light grey `#C9CCD1`, mid grey `#9AA0A8`, pink `#FF4F9A`, purple `#6C6CFF`, lilac `#C8B8F0`, white `#FFFFFF`, red `#C40000`.

---

## 5. Radii

| Element | Radius |
|---|---|
| Window | 14 |
| Group box / card | 10-12 |
| Popup / menu | 12 |
| Sidebar active pill | 8 |
| Top bar fields (config / Global) | 8 |
| Dropdown | 6 |
| Value box (slider readout) | 6 |
| Chip | 6 |
| Swatch | 5 |
| Logo tile | 8 |
| Context-menu hover row | 6 |
| Color square (SV) | 10 |
| Toggle, slider, hue/alpha bars, tab pill, avatar | full pill / circle |

Never invent a new radius.

---

## 6. Typography

Family: clean geometric sans (Inter / Gilroy feel). Weights: Regular and Medium, Semibold only for titles.

| Use | Size | Weight | Color |
|---|---|---|---|
| App title | 15 | Semibold | primary |
| App subtitle | 8-9 | Regular | tertiary |
| Caps section label (MAIN, VIEW, AIMBOT) | 9.5-10 | Medium | tertiary, letter-spaced ~+6% |
| Sidebar item | 13 | Medium | secondary (active: primary) |
| Row label | 13 | Regular | primary |
| Dropdown / value text | 12.5 | Regular | secondary (value box: primary) |
| Popup title ("Removals", "View Options") | 13 | Medium | primary |
| Menu item | 12.5 | Regular | primary |
| Menu item right-side value | 12.5 | Regular | secondary |
| Footer name | 13 | Medium | primary |
| Footer sub-line | 10 | Regular | tertiary |
| Profile expiry line ("Till: ...") | 12.5 | Regular | primary |

Roblox: `Font.fromName("Inter")` if available, else `GothamMedium` / `GothamSemibold`. No letter-spacing in Roblox: for caps labels use a smaller size + dim color.

---

## 7. Components

### 7.1 Sidebar header
- Logo tile 32x32, radius 8, near-black `#0A0D11`, bold monogram (two-tone accent).
- Title + tiny subtitle stacked, ~10px right of the logo.
- Top padding ~18, left ~16.

### 7.2 Sidebar nav
- Group labels (caps, tertiary) ~22 above the first item.
- Item: height 31, pitch ~37, icon 15-16 (simple filled/line glyph) in same color as the label, label starts ~12 right of icon.
- **Active:** rounded pill (radius 8), ~150w, fill white ~7%, text primary. Pill margin from the sidebar edges ~10.
- **Sub-items** (Players, World under Visuals): indented ~14 more.
- Hover: fill white ~4%.
- Active sub-item uses the same pill.

### 7.3 Sidebar footer (user block)
- Pinned to bottom with a faint top divider.
- Avatar circle 32, name (primary) + sub-line (tertiary, e.g. "12 days left"), `>` chevron right.
- Hover: the whole block gets a rounded (radius 8) pill, white ~6%.
- Click opens the profile menu (7.14).

### 7.4 Top bar
- Left: a **field** (radius 8, fill white 4%) containing: save icon, a thin vertical separator (white 8%), config name + `v` chevron.
- Next to it, a second field "Global v" of the same style (~80w).
- Right: search icon (~16, secondary).
- Height ~55, items vertically centered, no bottom divider.

### 7.5 Section label + group box
- Caps label ~10px above the box, left aligned ~6 inside the box edge.
- Group box: radius 10-12, white 3-4% fill, 1px white 5% stroke.
- Rows stack with hairline dividers between them (inset ~14). **Dividers are very faint; don't skip them, they give the rows their rhythm.**

### 7.6 Row (standard)
- Height 39.
- Label left (13px, padding-left ~14).
- Controls right-aligned, padding-right ~14.
- Control order right to left: main control, then (optional) extras: `...` button, swatch.
- Row variants:
  1. Label + toggle
  2. Label + `...` + toggle
  3. Label + swatch + toggle
  4. Label + dropdown
  5. Label + `...` + dropdown
  6. Label + slider + value box
  7. Label + `...` + slider + value box
  8. Label + `>` chevron (opens a popup/sub-page)
  9. Label + value text + `>` (e.g. "Force >", "Horizontal >")
  10. Label + small "Select v" button (opens a multi-select list)

### 7.7 Toggle
- Track ~32 x 20, pill. Knob ~15 circle, inset ~2.5.
- ON: accent track, white-ish knob right. OFF: dark track `#13181D`, grey knob left.
- Disabled: whole control at ~35% opacity.
- Anim 0.18s Quad Out (knob slides + track color tween).

### 7.8 `...` (more) button
- Three horizontal dots, ~12 wide, secondary color, sits ~10 left of the toggle/slider.
- Opens the context menu (7.12). Hover: dots go primary.

### 7.9 Slider + value box
- Track: ~80-100 wide, **4px tall**, pill, track color white ~10%.
- Filled part: accent color.
- Knob: ~13px circle, white, no stroke, tiny shadow.
- Value box to the right: ~43w x 22h, radius 6, fill white 5%, centered text (primary), e.g. `180.0°`, `65%`, `200ms`, `Auto`.
- When dragging, a small **tooltip bubble** with the number appears above the knob (e.g. "93°"): rounded 6, dark fill, small text, ~6 above.
- Gap: track starts ~10 after the label's flexible space; slider and value box are ~12 apart.
- When value is at minimum, knob sits at the far left and the filled part is empty.

### 7.10 Dropdown
- ~130w x 25h (variable), radius 6, fill white 4-5%, no stroke.
- Value text left (secondary, ~10 padding, truncated with "..." if long, e.g. "Damage, Hit Chan"), `v` chevron right (~10 padding).
- Hover: fill white ~8%.
- The open list is a popup (7.13).
- "Select v" variant: same box, text "Select".

### 7.11 Chips (tag buttons)
- Height ~26, h-padding ~10, radius 6.
- Selected: 1px outline white ~18-20% + white 4% fill, primary text.
- Unselected: no outline, dim text.
- Flow layout, gaps ~7 x ~8, wraps inside the card.

### 7.12 Context menu (hotkey menu)
- Glass popup, radius 12, padding ~6.
- Items: height ~32, icon 14 on the left (secondary), label, optional `>` chevron on the right.
- Hover: rounded (radius 6) overlay white ~6%.
- Disabled item ("New Hotkey"): ~40% opacity.
- Destructive item (Reset, Delete): red `#E5576A` icon + text.
- **Submenu** opens beside the parent as a second popup, overlapping slightly, with its own rows: label left, control right (e.g. "Mode" + a small accent "Toggle" pill + keyboard icon; "Value" + toggle; "Visible" + toggle).
- Menus are separated by faint hairlines between groups (e.g. before Delete).

### 7.13 Multi-select / list popup
- Popup with a title row, then groups separated by hairlines.
- Items: height ~32. Selected items have a **check mark** on the left; unselected items have no check but their text stays aligned with the selected items' labels (indented to match).
- Unselected text: secondary. Selected text: primary.
- Groups: a first group of plain non-checkable items (indented text only), then groups of checkable items.
- Bottom area can hold extra controls (e.g. "Ragdolls  Force >", "Gravity" with slider, "Friction" with slider).
- Sliders inside popups: wider (~100), no value box, accent fill.

### 7.14 Sub-panel popup (e.g. "View Options")
- Popup with a bold-ish title.
- Inside: nested group boxes (radius 10, white 3% fill) with rows.
- A parent toggle ("Override FOV") with child row ("Value" slider) inside a recessed inner row (extra white 4% fill, radius 6).
- **Dependent/disabled rows** ("Scaling", "Value") are dimmed to ~35% until their parent toggle is on.
- Popup is anchored next to the row that opened it (right side), overlapping the window.

### 7.15 Profile menu (from the footer)
- Popup anchored above the footer, ~285w, radius 12.
- Header: avatar 50 (rounded), name (primary, 13), "Till: <date>" (primary), "Renew" link (blue).
- Hairline, then menu items: icon (secondary), label, value text (secondary) + `>`:
  Language, Menu Scale, ESP Scale, Windows Scale, Units, Style, Safe Mode, Synchronization, About, Chat.
- "Style" row shows a small gear icon + a **filled accent circle** (the theme color).
- "Synchronization" shows an accent toggle ON.
- Hovered row: rounded overlay white ~6%.
- Menu Scale opens a plain list submenu (7.16).

### 7.16 Simple list submenu
- Popup radius 12, items ~40 high, text only (Auto, 75%, 100%...).
- Current/hovered item is brighter (white), others secondary.
- No icons, no dividers.

### 7.17 Color picker popup
- ~290w, radius 12, popup material.
- Header: "v Default" / "v Static" mode label (small collapsible, secondary).
- SV square: ~243 x 243 at this scale (full popup width minus ~14 padding), radius 10. Horizontal gradient white to hue, vertical transparent to black. Cursor: 14px circle, white 2px ring, transparent center.
- Hue bar: 8px tall pill, rainbow gradient; knob = vertical rounded capsule (~10 x 18), white ring ~2px, tinted fill, overhangs the bar.
- Alpha bar: same, checkerboard base, gradient transparent to color; same capsule knob.
- Hex row: `v HEX` dropdown (secondary), small color preview square, `#RRGGBBAA` text, alpha % (e.g. "90%"), 4-dot grid icon far right.
- Extra option rows (each ~32 high, icon left, label, control right): Background (toggle), Shadow (toggle), Format (value `>`); other pages show Selection, Rotation, Offset, Size, Aspect Ratio, Spread Scale, Glow. Disabled ones at ~35% opacity.
- A tiny preview swatch (rounded square ~22) can appear under the hex row.

### 7.18 Top-right tab strip (Players page)
- "Enemies" selected pill: height ~28, radius full, accent-tinted fill ~12%, accent-tinted text + icon.
- 3 icon-only buttons (~28 hit area), icons 15, secondary, gap ~8.

### 7.19 Swatch (inline)
- ~16 x 16, radius 5, flat color, no stroke. Placed ~10 left of the toggle or dropdown.
- Click opens the color picker.

---

## 8. Strokes, Shadows, Glow

- Strokes: window 6-8% white, group boxes 5%, popups 7%, chips 18% (selected). Row dividers 4-5%.
- Shadows: one big soft shadow under window and popups only.
- Glow: none. Accent is flat.
- Gradients: subtle vertical gradient on window; real gradients only in the color picker and sliders' hue/alpha bars.

---

## 9. Spacing Cheat Sheet (ref px)

| Thing | Value |
|---|---|
| Window padding (content to edge) | ~12-14 |
| Column gap | 14 |
| Column width | ~295 |
| Row height | 39 |
| Row side padding | 14 |
| Caps label to group box | 10 |
| Group box to next caps label | 22 |
| Sidebar item height / pitch | 31 / 37 |
| Dropdown size | 130 x 25 |
| Value box size | 43 x 22 |
| Toggle size | 32 x 20 |
| Slider track | 4 tall |
| Slider knob | 13 |
| Menu item height | 32 |
| Popup padding | 6-14 |
| Chip height | 26 |

---

## 10. States and Motion

| Interaction | Behavior | Time |
|---|---|---|
| Row / item hover | white overlay 0 to 5% | 0.12s |
| Chip select | outline + fill fade | 0.15s |
| Toggle | knob slide + color tween | 0.18s Quad Out |
| Slider drag | fill follows instantly, tooltip fades in | 0.1s |
| Sidebar selection | pill slides/resizes to new item | 0.2s Quart Out |
| Dropdown / popup / menu open | fade + 6px slide + scale 0.97 to 1 | 0.16-0.18s |
| Submenu open | same, from the parent's edge | 0.16s |
| Dependent rows enable/disable | opacity 35% to 100% | 0.15s |
| Theme color change | all accent elements tween | 0.2s |
| Window open | fade + scale 0.96 to 1 | 0.25s |

Ease always, never linear.

---

## 11. Roblox Implementation Notes

### Blur
Roblox GUIs have no true backdrop blur:
1. **Translucent dark frames**: `BackgroundTransparency` ~0.1-0.25 per region (sidebar more transparent, content/popups less) + `UICorner`, `UIStroke`, `UIGradient`.
2. **Glass part + `DepthOfField`**: thin part kept in front of the camera behind the menu, `DepthOfField` with `FarIntensity` 1, tiny `FocusDistance`, `InFocusRadius` 0.
3. **`BlurEffect`** in Lighting (Size ~12-20) while the menu is open.
Best match: option 1 + (2 or 3).

### Building blocks
```lua
-- Window
Window.BackgroundColor3 = Color3.fromRGB(11, 16, 21)
Window.BackgroundTransparency = 0.12
UICorner.CornerRadius = UDim.new(0, 14)
UIStroke.Color = Color3.new(1,1,1); UIStroke.Transparency = 0.93
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIGradient.Color = ColorSequence.new(Color3.fromRGB(16,22,28), Color3.fromRGB(10,14,18))
UIGradient.Rotation = 90

-- Group box (child of window)
Box.BackgroundColor3 = Color3.new(1,1,1); Box.BackgroundTransparency = 0.965
UICorner 10; UIStroke white @ 0.95 transparency
-- Row divider: Frame 1px tall, white, BackgroundTransparency 0.955, inset 14 each side

-- Toggle
Track 32x20, UICorner (1,0), OFF = rgb(19,24,29), ON = accent
Knob 15x15, UICorner (1,0), pos X 2.5 / 14.5, tween 0.18 Quad Out
-- Slider
Track 4px tall, white @ 0.9 transparency; Fill accent; Knob 13px white circle
Value box 43x22, white @ 0.95 transparency, UICorner 6
```

### Theming
Store one `Accent` Color3 in the library state. Toggle ON, slider fill, selected tab, accent circle in the profile menu all read from it and tween when it changes.

### Popup system (build once, reuse)
One popup class: glass frame, radius 12, padding 6, fade/slide-in, click-outside to close, optional anchor side (right of row / above footer). Context menu, list popup, sub-panel, profile menu, submenu, and color picker are all that one class with different content.

### Color picker
- SV square: Frame with `UIGradient` white to hue (horizontal) + overlay Frame with `UIGradient` using transparency (vertical, transparent to opaque black).
- Hue bar: `UIGradient` with 7 keypoints (red, yellow, green, cyan, blue, magenta, red).
- Alpha bar: checker image behind a transparent-to-color `UIGradient`.
- Knobs: full-round `UICorner` + white `UIStroke`.

---

## 12. Token Sheet

```
radius.window=14  radius.card=11  radius.popup=12  radius.pill=8
radius.input=6    radius.chip=6   radius.swatch=5  radius.full=999

bg.window   = #0B1015 (op 88%)
bg.sidebar  = #0A0E13 (op 75%)
bg.group    = #FFFFFF @ 3.5%      stroke.group = #FFFFFF @ 5%
bg.popup    = #0C1217 (op 95%)    stroke.popup = #FFFFFF @ 7%
divider     = #FFFFFF @ 4.5%
overlay.hover = #FFFFFF @ 5%      overlay.selected = #FFFFFF @ 7%
overlay.input = #FFFFFF @ 4.5%

text.primary=#E6EAEE  text.secondary=#8B939C  text.tertiary=#4F5762
text.disabled = 38% of primary
danger=#E5576A  link=#5C86FF

accent.teal=#5FB8A8   accent.blue=#4C7DFF   accent.tab.teal=#8FE9F2
toggle.off=#13181D    knob.on=#F2F5F7       knob.off=#8A9097

size.row=39  size.toggle=32x20  size.slider.track=4  size.slider.knob=13
size.dropdown=130x25  size.valuebox=43x22  size.menuitem=32  size.chip=26
anim: fast=0.12  normal=0.18  slow=0.25   easing=Quad/Quart Out
```
