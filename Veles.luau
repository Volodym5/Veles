--!nocheck
--[[
    Veles UI Library
    -----------------
    A flat, tinted utility menu for Roblox on a 997 x 765 design canvas.

    Usage:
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
        Main:CreateSlider({ Name = "Field of View", Flag = "fov", Min = 0, Max = 220,
            Default = 180, Decimals = 1, Suffix = "°" })

    Toggle the menu with RightShift. Drag it by the top bar.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")

local Library = {}
Library.__index = Library
Library.Version = "1.0.0"

-- Roboto's tighter, taller letterforms sit much closer to the reference's
-- grotesque than Gotham, which is rounder and wider at the same cap height.
local FONT = Enum.Font.Gotham
local FONT_MEDIUM = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold
local FONT_LOGO = Enum.Font.GothamBold

local function C(r, g, b)
    return Color3.fromRGB(r, g, b)
end

-- Deep blue-black glass: every surface uses the same blue hue, only its
-- darkness changes. Depth comes from stacked translucent tints and white
-- overlays, not from solid grey fills; colour appears only on lit controls
-- (toggle, slider, check) and semantics.
local Theme = {
    -- surfaces (near-black with only a faint cool cast; darker = less tint)
    Window = C(10, 11, 13),          -- #0A0B0D
    WindowTop = C(10, 11, 13),       -- #0A0B0D
    WindowBottom = C(7, 8, 10),      -- #07080A
    ContentTop = C(9, 10, 12),       -- #090A0C
    ContentBottom = C(10, 11, 13),   -- #0A0B0D
    -- Rail and page share one tint; only a fill gap (13% vs 8%) keeps the rail
    -- more translucent, at the 5% limit so the backdrop blur still reads
    -- through both regions.
    Sidebar = C(9, 10, 12),          -- #090A0C, same tint as the page top
    SidebarTop = C(9, 10, 12),
    SidebarBottom = C(9, 10, 12),
    Card = C(13, 14, 16),            -- #0D0E10, what a group box reads as
    CardTop = C(13, 14, 16),
    CardBottom = C(13, 14, 16),
    -- Floating panels (menus, option panels, search, colour picker) use the
    -- page tint plus the acrylic backdrop's cool cast. The cards get that cast
    -- from the blurred scene, so a popup needs it baked in to sit in the same
    -- glass layer instead of reading as an opaque grey patch.
    -- Toasts are the only surface that still fills with `Popup`.
    PopupSurface = C(8, 9, 23),      -- #080917, page tint + backdrop cast
    Popup = C(13, 14, 16),           -- #0D0E10
    PopupTop = C(13, 14, 16),        -- #0D0E10
    PopupBottom = C(10, 11, 13),     -- #0A0B0D
    Control = C(15, 16, 18),         -- fallback chip / checker tone
    ControlHover = C(31, 34, 39),    -- #1F2227
    ControlPressed = C(11, 12, 14),  -- #0B0C0E
    NavActive = C(255, 255, 255),    -- drawn at white 7%
    PillTop = C(13, 14, 16),
    PillBottom = C(13, 14, 16),

    -- quiet controls
    ToggleOff = C(13, 14, 16),       -- #0D0E10
    Track = C(43, 47, 53),           -- #2B2F35, white ~10% on the card
    KnobOff = C(143, 146, 151),      -- #8F9297
    ToggleKnobOn = C(242, 245, 247),

    -- borders and dividers: white at 4-7%, never a coloured line
    Border = C(255, 255, 255),
    BorderTransparency = 0.94,
    CardBorder = C(255, 255, 255),
    SidebarBorder = C(255, 255, 255),
    PopupBorder = C(255, 255, 255),
    ControlBorder = C(255, 255, 255),
    TopbarBorder = C(255, 255, 255),
    PillBorder = C(255, 255, 255),
    Divider = C(255, 255, 255),

    -- text: primary, secondary, tertiary
    Text = C(230, 234, 238),         -- #E6EAEE
    TextBright = C(242, 245, 247),   -- #F2F5F7
    TopbarText = C(216, 221, 226),
    TextMuted = C(139, 147, 156),    -- #8B939C
    TextDim = C(100, 109, 120),      -- #646D78
    ValueText = C(230, 234, 238),    -- value box text is primary
    HeaderSub = C(107, 116, 126),
    FooterSub = C(107, 116, 126),
    SectionLabel = C(79, 87, 98),    -- #4F5762
    GroupLabel = C(79, 87, 98),
    GroupLabelActive = C(79, 87, 98),

    -- accents: on/active only; semantic colours reserved for meaning
    Accent = C(80, 111, 201),        -- #506FC9, softened deep blue
    --- Active icons need a lift: thin antialiased strokes read about 15%
    --- dimmer than a solid accent fill, so the same hue is tinted brighter.
    AccentIcon = C(96, 132, 222),    -- #6084DE
    AccentSoft = C(127, 160, 240),   -- #7FA0F0
    Red = C(229, 87, 106),           -- #E5576A
    Green = C(116, 185, 140),        -- #74B98C
    Link = C(92, 134, 255),          -- #5C86FF
    Tooltip = C(9, 10, 12),          -- #090A0C
    White = C(255, 255, 255),
    Logo = C(7, 8, 10),              -- #07080A
    LogoShadow = C(27, 33, 43),      -- #1B212B, muted cool shadow
    Scrollbar = C(48, 52, 59),       -- #30343B
}
Library.Theme = Theme

local DESIGN_W = 997
local DESIGN_H = 765
local SIDEBAR_W = 213
local TOPBAR_H = 68
local PAGE_H = DESIGN_H - TOPBAR_H - 16
local PAGE_W = DESIGN_W - SIDEBAR_W
local COLUMN_WIDTHS = { 368, 368 }
local COLUMN_W = COLUMN_WIDTHS[1]

-- Sidebar rail. The list lives between the header and the footer block and
-- scrolls on its own; subtabs hang under the open tab, indented so they read as
-- children rather than as more tabs.
local NAV_TOP = 86
local NAV_FOOTER = 68
local NAV_ROW_H = 40
local NAV_ROW_GAP = 6
local NAV_ROW_W = 189
local NAV_ROW_X = 13
local SUBTAB_INDENT = 22
local SUBTAB_H = 32
local SUBTAB_GAP = 2

-- Geometry is on a 4/8 grid. One radius for window + cards, one for controls.
local RADIUS_WINDOW = 16
local RADIUS_CARD = 14
local RADIUS_CONTROL = 8
local BORDER_TRANSPARENCY = 0.94
-- White overlays. The reference builds cards, fields and hovers by stacking a
-- little white on the glass, never by switching to a solid grey fill.
local OVERLAY_CARD = 0.965        -- white 3.5%
local OVERLAY_INPUT = 0.955       -- white 4.5%
local OVERLAY_INPUT_HOVER = 0.94  -- white 6%
local OVERLAY_HOVER = 0.96        -- white 4%
local OVERLAY_SELECTED = 0.93     -- white 7%
local OVERLAY_DIVIDER = 0.945     -- white 5.5%
local CONTROL_H = 30
local ROW_H = 48
local CARD_PAD = 8
local COLUMN_GAP = 16
local PAGE_PAD_X = 16
local PAGE_PAD_TOP = 16
local SECTION_GAP = 26
local CARD_PAD_RIGHT = 16
local CONTROL_W = 168
local CONTROL_ZONE = 168
local SLIDER_ZONE = 168
local SLIDER_GAP = 12
local SLIDER_VALUE_W = 56
local PAGE_BOTTOM_PAD = 16

-- One motion vocabulary for the whole panel. Hover/press are crisp; window and
-- tab transitions are the only longer moves. Ease-out only, never bounce.
local ANIM = {
    Hover = 0.12,
    Slide = 0.24,
    Open = 0.24,
    Close = 0.20,
    Tab = 0.20,
    Stagger = 0.035,
}

-- Row extras ("...") stay faintly visible at rest so the row signals that it
-- owns secondary actions; hover brings them up to full strength.
local DOT_REST_ALPHA = 0.85
local DOT_HOVER_ALPHA = 0

-- ---------------------------------------------------------------------------
-- tiny builders
-- ---------------------------------------------------------------------------

local function new(className, properties, parent)
    local obj = Instance.new(className)
    for key, value in next, properties or {} do
        if key ~= "Parent" then
            obj[key] = value
        end
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

local function corner(obj, radius)
    return new("UICorner", {
        CornerRadius = UDim.new(0, radius),
    }, obj)
end

local function stroke(obj, color, thickness, transparency, mode)
    return new("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
    }, obj)
end

-- The only border in the system: 1px white at 7%.
local function hairline(obj, transparency)
    return stroke(obj, Color3.new(1, 1, 1), 1, transparency or BORDER_TRANSPARENCY)
end

-- Paints a two-tone checkerboard so a translucent colour reads as transparent
-- instead of just darker. Built from fixed-size cells and clipped to `radius`;
-- the two tones are existing theme steps, so no new palette entry is added.
local function checkerboard(parent, width, height, cell, radius, zIndex)
    local board = new("Frame", {
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = Theme.Control,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = zIndex or parent.ZIndex,
    }, parent)
    if radius and radius > 0 then
        corner(board, radius)
    end
    cell = cell or 6
    local columns = math.ceil(width / cell)
    local rows = math.ceil(height / cell)
    for row = 0, rows - 1 do
        for column = 0, columns - 1 do
            if (row + column) % 2 == 0 then
                new("Frame", {
                    Position = UDim2.fromOffset(column * cell, row * cell),
                    Size = UDim2.fromOffset(cell, cell),
                    BackgroundColor3 = Theme.ControlHover,
                    BorderSizePixel = 0,
                    ZIndex = zIndex or parent.ZIndex,
                }, board)
            end
        end
    end
    return board
end

-- Soft vertical frosted gradient. Rotation 90 = top to bottom.
local function gradient(obj, top, bottom, rotation)
    return new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, top or Theme.WindowTop),
            ColorSequenceKeypoint.new(1, bottom or Theme.WindowBottom),
        }),
        Rotation = rotation or 90,
    }, obj)
end

-- Two-stop vertical tint. The window and popups use the reference's subtle
-- top-to-bottom gradient; the sidebar and cards can pass a single colour.
local function frosted(parent, top, bottom, radius, zIndex, rotation, transparency)
    local bg = new("Frame", {
        Name = "Frost",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = transparency or 0,
        BorderSizePixel = 0,
        ZIndex = zIndex or parent.ZIndex,
    }, parent)
    if radius and radius > 0 then
        corner(bg, radius)
    end
    local colorTop = top or Theme.WindowTop
    local colorBottom = bottom or colorTop
    local g = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, colorTop),
            ColorSequenceKeypoint.new(1, colorBottom),
        }),
        Rotation = rotation or 90,
    }, bg)
    return bg, g
end

-- Flat variant of `frosted` for the very dark floating-panel fills. The client
-- colour-shifts near-black UIGradient keypoints (9,10,12 renders almost black),
-- so popups paint their base as a plain fill and keep the white card frost on
-- top to stay on the exact card recipe.
local function flatFrost(parent, color, radius, zIndex, transparency)
    local bg = new("Frame", {
        Name = "Frost",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = color,
        BackgroundTransparency = transparency or 0,
        BorderSizePixel = 0,
        ZIndex = zIndex or parent.ZIndex,
    }, parent)
    if radius and radius > 0 then
        corner(bg, radius)
    end
    return bg
end

-- 1px inner light along the top edge; gives acrylic panels their glass lip.
local function sheen(parent, inset, transparency, zIndex)
    local line = new("Frame", {
        Position = UDim2.fromOffset(inset or 10, 1),
        Size = UDim2.new(1, -2 * (inset or 10), 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = transparency or 0.93,
        BorderSizePixel = 0,
        ZIndex = zIndex or 4,
    }, parent)
    return line
end

-- Two stacked rounded black layers behind a control give it a soft lift.
local function softShadow(target, radius, spread, alpha, offsetY, zIndex)
    local parent = target.Parent
    if not parent then
        return
    end
    local strength = alpha or 0.3
    local expand = spread or 3
    local function layer(sizeExpand, transparency)
        local shade = new("Frame", {
            AnchorPoint = target.AnchorPoint,
            Position = target.Position + UDim2.fromOffset(0, offsetY or 2),
            Size = UDim2.new(
                target.Size.X.Scale,
                target.Size.X.Offset + sizeExpand * 2,
                target.Size.Y.Scale,
                target.Size.Y.Offset + sizeExpand * 2
            ),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = transparency,
            BorderSizePixel = 0,
            ZIndex = zIndex or math.max(1, target.ZIndex - 1),
        }, parent)
        corner(shade, (radius or 8) + sizeExpand)
        return shade
    end
    return layer(expand, 1 - strength), layer(expand * 2, 1 - strength * 0.42)
end

-- ---------------------------------------------------------------------------
-- matte acrylic finish
-- ---------------------------------------------------------------------------
-- Frost is the tinted sheet itself, not a texture on top of it. The finish
-- here only adds a faint top catch-light and an inner bottom shade so the
-- translucent surface reads as matte glass instead of a flat rectangle.
local function matteFinish(parent, zIndex, opts)
    opts = opts or {}
    local strength = opts.Strength or 1
    local z = zIndex or 5
    local holder = new("Frame", {
        Name = "MatteFinish",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = z,
    }, parent)

    local function edge(position, size, color, midTransparency, rotation)
        local line = new("Frame", {
            Position = position,
            Size = size,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            ZIndex = z,
        }, holder)
        new("UIGradient", {
            Rotation = rotation or 0,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.15, midTransparency),
                NumberSequenceKeypoint.new(0.85, midTransparency),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, line)
        return line
    end

    local inset = opts.Inset or 10
    if opts.Top ~= false then
        edge(
            UDim2.fromOffset(inset, 1),
            UDim2.new(1, -inset * 2, 0, 1),
            Color3.new(1, 1, 1),
            1 - 0.02 * strength,
            0
        )
    end
    if opts.Bottom then
        edge(
            UDim2.new(0, inset, 1, -2),
            UDim2.new(1, -inset * 2, 0, 1),
            Color3.new(0, 0, 0),
            1 - 0.025 * strength,
            0
        )
    end
    return holder
end

local function padding(obj, left, top, right, bottom)
    return new("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, obj)
end

local function label(parent, text, textSize, color, font, xAlign, yAlign)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = text or "",
        TextSize = textSize or 14,
        TextColor3 = color or Theme.Text,
        Font = font or FONT,
        TextXAlignment = xAlign or Enum.TextXAlignment.Left,
        TextYAlignment = yAlign or Enum.TextYAlignment.Center,
        TextWrapped = false,
        RichText = false,
        Size = UDim2.fromOffset(0, (textSize or 14) + 2),
    }, parent)
end

-- A section header / group label with manual letter spacing (Roblox has no
-- native letter-spacing). One TextLabel per glyph, measured with TextService.
local function trackedLabel(parent, text, textSize, color, tracking, font)
    local holder = new("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(0, textSize + 2),
    }, parent)

    local cursor = 0
    local f = font or FONT_MEDIUM
    for _, code in utf8.codes(text) do
        local glyph = utf8.char(code)
        local width = TextService:GetTextSize(glyph, textSize, f, Vector2.new(2000, 2000)).X
        local piece = label(holder, glyph, textSize, color, f, Enum.TextXAlignment.Center)
        piece.Size = UDim2.fromOffset(math.ceil(width) + 2, textSize + 2)
        piece.Position = UDim2.fromOffset(cursor, 0)
        piece.TextXAlignment = Enum.TextXAlignment.Center
        cursor += width + (glyph == " " and tracking * 0.4 or tracking)
    end
    holder.Size = UDim2.fromOffset(math.ceil(cursor), textSize + 2)
    return holder
end

-- The icon table is declared before the small glyph helpers so they can delegate
-- to the Lucide converters defined further down. Those converters only run when
-- an icon is built (after the whole module has loaded), so a forward reference
-- through this table is safe.
local Icons = {}

-- Real Lucide `chevron-down`, rotated for the other directions. `thickness` is
-- kept in the signature for the call sites; the 1.6px stroke is baked into the
-- converted glyph so every icon keeps the shared weight.
--
-- Lucide's chevron only fills half of its 24-unit box, so rendering it at the
-- requested box size would make it visibly smaller than the old glyph. The
-- converter runs at 1.5x and sits centred inside the same-size holder, which
-- keeps every call site's position and the previous visual footprint intact.
local function chevron(parent, size, color, dir, thickness)
    local holder = new("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(size, size),
    }, parent)
    local glyph = Icons.chevronDown(holder, color, math.floor(size * 1.5 + 0.5))
    glyph.AnchorPoint = Vector2.new(0.5, 0.5)
    glyph.Position = UDim2.fromScale(0.5, 0.5)
    if dir == "right" then
        holder.Rotation = -90
    elseif dir == "up" then
        holder.Rotation = 180
    elseif dir == "left" then
        holder.Rotation = 90
    end
    return holder
end

-- Real Lucide `ellipsis` (three dots on the horizontal midline). 18px puts the
-- filled dots at 3px, matching the old three-dot marks; the dotSize/gap args
-- stay in the signature for the call site.
local function dots(parent, color, dotSize, gap)
    return Icons.ellipsis(parent, color, 18)
end

-- Real Lucide `check`.
local function checkMark(parent, color, visible)
    local holder = Icons.check(parent, color, 12)
    holder.Visible = visible ~= false
    return holder
end

-- ---------------------------------------------------------------------------
-- icons: the real Lucide artwork, rasterized to one sprite sheet
-- ---------------------------------------------------------------------------
-- Every glyph below is the original Lucide 24x24 SVG (its stroke paths with the
-- round caps/joins, not a redrawn approximation) rasterized at 64px per cell by
-- icons/build_icons.py. Each icon is an ImageLabel cropped out of that sheet, so
-- it stays sharp at UI sizes, tints through ImageColor3 and fades through
-- ImageTransparency.
--
-- `Icon` on a tab may be any of:
--   * a keyword            "mouse", "arrow-right", "settings", "close", "arrow"
--   * a Roblox asset       "rbxassetid://123456", 123456, "rbxasset://...",
--                          "rbxthumb://...", "https://..."
--   * a local image file   "myicons/aim.png" (needs isfile + getcustomasset)
--   * a table              { Image = "rbxassetid://123", Tint = true }
--   * a builder            function(parent, color, size) return holder end

local ICON_SHEET_B64 = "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"
local ICON_SHEET_CELL = 64
local ICON_SHEET_COLUMNS = 8
local ICON_SHEET_FILE = "VelesIcons_654a4830.png"
local ICON_SHEET_ASSET = false -- false: unresolved, nil: unavailable

-- Soft radial alpha (white -> transparent), tinted at runtime for the toggle
-- bloom. 64x64 gaussian falloff, embedded for the same drop-in reason.
local GLOW_B64 = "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"
local GLOW_FILE = "VelesGlow_41fecf77.png"
local GLOW_ASSET = false -- false: unresolved, nil: unavailable
-- Tileable frosted-glass grain (soft multi-octave noise). It is drawn at a
-- low alpha over every floating surface so a translucent panel reads as
-- etched glass instead of a flat tint above the real backdrop blur. Embedded
-- and written once, like the icon sheet.
local FROST_B64 = table.concat({
    "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAIAAABMXPacAABF/klEQVR42k3d2W6k13U24Kr6ap5nstithgUDQZDLMZwoLViRDSmCLMmTBMEJ4gQIcpBcW64h",
    "iVoSu9ksFmuex//gaa2ffSBQZA3723sN73rXsNP//d//nSTJ4XDYbrdJknS73e122263U6nU6XQ6HA7n8/l0Or148SKVSt3d3a3X61wut9vtGo3G7e1tuVxu",
    "NBqz2SyXy+VyuW63u1wuT6dTo9FYLpez2SyVSm232+fPn1er1eVyud1ui8ViLpcrFAqTyaTRaGQymdlsZg25XK5cLn/33XdW4pPH43G3212v18Ph0Ot3u10m",
    "k/FdqVTK4mu1mrUVCoXhcOgt2+22XC4Xi8XFYnE4HP7qr/5qsVgMh8PD4dBqtc7nc6vVmkwmmUymWCyu1+vFYlEsFhuNRi6Xu729tZ5arZbJZHK53OFweP36",
    "9Xq9fvbs2XA4LBQKtVrtcDj43mq1Wi6Xz+fz/f19KpVaLpetVutwOKRSqfV6XSwWD4dDoVA4n8+FQiGVSu12u8FgkPzyl78sFAq9Xm+5XA4Gg1wul06nM5lM",
    "tVrNZrO73e5yuZxOp3w+H1tfqVRWq9VqtSqVSvV6/XA4FIvFzWbjxbvdLpvNns/nUql0Pp/L5XImk/F9qVTqfD4fj8fL5bLZbE6n0+VymU6nmUym3W7PZrPR",
    "aJQkSalUshfr9drrfZpvz2QyjUZjt9slSVIulx8fH0ulUjabvVwuhULB8k6nU6FQuFwul8ulUqms1+tqtbrf73e73cPDQy6Xu1wu7Xb7eDzWarV0Ok1KUqlU",
    "oVBIkiSTyVhYKpXK5/N+s91u9/t9NptNp9O1Wu10OpVKpe12ezgc8vl8Nps9nU77/f7+/r5QKHhluVzO5XKeulAorNfr6XRarVbT6XQ2m+33+9PpNPn000+T",
    "JLlcLsVisVwuZ7PZzWazXq/n83k+n9/v9z5itVrZsmKxuFqt8vn8ZrNpNptJkmw2m81mYzsKhUKhUEin0+l0erVajUajYrHoMU6nU7PZzOfzx+NxtVqlUilb",
    "tlqtttttJpM5HA7lctnPtVotm80eDodsNlupVC6XSzqd9lSdTscP2Ww2SZL5fH4+ny+Xy/F4pEOr1apQKBSLxf1+P5/Pr6+vj8djoVBwKlSh2Wx60nw+v91u",
    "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",
})
local FROST_FILE = "VelesFrost_2CF7CF340C24.png"
local FROST_ASSET = false -- false: unresolved, nil: unavailable

-- library key -> cell index in the sheet (row-major, 8 cells per row)
local ICON_CELLS = {
    ["crosshair"] = 0,
    ["target"] = 1,
    ["mouse"] = 2,
    ["keyboard"] = 3,
    ["gamepad"] = 4,
    ["image"] = 5,
    ["layers"] = 6,
    ["card"] = 7,
    ["blocks"] = 8,
    ["sliders"] = 9,
    ["grid"] = 10,
    ["search"] = 11,
    ["save"] = 12,
    ["globe"] = 13,
    ["settings"] = 14,
    ["home"] = 15,
    ["user"] = 16,
    ["users"] = 17,
    ["bell"] = 18,
    ["chevron-down"] = 19,
    ["chevron-up"] = 20,
    ["chevron-left"] = 21,
    ["chevron-right"] = 22,
    ["arrow-up"] = 23,
    ["arrow-down"] = 24,
    ["arrow-left"] = 25,
    ["arrow-right"] = 26,
    ["ellipsis"] = 27,
    ["check"] = 28,
    ["x"] = 29,
    ["plus"] = 30,
    ["minus"] = 31,
    ["star"] = 32,
    ["heart"] = 33,
    ["eye"] = 34,
    ["eye-off"] = 35,
    ["lock"] = 36,
    ["unlock"] = 37,
    ["shield"] = 38,
    ["swords"] = 39,
    ["skull"] = 40,
    ["ghost"] = 41,
    ["gift"] = 42,
    ["trophy"] = 43,
    ["folder"] = 44,
    ["file"] = 45,
    ["link"] = 46,
    ["download"] = 47,
    ["upload"] = 48,
    ["copy"] = 49,
    ["trash"] = 50,
    ["pencil"] = 51,
    ["monitor"] = 52,
    ["terminal"] = 53,
    ["cpu"] = 54,
    ["wifi"] = 55,
    ["code"] = 56,
    ["zap"] = 57,
    ["database"] = 58,
    ["clock"] = 59,
    ["calendar"] = 60,
    ["filter"] = 61,
    ["refresh"] = 62,
    ["power"] = 63,}

-- Friendly words that are not cell names themselves. Anything here resolves to
-- a real cell, so `Icon = "close"` works as well as `Icon = "x"`.
local ICON_ALIASES = {
    ["arrow"] = "arrow-right",
    ["chevron"] = "chevron-down",
    ["chevrondown"] = "chevron-down",
    ["chevronup"] = "chevron-up",
    ["chevronleft"] = "chevron-left",
    ["chevronright"] = "chevron-right",
    ["arrowup"] = "arrow-up",
    ["arrowdown"] = "arrow-down",
    ["arrowleft"] = "arrow-left",
    ["arrowright"] = "arrow-right",
    ["eyeoff"] = "eye-off",
    ["lockopen"] = "unlock",
    ["aim"] = "target",
    ["aimbot"] = "crosshair",
    ["account"] = "user",
    ["profile"] = "user",
    ["group"] = "users",
    ["team"] = "users",
    ["notification"] = "bell",
    ["notifications"] = "bell",
    ["close"] = "x",
    ["cross"] = "x",
    ["dots"] = "ellipsis",
    ["more"] = "ellipsis",
    ["cog"] = "settings",
    ["gear"] = "settings",
    ["add"] = "plus",
    ["delete"] = "trash",
    ["bin"] = "trash",
    ["edit"] = "pencil",
    ["hide"] = "eye-off",
    ["show"] = "eye",
    ["locked"] = "lock",
    ["unlocked"] = "unlock",
    ["favourite"] = "star",
    ["favorite"] = "star",
    ["find"] = "search",
    ["game"] = "gamepad",
    ["controller"] = "gamepad",
    ["sword"] = "swords",
    ["screen"] = "monitor",
    ["desktop"] = "monitor",
    ["console"] = "terminal",
    ["chip"] = "cpu",
    ["signal"] = "wifi",
    ["reload"] = "refresh",
    ["sync"] = "refresh",
    ["lightning"] = "zap",
    ["energy"] = "zap",
    ["picture"] = "image",
    ["photo"] = "image",
    ["payment"] = "card",
    ["stack"] = "layers",
    ["puzzle"] = "blocks",
    ["extensions"] = "blocks",
    ["layout"] = "grid",
    ["house"] = "home",
    ["url"] = "link",
    ["duplicate"] = "copy",
    ["time"] = "clock",
    ["date"] = "calendar",
    ["shutdown"] = "power",
    ["exit"] = "power",
    ["money"] = "card",
    ["security"] = "shield",
    ["protect"] = "shield",
}

