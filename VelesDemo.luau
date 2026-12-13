--!nocheck
--[[
    Veles demo
    ----------
    Exercises the library's full element set: window, separator, tabs with
    multi-pages, columns, sections, toggles, sliders, dropdowns, textboxes,
    keybinds, color pickers, buttons, labels and lists.

    Run this alone, or load Veles.luau first (it publishes
    getgenv().library). The demo fetches the library when it is missing:

        loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/VelesDemo.luau"))()
]]

local Library = getgenv().library
if not Library then
    local ok, result = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()
    end)
    Library = ok and result or nil
end
if not Library then
    error("Veles is not loaded. Run Veles.luau first, then this demo.")
end

local Window = Library:window({
    name = "Veles",
    suffix = " UI",
    gameInfo = "Veles UI demo",
    size = UDim2.fromOffset(800, 600),

    -- The library owns the Settings tab and the menu key. Delete is the
    -- default. Settings entries are optional; with OverrideSettings = true a
    -- row whose name or flag matches a built-in can replace that component.
    -- OverrideSettings = true,
    Settings = {
        {
            type = "toggle",
            name = "Streamer mode",
            flag = "settings_streamer",
            default = false,
        },
    },
})

local function notify(name, info)
    Library.notifications:create_notification({
        name = name,
        info = info,
        lifetime = 2.5,
    })
end

-- The current library build never copies cfg.name onto the dropdown's label,
-- so every dropdown reads "Dropdown". Set it from the returned element table.
local function dropdown(section, options)
    local element = section:dropdown(options)
    if element.items and element.items.name then
        element.items.name.Text = options.name
    end
    return element
end

-- The library stores cfg.placeholder but never applies it, and gives the row
-- LayoutOrder = -1 (which floats it above the section). Fix both here.
local function textbox(section, options)
    local element = section:textbox(options)
    if element.items then
        if element.items.input and options.placeholder then
            element.items.input.PlaceholderText = options.placeholder
        end
        if element.items.textbox then
            element.items.textbox.LayoutOrder = 0
        end
    end
    return element
end

-- RAGE ------------------------------------------------------------------------
local rage_main, rage_accuracy = Window:tab({
    name = "Rage",
    icon = "rbxassetid://83752373575368",
    tabs = { "Main", "Accuracy" },
})

local rage_left = rage_main:column({})
local rage_right = rage_main:column({})

local aim = rage_left:section({
    name = "Aimbot",
    icon = "rbxassetid://121091323240554",
    size = 0.62,
})

aim:toggle({
    name = "Enabled",
    flag = "rage_enabled",
    default = true,
    type = "toggle",
})

aim:toggle({
    name = "Silent Aim",
    flag = "rage_silent",
    default = true,
    type = "checkbox",
})

aim:toggle({
    name = "Aim Through Walls",
    flag = "rage_autowall",
    default = false,
    type = "toggle",
})

aim:slider({
    name = "Field of View",
    flag = "rage_fov",
    min = 0,
    max = 180,
    default = 90,
    suffix = "\u{00B0}",
})

aim:keybind({
    name = "Aim key",
    flag = "rage_key",
    key = Enum.KeyCode.E,
    mode = "Hold",
})

local targeting = rage_left:section({
    name = "Targeting",
    icon = "rbxassetid://83752373575368",
    size = 0.38,
})

dropdown(targeting, {
    name = "Priority",
    flag = "rage_priority",
    items = { "Head", "Nearest", "Damage" },
    default = "Head",
})

dropdown(targeting, {
    name = "Hitboxes",
    flag = "rage_hitboxes",
    items = { "Head", "Chest", "Pelvis" },
    multi = true,
    default = { "Head", "Chest" },
})

local weapon = rage_right:section({
    name = "Weapon",
    icon = "rbxassetid://125396339381135",
    size = 1,
})

weapon:toggle({
    name = "Auto Fire",
    flag = "rage_autofire",
    default = true,
    type = "toggle",
})

weapon:slider({
    name = "Smoothness",
    flag = "rage_smooth",
    min = 0,
    max = 100,
    default = 35,
    suffix = "%",
})

weapon:slider({
    name = "Shot delay",
    flag = "rage_delay",
    min = 0,
    max = 300,
    default = 80,
    suffix = " ms",
    interval = 5,
})

dropdown(weapon, {
    name = "Resolver",
    flag = "rage_resolver",
    items = { "Default", "Force", "Skip" },
    default = "Default",
})

textbox(weapon, {
    name = "Weapon filter",
    flag = "rage_filter",
    placeholder = "e.g. AK-47, AWP",
    default = "all",
})

