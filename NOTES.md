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