local IMAGE_PREFIXES = {
    "rbxassetid://",
    "rbxasset://",
    "rbxthumb://",
    "assetid://",
    "http://",
    "https://",
}

local IMAGE_EXTENSIONS = {
    png = true,
    jpg = true,
    jpeg = true,
    webp = true,
    tga = true,
    bmp = true,
}

local function resolveFileAsset(path)
    if type(getcustomasset) == "function" then
        local ok, asset = pcall(getcustomasset, path)
        if ok and type(asset) == "string" then
            return asset
        end
    end
    if type(getsynasset) == "function" then
        local ok, asset = pcall(getsynasset, path)
        if ok and type(asset) == "string" then
            return asset
        end
    end
    return nil
end

-- The sheet is embedded so the library stays drop-in: the PNG is written once
-- per session, then handed to the executor's asset resolver.
local function iconSheet()
    if ICON_SHEET_ASSET ~= false then
        return ICON_SHEET_ASSET
    end
    ICON_SHEET_ASSET = nil
    if type(writefile) ~= "function" or type(base64decode) ~= "function" then
        warn("[Veles] icons need writefile/base64decode; icon drawing disabled")
        return nil
    end
    local decoded, data = pcall(base64decode, ICON_SHEET_B64)
    if not decoded or type(data) ~= "string" then
        warn("[Veles] icon sheet could not be decoded")
        return nil
    end
    local wrote = pcall(writefile, ICON_SHEET_FILE, data)
    if not wrote then
        warn("[Veles] icon sheet could not be written to " .. ICON_SHEET_FILE)
        return nil
    end
    local asset = resolveFileAsset(ICON_SHEET_FILE)
    if not asset then
        warn("[Veles] getcustomasset is unavailable; icon drawing disabled")
        return nil
    end
    ICON_SHEET_ASSET = asset
    return asset
end

-- Smooth radial sprite used by the switch bloom. Optional: if the executor
-- cannot resolve files, the switch still works without the glow.
local function glowTexture()
    if GLOW_ASSET ~= false then
        return GLOW_ASSET
    end
    GLOW_ASSET = nil
    if type(writefile) ~= "function" or type(base64decode) ~= "function" then
        return nil
    end
    local decoded, blob = pcall(base64decode, GLOW_B64)
    if not decoded or type(blob) ~= "string" then
        return nil
    end
    if not pcall(writefile, GLOW_FILE, blob) then
        return nil
    end
    GLOW_ASSET = resolveFileAsset(GLOW_FILE)
    return GLOW_ASSET
end

-- Same embed-and-resolve path for the tileable frost grain. It is optional: a
-- missing resolver only costs the texture, never the panel itself.
local function frostTexture()
    if FROST_ASSET ~= false then
        return FROST_ASSET
    end
    FROST_ASSET = nil
    if type(writefile) ~= "function" or type(base64decode) ~= "function" then
        return nil
    end
    local decoded, blob = pcall(base64decode, FROST_B64)
    if not decoded or type(blob) ~= "string" then
        return nil
    end
    if not pcall(writefile, FROST_FILE, blob) then
        return nil
    end
    FROST_ASSET = resolveFileAsset(FROST_FILE)
    return FROST_ASSET
end

-- A tiled micro-noise layer. Frosted glass scatters a little light; at 5-8%
-- white it gives a translucent fill the etched texture of the reference panels
-- without touching text contrast. The texture is clipped by its own corner so
-- it cannot square off a rounded popup.
local function glassGrain(parent, zIndex, transparency, tile, radius)
    local asset = frostTexture()
    if not asset then
        return nil
    end
    local grain = new("ImageLabel", {
        Name = "GlassGrain",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = asset,
        ImageColor3 = Color3.new(1, 1, 1),
        ImageTransparency = transparency or 0.94,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(tile or 220, tile or 220),
        ZIndex = zIndex or parent.ZIndex,
        Active = false,
    }, parent)
    if radius and radius > 0 then
        corner(grain, radius)
    end
    return grain
end

local function iconRoot(parent, s)
    return new("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(s, s),
    }, parent)
end

-- A transparent holder (what call sites position, recolor and fade) with the
-- cropped Lucide artwork inside it. Signatures are unchanged.
local function iconImage(parent, key, color, size, tint)
    local s = size or 18
    local holder = iconRoot(parent, s)
    local cell = ICON_CELLS[key]
    local asset = iconSheet()
    if not asset or not cell then
        return holder
    end
    local image = new("ImageLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(s, s),
        Image = asset,
        ImageRectOffset = Vector2.new(
            (cell % ICON_SHEET_COLUMNS) * ICON_SHEET_CELL,
            math.floor(cell / ICON_SHEET_COLUMNS) * ICON_SHEET_CELL
        ),
        ImageRectSize = Vector2.new(ICON_SHEET_CELL, ICON_SHEET_CELL),
        ImageColor3 = tint == false and Color3.new(1, 1, 1) or (color or Color3.new(1, 1, 1)),
        ScaleType = Enum.ScaleType.Stretch,
    }, holder)
    image:SetAttribute("VelesTint", tint ~= false)
    return holder
end

-- Same holder contract, but the artwork is the caller's own image. Fit keeps
-- logos and decals from being squashed; tint is opt-in so a colour logo is not
-- repainted by the nav accent.
local function iconCustom(parent, source, color, size, tint)
    local s = size or 18
    local holder = iconRoot(parent, s)
    local image = new("ImageLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(s, s),
        Image = tostring(source),
        ImageColor3 = tint and (color or Color3.new(1, 1, 1)) or Color3.new(1, 1, 1),
        ScaleType = Enum.ScaleType.Fit,
    }, holder)
    image:SetAttribute("VelesTint", tint == true)
    return holder
end

local function iconKey(spec)
    local key = spec:lower():gsub("^%s+", ""):gsub("%s+$", ""):gsub("[%s_]+", "-")
    if ICON_CELLS[key] then
        return key
    end
    local alias = ICON_ALIASES[key]
    if alias and ICON_CELLS[alias] then
        return alias
    end
    return nil
end

local function isImageSource(spec)
    if spec:match("^%d+$") then
        return true
    end
    for _, prefix in ipairs(IMAGE_PREFIXES) do
        if spec:sub(1, #prefix) == prefix then
            return true
        end
    end
    return false
end

local function localImageSource(spec)
    local extension = spec:lower():match("%.([a-z0-9]+)$")
    if not extension or not IMAGE_EXTENSIONS[extension] then
        return nil
    end
    if type(isfile) ~= "function" or not isfile(spec) then
        return nil
    end
    return resolveFileAsset(spec)
end

-- Resolves any accepted `Icon` value to a holder. Falls back to the grid cell so
-- a typo degrades to a real icon instead of an empty space.
local function buildIcon(parent, spec, color, size)
    local s = size or 18
    if type(spec) == "function" then
        local holder = spec(parent, color, s)
        if holder then
            return holder
        end
    elseif type(spec) == "table" then
        local image = spec.Image or spec.Asset or spec.Url
        if image then
            local source = typeof(image) == "number" and ("rbxassetid://" .. tostring(image)) or image
            return iconCustom(parent, source, color, s, spec.Tint == true)
        end
        local key = spec.Key or spec.Icon or spec.Name
        if key then
            return buildIcon(parent, key, color, s)
        end
    elseif type(spec) == "number" then
        return iconCustom(parent, "rbxassetid://" .. tostring(spec), color, s, false)
    elseif type(spec) == "string" then
        -- Accept a pasted roblox.com/asset link as well as rbxassetid://.
        -- Restricted to Roblox hosts so a normal https icon URL that happens
        -- to carry an ?id= query keeps its own image.
        if spec:find("roblox%.com", 1) then
            local assetId = spec:match("[?&]id=(%d+)")
            if assetId then
                return iconCustom(parent, "rbxassetid://" .. assetId, color, s, false)
            end
        end
        -- A bare id ("123456") is the same asset, spelled explicitly so the
        -- engine never has to guess what the number means.
        if spec:match("^%d+$") then
            return iconCustom(parent, "rbxassetid://" .. spec, color, s, false)
        end
        if isImageSource(spec) then
            return iconCustom(parent, spec, color, s, false)
        end
        local file = localImageSource(spec)
        if file then
            return iconCustom(parent, file, color, s, false)
        end
        local key = iconKey(spec)
        if key then
            return iconImage(parent, key, color, s)
        end
    end
    return iconImage(parent, "grid", color, s)
end

-- Crosshair tab mark.
function Icons.crosshair(parent, color, size)
    return iconImage(parent, "crosshair", color, size)
end

-- Mouse tab mark.
function Icons.mouse(parent, color, size)
    return iconImage(parent, "mouse", color, size)
end

-- Image tab mark.
function Icons.image(parent, color, size)
    return iconImage(parent, "image", color, size)
end

-- Layers tab mark.
function Icons.layers(parent, color, size)
    return iconImage(parent, "layers", color, size)
end

-- Credit-card tab mark.
function Icons.card(parent, color, size)
    return iconImage(parent, "card", color, size)
end

-- Blocks tab mark.
function Icons.blocks(parent, color, size)
    return iconImage(parent, "blocks", color, size)
end

-- Backwards-compatible key for older tab configs.
Icons.puzzle = Icons.blocks

-- Sliders-horizontal tab mark.
function Icons.sliders(parent, color, size)
    return iconImage(parent, "sliders", color, size)
end

-- Layout-grid tab mark.
function Icons.grid(parent, color, size)
    return iconImage(parent, "grid", color, size)
end

-- Search mark.
function Icons.search(parent, color, size)
    return iconImage(parent, "search", color, size)
end

-- Save mark.
function Icons.save(parent, color, size)
    return iconImage(parent, "save", color, size)
end

-- Globe mark.
function Icons.globe(parent, color, size)
    return iconImage(parent, "globe", color, size)
end

function Icons.logo(parent, size, text, circular)
    local holder = new("Frame", {
        BackgroundColor3 = Theme.Logo,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(size, size),
        ClipsDescendants = true,
    }, parent)
    corner(holder, circular and 999 or 11)

    local textSize = math.max(10, math.floor(size * 0.5 + 0.5))
    local faceX = 0
    -- Monogram badge: a light face over a same-glyph shadow offset 2px left
    -- and 2px down gives the mark depth without a gradient.
    local shadow = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(-2, 2),
        Size = UDim2.new(1, 0, 1, 0),
        Text = text or "VL",
        TextColor3 = Theme.LogoShadow,
        Font = FONT_LOGO,
        TextSize = textSize,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 1,
    }, holder)

    local face = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(faceX, 0),
        Size = UDim2.new(1, 0, 1, 0),
        Text = text or "VL",
        TextColor3 = Theme.White,
        Font = FONT_LOGO,
        TextSize = textSize,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 2,
    }, holder)
    return holder
end

-- Chevron-down mark.
function Icons.chevronDown(parent, color, size)
    return iconImage(parent, "chevron-down", color, size)
end

-- Ellipsis mark (three round dots on the horizontal midline).
function Icons.ellipsis(parent, color, size)
    return iconImage(parent, "ellipsis", color, size)
end

-- Check mark.
function Icons.check(parent, color, size)
    return iconImage(parent, "check", color, size)
end

-- Close mark.
function Icons.x(parent, color, size)
    return iconImage(parent, "x", color, size)
end

-- Every remaining cell is also reachable directly: Icons["arrow-right"](parent,
-- color, 18). camelCase keys keep working for the ones above.
for key in pairs(ICON_CELLS) do
    if Icons[key] == nil then
        Icons[key] = function(parent, color, size)
            return iconImage(parent, key, color, size)
        end
    end
end

-- Public resolver, for anything that already has a holder to fill.
Icons.build = buildIcon

-- ---------------------------------------------------------------------------
-- value formatting
-- ---------------------------------------------------------------------------

local function roundToStep(value, min, max, step)
    if step and step > 0 then
        value = min + math.floor((value - min) / step + 0.5) * step
    end
    value = math.clamp(value, min, max)
    -- kill floating point dust such as 0.30000000000000004
    return math.floor(value * 1e6 + 0.5) / 1e6
end

local function formatNumber(value, cfg)
    if cfg.Format then
        local ok, formatted = pcall(cfg.Format, value)
        if ok and formatted ~= nil then
            return tostring(formatted)
        end
    end
    local decimals = cfg.Decimals
    if decimals == nil then
        decimals = (cfg.Step and cfg.Step < 1) and 1 or 0
    end
    local text
    if decimals > 0 then
        text = string.format("%." .. tostring(decimals) .. "f", value)
    else
        text = tostring(math.floor(value + 0.5))
    end
    return (cfg.Prefix or "") .. text .. (cfg.Suffix or "")
end

-- ---------------------------------------------------------------------------
-- misc utilities
-- ---------------------------------------------------------------------------

local function copyTable(t)
    local out = {}
    for k, v in pairs(t or {}) do
        out[k] = v
    end
    return out
end

local function findFirst(list, value)
    for _, item in ipairs(list or {}) do
        if item == value then
            return true
        end
    end
    return false
end

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

-- ---------------------------------------------------------------------------
-- Window: internal helpers
-- ---------------------------------------------------------------------------