weapon:button({
    name = "Apply settings",
    callback = function()
        notify(
            "Rage",
            "FOV "
                .. tostring(Library.flags.rage_fov)
                .. "\u{00B0}, smoothing "
                .. tostring(Library.flags.rage_smooth)
                .. "%"
        )
    end,
})

-- RAGE / ACCURACY -------------------------------------------------------------
local accuracy_left = rage_accuracy:column({})
local accuracy_right = rage_accuracy:column({})

local recoil = accuracy_left:section({
    name = "Recoil",
    icon = "rbxassetid://125396339381135",
    size = 1,
})

recoil:toggle({
    name = "Remove spread",
    flag = "rage_nospread",
    default = true,
    type = "checkbox",
})

recoil:slider({
    name = "Compensation",
    flag = "rage_compensation",
    min = 0,
    max = 100,
    default = 55,
    suffix = "%",
})

recoil:colorpicker({
    name = "Hit marker",
    flag = "rage_hitmarker",
    color = Color3.fromRGB(255, 92, 92),
})

local spray = accuracy_right:section({
    name = "Spray",
    icon = "rbxassetid://108197747587523",
    size = 1,
})

spray:label({
    name = "Pattern control",
    info = "Pick the spray profile used while the trigger is held.",
})

spray:list({
    flag = "rage_spray_profile",
    options = { "Balanced", "Aggressive", "Precise" },
    callback = function(option)
        notify("Spray", "Profile set to " .. option)
    end,
})

spray:slider({
    name = "Recovery",
    flag = "rage_recovery",
    min = 0,
    max = 1,
    default = 0.25,
    interval = 0.05,
    suffix = " s",
})

spray:toggle({
    name = "Humanize",
    flag = "rage_humanize",
    default = true,
    type = "toggle",
})

-- VISUALS ---------------------------------------------------------------------
local visuals_main, visuals_world = Window:tab({
    name = "Visuals",
    icon = "rbxassetid://114022611279795",
    tabs = { "Main", "World" },
})

local visuals_left = visuals_main:column({})
local visuals_right = visuals_main:column({})

local esp = visuals_left:section({
    name = "ESP",
    icon = "rbxassetid://127234874352422",
    size = 1,
})

esp:toggle({ name = "Boxes", flag = "vis_boxes", default = true, type = "toggle" })
esp:toggle({ name = "Names", flag = "vis_names", default = true, type = "toggle" })
esp:toggle({ name = "Health bars", flag = "vis_health", default = false, type = "toggle" })

esp:slider({
    name = "Max Distance",
    flag = "vis_distance",
    min = 50,
    max = 1000,
    default = 500,
    suffix = " studs",
})

dropdown(esp, {
    name = "Chams",
    flag = "vis_chams",
    items = { "Flat", "Glow", "Wireframe" },
    default = "Flat",
})

esp:colorpicker({
    name = "Box color",
    flag = "vis_boxcolor",
    color = Color3.fromRGB(120, 160, 255),
})

local filters = visuals_right:section({
    name = "Filters",
    icon = "rbxassetid://100930784445785",
    size = 1,
})

filters:toggle({ name = "Team check", flag = "vis_teamcheck", default = true, type = "checkbox" })
filters:toggle({ name = "Visible only", flag = "vis_visibleonly", default = false, type = "checkbox" })

textbox(filters, {
    name = "Ignore list",
    flag = "vis_ignore",
    placeholder = "names, comma separated",
})

filters:button({
    name = "Reset filters",
    callback = function()
        notify("Visuals", "Filters reset.")
    end,
})

-- VISUALS / WORLD -------------------------------------------------------------
local world_left = visuals_world:column({})
local world_right = visuals_world:column({})

local world = world_left:section({
    name = "World",
    icon = "rbxassetid://125685532120024",
    size = 1,
})

world:toggle({ name = "Fullbright", flag = "vis_fullbright", default = false, type = "toggle" })

world:slider({
    name = "Fog",
    flag = "vis_fog",
    min = 0,
    max = 100,
    default = 35,
    suffix = "%",
})

dropdown(world, {
    name = "Time of Day",
    flag = "vis_time",
    items = { "Dawn", "Noon", "Dusk", "Night" },
    default = "Noon",
})

world:toggle({ name = "Stars", flag = "vis_stars", default = true, type = "toggle" })

local sky = world_right:section({
    name = "Sky",
    icon = "rbxassetid://114022611279795",
    size = 1,
})

sky:colorpicker({
    name = "Sky tint",
    flag = "vis_skytint",
    color = Color3.fromRGB(110, 140, 200),
})

sky:toggle({ name = "Custom skybox", flag = "vis_customsky", default = false, type = "toggle" })

textbox(sky, {
    name = "Skybox asset",
    flag = "vis_skybox",
    placeholder = "rbxassetid://...",
})

