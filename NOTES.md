# Veles UI — implementation notes

Veles is a single-file Roblox menu library. It publishes
`getgenv().library`, builds one dark utility window, and exposes a small
lowercase API: `Library:window`, `Window:tab`, `page:column`,
`column:section`, and element methods on the section.

- `Veles.luau` — the library
- `VelesDemo.luau` — the demo window (Rage, Visuals, Inventory, Interface,
  Settings)
- `README.md` — loading and API reference

## Lifecycle

Loading `Veles.luau`:

1. Creates `getgenv().library` with `flags`, `config_flags`, `connections`,
   `notifications`, and a `milenium` working directory.
2. Registers Inter Medium/SemiBold from cached workspace files when present;
   otherwise uses the engine's Gotham faces.
3. Returns the library, which is also available as `getgenv().library`.

`Library:window({...})` creates two ScreenGuis in `CoreGui` (`items` is the
visible one), builds the shell, and returns a table with a metatable pointing
at the library. Create one window at a time: the ScreenGui references are
stored on the shared library table.

`Window:unload_menu()` destroys both ScreenGuis, disconnects every connection
tracked by `Library:connection`, clears `getgenv().library` when it still
points at this instance, and clears the module-local library.

## Window options

| Option | Default | Notes |
| --- | --- | --- |
| `name` | `nebula` | Header title before the suffix |
| `suffix` | `tech` | Header suffix |
| `gameInfo` | CS:GO string | Footer's left label |
| `size` | `800×600` | Centered from the viewport when created |
| `toggleKey` / `menuKey` | `Delete` | Menu toggle |
| `settingsIcon` | gear asset | Settings tab and section icon |
| `Settings` | `{}` | Extra/replacement settings entries |
| `OverrideSettings` | `false` | Name-based replacement for built-ins |

The window is draggable from its body (excluding interactive controls) and
resizable via `resizify`; drag positions are clamped to the viewport.

## Pages and controls

`Window:tab({ name, icon, tabs, order, auto_select })` adds a sidebar row and
returns one page per name in `tabs`. A page is a `sub_tab` object:

```lua
local main, extras = Window:tab({
    name = "Rage",
    icon = "rbxassetid://...",
    tabs = { "Main", "Extras" },
})
```

- `order` becomes the sidebar row's `LayoutOrder`; lower values sit higher.
- `auto_select` (default true) opens the tab only when no tab is already
  selected.
- `page:column({ size })` splits the page; columns flex to fill.
- `column:section({ name, icon, size, side, default })` creates a card.
- Section elements: `toggle`, `slider`, `dropdown`, `textbox`, `keybind`,
  `colorpicker`, `button`, `label`, `list`.
- `Window:seperator({ name })` adds a rail heading (the misspelling is part
  of the API).

Elements return their config table with methods such as `set`. Methods are
plain functions, so call them with a dot:
`element.set(value)`, not `element:set(value)`.

Double-clicking a slider's value opens a compact editor: the field hugs its
content (32–90px, growing as you type), the placeholder keeps the suffix
(`90°`) so the unit is never lost, and the row name is tinted with the accent
while focused. The caret blinks on its own while editing. Because a focused
TextBox inside the window's nested CanvasGroups/ScrollingFrame freezes its
caret, the live field is reparented to a plain top-level ScreenGui at the same
on-screen position for the duration of the edit and focused with a deferred
synthetic click (the `InputBegan` handler ignores clicks while
`editing_value` is set, and the `FocusLost` fired by moving the already
focused field is ignored while `opening_value` is set). Focus loss applies the
typed number, clamps it to `min`/`max`, restores the field to its row and
original geometry, restores the name color, and falls back to the current
value for invalid text. The editor ScreenGui is destroyed with the menu in
`Library:unload_menu()`.

Flags are written to `Library.flags[flag]` as the control changes. Missing
`flag`s are generated with `Library:next_flag()`.

### Key and mouse binds

`keys` maps `UserInputType.MouseButton1/2/3` to `MB1`/`MB2`/`MB3`, so the key
label, flags, configs (`convert_enum`), and programmatic `keybind.set(...)` all
accept mouse buttons as well as `KeyCode`s.