function Window:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function Window:_fire(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[Veles] callback error: " .. tostring(err))
    end
end

function Window:_toDesign(absolutePosition)
    local scale = self.Scale or 1
    local origin = self.Root.AbsolutePosition
    return Vector2.new(
        (absolutePosition.X - origin.X) / scale,
        (absolutePosition.Y - origin.Y) / scale
    )
end

-- GetMouseLocation is reported in screen space (y=0 is the top of the display,
-- above Roblox's top bar), while GuiObject.AbsolutePosition is reported in the
-- inset-excluded viewport space. Subtracting GuiService:GetGuiInset() is what
-- keeps a dragged slider thumb or color-picker crosshair exactly under the
-- cursor; without it every hit-test is 58px high.
function Window:_toDesignMouse(screenPosition)
    local scale = self.Scale or 1
    local origin = self.Root.AbsolutePosition
    local inset = GuiService:GetGuiInset()
    return Vector2.new(
        (screenPosition.X - inset.X - origin.X) / scale,
        (screenPosition.Y - inset.Y - origin.Y) / scale
    )
end

-- True when a screen-space point (GetMouseLocation space) lies inside a
-- GuiObject. AbsolutePosition is inset-excluded, so the point is shifted by
-- GuiService:GetGuiInset() first. Used to keep popup presses that land on the
-- panel from reaching the dismiss overlay.
function Window:_insideGui(screenPosition, object)
    if not object or not object.Parent then
        return false
    end
    local inset = GuiService:GetGuiInset()
    local x = screenPosition.X - inset.X
    local y = screenPosition.Y - inset.Y
    local p = object.AbsolutePosition
    local s = object.AbsoluteSize
    return x >= p.X and x <= p.X + s.X and y >= p.Y and y <= p.Y + s.Y
end

function Window:_valueChanged(flag, value)
    if not flag then
        return
    end
    self.Flags[flag] = value
    if self.AutoSave then
        self:_scheduleSave()
    end
end

function Window:_registerGradient(g)
    -- Gradients are the base tint of a frosted surface, not an acrylic layer.
    -- Disabling them would leave the white frost frame showing, so they stay
    -- on; acrylic is expressed through surface density, grain and edge light.
    table.insert(self.Gradients, g)
    g.Enabled = true
    return g
end

function Window:_registerShadow(s)
    table.insert(self.Shadows, s)
    s.Visible = true
    return s
end

function Window:_unregisterShadow(s)
    if not s then
        return
    end
    for index = #self.Shadows, 1, -1 do
        if self.Shadows[index] == s then
            table.remove(self.Shadows, index)
        end
    end
    if s.Parent then
        s:Destroy()
    end
end

function Window:_registerSheen(s)
    table.insert(self.Sheens, s)
    s.Visible = self.Acrylic
    return s
end

-- A surface is any frame whose fill should turn slightly see-through while
-- acrylic is enabled. On/off are BackgroundTransparency values, and the entry
-- can be dropped when the surface (usually a popup) is destroyed.
function Window:_registerSurface(obj, transparencyOn, transparencyOff)
    local entry = {
        Object = obj,
        On = transparencyOn,
        Off = transparencyOff or 0,
    }
    table.insert(self.AcrylicSurfaces, entry)
    obj.BackgroundTransparency = self.Acrylic and entry.On or entry.Off
    return entry
end

function Window:_unregisterSurface(entry)
    if not entry then
        return
    end
    for index = #self.AcrylicSurfaces, 1, -1 do
        if self.AcrylicSurfaces[index] == entry then
            table.remove(self.AcrylicSurfaces, index)
        end
    end
end

-- Roblox has no shipped per-panel blur (`UIBlur` exists as a class but does
-- not render yet), so the supplied glass-plate trick is used: a camera-bound
-- Glass plate is stretched into the window's screen-space rectangle, and a
-- near-focus DepthOfFieldEffect blurs the pixels it covers. The DOF lives under
-- Lighting only because post effects must; its focus sits just past the plate,
-- so the blur is confined to the plate and the rest of the screen stays sharp.
-- Nothing outside the window is blurred or dimmed. DOF only renders at high
-- graphics quality in this client, so acrylic raises QualityLevel while on and
-- restores the saved value when it turns off.
local BLUR_PART_SIZE = 0.01
-- The near DOF blur spills about 8px past the glass silhouette. At 1px the
-- spill crossed the window border and blurred the game outside it; at the old
-- 24px the rim itself stayed sharp. 12px keeps the spill inside the window
-- while its 8px fringe still blurs the rim band right up to the border; the
-- glass edge itself stays 12px inside, hidden under the fills.
local BLUR_INSET = 12
local BLUR_INTENSITY = 1
-- The plate also acts as a mirror: a camera-facing glass plane reflects the
-- bright sky behind the player as a broad sheen in the middle of the window.
-- Glass exposes no usable specular control (MaterialVariant rejects
-- BaseMaterial = Glass and EnvironmentSpecularScale does not affect it), so
-- the plane is pitched. At 20 degrees its reflection points at the darker
-- ground behind the player instead of the sunlit horizon. The pitched plane's
-- screen-space preimage is a trapezoid, so a runtime EditableMesh is fitted to
-- the window silhouette every frame: a rounded-rectangle fan whose boundary
-- vertices are placed where the window-edge rays cross the plane. The fan is
-- inset just far enough that the near-blur fringe covers the rim but never
-- crosses the border. Clients without EditableMesh fall back to the old
-- camera-facing rectangular plate (blur works, the sheen stays).
local BLUR_TILT = math.rad(20)
local PLATE_CORNER_SEGMENTS = 8

local function blurPlanePoint(planeOrigin, planeNormal, ray)
    local offset = ray.Origin - planeOrigin
    local numerator = planeNormal.X * offset.X
        + planeNormal.Y * offset.Y
        + planeNormal.Z * offset.Z
    local denominator = planeNormal.X * ray.Direction.X
        + planeNormal.Y * ray.Direction.Y
        + planeNormal.Z * ray.Direction.Z
    return ray.Origin + (-numerator / denominator) * ray.Direction
end

-- A runtime EditableMesh gives the pitched plate an exact screen-space fit:
-- a rounded-rectangle triangle fan whose boundary vertices are moved to
-- wherever the window-edge rays cross the plane. The projection is the whole
-- rounded window silhouette, so the rim is blurred too and nothing outside it
-- is. The mesh is a placeholder here and is fitted by the first update; if
-- EditableMesh is unavailable or unsupported the caller builds the old
-- BlockMesh plate instead.
local function createMeshPlate(camera)
    local service = game:GetService("AssetService")
    if not service
        or type(service.CreateEditableMesh) ~= "function"
        or type(service.CreateMeshPartAsync) ~= "function"
    then
        return nil
    end
    local hasContent = pcall(function()
        return type(Content.fromObject) == "function"
    end)
    if not hasContent then
        return nil
    end
    local made, editable, center, boundary, count = pcall(function()
        local mesh = service:CreateEditableMesh()
        local hub = mesh:AddVertex(Vector3.new(0, 0, 0))
        local total = 4 * (PLATE_CORNER_SEGMENTS + 1)
        local points = {}
        for index = 1, total do
            local angle = (index - 1) / total * math.pi * 2
            points[index] = mesh:AddVertex(
                Vector3.new(math.cos(angle) * 0.1, math.sin(angle) * 0.1, 0)
            )
        end
        for index = 1, total do
            mesh:AddTriangle(hub, points[index], points[index % total + 1])
        end
        return mesh, hub, points, total
    end)
    if not made or not editable then
        return nil
    end
    local built, part = pcall(function()
        return service:CreateMeshPartAsync(Content.fromObject(editable))
    end)
    if not built or not part then
        pcall(function()
            editable:Destroy()
        end)
        return nil
    end
    part.Name = "VelesUIPlate"
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Material = Enum.Material.Glass
    part.Transparency = 1
    pcall(function()
        part.DoubleSided = true
    end)
    part.CFrame = camera.CFrame
    part.Parent = camera
    return {
        Part = part,
        EditableMesh = editable,
        Center = center,
        Boundary = boundary,
        Count = count,
    }
end

function Window:_startBlur()
    if self._blur then
        return
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end

    local state = {}
    local meshPlate = createMeshPlate(camera)
    if meshPlate then
        state.Part = meshPlate.Part
        state.EditableMesh = meshPlate.EditableMesh
        state.Center = meshPlate.Center
        state.Boundary = meshPlate.Boundary
        state.Count = meshPlate.Count
    else
        local part = Instance.new("Part")
        part.Name = "VelesUIPlate"
        part.Size = Vector3.new(BLUR_PART_SIZE, BLUR_PART_SIZE, BLUR_PART_SIZE)
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Material = Enum.Material.Glass
        part.Transparency = 1
        part.CFrame = camera.CFrame
        local mesh = Instance.new("BlockMesh")
        mesh.Parent = part
        part.Parent = camera
        state.Part = part
        state.Mesh = mesh
    end

    local dof = Instance.new("DepthOfFieldEffect")
    dof.Name = "VelesUIBlur"
    dof.FarIntensity = 0
    dof.NearIntensity = BLUR_INTENSITY
    dof.InFocusRadius = 0
    dof.FocusDistance = 0.25 - camera.NearPlaneZ
    dof.Parent = Lighting
    state.Dof = dof

    -- DOF is skipped below the highest quality tiers in this client; raise a
    -- lower setting to Level10 (the tested minimum where the plate blurs) and
    -- restore the saved value when acrylic turns off. Never lower a player who
    -- is already above it.
    local ok, quality = pcall(function()
        return settings().Rendering.QualityLevel
    end)
    if ok then
        state.SavedQuality = quality
        if quality.Value < Enum.QualityLevel.Level10.Value then
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
            end)
        end
    end

    self._blur = state
    state.Connection = RunService.RenderStepped:Connect(function()
        self:_updateBlur()
    end)
    self:_updateBlur()
end

function Window:_updateBlur()
    local state = self._blur
    if not state or self.Destroyed then
        return
    end
    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end

    -- A replaced camera needs the plate back; a destroyed plate (an older
    -- window swept by a reload) must not throw every frame. pcall covers both.
    if state.Part.Parent ~= camera then
        local ok = pcall(function()
            state.Part.Parent = camera
        end)
        if not ok then
            return
        end
    end
    if state.Dof.Parent ~= Lighting then
        pcall(function()
            state.Dof.Parent = Lighting
        end)
    end

    -- The plate stays visible through the close fade so the blur leaves with
    -- the window instead of snapping off first.
    local visible = self.Root.Visible
    state.Dof.Enabled = visible
    state.Part.Transparency = visible and (1 - 1e-7) or 1
    if not visible then
        return
    end

    -- AbsolutePosition is reported relative to the GUI inset even when the
    -- ScreenGui ignores it, so add the inset back before projecting to rays.
    local inset = GuiService:GetGuiInset()
    local position = self.Root.AbsolutePosition + inset
    local size = self.Root.AbsoluteSize
    local x0 = position.X + BLUR_INSET
    local y0 = position.Y + BLUR_INSET
    local x1 = position.X + size.X - BLUR_INSET
    local y1 = position.Y + size.Y - BLUR_INSET
    if x1 <= x0 or y1 <= y0 then
        return
    end

    local nearPlaneZ = camera.NearPlaneZ
    local distance = 0.05 - nearPlaneZ
    if state.EditableMesh and state.Boundary then
        -- Pitched plate with an exact silhouette fit. The plane's screen-space
        -- preimage is a trapezoid, so a rectangle cannot match the window; the
        -- fan boundary is projected from the window's rounded outline instead.
        -- The 12px inset keeps the DOF fringe inside the border while still
        -- blurring the rim band; nothing outside the window is blurred.
        -- Boundary positions only depend on the window rect/scale, FOV,
        -- viewport and plate distance, so they are keyed; the CFrame follows
        -- every frame.
        local cframe = camera.CFrame
            * CFrame.new(0, 0, -distance)
            * CFrame.Angles(BLUR_TILT, 0, 0)
        state.Part.CFrame = cframe
        local viewport = camera.ViewportSize
        local key = string.format(
            "%.2f:%.2f:%.2f:%.2f:%.4f:%.4f:%d:%d",
            x0, y0, x1, y1, distance, camera.FieldOfView, viewport.X, viewport.Y
        )
        if key ~= state.FitKey then
            local origin = cframe.Position
            local normal = cframe.LookVector
            local function edgeAt(sx, sy)
                local ray = camera:ViewportPointToRay(sx, sy, 1)
                local point = cframe:PointToObjectSpace(blurPlanePoint(origin, normal, ray))
                return Vector3.new(point.X, point.Y, 0)
            end
            local radius = math.max(
                0,
                RADIUS_WINDOW * (size.X / DESIGN_W) - BLUR_INSET
            )
            local ok = pcall(function()
                state.EditableMesh:SetPosition(
                    state.Center,
                    edgeAt((x0 + x1) * 0.5, (y0 + y1) * 0.5)
                )
                local index = 1
                local function arc(cx, cy, from, to)
                    for step = 0, PLATE_CORNER_SEGMENTS do
                        local angle = math.rad(
                            from + (to - from) * step / PLATE_CORNER_SEGMENTS
                        )
                        state.EditableMesh:SetPosition(
                            state.Boundary[index],
                            edgeAt(cx + radius * math.cos(angle), cy + radius * math.sin(angle))
                        )
                        index = index + 1
                    end
                end
                arc(x0 + radius, y0 + radius, 180, 270)
                arc(x1 - radius, y0 + radius, 270, 360)
                arc(x1 - radius, y1 - radius, 0, 90)
                arc(x0 + radius, y1 - radius, 90, 180)
            end)
            if ok then
                state.FitKey = key
            end
        end
    else
        -- Fallback: camera-facing rectangle stretched into the window rect.
        -- The blur is identical; the glass sheen is not suppressed on this
        -- path, but it only runs where EditableMesh is unavailable.
        local cframe = camera.CFrame * CFrame.new(0, 0, -distance)
        state.Part.CFrame = cframe
        local normal = cframe.LookVector
        local origin = cframe.Position
        local minX, maxX = math.huge, -math.huge
        local minY, maxY = math.huge, -math.huge
        for _, corner in ipairs({ { x0, y0 }, { x1, y0 }, { x0, y1 }, { x1, y1 } }) do
            local ray = camera:ViewportPointToRay(corner[1], corner[2], 1)
            local denominator = ray.Direction:Dot(normal)
            if denominator ~= 0 then
                local t = (origin - ray.Origin):Dot(normal) / denominator
                local point = cframe:PointToObjectSpace(ray.Origin + ray.Direction * t)
                minX = math.min(minX, point.X)
                maxX = math.max(maxX, point.X)
                minY = math.min(minY, point.Y)
                maxY = math.max(maxY, point.Y)
            end
        end
        if maxX > minX and maxY > minY then
            state.Mesh.Offset = Vector3.new((minX + maxX) / 2, (minY + maxY) / 2, 0)
            state.Mesh.Scale = Vector3.new(
                (maxX - minX) / BLUR_PART_SIZE,
                (maxY - minY) / BLUR_PART_SIZE,
                0
            )
        end
    end
    state.Dof.FocusDistance = 0.25 - nearPlaneZ
end

function Window:_stopBlur()
    local state = self._blur
    if not state then
        return
    end
    self._blur = nil
    if state.Connection then
        state.Connection:Disconnect()
    end
    if state.Dof then
        state.Dof:Destroy()
    end
    -- Destroy the part before its mesh source so the renderer never sees a
    -- live MeshPart pointing at a destroyed EditableMesh.
    if state.Part then
        state.Part:Destroy()
    end
    if state.EditableMesh then
        pcall(function()
            state.EditableMesh:Destroy()
        end)
    end
    if state.SavedQuality then
        pcall(function()
            settings().Rendering.QualityLevel = state.SavedQuality
        end)
    end
end

function Window:SetAcrylic(enabled)
    self.Acrylic = enabled ~= false
    for _, s in ipairs(self.Sheens) do
        if s and s.Parent then
            s.Visible = self.Acrylic
        end
    end
    for _, entry in ipairs(self.AcrylicSurfaces) do
        if entry.Object and entry.Object.Parent then
            entry.Object.BackgroundTransparency = self.Acrylic and entry.On or entry.Off
        end
    end
    if self.Acrylic then
        self:_startBlur()
    else
        self:_stopBlur()
    end
end

-- Every property animates through here. One tween per object/property, so a
-- new value always replaces the old tween instead of racing it — that is what
-- keeps fast hover in/out from stuttering. Each property gets its own tween so
-- cancelling one never freezes another mid-flight.
function Window:_tween(obj, info, properties)
    if not self.Animations then
        for key, value in next, properties do
            obj[key] = value
        end
        return
    end
    local slots = self._tweenSlots[obj]
    if not slots then
        slots = {}
        self._tweenSlots[obj] = slots
    end
    for key, value in next, properties do
        local previous = slots[key]
        if previous then
            previous:Cancel()
        end
        local tween = TweenService:Create(obj, info, { [key] = value })
        slots[key] = tween
        tween.Completed:Connect(function()
            if slots[key] ~= tween then
                return
            end
            slots[key] = nil
            if next(slots) == nil then
                self._tweenSlots[obj] = nil
            end
        end)
        tween:Play()
    end
end

-- Cancels any in-flight tween on specific properties. Drag handlers call this
-- before writing Size/Position directly, otherwise a programmatic Slide tween
-- keeps overwriting the direct value for its remaining duration and the thumb
-- jitters for a few frames.
function Window:_stopTweens(obj, keys)
    local slots = self._tweenSlots[obj]
    if not slots then
        return
    end
    for _, key in ipairs(keys) do
        local tween = slots[key]
        if tween then
            tween:Cancel()
            slots[key] = nil
        end
    end
    if next(slots) == nil then
        self._tweenSlots[obj] = nil
    end
end

-- Shared motion entry point. Pass an ANIM name ("Hover", "Tab", ...) or a
-- numeric duration. Ease-out only, so nothing overshoots. Short feedback uses
-- Cubic; sliders use Sine (the gentlest curve, so the travel reads as a glide
-- instead of a snap with a long tail); everything else uses Quint.
function Window:_anim(obj, properties, kind)
    local duration = type(kind) == "number" and kind or (ANIM[kind or "Hover"] or ANIM.Hover)
    local style = Enum.EasingStyle.Quint
    if kind == "Hover" then
        style = Enum.EasingStyle.Cubic
    elseif kind == "Slide" then
        style = Enum.EasingStyle.Sine
    end
    self:_tween(obj, TweenInfo.new(duration, style, Enum.EasingDirection.Out), properties)
end

function Window:_hover(obj, transparency, duration)
    self:_anim(obj, { BackgroundTransparency = transparency }, duration or "Hover")
end

-- Hover that survives child buttons. Roblox fires MouseLeave on a parent when
-- the pointer moves onto an Active child (a track, a value box), so a plain
-- enter/leave pair dims the control exactly while the user is using it. Leaving
-- is only accepted after a short delay and a real bounds test.
function Window:_hoverRegion(row, onEnter, onLeave)
    local token = 0
    local function pointerInside()
        local m = self:_toDesignMouse(UserInputService:GetMouseLocation())
        local p = self:_toDesign(row.AbsolutePosition)
        local s = row.AbsoluteSize / (self.Scale or 1)
        return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
    end
    local function enter()
        token += 1
        onEnter()
    end
    local function leave()
        token += 1
        local mine = token
        task.delay(0.03, function()
            if mine ~= token or not row.Parent then
                return
            end
            if pointerInside() then
                return
            end
            onLeave()
        end)
    end
    row.MouseEnter:Connect(enter)
    row.MouseLeave:Connect(leave)
    for _, obj in ipairs(row:GetDescendants()) do
        if obj:IsA("GuiObject") then
            obj.MouseEnter:Connect(enter)
            obj.MouseLeave:Connect(leave)
        end
    end
end

-- One wiring for every clickable wash surface. Press is deliberately not
-- animated: a container that brightens and then fades on every click reads as a
-- flicker, especially on a dark panel. The wash tracks hover only; the control
-- itself carries the click feedback (knob slides, slider moves, menu opens).
-- `target` lets the handlers live on a container while the wash animates a
-- child layer.
function Window:_pressable(source, rest, hover, target)
    local obj = target or source
    source.MouseEnter:Connect(function()
        self:_anim(obj, { BackgroundTransparency = hover }, "Hover")
    end)
    source.MouseLeave:Connect(function()
        self:_anim(obj, { BackgroundTransparency = rest }, "Hover")
    end)
end

-- Focus ring: the shared 1px stroke turns accent while a field is active.
function Window:_focus(obj, active)
    local border = obj and obj:FindFirstChildOfClass("UIStroke")
    if not border then
        return
    end
    self:_anim(border, {
        Color = active and self.Theme.Accent or Color3.new(1, 1, 1),
        Transparency = active and 0.25 or BORDER_TRANSPARENCY,
    }, "Hover")
end

-- Tooltips: labels stay quiet, explanations arrive after 0.4s, and exactly one
-- tooltip object is reused. A ticket is bumped on every hover/leave/dismiss so
-- a delayed show can only fire while the pointer is still over its owner.
function Window:_ensureTooltip()
    if self._tipFrame and self._tipFrame.Parent then
        return self._tipFrame
    end
    local frame = new("Frame", {
        Name = "Tooltip",
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(80, 26),
        BackgroundColor3 = self.Theme.Tooltip,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 310,
    }, self.TooltipLayer)
    corner(frame, RADIUS_CONTROL)
    self._tipGrain = glassGrain(frame, 310, 1, 180, RADIUS_CONTROL)
    local border = hairline(frame, 1)
    border.Name = "TipBorder"
    local body = label(frame, "", 12, self.Theme.Text, FONT)
    body.Name = "TipText"
    body.Position = UDim2.fromOffset(10, 0)
    body.Size = UDim2.new(1, -20, 1, 0)
    body.TextWrapped = true
    body.TextTransparency = 1
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.ZIndex = 311
    self._tipFrame = frame
    self._tipBorder = border
    self._tipText = body
    return frame
end

-- Pointer is inside the object's real (scaled) bounds. Used by the delayed
-- show and by the heartbeat safety net, so a tooltip cannot outlive a missed
-- MouseLeave (drag, focus loss, programmatic close).
function Window:_pointerOver(obj)
    if not obj or not obj.Parent then
        return false
    end
    local m = self:_toDesignMouse(UserInputService:GetMouseLocation())
    local p = self:_toDesign(obj.AbsolutePosition)
    local s = obj.AbsoluteSize / (self.Scale or 1)
    return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
end

function Window:_dismissTooltip()
    self._tipToken = (self._tipToken or 0) + 1
    self._tipOwner = nil
    local frame = self._tipFrame
    if not frame or not frame.Parent or not frame.Visible then
        return
    end
    local token = self._tipToken
    local info = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    if self.Animations then
        self:_tween(frame, info, { BackgroundTransparency = 1 })
        if self._tipBorder then
            self:_tween(self._tipBorder, info, { Transparency = 1 })
        end
        if self._tipText then
            self:_tween(self._tipText, info, { TextTransparency = 1 })
        end
        if self._tipGrain then
            self:_tween(self._tipGrain, info, { ImageTransparency = 1 })
        end
    else
        frame.BackgroundTransparency = 1
        if self._tipBorder then
            self._tipBorder.Transparency = 1
        end
        if self._tipText then
            self._tipText.TextTransparency = 1
        end
        if self._tipGrain then
            self._tipGrain.ImageTransparency = 1
        end
    end
    task.delay(0.12, function()
        if token == self._tipToken and frame.Parent then
            frame.Visible = false
        end
    end)
end

-- Fades the shared tooltip in under an anchor. `owner` is the hover target used
-- by the safety check; when omitted the anchor doubles as the owner.
function Window:_presentTooltip(text, anchor, owner)
    if self.Destroyed or self.Hidden or not self.TooltipLayer or not text or text == "" then
        return nil
    end
    self:_dismissTooltip()
    text = tostring(text)
    local textWidth = math.clamp(
        math.ceil(TextService:GetTextSize(text, 12, FONT, Vector2.new(1000, 1000)).X) + 4,
        40,
        260
    )
    local measured = TextService:GetTextSize(text, 12, FONT, Vector2.new(textWidth, 1000))
    local width = textWidth + 20
    local height = math.max(26, math.ceil(measured.Y) + 12)

    local a = anchor
    local pos = a and self:_toDesign(a.AbsolutePosition) or Vector2.zero
    local scale = self.Scale or 1
    local x = math.clamp(pos.X, 8, DESIGN_W - width - 8)
    local y = a and pos.Y + (a.AbsoluteSize.Y / scale) + 6 or 8
    if a and y + height > DESIGN_H - 8 then
        y = pos.Y - height - 6
    end
    y = math.clamp(y, 8, DESIGN_H - height - 8)

    local frame = self:_ensureTooltip()
    local border, body = self._tipBorder, self._tipText
    frame.Size = UDim2.fromOffset(width, height)
    frame.Position = UDim2.fromOffset(x, y + 4)
    frame.BackgroundTransparency = 1
    frame.Visible = true
    body.Text = text
    body.TextTransparency = 1
    border.Transparency = 1
    if self._tipGrain then
        self._tipGrain.ImageTransparency = 1
    end

    self._tipToken = (self._tipToken or 0) + 1
    self._tipOwner = owner or a
    self._tipShownAt = os.clock()
    if self.Animations then
        local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        self:_tween(frame, info, {
            Position = UDim2.fromOffset(x, y),
            BackgroundTransparency = 0.1,
        })
        self:_tween(border, info, { Transparency = 0.9 })
        self:_tween(body, info, { TextTransparency = 0 })
        if self._tipGrain then
            self:_tween(self._tipGrain, info, { ImageTransparency = 0.94 })
        end
    else
        frame.Position = UDim2.fromOffset(x, y)
        frame.BackgroundTransparency = 0.1
        border.Transparency = 0.9
        body.TextTransparency = 0
        if self._tipGrain then
            self._tipGrain.ImageTransparency = 0.94
        end
    end
    return frame
end

function Window:_tooltip(target, text, anchor)
    if not text or text == "" or not target then
        return
    end
    text = tostring(text)
    target.MouseEnter:Connect(function()
        self._tipToken = (self._tipToken or 0) + 1
        local mine = self._tipToken
        task.delay(0.4, function()
            if mine ~= self._tipToken or self.Destroyed or self.Hidden then
                return
            end
            if not target.Parent or not self:_pointerOver(target) then
                return
            end
            self:_presentTooltip(text, anchor or target, target)
        end)
    end)
    target.MouseLeave:Connect(function()
        self:_dismissTooltip()
    end)
end

function Window:_turnChevron(chev, up)
    if chev and chev.Parent then
        self:_anim(chev, { Rotation = up and 180 or 0 }, "Hover")
    end
end

function Window:Center()
    self.Root.AnchorPoint = Vector2.new(0.5, 0.5)
    self.Root.Position = UDim2.fromScale(0.5, 0.5)
end

function Window:GetFlag(flag)
    return self.Flags[flag]
end

function Window:SetFlag(flag, value)
    local control = self.Controls[flag]
    if control and control.Set then
        control.Set(value)
    else
        self.Flags[flag] = value
    end
end

function Window:_registerSearch(tab, section, text)
    table.insert(self.SearchItems, {
        Name = text,
        Tab = tab,
        Section = section,
    })
end

-- ---------------------------------------------------------------------------
-- Window: construction
-- ---------------------------------------------------------------------------

function Window.new(options)
    options = options or {}

    local previous = getgenv().VelesUI
    if type(previous) == "table" and type(previous.Destroy) == "function" then
        pcall(function()
            previous:Destroy()
        end)
    end

    local self = setmetatable({}, Window)
    self.Options = options
    self.Theme = copyTable(Theme)
    if typeof(options.Accent) == "Color3" then
        local accent = options.Accent
        -- Keep thin icon strokes reading at the same weight as the solid fill.
        local icon = Color3.new(
            math.clamp(accent.R + 0.06, 0, 1),
            math.clamp(accent.G + 0.08, 0, 1),
            math.clamp(accent.B + 0.08, 0, 1)
        )
        self.Theme.Accent = accent
        self.Theme.AccentIcon = icon
        Theme.Accent = accent
        Theme.AccentIcon = icon
    end

    self.ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
    self.ConfigName = options.Config or options.ConfigName or "Default"
    self.ConfigFolder = options.ConfigFolder

    self.Flags = {}
    self.Controls = {}
    self.Popups = {}
    self.Tabs = {}
    self.NavRows = {}
    self.NavHeadings = {}
    self.NavSignature = nil
    self._dotGroups = {}
    self.SearchItems = {}
    self.Connections = {}
    self.AutoSave = options.AutoSave == true
    self.Hidden = true
    self.Destroyed = false
    self.Scale = 1
    -- The reference menu is a flat opaque sheet with the game untouched around
    -- it. Acrylic (real backdrop blur + translucent fills) is opt-in; off by
    -- default.
    self.Acrylic = options.Acrylic == true
    self.Animations = options.Animations ~= false
    self.Gradients = {}
    self.Shadows = {}
    self.Sheens = {}
    self.AcrylicSurfaces = {}
    -- One live tween per object/property pair (weak keys, so destroyed objects
    -- are collectable). Without this, a fast hover in/out leaves two tweens
    -- writing the same property on alternate frames and the value stutters.
    self._tweenSlots = setmetatable({}, { __mode = "k" })

    local T = self.Theme

    local parent = game:GetService("CoreGui")
    if type(getgenv().gethui) == "function" then
        local ok, hidden = pcall(getgenv().gethui)
        if ok and hidden then
            parent = hidden
        end
    end

    self.Gui = new("ScreenGui", {
        Name = "VelesUI",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999999,
    }, parent)
    getgenv().VelesUI = self

    -- Remove leftovers from failed or replaced builds: the old whole-screen
    -- BlurEffect, old experimental Glass plates, and a previous acrylic
    -- DOF/plate pair that would otherwise stack on the new one.
    local oldBlur = Lighting:FindFirstChild("VelesFrost")
    if oldBlur then
        oldBlur:Destroy()
    end
    local oldUiBlur = Lighting:FindFirstChild("VelesUIBlur")
    if oldUiBlur then
        oldUiBlur:Destroy()
    end
    local function sweepPlates(container)
        for _, obj in ipairs(container:GetChildren()) do
            if obj.Name == "VelesGlassPlate" or obj.Name == "VelesGlassPart"
                or obj.Name == "VelesUIPlate"
                or string.sub(obj.Name, 1, 16) == "VelesGlassLayer" then
                obj:Destroy()
            end
        end
    end
    sweepPlates(Workspace)
    if Workspace.CurrentCamera then
        sweepPlates(Workspace.CurrentCamera)
    end

    -- Sweep orphaned copies left behind by failed or replaced builds. Without
    -- this a crashed reload stacks a second window on top of the new one.
    local function sweep(container)
        if not container then
            return
        end
        local ok, descendants = pcall(function()
            return container:GetDescendants()
        end)
        if not ok then
            return
        end
        for _, obj in ipairs(descendants) do
            if obj ~= self.Gui and obj:IsA("ScreenGui") and obj.Name == "VelesUI" then
                pcall(function()
                    obj:Destroy()
                end)
            end
        end
    end
    sweep(parent)
    local coreGui = game:GetService("CoreGui")
    if coreGui ~= parent then
        sweep(coreGui)
    end

    self.Root = new("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(DESIGN_W, DESIGN_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, self.Gui)

    -- Acrylic is a real engine blur plus translucent fills. The soft shadow
    -- below is the only thing painted outside the sheet; it is a local drop
    -- shadow, not a full-screen dimming mask.
    self.ScaleObj = new("UIScale", { Scale = 1 }, self.Root)

    -- Soft shadow around the sheet. It lives under Root rather than the window
    -- Frame because the Frame clips its descendants, and the CanvasGroup is the
    -- size of the window rectangle. Show/Hide fade these layers alongside the
    -- sheet. Six overlapping rings of a few percent each give a smooth falloff
    -- (about 27% black at the edge down to 0 over ~40px) instead of the visible
    -- stepped outline a single pair of layers leaves on bright floors.
    self.WindowShadows = {}
    self.WindowShadowOn = {}
    for index, spec in ipairs({
        { Expand = 4, OffsetY = 1, Transparency = 0.920 },
        { Expand = 9, OffsetY = 3, Transparency = 0.935 },
        { Expand = 15, OffsetY = 4, Transparency = 0.945 },
        { Expand = 22, OffsetY = 6, Transparency = 0.955 },
        { Expand = 30, OffsetY = 8, Transparency = 0.965 },
        { Expand = 40, OffsetY = 10, Transparency = 0.975 },
    }) do
        local shade = new("Frame", {
            Name = "WindowShadow" .. index,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, spec.OffsetY),
            Size = UDim2.new(1, spec.Expand * 2, 1, spec.Expand * 2),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 1,
        }, self.Root)
        corner(shade, RADIUS_WINDOW + spec.Expand)
        table.insert(self.WindowShadows, shade)
        table.insert(self.WindowShadowOn, spec.Transparency)
    end

    -- The window is a flat sheet with a 1px hairline. The drop shadow lifts it
    -- off the scene; popups and toasts keep their own smaller shadows.
    self.Fade = new("CanvasGroup", {
        Name = "Fade",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 2,
        GroupTransparency = self.Animations and 1 or 0,
    }, self.Root)

    self.Frame = new("Frame", {
        Name = "Window",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = T.Window,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, self.Fade)
    corner(self.Frame, RADIUS_WINDOW)
    hairline(self.Frame, 0.92)
    -- The window base is only a light outer glaze. The sidebar and content
    -- sheet stack on top of it, so their own density controls how much of the
    -- world shows through in each region.
    -- 0.90 instead of 0.92 lets ~25% more of the glass-plate blur read
    -- through every translucent sheet without changing the tint.
    local frameFrost, frameGradient = frosted(self.Frame, T.WindowTop, T.WindowBottom, RADIUS_WINDOW, 2, nil, 0.90)
    table.insert(self.Gradients, frameGradient)
    glassGrain(frameFrost, 2, 0.97, 300, RADIUS_WINDOW)
    self:_registerSurface(frameFrost, 0.90, 0)

    self:_registerSheen(matteFinish(self.Frame, 5, {
        Inset = RADIUS_WINDOW + 4,
        Strength = 0.9,
        Bottom = true,
    }))

    -- hidden-state reopen badge
    self.Badge = new("TextButton", {
        Name = "Reopen",
        Position = UDim2.fromOffset(14, 14),
        Size = UDim2.fromOffset(46, 46),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 999999,
    }, self.Gui)
    local badgeLogo = Icons.logo(self.Badge, 46, options.Logo or "VL")
    badgeLogo.Position = UDim2.fromOffset(0, 0)
    self.Badge.MouseButton1Click:Connect(function()
        self:Show()
    end)

    -- sidebar -------------------------------------------------------------
    self.Sidebar = new("Frame", {
        Name = "Sidebar",
        Size = UDim2.fromOffset(SIDEBAR_W, DESIGN_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 3,
    }, self.Frame)
    -- The rail is the same window surface; selection and spacing carry the
    -- structure instead of a divider line. Its fill is 5 points more
    -- transparent than the page (13% vs 8%) so the rail and content stay at
    -- the 5% tint/transparency limit. The fill overshoots the right edge by
    -- one radius and is clipped back to a square seam, while its left corners
    -- keep the window radius so the outer silhouette stays rounded.
    local sidebarFrost, sidebarGradient = frosted(self.Sidebar, T.Sidebar, T.Sidebar, RADIUS_WINDOW, 2, nil, 0.13)
    sidebarFrost.Size = UDim2.fromOffset(SIDEBAR_W + RADIUS_WINDOW, DESIGN_H)
    table.insert(self.Gradients, sidebarGradient)
    self:_registerSurface(sidebarFrost, 0.13, 0)
    glassGrain(sidebarFrost, 2, 0.985, 300, RADIUS_WINDOW)

    self:_registerSheen(matteFinish(self.Sidebar, 4, {
        Inset = 10,
        Strength = 0.8,
        Bottom = true,
    }))

    -- No seam line: the rail and the page are separated by spacing, not a rule.

    local headerDrag = new("TextButton", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(SIDEBAR_W, 82),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, self.Sidebar)
    headerDrag.MouseButton1Down:Connect(function()
        self:_beginDrag()
    end)

    local headerLogo = Icons.logo(self.Sidebar, 38, options.Logo or "VL")
    headerLogo.Position = UDim2.fromOffset(16, 14)
    headerLogo.ZIndex = 5

    if options.ShowHeaderText ~= false then
        local headerTitle = label(self.Sidebar, options.Title or "Veles", 19, T.TextBright, FONT_MEDIUM)
        headerTitle.Position = UDim2.fromOffset(66, 12)
        headerTitle.Size = UDim2.fromOffset(135, 24)
        headerTitle.ZIndex = 5

        local headerSub = label(self.Sidebar, options.Subtitle or "Utility Suite", 11, T.HeaderSub, FONT)
        headerSub.Position = UDim2.fromOffset(66, 38)
        headerSub.Size = UDim2.fromOffset(132, 14)
        headerSub.ZIndex = 5
    end

    self.NavFrame = new("ScrollingFrame", {
        Name = "Navigation",
        Position = UDim2.fromOffset(0, NAV_TOP),
        Size = UDim2.fromOffset(SIDEBAR_W, DESIGN_H - NAV_TOP - NAV_FOOTER),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Scrollbar,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.fromOffset(0, 0),
        ZIndex = 4,
    }, self.Sidebar)

    -- Faint rule above the pinned user block.
    new("Frame", {
        Name = "FooterRule",
        Position = UDim2.fromOffset(14, DESIGN_H - 16 - 52 - 9),
        Size = UDim2.new(1, -28, 0, 1),
        BackgroundColor3 = T.White,
        BackgroundTransparency = OVERLAY_DIVIDER,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, self.Sidebar)

    local footer = new("TextButton", {
        Name = "Footer",
        Position = UDim2.fromOffset(8, DESIGN_H - 16 - 52),
        Size = UDim2.fromOffset(197, 52),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, self.Sidebar)
    local footerHover = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = T.White,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, footer)
    corner(footerHover, RADIUS_CONTROL)
    self:_pressable(footer, 1, 0.94, footerHover)

    local footerLogo = Icons.logo(footer, 34, options.Logo or "VL")
    footerLogo.Position = UDim2.fromOffset(8, 9)
    footerLogo.ZIndex = 6
    local footerName = label(footer, options.FooterTitle or options.Title or "Veles", 16, T.TextBright, FONT_MEDIUM)
    footerName.Position = UDim2.fromOffset(54, 6)
    footerName.Size = UDim2.fromOffset(116, 20)
    footerName.ZIndex = 6
    local footerSub = label(footer, options.FooterSubtitle or "Preferences", 11, T.FooterSub, FONT)
    footerSub.Position = UDim2.fromOffset(54, 26)
    footerSub.Size = UDim2.fromOffset(100, 16)
    footerSub.ZIndex = 6
    local footerChevron = chevron(footer, 11, T.TextMuted, "right", 1.6)
    footerChevron.Position = UDim2.fromOffset(178, 21)
    footerChevron.ZIndex = 6
    footer.MouseEnter:Connect(function()
        self:_anim(footerChevron, { Position = UDim2.fromOffset(181, 21) }, "Hover")
    end)
    footer.MouseLeave:Connect(function()
        self:_anim(footerChevron, { Position = UDim2.fromOffset(178, 21) }, "Hover")
    end)
    footer.MouseButton1Click:Connect(function()
        self:_openSettingsPanel()
    end)

    -- main area -----------------------------------------------------------
    self.Main = new("Frame", {
        Name = "Main",
        Position = UDim2.fromOffset(SIDEBAR_W, 0),
        Size = UDim2.fromOffset(PAGE_W, DESIGN_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 3,
    }, self.Frame)

    -- The page sheet is the window surface; no decorative glow or top shade.
    -- It overshoots its left edge so the clip squares the inner seam while the
    -- right corners keep the window radius.
    local contentFrost, contentGradient = frosted(self.Main, T.ContentTop, T.ContentBottom, RADIUS_WINDOW, 2, nil, 0.08)
    contentFrost.Position = UDim2.fromOffset(-RADIUS_WINDOW, 0)
    contentFrost.Size = UDim2.fromOffset(PAGE_W + RADIUS_WINDOW, DESIGN_H)
    table.insert(self.Gradients, contentGradient)
    self:_registerSurface(contentFrost, 0.08, 0)
    glassGrain(contentFrost, 2, 0.985, 300, RADIUS_WINDOW)

    -- 1px seam between the rail and the page (white 4%). It stops short of the
    -- rounded window corners so it never crosses the silhouette.
    new("Frame", {
        Name = "SidebarSeam",
        Position = UDim2.fromOffset(0, RADIUS_WINDOW),
        Size = UDim2.new(0, 1, 1, -RADIUS_WINDOW * 2),
        BackgroundColor3 = T.White,
        BackgroundTransparency = 0.96,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, self.Main)

    self:_registerSheen(matteFinish(self.Main, 5, {
        Inset = 8,
        Strength = 0.7,
        Top = false,
        Bottom = true,
    }))

    self.Topbar = new("Frame", {
        Name = "Topbar",
        Size = UDim2.fromOffset(PAGE_W, TOPBAR_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, self.Main)

    local topbarDrag = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 3,
    }, self.Topbar)
    topbarDrag.MouseButton1Down:Connect(function()
        self:_beginDrag()
    end)

    -- No rule under the top bar; the controls and spacing define it.
    self.Page = new("ScrollingFrame", {
        Name = "Page",
        Position = UDim2.fromOffset(0, TOPBAR_H),
        Size = UDim2.fromOffset(PAGE_W, PAGE_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = true,
        CanvasSize = UDim2.fromOffset(PAGE_W, PAGE_H),
        ZIndex = 3,
    }, self.Main)
    self.Page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        self:_dismissTooltip()
        self:_closeMenu()
        self:_closeOptionPanel()
    end)

    -- top bar controls
    self.ConfigPill = new("TextButton", {
        Name = "Config",
        Position = UDim2.fromOffset(12, 16),
        Size = UDim2.fromOffset(200, 36),
        BackgroundColor3 = T.White,
        BackgroundTransparency = OVERLAY_INPUT,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, self.Topbar)
    corner(self.ConfigPill, RADIUS_CONTROL)
    hairline(self.ConfigPill, 0.97)
    local function pillHover(pill)
        pill.MouseEnter:Connect(function()
            self:_anim(pill, { BackgroundTransparency = OVERLAY_INPUT_HOVER }, "Hover")
        end)
        pill.MouseLeave:Connect(function()
            self:_anim(pill, { BackgroundTransparency = OVERLAY_INPUT }, "Hover")
        end)
    end
    pillHover(self.ConfigPill)
    local configIcon = Icons.save(self.ConfigPill, T.TopbarText, 14)
    configIcon.Position = UDim2.fromOffset(12, 11)
    configIcon.ZIndex = 6
    -- Thin separator between the save glyph and the config name.
    new("Frame", {
        Position = UDim2.fromOffset(32, 11),
        Size = UDim2.fromOffset(1, 14),
        BackgroundColor3 = T.White,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, self.ConfigPill)
    local configClip = new("Frame", {
        Position = UDim2.fromOffset(40, 0),
        Size = UDim2.fromOffset(128, 36),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 6,
    }, self.ConfigPill)
    self.ConfigLabel = label(configClip, self.ConfigName, 16, T.TopbarText, FONT)
    self.ConfigLabel.Position = UDim2.fromOffset(0, 0)
    self.ConfigLabel.Size = UDim2.fromOffset(128, 36)
    self.ConfigLabel.ZIndex = 6
    self.ConfigChevron = chevron(self.ConfigPill, 10, T.TextMuted, "down", 1.6)
    self.ConfigChevron.Position = UDim2.fromOffset(176, 13)
    self.ConfigChevron.ZIndex = 6
    self.ConfigPill.MouseButton1Click:Connect(function()
        self:_openConfigMenu()
    end)

    self.SearchButton = new("TextButton", {
        Name = "Search",
        Position = UDim2.fromOffset(PAGE_W - 44, 20),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = T.White,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, self.Topbar)
    corner(self.SearchButton, RADIUS_CONTROL)
    local searchIcon = Icons.search(self.SearchButton, T.TextMuted, 17)
    searchIcon.Position = UDim2.fromOffset(5.5, 5.5)
    searchIcon.ZIndex = 6
    self:_pressable(self.SearchButton, 1, 0.94)
    self.SearchButton.MouseButton1Click:Connect(function()
        self:_openSearch()
    end)

    self.PopupLayer = new("Frame", {
        Name = "Popups",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 200,
    }, self.Frame)

    self.TooltipLayer = new("Frame", {
        Name = "Tooltips",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 300,
    }, self.Frame)

    -- Safety net: if a MouseLeave is ever missed (drag, focus change, the
    -- window closing underneath the pointer), the shared tooltip hides as soon
    -- as the cursor is outside its owner instead of sticking to the screen.
    self:_connect(RunService.Heartbeat, function()
        if not self._tipOwner or not self._tipFrame or not self._tipFrame.Visible then
            return
        end
        local now = os.clock()
        if now - (self._tipGuardAt or 0) < 0.15 then
            return
        end
        self._tipGuardAt = now
        if now - (self._tipShownAt or 0) < 0.2 then
            return
        end
        if not self:_pointerOver(self._tipOwner) then
            self:_dismissTooltip()
        end
    end)

    -- Anchored to the content area's bottom-right, not the window's left edge:
    -- PAGE_W is measured from the sidebar, so the sidebar width has to be added
    -- or every toast lands over the middle of the page. Toasts stack upward from
    -- the bottom, over the empty part of the page, so they never cover a row.
    -- 250 keeps toasts above open menus (200) but below tooltips (300).
    self.NotifyLayer = new("Frame", {
        Name = "Notifications",
        Position = UDim2.fromOffset(SIDEBAR_W + PAGE_W - 16 - 280, 0),
        Size = UDim2.fromOffset(280, DESIGN_H - 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 250,
    }, self.Frame)
    new("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
    }, self.NotifyLayer)

    self:SetAcrylic(self.Acrylic)
    self:_updateScale()
    self:_bindInput()
    self:_bindScaleWatcher()

    -- Losing focus skips MouseLeave. Reset transient hover affordances so the
    -- dots and tooltip never stay on screen after alt-tab or a click-away.
    self:_connect(UserInputService.WindowFocusReleased, function()
        self:_hideAllDots()
        self:_dismissTooltip()
    end)

    if self.Animations then
        task.defer(function()
            if not self.Destroyed then
                self:Show()
            end
        end)
    else
        self:Show()
    end

    return self
end

-- ---------------------------------------------------------------------------
-- Window: scale, position, dragging, visibility
-- ---------------------------------------------------------------------------

function Window:_viewport()
    local camera = Workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(1920, 1080)
end

-- True top-left of the rendered window. Root.AbsolutePosition sits 58px above
-- this because it excludes the topbar inset, so positions must be derived from
-- Position/AnchorPoint/size instead of being copied back from AbsolutePosition.
function Window:_windowPosition()
    local viewport = self:_viewport()
    local size = self.Root.AbsoluteSize
    local position = self.Root.Position
    local anchor = self.Root.AnchorPoint
    return Vector2.new(
        position.X.Scale * viewport.X + position.X.Offset - size.X * anchor.X,
        position.Y.Scale * viewport.Y + position.Y.Offset - size.Y * anchor.Y
    )
end

function Window:_updateScale()
    local viewport = self:_viewport()
    local fit = math.min(
        (viewport.X - 24) / DESIGN_W,
        (viewport.Y - 24) / DESIGN_H
    )
    local requested = self.Options.Scale
    local scale
    if type(requested) == "number" then
        scale = requested
    elseif requested == "fit" then
        scale = fit
    else
        scale = math.min(1, fit)
    end
    scale = math.max(0.4, scale)
    self.Scale = scale
    self.ScaleObj.Scale = scale
    task.defer(function()
        if not self.Destroyed then
            self:_clampWindow()
        end
    end)
end

function Window:_setWindowPosition(position)
    local viewport = self:_viewport()
    local size = self.Root.AbsoluteSize
    local maxX = math.max(0, viewport.X - size.X)
    local maxY = math.max(0, viewport.Y - size.Y)
    local x = math.clamp(position.X, 0, maxX)
    local y = math.clamp(position.Y, 0, maxY)
    self.Root.AnchorPoint = Vector2.new(0, 0)
    self.Root.Position = UDim2.fromOffset(x, y)
end

function Window:_clampWindow()
    local viewport = self:_viewport()
    local position = self:_windowPosition()
    local size = self.Root.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then
        return
    end
    local inside = position.X >= 0
        and position.Y >= 0
        and position.X + size.X <= viewport.X
        and position.Y + size.Y <= viewport.Y
    if not inside then
        self:_setWindowPosition(Vector2.new(position.X, position.Y))
    end
end

function Window:_beginDrag()
    if self.Destroyed then
        return
    end
    local position = self:_windowPosition()
    self.Drag = {
        startMouse = UserInputService:GetMouseLocation(),
        startPosition = Vector2.new(position.X, position.Y),
    }
    self.Root.AnchorPoint = Vector2.new(0, 0)
    self.Root.Position = UDim2.fromOffset(position.X, position.Y)
    self:_dismissTooltip()
    self:_closeMenu()
    self:_closeSearch()
    self:_closeOptionPanel()
end

function Window:_bindInput()
    self:_connect(UserInputService.InputChanged, function(input)
        if not self.Drag then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local mouse = UserInputService:GetMouseLocation()
            local delta = mouse - self.Drag.startMouse
            self:_setWindowPosition(self.Drag.startPosition + delta)
        end
    end)

    self:_connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            self.Drag = nil
        end
    end)

    self:_connect(UserInputService.InputBegan, function(input)
        self:_dismissTooltip()
        if input.KeyCode == self.ToggleKey then
            if UserInputService:GetFocusedTextBox() then
                return
            end
            self:Toggle()
        end
    end)
end

function Window:_bindScaleWatcher()
    local lastViewport = self:_viewport()
    local lastCheck = 0
    self:_connect(RunService.Heartbeat, function()
        local now = os.clock()
        if now - lastCheck < 0.5 then
            return
        end
        lastCheck = now
        local viewport = self:_viewport()
        if viewport ~= lastViewport then
            lastViewport = viewport
            self:_updateScale()
        end
    end)
end

function Window:Show()
    if self.Destroyed then
        return
    end
    self:_dismissTooltip()
    self:_hideAllDots()
    self.HideToken = (self.HideToken or 0) + 1
    self.Hidden = false
    self.Root.Visible = true
    self.Badge.Visible = false
    if self.Animations then
        self.Fade.GroupTransparency = 1
        self:_tween(self.Fade, TweenInfo.new(ANIM.Open, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            GroupTransparency = 0,
        })
        for index, shade in ipairs(self.WindowShadows) do
            shade.BackgroundTransparency = 1
            self:_tween(shade, TweenInfo.new(ANIM.Open, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = self.WindowShadowOn[index],
            })
        end
        task.delay(0.18, function()
            if self.Destroyed or self.Hidden then
                return
            end
            self:_staggerCards()
        end)
    else
        self.Fade.GroupTransparency = 0
        for index, shade in ipairs(self.WindowShadows) do
            shade.BackgroundTransparency = self.WindowShadowOn[index]
        end
        self.ScaleObj.Scale = self.Scale
    end
end

-- Cards settle in one after another, 40ms apart, each sliding up a few px.
function Window:_staggerCards()
    local tab = self.SelectedTab
    if not self.Animations or not tab or not tab.Sections then
        return
    end
    -- Snap to the canonical layout first so the targets are never stale.
    tab:_reflow()
    for index, section in ipairs(tab.Sections) do
        local card = section.Frame
        if card and card.Parent then
            local target = card.Position
            local start = target + UDim2.fromOffset(0, 6)
            card.Position = start
            task.delay((index - 1) * ANIM.Stagger, function()
                if self.Destroyed or self.Hidden or self.SelectedTab ~= tab or not card.Parent then
                    return
                end
                -- A reflow (scroll, resize, new section) may have moved the card
                -- in the meantime; only settle the one we displaced.
                if card.Position ~= start then
                    return
                end
                self:_anim(card, { Position = target }, 0.2)
            end)
        end
    end
end

function Window:Hide()
    if self.Destroyed then
        return
    end
    self:_dismissTooltip()
    self:_hideAllDots()
    self:_closeMenu()
    self:_closeSearch()
    self:_closeOptionPanel()
    self.Hidden = true
    self.HideToken = (self.HideToken or 0) + 1
    local token = self.HideToken
    if self.Animations then
        self:_tween(self.Fade, TweenInfo.new(ANIM.Close, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            GroupTransparency = 1,
        })
        for _, shade in ipairs(self.WindowShadows) do
            self:_tween(shade, TweenInfo.new(ANIM.Close, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                BackgroundTransparency = 1,
            })
        end
        task.delay(ANIM.Close, function()
            if token ~= self.HideToken or self.Destroyed or not self.Hidden then
                return
            end
            self.Root.Visible = false
            self.Badge.Visible = self.Options.ShowBadgeWhenHidden ~= false
            self.ScaleObj.Scale = self.Scale
        end)
    else
        self.Fade.GroupTransparency = 1
        for _, shade in ipairs(self.WindowShadows) do
            shade.BackgroundTransparency = 1
        end
        self.Root.Visible = false
        self.Badge.Visible = self.Options.ShowBadgeWhenHidden ~= false
        self.ScaleObj.Scale = self.Scale
    end
end

function Window:Toggle()
    if self.Hidden then
        self:Show()
    else
        self:Hide()
    end
end

-- ---------------------------------------------------------------------------
-- Window: sidebar
-- ---------------------------------------------------------------------------

-- Focus is the easiest way for a hover to be lost without a MouseLeave (alt-tab,
-- clicking the game world, opening another window). Bring every revealed row
-- extra back to its resting dimness so nothing stays bright while the window is
-- not the active one.
function Window:_hideAllDots()
    for _, group in ipairs(self._dotGroups or {}) do
        local holder = group.Dots
        if holder and holder.Parent then
            self:_iconAlpha(holder, DOT_REST_ALPHA, ANIM.Hover)
        end
    end
end

-- Icons are ImageLabels cropped from the Lucide sheet, so tinting means
-- ImageColor3. Frames/UIStrokes stay supported for anything else a caller passes.
function Window:_recolorIcon(holder, color, duration)
    if not holder then
        return
    end
    local info = duration and TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) or nil
    for _, part in ipairs(holder:GetDescendants()) do
        if part:IsA("ImageLabel") then
            -- Custom artwork keeps its own colours unless it asked to be tinted.
            if part:GetAttribute("VelesTint") ~= false then
                if info then
                    self:_tween(part, info, { ImageColor3 = color })
                else
                    part.ImageColor3 = color
                end
            end
        elseif part:IsA("Frame") then
            if part.BackgroundTransparency < 1 then
                if info then
                    self:_tween(part, info, { BackgroundColor3 = color })
                else
                    part.BackgroundColor3 = color
                end
            end
        elseif part:IsA("UIStroke") then
            if info then
                self:_tween(part, info, { Color = color })
            else
                part.Color = color
            end
        end
    end
end

-- Fades an icon: ImageTransparency for the sheet crops, BackgroundTransparency
-- for genuine fills, Transparency for strokes.
function Window:_iconAlpha(holder, alpha, duration)
    if not holder then
        return
    end
    alpha = math.clamp(alpha, 0, 1)
    local info = duration and TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) or nil
    for _, part in ipairs(holder:GetDescendants()) do
        if part:IsA("ImageLabel") then
            if info then
                self:_tween(part, info, { ImageTransparency = alpha })
            else
                part.ImageTransparency = alpha
            end
        elseif part:IsA("UIStroke") then
            if info then
                self:_tween(part, info, { Transparency = alpha })
            else
                part.Transparency = alpha
            end
        elseif part:IsA("Frame") and part.BackgroundTransparency < 1 then
            if info then
                self:_tween(part, info, { BackgroundTransparency = alpha })
            else
                part.BackgroundTransparency = alpha
            end
        end
    end
end

function Window:_updateSidebar(animate)
    local T = self.Theme
    local highlight = self.NavHighlight
    local selected = self.SelectedTab
    -- When a subtab is open the parent tab still owns the section, so the group
    -- heading, parent text and parent icon stay live.
    local owner = selected and (selected.ParentTab or selected) or nil
    local activeGroup = owner and (owner.Group or "MAIN") or nil

    for groupName, heading in pairs(self.NavHeadings or {}) do
        local color = groupName == activeGroup and T.GroupLabelActive or T.GroupLabel
        for _, piece in ipairs(heading:GetChildren()) do
            if piece:IsA("TextLabel") then
                if animate and self.Animations then
                    self:_anim(piece, { TextColor3 = color }, "Hover")
                else
                    piece.TextColor3 = color
                end
            end
        end
    end

    if highlight then
        local entry = selected and self.NavRows[selected]
        if entry then
            highlight.Visible = true
            if animate and self.Animations then
                self:_anim(highlight, {
                    Position = entry.Row.Position,
                    Size = entry.Row.Size,
                }, "Tab")
            else
                highlight.Position = entry.Row.Position
                highlight.Size = entry.Row.Size
            end
        else
            highlight.Visible = false
        end
    end

    for view, entry in pairs(self.NavRows) do
        local isView = view == selected
        local isParent = selected ~= nil and selected.ParentTab == view
        local active = isView or isParent
        local textColor = active and T.TextBright or T.TextMuted
        -- `Dim` actually dims: the label sits back until it is the open section.
        local textTransparency = (not active and view.Dim) and 0.45 or 0
        if animate and self.Animations then
            self:_anim(entry.Text, {
                TextColor3 = textColor,
                TextTransparency = textTransparency,
            }, "Hover")
        else
            entry.Text.TextColor3 = textColor
            entry.Text.TextTransparency = textTransparency
        end
        if entry.Dot then
            local dotColor = isView and T.Accent or T.TextMuted
            local dotAlpha = isView and 0 or 0.55
            if animate and self.Animations then
                self:_anim(entry.Dot, {
                    BackgroundColor3 = dotColor,
                    BackgroundTransparency = dotAlpha,
                }, "Hover")
            else
                entry.Dot.BackgroundColor3 = dotColor
                entry.Dot.BackgroundTransparency = dotAlpha
            end
        elseif entry.IconHolder and entry.Active ~= active then
            entry.Active = active
            self:_recolorIcon(entry.IconHolder, active and T.AccentIcon or T.TextMuted, animate and self.Animations and ANIM.Hover or nil)
        end
    end
end

-- Keeps the selected row inside the rail's viewport, scrolls as little as
-- possible, and never leaves the canvas half-scrolled when it fits.
function Window:_scrollNavTo(preferredY)
    local nav = self.NavFrame
    if not nav then
        return
    end
    local entry = self.SelectedTab and self.NavRows[self.SelectedTab]
    local height = nav.AbsoluteSize.Y
    local canvas = nav.CanvasSize.Y.Offset
    if height <= 0 or canvas <= height then
        nav.CanvasPosition = Vector2.zero
        return
    end
    local target = preferredY or nav.CanvasPosition.Y
    if entry then
        local top = entry.Row.Position.Y.Offset
        local bottom = top + entry.Row.Size.Y.Offset
        local margin = 8
        if top - margin < target then
            target = top - margin
        elseif bottom + margin > target + height then
            target = bottom + margin - height
        end
    end
    nav.CanvasPosition = Vector2.new(0, math.clamp(target, 0, canvas - height))
end

function Window:_buildSidebar()
    local T = self.Theme
    local nav = self.NavFrame
    local selected = self.SelectedTab
    local openTab = selected and (selected.ParentTab or selected) or nil

    local parts = {}
    for _, tab in ipairs(self.Tabs) do
        parts[#parts + 1] = table.concat({
            tostring(tab.Group or "MAIN"),
            tostring(tab.Name),
            tostring(tab.Icon),
            tostring(tab.Dim),
        }, "|")
        -- Only the open tab lists its subtabs, so the signature changes exactly
        -- when rows are added or removed.
        if tab == openTab then
            for _, sub in ipairs(tab.SubTabs or {}) do
                parts[#parts + 1] = "sub|" .. tostring(sub.Name) .. "|" .. tostring(sub.Icon)
            end
        end
    end
    local signature = table.concat(parts, ";")
    if signature == self.NavSignature and self.NavHighlight then
        self:_updateSidebar(true)
        return
    end
    self.NavSignature = signature

    -- Remember where the highlight was: after a rebuild it eases from the old
    -- rectangle to the new row, so opening a tab reads as one motion.
    local previousRect = nil
    if self.NavHighlight then
        previousRect = { Position = self.NavHighlight.Position, Size = self.NavHighlight.Size }
    end
    local scrollY = nav.CanvasPosition.Y

    for _, child in ipairs(nav:GetChildren()) do
        child:Destroy()
    end
    self.NavRows = {}
    self.NavHeadings = {}

    local highlight = new("Frame", {
        Name = "NavHighlight",
        Position = previousRect and previousRect.Position or UDim2.fromOffset(NAV_ROW_X, NAV_TOP),
        Size = previousRect and previousRect.Size or UDim2.fromOffset(NAV_ROW_W, NAV_ROW_H),
        BackgroundColor3 = T.NavActive,
        BackgroundTransparency = OVERLAY_SELECTED,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 4,
    }, nav)
    corner(highlight, RADIUS_CONTROL)

    self.NavHighlight = highlight

    local order = {}
    local groups = {}
    for _, tab in ipairs(self.Tabs) do
        local group = tab.Group or "MAIN"
        if not groups[group] then
            groups[group] = {}
            table.insert(order, group)
        end
        table.insert(groups[group], tab)
    end

    local y = 0
    for _, groupName in ipairs(order) do
        local activeGroup = openTab and (openTab.Group or "MAIN") == groupName
        local heading = trackedLabel(
            nav,
            string.upper(groupName),
            12,
            activeGroup and T.GroupLabelActive or T.GroupLabel,
            1.0,
            FONT_MEDIUM
        )
        heading.Position = UDim2.fromOffset(26, y)
        heading.ZIndex = 5
        self.NavHeadings[groupName] = heading

        y += 21
        local groupTabs = groups[groupName]
        for index, tab in ipairs(groupTabs) do
            local active = tab == selected or (selected ~= nil and selected.ParentTab == tab)
            local row = new("TextButton", {
                Name = "Tab_" .. tab.Name,
                Position = UDim2.fromOffset(NAV_ROW_X, y),
                Size = UDim2.fromOffset(NAV_ROW_W, NAV_ROW_H),
                -- White at 3.5% reads as a +8 RGB lift on the dark rail; a
                -- Control-coloured wash at any usable alpha was invisible.
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                BorderSizePixel = 0,
                ZIndex = 5,
            }, nav)
            corner(row, RADIUS_CONTROL)

            row.MouseEnter:Connect(function()
                if self.SelectedTab ~= tab and not (self.SelectedTab and self.SelectedTab.ParentTab == tab) then
                    self:_anim(row, { BackgroundTransparency = OVERLAY_HOVER }, "Hover")
                end
            end)
            row.MouseLeave:Connect(function()
                self:_anim(row, { BackgroundTransparency = 1 }, "Hover")
            end)

            local iconHolder = new("Frame", {
                Position = UDim2.fromOffset(13, (NAV_ROW_H - 20) / 2),
                Size = UDim2.fromOffset(20, 20),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 6,
            }, row)
            Icons.build(iconHolder, tab.Icon, active and T.AccentIcon or T.TextMuted, 20)

            local text = label(row, tab.Name, 16, active and T.TextBright or T.TextMuted, FONT)
            text.Position = UDim2.fromOffset(47, 0)
            text.Size = UDim2.new(1, -55, 1, 0)
            text.ZIndex = 6

            row.MouseButton1Click:Connect(function()
                self:SelectTab(tab)
            end)

            self.NavRows[tab] = {
                Row = row,
                Text = text,
                IconHolder = iconHolder,
                IsSubTab = false,
                Active = active,
            }

            y += NAV_ROW_H + NAV_ROW_GAP

            -- Subtabs of the open tab: indented, 32px tall, a 15px icon and
            -- 15px text, so they never read as more tabs.
            if tab == openTab then
                for _, sub in ipairs(tab.SubTabs or {}) do
                    local subActive = sub == selected
                    local subDim = (not subActive) and sub.Dim
                    local subRow = new("TextButton", {
                        Name = "SubTab_" .. sub.Name,
                        Position = UDim2.fromOffset(NAV_ROW_X + SUBTAB_INDENT, y),
                        Size = UDim2.fromOffset(NAV_ROW_W - SUBTAB_INDENT, SUBTAB_H),
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BackgroundTransparency = 1,
                        Text = "",
                        AutoButtonColor = false,
                        BorderSizePixel = 0,
                        ZIndex = 5,
                    }, nav)
                    corner(subRow, RADIUS_CONTROL)

                    subRow.MouseEnter:Connect(function()
                        if self.SelectedTab ~= sub then
                            self:_anim(subRow, { BackgroundTransparency = OVERLAY_HOVER }, "Hover")
                        end
                    end)
                    subRow.MouseLeave:Connect(function()
                        self:_anim(subRow, { BackgroundTransparency = 1 }, "Hover")
                    end)

                    local entry = {
                        Row = subRow,
                        IsSubTab = true,
                        ParentTab = tab,
                        Active = subActive,
                    }

                    if sub.Icon then
                        local holder = new("Frame", {
                            Position = UDim2.fromOffset(10, (SUBTAB_H - 15) / 2),
                            Size = UDim2.fromOffset(15, 15),
                            BackgroundTransparency = 1,
                            BorderSizePixel = 0,
                            ZIndex = 6,
                        }, subRow)
                        Icons.build(holder, sub.Icon, subActive and T.AccentIcon or T.TextMuted, 15)
                        if subDim then
                            self:_iconAlpha(holder, 0.45)
                        end
                        entry.IconHolder = holder
                    else
                        local dot = new("Frame", {
                            Position = UDim2.fromOffset(12, SUBTAB_H / 2 - 2),
                            Size = UDim2.fromOffset(4, 4),
                            BackgroundColor3 = subActive and T.Accent or T.TextMuted,
                            BackgroundTransparency = subActive and 0 or 0.55,
                            BorderSizePixel = 0,
                            ZIndex = 6,
                        }, subRow)
                        corner(dot, 2)
                        entry.Dot = dot
                    end

                    local subText = label(subRow, sub.Name, 15, subActive and T.TextBright or T.TextMuted, FONT)
                    subText.Position = UDim2.fromOffset(27, 0)
                    subText.Size = UDim2.new(1, -35, 1, 0)
                    subText.TextTransparency = subDim and 0.45 or 0
                    subText.ZIndex = 6
                    entry.Text = subText

                    subRow.MouseButton1Click:Connect(function()
                        self:SelectTab(sub)
                    end)

                    self.NavRows[sub] = entry
                    y += SUBTAB_H + SUBTAB_GAP
                end
                y += NAV_ROW_GAP
            end

        end
        y += 28
    end

    nav.CanvasSize = UDim2.fromOffset(0, y + 4)
    self:_updateSidebar(previousRect ~= nil)
    self:_scrollNavTo(scrollY)
end

-- ---------------------------------------------------------------------------
-- Window: tabs
-- ---------------------------------------------------------------------------

function Window:CreateTab(config)
    config = config or {}
    local tab = setmetatable({}, Tab)
    tab.Window = self
    tab.Name = config.Name or ("Tab " .. tostring(#self.Tabs + 1))
    tab.Group = config.Group or "MAIN"
    tab.Icon = config.Icon or "grid"
    tab.Dim = config.Dim == true
    tab.Sections = {}
    tab.SubTabs = {}
    tab.SubTabIndex = 1
    tab.IsSubTab = false
    tab.ColumnHeights = { 0, 0 }
    tab.ColumnCounts = { 0, 0 }
    tab.PageWidth = PAGE_W
    tab.ViewHeight = PAGE_H
    tab.CanvasHeight = PAGE_H
    tab.PadLeft = PAGE_PAD_X
    tab.PadTop = PAGE_PAD_TOP
    tab.ColumnWidths = { COLUMN_WIDTHS[1], COLUMN_WIDTHS[2] }
    tab.ColumnWidth = COLUMN_WIDTHS[1]
    tab.ColumnGap = COLUMN_GAP
    tab.page = new("CanvasGroup", {
        Name = "Page_" .. tab.Name,
        Size = UDim2.fromOffset(PAGE_W, PAGE_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        GroupTransparency = 0,
        ZIndex = 3,
    }, self.Page)

    table.insert(self.Tabs, tab)
    self:_buildSidebar()

    if not self.SelectedTab then
        self:SelectTab(tab)
    end

    self:_fire(self.Options.OnTabCreated, tab)
    return tab
end

-- A subtab is a page that hangs under its tab. It owns sections exactly like a
-- tab does, but it is not an entry of `Window.Tabs`: the sidebar draws it
-- indented under the open tab and remembers which one was last shown.
function Tab:CreateSubTab(config)
    config = config or {}
    assert(not self.IsSubTab, "Veles: subtabs cannot be nested")
    local window = self.Window
    local sub = setmetatable({}, Tab)
    sub.Window = window
    sub.Name = config.Name or ("Sub " .. tostring(#self.SubTabs + 1))
    sub.Group = self.Group
    sub.Icon = config.Icon
    sub.Dim = config.Dim == true
    sub.IsSubTab = true
    sub.ParentTab = self
    sub.Sections = {}
    sub.SubTabs = {}
    sub.ColumnHeights = { 0, 0 }
    sub.ColumnCounts = { 0, 0 }
    sub.PageWidth = self.PageWidth
    sub.ViewHeight = self.ViewHeight
    sub.CanvasHeight = PAGE_H
    sub.PadLeft = self.PadLeft
    sub.PadTop = self.PadTop
    sub.ColumnWidths = { self.ColumnWidths[1], self.ColumnWidths[2] }
    sub.ColumnWidth = self.ColumnWidth
    sub.ColumnGap = self.ColumnGap
    sub.page = new("CanvasGroup", {
        Name = "SubPage_" .. self.Name .. "_" .. sub.Name,
        Size = UDim2.fromOffset(PAGE_W, PAGE_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        GroupTransparency = 0,
        ZIndex = 3,
    }, window.Page)

    table.insert(self.SubTabs, sub)
    window:_buildSidebar()

    -- A tab that is already open would go blank the moment it gains a subtab.
    if window.SelectedTab == self then
        window:SelectTab(sub)
    end

    window:_fire(window.Options.OnTabCreated, sub)
    return sub
end

function Tab:GetSubTab(name)
    for _, sub in ipairs(self.SubTabs) do
        if sub.Name == name then
            return sub
        end
    end
    return nil
end

function Window:GetTab(name)
    for _, tab in ipairs(self.Tabs) do
        if tab.Name == name then
            return tab
        end
    end
    -- Subtabs are addressable by their own name or by "Tab/Sub".
    for _, tab in ipairs(self.Tabs) do
        for _, sub in ipairs(tab.SubTabs or {}) do
            if sub.Name == name
                or (tab.Name .. "/" .. sub.Name) == name
                or (tab.Name .. " › " .. sub.Name) == name then
                return sub
            end
        end
    end
    return nil
end

-- Every page that can be shown: one per tab plus one per subtab.
function Window:_pages()
    local pages = {}
    for _, tab in ipairs(self.Tabs) do
        table.insert(pages, tab)
        for _, sub in ipairs(tab.SubTabs or {}) do
            table.insert(pages, sub)
        end
    end
    return pages
end

-- Resolves a tab/subtab/name to the page that should be shown. A tab with
-- subtabs opens its remembered subtab rather than its own (empty) page.
function Window:_resolvePage(target)
    if type(target) == "string" then
        target = self:GetTab(target)
    end
    if not target or target.Window ~= self then
        return nil
    end
    if not target.IsSubTab and target.SubTabs and #target.SubTabs > 0 then
        local index = math.clamp(math.floor(tonumber(target.SubTabIndex) or 1), 1, #target.SubTabs)
        target.SubTabIndex = index
        return target.SubTabs[index]
    end
    if target.IsSubTab then
        local parent = target.ParentTab
        local index = parent and table.find(parent.SubTabs, target)
        if index then
            parent.SubTabIndex = index
        end
    end
    return target
end

function Window:SelectTab(target)
    target = self:_resolvePage(target)
    if not target then
        return
    end
    self:_dismissTooltip()
    self:_hideAllDots()
    self:_closeMenu()
    self:_closeSearch()
    self:_closeOptionPanel()
    local previous = self.SelectedTab
    self.SelectedTab = target
    self.TabToken = (self.TabToken or 0) + 1
    local token = self.TabToken

    for _, view in ipairs(self:_pages()) do
        local page = view.page
        if view == target then
            page.Visible = true
            if self.Animations and previous and previous ~= target then
                -- Start partly visible so the content area never flashes empty,
                -- then fade the last stretch in.
                page.GroupTransparency = 0.4
                page.Position = UDim2.fromOffset(6, 0)
                self:_anim(page, {
                    GroupTransparency = 0,
                    Position = UDim2.fromOffset(0, 0),
                }, "Tab")
            else
                page.GroupTransparency = 0
                page.Position = UDim2.fromOffset(0, 0)
            end
        elseif view == previous and self.Animations and previous ~= target then
            -- The old page leaves quickly; a slow cross-fade ghosts two pages.
            self:_anim(page, {
                GroupTransparency = 1,
                Position = UDim2.fromOffset(-4, 0),
            }, 0.10)
            -- Hide just after the tween lands, otherwise the tween's last frame
            -- writes the end values back over the reset.
            task.delay(0.14, function()
                if self.TabToken ~= token or self.SelectedTab == view then
                    return
                end
                page.Visible = false
                page.GroupTransparency = 0
                page.Position = UDim2.fromOffset(0, 0)
            end)
        else
            page.Visible = false
            page.GroupTransparency = 0
            page.Position = UDim2.fromOffset(0, 0)
        end
    end

    self.Page.CanvasSize = UDim2.fromOffset(0, math.max(target.CanvasHeight or PAGE_H, PAGE_H))
    self.Page.CanvasPosition = Vector2.zero
    self:_buildSidebar()
    self:_fire(self.Options.OnTabChanged, target)
    return target
end

-- ---------------------------------------------------------------------------
-- Window: popup menus
-- ---------------------------------------------------------------------------

function Window:_closeMenu()
    if self.ColorPopup then
        local popup = self.ColorPopup
        self.ColorPopup = nil
        pcall(popup)
    end
    if not self.Menu then
        return
    end
    local menu = self.Menu
    self.Menu = nil
    if menu.Overlay then
        menu.Overlay:Destroy()
    end
    if menu.Frame then
        menu.Frame:Destroy()
    end
    for _, shade in ipairs(menu.Shades or {}) do
        self:_unregisterShadow(shade)
    end
    for _, surface in ipairs(menu.Surfaces or {}) do
        self:_unregisterSurface(surface)
    end
    if menu.OnClose then
        pcall(menu.OnClose)
    end
end

function Window:_menu(config)
    self:_dismissTooltip()
    self:_closeMenu()
    local T = self.Theme
    local items = config.Items or {}
    local itemHeight = config.ItemHeight or 38
    local width = config.Width or 164
    local contentHeight = #items * itemHeight
    local height = math.min(contentHeight + 8, config.MaxHeight or 230)
    if #items == 0 then
        height = 40
    end

    local x = math.clamp(config.X or 0, 8, DESIGN_W - 8 - width)
    local y = config.Y or 0
    if config.Above or (y + height > DESIGN_H - 8) then
        y = (config.AnchorY or y) - height - 6
    end
    y = math.clamp(y, 8, DESIGN_H - 8 - height)

    local overlay = new("TextButton", {
        Name = "MenuOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 200,
    }, self.PopupLayer)
    overlay.MouseButton1Click:Connect(function()
        self:_closeMenu()
    end)

    local popShift = self.Animations and 4 or 0
    local frame = new("CanvasGroup", {
        Name = "Menu",
        Position = UDim2.fromOffset(x, y + popShift),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = T.Popup,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        GroupTransparency = self.Animations and 1 or 0,
        ZIndex = 201,
    }, self.PopupLayer)
    corner(frame, RADIUS_WINDOW)
    hairline(frame, 0.95)
    -- Same surface recipe as the section cards: the page tint (plus the
    -- backdrop's cool cast) under the usual 3.5% white frost. The base is flat
    -- because near-black UIGradient keypoints colour-shift in this client.
    local menuFrost = flatFrost(frame, T.PopupSurface, RADIUS_WINDOW, 201, 0.02)
    local _, menuCardGradient = frosted(frame, T.White, T.White, RADIUS_WINDOW, 201, nil, OVERLAY_CARD)
    self:_registerGradient(menuCardGradient)
    local menuSurface = self:_registerSurface(menuFrost, 0.02, 0)

    local scroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(width, height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Scrollbar,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.fromOffset(0, math.max(contentHeight + 8, height)),
        ZIndex = 201,
    }, frame)

    local menu = {
        Frame = frame,
        Overlay = overlay,
        Items = {},
        Shades = {},
        Surfaces = { menuSurface },
        OnClose = config.OnClose,
    }

    local showChecks = config.ShowChecks ~= false
    for index, item in ipairs(items) do
        local row = new("TextButton", {
            Position = UDim2.fromOffset(4, 4 + (index - 1) * itemHeight),
            Size = UDim2.fromOffset(width - 8, itemHeight),
            BackgroundColor3 = T.White,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 202,
        }, scroll)
        corner(row, RADIUS_CONTROL)

        local quiet = showChecks and not item.Selected
        local text = label(row, item.Text or "", 16, item.Danger and T.Red or (item.Success and T.Green or (item.Accent and T.Accent or (item.Disabled and T.TextDim or (quiet and T.TextMuted or T.Text)))), FONT)
        text.Position = UDim2.fromOffset(10, 0)
        text.Size = UDim2.new(1, -34, 1, 0)
        text.TextTruncate = Enum.TextTruncate.AtEnd
        text.ZIndex = 203

        local marker
        if showChecks then
            marker = checkMark(row, T.Text, item.Selected == true)
            marker.Position = UDim2.new(1, -22, 0.5, -6)
            marker.ZIndex = 203
        end

        local object = {
            Button = row,
            Text = text,
            Check = marker,
            SetSelected = function(value)
                if marker then
                    marker.Visible = value and true or false
                end
                text.TextColor3 = value and T.TextBright or (item.Disabled and T.TextDim or (showChecks and T.TextMuted or T.Text))
            end,
        }
        menu.Items[index] = object

        if not item.Disabled then
            self:_pressable(row, 1, 0.94)
            row.MouseButton1Click:Connect(function()
                if item.OnClick then
                    pcall(item.OnClick, object)
                end
                if not item.KeepOpen then
                    self:_closeMenu()
                end
            end)
        end
    end

    if #items == 0 then
        local empty = label(scroll, config.EmptyText or "Nothing here", 13, T.TextDim, FONT, Enum.TextXAlignment.Center)
        empty.Size = UDim2.fromOffset(width, 40)
        empty.ZIndex = 203
    end

    self.Menu = menu
    if self.Animations then
        self:_anim(frame, {
            Position = UDim2.fromOffset(x, y),
            GroupTransparency = 0,
        }, "Hover")
    end
    return menu
end

-- ---------------------------------------------------------------------------
-- Window: config and scope menus
-- ---------------------------------------------------------------------------

function Window:_configPath(name)
    local safe = tostring(name):gsub("[\\/:%*%?\"<>|]", "_")
    return self.ConfigFolder .. "/" .. safe .. ".json"
end

function Window:ListConfigs()
    local result = {}
    if not self.ConfigFolder then
        return result
    end
    local list = getgenv().listfiles
    if type(list) ~= "function" then
        return result
    end
    local ok, files = pcall(list, self.ConfigFolder)
    if not ok or type(files) ~= "table" then
        return result
    end
    for _, file in ipairs(files) do
        local name = tostring(file):match("([^/\\]+)%.json$")
        if name then
            table.insert(result, name)
        end
    end
    table.sort(result)
    return result
end

function Window:SaveConfig(name, silent)
    name = name or self.ConfigName
    if not self.ConfigFolder then
        if not silent then
            self:Notify({ Title = "Config", Text = "No ConfigFolder was set." })
        end
        return false
    end
    local encode = type(HttpService.JSONEncode) == "function"
    if not encode then
        return false
    end
    local ok, payload = pcall(function()
        return HttpService:JSONEncode(self.Flags)
    end)
    if not ok then
        return false
    end
    local writer = getgenv().writefile
    if type(writer) ~= "function" then
        if not silent then
            self:Notify({ Title = "Config", Text = "writefile is not available." })
        end
        return false
    end
    local saved = pcall(writer, self:_configPath(name), payload)
    if saved then
        self.ConfigName = name
        if self.ConfigLabel then
            self.ConfigLabel.Text = name
        end
        if not silent then
            self:Notify({ Title = "Config saved", Text = name })
        end
        return true
    end
    return false
end

function Window:LoadConfig(name)
    if not self.ConfigFolder then
        return false
    end
    local reader = getgenv().readfile
    if type(reader) ~= "function" then
        return false
    end
    local ok, payload = pcall(reader, self:_configPath(name))
    if not ok then
        self:Notify({ Title = "Config", Text = "Could not read " .. tostring(name) .. "." })
        return false
    end
    local decoded, data = pcall(function()
        return HttpService:JSONDecode(payload)
    end)
    if not decoded or type(data) ~= "table" then
        return false
    end
    for flag, value in pairs(data) do
        local control = self.Controls[flag]
        if control and control.Set then
            pcall(function()
                control.Set(value)
            end)
        else
            self.Flags[flag] = value
        end
    end
    self.ConfigName = name
    if self.ConfigLabel then
        self.ConfigLabel.Text = name
    end
    self:Notify({ Title = "Config loaded", Text = name })
    self:_fire(self.Options.OnConfigLoaded, name)
    return true
end

function Window:_ensureConfigFolder()
    if not self.ConfigFolder then
        return
    end
    local isFolder = getgenv().isfolder
    local makeFolder = getgenv().makefolder
    if type(isFolder) == "function" and type(makeFolder) == "function" then
        local ok, exists = pcall(isFolder, self.ConfigFolder)
        if ok and not exists then
            pcall(makeFolder, self.ConfigFolder)
        end
    end
end

function Window:_scheduleSave()
    if self.SaveQueued then
        return
    end
    self.SaveQueued = true
    task.delay(0.7, function()
        self.SaveQueued = false
        if not self.Destroyed and self.AutoSave then
            self:SaveConfig(self.ConfigName, true)
        end
    end)
end

function Window:_openConfigMenu()
    local position = self:_toDesign(self.ConfigPill.AbsolutePosition)
    local names = self:ListConfigs()
    local items = {}

    for _, name in ipairs(names) do
        table.insert(items, {
            Text = name,
            Selected = name == self.ConfigName,
            OnClick = function()
                self:LoadConfig(name)
            end,
        })
    end
    table.insert(items, {
        Text = "Save current",
        Accent = true,
        OnClick = function()
            self:SaveConfig(self.ConfigName)
        end,
    })

    self:_turnChevron(self.ConfigChevron, true)
    self:_menu({
        X = position.X,
        Y = position.Y + 43,
        AnchorY = position.Y + 37,
        Width = 190,
        Items = items,
        ShowChecks = true,
        OnClose = function()
            self:_turnChevron(self.ConfigChevron, false)
        end,
    })
end

-- ---------------------------------------------------------------------------
-- Window: option panels (per-feature extras + menu settings)
-- ---------------------------------------------------------------------------

function Window:_closeOptionPanel()
    if not self.OptionPanel then
        return
    end
    local panel = self.OptionPanel
    self.OptionPanel = nil
    self:_closeMenu()
    for _, connection in ipairs(panel.Connections or {}) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    if panel.Frame then
        panel.Frame:Destroy()
    end
    if panel.Overlay then
        panel.Overlay:Destroy()
    end
    for _, shade in ipairs(panel.Shades or {}) do
        self:_unregisterShadow(shade)
    end
    for _, surface in ipairs(panel.Surfaces or {}) do
        self:_unregisterSurface(surface)
    end
    if panel.OnClose then
        pcall(panel.OnClose)
    end
end

local function closeGlyph(parent, color, window)
    local button = new("TextButton", {
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 185,
    }, parent)
    corner(button, RADIUS_CONTROL)
    -- Real Lucide `x`, centred in the 22px hit target.
    local glyph = Icons.x(button, color, 12)
    glyph.AnchorPoint = Vector2.new(0.5, 0.5)
    glyph.Position = UDim2.fromScale(0.5, 0.5)
    glyph.ZIndex = 186
    button.MouseEnter:Connect(function()
        if window then
            window:_hover(button, 0.94)
            window:_recolorIcon(glyph, Color3.fromRGB(242, 242, 242), 0.16)
        else
            button.BackgroundTransparency = 0.94
        end
    end)
    button.MouseLeave:Connect(function()
        if window then
            window:_hover(button, 1)
            window:_recolorIcon(glyph, color, 0.16)
        else
            button.BackgroundTransparency = 1
        end
    end)
    return button
end

local function normalizeOptions(options)
    local out = {}
    for _, option in ipairs(options or {}) do
        if type(option) == "table" then
            local value = option.Value
            if value == nil then
                value = option.Text or option.Name
            end
            table.insert(out, {
                Text = tostring(option.Text or option.Name or value),
                Value = value,
            })
        else
            table.insert(out, { Text = tostring(option), Value = option })
        end
    end
    return out
end

function Window:_optionPanel(config)
    self:_dismissTooltip()
    self:_closeMenu()
    self:_closeOptionPanel()
    local T = self.Theme
    local options = config.Options or {}
    local width = config.Width or 268
    local hasTitle = config.Title ~= nil
    local headerH = hasTitle and 40 or 30
    local rowH = config.RowHeight or 40
    local footerH = config.FooterText and 24 or 8
    local rowsHeight = math.max(#options * rowH, rowH)
    local maxHeight = config.MaxHeight or 436
    local height = math.min(headerH + rowsHeight + footerH, maxHeight)
    local x = math.clamp(config.X or 0, 8, DESIGN_W - width - 8)
    local y = config.Y or 0
    if y + height > DESIGN_H - 8 then
        y = (config.AnchorY or y) - height - 10
    end
    y = math.clamp(y, 8, DESIGN_H - height - 8)

    local overlay = new("TextButton", {
        Name = "OptionOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 178,
    }, self.PopupLayer)
    overlay.MouseButton1Click:Connect(function()
        self:_closeOptionPanel()
    end)

    local popShift = self.Animations and 4 or 0
    local frame = new("CanvasGroup", {
        Name = config.Name or "OptionPanel",
        Position = UDim2.fromOffset(x, y + popShift),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = T.Popup,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        GroupTransparency = self.Animations and 1 or 0,
        ZIndex = 181,
    }, self.PopupLayer)
    corner(frame, RADIUS_WINDOW)
    hairline(frame, 0.95)
    local panelFrost = flatFrost(frame, T.PopupSurface, RADIUS_WINDOW, 181, 0.02)
    local _, panelCardGradient = frosted(frame, T.White, T.White, RADIUS_WINDOW, 181, nil, OVERLAY_CARD)
    self:_registerGradient(panelCardGradient)
    local panelSurface = self:_registerSurface(panelFrost, 0.02, 0)

    local panel = {
        Frame = frame,
        Overlay = overlay,
        Connections = {},
        Shades = {},
        Surfaces = { panelSurface },
        OnClose = config.OnClose,
    }
    self.OptionPanel = panel

    if hasTitle then
        local title = label(frame, config.Title, 17, T.TextBright, FONT_MEDIUM)
        title.Position = UDim2.fromOffset(16, 10)
        title.Size = UDim2.new(1, -52, 0, 20)
        title.ZIndex = 184
        title.TextTruncate = Enum.TextTruncate.AtEnd
    end

    local closeButton = closeGlyph(frame, T.TextMuted, self)
    closeButton.Position = UDim2.new(1, -32, 0, hasTitle and 8 or 4)
    closeButton.MouseButton1Click:Connect(function()
        self:_closeOptionPanel()
    end)

    local scrollHeight = height - headerH - footerH
    local scroll = new("ScrollingFrame", {
        Position = UDim2.fromOffset(0, headerH),
        Size = UDim2.fromOffset(width, scrollHeight),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Scrollbar,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.fromOffset(0, math.max(rowsHeight + 8, scrollHeight)),
        ZIndex = 183,
    }, frame)

    local function connect(connection)
        table.insert(panel.Connections, connection)
        return connection
    end

    local function buildToggle(row, option)
        local state = option.Get and option.Get() == true or option.Value == true
        local track = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(36, 20),
            BackgroundColor3 = state and T.Accent or T.ToggleOff,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 184,
        }, row)
        corner(track, 999)
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromOffset(state and 18 or 2, 10),
            Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = state and T.White or T.KnobOff,
            BorderSizePixel = 0,
            ZIndex = 185,
        }, track)
        corner(knob, 999)

        local function render(animate)
            local on = state == true
            if animate then
                self:_anim(track, { BackgroundColor3 = on and T.Accent or T.ToggleOff }, "Hover")
                self:_anim(knob, {
                    Position = UDim2.fromOffset(on and 18 or 2, 10),
                    BackgroundColor3 = on and T.ToggleKnobOn or T.KnobOff,
                }, "Hover")
            else
                track.BackgroundColor3 = on and T.Accent or T.ToggleOff
                knob.Position = UDim2.fromOffset(on and 18 or 2, 10)
                knob.BackgroundColor3 = on and T.ToggleKnobOn or T.KnobOff
            end
        end

        track.MouseButton1Click:Connect(function()
            state = not state
            if option.Set then
                option.Set(state)
            else
                option.Value = state
            end
            state = option.Get and option.Get() == true or option.Value == true
            render(true)
        end)
        render(false)
    end

    local function buildSlider(row, option)
        local min = tonumber(option.Min) or 0
        local max = tonumber(option.Max) or 100
        if max <= min then
            max = min + 1
        end

        local valueLabel = label(row, "", 16, T.ValueText, FONT, Enum.TextXAlignment.Right)
        valueLabel.AnchorPoint = Vector2.new(1, 0.5)
        valueLabel.Position = UDim2.new(1, -8, 0.5, 0)
        valueLabel.Size = UDim2.fromOffset(46, rowH)
        valueLabel.ZIndex = 184

        local trackHolder = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -56, 0.5, 0),
            Size = UDim2.fromOffset(96, rowH),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 184,
        }, row)
        local track = new("Frame", {
            Position = UDim2.fromOffset(0, rowH / 2 - 1.5),
            Size = UDim2.new(1, 0, 0, 3),
            BackgroundColor3 = T.Track,
            BorderSizePixel = 0,
            ZIndex = 184,
        }, trackHolder)
        corner(track, 2)
        local fill = new("Frame", {
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = T.Accent,
            BorderSizePixel = 0,
            ZIndex = 185,
        }, track)
        corner(fill, 2)
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(0, 1.5),
            Size = UDim2.fromOffset(15, 15),
            BackgroundColor3 = T.White,
            BorderSizePixel = 0,
            ZIndex = 186,
        }, track)
        corner(knob, 999)

        local dragging = false
        local hovering = false
        local painted = false

        local function current()
            local value = option.Get and tonumber(option.Get()) or tonumber(option.Value)
            return math.clamp(value or min, min, max)
        end

        local function render()
            local value = current()
            local fraction = (value - min) / (max - min)
            local size = UDim2.new(fraction, 0, 1, 0)
            local position = UDim2.new(fraction, 0, 0.5, 0)
            if dragging or not painted then
                fill.Size = size
                knob.Position = position
            else
                self:_anim(fill, { Size = size }, "Slide")
                self:_anim(knob, { Position = position }, "Slide")
            end
            painted = true
            valueLabel.Text = formatNumber(value, option)
        end

        local function setDragging(active)
            dragging = active
            self:_anim(valueLabel, {
                TextColor3 = T.ValueText,
            }, "Hover")
        end
        local function enterRow()
            hovering = true
            if not dragging then
                self:_anim(valueLabel, { TextColor3 = T.ValueText }, "Hover")
            end
        end
        local function leaveRow()
            hovering = false
            if not dragging then
                self:_anim(valueLabel, { TextColor3 = T.ValueText }, "Hover")
            end
        end
        self:_hoverRegion(row, enterRow, leaveRow)
        local function applyMouse()
            local design = self:_toDesignMouse(UserInputService:GetMouseLocation())
            local left = self:_toDesign(trackHolder.AbsolutePosition).X
            local trackWidth = trackHolder.AbsoluteSize.X / (self.Scale or 1)
            if trackWidth <= 0 then
                return
            end
            local fraction = math.clamp((design.X - left) / trackWidth, 0, 1)
            local raw = min + fraction * (max - min)
            if option.Step and option.Step > 0 then
                raw = roundToStep(raw, min, max, option.Step)
            end
            if option.Set then
                option.Set(raw)
            else
                option.Value = raw
            end
            render()
        end

        connect(trackHolder.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                self:_stopTweens(fill, { "Size" })
                self:_stopTweens(knob, { "Position" })
                setDragging(true)
                applyMouse()
            end
        end))
        -- One sample per frame while dragging; see the main slider for why
        -- InputChanged made fast drags stutter.
        connect(RunService.RenderStepped:Connect(function()
            if dragging and trackHolder.Parent then
                applyMouse()
            end
        end))
        connect(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                setDragging(false)
            end
        end))
        connect(UserInputService.WindowFocusReleased:Connect(function()
            setDragging(false)
        end))
        -- First paint snaps (see `painted`); the fill never grows out of zero.
        render()
    end

    local function buildDropdown(row, option)
        local choices = normalizeOptions(option.Options)
        local button = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(136, CONTROL_H),
            BackgroundColor3 = T.White,
            BackgroundTransparency = OVERLAY_INPUT,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 184,
        }, row)
        corner(button, RADIUS_CONTROL)
        hairline(button, 0.97)
        local text = label(button, "", 15, T.TextMuted, FONT)
        text.Position = UDim2.fromOffset(10, 0)
        text.Size = UDim2.new(1, -34, 1, 0)
        text.TextTruncate = Enum.TextTruncate.AtEnd
        text.ZIndex = 185
        local chev = chevron(button, 9, T.TextMuted, "down", 1.4)
        chev.Position = UDim2.fromOffset(117, 9.5)
        chev.ZIndex = 185
        self:_pressable(button, OVERLAY_INPUT, OVERLAY_INPUT_HOVER)

        local function displayValue()
            local value = option.Get and option.Get() or option.Value
            if option.Display then
                return option.Display(value)
            end
            for _, item in ipairs(choices) do
                if item.Value == value then
                    return item.Text
                end
            end
            return value == nil and "None" or tostring(value)
        end

        local function render()
            text.Text = displayValue()
        end

        button.MouseButton1Click:Connect(function()
            local position = self:_toDesign(button.AbsolutePosition)
            local longest = 0
            for _, item in ipairs(choices) do
                local textWidth = TextService:GetTextSize(item.Text, 13, FONT, Vector2.new(2000, 100)).X
                longest = math.max(longest, textWidth)
            end
            local menuWidth = math.clamp(math.ceil(longest) + 42, 136, 250)
            local items = {}
            local menu
            for index, item in ipairs(choices) do
                items[index] = {
                    Text = item.Text,
                    Selected = (option.Get and option.Get() or option.Value) == item.Value,
                    KeepOpen = false,
                    OnClick = function()
                        if option.Set then
                            option.Set(item.Value)
                        else
                            option.Value = item.Value
                        end
                        render()
                        if menu and menu.Items then
                            for otherIndex, other in ipairs(menu.Items) do
                                other.SetSelected(choices[otherIndex].Value == item.Value)
                            end
                        end
                    end,
                }
            end
            self:_turnChevron(chev, true)
            self:_focus(button, true)
            menu = self:_menu({
                X = position.X + button.AbsoluteSize.X / (self.Scale or 1) - menuWidth,
                Y = position.Y + 33,
                AnchorY = position.Y + CONTROL_H,
                Width = menuWidth,
                Items = items,
                ShowChecks = true,
                OnClose = function()
                    self:_turnChevron(chev, false)
                    self:_focus(button, false)
                end,
            })
        end)
        render()
    end

    for index, option in ipairs(options) do
        local rowY = 4 + (index - 1) * rowH

        local row = new("Frame", {
            Name = "Option_" .. tostring(index),
            Position = UDim2.fromOffset(8, rowY),
            Size = UDim2.new(1, -16, 0, rowH),
            BackgroundColor3 = T.White,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 184,
        }, scroll)

        local accent = option.Accent == true
        local name = label(row, option.Name or "Option", 16, accent and T.Accent or (option.Muted and T.TextDim or T.Text), FONT)
        name.Position = UDim2.fromOffset(8, 0)
        -- Reserve only what the control actually occupies: sliders need the
        -- track + readout, toggles need the 36px switch, rows with a value
        -- need room for it, and the rest only the chevron.
        local reserve = 112
        if option.Type == "Slider" then
            reserve = 168
        elseif option.Type == "Toggle" then
            reserve = 58
        end
        name.Size = UDim2.new(1, -reserve, 1, 0)
        name.TextTruncate = Enum.TextTruncate.AtEnd
        name.ZIndex = 185

        if option.Type == "Toggle" then
            buildToggle(row, option)
        elseif option.Type == "Slider" then
            buildSlider(row, option)
        elseif option.Type == "Dropdown" then
            buildDropdown(row, option)
        else
            local hit = new("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 186,
            }, row)
            local valueText = ""
            if option.GetLabel then
                local ok, result = pcall(option.GetLabel)
                if ok and result then
                    valueText = tostring(result)
                end
            end
            if valueText ~= "" then
                local subtle = label(row, valueText, 14, T.TextMuted, FONT, Enum.TextXAlignment.Right)
                subtle.AnchorPoint = Vector2.new(1, 0.5)
                subtle.Position = UDim2.new(1, -26, 0.5, 0)
                subtle.Size = UDim2.fromOffset(110, rowH)
                subtle.TextTruncate = Enum.TextTruncate.AtEnd
                subtle.ZIndex = 185
            end
            local arrow = chevron(row, 10, T.TextMuted, "right", 1.5)
            arrow.AnchorPoint = Vector2.new(0.5, 0.5)
            arrow.Position = UDim2.new(1, -16, 0.5, 0)
            arrow.ZIndex = 185
            self:_pressable(hit, 1, 0.96, row)
            hit.MouseButton1Click:Connect(function()
                if option.OnClick then
                    pcall(option.OnClick)
                end
                self:_closeOptionPanel()
            end)
        end
    end

    if #options == 0 then
        local empty = label(scroll, "No options", 13, T.TextDim, FONT, Enum.TextXAlignment.Center)
        empty.Position = UDim2.fromOffset(0, 12)
        empty.Size = UDim2.new(1, 0, 0, rowH)
        empty.ZIndex = 184
    end

    if config.FooterText then
        local footerLabel = label(frame, config.FooterText, 11, T.TextDim, FONT)
        footerLabel.Position = UDim2.fromOffset(14, height - footerH + 4)
        footerLabel.Size = UDim2.new(1, -28, 0, 18)
        footerLabel.ZIndex = 184
    end

    if self.Animations then
        self:_tween(frame, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = UDim2.fromOffset(x, y),
            GroupTransparency = 0,
        })
    end

    return panel