sky:button({
    name = "Apply sky",
    callback = function()
        notify("World", "Sky settings applied.")
    end,
})

-- INVENTORY ------------------------------------------------------------------
local inventory_loadout, inventory_skins = Window:tab({
    name = "Inventory",
    icon = "rbxassetid://114499998778667",
    tabs = { "Loadout", "Skins" },
})

local loadout_left = inventory_loadout:column({})
local loadout_right = inventory_loadout:column({})

local loadout = loadout_left:section({
    name = "Loadout",
    icon = "rbxassetid://106101842173393",
    size = 1,
})

dropdown(loadout, {
    name = "Primary",
    flag = "inv_primary",
    items = { "AK-47", "M4A1", "AWP" },
    default = "AK-47",
})

dropdown(loadout, {
    name = "Secondary",
    flag = "inv_secondary",
    items = { "Glock-18", "USP-S", "Desert Eagle" },
    default = "USP-S",
})

loadout:toggle({
    name = "Auto reload",
    flag = "inv_autoreload",
    default = true,
    type = "toggle",
})

loadout:slider({
    name = "Buy delay",
    flag = "inv_buydelay",
    min = 0,
    max = 5,
    default = 1,
    interval = 0.1,
    suffix = " s",
})

local naming = loadout_right:section({
    name = "Naming",
    icon = "rbxassetid://114567720540659",
    size = 1,
})

textbox(naming, {
    name = "Loadout name",
    flag = "inv_name",
    placeholder = "My loadout",
    default = "default",
})

textbox(naming, {
    name = "Ignore list",
    flag = "inv_ignore",
    placeholder = "skins to skip",
})

naming:button({
    name = "Save loadout",
    callback = function()
        notify("Inventory", "Saved loadout '" .. tostring(Library.flags.inv_name) .. "'.")
    end,
})

-- INVENTORY / SKINS -----------------------------------------------------------
local skins_left = inventory_skins:column({})
local skins_right = inventory_skins:column({})

local skin = skins_left:section({
    name = "Skin",
    icon = "rbxassetid://99199363807265",
    size = 1,
})

dropdown(skin, {
    name = "Finish",
    flag = "inv_finish",
    items = { "Factory New", "Minimal Wear", "Field-Tested", "Well-Worn" },
    default = "Factory New",
})

skin:slider({
    name = "Wear",
    flag = "inv_wear",
    min = 0,
    max = 1,
    default = 0.03,
    interval = 0.01,
})

skin:toggle({
    name = "StatTrak",
    flag = "inv_stattrak",
    default = false,
    type = "checkbox",
})

skin:colorpicker({
    name = "Glow",
    flag = "inv_glow",
    color = Color3.fromRGB(155, 150, 219),
})

local collection = skins_right:section({
    name = "Collection",
    icon = "rbxassetid://114499998778667",
    size = 1,
})

collection:list({
    flag = "inv_rarity",
    options = { "Consumer", "Industrial", "Mil-Spec", "Restricted", "Classified", "Covert" },
    callback = function(option)
        notify("Collection", "Filtering by " .. option .. ".")
    end,
})

-- SESSION ---------------------------------------------------------------------
Window:seperator({ name = "Session" })

local interface_general = Window:tab({
    name = "Interface",
    icon = "rbxassetid://106205298246017",
    tabs = { "General" },
})

local interface_left = interface_general:column({})
local interface_right = interface_general:column({})

local appearance = interface_left:section({
    name = "Appearance",
    icon = "rbxassetid://106205298246017",
    size = 0.55,
})

-- The menu accent lives in the Settings tab. This picker is a control demo.
appearance:colorpicker({
    name = "Highlight color",
    flag = "ui_highlight",
    color = Color3.fromRGB(155, 150, 219),
})

appearance:toggle({
    name = "Compact rows",
    flag = "ui_compact",
    default = false,
    type = "toggle",
})

appearance:label({
    name = "Tip",
    info = "Delete opens and closes the menu (change it in Settings). Double-click a slider value to type an exact number.",
})

local session = interface_right:section({
    name = "Session",
    icon = "rbxassetid://114567720540659",
    size = 0.45,
})

session:keybind({
    name = "Panic key",
    flag = "ui_panic",
    key = Enum.KeyCode.End,
    mode = "Toggle",
    callback = function(active)
        if active then
            notify("Panic", "Panic key pressed.")
        end
    end,
})

session:button({
    name = "Notify me",
    callback = function()
        notify("Veles", "Notification from the demo.")
    end,
})

session:button({
    name = "Unload UI",
    callback = function()
        Library:unload_menu()
    end,
})

notify("Veles", "Demo loaded. Delete toggles the menu; rebind it in Settings.")
