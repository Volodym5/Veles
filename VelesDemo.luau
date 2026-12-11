--!nocheck
--[[
    Veles UI demo
    --------------
    Reproduces the Rage page layout. Self-contained: the library and its icons
    are fetched from GitHub at runtime, so this file can be injected directly:

        loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/VelesDemo.luau"))()
]]

local Veles = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()

local Window = Veles:CreateWindow({
    Title = "Veles",
    Subtitle = "Utility Suite",
    -- Logo = "", -- optional: override the library logo with an image URL, asset id, or short text
    Config = "Default",
    ConfigFolder = "Veles/configs",
    FooterTitle = "Veles",
    FooterSubtitle = "Preferences",
    ToggleKey = Enum.KeyCode.RightShift,
    AutoSave = false,
    Acrylic = true,
})

local rage = Window:CreateTab({ Name = "Rage", Group = "AIMBOT", Icon = "crosshair" })
Window:CreateTab({ Name = "Legit", Group = "AIMBOT", Icon = "mouse" })
local visuals = Window:CreateTab({ Name = "Visuals", Group = "COMMON", Icon = "image" })
local inventory = Window:CreateTab({ Name = "Inventory", Group = "COMMON", Icon = "layers" })
Window:CreateTab({ Name = "Miscellaneous", Group = "COMMON", Icon = "sliders", Dim = true })
Window:CreateTab({ Name = "Extensions", Group = "EXTENSIONS", Icon = "blocks" })
local elements = Window:CreateTab({ Name = "Elements", Group = "COMMON", Icon = "grid" })

-- VISUALS: two subtabs, each with its own sections ---------------------------
local player = visuals:CreateSubTab({ Name = "Player", Icon = "user" })
local world = visuals:CreateSubTab({ Name = "World", Icon = "globe" })

local esp = player:CreateSection({ Name = "ESP", Column = 1 })
esp:CreateToggle({ Name = "Boxes", Flag = "vis_boxes", Default = true })
esp:CreateToggle({ Name = "Names", Flag = "vis_names", Default = true })
esp:CreateSlider({
    Name = "Max Distance",
    Flag = "vis_distance",
    Min = 50,
    Max = 1000,
    Default = 500,
    Decimals = 0,
    Suffix = " studs",
})

local chams = player:CreateSection({ Name = "CHAMS", Column = 2 })
chams:CreateToggle({ Name = "Enabled", Flag = "vis_chams", Default = false })
chams:CreateDropdown({
    Name = "Style",
    Flag = "vis_chams_style",
    Options = { "Flat", "Glow", "Wireframe" },
    Default = "Flat",
})

local worldMain = world:CreateSection({ Name = "WORLD", Column = 1 })
worldMain:CreateToggle({ Name = "Fullbright", Flag = "vis_fullbright", Default = false })
worldMain:CreateSlider({
    Name = "Fog",
    Flag = "vis_fog",
    Min = 0,
    Max = 100,
    Default = 35,
    Decimals = 0,
    Suffix = "%",
})

local worldSky = world:CreateSection({ Name = "SKY", Column = 2 })
worldSky:CreateDropdown({
    Name = "Time of Day",
    Flag = "vis_time",
    Options = { "Dawn", "Noon", "Dusk", "Night" },
    Default = "Noon",
})

-- INVENTORY: same idea, to show the rail expanding per tab -------------------
local weapons = inventory:CreateSubTab({ Name = "Weapons", Icon = "target" })
local skins = inventory:CreateSubTab({ Name = "Skins", Icon = "swords" })

local loadout = weapons:CreateSection({ Name = "LOADOUT", Column = 1 })
loadout:CreateDropdown({
    Name = "Primary",
    Flag = "inv_primary",
    Options = { "AK-47", "M4A1", "AWP" },
    Default = "AK-47",
})
loadout:CreateToggle({ Name = "Auto Reload", Flag = "inv_autoreload", Default = true })

local skinMain = skins:CreateSection({ Name = "SKINS", Column = 1 })
skinMain:CreateDropdown({
    Name = "Finish",
    Flag = "inv_finish",
    Options = { "Factory New", "Minimal Wear", "Field-Tested" },
    Default = "Factory New",
})
skinMain:CreateToggle({ Name = "StatTrak", Flag = "inv_stattrak", Default = false })