end

function Window:_openSettingsPanel()
    local T = self.Theme
    local keys = {
        Enum.KeyCode.RightShift,
        Enum.KeyCode.Insert,
        Enum.KeyCode.Delete,
        Enum.KeyCode.RightControl,
        Enum.KeyCode.F,
    }
    local function keyIndex()
        for index, key in ipairs(keys) do
            if key == self.ToggleKey then
                return index
            end
        end
        return 1
    end

    self:_optionPanel({
        Name = "MenuSettings",
        Title = "Menu Settings",
        Width = 268,
        X = 8,
        Y = DESIGN_H - 16 - 292,
        AnchorY = DESIGN_H - 16,
        FooterText = "Veles UI  v" .. Library.Version,
        Options = {
            {
                Type = "Toggle",
                Name = "Acrylic effects",
                Get = function()
                    return self.Acrylic
                end,
                Set = function(value)
                    self:SetAcrylic(value)
                end,
            },
            {
                Type = "Toggle",
                Name = "Animations",
                Get = function()
                    return self.Animations
                end,
                Set = function(value)
                    self.Animations = value == true
                end,
            },
            {
                Type = "Slider",
                Name = "Menu scale",
                Min = 40,
                Max = 100,
                Decimals = 0,
                Suffix = "%",
                Get = function()
                    return math.floor(self.Scale * 100 + 0.5)
                end,
                Set = function(value)
                    self.Options.Scale = value / 100
                    self:_updateScale()
                end,
            },
            {
                Type = "Button",
                Name = "Toggle key",
                GetLabel = function()
                    return self.ToggleKey and self.ToggleKey.Name or "None"
                end,
                OnClick = function()
                    local nextIndex = keyIndex() % #keys + 1
                    self.ToggleKey = keys[nextIndex]
                    self:Notify({ Title = "Toggle key", Text = self.ToggleKey.Name })
                end,
            },
            {
                Type = "Button",
                Name = "Center window",
                OnClick = function()
                    self:Center()
                end,
            },
            {
                Type = "Button",
                Name = "Unload menu",
                Accent = true,
                OnClick = function()
                    self:Destroy()
                end,
            },
        },
    })
