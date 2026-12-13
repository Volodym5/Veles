# Veles UI

A self-contained Roblox menu library: a near-black utility window with a
muted lavender accent, a left sidebar of icon tabs, two-column pages, layered
subtabs, and a mandatory Settings tab for the menu accent and menu key.

## Files

- `Veles.luau` — the library; publishes `getgenv().library` and returns it
- `VelesDemo.luau` — the demo: Rage, Visuals, Inventory, Interface, and Settings
- `NOTES.md` — implementation notes and design decisions

## Loading

Inject the demo (loads the library first, then the demo window):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/VelesDemo.luau"))()
```

The library alone:

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()
```

`Veles.luau` publishes itself as `getgenv().library`, so either the returned
value or `getgenv().library` can be used.

## Minimal example

```lua
local Library = getgenv().library
if not Library then
    Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()
end

local Window = Library:window({
    name = "Veles",
    suffix = " UI",
    gameInfo = "Your game",
    size = UDim2.fromOffset(800, 600),
})

-- A tab owns one or more pages, named by `tabs`.
local main, extras = Window:tab({
    name = "Rage",
    icon = "rbxassetid://83752373575368",
    tabs = { "Main", "Extras" },
})

local column = main:column({})
local section = column:section({
    name = "Aimbot",
    icon = "rbxassetid://83752373575368",
})

section:toggle({
    name = "Enabled",
    flag = "aim_enabled",
    default = false,
    callback = function(value)
        print("enabled", value)
    end,
})

section:slider({
    name = "Field of View",
    flag = "aim_fov",
    min = 0,
    max = 200,
    default = 90,
    suffix = "°",
})

-- toggle_menu(true) shows the menu; the library toggles it with Delete.
Window.toggle_menu(true)
```

The menu is draggable by the window body, resizable from its edges, and is
centered when created. `Delete` opens and closes it by default; rebind it in
the Settings tab.

## Settings tab

Every window gets a **Settings** tab, added after the tabs you create and
selected last in the sidebar:

- **Menu Accent** — a colorpicker that recolors every accent-tinted control
- **Menu Key** — a keybind that changes the menu toggle; click it, press a key,
  and Escape cancels the listen. The default is `Delete`.
- **Unload UI** — a button that closes the menu and clears `getgenv().library`.
- Any extra rows supplied through `Settings`.

```lua
local Window = Library:window({
    name = "Veles",
    Settings = {
        {
            type = "toggle",
            name = "Streamer mode",
            flag = "settings_streamer",
            default = false,
        },
    },
})
```

`Settings` is an array of section-element options. Each entry's `type` names
the element (`toggle`, `slider`, `dropdown`, `textbox`, `keybind`,
`colorpicker`, `button`, `label`, `list`); every other field is passed to that
element. `Settings` may also be a function returning the array; it receives the
window table.

### OverrideSettings

Built-ins are matched by `id` (or `flag`): `menu_accent`, `menu_key`, and
`menu_unload`.

- `OverrideSettings = false` (default): custom entries with matching ids
  replace the built-ins; other entries are appended.
- `OverrideSettings = true`: an entry whose `name` matches `Menu Accent`,
  `Menu Key`, or `Unload UI` also replaces that built-in, so the whole
  Settings page can be rebuilt by the developer.
- An individual entry can set `override = true` to opt in while the global
  flag stays off.

```lua
local Window = Library:window({
    OverrideSettings = true,
    Settings = {
        { type = "label", name = "Menu Accent" }, -- replaces the colorpicker
        { type = "slider", name = "Menu scale", min = 40, max = 100, default = 100 },
    },
})
```

Replacing the built-in keybind, colorpicker, or unload button is intentional
developer territory: that control simply stops being managed by the Settings
page. Unmatched `name`s are extras, never replacements.

### Runtime handles

```lua
local Window = Library.current_window -- last window created
Window.settings.accent               -- Menu Accent colorpicker
Window.settings.keybind              -- Menu Key keybind
Window.settings.unload               -- Unload UI button
Window.settings.components           -- id/flag -> element
Window.set_toggle_key(Enum.KeyCode.F6)
Window.toggle_menu(false)            -- hide
Window:unload_menu()                 -- close and clear the library
```

## Tabs, columns, and subtabs

`Window:tab` returns one page per name in `tabs`:

```lua
local main, accuracy = Window:tab({
    name = "Rage",
    icon = "rbxassetid://121091323240554",
    tabs = { "Main", "Accuracy" },
    order = 10,          -- sidebar order; lower is higher
    auto_select = true,   -- open this tab when nothing is selected
})
```

A page has `column`, `section`, `sub_tab`, and the element methods below.
Columns split a page horizontally; sections are cards inside a column.

```lua
local left  = main:column({})
local right = main:column({})

left:section({ name = "Aimbot", icon = "..." })
right:section({ name = "Weapon", icon = "...", size = 0.8 })
```

`Window:seperator({ name = "Session" })` adds a rail heading between groups of
tabs. `Window:unload_menu()` destroys the menu and disconnects the library's
input connections.

## Elements

All elements accept `name` and most accept `flag` (auto-generated when
omitted), `callback`, and `seperator`. Elements are stored in
`Library.flags[flag]` (a boolean, number, string, table, or color record).

| Method | Key options |
| --- | --- |
| `section:toggle` | `default`, `type = "toggle" / "checkbox"`, `callback(value)` |
| `section:slider` | `min`, `max`, `default`, `interval`, `suffix`, `callback(value)` |
| `section:dropdown` | `items`, `default`, `multi`, `width`, `callback(value)` |
| `section:textbox` | `placeholder`, `default`, `visible`, `callback(text)` |
| `section:keybind` | `key`, `mode = "Toggle" / "Hold" / "Always"`, `default`, `callback(active)` |
| `section:colorpicker` | `color`, `alpha`, `callback(color, alpha)` |
| `section:button` | `callback()` |
| `section:label` | `info` |
| `section:list` | `options`, `callback(option)`; `refresh_options(options)` to rebuild |

Control objects expose type-specific plain functions. Call them with a dot,
not a colon:

```lua
Library.flags.aim_enabled                    -- current value
Window.settings.keybind.set(Enum.KeyCode.F6) -- rebind the menu key
```

## Themes and flags

The default accent is `Color3.fromRGB(155, 150, 219)`. Any change applied
through `Library:update_theme("accent", color)` retints every registered accent
surface and updates the preset:

```lua
Library:update_theme("accent", Color3.fromRGB(96, 132, 255))
```

The Settings colorpicker calls this automatically. All flags live in
`Library.flags`; config helpers (`Library:get_config`,
`Library:load_config`, `Library:update_config_list`) serialize them through
the executor's file APIs when available.

## Icons and fonts

Tab, section, and settings icons are Roblox image assets: pass an
`rbxassetid://...` URL (or any `Image` value) in `icon`. To use Inter, copy
`fonts/Inter_28pt-Medium.ttf` to the executor workspace as `Medium.ttf` and
`fonts/Inter_28pt-SemiBold.ttf` as `SemiBold.ttf`. When those files are absent
the library falls back to the engine's Gotham faces; it never performs a
blocking font download.