- **Listening** starts on `keybind_holder.MouseButton1Down`: it sets
  `cfg.listening = true` and `library.binding_key = true` immediately, shows
  `...`, then waits one frame (`task.wait()`) before connecting the capture
  `uis.InputBegan` listener. That delay keeps the initiating click out of the
  capture, which is what makes binding Mouse 1 possible.
- Clicking the chip again while listening binds Mouse 1 instead of restarting
  the listen: the holder handler returns early when `cfg.listening` is set, and
  the capture finishes synchronously (sets `cfg.listening = false`). Because
  the chip's own button event for that press can fire after the capture,
  capturing `MouseButton1` or `MouseButton2` also sets `swallow_trigger` (cleared
  with `task.defer`) so the same press cannot relaunch the listen or open the
  right-click mode menu.
- **Activation** ignores inputs while `cfg.listening` is true, and ignores mouse
  presses inside the visible menu window via `Library:mouse_over_menu()`
  (pointer from `uis:GetMouseLocation()` against `main.AbsolutePosition + (0,
  gui_offset)` and `main.AbsoluteSize`; false when the menu ScreenGui is
  disabled or gone). `game_event` still suppresses GUI-processed presses, so
  clicking controls never fires a mouse-bound keybind.
- **Hold** release no longer depends solely on the release's
  `gameProcessedEvent`: pressing sets `cfg.holding = true`, and `InputEnded`
  clears the hold when `not game_event or cfg.holding`. Mouse-up over a GUI can
  arrive flagged as game-processed, which previously would have left a
  Mouse 1 hold stuck active.
- **Menu Key** mouse binds: the toggle listener only applies the GUI/inside-
  window filtering to non-keyboard inputs (keyboard menu keys behave as before).
  For mouse inputs it ignores `game_event` presses and, while the menu is open,
  presses inside the window bounds. While the menu is hidden, an unprocessed
  mouse press in the world reopens it; while open, an unprocessed press outside
  the window closes it.

### Colorpicker rainbow mode

Every colorpicker popup has a compact 1:1 icon `TextButton` (`items.rainbow`,
18×18 local at x=136, y=126..144, `ZIndex = 40`) sitting just right of the
shortened hue slider (122px wide, ending at x=132, 4px gap) so it never overlaps
the gradient or picker. It contains a centered 14×14 `ImageLabel`
(`items.rainbow_icon`, `rbxassetid://103765621191575`, `ScaleType = Fit`). The
popup stays at its original 166×197 size. Inactive style is a dark
`rgb(33,33,35)` background with a near-white `rgb(245,245,245)` icon (hover
`rgb(42,42,45)` / white, matching the format button); active style turns the
background near-white (`rgb(238,238,242)`, white on hover) and inverts the icon
to black `rgb(16,16,18)`. `cfg.rainbow` (default `options.rainbow == true`) and
`cfg.set_rainbow(bool)` hold and toggle the state.