end

-- ---------------------------------------------------------------------------
-- Window: search
-- ---------------------------------------------------------------------------

function Window:_closeSearch()
    if self.SearchEsc then
        pcall(function()
            self.SearchEsc:Disconnect()
        end)
        self.SearchEsc = nil
    end
    if self.SearchOverlay then
        self.SearchOverlay:Destroy()
        self.SearchOverlay = nil
    end
    if self.SearchSurface then
        self:_unregisterSurface(self.SearchSurface)
        self.SearchSurface = nil
    end
    if self.SearchPanel then
        self.SearchPanel:Destroy()
        self.SearchPanel = nil
    end
end

function Window:_openSearch()
    self:_dismissTooltip()
    self:_closeMenu()
    self:_closeSearch()
    local T = self.Theme

    self.SearchOverlay = new("TextButton", {
        Name = "SearchOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = self.Animations and 1 or 0.45,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 250,
    }, self.PopupLayer)
    self.SearchOverlay.MouseButton1Click:Connect(function()
        self:_closeSearch()
    end)

    local panel = new("CanvasGroup", {
        Name = "SearchPanel",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.Animations and UDim2.new(0.5, 0, 0.5, 6) or UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(440, 360),
        BackgroundColor3 = T.Popup,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        GroupTransparency = self.Animations and 1 or 0,
        ZIndex = 251,
    }, self.PopupLayer)
    corner(panel, RADIUS_WINDOW)
    hairline(panel, 0.95)
    local searchFrost = flatFrost(panel, T.PopupSurface, RADIUS_WINDOW, 251, 0.02)
    local _, searchCardGradient = frosted(panel, T.White, T.White, RADIUS_WINDOW, 251, nil, OVERLAY_CARD)
    self:_registerGradient(searchCardGradient)
    self.SearchSurface = self:_registerSurface(searchFrost, 0.02, 0)
    self.SearchPanel = panel

    if self.Animations then
        self:_tween(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = UDim2.fromScale(0.5, 0.5),
            GroupTransparency = 0,
        })
        self:_tween(self.SearchOverlay, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.45,
        })
    end

    local searchIcon = Icons.search(panel, T.TextMuted, 18)
    searchIcon.Position = UDim2.fromOffset(16, 16)
    searchIcon.ZIndex = 253

    local searchClose = closeGlyph(panel, T.TextMuted, self)
    searchClose.Position = UDim2.new(1, -34, 0, 14)
    searchClose.ZIndex = 254
    for _, child in ipairs(searchClose:GetChildren()) do
        if child:IsA("GuiObject") then
            child.ZIndex = 255
        end
    end
    searchClose.MouseButton1Click:Connect(function()
        self:_closeSearch()
    end)

    local box = new("TextBox", {
        Position = UDim2.fromOffset(44, 9),
        Size = UDim2.new(1, -60, 0, 34),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search settings...",
        PlaceholderColor3 = T.TextDim,
        TextColor3 = T.Text,
        TextSize = 16,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ClearTextOnFocus = false,
        ZIndex = 253,
    }, panel)
    -- No rule under the field; the list starts after spacing.
    local list = new("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 52),
        Size = UDim2.new(1, -16, 1, -60),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Scrollbar,
        CanvasSize = UDim2.fromOffset(0, 0),
        ZIndex = 252,
    }, panel)

    local function refresh()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
        local query = string.lower(box.Text)
        local shown = 0
        local y = 0
        for _, item in ipairs(self.SearchItems) do
            if shown >= 12 then
                break
            end
            if query == "" or string.find(string.lower(item.Name), query, 1, true) then
                local row = new("TextButton", {
                    Position = UDim2.fromOffset(0, y),
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundColor3 = T.White,
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 252,
                }, list)
                corner(row, RADIUS_CONTROL)
                local name = label(row, item.Name or "", 16, T.Text, FONT)
                name.Position = UDim2.fromOffset(12, 5)
                name.Size = UDim2.new(1, -24, 0, 18)
                name.ZIndex = 253
                local tab = item.Tab
                local tabName = tab and (tab.ParentTab and (tab.ParentTab.Name .. " › " .. tab.Name) or tab.Name) or ""
                local sub = label(row, tabName .. "  /  " .. (item.Section and item.Section.Name or ""), 11, T.TextDim, FONT)
                sub.Position = UDim2.fromOffset(12, 23)
                sub.Size = UDim2.new(1, -24, 0, 14)
                sub.ZIndex = 253
                self:_pressable(row, 1, 0.94)
                row.MouseButton1Click:Connect(function()
                    if item.Tab then
                        self:SelectTab(item.Tab)
                        if item.Section and item.Section.Container then
                            local sectionY = item.Section.Container.Position.Y.Offset
                            self.Page.CanvasPosition = Vector2.new(0, math.max(0, sectionY - 10))
                        end
                    end
                    self:_closeSearch()
                end)
                y += 46
                shown += 1
            end
        end
        if shown == 0 then
            local empty = label(list, "No results", 13, T.TextDim, FONT, Enum.TextXAlignment.Center)
            empty.Size = UDim2.fromOffset(424, 60)
            empty.ZIndex = 253
        end
        list.CanvasSize = UDim2.fromOffset(0, math.max(y, 1))
    end

    box:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()
    task.defer(function()
        if box and box.Parent then
            box:CaptureFocus()
        end
    end)

    self.SearchEsc = UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.Escape then
            self:_closeSearch()
        end
    end)
