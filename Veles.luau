--!nocheck
--[[
    Veles UI Library
    -----------------
    A flat, tinted utility menu for Roblox on a 997 x 765 design canvas.

    Usage:
        local Veles = loadstring(game:HttpGet("https://raw.githubusercontent.com/Volodym5/Veles/main/Veles.luau"))()
        local Window = Veles:CreateWindow({
            Title = "Veles",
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
-- Page motion is expressed as a fraction of the page height so the tween writes
-- fractional positions. UDim2 offsets are integer pixels; tweening them made
-- the transition step one pixel at a time and read as linear.
local PAGE_LIFT = 10 / PAGE_H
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
    Page = 0.16,
    Nav = 0.18,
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
-- icons: the Lucide SVG catalog, converted to frames at runtime
-- ---------------------------------------------------------------------------
-- Every glyph is fetched as its original 24x24 Lucide SVG and flattened into
-- the same Frames/UIStrokes used by the rest of the library. Nothing is
-- prebuilt or embedded: a new icon is available as soon as its SVG exists in
-- the repo. Strokes tint and fade through BackgroundColor3/UIStroke.Color.
--
-- `Icon` on a tab may be any of:
--   * a Lucide name        "mouse", "arrow-right", "settings", "close", "arrow"
--   * a Roblox asset       "rbxassetid://123456", 123456, "rbxasset://...",
--                          "rbxthumb://...", "https://..."
--   * a local image file   "myicons/aim.png" (needs isfile + getcustomasset)
--   * a table              { Image = "rbxassetid://123", Tint = true }
--   * a builder            function(parent, color, size) return holder end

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

-- Icon names resolve against the SVG catalog at draw time; the aliases below
-- cover friendly words that differ from the Lucide file names.

-- Friendly words that are not file names themselves. Anything here resolves to
-- a real SVG, so `Icon = "close"` works as well as `Icon = "x"`.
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
    ["lockopen"] = "lock-open",
    ["unlock"] = "lock-open",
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
    ["unlocked"] = "lock-open",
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
    ["reload"] = "refresh-cw",
    ["sync"] = "refresh-cw",
    ["refresh"] = "refresh-cw",
    ["lightning"] = "zap",
    ["energy"] = "zap",
    ["picture"] = "image",
    ["photo"] = "image",
    ["payment"] = "credit-card",
    ["card"] = "credit-card",
    ["stack"] = "layers",
    ["puzzle"] = "blocks",
    ["extensions"] = "blocks",
    ["layout"] = "grid-3x3",
    ["grid"] = "grid-3x3",
    ["home"] = "house",
    ["url"] = "link",
    ["duplicate"] = "copy",
    ["time"] = "clock",
    ["date"] = "calendar",
    ["shutdown"] = "power",
    ["exit"] = "power",
    ["money"] = "credit-card",
    ["security"] = "shield",
    ["protect"] = "shield",
    ["sliders"] = "sliders-horizontal",
    ["filter"] = "funnel",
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

-- Stable short hash for per-content cache filenames, so a changed image never
-- reuses a stale getcustomasset entry.
local function shortHash(text)
    local hash = 2166136261
    for index = 1, #text do
        hash = bit32.band(hash * 33, 0xFFFFFFFF)
        hash = bit32.bxor(hash, text:byte(index))
    end
    return string.format("%08x", hash)
end

-- Executors expose different HTTP entry points; try the common ones in order.
local function httpGet(url)
    local ok, body
    if type(game.HttpGet) == "function" then
        ok, body = pcall(game.HttpGet, game, url)
        if ok and type(body) == "string" then
            return body
        end
    end
    if type(game.HttpGetAsync) == "function" then
        ok, body = pcall(game.HttpGetAsync, game, url)
        if ok and type(body) == "string" then
            return body
        end
    end
    local env = type(getgenv) == "function" and getgenv() or {}
    if type(env.httpget) == "function" then
        ok, body = pcall(env.httpget, url)
        if ok and type(body) == "string" then
            return body
        end
    end
    local request = env.request or (env.syn and env.syn.request) or (env.http and env.http.request)
    if type(request) == "function" then
        ok, body = pcall(request, { Url = url, Method = "GET" })
        if ok and type(body) == "table" and type(body.Body) == "string" then
            return body.Body
        end
    end
    ok, body = pcall(function()
        return HttpService:GetAsync(url)
    end)
    if ok and type(body) == "string" then
        return body
    end
    return nil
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

-- Runtime Lucide conversion: fetch one 24x24 SVG per icon, flatten its
-- geometry and draw it with the same Frames/UIStrokes the rest of the library
-- uses. Nothing is prebuilt or embedded: the SVG catalog in the repo is the
-- only source of truth.

local ICON_SVG_URL = "https://raw.githubusercontent.com/Volodym5/Veles/main/icons/"
local LOGO_URL = ICON_SVG_URL .. "logo.png"

local function iconBox(parent, x, y, w, h, color, radius, thickness)
    local frame = new("Frame", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    corner(frame, radius or 0)
    stroke(frame, color or Color3.new(1, 1, 1), thickness or 1.6)
    return frame
end

local function iconBar(parent, cx, cy, w, h, color, rotation)
    local frame = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx, cy),
        Size = UDim2.fromOffset(math.max(w, 0.01), math.max(h, 0.01)),
        BackgroundColor3 = color or Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Rotation = rotation or 0,
    }, parent)
    corner(frame, 999)
    return frame
end

local function isCommandToken(token)
    return #token == 1 and string.find("MmLlHhVvCcSsQqTtAaZz", token, 1, true) ~= nil
end

local function parseAttrs(blob)
    local attrs = {}
    for key, value in string.gmatch(blob, "([%w:_%-]+)%s*=%s*\"([^\"]*)\"") do
        attrs[key] = value
    end
    for key, value in string.gmatch(blob, "([%w:_%-]+)%s*=%s*'([^']*)'") do
        attrs[key] = value
    end
    return attrs
end

local function attrNumber(attrs, key, default)
    local value = attrs[key]
    if value == nil then
        return default
    end
    return tonumber(value) or default
end

local function numberList(text)
    local out = {}
    for value in string.gmatch(text or "", "[-+]?%d*%.?%d+") do
        out[#out + 1] = tonumber(value)
    end
    return out
end

local function pointList(text)
    local values = numberList(text)
    local points = {}
    for index = 1, #values - 1, 2 do
        points[#points + 1] = { values[index], values[index + 1] }
    end
    return points
end

local function distance(x0, y0, x1, y1)
    local dx, dy = x1 - x0, y1 - y0
    return math.sqrt(dx * dx + dy * dy)
end

local function appendCubic(out, x0, y0, x1, y1, x2, y2, x3, y3, steps)
    for index = 1, steps do
        local t = index / steps
        local mt = 1 - t
        local a = mt * mt * mt
        local b = 3 * mt * mt * t
        local c = 3 * mt * t * t
        local d = t * t * t
        out[#out + 1] = {
            a * x0 + b * x1 + c * x2 + d * x3,
            a * y0 + b * y1 + c * y2 + d * y3,
        }
    end
end

local function appendQuad(out, x0, y0, x1, y1, x2, y2, steps)
    for index = 1, steps do
        local t = index / steps
        local mt = 1 - t
        local a = mt * mt
        local b = 2 * mt * t
        local c = t * t
        out[#out + 1] = {
            a * x0 + b * x1 + c * x2,
            a * y0 + b * y1 + c * y2,
        }
    end
end

-- SVG endpoint arc -> centre parameterisation (SVG 1.1 F.6.5).
local function arcPoints(x0, y0, rx, ry, rotation, largeArc, sweep, x1, y1)
    if rx == 0 or ry == 0 or (x0 == x1 and y0 == y1) then
        return { { x1, y1 } }
    end
    rx, ry = math.abs(rx), math.abs(ry)
    local phi = math.rad(rotation)
    local cosPhi, sinPhi = math.cos(phi), math.sin(phi)
    local dx2, dy2 = (x0 - x1) / 2, (y0 - y1) / 2
    local x1p = cosPhi * dx2 + sinPhi * dy2
    local y1p = -sinPhi * dx2 + cosPhi * dy2

    local scale = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
    if scale > 1 then
        scale = math.sqrt(scale)
        rx, ry = rx * scale, ry * scale
    end

    local numerator = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p
    local denominator = rx * rx * y1p * y1p + ry * ry * x1p * x1p
    if denominator == 0 then
        return { { x1, y1 } }
    end
    local factor = math.sqrt(math.max(0, numerator / denominator))
    if largeArc == sweep then
        factor = -factor
    end

    local cxp = factor * (rx * y1p) / ry
    local cyp = factor * (-ry * x1p) / rx
    local cx = cosPhi * cxp - sinPhi * cyp + (x0 + x1) / 2
    local cy = sinPhi * cxp + cosPhi * cyp + (y0 + y1) / 2

    local function signedAngle(ux, uy, vx, vy)
        local dot = ux * vx + uy * vy
        local norm = math.sqrt(ux * ux + uy * uy) * math.sqrt(vx * vx + vy * vy)
        if norm == 0 then
            return 0
        end
        local result = math.acos(math.clamp(dot / norm, -1, 1))
        if ux * vy - uy * vx < 0 then
            return -result
        end
        return result
    end

    local theta1 = signedAngle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
    local delta = signedAngle(
        (x1p - cxp) / rx,
        (y1p - cyp) / ry,
        (-x1p - cxp) / rx,
        (-y1p - cyp) / ry
    )
    if sweep == 0 and delta > 0 then
        delta = delta - 2 * math.pi
    elseif sweep ~= 0 and delta < 0 then
        delta = delta + 2 * math.pi
    end

    local out = {}
    for index = 1, 16 do
        local theta = theta1 + delta * (index / 16)
        local cosTheta, sinTheta = math.cos(theta), math.sin(theta)
        out[#out + 1] = {
            cx + rx * cosTheta * cosPhi - ry * sinTheta * sinPhi,
            cy + rx * cosTheta * sinPhi + ry * sinTheta * cosPhi,
        }
    end
    return out
end

local function tokenizePath(d)
    local tokens = {}
    local index = 1
    local length = #d
    local function isDigit(char)
        return char ~= "" and string.find("0123456789", char, 1, true) ~= nil
    end
    while index <= length do
        local char = string.sub(d, index, index)
        if string.find("MmLlHhVvCcSsQqTtAaZz", char, 1, true) then
            tokens[#tokens + 1] = char
            index = index + 1
        elseif string.find("0123456789.+-", char, 1, true) then
            local start = index
            if char == "+" or char == "-" then
                index = index + 1
            end
            while index <= length and isDigit(string.sub(d, index, index)) do
                index = index + 1
            end
            if index <= length and string.sub(d, index, index) == "." then
                index = index + 1
                while index <= length and isDigit(string.sub(d, index, index)) do
                    index = index + 1
                end
            end
            local exponent = string.sub(d, index, index)
            if exponent == "e" or exponent == "E" then
                local nextChar = string.sub(d, index + 1, index + 1)
                if nextChar == "+" or nextChar == "-" or isDigit(nextChar) then
                    index = index + 1
                    nextChar = string.sub(d, index, index)
                    if nextChar == "+" or nextChar == "-" then
                        index = index + 1
                    end
                    while index <= length and isDigit(string.sub(d, index, index)) do
                        index = index + 1
                    end
                end
            end
            tokens[#tokens + 1] = string.sub(d, start, index - 1)
        else
            index = index + 1
        end
    end
    return tokens
end

local function parsePath(d)
    local tokens = tokenizePath(d)
    local subpaths = {}
    local current = {}
    local cursorX, cursorY = 0, 0
    local startX, startY = 0, 0
    local command = nil
    local index = 1
    local lastCubicX, lastCubicY, lastQuadX, lastQuadY

    local function flush()
        if #current > 1 then
            subpaths[#subpaths + 1] = current
        end
        current = {}
    end

    local function take(count)
        local values = {}
        for offset = 1, count do
            local token = tokens[index]
            if not token or isCommandToken(token) then
                return nil
            end
            values[offset] = tonumber(token)
            index = index + 1
        end
        return values
    end

    while index <= #tokens do
        local token = tokens[index]
        if isCommandToken(token) then
            command = token
            index = index + 1
            if command == "Z" or command == "z" then
                if #current > 0 then
                    current[#current + 1] = { startX, startY }
                    flush()
                end
                cursorX, cursorY = startX, startY
                lastCubicX, lastCubicY, lastQuadX, lastQuadY = nil, nil, nil, nil
                command = nil
            end
        elseif command == nil then
            index = index + 1
        end

        if command then
            local op = string.upper(command)
            local relative = command ~= op
            local values
            if op == "M" then
                values = take(2)
                if not values then
                    break
                end
                local x = relative and cursorX + values[1] or values[1]
                local y = relative and cursorY + values[2] or values[2]
                flush()
                current = { { x, y } }
                cursorX, cursorY = x, y
                startX, startY = x, y
                command = relative and "l" or "L"
                lastCubicX, lastCubicY, lastQuadX, lastQuadY = nil, nil, nil, nil
            elseif op == "L" then
                values = take(2)
                if not values then
                    break
                end
                local x = relative and cursorX + values[1] or values[1]
                local y = relative and cursorY + values[2] or values[2]
                current[#current + 1] = { x, y }
                cursorX, cursorY = x, y
            elseif op == "H" then
                values = take(1)
                if not values then
                    break
                end
                local x = relative and cursorX + values[1] or values[1]
                current[#current + 1] = { x, cursorY }
                cursorX = x
            elseif op == "V" then
                values = take(1)
                if not values then
                    break
                end
                local y = relative and cursorY + values[1] or values[1]
                current[#current + 1] = { cursorX, y }
                cursorY = y
            elseif op == "C" or op == "S" then
                values = op == "C" and take(6) or take(4)
                if not values then
                    break
                end
                local c1x, c1y, c2x, c2y, endX, endY
                if op == "C" then
                    c1x = relative and cursorX + values[1] or values[1]
                    c1y = relative and cursorY + values[2] or values[2]
                    c2x = relative and cursorX + values[3] or values[3]
                    c2y = relative and cursorY + values[4] or values[4]
                    endX = relative and cursorX + values[5] or values[5]
                    endY = relative and cursorY + values[6] or values[6]
                else
                    c2x = relative and cursorX + values[1] or values[1]
                    c2y = relative and cursorY + values[2] or values[2]
                    if lastCubicX then
                        c1x = 2 * cursorX - lastCubicX
                        c1y = 2 * cursorY - lastCubicY
                    else
                        c1x, c1y = cursorX, cursorY
                    end
                    endX = relative and cursorX + values[3] or values[3]
                    endY = relative and cursorY + values[4] or values[4]
                end
                local length = distance(cursorX, cursorY, c1x, c1y)
                    + distance(c1x, c1y, c2x, c2y)
                    + distance(c2x, c2y, endX, endY)
                appendCubic(
                    current,
                    cursorX,
                    cursorY,
                    c1x,
                    c1y,
                    c2x,
                    c2y,
                    endX,
                    endY,
                    math.clamp(math.floor(length / 1.2), 6, 24)
                )
                lastCubicX, lastCubicY = c2x, c2y
                lastQuadX, lastQuadY = nil, nil
                cursorX, cursorY = endX, endY
            elseif op == "Q" or op == "T" then
                values = op == "Q" and take(4) or take(2)
                if not values then
                    break
                end
                local c1x, c1y, endX, endY
                if op == "Q" then
                    c1x = relative and cursorX + values[1] or values[1]
                    c1y = relative and cursorY + values[2] or values[2]
                    endX = relative and cursorX + values[3] or values[3]
                    endY = relative and cursorY + values[4] or values[4]
                else
                    if lastQuadX then
                        c1x = 2 * cursorX - lastQuadX
                        c1y = 2 * cursorY - lastQuadY
                    else
                        c1x, c1y = cursorX, cursorY
                    end
                    endX = relative and cursorX + values[1] or values[1]
                    endY = relative and cursorY + values[2] or values[2]
                end
                local length = distance(cursorX, cursorY, c1x, c1y)
                    + distance(c1x, c1y, endX, endY)
                appendQuad(
                    current,
                    cursorX,
                    cursorY,
                    c1x,
                    c1y,
                    endX,
                    endY,
                    math.clamp(math.floor(length / 1.2), 5, 20)
                )
                lastQuadX, lastQuadY = c1x, c1y
                lastCubicX, lastCubicY = nil, nil
                cursorX, cursorY = endX, endY
            elseif op == "A" then
                values = take(7)
                if not values then
                    break
                end
                local endX = relative and cursorX + values[6] or values[6]
                local endY = relative and cursorY + values[7] or values[7]
                local points = arcPoints(
                    cursorX,
                    cursorY,
                    values[1],
                    values[2],
                    values[3],
                    values[4],
                    values[5],
                    endX,
                    endY
                )
                for _, point in ipairs(points) do
                    current[#current + 1] = point
                end
                lastCubicX, lastCubicY, lastQuadX, lastQuadY = nil, nil, nil, nil
                cursorX, cursorY = endX, endY
            else
                index = index + 1
            end
        end
    end

    flush()
    return subpaths
end

-- Ramer-Douglas-Peucker, iterative: keeps curves smooth without the frame
-- count exploding on dense glyphs.
local function simplify(points, epsilon)
    if #points < 3 or epsilon <= 0 then
        return points
    end
    local keep = {}
    keep[1] = true
    keep[#points] = true
    local stack = { { 1, #points } }
    while #stack > 0 do
        local range = table.remove(stack)
        local first, last = range[1], range[2]
        if last > first + 1 then
            local x0, y0 = points[first][1], points[first][2]
            local x1, y1 = points[last][1], points[last][2]
            local dx, dy = x1 - x0, y1 - y0
            local norm = math.sqrt(dx * dx + dy * dy)
            local bestIndex, bestDistance = -1, -1
            for index = first + 1, last - 1 do
                local px, py = points[index][1], points[index][2]
                local value
                if norm == 0 then
                    value = distance(px, py, x0, y0)
                else
                    value = math.abs(dy * px - dx * py + x1 * y0 - y1 * x0) / norm
                end
                if value > bestDistance then
                    bestDistance = value
                    bestIndex = index
                end
            end
            if bestDistance > epsilon then
                keep[bestIndex] = true
                stack[#stack + 1] = { first, bestIndex }
                stack[#stack + 1] = { bestIndex, last }
            end
        end
    end
    local out = {}
    for index, point in ipairs(points) do
        if keep[index] then
            out[#out + 1] = point
        end
    end
    return out
end

local function svgPrimitives(svg)
    local primitives = {}
    local rootFill = svg:match("<svg[^>]-fill%s*=%s*\"([^\"]*)\"") or "none"

    for tag, blob in string.gmatch(svg, "<%s*([%a]+)%s*([^>]*)>") do
        tag = string.lower(tag)
        if tag == "line"
            or tag == "circle"
            or tag == "ellipse"
            or tag == "rect"
            or tag == "polyline"
            or tag == "polygon"
            or tag == "path"
        then
            local attrs = parseAttrs(blob)
            local fill = attrs.fill or rootFill
            local filled = fill ~= "none" and fill ~= ""

            if tag == "line" then
                local x1 = attrNumber(attrs, "x1", 0)
                local y1 = attrNumber(attrs, "y1", 0)
                local x2 = attrNumber(attrs, "x2", 0)
                local y2 = attrNumber(attrs, "y2", 0)
                if distance(x1, y1, x2, y2) > 0.05 then
                    primitives[#primitives + 1] = {
                        kind = "polyline",
                        points = { { x1, y1 }, { x2, y2 } },
                    }
                end
            elseif tag == "circle" then
                local cx = attrNumber(attrs, "cx", 0)
                local cy = attrNumber(attrs, "cy", 0)
                local radius = attrNumber(attrs, "r", 0)
                if radius > 0 then
                    primitives[#primitives + 1] = {
                        kind = filled and "disc" or "circle",
                        cx = cx,
                        cy = cy,
                        rx = radius,
                        ry = radius,
                    }
                end
            elseif tag == "ellipse" then
                local cx = attrNumber(attrs, "cx", 0)
                local cy = attrNumber(attrs, "cy", 0)
                local rx = attrNumber(attrs, "rx", 0)
                local ry = attrNumber(attrs, "ry", 0)
                if rx > 0 and ry > 0 then
                    if filled then
                        primitives[#primitives + 1] = {
                            kind = "disc",
                            cx = cx,
                            cy = cy,
                            rx = math.max(rx, ry),
                            ry = math.max(rx, ry),
                        }
                    else
                        local points = {}
                        for index = 0, 31 do
                            local theta = (index / 32) * math.pi * 2
                            points[#points + 1] = {
                                cx + rx * math.cos(theta),
                                cy + ry * math.sin(theta),
                            }
                        end
                        primitives[#primitives + 1] = { kind = "polyline", points = points }
                    end
                end
            elseif tag == "rect" then
                local x = attrNumber(attrs, "x", 0)
                local y = attrNumber(attrs, "y", 0)
                local width = attrNumber(attrs, "width", 0)
                local height = attrNumber(attrs, "height", 0)
                local radius = attrNumber(attrs, "rx", attrNumber(attrs, "ry", 0))
                if width > 0 and height > 0 then
                    primitives[#primitives + 1] = {
                        kind = filled and "fillrect" or "rect",
                        x = x,
                        y = y,
                        w = width,
                        h = height,
                        radius = radius,
                    }
                end
            elseif tag == "polyline" or tag == "polygon" then
                local points = pointList(attrs.points or "")
                if tag == "polygon" and points[1] then
                    local first, last = points[1], points[#points]
                    if first[1] ~= last[1] or first[2] ~= last[2] then
                        points[#points + 1] = { first[1], first[2] }
                    end
                end
                if #points > 1 then
                    primitives[#primitives + 1] = { kind = "polyline", points = points }
                end
            elseif tag == "path" then
                for _, subpath in ipairs(parsePath(attrs.d or "")) do
                    local points = simplify(subpath, 0.18)
                    if #points > 1 then
                        primitives[#primitives + 1] = { kind = "polyline", points = points }
                    end
                end
            end
        end
    end
    return primitives
end

local ICON_SVG_CACHE = {}
local ICON_GEOMETRY_CACHE = {}

local function iconGeometry(key)
    local cached = ICON_GEOMETRY_CACHE[key]
    if cached ~= nil then
        return cached or nil
    end
    local svg = ICON_SVG_CACHE[key]
    if svg == nil then
        svg = httpGet(ICON_SVG_URL .. key .. ".svg")
        ICON_SVG_CACHE[key] = svg or false
    end
    if not svg then
        ICON_GEOMETRY_CACHE[key] = false
        warn("[Veles] icon '" .. key .. "' could not be downloaded")
        return nil
    end
    local primitives = svgPrimitives(svg)
    if #primitives == 0 then
        ICON_GEOMETRY_CACHE[key] = false
        return nil
    end
    ICON_GEOMETRY_CACHE[key] = primitives
    return primitives
end

-- Rasterized icons. A converted SVG is drawn once into an EditableImage and
-- then rendered as a normal ImageLabel, tinted per instance. The raster is
-- built at 2x the display size, not at a fixed 96px: the engine downsamples
-- ImageLabels with a 2x2 sample, so a 96px glyph shown at 15-20px skipped most
-- of its texels and read as pixelated. At 2x the sample footprint fits the
-- source and the anti-aliased stroke edges survive. If the client lacks
-- EditableImage/ImageContent the frame geometry below is still used.
local ICON_RASTER_SCALE = 2
local ICON_RASTER_MIN = 20
local ICON_RASTER_MAX = 192
local ICON_RASTER_CACHE = {}
local ICON_RASTER_IMAGES = {}
local ICON_WHITE = Color3.new(1, 1, 1)
local ICON_BLEND = Enum.ImageCombineType and Enum.ImageCombineType.BlendSourceOver
local ICON_AA = Enum.AntiAliasing and Enum.AntiAliasing.Enabled

-- Lucide uses a 2-unit stroke in a 24-unit box. DrawLine is one pixel wide, so
-- a thick anti-aliased stroke is a band of parallel lines plus round caps and
-- joins; BlendSourceOver accumulates the edge coverage instead of leaving
-- seams between the lines.
local function rasterThickLine(image, x0, y0, x1, y1, width)
    local dx, dy = x1 - x0, y1 - y0
    local length = math.sqrt(dx * dx + dy * dy)
    local cap = math.max(1, math.floor(width / 2 + 0.5))
    if length < 0.001 then
        image:DrawCircle(Vector2.new(x0, y0), cap, ICON_WHITE, 0, ICON_BLEND, ICON_AA)
        return
    end
    local nx, ny = -dy / length, dx / length
    local half = width / 2
    local step = 0.5
    local offset = -half + step / 2
    while offset < half do
        image:DrawLine(
            Vector2.new(x0 + nx * offset, y0 + ny * offset),
            Vector2.new(x1 + nx * offset, y1 + ny * offset),
            ICON_WHITE,
            0,
            ICON_BLEND,
            ICON_AA
        )
        offset += step
    end
    image:DrawCircle(Vector2.new(x0, y0), cap, ICON_WHITE, 0, ICON_BLEND, ICON_AA)
    image:DrawCircle(Vector2.new(x1, y1), cap, ICON_WHITE, 0, ICON_BLEND, ICON_AA)
end

local function rasterPolyline(image, points, k, width)
    for index = 1, #points - 1 do
        rasterThickLine(
            image,
            points[index][1] * k,
            points[index][2] * k,
            points[index + 1][1] * k,
            points[index + 1][2] * k,
            width
        )
    end
end

local function rasterCircleOutline(image, cx, cy, rx, ry, k, width)
    local steps = 64
    local previousX, previousY
    for index = 0, steps do
        local theta = (index / steps) * math.pi * 2
        local x = (cx + rx * math.cos(theta)) * k
        local y = (cy + ry * math.sin(theta)) * k
        if previousX then
            rasterThickLine(image, previousX, previousY, x, y, width)
        end
        previousX, previousY = x, y
    end
end

-- Turns a rect into a closed point list, rounding the corners when rx > 0.
local function roundedRectPoints(x, y, w, h, radius)
    local r = math.clamp(radius or 0, 0, math.min(w, h) / 2)
    local points = {}
    if r <= 0.01 then
        points[1] = { x, y }
        points[2] = { x + w, y }
        points[3] = { x + w, y + h }
        points[4] = { x, y + h }
        points[5] = { x, y }
        return points
    end
    local steps = 5
    local corners = {
        { x + w - r, y + r, -math.pi / 2 },
        { x + w - r, y + h - r, 0 },
        { x + r, y + h - r, math.pi / 2 },
        { x + r, y + r, math.pi },
    }
    points[#points + 1] = { x + r, y }
    for _, corner in ipairs(corners) do
        for index = 0, steps do
            local theta = corner[3] + (index / steps) * (math.pi / 2)
            points[#points + 1] = {
                corner[1] + r * math.cos(theta),
                corner[2] + r * math.sin(theta),
            }
        end
    end
    points[#points + 1] = { x + r, y }
    return points
end

local function rasterFillRect(image, primitive, k)
    local x, y = primitive.x * k, primitive.y * k
    local w, h = primitive.w * k, primitive.h * k
    local r = math.clamp((primitive.radius or 0) * k, 0, math.min(w, h) / 2)
    if r <= 0.01 then
        image:DrawRectangle(Vector2.new(x, y), Vector2.new(w, h), ICON_WHITE, 0, ICON_BLEND)
        return
    end
    -- A rounded rectangle is the union of a tall centre strip, two side strips
    -- and four corner discs; rectangle edges are not anti-aliased, but the
    -- 2x raster is downscaled at display time anyway.
    image:DrawRectangle(
        Vector2.new(x + r, y),
        Vector2.new(w - 2 * r, h),
        ICON_WHITE,
        0,
        ICON_BLEND
    )
    image:DrawRectangle(
        Vector2.new(x, y + r),
        Vector2.new(r, h - 2 * r),
        ICON_WHITE,
        0,
        ICON_BLEND
    )
    image:DrawRectangle(
        Vector2.new(x + w - r, y + r),
        Vector2.new(r, h - 2 * r),
        ICON_WHITE,
        0,
        ICON_BLEND
    )
    local radius = math.max(1, math.floor(r + 0.5))
    local corners = {
        { x + r, y + r },
        { x + w - r, y + r },
        { x + r, y + h - r },
        { x + w - r, y + h - r },
    }
    for _, corner in ipairs(corners) do
        image:DrawCircle(
            Vector2.new(corner[1], corner[2]),
            radius,
            ICON_WHITE,
            0,
            ICON_BLEND,
            ICON_AA
        )
    end
end

local function buildRasterIcon(key, primitives, displaySize)
    local rasterSize = math.clamp(
        math.ceil((displaySize or 18) * ICON_RASTER_SCALE),
        ICON_RASTER_MIN,
        ICON_RASTER_MAX
    )
    local cacheKey = key .. "@" .. rasterSize
    local cached = ICON_RASTER_CACHE[cacheKey]
    if cached ~= nil then
        return cached or nil
    end
    local ok, image, content = pcall(function()
        local editable = game:GetService("AssetService"):CreateEditableImage({
            Size = Vector2.new(rasterSize, rasterSize),
        })
        local k = rasterSize / 24
        local width = 2 * k
        for _, primitive in ipairs(primitives) do
            local kind = primitive.kind
            if kind == "polyline" then
                rasterPolyline(editable, primitive.points, k, width)
            elseif kind == "circle" then
                rasterCircleOutline(
                    editable,
                    primitive.cx,
                    primitive.cy,
                    primitive.rx,
                    primitive.rx,
                    k,
                    width
                )
            elseif kind == "rect" then
                rasterPolyline(
                    editable,
                    roundedRectPoints(
                        primitive.x,
                        primitive.y,
                        primitive.w,
                        primitive.h,
                        primitive.radius
                    ),
                    k,
                    width
                )
            elseif kind == "disc" then
                editable:DrawCircle(
                    Vector2.new(primitive.cx * k, primitive.cy * k),
                    math.max(1, math.floor(primitive.rx * k + 0.5)),
                    ICON_WHITE,
                    0,
                    ICON_BLEND,
                    ICON_AA
                )
            elseif kind == "fillrect" then
                rasterFillRect(editable, primitive, k)
            end
        end
        return editable, Content.fromObject(editable)
    end)
    if not ok or not image or not content then
        ICON_RASTER_CACHE[cacheKey] = false
        return nil
    end
    ICON_RASTER_CACHE[cacheKey] = content
    ICON_RASTER_IMAGES[cacheKey] = image
    return content
end

local function drawGeometry(holder, primitives, color, size)
    local k = size / 24
    local thickness = math.max(1, size * 0.09)
    for _, primitive in ipairs(primitives) do
        local kind = primitive.kind
        if kind == "circle" then
            local radius = primitive.rx
            iconBox(
                holder,
                (primitive.cx - radius) * k,
                (primitive.cy - radius) * k,
                radius * 2 * k,
                radius * 2 * k,
                color,
                999,
                thickness
            )
        elseif kind == "rect" then
            iconBox(
                holder,
                primitive.x * k,
                primitive.y * k,
                primitive.w * k,
                primitive.h * k,
                color,
                (primitive.radius or 0) * k,
                thickness
            )
        elseif kind == "disc" then
            iconBar(
                holder,
                primitive.cx * k,
                primitive.cy * k,
                primitive.rx * 2 * k,
                primitive.ry * 2 * k,
                color
            )
        elseif kind == "fillrect" then
            local frame = new("Frame", {
                Position = UDim2.fromOffset(primitive.x * k, primitive.y * k),
                Size = UDim2.fromOffset(primitive.w * k, primitive.h * k),
                BackgroundColor3 = color,
                BorderSizePixel = 0,
            }, holder)
            corner(frame, (primitive.radius or 0) * k)
        elseif kind == "polyline" then
            local points = primitive.points
            for index = 1, #points - 1 do
                local x0, y0 = points[index][1], points[index][2]
                local x1, y1 = points[index + 1][1], points[index + 1][2]
                local length = distance(x0, y0, x1, y1)
                if length > 0.05 then
                    iconBar(
                        holder,
                        ((x0 + x1) / 2) * k,
                        ((y0 + y1) / 2) * k,
                        length * k,
                        thickness,
                        color,
                        math.deg(math.atan2(y1 - y0, x1 - x0))
                    )
                end
            end
        end
    end
end

local function iconPlaceholder(holder, color, size)
    local k = size / 24
    iconBox(holder, 4 * k, 4 * k, 16 * k, 16 * k, color, 3 * k, math.max(1, size * 0.09))
    iconBar(holder, 12 * k, 12 * k, 2.5 * k, 2.5 * k, color)
end


local function iconRoot(parent, s)
    return new("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(s, s),
    }, parent)
end

-- A transparent holder (what call sites position, recolor and fade) with the
-- converted SVG geometry inside it. Signatures are unchanged.
local function iconImage(parent, key, color, size, tint)
    local s = size or 18
    local holder = iconRoot(parent, s)
    key = ICON_ALIASES[key] or key
    local primitives = iconGeometry(key)
    local paint = tint == false and Color3.new(1, 1, 1) or (color or Color3.new(1, 1, 1))
    if primitives then
        local content = buildRasterIcon(key, primitives, s)
        if content then
            new("ImageLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                ImageContent = content,
                ImageColor3 = paint,
                ScaleType = Enum.ScaleType.Fit,
                ResampleMode = Enum.ResamplerMode.Default,
            }, holder)
            return holder
        end
        drawGeometry(holder, primitives, paint, s)
    else
        iconPlaceholder(holder, paint, s)
    end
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
    if key == "" then
        return nil
    end
    return ICON_ALIASES[key] or key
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

-- A remote picture cannot go straight into an ImageLabel (Roblox only loads
-- its own asset ids), so fetch the bytes, write them once and resolve the
-- local file through getcustomasset/getsynasset. Cached per URL in memory.
local REMOTE_IMAGE_CACHE = {}
local function remoteImageSource(url)
    local cached = REMOTE_IMAGE_CACHE[url]
    if cached ~= nil then
        return cached or nil
    end
    local body = httpGet(url)
    if not body then
        REMOTE_IMAGE_CACHE[url] = false
        warn("[Veles] image '" .. url .. "' could not be downloaded")
        return nil
    end
    if type(writefile) ~= "function" then
        REMOTE_IMAGE_CACHE[url] = false
        return nil
    end
    local extension = string.lower(url:match("%.([%w]+)") or "png")
    if not IMAGE_EXTENSIONS[extension] then
        extension = "png"
    end
    local file = string.format("VelesImage_%s.%s", shortHash(body), extension)
    local ok = pcall(writefile, file, body)
    if not ok then
        REMOTE_IMAGE_CACHE[url] = false
        return nil
    end
    local asset = resolveFileAsset(file)
    REMOTE_IMAGE_CACHE[url] = asset or false
    return asset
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
        if spec:match("^https?://") then
            local remote = remoteImageSource(spec)
            if remote then
                return iconCustom(parent, remote, color, s, false)
            end
            return iconImage(parent, "grid", color, s)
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

    local source
    if type(text) == "string" then
        if text:match("^https?://") then
            source = remoteImageSource(text)
        elseif isImageSource(text) then
            source = text
        else
            source = localImageSource(text)
        end
    end
    if source then
        new("ImageLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Image = source,
            ScaleType = Enum.ScaleType.Fit,
        }, holder)
        return holder
    end

    local textSize = math.max(10, math.floor(size * 0.5 + 0.5))
    local monogram = text
    if type(monogram) ~= "string"
        or monogram == ""
        or monogram:match("^%a[%w+.-]*://")
        or monogram:match("[/\\]")
        or monogram:match("%.%w+$")
    then
        monogram = "VL"
    end
    local faceX = 0
    -- Monogram badge: a light face over a same-glyph shadow offset 2px left
    -- and 2px down gives the mark depth without a gradient.
    local shadow = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(-2, 2),
        Size = UDim2.new(1, 0, 1, 0),
        Text = monogram,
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
        Text = monogram,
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

-- Any catalog name is also reachable directly. camelCase helpers keep working
-- for the icons above; unknown names render the fallback mark.
setmetatable(Icons, {
    __index = function(self, key)
        if type(key) ~= "string" then
            return nil
        end
        local builder = function(parent, color, size)
            return iconImage(parent, key, color, size)
        end
        rawset(self, key, builder)
        return builder
    end,
})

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

-- Shared motion entry point. Pass an ANIM name ("Hover", "Page", ...) or a
-- numeric duration. Ease-out only, so nothing overshoots. Short feedback uses
-- Cubic; page swaps and sidebar reflows use Quart for a crisp fast-then-settle
-- move; sliders use Sine (the gentlest curve, so travel reads as a smooth
-- sweep); everything else uses Quint.
function Window:_anim(obj, properties, kind)
    local duration = type(kind) == "number" and kind or (ANIM[kind or "Hover"] or ANIM.Hover)
    local style = Enum.EasingStyle.Quint
    if kind == "Hover" then
        style = Enum.EasingStyle.Cubic
    elseif kind == "Slide" then
        style = Enum.EasingStyle.Sine
    elseif kind == "Page" or kind == "Nav" then
        style = Enum.EasingStyle.Quart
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

    -- `Logo` is optional: omitted or empty uses the library's icons/logo.png,
    -- anything else overrides it (image URL, asset id, local file, or text).
    local logoSpec = options.Logo
    if logoSpec == nil or logoSpec == "" then
        logoSpec = LOGO_URL
    end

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
    local badgeLogo = Icons.logo(self.Badge, 46, logoSpec)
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

    local headerLogo = Icons.logo(self.Sidebar, 38, logoSpec)
    headerLogo.Position = UDim2.fromOffset(16, 14)
    headerLogo.ZIndex = 5

    if options.ShowHeaderText ~= false then
        local headerTitle = label(self.Sidebar, options.Title or "Veles", 19, T.TextBright, FONT_MEDIUM)
        headerTitle.Position = UDim2.fromOffset(66, 21)
        headerTitle.Size = UDim2.fromOffset(135, 24)
        headerTitle.ZIndex = 5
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

    local footerLogo = Icons.logo(footer, 34, logoSpec)
    footerLogo.Position = UDim2.fromOffset(8, 9)
    footerLogo.ZIndex = 6
    local footerName = label(footer, options.FooterTitle or options.Title or "Veles", 16, T.TextBright, FONT_MEDIUM)
    footerName.Position = UDim2.fromOffset(54, 16)
    footerName.Size = UDim2.fromOffset(116, 20)
    footerName.ZIndex = 6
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
    local maxX = math.max(0, math.floor(viewport.X - size.X))
    local maxY = math.max(0, math.floor(viewport.Y - size.Y))
    -- Whole-pixel placement keeps the window's CanvasGroup from resampling its
    -- contents at fractional offsets while dragging (thin strokes shimmer).
    local x = math.clamp(math.floor(position.X + 0.5), 0, maxX)
    local y = math.clamp(math.floor(position.Y + 0.5), 0, maxY)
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
    self:_setWindowPosition(position)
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

-- Generated icons are tinted ImageLabels (rasterized EditableImages) or, on
-- clients without that API, Frames/UIStrokes; custom art is also an ImageLabel.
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

-- Fades an icon: ImageTransparency for custom art, BackgroundTransparency for
-- fills, Transparency for strokes.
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
            local position = entry.TargetPosition or entry.Row.Position
            if animate and self.Animations then
                self:_anim(highlight, {
                    Position = position,
                    Size = entry.Row.Size,
                }, "Nav")
            else
                highlight.Position = position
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
        local position = entry.TargetPosition or entry.Row.Position
        local top = position.Y.Offset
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

-- Positions every nav row for the currently open group. Rows exist for all
-- tabs and subtabs; only the open tab's subtab rows are visible. A tab switch
-- animates the whole rail: headings and rows glide to their new Y, the old
-- subtab block fades out as it collapses, and the new one fades in as the space
-- opens underneath it.
function Window:_layoutSidebar(animate)
    local selected = self.SelectedTab
    local openTab = selected and (selected.ParentTab or selected) or nil
    local moving = animate and self.Animations

    local function place(obj, target)
        if obj.Position == target then
            return
        end
        if moving then
            self:_anim(obj, { Position = target }, "Nav")
        else
            obj.Position = target
        end
    end

    local y = 0
    for _, group in ipairs(self._NavGroups or {}) do
        local heading = self.NavHeadings[group.Name]
        if heading then
            place(heading, UDim2.fromOffset(26, y))
        end
        y += 21
        for _, tab in ipairs(group.Tabs) do
            local entry = self.NavRows[tab]
            if entry then
                local target = UDim2.fromOffset(NAV_ROW_X, y)
                entry.TargetPosition = target
                place(entry.Row, target)
            end
            y += NAV_ROW_H + NAV_ROW_GAP
            local expanded = tab == openTab
            for _, sub in ipairs(tab.SubTabs or {}) do
                local subEntry = self.NavRows[sub]
                if subEntry then
                    local row = subEntry.Row
                    if expanded then
                        local target = UDim2.fromOffset(NAV_ROW_X + SUBTAB_INDENT, y)
                        subEntry.TargetPosition = target
                        if not subEntry.Expanded or not row.Visible then
                            subEntry.Expanded = true
                            row.Visible = true
                            if moving then
                                -- Start clipped below the parent and faded
                                -- out; the rows underneath are moving down at
                                -- the same time, so nothing overlaps visibly.
                                row.Position = UDim2.fromOffset(target.X.Offset, target.Y.Offset + 8)
                                row.GroupTransparency = 1
                                self:_anim(row, { GroupTransparency = 0 }, 0.12)
                            else
                                row.Position = target
                                row.GroupTransparency = 0
                            end
                        end
                        place(row, target)
                        y += SUBTAB_H + SUBTAB_GAP
                    elseif subEntry.Expanded then
                        subEntry.Expanded = false
                        if moving then
                            self:_anim(row, { GroupTransparency = 1 }, 0.07)
                            task.delay(0.08, function()
                                local current = self.SelectedTab and (self.SelectedTab.ParentTab or self.SelectedTab)
                                if current ~= tab then
                                    row.Visible = false
                                    row.GroupTransparency = 0
                                end
                            end)
                        else
                            row.Visible = false
                            row.GroupTransparency = 0
                        end
                    end
                end
            end
            if expanded then
                y += NAV_ROW_GAP
            end
        end
        y += 28
    end
    self.NavFrame.CanvasSize = UDim2.fromOffset(0, y + 4)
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
        -- The signature covers every subtab, not just the open group's, so
        -- opening a group only repositions existing rows.
        for _, sub in ipairs(tab.SubTabs or {}) do
            parts[#parts + 1] = "sub|" .. table.concat({
                tostring(sub.Name),
                tostring(sub.Icon),
                tostring(sub.Dim),
            }, "|")
        end
    end
    local signature = table.concat(parts, ";")
    if signature == self.NavSignature and self.NavHighlight then
        self:_layoutSidebar(true)
        self:_updateSidebar(true)
        self:_scrollNavTo()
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

    self._NavGroups = {}
    for _, groupName in ipairs(order) do
        table.insert(self._NavGroups, { Name = groupName, Tabs = groups[groupName] })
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

            -- Every subtab gets a row now, hidden until its parent is open.
            -- Building them during setup means the first expansion is instant
            -- and their artwork is fetched before anyone clicks.
            do
                for _, sub in ipairs(tab.SubTabs or {}) do
                    local subActive = sub == selected
                    local subDim = (not subActive) and sub.Dim
                    -- A per-row CanvasGroup lets the whole subtab fade as one
                    -- unit while the rail reflows; text/icon colour tweens are
                    -- untouched by the fade.
                    local subWrap = new("CanvasGroup", {
                        Name = "SubWrap_" .. sub.Name,
                        Position = UDim2.fromOffset(NAV_ROW_X + SUBTAB_INDENT, y),
                        Size = UDim2.fromOffset(NAV_ROW_W - SUBTAB_INDENT, SUBTAB_H),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Visible = false,
                        GroupTransparency = 0,
                        ZIndex = 5,
                    }, nav)
                    local subRow = new("TextButton", {
                        Name = "SubTab_" .. sub.Name,
                        Position = UDim2.fromOffset(0, 0),
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BackgroundTransparency = 1,
                        Text = "",
                        AutoButtonColor = false,
                        BorderSizePixel = 0,
                        ZIndex = 5,
                    }, subWrap)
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
                        Row = subWrap,
                        Button = subRow,
                        IsSubTab = true,
                        ParentTab = tab,
                        Active = subActive,
                        Expanded = false,
                        TargetPosition = subWrap.Position,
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

    self:_layoutSidebar(false)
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

    -- Do the rail and scroll work before the first tween starts. Starting the
    -- page motion and then rebuilding the sidebar in the same frame hid most
    -- of the travel behind the hitch, which made the swap read as a snap.
    self.Page.CanvasSize = UDim2.fromOffset(0, math.max(target.CanvasHeight or PAGE_H, PAGE_H))
    self.Page.CanvasPosition = Vector2.zero
    self:_buildSidebar()

    for _, view in ipairs(self:_pages()) do
        local page = view.page
        if view == target then
            page.Visible = true
            page.ZIndex = 4
            if self.Animations and previous and previous ~= target then
                -- One page animates, not two. The old page is hidden in this
                -- same frame, so there is no ghosted cross-fade. The page rises
                -- 10px and fades in from half opacity: a short Quart settle
                -- instead of a long horizontal glide. Position uses *scale*,
                -- not offset — UDim2 offsets are integer pixels, so an offset
                -- tween stepped 1px at a time and flattened the curve.
                page.GroupTransparency = 0.5
                page.Position = UDim2.fromScale(0, PAGE_LIFT)
                self:_anim(page, { Position = UDim2.fromScale(0, 0) }, "Page")
                self:_anim(page, { GroupTransparency = 0 }, 0.12)
            else
                page.GroupTransparency = 0
                page.Position = UDim2.fromOffset(0, 0)
            end
        else
            -- Stop an in-flight page tween before hiding; otherwise it keeps
            -- writing the old start values to a page that is no longer shown.
            self:_stopTweens(page, { "GroupTransparency", "Position" })
            page.Visible = false
            page.GroupTransparency = 0
            page.Position = UDim2.fromOffset(0, 0)
            page.ZIndex = 3
        end
    end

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