- Right-clicking `items.rainbow` (`MouseButton2Down`) toggles
  `items.rainbow_popup`, a `TextButton` (not a Frame — a `Frame` with
  `Active = true` did not sink clicks and let them hit the alpha/format/input
  controls underneath) parented to `colorpicker_components` at local (8, 125)
  with size 148×66, `ZIndex = 30`, `AutoButtonColor = false`, and empty text, so
  while open it covers the lower picker rows (hue, alpha, format, input) and
  blocks clicks from reaching them; the icon button's `ZIndex = 40` draws it
  above the panel's top-right corner. It reuses the picker card's two-layer
  frame: the `TextButton` is a 6px-rounded `rgb(25,25,29)` ring and
  `items.rainbow_popup_inline` is a 5px-rounded `rgb(22,22,24)` surface inset by
  1px. It contains compact Frequency and Speed sliders
  (`items.rainbow_frequency_*` and `items.rainbow_speed_*`, `ZIndex = 31`) with
  accent fills registered through `Library:apply_theme`. Labels use
  `fonts.small` at TextSize 10 in `rgb(245,245,245)`; values use
  `rgb(143,143,143)` and brighten to `rgb(210,210,210)` on row hover and
  `rgb(255,255,255)` while dragging. Frequency row label/value at y=8, slider hit
  rect at y=22, width 112 (value right pad 28 so it ends at x=120 before the
  icon button); Speed row label/value at y=38, slider hit rect at y=52, width
  132 (value right pad 8). Tracks are 4px `rgb(33,33,35)` that lift to
  `rgb(45,45,49)` on hover and `rgb(52,52,56)` while dragging; fills are the
  themed accent at 3px; knobs are `rgb(244,244,244)` at 10px local (14px on
  screen at the picker's 1.4 scale), growing to 11px on hover and 12px on drag.
  Releasing a drag restores hover styling if the pointer is still over that
  slider, otherwise the base style.
- `cfg.rainbow_frequency` (default `options.rainbow_frequency or
  options.rainbowFrequency or 60`, rounded and clamped to 1–120 Hz) controls how
  often the color is refreshed. `cfg.rainbow_speed` (default
  `options.rainbow_speed or options.rainbowSpeed or 0.15`, clamped to
  0.01–1 hue cycles per second) controls hue travel speed. Both sliders update
  the labels (`60 Hz`, `0.15`) and fills through `cfg.set_rainbow_frequency` /
  `cfg.set_rainbow_speed`.
- The per-colorpicker `RenderStepped` connection advances only `h`:
  `h = (h + dt * speed) % 1`. It accumulates `dt` and calls
  `cfg.set(nil, nil, true)` only when the accumulator reaches
  `1 / rainbow_frequency`, then keeps the remainder. Low frequencies therefore
  keep the same average hue speed but refresh the flag, callback, input text,
  and picker handles in visible steps (a laggy/stepped rainbow). The optional
  third argument makes `cfg.set` assign picker positions directly instead of
  creating three 0.05s tweens per refresh. `s`, `v`, and `a` are never changed
  by the loop, so saturation/value and transparency are preserved.
- `cfg.set_rainbow(true)` seeds the accumulator with `1 / frequency` so the
  first refresh happens promptly; disabling resets it to 0. Cycling is
  independent of popup visibility, so closing the popup or hiding the menu
  keeps it running. Dragging saturation or alpha leaves it on; an external
  `cfg.set(color, alpha)` re-seeds HSV/alpha and cycling continues from the
  new hue.
- Grabbing the hue bar calls `cfg.set_rainbow(false)` before applying the
  pointer hue, focusing the text input turns cycling off before live text would
  overwrite edits, and left-clicking the icon toggles it.
- A `Library:connection(uis.InputBegan)` listener closes the nested popup on a
  left or right press outside the nested panel and the icon (mouse presses on
  the icon are left to `MouseButton1Click`/`MouseButton2Down`).
  `cfg.set_visible` calls `set_rainbow_popup(false)` so closing or reopening
  the colorpicker always hides the nested popup.
- The RenderStepped and InputBegan connections are registered through
  `Library:connection`, so `unload_menu` disconnects them with the rest of the
  library connections; initial style and slider sync calls run on creation.

## Settings tab

The Settings tab is mandatory and is created by the library, not the demo.

- It is scheduled with `task.defer` so it is appended after the caller's tabs.
- It uses `order = 1000` to stay at the bottom of the sidebar.
- `auto_select = true` only matters when nothing else is selected; demo tabs
  are created before the deferred callback runs.
- Default section is **Menu**, with:
  - **Menu Accent** — `colorpicker`, flag `menu_accent`, initial color
    `themes.preset.accent`.
  - **Menu Key** — `keybind`, flag `menu_key`, initial key `Delete`,
    `mode = "Toggle"`.
  - **Unload UI** — `button`, flag `menu_unload`, appended after any custom
    entries because it is destructive.

`Window.settings` exposes the page, column, section, accent element, keybind
element, unload button, and a `components` map (`menu_accent`, `menu_key`,
`menu_unload`, plus any custom entry `id`/`flag`). `Library.current_window`
points at the last window created.

### Custom entries and matching

`Settings` accepts an array of element option tables. Each entry needs a
`type` matching a section method (case-insensitive). Every other field is
passed through, so `Settings` can create any element the library supports.

`Settings` may also be a function; it is called with the window table and must
return the array. A failing function is treated as an empty list.

Built-ins match on `id` or `flag`:

- `menu_accent`
- `menu_key`
- `menu_unload`

An entry with one of those ids replaces the built-in in its slot. Unmatched
entries are appended to the Menu section in order. With the entry-level
`override = true` or the window-level `OverrideSettings = true`, an entry
whose `name` matches `Menu Accent`, `Menu Key`, or `Unload UI` also replaces
the built-in. Replacement is positional: the custom entry is still created in
the accent, keybind, or unload slot, and the built-in fallback is created only
when the slot is empty.

`OverrideSettings` defaults to false, so name collisions alone never replace
a built-in unless the developer opts in.

### Menu key behavior

- The menu toggle listener is registered once per window. It ignores input
  while `Library.binding_key` is set and while a TextBox has focus.
- Clicking the Menu Key row sets `binding_key` and labels the row `...`.
- The next key is bound through the keybind's `set(key)`.
- `binding_key` is cleared with `task.defer`: the menu-toggle handler may run
  after the keybind's binding handler for the same input. Clearing inline let
  the capture key also toggle the menu.
- `cancel_binding` makes Escape cancel the listen and restore the previous
  label instead of clearing the key to `NONE`. Clearing the menu key would
  leave no way to reopen the menu.
- `Window.set_toggle_key(key)` refuses `nil`/`"NONE"` and mirrors the key into
  the Settings keybind using `keybind.set(key)`.
- The keybind callback feeds the bound key back into `set_toggle_key`, unless
  the call came from the sync path (`cfg._syncing_key`).

### Unload behavior

The built-in **Unload UI** button accepts an optional `callback`; its wrapper
runs that callback first and then calls `Library:unload_menu()`. That destroys
both ScreenGuis, disconnects tracked input connections, clears
`getgenv().library` when it still points at this instance, and clears the
module's library reference. The button sits after custom entries, so a
destructive action never separates the accent and key rows.

## Theme

`themes.preset.accent` is `Color3.fromRGB(155, 150, 219)`. Elements that use
the accent register themselves with `Library:apply_theme(instance, "accent",
property)`. `Library:update_theme("accent", color)` walks those instances,
replaces any property still holding the old preset color, then stores the new
preset. The Settings colorpicker calls this for every change, so the whole
window retints live. Elements created after the update pick up the new preset.

The demo's Interface tab no longer owns an accent picker; its colorpicker is a
plain control demo so there is a single source of truth for the menu accent.

## Visual and motion notes

- Window base is near-black (`14, 14, 16`); cards, fields, and rail rows stack
  white at low transparency instead of switching to grey.
- Sidebar is 196px wide; the page starts at `x = 196, y = 56`; footer is
  reserved at the bottom.
- Rail rows are 35px tall, page subtab buttons 39px, with 7px padding.
- The window uses `UICorner` radii of 7–9px and 1px hairlines.
- Tabs and subtabs swap at full opacity: the old page is hidden in the same
  frame, then the new page rises 6px into place over 0.14s. There is no
  GroupTransparency fade, because dimming a page over the near-black window
  read as a bright -> dark -> bright flash. Only the incoming motion is
  animated, so two live CanvasGroups never ghost the same text.
- Tab switches animate the active page rather than the whole `tab_holder`, so
  the rise stays inside the clipping area and never overlaps the subtab bar
  or footer.
- The window is a `CanvasGroup` so it can dissolve as one piece. It never
  scales during open or close, so text keeps its final size and sharpness the
  whole time. Opening lifts the window 24px into place while clearing a 50%
  veil and deepening the drop shadow (0.32s Quint Out motion, 0.22s fade).
  Closing sinks 14px as it dissolves to fully transparent (0.2s motion, 0.28s
  Quad Out fade), and the ScreenGui is disabled only after that fade completes,
  so the last visible frame is already invisible. A `UIStroke` on a CanvasGroup
  renders outside the group composite, so the window stroke's own
  `Transparency` is tweened on the same curve instead of relying on
  `GroupTransparency`. The drop shadow is a sibling of the window
  (CanvasGroups clip their children), synced to it every `RenderStepped`.
  Interrupting a close with an open continues from the current position and
  fade, so rapid toggles do not jump.
- Popups (dropdowns, keybind mode menu, colorpicker) close when another opens
  or when the user clicks outside; `Library:close_element` owns that state.
- Checkbox hover is color-only, so hover never moves rows below it.
- The colorpicker uses a tinted checkerboard for transparency.

## Configs

`Library:get_config()` returns a JSON string of the flag map.
`Library:load_config(json)` applies saved values through
`config_flags[flag]` when present. `Library:update_config_list()` refreshes
the config list element, and `Library:init_config(window)` builds the optional
Configs tab. The demo does not create a Configs tab.

## Known limitations

- One window per library instance. A second `Library:window` overwrites
  `Library.items`/`Library.other` and shares the same flags and theme.
- Settings creation is deferred. If the window is unloaded in the same frame,
  the callback bails out and no Settings page is built.
- Icons are caller-supplied Roblox image assets; the library does not resolve
  Lucide names itself.
- Font registration uses Inter files only when they already exist in the
  executor workspace, validating the TTF header first; otherwise the library
  falls back to Gotham. Startup never waits on a font download, because a
  blocked GitHub request would hang the whole Luau VM.
- The menu key is a single chord-less keybind, matching the rest of the
  library's keybind element.

## Verification (live, 1920×1080)

- Settings tab appears last with the gear icon, Menu Accent swatch, Menu Key
  showing `Delete`, an `Unload UI` button, and a custom `Streamer mode`
  toggle.
- Clicking `Unload UI` removes both ScreenGuis, disconnects input handling,
  and clears `getgenv().library`; the library can be injected again cleanly.
- Default `Delete` toggles the menu; after rebinding to `F6`, `Delete` no
  longer toggles and `F6` does.
- Click-to-bind shows `...`; pressing `Delete` restores `Delete`; pressing
  `Escape` cancels and leaves the previous key intact.
- The binding key no longer also toggles the menu after binding.
- Changing Menu Accent retints the logo underline, selected sidebar row,
  section icons, toggle fills, sliders, and footer accent.
- Clicking outside the colorpicker closes it.
- With the font cache deleted, the window still loads and uses Gotham instead
  of blocking on a GitHub request; restoring the cached Inter files returns
  the designed faces.
- `OverrideSettings = true` replaces the built-in accent slot with a custom
  entry while keeping the default keybind and appending extras.
- Both `Veles.luau` and `VelesDemo.luau` pass `luau-compile --only-parse`.
- Double-clicking a slider value opens the overlay editor focused; its caret
  alternates while the mouse is idle, focus loss applies and clamps the typed
  value (invalid text keeps the previous value) and restores the field to its
  row, and unloading while editing removes the editor ScreenGui cleanly.
- Binding the Aim key (Hold) to Mouse 1 by clicking the chip, then clicking the
  chip again, labels it `MB1` without relaunching the listen; pressing in the
  world sets `active=true`, and releasing clears it in the world or over the
  menu. Clicking non-interactive menu chrome or a toggle switch with Mouse 1
  bound leaves the bind inactive while the control still works.
- Binding the Panic key (Toggle) to Mouse 1 by clicking the chip and then a
  blank spot inside the window labels it `MB1`; world presses toggle active and
  release does not change it; clicks on menu chrome do not toggle it.
- Setting the Menu Key to Mouse 1 through the Settings chip labels it `MB1` and
  syncs `Window.toggle_key`/`menu_key`; clicks on sidebar chrome, sidebar rows,
  and toggle switches keep the menu open, while unprocessed world clicks outside
  the window close and reopen it. Restoring `Delete` syncs all three again.
- Right-clicking a key chip still opens the Hold/Toggle/Always mode menu.
- The compact 1:1 rainbow icon button renders at local x=136..154, y=126..144
  with a 14×14 centered icon (`rbxassetid://103765621191575`), 4px right of the
  shortened hue bar (local x=10..132, y=131..139); the popup stays 166×197 and
  the saturation square, alpha bar, format and input rows keep their original
  positions. Inactive style is `rgb(33,33,35)` with a `rgb(245,245,245)` icon
  (hover `rgb(42,42,45)` / white); left-clicking turns the button
  `rgb(238,238,242)` (white on hover) with a black `rgb(16,16,18)` icon and
  starts cycling, and clicking it again restores the inactive style and stops
  hue movement.
- With the Menu Accent picker set to HSV `(0.10, 0.55, 0.65)` and alpha `0.4`,
  rainbow at default 60 Hz / 0.15 speed advances hue smoothly with `s`, `v`, and
  `a` staying exact (`delta = 0`) and the window title accent retinting live. At
  Frequency 2 Hz the callback fires 3 times in 1.2s and sampled hues step
  `0.020 → 0.056 → 0.132 → 0.206` while `s`/`v`/`a` stay `0.420`/`0.580`/`0.330`.
  Callback rate is ~60/s at 60 Hz, hue rate is ~0.502/s at speed 0.50 and
  ~0.030/s at speed 0.03; setter clamping yields `120/120 Hz`, `1/1 Hz`,
  `1/1.00`, and `0.01/0.01`.
- Right-clicking the icon toggles the nested 148×66 `TextButton`
  `items.rainbow_popup` at local (8, 125) (x=8..156, y=125..191) with
  `ZIndex = 30` above the alpha/format/input/hue rows; the icon (`ZIndex = 40`)
  stays clickable at its top-right corner. Frequency slider drag moved 25 → 43 Hz
  and a click at 1/119 gave 2 Hz with the popup staying open. Clicks on the
  panel padding over alpha or the format button are swallowed (alpha stayed
  `0.4`, format stayed `HEX`), and clicking the Speed slider set 0.5 without
  touching format or alpha. Right-click closes and reopens the nested popup
  without changing rainbow state. Left-clicking the icon while the popup is open
  toggles rainbow while the nested popup stays open. Clicking saturation outside
  the nested popup closes it and passes the click through (`s ≈ 0.30`,
  `v ≈ 0.75`); right-clicking saturation closes it without changing color.
- Closing the colorpicker with its trigger hides the nested popup while hue
  cycling continues in the background; reopening keeps the nested popup hidden,
  handles aligned, frequency/speed intact, and cycling. Clicking outside the
  picker closes both the picker and nested popup. Clicking the hue bar turns
  rainbow off and accepts the pointer hue (`h ≈ 0.249`, movement stopped);
  focusing the color input turns rainbow off and freezes the text. Unloading the
  library while rainbow is active and the nested popup is open produces no
  errors, removes both ScreenGuis, and clears `getgenv().library`.
- Restyle verification (live picker at 1.4 scale): the nested popup renders as a
  6px-rounded `rgb(25,25,29)` ring with a 1px-inset `rgb(22,22,24)` surface at
  local (8,125) 148×66; labels measure `rgb(245,245,245)` / `rgb(143,143,143)`,
  track `rgb(33,33,35)` 5.6px on screen, accent fill 4.2px, knob 14px. Hovering
  Frequency gives track `rgb(45,45,49)`, knob 15.4px and value
  `rgb(210,210,210)`; holding/dragging gives track `rgb(52,52,56)`, knob
  16.8px, white value, 90 Hz at 75% and 31 Hz at 25%, clamping to 120 Hz and
  1 Hz past the ends. Releasing inside returns to hover; dragging Speed to the
  edge and releasing outside returns to the base style. Five clicks across the
  panel padding over format, hue, alpha, the Speed slider's left pad and the top
  edge were all swallowed (popup stayed open; format, input, color, focus,
  frequency and speed unchanged). Right-clicking saturation closed the nested
  popup without changing color; left-click toggling rainbow kept the nested
  popup open; 2 Hz / 0.25 speed produced five updates with hue deltas
  0.1251/0.1248/0.1252/0.1252 at 0.45–0.52s spacing while S/V/A stayed exact;
  hue click stopped at `h ≈ 0.249` with S/V/A preserved; alpha drag set 0.250
  and saturation click set `s ≈ 0.751`, `v ≈ 0.753` with other channels
  preserved; input focus restored input color `rgb(245,245,245)` and froze
  color; outside click closed the picker, restored input color `rgb(79,79,79)`,
  and reset the nested popup. Unload after tests removed both Veles ScreenGuis
  (24 → 22 CoreGui ScreenGuis) and cleared `getgenv().library`; a fresh reload
  restored lavender `155,150,219` / alpha 0 / 60 Hz / 0.15 with rainbow off.