end

-- ---------------------------------------------------------------------------
-- Window: notifications
-- ---------------------------------------------------------------------------

-- Toasts sit in the content area's bottom-right corner, stacked upward by a
-- UIListLayout. The card is the same `Popup` surface as floating panels, with a
-- soft shadow, one thin status rail (accent / green / red) and a quiet dismiss
-- button. Everything fades; nothing slides or resizes, so a notification never
-- disturbs the layout underneath.
function Window:Notify(config)
    if type(config) == "string" then
        config = { Title = config }
    end
    config = config or {}
    local T = self.Theme
    local layer = self.NotifyLayer
    local hasBody = config.Text ~= nil
    local height = hasBody and 64 or 50
    local tone = config.Danger and T.Red or (config.Success and T.Green or T.Accent)

    -- One layout slot per toast. The shadows are siblings behind the card, so
    -- they can extend outside it without ever painting over the fill, and the
    -- UIListLayout still sees a single item.
    local shell = new("Frame", {
        Name = "ToastSlot",
        Size = UDim2.fromOffset(280, height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = #layer:GetChildren(),
        ZIndex = 251,
    }, layer)

    local shadowInner = new("Frame", {
        Name = "ShadowInner",
        Position = UDim2.fromOffset(-5, -4),
        Size = UDim2.new(1, 10, 1, 10),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 249,
    }, shell)
    corner(shadowInner, RADIUS_WINDOW + 5)
    local shadowOuter = new("Frame", {
        Name = "ShadowOuter",
        Position = UDim2.fromOffset(-9, -7),
        Size = UDim2.new(1, 18, 1, 16),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 248,
    }, shell)
    corner(shadowOuter, RADIUS_WINDOW + 9)

    local toast = new("Frame", {
        Name = "Toast",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = T.Popup,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 251,
    }, shell)
    corner(toast, RADIUS_WINDOW)
    local toastGrain = glassGrain(toast, 251, 1, 220, RADIUS_WINDOW)

    local border = hairline(toast)
    border.Transparency = 1

    local rail = new("Frame", {
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.fromOffset(3, height - 20),
        BackgroundColor3 = tone,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 252,
    }, toast)
    corner(rail, 2)

    local title = label(toast, config.Title or "Notification", 16, T.TextBright, FONT_MEDIUM)
    title.Position = UDim2.fromOffset(16, hasBody and 10 or 16)
    title.Size = UDim2.new(1, -48, 0, 18)
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.TextTransparency = 1
    title.ZIndex = 252

    local body
    if hasBody then
        body = label(toast, config.Text, 12, T.TextDim, FONT)
        body.Position = UDim2.fromOffset(16, 30)
        body.Size = UDim2.new(1, -48, 0, 24)
        body.TextWrapped = true
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.TextTransparency = 1
        body.ZIndex = 252
    end

    local dismiss = new("TextButton", {
        Name = "Dismiss",
        Position = UDim2.new(1, -28, 0, 9),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 253,
    }, toast)
    -- Real Lucide `x`, hidden until the toast fades in with the rest of the card.
    local dismissIcon = Icons.x(dismiss, T.TextMuted, 12)
    dismissIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    dismissIcon.Position = UDim2.fromScale(0.5, 0.5)
    dismissIcon.ZIndex = 254
    self:_iconAlpha(dismissIcon, 1)
    dismiss.MouseEnter:Connect(function()
        self:_recolorIcon(dismissIcon, T.Text, ANIM.Hover)
    end)
    dismiss.MouseLeave:Connect(function()
        self:_recolorIcon(dismissIcon, T.TextMuted, ANIM.Hover)
    end)

    local finished = false
    local function fadeOut()
        if finished or not shell.Parent then
            return
        end
        finished = true
        if not self.Animations then
            shell:Destroy()
            return
        end
        local out = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        self:_tween(toast, out, { BackgroundTransparency = 1 })
        if toastGrain then
            self:_tween(toastGrain, out, { ImageTransparency = 1 })
        end
        self:_tween(shadowInner, out, { BackgroundTransparency = 1 })
        self:_tween(shadowOuter, out, { BackgroundTransparency = 1 })
        self:_tween(rail, out, { BackgroundTransparency = 1 })
        self:_tween(title, out, { TextTransparency = 1 })
        self:_iconAlpha(dismissIcon, 1, 0.16)
        self:_tween(border, out, { Transparency = 1 })
        if body then
            self:_tween(body, out, { TextTransparency = 1 })
        end
        task.delay(0.24, function()
            if shell.Parent then
                shell:Destroy()
            end
        end)
    end

    if self.Animations then
        local fadeIn = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        self:_tween(toast, fadeIn, { BackgroundTransparency = 0.03 })
        if toastGrain then
            self:_tween(toastGrain, fadeIn, { ImageTransparency = 0.985 })
        end
        self:_tween(shadowInner, fadeIn, { BackgroundTransparency = 0.84 })
        self:_tween(shadowOuter, fadeIn, { BackgroundTransparency = 0.92 })
        self:_tween(rail, fadeIn, { BackgroundTransparency = 0 })
        self:_tween(title, fadeIn, { TextTransparency = 0 })
        self:_iconAlpha(dismissIcon, 0, 0.18)
        self:_tween(border, fadeIn, { Transparency = 0.93 })
        if body then
            self:_tween(body, fadeIn, { TextTransparency = 0 })
        end
    else
        toast.BackgroundTransparency = 0.03
        if toastGrain then
            toastGrain.ImageTransparency = 0.985
        end
        shadowInner.BackgroundTransparency = 0.84
        shadowOuter.BackgroundTransparency = 0.92
        rail.BackgroundTransparency = 0
        title.TextTransparency = 0
        self:_iconAlpha(dismissIcon, 0)
        border.Transparency = 0.93
        if body then
            body.TextTransparency = 0
        end
    end

    dismiss.MouseButton1Click:Connect(fadeOut)
    task.delay(config.Duration or 4, fadeOut)
    return toast
end

-- ---------------------------------------------------------------------------
-- Window: teardown
-- ---------------------------------------------------------------------------

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:_stopBlur()
    self:_dismissTooltip()
    self:_closeMenu()
    self:_closeSearch()
    self:_closeOptionPanel()
    for _, connection in ipairs(self.Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(self.Connections)
    if getgenv().VelesUI == self then
        getgenv().VelesUI = nil
    end
    if self.Gui then
        self.Gui:Destroy()
    end
    self:_fire(self.Options.OnUnload)
end

-- ---------------------------------------------------------------------------
-- Section: creation and flow layout
-- ---------------------------------------------------------------------------

local SECTION_HEADER_H = 12
local SECTION_HEADER_GAP = 10
local ROW_INSET_X = 16
local CONTROL_PAD_RIGHT = 16

function Tab:CreateSection(config)
    config = config or {}
    local section = setmetatable({}, Section)
    section.Tab = self
    section.Window = self.Window
    section.Name = config.Name or "SECTION"
    section.Rows = {}

    local column = config.Column
    if column ~= 1 and column ~= 2 then
        local h1, h2 = self.ColumnHeights[1], self.ColumnHeights[2]
        if h1 < h2 then
            column = 1
        elseif h2 < h1 then
            column = 2
        else
            column = (self.ColumnCounts[2] < self.ColumnCounts[1]) and 2 or 1
        end
    end
    section.ColumnIndex = column
    self.ColumnCounts[column] += 1

    local T = self.Window.Theme
    section.Header = trackedLabel(self.page, string.upper(section.Name), 12, T.SectionLabel, 1.15, FONT_MEDIUM)
    section.Header.ZIndex = 4

    section.Frame = new("Frame", {
        Name = "Section_" .. section.Name,
        BackgroundColor3 = T.White,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 3,
    }, self.page)
    corner(section.Frame, RADIUS_CARD)
    hairline(section.Frame, 0.95)
    local cardFrost, cardGradient = frosted(section.Frame, T.White, T.White, RADIUS_CARD, 3, nil, OVERLAY_CARD)
    self.Window:_registerGradient(cardGradient)

    table.insert(self.Sections, section)
    self:_reflow()
    self.Window:_fire(self.Window.Options.OnSectionCreated, section)
    return section
end

function Section:_height()
    return CARD_PAD * 2 + #self.Rows * ROW_H
end

function Tab:_reflow()
    local ys = { 0, 0 }
    for _, section in ipairs(self.Sections) do
        local column = section.ColumnIndex
        local width = self.ColumnWidths[column]
        local x = self.PadLeft + (column > 1 and (self.ColumnWidths[1] + self.ColumnGap) or 0)
        local y = self.PadTop + ys[column]
        section.Header.Position = UDim2.fromOffset(x + 8, y)
        section.Frame.Position = UDim2.fromOffset(x, y + SECTION_HEADER_H + SECTION_HEADER_GAP)
        section.Frame.Size = UDim2.fromOffset(width, section:_height())
        if section.ShadowInner then
            local height = section:_height()
            section.ShadowInner.Position = section.Frame.Position + UDim2.fromOffset(0, 3)
            section.ShadowInner.Size = UDim2.fromOffset(width + 10, height + 10)
            section.ShadowOuter.Position = section.ShadowInner.Position
            section.ShadowOuter.Size = UDim2.fromOffset(width + 20, height + 20)
        end
        ys[column] += SECTION_HEADER_H + SECTION_HEADER_GAP + section:_height() + SECTION_GAP
    end
    self.ColumnHeights = ys

    local bottom = math.max(ys[1], ys[2])
    if bottom > 0 then
        bottom -= SECTION_GAP
    end
    local canvas = math.max(self.ViewHeight, self.PadTop + bottom + PAGE_BOTTOM_PAD)
    self.CanvasHeight = canvas
    if self.page then
        self.page.Size = UDim2.fromOffset(PAGE_W, canvas)
    end
    if self.Window.SelectedTab == self then
        self.Window.Page.CanvasSize = UDim2.fromOffset(0, canvas)
    end
end

function Section:_reflow()
    self.Tab:_reflow()
end

-- Adds one 48px row. A faint inset divider gives the rows their rhythm while
-- the hover wash does the pointing. `config.Clickable` turns the whole row into
-- a button, so a toggle reacts to a click anywhere on its line instead of only
-- on the 40px switch.
function Section:_addRow(name, config)
    config = config or {}
    local T = self.Window.Theme
    local index = #self.Rows + 1
    table.insert(self.Rows, index)

    local clickable = config.Clickable == true
    local sectionWidth = self.Tab.ColumnWidths[self.ColumnIndex]
    local row = new(clickable and "TextButton" or "Frame", {
        Name = "Row_" .. tostring(index),
        Position = UDim2.fromOffset(0, CARD_PAD + (index - 1) * ROW_H),
        Size = UDim2.fromOffset(sectionWidth, ROW_H),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Text = clickable and "" or nil,
        AutoButtonColor = clickable and false or nil,
    }, self.Frame)

    -- Inset hairline between rows, as in the reference. It is deliberately
    -- faint: the rhythm matters, the line itself should barely register.
    if index > 1 then
        new("Frame", {
            Position = UDim2.fromOffset(ROW_INSET_X, 0),
            Size = UDim2.new(1, -ROW_INSET_X * 2, 0, 1),
            BackgroundColor3 = T.Divider,
            BackgroundTransparency = OVERLAY_DIVIDER,
            BorderSizePixel = 0,
            ZIndex = 4,
        }, row)
    end

    local text = label(row, name or "", 16, T.Text, FONT)
    text.Position = UDim2.fromOffset(ROW_INSET_X, 0)
    local reserved = ROW_INSET_X + CONTROL_ZONE + CONTROL_PAD_RIGHT + (config.Extras and 28 or 0)
    text.Size = UDim2.new(1, -reserved, 1, 0)
    text.TextTruncate = Enum.TextTruncate.AtEnd
    text.ZIndex = 5

    -- Hover only. A press wash flashed the whole row on every click, which read
    -- as a blink under the control; the control's own motion is the feedback.
    row.MouseEnter:Connect(function()
        self.Window:_anim(row, { BackgroundTransparency = OVERLAY_HOVER }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        self.Window:_anim(row, { BackgroundTransparency = 1 }, "Hover")
    end)

    if config.Tooltip or config.Description then
        self.Window:_tooltip(row, config.Tooltip or config.Description, text)
    end

    self.Tab:_reflow()
    return row, text
end

-- A rounded control surface anchored to the row's right edge. Every field is
-- a white 4.5% overlay on the glass; hovering lifts it to 6%. No solid grey
-- control fill anywhere in the reference.
function Section:_box(row, width, height)
    local box = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -CONTROL_PAD_RIGHT, 0.5, 0),
        Size = UDim2.fromOffset(width, height or CONTROL_H),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = OVERLAY_INPUT,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, row)
    corner(box, RADIUS_CONTROL)
    hairline(box, 0.97)

    box.MouseEnter:Connect(function()
        self.Window:_anim(box, { BackgroundTransparency = OVERLAY_INPUT_HOVER }, "Hover")
    end)
    box.MouseLeave:Connect(function()
        self.Window:_anim(box, { BackgroundTransparency = OVERLAY_INPUT }, "Hover")
    end)
    return box
end

-- Three-dot "extra options" button that sits 16px left of the control.
local function flagSlug(text)
    return string.lower(tostring(text or ""))
        :gsub("[^%w]+", "_")
        :gsub("^_+", "")
        :gsub("_+$", "")
end

-- Three-dot button. New Extras format:
--   Extras = { Title = "Aimbot", Options = {
--       { Type = "Slider", Name = "Smoothness", Min = 0, Max = 100, Default = 35, Suffix = "%" },
--       { Type = "Toggle", Name = "Auto wall", Default = false },
--       { Type = "Dropdown", Name = "Priority", Options = { "Head", "Nearest" } },
--   } }
-- Legacy { Text = ..., Callback = ... } entries still open a compact menu.
function Section:_extras(row, controlWidth, config, reset, mainApi, asPopup)
    local extras = config.Extras
    if extras == nil then
        return nil
    end
    local T = self.Window.Theme
    local window = self.Window

    local optionDefs
    if type(extras) == "table" then
        if type(extras.Options) == "table" then
            optionDefs = extras.Options
        elseif type(extras[1]) == "table" and extras[1].Type then
            optionDefs = extras
        end
    end

    local extraApis = {}
    if optionDefs then
        for _, def in ipairs(optionDefs) do
            local name = def.Name or def.Text or "Option"
            local flag = def.Flag
            if not flag and config.Flag then
                flag = tostring(config.Flag) .. "_" .. flagSlug(name)
            end

            local api
            if def.Type == "Toggle" then
                local default = def.Default == true
                local value = default
                api = { Type = "Toggle", Name = name, Flag = flag, Default = default, Value = value }
                function api.Set(newValue, silent)
                    value = newValue == true
                    api.Value = value
                    if flag then
                        window:_valueChanged(flag, value)
                    end
                    if not silent then
                        window:_fire(def.Callback, value, api)
                    end
                end
                api.Get = function()
                    return value
                end
            elseif def.Type == "Slider" then
                local min = tonumber(def.Min) or 0
                local max = tonumber(def.Max) or 100
                if max <= min then
                    max = min + 1
                end
                local default = tonumber(def.Default) or min
                local value = default
                api = {
                    Type = "Slider",
                    Name = name,
                    Flag = flag,
                    Default = default,
                    Min = min,
                    Max = max,
                    Value = value,
                }
                function api.Set(newValue, silent)
                    local numeric = tonumber(newValue) or min
                    value = roundToStep(numeric, min, max, def.Step)
                    if def.Decimals == nil and (def.Step or 1) >= 1 then
                        value = math.floor(value + 0.5)
                    end
                    api.Value = value
                    if flag then
                        window:_valueChanged(flag, value)
                    end
                    if not silent then
                        window:_fire(def.Callback, value, api)
                    end
                end
                api.Get = function()
                    return value
                end
            elseif def.Type == "Dropdown" then
                local choices = normalizeOptions(def.Options)
                local default = def.Default
                if default == nil and choices[1] then
                    default = choices[1].Value
                end
                local value = default
                api = {
                    Type = "Dropdown",
                    Name = name,
                    Flag = flag,
                    Default = default,
                    Options = choices,
                    Value = value,
                }
                function api.Set(newValue, silent)
                    value = newValue
                    api.Value = value
                    if flag then
                        window:_valueChanged(flag, value)
                    end
                    if not silent then
                        window:_fire(def.Callback, value, api)
                    end
                end
                api.Get = function()
                    return value
                end
            end

            if api then
                extraApis[name] = api
                if flag then
                    window.Controls[flag] = api
                    window:_valueChanged(flag, api.Value)
                end
            end
        end
    end

    local anchor
    local arrow
    local popupOpen = false

    local function openOptions()
        local position = window:_toDesign(anchor.AbsolutePosition)
        if optionDefs then
            local options = {}
            for _, def in ipairs(optionDefs) do
                local api = extraApis[def.Name or def.Text or "Option"]
                if def.Type == "Button" then
                    table.insert(options, {
                        Type = "Button",
                        Name = def.Name or def.Text or "Action",
                        Accent = def.Accent,
                        Muted = def.Muted,
                        OnClick = def.OnClick,
                    })
                elseif api then
                    table.insert(options, {
                        Type = def.Type,
                        Name = api.Name,
                        Min = def.Min,
                        Max = def.Max,
                        Decimals = def.Decimals,
                        Suffix = def.Suffix,
                        Step = def.Step,
                        Format = def.Format,
                        Options = def.Options,
                        Get = function()
                            return api.Get()
                        end,
                        Set = function(value)
                            api.Set(value)
                        end,
                    })
                end
            end
            local panelWidth = extras.Width or 268
            window:_optionPanel({
                Name = "Extras_" .. tostring(config.Name or "Feature"),
                Width = panelWidth,
                MaxHeight = extras.MaxHeight,
                X = position.X + 20 - panelWidth,
                Y = position.Y + 26,
                AnchorY = position.Y + 22,
                Options = options,
                OnClose = asPopup and function()
                    popupOpen = false
                    if arrow then
                        window:_recolorIcon(arrow, T.TextDim, ANIM.Hover)
                    end
                end or nil,
            })
            return
        end

        local items = {}
        for _, extra in ipairs(extras) do
            table.insert(items, {
                Text = extra.Text or extra.Name or "Action",
                OnClick = function()
                    window:_fire(extra.Callback)
                end,
            })
        end
        if #items == 0 then
            return
        end
        local width = 180
        window:_menu({
            X = position.X + 20 - width,
            Y = position.Y + 26,
            AnchorY = position.Y + 22,
            Width = width,
            Items = items,
            ShowChecks = false,
        })
    end

    if asPopup then
        -- Whole-row popup: the chevron sits where the three-dot button would,
        -- and the row itself opens the panel. The arrow turns accent while the
        -- panel is open so the active element reads at a glance.
        arrow = chevron(row, 11, T.TextDim, "right", 1.6)
        arrow.AnchorPoint = Vector2.new(0, 0.5)
        arrow.Position = UDim2.new(1, -CONTROL_PAD_RIGHT - 11, 0.5, 0)
        arrow.ZIndex = 6
        anchor = arrow

        local hit = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 7,
        }, row)
        hit.MouseButton1Click:Connect(function()
            popupOpen = true
            window:_recolorIcon(arrow, T.AccentIcon, ANIM.Hover)
            openOptions()
        end)
        row.MouseEnter:Connect(function()
            if popupOpen then
                return
            end
            window:_anim(arrow, { Position = UDim2.new(1, -CONTROL_PAD_RIGHT - 9, 0.5, 0) }, "Hover")
            window:_recolorIcon(arrow, T.Text, ANIM.Hover)
        end)
        row.MouseLeave:Connect(function()
            if popupOpen then
                return
            end
            window:_anim(arrow, { Position = UDim2.new(1, -CONTROL_PAD_RIGHT - 11, 0.5, 0) }, "Hover")
            window:_recolorIcon(arrow, T.TextDim, ANIM.Hover)
        end)
    else
        local button = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -(CONTROL_PAD_RIGHT + controlWidth + 12), 0.5, 0),
            Size = UDim2.fromOffset(20, 24),
            BackgroundColor3 = T.White,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, row)
        corner(button, RADIUS_CONTROL)

        -- Lucide `ellipsis` renders in an 18px box; centre that on the 20x24 button.
        local holder = dots(button, T.TextMuted, 3, 2)
        holder.Position = UDim2.fromOffset(1, 3)
        holder.ZIndex = 8
        table.insert(window._dotGroups, { Dots = holder, Row = row })

        -- Secondary actions rest dim so the row advertises them without shouting.
        -- The reveal is driven by the row *and* every button inside it (moving onto
        -- the toggle, track or value box fires the row's MouseLeave), and the
        -- delayed hide checks the pointer is really outside the row before dimming.
        local function dotsAlpha(alpha)
            window:_iconAlpha(holder, alpha, ANIM.Hover)
        end
        window:_iconAlpha(holder, DOT_REST_ALPHA)

        local hideToken = 0
        local function pointerInsideRow()
            local m = window:_toDesignMouse(UserInputService:GetMouseLocation())
            local p = window:_toDesign(row.AbsolutePosition)
            local s = row.AbsoluteSize / (window.Scale or 1)
            return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
        end
        local function reveal()
            hideToken += 1
            dotsAlpha(DOT_HOVER_ALPHA)
        end
        local function scheduleHide()
            hideToken += 1
            local mine = hideToken
            task.delay(0.05, function()
                if mine ~= hideToken or not row.Parent then
                    return
                end
                if pointerInsideRow() then
                    return
                end
                dotsAlpha(DOT_REST_ALPHA)
            end)
        end
        row.MouseEnter:Connect(reveal)
        row.MouseLeave:Connect(scheduleHide)
        for _, obj in ipairs(row:GetDescendants()) do
            if obj:IsA("GuiObject") then
                obj.MouseEnter:Connect(reveal)
                obj.MouseLeave:Connect(scheduleHide)
            end
        end

        window:_pressable(button, 1, 0.96)
        anchor = button
        button.MouseButton1Click:Connect(openOptions)
    end

    extraApis.Open = openOptions

    if mainApi then
        mainApi.Extras = extraApis
    end
    return extraApis
end

-- ---------------------------------------------------------------------------
-- Controls
-- ---------------------------------------------------------------------------

function Section:CreateToggle(config)
    config = config or {}
    local T = self.Window.Theme
    local flag = config.Flag
    local default = config.Default == true
    local value = default
    -- The row itself is the button, so the label, the empty space and the
    -- switch all toggle it.
    local row = self:_addRow(config.Name or "Enabled", {
        Clickable = true,
        Tooltip = config.Tooltip,
        Description = config.Description,
        Extras = config.Extras,
    })

    -- 40x24 keeps the reference's ~1.6 pill ratio, and the 20px thumb leaves
    -- the same thin 2px rim the reference has. The switch is flat: accent track,
    -- no bloom or outer glow.
    local track = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -CONTROL_PAD_RIGHT, 0.5, 0),
        Size = UDim2.fromOffset(40, 24),
        BackgroundColor3 = T.ToggleOff,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, row)
    corner(track, 999)

    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromOffset(2, 12),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = T.KnobOff,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, track)
    corner(knob, 999)

    local api = { Flag = flag, Default = default, Value = value }

    local function render()
        self.Window:_anim(track, {
            BackgroundColor3 = value and T.Accent or T.ToggleOff,
        }, "Hover")
        self.Window:_anim(knob, {
            Position = UDim2.fromOffset(value and 18 or 2, 12),
            BackgroundColor3 = value and T.ToggleKnobOn or T.KnobOff,
        }, "Hover")
    end

    -- Hover feedback is colour only. The knob never changes size: a growing or
    -- shrinking pill reads as a bounce even when the tween itself is smooth.
    -- Press feedback is the row wash from `_addRow`, not the switch.
    row.MouseEnter:Connect(function()
        self.Window:_anim(knob, {
            BackgroundColor3 = value and T.ToggleKnobOn or T.Text,
        }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        self.Window:_anim(knob, {
            BackgroundColor3 = value and T.ToggleKnobOn or T.KnobOff,
        }, "Hover")
    end)

    function api.Set(newValue, silent)
        value = newValue == true
        api.Value = value
        render()
        if flag then
            self.Window:_valueChanged(flag, value)
        end
        if not silent then
            self.Window:_fire(config.Callback, value, api)
        end
    end
    api.Get = function()
        return value
    end

    row.MouseButton1Click:Connect(function()
        api.Set(not value, false)
    end)

    if flag then
        self.Window.Controls[flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Toggle")
    api.Set(default, true)
    api.Extras = self:_extras(row, 40, config, function()
        api.Set(default, false)
    end, api)
    return api
end

function Section:CreateSlider(config)
    config = config or {}
    local T = self.Window.Theme
    local flag = config.Flag
    local min = tonumber(config.Min) or 0
    local max = tonumber(config.Max) or 100
    if max <= min then
        max = min + 1
    end
    local default = tonumber(config.Default) or min
    local value = default
    local row = self:_addRow(config.Name or "Slider", config)

    local boxWidth = SLIDER_VALUE_W
    local trackW = SLIDER_ZONE - boxWidth - SLIDER_GAP

    -- The reference value chip is almost card-coloured; the white number, not
    -- a lighter fill, is what makes it read as a control.
    local valueBox = self:_box(row, boxWidth, CONTROL_H)
    local valueLabel = label(valueBox, "", 16, T.ValueText, FONT, Enum.TextXAlignment.Center, Enum.TextYAlignment.Center)
    valueLabel.Size = UDim2.fromScale(1, 1)
    valueLabel.ZIndex = 7

    local editBox = new("TextBox", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 16,
        Font = FONT,
        TextColor3 = T.TextBright,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ClearTextOnFocus = false,
        Visible = false,
        ZIndex = 8,
    }, valueBox)

    local trackHolder = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -(CONTROL_PAD_RIGHT + boxWidth + SLIDER_GAP), 0.5, 0),
        Size = UDim2.fromOffset(trackW, CONTROL_H),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, row)

    local track = new("Frame", {
        Position = UDim2.fromOffset(0, 13),
        Size = UDim2.new(1, 0, 0, 4),
        BackgroundColor3 = T.Track,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, trackHolder)
    corner(track, 2)

    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, track)
    corner(fill, 2)

    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(0, 2),
        Size = UDim2.fromOffset(15, 15),
        BackgroundColor3 = T.White,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, track)
    corner(knob, 999)

    local api = { Flag = flag, Default = default, Min = min, Max = max, Value = value }

    local dragging = false
    local hovering = false
    local painted = false

    -- While dragging, `dragFraction` is the raw cursor fraction (0..1) and the
    -- fill/thumb follow it 1:1 with the pointer. Rendering from the rounded
    -- value instead made the thumb crawl in uneven 1px/2px steps: `trackW` is
    -- not a multiple of the value range, so an integer value maps to ~0.94px and
    -- rounding produced an irregular rhythm. Scale-based UDim2 also resolves
    -- sub-pixel, so the travel is continuous rather than pixel-quantised.
    -- Programmatic sets glide over `Slide`, and the first paint snaps so a
    -- slider never grows out of nothing on creation.
    local dragFraction = nil
    local function render()
        local fraction = dragFraction or math.clamp((value - min) / (max - min), 0, 1)
        local size = UDim2.new(fraction, 0, 1, 0)
        local position = UDim2.new(fraction, 0, 0.5, 0)
        if dragging or not painted then
            fill.Size = size
            knob.Position = position
        else
            self.Window:_anim(fill, { Size = size }, "Slide")
            self.Window:_anim(knob, { Position = position }, "Slide")
        end
        painted = true
        if not editBox.Visible then
            valueLabel.Text = formatNumber(value, config)
        end
    end

    local function setDragging(active)
        dragging = active
        if not active then
            dragFraction = nil
            render()
        end
        self.Window:_anim(valueLabel, { TextColor3 = T.ValueText }, "Hover")
    end
    -- Values are light grey at rest, like the reference; only the thumb moves.
    local function enterRow()
        hovering = true
        if not dragging then
            self.Window:_anim(valueLabel, { TextColor3 = T.ValueText }, "Hover")
        end
    end
    local function leaveRow()
        hovering = false
        if not dragging then
            self.Window:_anim(valueLabel, { TextColor3 = T.ValueText }, "Hover")
        end
    end
    local function valueFromMouse()
        local mouse = UserInputService:GetMouseLocation()
        local design = self.Window:_toDesignMouse(mouse)
        local left = self.Window:_toDesign(trackHolder.AbsolutePosition).X
        if trackW <= 0 then
            return
        end
        local fraction = math.clamp((design.X - left) / trackW, 0, 1)
        -- Drive the visual from the raw fraction so the thumb tracks the
        -- pointer exactly; `api.Set` keeps the rounded value for the label and
        -- config.
        dragFraction = fraction
        api.Set(min + fraction * (max - min), false)
    end

    local dragConnection = nil
    local function stopDrag()
        if dragConnection then
            dragConnection:Disconnect()
            dragConnection = nil
        end
    end

    trackHolder.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            -- A programmatic Slide tween still writing Size/Position would
            -- fight the direct drag writes for its remaining duration.
            self.Window:_stopTweens(fill, { "Size" })
            self.Window:_stopTweens(knob, { "Position" })
            setDragging(true)
            valueFromMouse()
            -- Sample once per frame at the freshest cursor position. Reading
            -- GetMouseLocation() from InputChanged returned the same
            -- end-of-frame point for every event in a frame, so a fast drag
            -- landed in uneven jumps instead of following the pointer.
            stopDrag()
            dragConnection = RunService.RenderStepped:Connect(function()
                if not dragging or not trackHolder.Parent then
                    stopDrag()
                    return
                end
                valueFromMouse()
            end)
        end
    end)
    -- If the row is destroyed mid-drag, drop the render connection so it can
    -- never touch a destroyed fill.
    trackHolder.Destroying:Connect(stopDrag)
    self.Window:_connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            setDragging(false)
            stopDrag()
        end
    end)
    -- Alt-tabbing away mid-drag can swallow InputEnded; stop anyway so the
    -- thumb never keeps following a cursor with no button held.
    self.Window:_connect(UserInputService.WindowFocusReleased, function()
        setDragging(false)
        stopDrag()
    end)

    function api.Set(newValue, silent)
        local numeric = tonumber(newValue)
        if numeric == nil then
            numeric = min
        end
        value = roundToStep(numeric, min, max, config.Step)
        if config.Decimals == nil and (config.Step or 1) >= 1 then
            value = math.floor(value + 0.5)
        end
        api.Value = value
        render()
        if flag then
            self.Window:_valueChanged(flag, value)
        end
        if not silent then
            self.Window:_fire(config.Callback, value, api)
        end
    end
    api.Get = function()
        return value
    end
    api.Increment = function(delta)
        api.Set(value + (delta or 1), false)
    end
    api.Decrement = function(delta)
        api.Set(value - (delta or 1), false)
    end

    valueBox.MouseButton1Click:Connect(function()
        editBox.Text = tostring(value)
        editBox.Visible = true
        valueLabel.Visible = false
        self.Window:_focus(valueBox, true)
        editBox:CaptureFocus()
    end)
    editBox.FocusLost:Connect(function()
        editBox.Visible = false
        valueLabel.Visible = true
        self.Window:_focus(valueBox, false)
        local parsed = tonumber((editBox.Text:gsub("[^%d%.%-]", "")))
        if parsed then
            api.Set(parsed, false)
        else
            render()
        end
    end)

    if flag then
        self.Window.Controls[flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Slider")
    api.Set(default, true)
    api.Extras = self:_extras(row, SLIDER_ZONE, config, function()
        api.Set(default, false)
    end, api)
    -- Attached after the extras button exists so hovering it keeps the row lit.
    self.Window:_hoverRegion(row, enterRow, leaveRow)
    return api
end

function Section:CreateDropdown(config)
    config = config or {}
    local T = self.Window.Theme
    local flag = config.Flag
    local multi = config.Multi == true or config.MultiSelect == true
    local options = normalizeOptions(config.Options)
    local default
    if multi then
        default = type(config.Default) == "table" and copyTable(config.Default) or {}
    else
        default = config.Default
        if default == nil and options[1] then
            default = options[1].Value
        end
    end

    local value = multi and {} or default
    local row = self:_addRow(config.Name or "Dropdown", config)

    local box = self:_box(row, CONTROL_ZONE, CONTROL_H)
    local clip = new("Frame", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.fromOffset(CONTROL_ZONE - 40, CONTROL_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 7,
    }, box)
    local valueText = label(clip, "", 16, T.TextMuted, FONT)
    valueText.Position = UDim2.fromOffset(0, 0)
    valueText.Size = UDim2.fromOffset(300, CONTROL_H)
    valueText.ZIndex = 7

    local chev = chevron(box, 10, T.TextMuted, "down", 1.6)
    chev.Position = UDim2.fromOffset(CONTROL_ZONE - 22, 10)
    chev.ZIndex = 8

    local api = { Flag = flag, Multi = multi, Options = options, Default = default, Value = value }
    local menu

    local function isSelected(optionValue)
        if multi then
            for _, selected in ipairs(value) do
                if selected == optionValue then
                    return true
                end
            end
            return false
        end
        return value == optionValue
    end

    local function display()
        if multi then
            local names = {}
            for _, option in ipairs(options) do
                if isSelected(option.Value) then
                    table.insert(names, option.Text)
                end
            end
            if #names == 0 then
                return config.Placeholder or "None"
            end
            -- Join the selected labels and let the clipped field truncate them,
            -- matching the reference's "Damage, Hit Chan…" summary.
            return table.concat(names, ", ")
        end
        for _, option in ipairs(options) do
            if option.Value == value then
                return option.Text
            end
        end
        if value == nil then
            return config.Placeholder or "None"
        end
        return tostring(value)
    end

    local function render()
        valueText.Text = display()
        local empty = multi and #value == 0 or (not multi and value == nil)
        valueText.TextColor3 = empty and T.TextDim or T.TextMuted
    end

    local function apply(newValue, silent)
        if multi then
            local list = {}
            if type(newValue) == "table" then
                for _, option in ipairs(options) do
                    for _, selected in ipairs(newValue) do
                        if selected == option.Value then
                            table.insert(list, option.Value)
                            break
                        end
                    end
                end
            end
            value = list
        else
            value = newValue
        end
        api.Value = value
        render()
        if flag then
            self.Window:_valueChanged(flag, multi and copyTable(value) or value)
        end
        if not silent then
            self.Window:_fire(config.Callback, multi and copyTable(value) or value, api)
        end
    end
    api.Set = apply
    api.Get = function()
        return multi and copyTable(value) or value
    end

    box.MouseButton1Click:Connect(function()
        local position = self.Window:_toDesign(box.AbsolutePosition)
        local longest = 0
        for _, option in ipairs(options) do
            local width = TextService:GetTextSize(option.Text, 16, FONT, Vector2.new(2000, 100)).X
            if width > longest then
                longest = width
            end
        end
        local width = math.clamp(math.ceil(longest) + 44, CONTROL_ZONE, 260)
        local items = {}
        menu = nil
        for index, option in ipairs(options) do
            items[index] = {
                Text = option.Text,
                Selected = isSelected(option.Value),
                KeepOpen = multi,
                OnClick = function()
                    if multi then
                        local present = false
                        local list = {}
                        for _, selected in ipairs(value) do
                            if selected == option.Value then
                                present = true
                            else
                                table.insert(list, selected)
                            end
                        end
                        if not present then
                            table.insert(list, option.Value)
                        end
                        apply(list, false)
                        if menu and menu.Items[index] then
                            menu.Items[index].SetSelected(isSelected(option.Value))
                        end
                    else
                        apply(option.Value, false)
                    end
                end,
            }
        end
        self.Window:_turnChevron(chev, true)
        self.Window:_focus(box, true)
        menu = self.Window:_menu({
            X = position.X,
            Y = position.Y + 34,
            AnchorY = position.Y + CONTROL_H,
            Width = width,
            Items = items,
            ShowChecks = true,
            OnClose = function()
                self.Window:_turnChevron(chev, false)
                self.Window:_focus(box, false)
            end,
        })
    end)

    if flag then
        self.Window.Controls[flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Dropdown")
    apply(default, true)
    api.Extras = self:_extras(row, CONTROL_ZONE, config, function()
        apply(multi and copyTable(default) or default, false)
    end, api)
    return api
end

function Section:CreateButton(config)
    config = config or {}
    local T = self.Window.Theme
    local row = self:_addRow(config.Name or "Action", config)
    local width = config.Width or 120

    local box = self:_box(row, width, CONTROL_H)
    local tint = T.Text
    if config.Danger then
        tint = T.Red
    elseif config.Success then
        tint = T.Green
    elseif config.Accent then
        tint = T.Accent
    end
    local text = label(box, config.Text or config.ButtonText or "Click", 16, tint, FONT, Enum.TextXAlignment.Center, Enum.TextYAlignment.Center)
    text.Size = UDim2.fromScale(1, 1)
    text.ZIndex = 7

    local api = { Flag = config.Flag, Name = config.Name }
    box.MouseButton1Click:Connect(function()
        self.Window:_fire(config.Callback, api)
    end)

    if config.Flag then
        self.Window.Controls[config.Flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Button")
    api.Extras = self:_extras(row, width, config, config.OnReset, api)
    return api
end

function Section:CreateTextbox(config)
    config = config or {}
    local T = self.Window.Theme
    local flag = config.Flag
    local value = tostring(config.Default or "")
    local row = self:_addRow(config.Name or "Text", config)
    local width = config.Width or CONTROL_ZONE

    local box = self:_box(row, width, CONTROL_H)
    local input = new("TextBox", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -24, 1, 0),
        BackgroundTransparency = 1,
        Text = value,
        PlaceholderText = config.Placeholder or "",
        PlaceholderColor3 = T.TextDim,
        TextColor3 = T.Text,
        TextSize = 16,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ClearTextOnFocus = false,
        ZIndex = 7,
    }, box)

    local api = { Flag = flag, Default = value, Value = value }
    local function apply(newValue, silent)
        value = tostring(newValue or "")
        api.Value = value
        input.Text = value
        if flag then
            self.Window:_valueChanged(flag, value)
        end
        if not silent then
            self.Window:_fire(config.Callback, value, api)
        end
    end
    api.Set = apply
    api.Get = function()
        return value
    end
    input.FocusLost:Connect(function()
        self.Window:_focus(box, false)
        apply(input.Text, false)
    end)
    input.Focused:Connect(function()
        self.Window:_focus(box, true)
    end)

    if flag then
        self.Window.Controls[flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Textbox")
    api.Extras = self:_extras(row, width, config, function()
        apply(config.Default or "", false)
    end, api)
    return api
end

function Section:CreateKeybind(config)
    config = config or {}
    local T = self.Window.Theme
    local flag = config.Flag
    local default = config.Default
    local value = default
    local listening = false
    local row = self:_addRow(config.Name or "Keybind", config)

    local box = self:_box(row, 96, CONTROL_H)
    local display = label(box, "", 16, T.Text, FONT, Enum.TextXAlignment.Center, Enum.TextYAlignment.Center)
    display.Size = UDim2.fromScale(1, 1)
    display.ZIndex = 7

    local api = { Flag = flag, Default = default, Value = value }

    local function keyName()
        if typeof(value) == "EnumItem" then
            return value.Name
        end
        return "None"
    end

    local function render()
        display.Text = listening and "Press a key" or keyName()
        display.TextColor3 = listening and T.Accent or (value and T.Text or T.TextDim)
    end

    function api.Set(newValue, silent)
        value = newValue
        api.Value = newValue
        render()
        if flag then
            self.Window:_valueChanged(flag, newValue)
        end
        if not silent then
            self.Window:_fire(config.Callback, newValue, api)
        end
    end
    api.Get = function()
        return value
    end

    box.MouseButton1Click:Connect(function()
        listening = true
        self.Window:_focus(box, true)
        render()
    end)

    self.Window:_connect(UserInputService.InputBegan, function(input)
        if not listening then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        listening = false
        self.Window:_focus(box, false)
        if input.KeyCode == Enum.KeyCode.Escape then
            api.Set(nil, false)
        else
            api.Set(input.KeyCode, false)
        end
    end)

    if flag then
        self.Window.Controls[flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Keybind")
    render()
    api.Extras = self:_extras(row, 92, config, function()
        api.Set(default, false)
    end, api)
    return api
end

function Section:CreateColorPicker(config)
    config = config or {}
    local T = self.Window.Theme
    local flag = config.Flag
    local default = typeof(config.Default) == "Color3" and config.Default or T.Accent
    local value = default
    local alpha = math.clamp(tonumber(config.Alpha) or 1, 0, 1)
    local row = self:_addRow(config.Name or "Color", config)
    local swatchWidth = config.Width or 48

    local swatch = self:_box(row, swatchWidth, CONTROL_H)
    -- The swatch is the colour itself. The old fill was inset 3px inside the
    -- dark control box, which read as a thick outline; the fill now covers the
    -- whole swatch and carries the single 1px hairline. A checkerboard sits
    -- underneath so a translucent colour reads as transparent.
    for _, child in ipairs(swatch:GetChildren()) do
        if child:IsA("UIStroke") then
            child:Destroy()
        end
    end
    checkerboard(swatch, swatchWidth, CONTROL_H, 6, RADIUS_CONTROL, 6)
    local fill = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = value,
        BackgroundTransparency = 1 - alpha,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, swatch)
    corner(fill, RADIUS_CONTROL)
    hairline(fill)

    local hue, saturation, brightness = value:ToHSV()
    local api = { Flag = flag, Default = default, Value = value, Alpha = alpha }
    local closePopup
    -- Assigned when the popup is built; the standalone swatch has none of them.
    local preview, alphaFill, alphaKnob, alphaStrip

    local function update(silent)
        value = Color3.fromHSV(hue, saturation, brightness)
        api.Value = value
        api.Alpha = alpha
        fill.BackgroundColor3 = value
        fill.BackgroundTransparency = 1 - alpha
        if preview then
            preview.BackgroundColor3 = value
            preview.BackgroundTransparency = 1 - alpha
        end
        if alphaFill then
            alphaFill.BackgroundColor3 = value
        end
        if alphaKnob then
            alphaKnob.Position = UDim2.fromOffset(alpha * 200, 5)
        end
        if flag then
            self.Window:_valueChanged(flag, value)
        end
        if not silent then
            self.Window:_fire(config.Callback, value, api)
        end
    end
    api.Set = function(newValue, silent)
        if typeof(newValue) == "Color3" then
            value = newValue
            hue, saturation, brightness = value:ToHSV()
            update(silent)
        end
    end
    api.Get = function()
        return value
    end
    api.GetAlpha = function()
        return alpha
    end
    api.SetAlpha = function(newAlpha, silent)
        local numeric = tonumber(newAlpha)
        if numeric then
            alpha = math.clamp(numeric, 0, 1)
        end
        update(silent)
    end

    local function close()
        if closePopup then
            local destroy = closePopup
            closePopup = nil
            destroy()
        end
        -- Clear the shared slot here, not in the swatch handler: closing via the
        -- overlay or a second picker used to leave `ColorPopup` stale, so the
        -- next click only cleared it and a second click was needed to reopen.
        if self.Window.ColorPopup == close then
            self.Window.ColorPopup = nil
        end
    end

    local function open()
        self.Window:_dismissTooltip()
        self.Window:_closeMenu()
        if self.Window.ColorPopup and self.Window.ColorPopup ~= close then
            self.Window.ColorPopup()
        end
        close()

        local position = self.Window:_toDesign(swatch.AbsolutePosition)
        local panelWidth, panelHeight = 224, 240
        local px = math.clamp(position.X + swatchWidth - panelWidth, 8, DESIGN_W - 8 - panelWidth)
        local py = math.clamp(position.Y + 32, 8, DESIGN_H - 8 - panelHeight)

        local overlay = new("TextButton", {
            Name = "ColorOverlay",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 210,
        }, self.Window.PopupLayer)

        local panel = new("Frame", {
            Name = "ColorPicker",
            Position = UDim2.fromOffset(px, py),
            Size = UDim2.fromOffset(panelWidth, panelHeight),
            BackgroundColor3 = T.Popup,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 211,
            -- A Frame does not sink input by default, and the Frost/hairline
            -- children are inactive too. Without this, a press anywhere on the
            -- panel body passed straight through to the overlay and closed the
            -- picker instead of selecting a colour.
            Active = true,
        }, self.Window.PopupLayer)
        corner(panel, RADIUS_WINDOW)
        hairline(panel, 0.95)

        -- Close on press, not click: a click fires on release, so dragging the
        -- SV square or hue strip and letting go over the overlay used to close
        -- the picker mid-drag. The rectangle test is a second line of defence:
        -- even if a child surface forwards the press, a point inside the panel
        -- never closes it.
        overlay.MouseButton1Down:Connect(function()
            -- A press inside the panel (including its frost/hairline children)
            -- must never dismiss it; only a press on the surrounding overlay
            -- does. The panel is also `Active` so most such presses never reach
            -- here at all.
            if self.Window:_insideGui(UserInputService:GetMouseLocation(), panel) then
                return
            end
            close()
        end)
        local colorFrost = flatFrost(panel, T.PopupSurface, RADIUS_WINDOW, 211, 0.02)
        local _, colorCardGradient = frosted(panel, T.White, T.White, RADIUS_WINDOW, 211, nil, OVERLAY_CARD)
        self.Window:_registerGradient(colorCardGradient)
        local popupSurface = self.Window:_registerSurface(colorFrost, 0.02, 0)

        local sv = new("Frame", {
            Position = UDim2.fromOffset(12, 12),
            Size = UDim2.fromOffset(200, 140),
            BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 212,
        }, panel)
        corner(sv, RADIUS_CONTROL)

        -- Roblox clips descendants to the parent's rectangle, not its rounded
        -- corners, so the two gradient overlays carry the same radius as `sv`.
        -- All three share the same rect and radius, which keeps the composite
        -- corners clean without a hue fringe.
        local white = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 213,
        }, sv)
        corner(white, RADIUS_CONTROL)
        new("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, white)

        local black = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            ZIndex = 214,
        }, sv)
        corner(black, RADIUS_CONTROL)
        new("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
        }, black)

        local pointer = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(saturation * 200, (1 - brightness) * 140),
            Size = UDim2.fromOffset(10, 10),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 215,
        }, sv)
        corner(pointer, 999)
        stroke(pointer, T.White, 1.6)

        local hueStrip = new("Frame", {
            Position = UDim2.fromOffset(12, 162),
            Size = UDim2.fromOffset(200, 10),
            BorderSizePixel = 0,
            ZIndex = 212,
        }, panel)
        corner(hueStrip, 5)
        local hueKeys = {}
        for i = 0, 6 do
            table.insert(hueKeys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
        end
        new("UIGradient", { Color = ColorSequence.new(hueKeys) }, hueStrip)

        local hueKnob = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(hue * 200, 5),
            Size = UDim2.fromOffset(12, 16),
            BackgroundColor3 = T.White,
            BorderSizePixel = 0,
            ZIndex = 215,
        }, hueStrip)
        corner(hueKnob, 4)
        stroke(hueKnob, C(0, 0, 0), 1, 0.6)

        -- Alpha strip: a checkerboard under a colour→transparent gradient, so
        -- the left end reads as fully see-through and the right end as solid
        -- colour. It mirrors the hue strip's shape and knob.
        alphaStrip = new("Frame", {
            Position = UDim2.fromOffset(12, 178),
            Size = UDim2.fromOffset(200, 10),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 212,
        }, panel)
        corner(alphaStrip, 5)
        checkerboard(alphaStrip, 200, 10, 5, 5, 213)

        alphaFill = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = value,
            BorderSizePixel = 0,
            ZIndex = 214,
        }, alphaStrip)
        corner(alphaFill, 5)
        new("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
        }, alphaFill)

        alphaKnob = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(alpha * 200, 5),
            Size = UDim2.fromOffset(12, 16),
            BackgroundColor3 = T.White,
            BorderSizePixel = 0,
            ZIndex = 215,
        }, alphaStrip)
        corner(alphaKnob, 4)
        stroke(alphaKnob, C(0, 0, 0), 1, 0.6)

        local previewChecker = checkerboard(panel, 30, 30, 5, RADIUS_CONTROL, 211)
        previewChecker.Position = UDim2.fromOffset(12, 196)
        preview = new("Frame", {
            Position = UDim2.fromOffset(12, 196),
            Size = UDim2.fromOffset(30, 30),
            BackgroundColor3 = value,
            BackgroundTransparency = 1 - alpha,
            BorderSizePixel = 0,
            ZIndex = 212,
        }, panel)
        corner(preview, RADIUS_CONTROL)
        hairline(preview)

        -- Editable value field + a small HEX/RGB switch. Both formats parse:
        -- `#9E86CA` (hash optional) or `rgb(158, 134, 202)` / `158, 134, 202`.
        local displayMode = "hex"
        local field = new("TextBox", {
            Position = UDim2.fromOffset(50, 196),
            Size = UDim2.fromOffset(120, 30),
            BackgroundColor3 = T.White,
            BackgroundTransparency = OVERLAY_INPUT,
            BorderSizePixel = 0,
            Text = "",
            TextSize = 12,
            Font = FONT,
            TextColor3 = T.Text,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            ClearTextOnFocus = false,
            ZIndex = 213,
        }, panel)
        corner(field, RADIUS_CONTROL)
        hairline(field, 0.97)

        local modeButton = new("TextButton", {
            Position = UDim2.fromOffset(174, 196),
            Size = UDim2.fromOffset(38, 30),
            BackgroundColor3 = T.White,
            BackgroundTransparency = OVERLAY_INPUT,
            BorderSizePixel = 0,
            Text = "HEX",
            TextSize = 10,
            Font = FONT_MEDIUM,
            TextColor3 = T.TextMuted,
            AutoButtonColor = false,
            ZIndex = 213,
        }, panel)
        corner(modeButton, RADIUS_CONTROL)
        hairline(modeButton, 0.97)
        modeButton.MouseEnter:Connect(function()
            self.Window:_anim(modeButton, {
                BackgroundTransparency = OVERLAY_INPUT_HOVER,
                TextColor3 = T.Text,
            }, "Hover")
        end)
        modeButton.MouseLeave:Connect(function()
            self.Window:_anim(modeButton, {
                BackgroundTransparency = OVERLAY_INPUT,
                TextColor3 = T.TextMuted,
            }, "Hover")
        end)
        field.Focused:Connect(function()
            self.Window:_anim(field, { BackgroundTransparency = OVERLAY_INPUT_HOVER }, "Hover")
        end)
        field.FocusLost:Connect(function()
            self.Window:_anim(field, { BackgroundTransparency = OVERLAY_INPUT }, "Hover")
        end)

        local function parseColor(text)
            text = tostring(text or ""):gsub("%s", "")
            local hex = text:match("^#?(%x%x%x%x%x%x)$")
            if hex then
                return Color3.fromRGB(
                    tonumber(hex:sub(1, 2), 16),
                    tonumber(hex:sub(3, 4), 16),
                    tonumber(hex:sub(5, 6), 16)
                )
            end
            local r, g, b = text:match("^rgb%((%d+),(%d+),(%d+)%)$")
            if not r then
                r, g, b = text:match("^(%d+),(%d+),(%d+)$")
            end
            if r then
                return Color3.fromRGB(
                    math.clamp(tonumber(r), 0, 255),
                    math.clamp(tonumber(g), 0, 255),
                    math.clamp(tonumber(b), 0, 255)
                )
            end
            return nil
        end

        local function refresh()
            if not field.Parent then
                return
            end
            sv.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
            pointer.Position = UDim2.fromOffset(saturation * 200, (1 - brightness) * 140)
            hueKnob.Position = UDim2.fromOffset(hue * 200, 5)
            alphaKnob.Position = UDim2.fromOffset(alpha * 200, 5)
            preview.BackgroundColor3 = value
            preview.BackgroundTransparency = 1 - alpha
            alphaFill.BackgroundColor3 = value
            if not field:IsFocused() then
                local r = math.floor(value.R * 255 + 0.5)
                local g = math.floor(value.G * 255 + 0.5)
                local b = math.floor(value.B * 255 + 0.5)
                if displayMode == "hex" then
                    field.Text = string.format("#%02X%02X%02X", r, g, b)
                else
                    field.Text = string.format("rgb(%d, %d, %d)", r, g, b)
                end
            end
        end

        local function applyField()
            if not field.Parent then
                return
            end
            local parsed = parseColor(field.Text)
            if parsed then
                value = parsed
                hue, saturation, brightness = value:ToHSV()
                update(false)
            end
            refresh()
        end
        field.FocusLost:Connect(applyField)
        modeButton.MouseButton1Click:Connect(function()
            displayMode = displayMode == "hex" and "rgb" or "hex"
            modeButton.Text = displayMode == "hex" and "HEX" or "RGB"
            refresh()
        end)

        local mode = nil
        local dragConnection = nil
        local function stopDrag()
            if dragConnection then
                dragConnection:Disconnect()
                dragConnection = nil
            end
        end
        local function applyMouse()
            local mouse = UserInputService:GetMouseLocation()
            local design = self.Window:_toDesignMouse(mouse)
            if mode == "sv" then
                local origin = self.Window:_toDesign(sv.AbsolutePosition)
                saturation = math.clamp((design.X - origin.X) / 200, 0, 1)
                brightness = 1 - math.clamp((design.Y - origin.Y) / 140, 0, 1)
            elseif mode == "hue" then
                local origin = self.Window:_toDesign(hueStrip.AbsolutePosition)
                hue = math.clamp((design.X - origin.X) / 200, 0, 1)
            elseif mode == "alpha" then
                local origin = self.Window:_toDesign(alphaStrip.AbsolutePosition)
                alpha = math.clamp((design.X - origin.X) / 200, 0, 1)
            end
            update(false)
            refresh()
        end
        local function startDrag(kind)
            mode = kind
            applyMouse()
            stopDrag()
            dragConnection = RunService.RenderStepped:Connect(function()
                if not mode or not panel.Parent then
                    stopDrag()
                    return
                end
                applyMouse()
            end)
        end

        sv.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                startDrag("sv")
            end
        end)
        hueStrip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                startDrag("hue")
            end
        end)
        alphaStrip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                startDrag("alpha")
            end
        end)

        local endConnection = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                mode = nil
                stopDrag()
            end
        end)
        local focusConnection = UserInputService.WindowFocusReleased:Connect(function()
            mode = nil
            stopDrag()
        end)

        closePopup = function()
            stopDrag()
            if endConnection then
                endConnection:Disconnect()
            end
            if focusConnection then
                focusConnection:Disconnect()
            end
            self.Window:_unregisterSurface(popupSurface)
            if overlay.Parent then
                overlay:Destroy()
            end
            if panel.Parent then
                panel:Destroy()
            end
        end
        self.Window.ColorPopup = close

        refresh()
    end

    swatch.MouseButton1Click:Connect(function()
        if closePopup then
            close()
        else
            open()
        end
    end)

    if flag then
        self.Window.Controls[flag] = api
    end
    self.Window:_registerSearch(self.Tab, self, config.Name or "Color")
    -- Seed the flag store like every other control does, so the picker's
    -- default participates in config saves before the user ever touches it.
    api.Set(default, true)
    api.Extras = self:_extras(row, swatchWidth, config, function()
        api.Set(default, false)
    end, api)
    return api