-- MAIN -----------------------------------------------------------------------
local main = rage:CreateSection({ Name = "MAIN", Column = 1 })
main:CreateToggle({
    Name = "Enabled",
    Flag = "rage_enabled",
    Default = false,
    Extras = {
        Title = "Aimbot",
        Options = {
            { Type = "Slider", Name = "Smoothness", Min = 0, Max = 100, Default = 35, Decimals = 0, Suffix = "%" },
            { Type = "Toggle", Name = "Auto wall", Default = false },
            { Type = "Dropdown", Name = "Priority", Options = { "Head", "Nearest", "Damage" }, Default = "Head" },
        },
    },
})
main:CreateToggle({
    Name = "Silent Aim",
    Flag = "rage_silentaim",
    Default = true,
    Tooltip = "Hits the target without moving your view.",
})
main:CreateToggle({
    Name = "Automatic Fire",
    Flag = "rage_automaticfire",
    Default = true,
})
main:CreateToggle({
    Name = "Aim Through Walls",
    Flag = "rage_aimthroughwalls",
    Default = true,
    Extras = {
        Title = "Aim Through Walls",
        Options = {
            { Type = "Slider", Name = "Angle limit", Min = 0, Max = 180, Default = 90, Decimals = 0, Suffix = "°" },
            { Type = "Toggle", Name = "Respect walls", Default = true },
        },
    },
})
main:CreateToggle({
    Name = "Refine Shot",
    Flag = "rage_refineshot",
    Default = false,
    Extras = {
        Title = "Refine Shot",
        Options = {
            { Type = "Toggle", Name = "Auto fire", Default = true },
            { Type = "Slider", Name = "Delay", Min = 0, Max = 200, Default = 45, Decimals = 0, Suffix = " ms" },
        },
    },
})
main:CreateSlider({
    Name = "Field of View",
    Flag = "rage_fov",
    Min = 0,
    Max = 200,
    Default = 180,
    Decimals = 1,
    Suffix = "°",
    Tooltip = "How far the aimbot can acquire targets.",
})

-- OTHER ----------------------------------------------------------------------
local other = rage:CreateSection({ Name = "OTHER", Column = 2 })
other:CreateDropdown({
    Name = "History",
    Flag = "rage_history",
    Options = { "Low", "Medium", "High" },
    Default = "High",
})
other:CreateDropdown({
    Name = "Delay Shot",
    Flag = "rage_delayshot",
    Multi = true,
    Options = { "Damage", "Hit Chance" },
    Default = { "Damage", "Hit Chance" },
    Tooltip = "Hold fire until every selected condition is met.",
    Extras = {
        Title = "Delay Shot",
        Options = {
            { Type = "Slider", Name = "Delay", Min = 0, Max = 500, Default = 120, Decimals = 0, Suffix = " ms" },
            { Type = "Toggle", Name = "Only on kill", Default = false },
        },
    },
})
other:CreateDropdown({
    Name = "Remove Spread",
    Flag = "rage_removespread",
    Options = { "Off", "On" },
    Default = "Off",
})
other:CreateToggle({
    Name = "Duck Peek Assist",
    Flag = "rage_duckpeek",
    Default = false,
})
other:CreateToggle({
    Name = "Quick Peek Assist",
    Flag = "rage_quickpeek",
    Default = false,
    Extras = {
        Title = "Quick Peek",
        Options = {
            { Type = "Slider", Name = "Peek time", Min = 0, Max = 100, Default = 50, Decimals = 0, Suffix = "%" },
            { Type = "Dropdown", Name = "Mode", Options = { "Legit", "Rage" }, Default = "Legit" },
        },
    },
})
other:CreateToggle({
    Name = "Double Tap",
    Flag = "rage_doubletap",
    Default = false,
})

-- SELECTION ------------------------------------------------------------------
local selection = rage:CreateSection({ Name = "SELECTION", Column = 1 })
selection:CreateDropdown({
    Name = "Hitboxes",
    Flag = "rage_hitboxes",
    Multi = true,
    Options = { "Head", "Chest", "Stomach", "Arms", "Legs" },
    Default = { "Head", "Chest", "Stomach" },
})
selection:CreateSlider({
    Name = "Extrapolation",
    Flag = "rage_extrapolation",
    Min = 0,
    Max = 100,
    Default = 50,
    Decimals = 0,
    Suffix = "%",
})
selection:CreateSlider({
    Name = "Hit Chance",
    Flag = "rage_hitchance",
    Min = 0,
    Max = 100,
    Default = 65,
    Decimals = 0,
    Suffix = "%",
    Extras = {
        Title = "Hit Chance",
        Options = {
            { Type = "Slider", Name = "Smoothness", Min = 0, Max = 100, Default = 35, Decimals = 0, Suffix = "%" },
            { Type = "Toggle", Name = "Dynamic", Default = true },
        },
    },
})
selection:CreateSlider({
    Name = "Min Damage",
    Flag = "rage_mindamage",
    Min = 0,
    Max = 100,
    Default = 10,
    Decimals = 0,
})
selection:CreateToggle({
    Name = "Quick Stop",
    Flag = "rage_quickstop",
    Default = false,
    Extras = {
        Title = "Quick Stop",
        Options = {
            { Type = "Dropdown", Name = "Mode", Options = { "Early", "Late" }, Default = "Early" },
            { Type = "Slider", Name = "Strength", Min = 0, Max = 100, Default = 80, Decimals = 0, Suffix = "%" },
        },
    },
})
selection:CreateToggle({
    Name = "Quick Scope",
    Flag = "rage_quickscope",
    Default = false,
})