end

function Section:CreateLabel(config)
    config = config or {}
    local T = self.Window.Theme
    local row = self:_addRow(config.Text or config.Name or "", config)
    local nameLabel
    for _, child in ipairs(row:GetChildren()) do
        if child:IsA("TextLabel") then
            nameLabel = child
            break
        end
    end
    if nameLabel then
        nameLabel.TextSize = config.TextSize or 15
        nameLabel.TextColor3 = config.Color or T.TextDim
        nameLabel.Size = UDim2.new(1, -2 * ROW_INSET_X, 1, 0)
        nameLabel.TextWrapped = config.Wrapped == true
    end

    local api = { Row = row, Label = nameLabel }
    api.SetText = function(newText)
        if nameLabel then
            nameLabel.Text = tostring(newText)
        end
    end
    api.Set = api.SetText
    return api
end

-- A row that is itself a settings entry: clicking anywhere on it opens an
-- option panel with toggles, sliders, dropdowns and actions. The chevron takes
-- the accent while the panel is open; option flags default to `<name>_<option>`.
--   section:CreatePopup({
--       Name = "Pitch",
--       Options = {
--           { Type = "Dropdown", Name = "Mode", Options = { "Off", "Down", "Up" } },
--           { Type = "Slider", Name = "Angle", Min = -89, Max = 89, Suffix = "°" },
--       },
--   })
function Section:CreatePopup(config)
    config = config or {}
    local name = config.Name or config.Text or "Options"
    local row = self:_addRow(name, config)
    local prefix = config.Flag
    if prefix == nil then
        prefix = flagSlug(name)
    end
    local apis = self:_extras(row, 0, {
        Name = name,
        Flag = prefix,
        Extras = {
            Options = config.Options or {},
            Width = config.Width,
            MaxHeight = config.MaxHeight,
        },
    }, nil, nil, true)
    if apis then
        apis.Row = row
        self.Window.Popups[name] = apis
    end
    return apis
end

function Section:CreateNav(config)
    config = config or {}
    local T = self.Window.Theme
    local row = self:_addRow(config.Name or config.Text or "Open", config)

    local arrow = chevron(row, 11, T.TextDim, "right", 1.6)
    arrow.AnchorPoint = Vector2.new(0, 0.5)
    arrow.Position = UDim2.new(1, -CONTROL_PAD_RIGHT - 11, 0.5, 0)
    arrow.ZIndex = 6

    -- The arrow dims at rest, brightens and nudges 2px right on row hover.
    row.MouseEnter:Connect(function()
        self.Window:_anim(arrow, { Position = UDim2.new(1, -CONTROL_PAD_RIGHT - 9, 0.5, 0) }, "Hover")
        self.Window:_recolorIcon(arrow, T.Text, ANIM.Hover)
    end)
    row.MouseLeave:Connect(function()
        self.Window:_anim(arrow, { Position = UDim2.new(1, -CONTROL_PAD_RIGHT - 11, 0.5, 0) }, "Hover")
        self.Window:_recolorIcon(arrow, T.TextDim, ANIM.Hover)
    end)

    local button = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 7,
    }, row)
    button.MouseButton1Click:Connect(function()
        if config.Tab then
            self.Window:SelectTab(config.Tab)
        end
        self.Window:_fire(config.Callback)
    end)

    return { Row = row, Button = button }
end

-- ---------------------------------------------------------------------------
-- Library entry point
-- ---------------------------------------------------------------------------

function Library:CreateWindow(options)
    options = options or {}
    local window = Window.new(options)
    window:_ensureConfigFolder()
    return window
end

Library.Window = Window
Library.Tab = Tab
Library.Section = Section
Library.Create = Library.CreateWindow

return Library