-- ANTI-AIM -------------------------------------------------------------------
local antiaim = rage:CreateSection({ Name = "ANTI-AIM", Column = 2 })
antiaim:CreateToggle({
    Name = "Enabled",
    Flag = "aa_enabled",
    Default = false,
    Extras = {
        Title = "Anti-Aim",
        Options = {
            { Type = "Dropdown", Name = "Mode", Options = { "Static", "Jitter", "Random" }, Default = "Jitter" },
            { Type = "Slider", Name = "Jitter range", Min = 0, Max = 90, Default = 35, Decimals = 0, Suffix = "°" },
        },
    },
})
antiaim:CreateToggle({
    Name = "Suppress Breathing",
    Flag = "aa_suppressbreathing",
    Default = false,
})
antiaim:CreateDropdown({
    Name = "Leg Movement",
    Flag = "aa_legmovement",
    Options = { "Off", "On" },
    Default = "Off",
})
antiaim:CreatePopup({
    Name = "Pitch",
    Flag = "aa_pitch",
    Options = {
        { Type = "Dropdown", Name = "Mode", Options = { "Off", "Down", "Up", "Custom" }, Default = "Down" },
        { Type = "Slider", Name = "Angle", Min = -89, Max = 89, Default = -89, Decimals = 0, Suffix = "°" },
        { Type = "Toggle", Name = "Randomize", Default = false },
    },
})
antiaim:CreatePopup({
    Name = "Yaw",
    Flag = "aa_yaw",
    Options = {
        { Type = "Dropdown", Name = "Mode", Options = { "Off", "Static", "Jitter", "Random" }, Default = "Jitter" },
        { Type = "Slider", Name = "Base", Min = -180, Max = 180, Default = 0, Decimals = 0, Suffix = "°" },
        { Type = "Slider", Name = "Jitter", Min = 0, Max = 90, Default = 25, Decimals = 0, Suffix = "°" },
    },
})
antiaim:CreatePopup({
    Name = "Mouse Override",
    Flag = "aa_mouse",
    Options = {
        { Type = "Toggle", Name = "Enabled", Default = false },
        { Type = "Slider", Name = "Sensitivity", Min = 0, Max = 100, Default = 50, Decimals = 0, Suffix = "%" },
        { Type = "Dropdown", Name = "Mode", Options = { "Hold", "Toggle" }, Default = "Hold" },
    },
})

-- ELEMENTS -------------------------------------------------------------------
-- One of every control type in the library, so each can be exercised without
-- hunting through the themed pages: toggle, dropdown, multi dropdown, slider,
-- color picker and button.
local inputs = elements:CreateSection({ Name = "INPUTS", Column = 1 })
inputs:CreateToggle({
    Name = "Toggle",
    Flag = "demo_toggle",
    Default = true,
})
inputs:CreateDropdown({
    Name = "Dropdown",
    Flag = "demo_dropdown",
    Options = { "Alpha", "Bravo", "Charlie" },
    Default = "Alpha",
})
inputs:CreateDropdown({
    Name = "Multi Dropdown",
    Flag = "demo_multi",
    Multi = true,
    Options = { "Head", "Chest", "Arms", "Legs" },
    Default = { "Head", "Arms" },
})
inputs:CreateSlider({
    Name = "Slider",
    Flag = "demo_slider",
    Min = 0,
    Max = 100,
    Default = 40,
    Decimals = 0,
    Suffix = "%",
})
inputs:CreateSlider({
    Name = "Stepped Slider",
    Flag = "demo_stepped",
    Min = 0,
    Max = 200,
    Default = 100,
    Step = 25,
    Decimals = 0,
    Suffix = " ms",
})
inputs:CreateColorPicker({
    Name = "Color",
    Flag = "demo_color",
    Default = Color3.fromRGB(80, 111, 201),
})

local actions = elements:CreateSection({ Name = "ACTIONS", Column = 2 })
actions:CreateButton({
    Name = "Button",
    Text = "Notify",
    Callback = function()
        Window:Notify({ Title = "Veles", Text = "Button pressed." })
    end,
})
actions:CreateButton({
    Name = "Accent Button",
    Text = "Apply",
    Accent = true,
    Callback = function()
        Window:Notify({ Title = "Applied", Text = "Accent action ran.", Success = true })
    end,
})
actions:CreateButton({
    Name = "Danger Button",
    Text = "Reset",
    Danger = true,
    Callback = function()
        Window:Notify({ Title = "Reset", Text = "Danger action ran.", Danger = true })
    end,
})

Window:SelectTab(rage)
Window:Show()

return Window
