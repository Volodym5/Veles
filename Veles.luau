-- Variables 
    local uis = game:GetService("UserInputService") 
    local players = game:GetService("Players") 
    local ws = game:GetService("Workspace")
    local rs = game:GetService("ReplicatedStorage")
    local http_service = game:GetService("HttpService")
    local gui_service = game:GetService("GuiService")
    local lighting = game:GetService("Lighting")
    local run = game:GetService("RunService")
    local stats = game:GetService("Stats")
    local coregui = game:GetService("CoreGui")
    local debris = game:GetService("Debris")
    local tween_service = game:GetService("TweenService")
    local sound_service = game:GetService("SoundService")
    local virtual_input = game:GetService("VirtualInputManager")

    local vec2 = Vector2.new
    local vec3 = Vector3.new
    local dim2 = UDim2.new
    local dim = UDim.new 
    local rect = Rect.new
    local cfr = CFrame.new
    local empty_cfr = cfr()
    local point_object_space = empty_cfr.PointToObjectSpace
    local angle = CFrame.Angles
    local dim_offset = UDim2.fromOffset

    local color = Color3.new
    local rgb = Color3.fromRGB
    local hex = Color3.fromHex
    local hsv = Color3.fromHSV
    local rgbseq = ColorSequence.new
    local rgbkey = ColorSequenceKeypoint.new
    local numseq = NumberSequence.new
    local numkey = NumberSequenceKeypoint.new

    local camera = ws.CurrentCamera
    local lp = players.LocalPlayer 
    local mouse = lp:GetMouse() 
    local gui_offset = gui_service:GetGuiInset().Y

    local max = math.max 
    local floor = math.floor 
    local min = math.min 
    local abs = math.abs 
    local noise = math.noise
    local rad = math.rad 
    local random = math.random 
    local pow = math.pow 
    local sin = math.sin 
    local pi = math.pi 
    local tan = math.tan 
    local atan2 = math.atan2 
    local clamp = math.clamp 

    local insert = table.insert 
    local find = table.find 
    local remove = table.remove
    local concat = table.concat
-- 

-- Library init
    getgenv().library = {
        directory = "milenium",
        folders = {
            "/fonts",
            "/configs",
        },
        flags = {},
        config_flags = {},
        connections = {},   
        notifications = {notifs = {}},
        current_open; 
        binding_key = false;
    }

    local themes = {
        preset = {
            accent = rgb(155, 150, 219),
        }, 

        utility = {
            accent = {
                BackgroundColor3 = {}, 	
                TextColor3 = {}, 
                ImageColor3 = {}, 
                ScrollBarImageColor3 = {} 
            },
        }
    }

    local keys = {
        [Enum.KeyCode.LeftShift] = "LS",
        [Enum.KeyCode.RightShift] = "RS",
        [Enum.KeyCode.LeftControl] = "LC",
        [Enum.KeyCode.RightControl] = "RC",
        [Enum.KeyCode.Insert] = "INS",
        [Enum.KeyCode.Backspace] = "BS",
        [Enum.KeyCode.Return] = "Ent",
        [Enum.KeyCode.LeftAlt] = "LA",
        [Enum.KeyCode.RightAlt] = "RA",
        [Enum.KeyCode.CapsLock] = "CAPS",
        [Enum.KeyCode.One] = "1",
        [Enum.KeyCode.Two] = "2",
        [Enum.KeyCode.Three] = "3",
        [Enum.KeyCode.Four] = "4",
        [Enum.KeyCode.Five] = "5",
        [Enum.KeyCode.Six] = "6",
        [Enum.KeyCode.Seven] = "7",
        [Enum.KeyCode.Eight] = "8",
        [Enum.KeyCode.Nine] = "9",
        [Enum.KeyCode.Zero] = "0",
        [Enum.KeyCode.KeypadOne] = "Num1",
        [Enum.KeyCode.KeypadTwo] = "Num2",
        [Enum.KeyCode.KeypadThree] = "Num3",
        [Enum.KeyCode.KeypadFour] = "Num4",
        [Enum.KeyCode.KeypadFive] = "Num5",
        [Enum.KeyCode.KeypadSix] = "Num6",
        [Enum.KeyCode.KeypadSeven] = "Num7",
        [Enum.KeyCode.KeypadEight] = "Num8",
        [Enum.KeyCode.KeypadNine] = "Num9",
        [Enum.KeyCode.KeypadZero] = "Num0",
        [Enum.KeyCode.Minus] = "-",
        [Enum.KeyCode.Equals] = "=",
        [Enum.KeyCode.Tilde] = "~",
        [Enum.KeyCode.LeftBracket] = "[",
        [Enum.KeyCode.RightBracket] = "]",
        [Enum.KeyCode.RightParenthesis] = ")",
        [Enum.KeyCode.LeftParenthesis] = "(",
        [Enum.KeyCode.Semicolon] = ",",
        [Enum.KeyCode.Quote] = "'",
        [Enum.KeyCode.BackSlash] = "\\",
        [Enum.KeyCode.Comma] = ",",
        [Enum.KeyCode.Period] = ".",
        [Enum.KeyCode.Slash] = "/",
        [Enum.KeyCode.Asterisk] = "*",
        [Enum.KeyCode.Plus] = "+",
        [Enum.KeyCode.Period] = ".",
        [Enum.KeyCode.Backquote] = "`",
        [Enum.UserInputType.MouseButton1] = "MB1",
        [Enum.UserInputType.MouseButton2] = "MB2",
        [Enum.UserInputType.MouseButton3] = "MB3",
        [Enum.KeyCode.Escape] = "ESC",
        [Enum.KeyCode.Space] = "SPC",
    }
        
    library.__index = library

    for _, path in next, library.folders do 
        makefolder(library.directory .. path)
    end

    local flags = library.flags 
    local config_flags = library.config_flags
    local notifications = library.notifications 

    local fonts = {}; do
        -- The design uses Inter, but network access is not guaranteed: some
        -- executors black-hole GitHub requests and a synchronous fetch would
        -- hang startup. Use font files already in the executor workspace and
        -- fall back to the engine's Gotham faces otherwise.
        local function Register_Font(Name, Weight, Style, Id)
            if not isfile(Id) then
                return nil
            end

            local ok, data = pcall(readfile, Id)
            if not ok or type(data) ~= "string" or #data < 4 then
                return nil
            end

            -- Reject an HTML error page cached under a .ttf name.
            if string.byte(data, 1) ~= 0 or string.byte(data, 2) ~= 1 then
                return nil
            end

            local ok_asset, asset = pcall(getcustomasset, Id)
            if not ok_asset then
                return nil
            end

            if isfile(Name .. ".font") then
                delfile(Name .. ".font")
            end

            local Data = {
                name = Name,
                faces = {
                    {
                        name = "Normal",
                        weight = Weight,
                        style = Style,
                        assetId = asset,
                    },
                },
            }

            local ok_write = pcall(writefile, Name .. ".font", http_service:JSONEncode(Data))
            if not ok_write then
                return nil
            end

            return getcustomasset(Name .. ".font");
        end

        local Medium = Register_Font("Medium", 200, "Normal", "Medium.ttf")
        local SemiBold = Register_Font("SemiBold", 200, "Normal", "SemiBold.ttf")

        fonts = {
            small = Medium and Font.new(Medium, Enum.FontWeight.Regular, Enum.FontStyle.Normal) or Font.fromEnum(Enum.Font.Gotham);
            font = SemiBold and Font.new(SemiBold, Enum.FontWeight.Regular, Enum.FontStyle.Normal) or Font.fromEnum(Enum.Font.GothamMedium);
        }
    end
--

-- Library functions 
    -- Misc functions
        function library:tween(obj, properties, easing_style, time, easing_direction) 
            local tween = tween_service:Create(obj, TweenInfo.new(time or 0.18, easing_style or Enum.EasingStyle.Quint, easing_direction or Enum.EasingDirection.Out, 0, false, 0), properties)
            tween:Play()
                
            return tween
        end

        local rises = setmetatable({}, {__mode = "k"})

        -- Tab switches must never dim their content: a GroupTransparency fade
        -- over the near-black window reads as a bright -> dark -> bright
        -- flash. Swap pages at full opacity and animate the position only.
        function library:rise(obj, resting, distance, time)
            local previous = rises[obj]
            if previous then
                previous:Cancel()
            end

            obj.Position = resting + dim2(0, 0, 0, distance or 6)

            local tween = tween_service:Create(obj, TweenInfo.new(time or 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0), {Position = resting})
            rises[obj] = tween
            tween:Play()

            return tween
        end

        function library:resizify(frame) 
            local Frame = Instance.new("TextButton")
            Frame.Position = dim2(1, -10, 1, -10)
            Frame.BorderColor3 = rgb(0, 0, 0)
            Frame.Size = dim2(0, 10, 0, 10)
            Frame.BorderSizePixel = 0
            Frame.BackgroundColor3 = rgb(255, 255, 255)
            Frame.Parent = frame
            Frame.BackgroundTransparency = 1 
            Frame.Text = ""

            local resizing = false 
            local start_size 
            local start 
            local og_size = frame.Size  

            Frame.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    resizing = true
                    start = input.Position
                    start_size = frame.Size
                end
            end)

            Frame.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    resizing = false
                end
            end)

            library:connection(uis.InputChanged, function(input, game_event) 
                if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local viewport_x = camera.ViewportSize.X
                    local viewport_y = camera.ViewportSize.Y

                    local current_size = dim2(
                        start_size.X.Scale,
                        math.clamp(
                            start_size.X.Offset + (input.Position.X - start.X),
                            og_size.X.Offset,
                            viewport_x
                        ),
                        start_size.Y.Scale,
                        math.clamp(
                            start_size.Y.Offset + (input.Position.Y - start.Y),
                            og_size.Y.Offset,
                            viewport_y
                        )
                    )

                    library:tween(frame, {Size = current_size}, Enum.EasingStyle.Linear, 0.05)
                end
            end)
        end 

        function fag(tbl)
            local Size = 0
            
            for _ in tbl do
                Size = Size + 1
            end
        
            return Size
        end
        
        function library:next_flag()
            local index = fag(library.flags) + 1;
            local str = string.format("flagnumber%s", index)
            
            return str;
        end 

        function library:mouse_in_frame(uiobject)
            local y_cond = uiobject.AbsolutePosition.Y <= mouse.Y and mouse.Y <= uiobject.AbsolutePosition.Y + uiobject.AbsoluteSize.Y
            local x_cond = uiobject.AbsolutePosition.X <= mouse.X and mouse.X <= uiobject.AbsolutePosition.X + uiobject.AbsoluteSize.X

            return (y_cond and x_cond)
        end

        function library:draggify(frame, on_drag_end)
            local dragging = false 
            local start_size = frame.Position
            local start 

            frame.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    start = input.Position
                    start_size = frame.Position
                end
            end)

            frame.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
                    dragging = false

                    if on_drag_end then
                        on_drag_end(frame.Position)
                    end
                end
            end)

            library:connection(uis.InputChanged, function(input, game_event) 
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local viewport_x = camera.ViewportSize.X
                    local viewport_y = camera.ViewportSize.Y

                    local current_position = dim2(
                        0,
                        clamp(
                            start_size.X.Offset + (input.Position.X - start.X),
                            0,
                            viewport_x - frame.Size.X.Offset
                        ),
                        0,
                        math.clamp(
                            start_size.Y.Offset + (input.Position.Y - start.Y),
                            0,
                            viewport_y - frame.Size.Y.Offset
                        )
                    )

                    library:tween(frame, {Position = current_position}, Enum.EasingStyle.Linear, 0.05)
                    library:close_element()
                end
            end)
        end 

        function library:convert(str)
            local values = {}

            for value in string.gmatch(str, "[^,]+") do
                insert(values, tonumber(value))
            end
            
            if #values == 4 then              
                return unpack(values)
            else 
                return
            end
        end
        
        function library:convert_enum(enum)
            local enum_parts = {}
        
            for part in string.gmatch(enum, "[%w_]+") do
                insert(enum_parts, part)
            end
        
            local enum_table = Enum
            for i = 2, #enum_parts do
                local enum_item = enum_table[enum_parts[i]]
        
                enum_table = enum_item
            end
        
            return enum_table
        end

        local config_holder;
        function library:update_config_list() 
            if not config_holder then 
                return 
            end
            
            local list = {}
            
            for idx, file in listfiles(library.directory .. "/configs") do
                local name = file:gsub(library.directory .. "/configs\\", ""):gsub(".cfg", ""):gsub(library.directory .. "\\configs\\", "")
                list[#list + 1] = name
            end

            config_holder.refresh_options(list)
        end 

        function library:get_config()
            local Config = {}
            
            for _, v in next, flags do
                if type(v) == "table" and v.key then
                    Config[_] = {active = v.active, mode = v.mode, key = tostring(v.key)}
                elseif type(v) == "table" and v["Transparency"] and v["Color"] then
                    Config[_] = {Transparency = v["Transparency"], Color = v["Color"]:ToHex()}
                else
                    Config[_] = v
                end
            end 
            
            return http_service:JSONEncode(Config)
        end

        function library:load_config(config_json) 
            local config = http_service:JSONDecode(config_json)
            
            for _, v in config do 
                local function_set = library.config_flags[_]
                
                if _ == "config_name_list" then 
                    continue 
                end

                if function_set then 
                    if type(v) == "table" and v["Transparency"] and v["Color"] then
                        function_set(hex(v["Color"]), v["Transparency"])
                    elseif type(v) == "table" and v["active"] then 
                        function_set(v)
                    else
                        function_set(v)
                    end
                end 
            end 
        end 
        
        function library:round(number, float) 
            local multiplier = 1 / (float or 1)

            return floor(number * multiplier + 0.5) / multiplier
        end 

        function library:apply_theme(instance, theme, property) 
            insert(themes.utility[theme][property], instance)
        end

        function library:update_theme(theme, color)
            for _, property in themes.utility[theme] do 

                for m, object in property do 
                    if object[_] == themes.preset[theme] then 
                        object[_] = color 
                    end 
                end 
            end 

            themes.preset[theme] = color 
        end 

        function library:connection(signal, callback)
            local connection = signal:Connect(callback)
            
            insert(library.connections, connection)

            return connection 
        end

        -- True when the pointer is inside the visible menu window. Mouse
        -- key binds check this so clicking window chrome or a non-interactive
        -- label does not count as a click in the 3D world.
        function library:mouse_over_menu()
            local screen = library[ "items" ]
            local window = library.current_window
            local main = window and window.items and window.items[ "main" ]

            if not screen or not screen.Enabled or not main or not main.Parent then
                return false
            end

            local pointer = uis:GetMouseLocation()
            local position = main.AbsolutePosition + vec2(0, gui_offset)
            local size = main.AbsoluteSize

            return pointer.X >= position.X and pointer.X <= position.X + size.X
                and pointer.Y >= position.Y and pointer.Y <= position.Y + size.Y
        end

        function library:close_element(new_path) 
            local open_element = library.current_open

            if open_element and new_path ~= open_element then
                open_element.set_visible(false)
                open_element.open = false;
            end 

            if new_path ~= open_element then 
                library.current_open = new_path or nil;
            end
        end 

        function library:create(instance, options)
            local ins = Instance.new(instance) 
            
            for prop, value in options do 
                ins[prop] = value
            end
            
            return ins 
        end

        function library:unload_menu() 
            library._unloading = true

            if library[ "editor" ] then 
                library[ "editor" ]:Destroy()
            end

            if library[ "items" ] then 
                library[ "items" ]:Destroy()
            end

            if library[ "other" ] then 
                library[ "other" ]:Destroy()
            end 
            
            for index, connection in library.connections do 
                connection:Disconnect() 
                connection = nil 
            end

            if getgenv().library == library then
                getgenv().library = nil
            end
            
            library = nil 
        end 
    --
    
    -- Library element functions
        function library:window(properties)
            local cfg = { 
                suffix = properties.suffix or properties.Suffix or "tech";
                name = properties.name or properties.Name or "nebula";
                game_name = properties.gameInfo or properties.game_info or properties.GameInfo or "Milenium for Counter-Strike: Global Offensive";
                size = properties.size or properties.Size or dim2(0, 800, 0, 600);
                selected_tab;
                items = {};

                -- The menu key is owned by the library, not the demo. Delete is
                -- the default so the menu is usable without any setup; the
                -- Settings tab can rebind it at runtime.
                toggle_key = properties.toggleKey or properties.ToggleKey or properties.menuKey or properties.MenuKey or Enum.KeyCode.Delete;
                settings = nil;
                _syncing_key = false;

                tween;
            }
            
            library[ "items" ] = library:create( "ScreenGui" , {
                Parent = coregui;
                Name = "\0";
                Enabled = true;

                -- Sibling keeps z-ordering local to each parent so layered
                -- elements inside the window sort against their own siblings.
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
                IgnoreGuiInset = true;
            });
            
            library[ "other" ] = library:create( "ScreenGui" , {
                Parent = coregui;
                Name = "\0";
                Enabled = false;
                ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
                IgnoreGuiInset = true;
            }); 

            local menu_position
            local menu_tweens = {}
            local menu_generation = 0
            local menu_hidden = false

            local items = cfg.items; do
                -- Center from the viewport directly: reading AbsolutePosition on
                -- the same frame the ScreenGui is created can return stale
                -- coordinates. This supports both offset and scale sizes.
                local viewport = camera.ViewportSize
                local window_size = cfg.size
                local centered_x = (viewport.X * (1 - window_size.X.Scale) - window_size.X.Offset) / 2
                local centered_y = (viewport.Y * (1 - window_size.Y.Scale) - window_size.Y.Offset) / 2

                items[ "main" ] = library:create( "CanvasGroup" , {
                    Parent = library[ "items" ];
                    Size = cfg.size;
                    Name = "\0";
                    Position = dim2(0, centered_x, 0, centered_y);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    GroupTransparency = 0;
                    BackgroundColor3 = rgb(14, 14, 16)
                });

                menu_position = items[ "main" ].Position

                library:create( "UICorner" , {
                    Parent = items[ "main" ];
                    CornerRadius = dim(0, 10)
                });
                
                items[ "window_stroke" ] = library:create( "UIStroke" , {
                    Color = rgb(23, 23, 29);
                    Parent = items[ "main" ];
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                });
                
                items[ "side_frame" ] = library:create( "Frame" , {
                    Parent = items[ "main" ];
                    BackgroundTransparency = 1;
                    Name = "\0";
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 196, 1, -25);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(14, 14, 16)
                });
                
                library:create( "Frame" , {
                    AnchorPoint = vec2(1, 0);
                    Parent = items[ "side_frame" ];
                    Position = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 1, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(21, 21, 23)
                });
                
                items[ "button_holder" ] = library:create( "Frame" , {
                    Parent = items[ "side_frame" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 0, 0, 60);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 1, -60);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); cfg.button_holder = items[ "button_holder" ];
                
                library:create( "UIListLayout" , {
                    Parent = items[ "button_holder" ];
                    Padding = dim(0, 5);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                library:create( "UIPadding" , {
                    PaddingTop = dim(0, 16);
                    PaddingBottom = dim(0, 36);
                    Parent = items[ "button_holder" ];
                    PaddingRight = dim(0, 11);
                    PaddingLeft = dim(0, 10)
                });

                local accent = themes.preset.accent
                items[ "title" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = name;
                    Parent = items[ "side_frame" ];
                    Name = "\0";
                    Text = string.format('<u>%s</u><font color = "rgb(255, 255, 255)">%s</font>', cfg.name, cfg.suffix);
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 70);
                    TextColor3 = themes.preset.accent;
                    BorderSizePixel = 0;
                    RichText = true;
                    TextSize = 30;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); library:apply_theme(items[ "title" ], "accent", "TextColor3");
                
                items[ "multi_holder" ] = library:create( "Frame" , {
                    Parent = items[ "main" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 196, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -196, 0, 56);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); cfg.multi_holder = items[ "multi_holder" ];
                
                library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = items[ "multi_holder" ];
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(21, 21, 23)
                });
                
                items[ "shadow" ] = library:create( "ImageLabel" , {
                    ImageColor3 = rgb(0, 0, 0);
                    ScaleType = Enum.ScaleType.Slice;

                    -- The window is a CanvasGroup so the whole menu can fade;
                    -- CanvasGroups clip children to their bounds, so the soft
                    -- shadow lives beside the window and follows it. It starts
                    -- hidden until the first sync, when AbsoluteSize is valid.
                    Parent = library[ "items" ];
                    BorderColor3 = rgb(0, 0, 0);
                    Name = "\0";
                    BackgroundColor3 = rgb(255, 255, 255);
                    Size = dim2(0, 875, 0, 675);
                    AnchorPoint = vec2(0, 0);
                    Image = "rbxassetid://112971167999062";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 0, 0, 0);
                    SliceScale = 0.75;
                    ZIndex = -100;
                    BorderSizePixel = 0;
                    Visible = false;
                    SliceCenter = rect(vec2(112, 112), vec2(147, 147))
                });

                local function sync_menu_shadow()
                    local main = items[ "main" ]
                    local shadow = items[ "shadow" ]

                    if not main.Parent then
                        return
                    end

                    local size = main.AbsoluteSize

                    if size.X <= 0 or size.Y <= 0 then
                        return
                    end

                    -- Use Position, not AbsolutePosition: both objects share a
                    -- parent, and AbsolutePosition subtracts the GUI inset even
                    -- when the ScreenGui ignores it. Position is always the
                    -- rendered corner.
                    local position = main.Position

                    shadow.Position = dim2(
                        position.X.Scale, position.X.Offset - 37.5,
                        position.Y.Scale, position.Y.Offset - 37.5
                    )
                    shadow.Size = dim_offset(size.X + 75, size.Y + 75)
                    shadow.Visible = true
                end

                library:connection(run.RenderStepped, sync_menu_shadow)
                
                library:create( "UICorner" , {
                    Parent = items[ "shadow" ];
                    CornerRadius = dim(0, 5)
                });
                
                items[ "info" ] = library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = items[ "main" ];
                    Name = "\0";
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 25);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(23, 23, 25)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "info" ];
                    CornerRadius = dim(0, 10)
                });
                
                items[ "grey_fill" ] = library:create( "Frame" , {
                    Name = "\0";
                    Parent = items[ "info" ];
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 6);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(23, 23, 25)
                });
                
                items[ "game" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    Parent = items[ "info" ];
                    TextColor3 = rgb(79, 79, 80);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.game_name;
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    AnchorPoint = vec2(0, 0.5);
                    Position = dim2(0, 10, 0.5, -1);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); 
                
                items[ "other_info" ] = library:create( "TextLabel" , {
                    Parent = items[ "info" ];
                    RichText = true;
                    Name = "\0";
                    TextColor3 = themes.preset.accent;
                    BorderColor3 = rgb(0, 0, 0);
                    Text = '<font color="rgb(79, 79, 80)">32 days left, </font>' .. cfg.name .. cfg.suffix;
                    Size = dim2(1, 0, 0, 0);
                    Position = dim2(0, -10, 0.5, -1);
                    AnchorPoint = vec2(0, 0.5);
                    BorderSizePixel = 0;
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Right;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    FontFace = fonts.font;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); library:apply_theme(items[ "other_info" ], "accent", "TextColor3");        
            end 

            do -- Other
                library:draggify(items[ "main" ], function(position)
                    if not menu_hidden then
                        menu_position = position
                    end
                end)

                library:resizify(items[ "main" ])
            end 

            -- Open/close motion. The window never scales, so text keeps its
            -- final size and sharpness the whole time. Opening lifts the
            -- window 24px into place while it clears a 50% veil; closing
            -- sinks 14px while it dissolves to fully transparent, so the
            -- last visible frame is already invisible.
            local menu_open_rise = 24
            local menu_open_fade = 0.5
            local menu_close_rise = 14
            local menu_close_fade = 0.28
            local menu_move_in = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local menu_move_out = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local menu_fade_in = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            local menu_fade_out = TweenInfo.new(menu_close_fade, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

            local function cancel_menu_tweens()
                for _, tween in ipairs(menu_tweens) do
                    tween:Cancel()
                end
                table.clear(menu_tweens)
            end

            local function animate_menu(move_info, fade_info, position, transparency, shadow_transparency)
                cancel_menu_tweens()

                menu_tweens[1] = tween_service:Create(items[ "main" ], move_info, {Position = position})
                menu_tweens[2] = tween_service:Create(items[ "main" ], fade_info, {GroupTransparency = transparency})
                menu_tweens[3] = tween_service:Create(items[ "shadow" ], fade_info, {ImageTransparency = shadow_transparency})

                -- A UIStroke on a CanvasGroup is rendered outside the group
                -- composite, so GroupTransparency does not dim it. Fade it on
                -- its own with the same curve so the outline never floats.
                menu_tweens[4] = tween_service:Create(items[ "window_stroke" ], fade_info, {Transparency = transparency})

                for _, tween in ipairs(menu_tweens) do
                    tween:Play()
                end
            end

            local function open_menu(force)
                -- Fresh state only when the window is actually reappearing.
                -- Reopening mid-close keeps the current position and fade so
                -- the reversal is continuous.
                if force or not library[ "items" ].Enabled then
                    items[ "main" ].Position = menu_position + dim_offset(0, menu_open_rise)
                    items[ "main" ].GroupTransparency = menu_open_fade
                    items[ "window_stroke" ].Transparency = menu_open_fade
                    items[ "shadow" ].ImageTransparency = menu_open_fade + 0.2
                end

                library[ "items" ].Enabled = true
                animate_menu(menu_move_in, menu_fade_in, menu_position, 0, 0)
            end

            local function close_menu(generation)
                local target = menu_position + dim_offset(0, menu_close_rise)

                animate_menu(menu_move_out, menu_fade_out, target, 1, 1)

                -- Disable only after the fade finishes, on a frame that is
                -- already fully transparent. A newer toggle bumps the
                -- generation and keeps the menu alive.
                menu_tweens[3].Completed:Connect(function()
                    if generation == menu_generation and menu_hidden then
                        library[ "items" ].Enabled = false

                        -- Deferred so the transparency tweens cannot land
                        -- their final 1 after this reset on the same frame.
                        task.defer(function()
                            if generation == menu_generation and menu_hidden then
                                items[ "main" ].GroupTransparency = 0
                                items[ "window_stroke" ].Transparency = 0
                                items[ "main" ].Position = menu_position
                                items[ "shadow" ].ImageTransparency = 0
                            end
                        end)
                    end
                end)
            end

            open_menu(true)

            function cfg.toggle_menu(bool) 
                if bool == not menu_hidden then 
                    return 
                end 

                menu_generation += 1
                local generation = menu_generation

                if bool then
                    menu_hidden = false
                    open_menu(false)
                else
                    menu_hidden = true
                    library:close_element()
                    close_menu(generation)
                end
            end 

            do -- Settings and menu key
                local gear_icon = properties.settingsIcon or properties.SettingsIcon or properties.settings_icon or "rbxassetid://129380150574313"

                local override_settings = properties.OverrideSettings
                if override_settings == nil then
                    override_settings = properties.overrideSettings
                end
                if override_settings == nil then
                    override_settings = properties.override_settings
                end
                override_settings = override_settings == true

                local custom_settings = properties.Settings or properties.settings or {}
                if type(custom_settings) == "function" then
                    local ok, result = pcall(custom_settings, cfg)
                    custom_settings = ok and type(result) == "table" and result or {}
                end
                if type(custom_settings) ~= "table" then
                    custom_settings = {}
                end

                local entries = {}
                for _, entry in ipairs(custom_settings) do
                    if type(entry) == "table" then
                        entries[#entries + 1] = entry
                    end
                end
                if #entries == 0 then
                    for _, entry in pairs(custom_settings) do
                        if type(entry) == "table" then
                            entries[#entries + 1] = entry
                        end
                    end
                end

                local function lower(value)
                    return type(value) == "string" and string.lower(value) or ""
                end

                local function entry_id(entry)
                    return entry.id or entry.Id or entry.flag or entry.Flag
                end

                local function entry_name(entry)
                    return entry.name or entry.Name
                end

                local function overrides(entry, id, name)
                    if entry_id(entry) == id then
                        return true
                    end

                    local explicitly = entry.override == true or entry.Override == true
                    if override_settings or explicitly then
                        local custom_name = entry_name(entry)
                        if custom_name and lower(custom_name) == lower(name) then
                            return true
                        end
                    end

                    return false
                end

                local accent_entry
                local key_entry
                local unload_entry
                for _, entry in ipairs(entries) do
                    if not accent_entry and overrides(entry, "menu_accent", "Menu Accent") then
                        accent_entry = entry
                    end
                    if not key_entry and overrides(entry, "menu_key", "Menu Key") then
                        key_entry = entry
                    end
                    if not unload_entry and overrides(entry, "menu_unload", "Unload UI") then
                        unload_entry = entry
                    end
                end

                local settings_ref = {
                    page = nil;
                    column = nil;
                    section = nil;
                    accent = nil;
                    keybind = nil;
                    unload = nil;
                    components = {};
                    override = override_settings;
                }
                cfg.settings = settings_ref

                function cfg.set_toggle_key(key)
                    if key == nil or key == "NONE" then
                        return
                    end

                    cfg.toggle_key = key

                    local keybind = cfg.settings and cfg.settings.keybind
                    if keybind and keybind.key ~= key and not cfg._syncing_key and type(keybind.set) == "function" then
                        cfg._syncing_key = true
                        keybind.set(key)
                        cfg._syncing_key = false
                    end
                end

                library:connection(uis.InputBegan, function(input, game_event)
                    if library.binding_key then
                        return
                    end

                    if uis:GetFocusedTextBox() then
                        return
                    end

                    local is_keyboard = input.UserInputType == Enum.UserInputType.Keyboard
                    local selected = is_keyboard and input.KeyCode or input.UserInputType
                    if selected ~= cfg.toggle_key then
                        return
                    end

                    if not is_keyboard then
                        -- Mouse menu bindings: ignore clicks consumed by any
                        -- GUI, and clicks inside the open window, so using the
                        -- menu can never toggle it shut.
                        if game_event then
                            return
                        end

                        if not menu_hidden and library:mouse_over_menu() then
                            return
                        end
                    end

                    cfg.toggle_menu(menu_hidden)
                end)

                task.defer(function()
                    if not library or not cfg.items[ "main" ] or not cfg.items[ "main" ].Parent then
                        return
                    end

                    local ok, err = pcall(function()

                    local page = library.tab(cfg, {
                        name = "Settings";
                        icon = gear_icon;
                        tabs = { "Menu" };
                        order = 1000;
                        auto_select = true;
                    })

                    local column = page:column({})
                    local section = column:section({
                        name = "Menu";
                        size = 1;
                        default = true;
                        icon = gear_icon;
                    })

                    settings_ref.page = page
                    settings_ref.column = column
                    settings_ref.section = section

                    local function copy(entry)
                        local result = {}
                        for property, value in pairs(entry) do
                            result[property] = value
                        end
                        return result
                    end

                    local function create(entry, tag)
                        local kind = entry.type or entry.Type
                        if type(kind) ~= "string" then
                            return nil
                        end

                        kind = string.lower(kind)
                        local method = section[kind]
                        if type(method) ~= "function" then
                            return nil
                        end

                        local options = copy(entry)
                        local element

                        if tag == "accent" and kind == "colorpicker" then
                            options.name = options.name or options.Name or "Menu Accent"
                            options.color = options.color or options.Color or themes.preset.accent

                            local callback = options.callback or options.Callback
                            options.callback = function(value, alpha)
                                if callback then
                                    callback(value, alpha)
                                end
                                library:update_theme("accent", value)
                            end
                        elseif tag == "key" and kind == "keybind" then
                            options.name = options.name or options.Name or "Menu Key"
                            options.key = options.key or options.Key or cfg.toggle_key
                            options.mode = options.mode or options.Mode or "Toggle"

                            -- Escape must cancel a menu-key listen rather than
                            -- clear the key, or the menu could become unopenable.
                            options.cancel_binding = true

                            local callback = options.callback or options.Callback
                            options.callback = function(active)
                                if callback then
                                    callback(active)
                                end
                                if element and not cfg._syncing_key then
                                    if element.key == nil or element.key == "NONE" then
                                        cfg._syncing_key = true
                                        element.set(cfg.toggle_key)
                                        cfg._syncing_key = false
                                    else
                                        cfg.set_toggle_key(element.key)
                                    end
                                end
                            end
                        elseif tag == "unload" and kind == "button" then
                            options.name = options.name or options.Name or "Unload UI"

                            local callback = options.callback or options.Callback
                            options.callback = function()
                                if callback then
                                    callback()
                                end
                                library:unload_menu()
                            end
                        end

                        local ok, created = pcall(method, section, options)
                        if not ok then
                            warn("[Veles] Settings entry failed: " .. tostring(created))
                            return nil
                        end

                        element = created
                        return element
                    end

                    local accent = accent_entry and create(accent_entry, "accent") or nil
                    if not accent then
                        accent = create({
                            type = "colorpicker";
                            name = "Menu Accent";
                            flag = "menu_accent";
                        }, "accent")
                    end

                    settings_ref.accent = accent
                    if accent then
                        settings_ref.components[ "menu_accent" ] = accent
                    end

                    local keybind = key_entry and create(key_entry, "key") or nil
                    if not keybind then
                        keybind = create({
                            type = "keybind";
                            name = "Menu Key";
                            flag = "menu_key";
                            key = cfg.toggle_key;
                            mode = "Toggle";
                        }, "key")
                    end

                    if keybind and keybind.key then
                        cfg.toggle_key = keybind.key
                    end

                    settings_ref.keybind = keybind
                    if keybind then
                        settings_ref.components[ "menu_key" ] = keybind
                    end

                    for _, entry in ipairs(entries) do
                        if entry ~= accent_entry and entry ~= key_entry and entry ~= unload_entry then
                            local element = create(entry)
                            if element then
                                local id = entry_id(entry)
                                if id then
                                    settings_ref.components[ id ] = element
                                end
                            end
                        end
                    end

                    -- Unload stays last: it is destructive, so it sits below
                    -- any developer rows instead of between the defaults.
                    local unload = unload_entry and create(unload_entry, "unload") or nil
                    if not unload then
                        unload = create({
                            type = "button";
                            name = "Unload UI";
                            flag = "menu_unload";
                        }, "unload")
                    end

                    settings_ref.unload = unload
                    if unload then
                        settings_ref.components[ "menu_unload" ] = unload
                    end
                    end)
                    if not ok then
                        warn("[Veles] Settings UI failed: " .. tostring(err))
                    end
                end)
            end 

            library.current_window = cfg
                
            return setmetatable(cfg, library)
        end 

        function library:tab(properties)
            local cfg = {
                name = properties.name or properties.Name or "visuals"; 
                icon = properties.icon or properties.Icon or "http://www.roblox.com/asset/?id=6034767608";
                order = properties.order or properties.Order or 0;
                auto_select = properties.auto_select ~= false and properties.AutoSelect ~= false;
                
                -- multi 
                tabs = properties.tabs or properties.Tabs or {"Main", "Misc.", "Settings"};
                pages = {}; -- data store for multi sections
                current_multi; 
                
                items = {};
            } 

            local items = cfg.items; do 
                items[ "tab_holder" ] = library:create( "CanvasGroup" , {
                    Parent = library.cache;
                    Name = "\0";
                    Visible = false;
                    BackgroundTransparency = 1;
                    ClipsDescendants = true;
                    GroupTransparency = 0;
                    Position = dim2(0, 196, 0, 56);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -196, 1, -81);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                -- Tab buttons 
                    items[ "button" ] = library:create( "TextButton" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(255, 255, 255);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        Parent = self.items[ "button_holder" ];
                        AutoButtonColor = false;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        Size = dim2(1, 0, 0, 35);
                        BorderSizePixel = 0;
                        TextSize = 16;
                        LayoutOrder = cfg.order;
                        BackgroundColor3 = rgb(29, 29, 29)
                    });
                    
                    items[ "icon" ] = library:create( "ImageLabel" , {
                        ImageColor3 = rgb(79, 79, 80);
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = items[ "button" ];
                        AnchorPoint = vec2(0, 0.5);
                        Image = cfg.icon;
                        BackgroundTransparency = 1;
                        Position = dim2(0, 10, 0.5, 0);
                        Name = "\0";
                        Size = dim2(0, 22, 0, 22);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    }); library:apply_theme(items[ "icon" ], "accent", "ImageColor3");
                    
                    items[ "name" ] = library:create( "TextLabel" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(79, 79, 80);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = cfg.name;
                        Parent = items[ "button" ];
                        Name = "\0";
                        Size = dim2(0, 0, 1, 0);
                        Position = dim2(0, 40, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.X;
                        TextSize = 16;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIPadding" , {
                        Parent = items[ "name" ];
                        PaddingRight = dim(0, 5);
                        PaddingLeft = dim(0, 5)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "button" ];
                        CornerRadius = dim(0, 7)
                    });
                    
                    library:create( "UIStroke" , {
                        Color = rgb(23, 23, 29);
                        Parent = items[ "button" ];
                        Enabled = false;
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    });
                -- 

                -- Multi Sections
                    items[ "multi_section_button_holder" ] = library:create( "CanvasGroup" , {
                        Parent = library.cache;
                        BackgroundTransparency = 1;
                        Name = "\0";
                        Visible = false;
                        GroupTransparency = 0;
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIListLayout" , {
                        Parent = items[ "multi_section_button_holder" ];
                        Padding = dim(0, 7);
                        SortOrder = Enum.SortOrder.LayoutOrder;
                        FillDirection = Enum.FillDirection.Horizontal
                    });
                    
                    library:create( "UIPadding" , {
                        PaddingTop = dim(0, 8);
                        PaddingBottom = dim(0, 7);
                        Parent = items[ "multi_section_button_holder" ];
                        PaddingRight = dim(0, 7);
                        PaddingLeft = dim(0, 7)
                    });                        

                    for index, section in cfg.tabs do
                        local data = {items = {}, index = index} 

                        local multi_items = data.items; do 
                            -- Button
                                multi_items[ "button" ] = library:create( "TextButton" , {
                                    FontFace = fonts.font;
                                    TextColor3 = rgb(255, 255, 255);
                                    BorderColor3 = rgb(0, 0, 0);
                                    AutoButtonColor = false;
                                    Text = "";
                                    Parent = items[ "multi_section_button_holder" ];
                                    Name = "\0";
                                    Size = dim2(0, 0, 0, 39);
                                    BackgroundTransparency = 1;
                                    ClipsDescendants = true;
                                    BorderSizePixel = 0;
                                    AutomaticSize = Enum.AutomaticSize.X;
                                    TextSize = 16;
                                    BackgroundColor3 = rgb(25, 25, 29)
                                });
                                
                                multi_items[ "name" ] = library:create( "TextLabel" , {
                                    FontFace = fonts.font;
                                    TextColor3 = rgb(68, 68, 69);
                                    BorderColor3 = rgb(0, 0, 0);
                                    Text = section;
                                    Parent = multi_items[ "button" ];
                                    Name = "\0";
                                    Size = dim2(0, 0, 1, 0);
                                    BackgroundTransparency = 1;
                                    TextXAlignment = Enum.TextXAlignment.Left;
                                    BorderSizePixel = 0;
                                    AutomaticSize = Enum.AutomaticSize.XY;
                                    TextSize = 16;
                                    BackgroundColor3 = rgb(255, 255, 255)
                                });
                                
                                library:create( "UIPadding" , {
                                    Parent = multi_items[ "name" ];
                                    PaddingRight = dim(0, 5);
                                    PaddingLeft = dim(0, 5)
                                });
                                
                                multi_items[ "accent" ] = library:create( "Frame" , {
                                    BorderColor3 = rgb(0, 0, 0);
                                    AnchorPoint = vec2(0, 1);
                                    Parent = multi_items[ "button" ];
                                    BackgroundTransparency = 1;
                                    Position = dim2(0, 10, 1, 4);
                                    Name = "\0";
                                    Size = dim2(1, -20, 0, 6);
                                    BorderSizePixel = 0;
                                    BackgroundColor3 = themes.preset.accent
                                }); library:apply_theme(multi_items[ "accent" ], "accent", "BackgroundColor3");
                                
                                library:create( "UICorner" , {
                                    Parent = multi_items[ "accent" ];
                                    CornerRadius = dim(0, 999)
                                });
                                
                                library:create( "UIPadding" , {
                                    Parent = multi_items[ "button" ];
                                    PaddingRight = dim(0, 10);
                                    PaddingLeft = dim(0, 10)
                                });
                                
                                library:create( "UICorner" , {
                                    Parent = multi_items[ "button" ];
                                    CornerRadius = dim(0, 7)
                                }); 
                            --

                            -- Tab 
                                multi_items[ "tab" ] = library:create( "CanvasGroup" , {
                                    Parent = library.cache;
                                    BackgroundTransparency = 1;
                                    Name = "\0";
                                    BorderColor3 = rgb(0, 0, 0);
                                    Size = dim2(1, 0, 1, 0);
                                    BorderSizePixel = 0;
                                    Visible = false;
                                    GroupTransparency = 0;
                                    BackgroundColor3 = rgb(255, 255, 255)
                                });
                                
                                library:create( "UIListLayout" , {
                                    FillDirection = Enum.FillDirection.Vertical;
                                    HorizontalFlex = Enum.UIFlexAlignment.Fill;
                                    Parent = multi_items[ "tab" ];
                                    Padding = dim(0, 7);
                                    SortOrder = Enum.SortOrder.LayoutOrder;
                                    VerticalFlex = Enum.UIFlexAlignment.Fill
                                });
                                
                                library:create( "UIPadding" , {
                                    PaddingTop = dim(0, 7);
                                    PaddingBottom = dim(0, 7);
                                    Parent = multi_items[ "tab" ];
                                    PaddingRight = dim(0, 7);
                                    PaddingLeft = dim(0, 7)
                                });
                            --
                        end

                        data.text = multi_items[ "name" ]
                        data.accent = multi_items[ "accent" ]
                        data.button = multi_items[ "button" ]
                        data.page = multi_items[ "tab" ]
                        data.parent = setmetatable(data, library):sub_tab({}).items[ "tab_parent" ]

                        multi_items[ "button" ].MouseEnter:Connect(function()
                            if cfg.current_multi == data then return end

                            library:tween(multi_items[ "button" ], {BackgroundTransparency = 0.6}, Enum.EasingStyle.Quad, 0.12)
                            library:tween(multi_items[ "name" ], {TextColor3 = rgb(165, 165, 168)}, Enum.EasingStyle.Quad, 0.12)
                        end)

                        multi_items[ "button" ].MouseLeave:Connect(function()
                            if cfg.current_multi == data then return end

                            library:tween(multi_items[ "button" ], {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, 0.12)
                            library:tween(multi_items[ "name" ], {TextColor3 = rgb(68, 68, 69)}, Enum.EasingStyle.Quad, 0.12)
                        end)
                        
                        -- Old column code
                        -- data.left = multi_items[ "left" ]
                        -- data.right = multi_items[ "right" ]

						function data.open_page()
							local page = cfg.current_multi; 
                            
                            if page == data then
                                library:close_element()
                                return
                            end

                            if page then
                                library:tween(page.text, {TextColor3 = rgb(68, 68, 69)})
                                library:tween(page.accent, {BackgroundTransparency = 1})
                                library:tween(page.button, {BackgroundTransparency = 1})

                                local old_page = page.page

                                -- Remove the old page in the same frame; a crossfade
                                -- of two identical grids reads as double text.
                                old_page.Visible = false
                                old_page.Parent = library[ "cache" ]
                                old_page.ZIndex = 1
                            end 
                            
                            library:tween(data.text, {TextColor3 = rgb(255, 255, 255)})
                            library:tween(data.accent, {BackgroundTransparency = 0})
                            library:tween(data.button, {BackgroundTransparency = 0})

                            data.page.ZIndex = 1
                            data.page.Visible = true
                            data.page.Parent = items[ "tab_holder" ]
                            library:rise(data.page, dim2(0, 0, 0, 0), 6, 0.14)

                            cfg.current_multi = data

                            library:close_element()
						end

						multi_items[ "button" ].MouseButton1Down:Connect(function()
							data.open_page() 
						end)

						cfg.pages[#cfg.pages + 1] = setmetatable(data, library)
                    end 

                    cfg.pages[1].open_page()
                --
            end 

            function cfg.open_tab() 
                local selected_tab = self.selected_tab

                if selected_tab and selected_tab[ 4 ] == items[ "tab_holder" ] then 
                    library:close_element()
                    return
                end
                
                if selected_tab then 
                    library:tween(selected_tab[ 1 ], {BackgroundTransparency = 1})
                    library:tween(selected_tab[ 2 ], {ImageColor3 = rgb(79, 79, 80)})
                    library:tween(selected_tab[ 3 ], {TextColor3 = rgb(79, 79, 80)})

                    local old_holder = selected_tab[ 4 ]
                    old_holder.Visible = false
                    old_holder.Parent = library[ "cache" ]
                    old_holder.ZIndex = 1

                    local old_multi = selected_tab[ 5 ]
                    old_multi.Visible = false
                    old_multi.Parent = library[ "cache" ]
                    old_multi.ZIndex = 1
                end

                library:tween(items[ "button" ], {BackgroundTransparency = 0})
                library:tween(items[ "icon" ], {ImageColor3 = themes.preset.accent})
                library:tween(items[ "name" ], {TextColor3 = rgb(255, 255, 255)})

                items[ "tab_holder" ].ZIndex = 1
                items[ "tab_holder" ].Visible = true 
                items[ "tab_holder" ].Parent = self.items[ "main" ]

                items[ "multi_section_button_holder" ].ZIndex = 1
                items[ "multi_section_button_holder" ].Visible = true 
                items[ "multi_section_button_holder" ].Parent = self.items[ "multi_holder" ]

                -- The active page owns the motion so the rise stays inside the
                -- clipping area instead of overlapping the subtab bar.
                if cfg.current_multi then
                    library:rise(cfg.current_multi.page, dim2(0, 0, 0, 0), 6, 0.14)
                end

                self.selected_tab = {
                    items[ "button" ];
                    items[ "icon" ];
                    items[ "name" ];
                    items[ "tab_holder" ];
                    items[ "multi_section_button_holder" ];
                }

                library:close_element()
            end

            local function tab_selected()
                return self.selected_tab and self.selected_tab[ 4 ] == items[ "tab_holder" ]
            end

            items[ "button" ].MouseEnter:Connect(function()
                if tab_selected() then return end

                library:tween(items[ "button" ], {BackgroundTransparency = 0.55}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "icon" ], {ImageColor3 = rgb(145, 145, 148)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "name" ], {TextColor3 = rgb(195, 195, 198)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "button" ].MouseLeave:Connect(function()
                if tab_selected() then return end

                library:tween(items[ "button" ], {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "icon" ], {ImageColor3 = rgb(79, 79, 80)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "name" ], {TextColor3 = rgb(79, 79, 80)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "button" ].MouseButton1Down:Connect(function()
                cfg.open_tab()
            end)
            
            if cfg.auto_select and not self.selected_tab then 
                cfg.open_tab(true) 
            end

            return unpack(cfg.pages)
        end

        function library:seperator(properties)
            local cfg = {items = {}, name = properties.Name or properties.name or "General"}

            local items = cfg.items do 
                items[ "name" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(79, 79, 80);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = self.items[ "button_holder" ];
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    Position = dim2(0, 40, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0; 
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 16;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIPadding" , {
                    Parent = items[ "name" ];
                    PaddingRight = dim(0, 5);
                    PaddingLeft = dim(0, 5)
                });                
            end;    

            return setmetatable(cfg, library)
        end 

        -- Miscellaneous 
            function library:column(properties) 
                local cfg = {items = {}, size = properties.size or 1}

                local items = cfg.items; do     
                    items[ "column" ] = library:create( "Frame" , {
                        Parent = self[ "parent" ] or self.items["tab_parent"];
                        BackgroundTransparency = 1;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 0, cfg.size, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIPadding" , {
                        PaddingBottom = dim(0, 10);
                        Parent = items[ "column" ]
                    });
                    
                    library:create( "UIListLayout" , {
                        Parent = items[ "column" ];
                        HorizontalFlex = Enum.UIFlexAlignment.Fill;
                        Padding = dim(0, 10);
                        FillDirection = Enum.FillDirection.Vertical;
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                end 

                return setmetatable(cfg, library)
            end 

            function library:sub_tab(properties) 
                local cfg = {items = {}, order = properties.order or 0; size = properties.size or 1}

                local items = cfg.items; do 
                    items[ "tab_parent" ] = library:create( "Frame" , {
                        Parent = self.items[ "tab" ];
                        BackgroundTransparency = 1;
                        Name = "\0";
                        Size = dim2(0,0,cfg.size,0);
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        Visible = true;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIListLayout" , {
                        FillDirection = Enum.FillDirection.Horizontal;
                        HorizontalFlex = Enum.UIFlexAlignment.Fill;
                        VerticalFlex = Enum.UIFlexAlignment.Fill;
                        Parent = items[ "tab_parent" ];
                        Padding = dim(0, 7);
                        SortOrder = Enum.SortOrder.LayoutOrder;
                    });
                end

                return setmetatable(cfg, library)
            end 
        --

        function library:section(properties)
            local cfg = {
                name = properties.name or properties.Name or "section"; 
                side = properties.side or properties.Side or "left";
                default = properties.default or properties.Default or false;
                size = properties.size or properties.Size or self.size or 0.5; 
                icon = properties.icon or properties.Icon or "http://www.roblox.com/asset/?id=6022668898";
                fading_toggle = properties.fading or properties.Fading or false;
                items = {};
            };
            
            local items = cfg.items; do 
                items[ "outline" ] = library:create( "Frame" , {
                    Name = "\0";
                    Parent = self.items[ "column" ];
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, cfg.size, -3);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(25, 25, 29)
                });

                library:create( "UICorner" , {
                    Parent = items[ "outline" ];
                    CornerRadius = dim(0, 7)
                });
                
                items[ "inline" ] = library:create( "Frame" , {
                    Parent = items[ "outline" ];
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(22, 22, 24)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "inline" ];
                    CornerRadius = dim(0, 7)
                });
                
                items[ "scrolling" ] = library:create( "ScrollingFrame" , {
                    ScrollBarImageColor3 = rgb(44, 44, 46);
                    Active = true;
                    AutomaticCanvasSize = Enum.AutomaticSize.Y;
                    ScrollBarThickness = 2;
                    Parent = items[ "inline" ];
                    Name = "\0";
                    Size = dim2(1, 0, 1, -40);
                    BackgroundTransparency = 1;
                    Position = dim2(0, 0, 0, 35);
                    BackgroundColor3 = rgb(255, 255, 255);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    CanvasSize = dim2(0, 0, 0, 0)
                });
                
                items[ "elements" ] = library:create( "Frame" , {
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = items[ "scrolling" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 10, 0, 10);
                    Size = dim2(1, -20, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    Parent = items[ "elements" ];
                    Padding = dim(0, 10);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                library:create( "UIPadding" , {
                    PaddingBottom = dim(0, 15);
                    Parent = items[ "elements" ]
                });
                
                items[ "button" ] = library:create( "TextButton" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(255, 255, 255);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    AutoButtonColor = false;
                    Parent = items[ "outline" ];
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    Size = dim2(1, -2, 0, 35);
                    BorderSizePixel = 0;
                    TextSize = 16;
                    BackgroundColor3 = rgb(19, 19, 21)
                });
                
                library:create( "UIStroke" , {
                    Color = rgb(23, 23, 29);
                    Parent = items[ "button" ];
                    Enabled = false;
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "button" ];
                    CornerRadius = dim(0, 7)
                });
                
                items[ "Icon" ] = library:create( "ImageLabel" , {
                    ImageColor3 = themes.preset.accent;
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = items[ "button" ];
                    AnchorPoint = vec2(0, 0.5);
                    Image = cfg.icon;
                    BackgroundTransparency = 1;
                    Position = dim2(0, 10, 0.5, 0);
                    Name = "\0";
                    Size = dim2(0, 22, 0, 22);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); library:apply_theme(items[ "Icon" ], "accent", "ImageColor3");
                
                items[ "section_title" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(255, 255, 255);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "button" ];
                    Name = "\0";
                    Size = dim2(0, 0, 1, 0);
                    Position = dim2(0, 40, 0, -1);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.X;
                    TextSize = 16;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = items[ "button" ];
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(36, 36, 37)
                });
                
                if cfg.fading_toggle then 
                    items[ "toggle" ] = library:create( "TextButton" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        AutoButtonColor = false;
                        Text = "";
                        AnchorPoint = vec2(1, 0.5);
                        Parent = items[ "button" ];
                        Name = "\0";
                        Position = dim2(1, -9, 0.5, 0);
                        Size = dim2(0, 36, 0, 18);
                        BorderSizePixel = 0;
                        TextSize = 14;
                        BackgroundColor3 = rgb(58, 58, 62)
                    });  library:apply_theme(items[ "toggle" ], "accent", "BackgroundColor3");
                    
                    library:create( "UICorner" , {
                        Parent = items[ "toggle" ];
                        CornerRadius = dim(0, 999)
                    });
                    
                    items[ "toggle_outline" ] = library:create( "Frame" , {
                        Parent = items[ "toggle" ];
                        Size = dim2(1, -2, 1, -2);
                        Name = "\0";
                        BorderMode = Enum.BorderMode.Inset;
                        BorderColor3 = rgb(0, 0, 0);
                        Position = dim2(0, 1, 0, 1);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(50, 50, 50)
                    });  library:apply_theme(items[ "toggle_outline" ], "accent", "BackgroundColor3");
                    
                    library:create( "UICorner" , {
                        Parent = items[ "toggle_outline" ];
                        CornerRadius = dim(0, 999)
                    });
                    
                    library:create( "UIGradient" , {
                        Color = rgbseq{rgbkey(0, rgb(211, 211, 211)), rgbkey(1, rgb(211, 211, 211))};
                        Parent = items[ "toggle_outline" ]
                    });
                    
                    items[ "toggle_circle" ] = library:create( "Frame" , {
                        Parent = items[ "toggle_outline" ];
                        Name = "\0";
                        Position = dim2(0, 2, 0, 2);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 12, 0, 12);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(86, 86, 88)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "toggle_circle" ];
                        CornerRadius = dim(0, 999)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "outline" ];
                        CornerRadius = dim(0, 7)
                    });
                
                    items[ "fade" ] = library:create( "Frame" , {
                        Parent = items[ "outline" ];
                        BackgroundTransparency = 0.800000011920929;
                        Name = "\0";
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(0, 0, 0)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "fade" ];
                        CornerRadius = dim(0, 7)
                    });
                end 
            end;

            if cfg.fading_toggle then
                items[ "button" ].MouseButton1Click:Connect(function()
                    cfg.default = not cfg.default 
                    cfg.toggle_section(cfg.default) 
                end)

                function cfg.toggle_section(bool)
                    library:tween(items[ "toggle" ], {BackgroundColor3 = bool and themes.preset.accent or rgb(58, 58, 62)}, Enum.EasingStyle.Quad)
                    library:tween(items[ "toggle_outline" ], {BackgroundColor3 = bool and themes.preset.accent or rgb(50, 50, 50)}, Enum.EasingStyle.Quad)
                    library:tween(items[ "toggle_circle" ], {BackgroundColor3 = bool and rgb(255, 255, 255) or rgb(86, 86, 88), Position = bool and dim2(1, -14, 0, 2) or dim2(0, 2, 0, 2)}, Enum.EasingStyle.Quad)
                    library:tween(items[ "fade" ], {BackgroundTransparency = bool and 1 or 0.8}, Enum.EasingStyle.Quad)
                end 
            end 

            return setmetatable(cfg, library)
        end  

        function library:toggle(options) 
            local rand = math.random(1, 2) 
            local cfg = {
                enabled = options.enabled or nil,
                name = options.name or "Toggle",
                info = options.info or nil,
                flag = options.flag or library:next_flag(),
                
                type = options.type and string.lower(options.type) or rand == 1 and "toggle" or "checkbox"; -- "toggle", "checkbox"

                default = options.default or false,
                folding = options.folding or false, 
                callback = options.callback or function() end,

                items = {};
                seperator = options.seperator or options.Seperator or false;
            }

            flags[cfg.flag] = cfg.default

            local items = cfg.items; do
                items[ "toggle" ] = library:create( "TextButton" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.items[ "elements" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                items[ "name" ] = library:create( "TextLabel" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(245, 245, 245);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "toggle" ];
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 16;
                    BackgroundColor3 = rgb(255, 255, 255)
                });

                if cfg.info then 
                    items[ "info" ] = library:create( "TextLabel" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(143, 143, 143);
                        BorderColor3 = rgb(0, 0, 0);
                        TextWrapped = true;
                        Text = cfg.info;
                        Parent = items[ "toggle" ];
                        Name = "\0";
                        Position = dim2(0, 5, 0, 17);
                        Size = dim2(1, -10, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 16;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                end 
                
                library:create( "UIPadding" , {
                    Parent = items[ "name" ];
                    PaddingRight = dim(0, 5);
                    PaddingLeft = dim(0, 5)
                });
                
                items[ "right_components" ] = library:create( "Frame" , {
                    Parent = items[ "toggle" ];
                    Name = "\0";
                    Position = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    FillDirection = Enum.FillDirection.Horizontal;
                    HorizontalAlignment = Enum.HorizontalAlignment.Right;
                    VerticalAlignment = Enum.VerticalAlignment.Center;
                    Parent = items[ "right_components" ];
                    Padding = dim(0, 9);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });

                library:create( "UIPadding" , {
                    Parent = items[ "toggle" ];
                    PaddingTop = dim(0, 2);
                    PaddingBottom = dim(0, 2)
                });
                
                -- Toggle
                    if cfg.type == "checkbox" then 
                        -- Fixed-size wrapper: the hover UIScale on the box must
                        -- not feed back into the row's AutomaticSize.
                        items[ "toggle_wrap" ] = library:create( "Frame" , {
                            Parent = items[ "right_components" ];
                            Name = "\0";
                            LayoutOrder = 2;
                            AnchorPoint = vec2(1, 0);
                            Position = dim2(1, 0, 0, 0);
                            Size = dim2(0, 19, 0, 19);
                            BackgroundTransparency = 1;
                            BorderColor3 = rgb(0, 0, 0);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });

                        items[ "toggle_button" ] = library:create( "TextButton" , {
                            FontFace = fonts.small;
                            TextColor3 = rgb(0, 0, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            Text = "";
                            AutoButtonColor = false;
                            Parent = items[ "toggle_wrap" ];
                            Name = "\0";
                            Position = dim2(0, 0, 0, 0);
                            Size = dim2(1, 0, 1, 0);
                            BorderSizePixel = 0;
                            TextSize = 14;
                            BackgroundColor3 = rgb(67, 67, 68)
                        }); library:apply_theme(items[ "toggle_button" ], "accent", "BackgroundColor3");
                        
                        library:create( "UICorner" , {
                            Parent = items[ "toggle_button" ];
                            CornerRadius = dim(0, 5)
                        });
                        
                        items[ "outline" ] = library:create( "Frame" , {
                            Parent = items[ "toggle_button" ];
                            Size = dim2(1, -2, 1, -2);
                            Name = "\0";
                            BorderMode = Enum.BorderMode.Inset;
                            BorderColor3 = rgb(0, 0, 0);
                            Position = dim2(0, 1, 0, 1);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(22, 22, 24)
                        }); library:apply_theme(items[ "outline" ], "accent", "BackgroundColor3");
                        
                        items[ "tick" ] = library:create( "ImageLabel" , {
                            ImageTransparency = 1;
                            BorderColor3 = rgb(0, 0, 0);
                            Image = "rbxassetid://111862698467575";
                            BackgroundTransparency = 1;
                            Position = dim2(0, -1, 0, 0);
                            Parent = items[ "outline" ];
                            Size = dim2(1, 2, 1, 2);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(255, 255, 255);
                            ZIndex = 1;
                        });

                        items[ "tick_scale" ] = library:create( "UIScale" , {
                            Parent = items[ "tick" ];
                            Scale = 0.4
                        });

                        library:create( "UICorner" , {
                            Parent = items[ "outline" ];
                            CornerRadius = dim(0, 5)
                        });
                        
                        library:create( "UIGradient" , {
                            Enabled = false;
                            Parent = items[ "outline" ];
                            Color = rgbseq{rgbkey(0, rgb(211, 211, 211)), rgbkey(1, rgb(211, 211, 211))}
                        });  
                    else 
                        items[ "toggle_button" ] = library:create( "TextButton" , {
                            FontFace = fonts.font;
                            TextColor3 = rgb(0, 0, 0);
                            BorderColor3 = rgb(0, 0, 0);
                            Text = "";
                            LayoutOrder = 2;
                            AnchorPoint = vec2(1, 0.5);
                            Parent = items[ "right_components" ];
                            Name = "\0";
                            Position = dim2(1, -9, 0.5, 0);
                            Size = dim2(0, 36, 0, 20);
                            BorderSizePixel = 0;
                            TextSize = 14;
                            BackgroundColor3 = themes.preset.accent
                        }); library:apply_theme(items[ "toggle_button" ], "accent", "BackgroundColor3");
                        
                        library:create( "UICorner" , {
                            Parent = items[ "toggle_button" ];
                            CornerRadius = dim(0, 999)
                        });
                        
                        items[ "inline" ] = library:create( "Frame" , {
                            Parent = items[ "toggle_button" ];
                            Size = dim2(1, -2, 1, -2);
                            Name = "\0";
                            BorderMode = Enum.BorderMode.Inset;
                            BorderColor3 = rgb(0, 0, 0);
                            Position = dim2(0, 1, 0, 1);
                            BorderSizePixel = 0;
                            BackgroundColor3 = themes.preset.accent
                        }); library:apply_theme(items[ "inline" ], "accent", "BackgroundColor3");
                        
                        library:create( "UICorner" , {
                            Parent = items[ "inline" ];
                            CornerRadius = dim(0, 999)
                        });
                        
                        library:create( "UIGradient" , {
                            Color = rgbseq{rgbkey(0, rgb(211, 211, 211)), rgbkey(1, rgb(211, 211, 211))};
                            Parent = items[ "inline" ]
                        });
                        
                        items[ "circle" ] = library:create( "Frame" , {
                            Parent = items[ "inline" ];
                            Name = "\0";
                            Position = dim2(1, -15, 0, 3);
                            BorderColor3 = rgb(0, 0, 0);
                            Size = dim2(0, 12, 0, 12);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                        
                        library:create( "UICorner" , {
                            Parent = items[ "circle" ];
                            CornerRadius = dim(0, 999)
                        });                        
                    end 
                --                
            end;
            
            local toggle_hover_state = false

            local function toggle_hover(state)
                toggle_hover_state = state

                if cfg.type == "checkbox" then 
                    -- Color-only hover: no size change, so rows below can never move.
                    library:tween(items[ "toggle_button" ], {BackgroundColor3 = cfg.enabled and (state and themes.preset.accent:Lerp(rgb(255, 255, 255), 0.12) or themes.preset.accent) or (state and rgb(80, 80, 83) or rgb(67, 67, 68))}, Enum.EasingStyle.Quad, 0.12)
                    library:tween(items[ "outline" ], {BackgroundColor3 = cfg.enabled and (state and themes.preset.accent:Lerp(rgb(255, 255, 255), 0.1) or themes.preset.accent) or (state and rgb(31, 31, 34) or rgb(22, 22, 24))}, Enum.EasingStyle.Quad, 0.12)
                else
                    library:tween(items[ "circle" ], {Size = dim2(0, state and 13 or 12, 0, state and 13 or 12)}, Enum.EasingStyle.Quad, 0.12)
                end
            end

            function cfg.set(bool)
                cfg.enabled = bool

                if cfg.type == "checkbox" then 
                    library:tween(items[ "tick" ], {Rotation = bool and 0 or 45, ImageTransparency = bool and 0 or 1}, Enum.EasingStyle.Quad, 0.14)
                    library:tween(items[ "tick_scale" ], {Scale = bool and 1 or 0.4}, Enum.EasingStyle.Quint, 0.16)
                    library:tween(items[ "toggle_button" ], {BackgroundColor3 = bool and themes.preset.accent or (toggle_hover_state and rgb(80, 80, 83) or rgb(67, 67, 68))}, Enum.EasingStyle.Quad, 0.14)
                    library:tween(items[ "outline" ], {BackgroundColor3 = bool and themes.preset.accent or rgb(22, 22, 24)}, Enum.EasingStyle.Quad, 0.14)
                else
                    library:tween(items[ "toggle_button" ], {BackgroundColor3 = bool and themes.preset.accent or rgb(58, 58, 62)}, Enum.EasingStyle.Quad, 0.14)
                    library:tween(items[ "inline" ], {BackgroundColor3 = bool and themes.preset.accent or rgb(50, 50, 50)}, Enum.EasingStyle.Quad, 0.14)
                    library:tween(items[ "circle" ], {BackgroundColor3 = bool and rgb(255, 255, 255) or rgb(86, 86, 88), Position = bool and dim2(1, -15, 0, 3) or dim2(0, 3, 0, 3)}, Enum.EasingStyle.Quint, 0.16)
                end

                cfg.callback(bool)

                if cfg.folding then 
                    elements.Visible = bool
                end

                flags[cfg.flag] = bool
            end 
            
            items[ "toggle_button" ].MouseEnter:Connect(function()
                toggle_hover(true)
            end)

            items[ "toggle_button" ].MouseLeave:Connect(function()
                toggle_hover(false)
            end)

            items[ "toggle" ].MouseButton1Down:Connect(function()
                cfg.set(not cfg.enabled)
            end)

            items[ "toggle_button" ].MouseButton1Down:Connect(function()
                cfg.set(not cfg.enabled)
            end)
            
            if cfg.seperator then -- ok bro my lua either sucks or this was a pain in the ass to make (simple if statement aswell 💔)
                library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = self.items[ "elements" ];
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 1, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(36, 36, 37)
                });
            end

            cfg.set(cfg.default)

            config_flags[cfg.flag] = cfg.set

            return setmetatable(cfg, library)
        end 
        
        function library:slider(options) 
            local cfg = {
                name = options.name or nil,
                suffix = options.suffix or "",
                flag = options.flag or library:next_flag(),
                callback = options.callback or function() end, 
                info = options.info or nil; 

                -- value settings
                min = options.min or options.minimum or 0,
                max = options.max or options.maximum or 100,
                intervals = options.interval or options.decimal or 1,
                default = options.default or 10,
                value = options.default or 10, 
                seperator = options.seperator or options.Seperator or true;

                dragging = false,
                items = {}
            } 

            flags[cfg.flag] = cfg.default

            local items = cfg.items; do
                items[ "slider_object" ] = library:create( "TextButton" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.items[ "elements" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                items[ "name" ] = library:create( "TextLabel" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(245, 245, 245);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "slider_object" ];
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 16;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                if cfg.info then 
                    items[ "info" ] = library:create( "TextLabel" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(143, 143, 143);
                        BorderColor3 = rgb(0, 0, 0);
                        TextWrapped = true;
                        Text = cfg.info;
                        Parent = items[ "slider_object" ];
                        Name = "\0";
                        Position = dim2(0, 5, 0, 37);
                        Size = dim2(1, -10, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 16;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                end 

                library:create( "UIPadding" , {
                    Parent = items[ "name" ];
                    PaddingRight = dim(0, 5);
                    PaddingLeft = dim(0, 5)
                });
                
                items[ "right_components" ] = library:create( "Frame" , {
                    Parent = items[ "slider_object" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 4, 0, 23);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 12);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    Parent = items[ "right_components" ];
                    Padding = dim(0, 7);
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    FillDirection = Enum.FillDirection.Horizontal
                });
                
                items[ "slider" ] = library:create( "TextButton" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    AutoButtonColor = false;
                    AnchorPoint = vec2(1, 0);
                    Parent = items[ "right_components" ];
                    Name = "\0";
                    Position = dim2(1, 0, 0, 0);
                    Size = dim2(1, -4, 0, 19);
                    BorderSizePixel = 0;
                    BackgroundTransparency = 1;
                    TextSize = 14;
                    BackgroundColor3 = rgb(33, 33, 35)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "slider" ];
                    CornerRadius = dim(0, 999)
                });

                items[ "track" ] = library:create( "Frame" , {
                    Name = "\0";
                    Parent = items[ "slider" ];
                    AnchorPoint = vec2(0, 0.5);
                    Position = dim2(0, 0, 0.5, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 5);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(33, 33, 35)
                });

                library:create( "UICorner" , {
                    Parent = items[ "track" ];
                    CornerRadius = dim(0, 999)
                });
                
                items[ "fill" ] = library:create( "Frame" , {
                    Name = "\0";
                    Parent = items[ "track" ];
                    AnchorPoint = vec2(0, 0.5);
                    Position = dim2(0, 0, 0.5, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0.5, 0, 0, 3);
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.accent
                });  library:apply_theme(items[ "fill" ], "accent", "BackgroundColor3");
                
                library:create( "UICorner" , {
                    Parent = items[ "fill" ];
                    CornerRadius = dim(0, 999)
                });
                
                items[ "circle" ] = library:create( "Frame" , {
                    AnchorPoint = vec2(0.5, 0.5);
                    Parent = items[ "fill" ];
                    Name = "\0";
                    Position = dim2(1, 0, 0.5, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 14, 0, 14);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(244, 244, 244)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "circle" ];
                    CornerRadius = dim(0, 999)
                });
                
                library:create( "UIPadding" , {
                    Parent = items[ "right_components" ];
                    PaddingTop = dim(0, 4)
                });
                
                items[ "value" ] = library:create( "TextBox" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(79, 79, 80);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "50%";
                    Parent = items[ "slider_object" ];
                    Name = "\0";
                    AnchorPoint = vec2(1, 0);
                    Size = dim2(0, 0, 0, 16);
                    Position = dim2(1, -6, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Right;
                    BorderSizePixel = 0;
                    TextSize = 16;
                    AutomaticSize = Enum.AutomaticSize.X;
                    BackgroundColor3 = rgb(33, 33, 35);
                    TextEditable = false;
                    ClearTextOnFocus = false;
                    TextTruncate = Enum.TextTruncate.AtEnd;
                    CursorPosition = -1
                });
                
                library:create( "UIPadding" , {
                    Parent = items[ "value" ];
                    PaddingRight = dim(0, 5);
                    PaddingLeft = dim(0, 5)
                });

                -- Let the value hug its own text, capped at the old 90px
                -- width, so the editing state never shows a mostly empty bar.
                library:create( "UISizeConstraint" , {
                    Parent = items[ "value" ];
                    MinSize = vec2(32, 16);
                    MaxSize = vec2(90, 16)
                });

                library:create( "UICorner" , {
                    Parent = items[ "value" ];
                    CornerRadius = dim(0, 3)
                });
            end 

            local last_value_click = 0
            local editing_value = false
            local opening_value = false
            local editing_origin

            -- The window's nested CanvasGroups/ScrollingFrame keep a focused
            -- TextBox caret from blinking on its own. Host the field in a
            -- plain top-level ScreenGui while it is being edited.
            local function editor_layer()
                if not library[ "editor" ] or not library[ "editor" ].Parent then
                    library[ "editor" ] = library:create( "ScreenGui" , {
                        Parent = coregui;
                        Name = "\0";
                        Enabled = true;
                        IgnoreGuiInset = true;
                        ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
                        DisplayOrder = 10;
                    });
                end
                return library[ "editor" ]
            end

            local function restore_value_field()
                local origin = editing_origin
                editing_origin = nil
                if not origin then return end

                local box = items[ "value" ]
                box.AnchorPoint = origin.anchor
                box.Position = origin.position
                box.Size = origin.size
                box.AutomaticSize = origin.automatic
                box.Parent = origin.parent
            end

            local function value_hover(hover)
                if editing_value then return end

                library:tween(items[ "value" ], {
                    TextColor3 = hover and rgb(210, 210, 210) or rgb(79, 79, 80)
                }, Enum.EasingStyle.Quad, 0.12)
            end

            items[ "value" ].MouseEnter:Connect(function()
                value_hover(true)
            end)

            items[ "value" ].MouseLeave:Connect(function()
                value_hover(false)
            end)

            items[ "value" ].InputBegan:Connect(function(input)
                if editing_value then return end
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

                local now = os.clock()

                if now - last_value_click <= 0.35 then
                    last_value_click = 0
                    editing_value = true
                    opening_value = true

                    local box = items[ "value" ]
                    local abs_pos = box.AbsolutePosition
                    local abs_size = box.AbsoluteSize

                    editing_origin = {
                        parent = box.Parent,
                        anchor = box.AnchorPoint,
                        position = box.Position,
                        size = box.Size,
                        automatic = box.AutomaticSize,
                    }

                    -- Keep the suffix visible while editing and tint the row
                    -- name so the compact field is clearly tied to its slider.
                    box.PlaceholderText = tostring(cfg.value) .. cfg.suffix
                    box.Text = ""
                    box.TextEditable = true
                    box.TextColor3 = rgb(245, 245, 245)
                    items[ "name" ].TextColor3 = items[ "fill" ].BackgroundColor3
                    library:tween(box, {BackgroundTransparency = 0.25}, Enum.EasingStyle.Quad, 0.1)

                    local layer = editor_layer()
                    box.AnchorPoint = vec2(1, 0)
                    box.Position = UDim2.fromOffset(abs_pos.X + abs_size.X, abs_pos.Y + gui_offset)
                    box.Size = UDim2.fromOffset(abs_size.X, abs_size.Y)

                    -- The first click already focused the field, so changing
                    -- its parent fires FocusLost. Ignore that transient one;
                    -- the deferred click below re-focuses it in the overlay.
                    box.Parent = layer
                    opening_value = false

                    task.defer(function()
                        -- Let the overlay's layout and hit-testing update first.
                        task.wait(0.05)
                        if not editing_value or box.Parent ~= layer then return end
                        local pos, size = box.AbsolutePosition, box.AbsoluteSize
                        local x = pos.X + size.X / 2
                        local y = pos.Y + gui_offset + size.Y / 2
                        virtual_input:SendMouseButtonEvent(x, y, 0, true, game, 0)
                        virtual_input:SendMouseButtonEvent(x, y, 0, false, game, 0)
                    end)
                else
                    last_value_click = now
                end
            end)

            items[ "value" ].FocusLost:Connect(function()
                if not editing_value or opening_value then return end
                if library._unloading then
                    editing_value = false
                    return
                end

                local text = items[ "value" ].Text
                editing_value = false
                items[ "value" ].TextEditable = false
                items[ "value" ].PlaceholderText = ""
                items[ "name" ].TextColor3 = rgb(245, 245, 245)
                restore_value_field()
                library:tween(items[ "value" ], {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, 0.12)

                local typed = tonumber(text) or tonumber(string.match(text, "^%s*([%-+]?%d*%.?%d+)"))

                if typed then
                    cfg.set(typed)
                else
                    cfg.set(cfg.value)
                end

                value_hover(false)
            end)

            function cfg.set(value)
                cfg.value = clamp(library:round(value, cfg.intervals), cfg.min, cfg.max)

                library:tween(items[ "fill" ], {Size = dim2((cfg.value - cfg.min) / (cfg.max - cfg.min), cfg.value == cfg.min and 0 or -4, 0, 3)}, Enum.EasingStyle.Linear, 0.05)

                if not editing_value then
                    items[ "value" ].Text = tostring(cfg.value) .. cfg.suffix
                end

                flags[cfg.flag] = cfg.value
                cfg.callback(flags[cfg.flag])
            end

            local slider_hovered = false

            items[ "slider" ].MouseEnter:Connect(function()
                slider_hovered = true

                if cfg.dragging then return end

                library:tween(items[ "circle" ], {Size = dim2(0, 15, 0, 15)}, Enum.EasingStyle.Quad, 0.1)
                library:tween(items[ "track" ], {BackgroundColor3 = rgb(45, 45, 49)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "slider" ].MouseLeave:Connect(function()
                slider_hovered = false

                if cfg.dragging then return end

                library:tween(items[ "circle" ], {Size = dim2(0, 14, 0, 14)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "track" ], {BackgroundColor3 = rgb(33, 33, 35)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "slider" ].MouseButton1Down:Connect(function()
                cfg.dragging = true 

                local size_x = (uis:GetMouseLocation().X - items[ "slider" ].AbsolutePosition.X) / items[ "slider" ].AbsoluteSize.X
                cfg.set(((cfg.max - cfg.min) * size_x) + cfg.min)

                library:tween(items[ "circle" ], {Size = dim2(0, 16, 0, 16)}, Enum.EasingStyle.Quad, 0.1)
                library:tween(items[ "track" ], {BackgroundColor3 = rgb(52, 52, 56)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "value" ], {TextColor3 = rgb(255, 255, 255)}, Enum.EasingStyle.Quad, 0.12)
            end)

            library:connection(uis.InputChanged, function(input)
                if cfg.dragging and input.UserInputType == Enum.UserInputType.MouseMovement then 
                    local size_x = (input.Position.X - items[ "slider" ].AbsolutePosition.X) / items[ "slider" ].AbsoluteSize.X
                    local value = ((cfg.max - cfg.min) * size_x) + cfg.min
                    cfg.set(value)
                end
            end)

            library:connection(uis.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    cfg.dragging = false
                    library:tween(items[ "circle" ], {Size = dim2(0, slider_hovered and 15 or 14, 0, slider_hovered and 15 or 14)}, Enum.EasingStyle.Quad, 0.14)
                    library:tween(items[ "track" ], {BackgroundColor3 = slider_hovered and rgb(45, 45, 49) or rgb(33, 33, 35)}, Enum.EasingStyle.Quad, 0.14)
                    library:tween(items[ "value" ], {TextColor3 = rgb(79, 79, 80)}, Enum.EasingStyle.Quad, 0.12) 
                end 
            end)

            if cfg.seperator then 
                library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = self.items[ "elements" ];
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 1, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(36, 36, 37)
                });
            end 

            cfg.set(cfg.default)
            config_flags[cfg.flag] = cfg.set

            return setmetatable(cfg, library)
        end 

        function library:dropdown(options) 
            local cfg = {
                name = options.name or nil;
                info = options.info or nil;
                flag = options.flag or library:next_flag();
                options = options.items or {""};
                callback = options.callback or function() end;
                multi = options.multi or false;
                scrolling = options.scrolling or false;

                width = options.width or 130;

                -- Ignore these 
                open = false;
                option_instances = {};
                multi_items = {};
                ignore = options.ignore or false;
                items = {};
                y_size;
                seperator = options.seperator or options.Seperator or true;
            }   

            cfg.default = options.default or (cfg.multi and {cfg.items[1]}) or cfg.items[1] or "None"
            flags[cfg.flag] = cfg.default

            local items = cfg.items; do 
                -- Element
                    items[ "dropdown_object" ] = library:create( "TextButton" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        Parent = self.items[ "elements" ];
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Size = dim2(1, 0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.Y;
                        TextSize = 14;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    library:create( "UIPadding" , {
                        Parent = items[ "dropdown_object" ];
                        PaddingTop = dim(0, 2);
                        PaddingBottom = dim(0, 2)
                    });
                    
                    items[ "name" ] = library:create( "TextLabel" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(245, 245, 245);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "Dropdown";
                        Parent = items[ "dropdown_object" ];
                        Name = "\0";
                        Size = dim2(1, 0, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 16;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    if cfg.info then 
                        items[ "info" ] = library:create( "TextLabel" , {
                            FontFace = fonts.small;
                            TextColor3 = rgb(143, 143, 143);
                            BorderColor3 = rgb(0, 0, 0);
                            TextWrapped = true;
                            Text = cfg.info;
                            Parent = items[ "dropdown_object" ];
                            Name = "\0";
                            Position = dim2(0, 5, 0, 17);
                            Size = dim2(1, -10, 0, 0);
                            BackgroundTransparency = 1;
                            TextXAlignment = Enum.TextXAlignment.Left;
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.XY;
                            TextSize = 16;
                            BackgroundColor3 = rgb(255, 255, 255)
                        });
                    end 

                    library:create( "UIPadding" , {
                        Parent = items[ "name" ];
                        PaddingRight = dim(0, 5);
                        PaddingLeft = dim(0, 5)
                    });
                    
                    items[ "right_components" ] = library:create( "Frame" , {
                        Parent = items[ "dropdown_object" ];
                        Name = "\0";
                        Position = dim2(1, 0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 0, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIListLayout" , {
                        FillDirection = Enum.FillDirection.Horizontal;
                        HorizontalAlignment = Enum.HorizontalAlignment.Right;
                        VerticalAlignment = Enum.VerticalAlignment.Center;
                        Parent = items[ "right_components" ];
                        Padding = dim(0, 7);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                    
                    items[ "dropdown" ] = library:create( "TextButton" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        AutoButtonColor = false;
                        AnchorPoint = vec2(1, 0);
                        Parent = items[ "right_components" ];
                        Name = "\0";
                        Position = dim2(1, 0, 0, 0);
                        Size = dim2(0, cfg.width, 0, 19);
                        BorderSizePixel = 0;
                        TextSize = 14;
                        BackgroundColor3 = rgb(33, 33, 35)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "dropdown" ];
                        CornerRadius = dim(0, 5)
                    });
                    
                    items[ "sub_text" ] = library:create( "TextLabel" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(95, 95, 96);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "awdawdawdawdawdawdawdaw";
                        Parent = items[ "dropdown" ];
                        Name = "\0";
                        AnchorPoint = vec2(0, 0.5);
                        Position = dim2(0, 0, 0.5, 0);
                        Size = dim2(1, -12, 0, 0);
                        BorderSizePixel = 0;
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        TextTruncate = Enum.TextTruncate.AtEnd;
                        AutomaticSize = Enum.AutomaticSize.Y;
                        TextSize = 14;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIPadding" , {
                        Parent = items[ "sub_text" ];
                        PaddingRight = dim(0, 5);
                        PaddingLeft = dim(0, 5)
                    });
                    
                    items[ "indicator" ] = library:create( "ImageLabel" , {
                        ImageColor3 = rgb(95, 95, 96);
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = items[ "dropdown" ];
                        AnchorPoint = vec2(1, 0.5);
                        Image = "rbxassetid://101025591575185";
                        BackgroundTransparency = 1;
                        Position = dim2(1, -6, 0.5, 0);
                        Name = "\0";
                        Size = dim2(0, 14, 0, 14);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                -- 

                -- Element Holder
                    items[ "dropdown_holder" ] = library:create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = library[ "items" ];
                        Name = "\0";
                        Visible = true;
                        BackgroundTransparency = 1;
                        Size = dim2(0, 0, 0, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(0, 0, 0);
                        ZIndex = 10;
                    });
                    
                    items[ "outline" ] = library:create( "Frame" , {
                        Parent = items[ "dropdown_holder" ];
                        Size = dim2(1, 0, 1, 0);
                        ClipsDescendants = true;
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(33, 33, 35);
                        ZIndex = 10;
                    });
                    
                    library:create( "UIPadding" , {
                        PaddingBottom = dim(0, 6);
                        PaddingTop = dim(0, 3);
                        PaddingLeft = dim(0, 3);
                        Parent = items[ "outline" ]
                    });
                    
                    library:create( "UIListLayout" , {
                        Parent = items[ "outline" ];
                        Padding = dim(0, 5);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "outline" ];
                        CornerRadius = dim(0, 4)
                    });
                -- 
            end 

            cfg.popup = items[ "dropdown_holder" ]
            cfg.trigger = items[ "dropdown" ]

            function cfg.render_option(text)
                local button = library:create( "TextButton" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(79, 79, 80);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = text;
                    Parent = items[ "outline" ];
                    Name = "\0";
                    Size = dim2(1, -12, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    TextSize = 14;
                    BackgroundTransparency = 1;
                    BackgroundColor3 = rgb(42, 42, 45);
                    ZIndex = 10;
                }); library:apply_theme(button, "accent", "TextColor3");
                
                library:create( "UIPadding" , {
                    Parent = button;
                    PaddingTop = dim(0, 3);
                    PaddingBottom = dim(0, 3);
                    PaddingRight = dim(0, 6);
                    PaddingLeft = dim(0, 6)
                });

                library:create( "UICorner" , {
                    Parent = button;
                    CornerRadius = dim(0, 4)
                });

                button.MouseEnter:Connect(function()
                    library:tween(button, {BackgroundTransparency = 0}, Enum.EasingStyle.Quad, 0.1)
                end)

                button.MouseLeave:Connect(function()
                    library:tween(button, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, 0.1)
                end)
                
                return button
            end
            
            function cfg.set_visible(bool)
                local a = bool and cfg.y_size or 0
                library:tween(items[ "dropdown_holder" ], {Size = dim_offset(items[ "dropdown" ].AbsoluteSize.X, a)}, Enum.EasingStyle.Quint, 0.16, Enum.EasingDirection.Out)
                library:tween(items[ "indicator" ], {Rotation = bool and 180 or 0, ImageColor3 = bool and rgb(165, 165, 169) or rgb(95, 95, 96)}, Enum.EasingStyle.Quad, 0.16)
                library:tween(items[ "dropdown" ], {BackgroundColor3 = bool and rgb(44, 44, 48) or rgb(33, 33, 35)}, Enum.EasingStyle.Quad, 0.16)

                local dropdown_pos = items[ "dropdown" ].AbsolutePosition
                local dropdown_size = items[ "dropdown" ].AbsoluteSize
                items[ "dropdown_holder" ].Position = dim2(0, dropdown_pos.X, 0, dropdown_pos.Y + gui_offset + dropdown_size.Y + 6)
                if not (self.sanity and library.current_open == self) then 
                    library:close_element(cfg)
                end
            end

            items[ "dropdown" ].MouseEnter:Connect(function()
                library:tween(items[ "dropdown" ], {BackgroundColor3 = rgb(44, 44, 48)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "indicator" ], {ImageColor3 = rgb(165, 165, 169)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "dropdown" ].MouseLeave:Connect(function()
                if cfg.open then return end

                library:tween(items[ "dropdown" ], {BackgroundColor3 = rgb(33, 33, 35)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "indicator" ], {ImageColor3 = rgb(95, 95, 96)}, Enum.EasingStyle.Quad, 0.12)
            end)
            
            function cfg.set(value)
                local selected = {}
                local isTable = type(value) == "table"

                for _, option in cfg.option_instances do 
                    if option.Text == value or (isTable and find(value, option.Text)) then 
                        insert(selected, option.Text)
                        cfg.multi_items = selected
                        library:tween(option, {TextColor3 = themes.preset.accent}, Enum.EasingStyle.Quad, 0.12)
                    else
                        library:tween(option, {TextColor3 = rgb(79, 79, 80)}, Enum.EasingStyle.Quad, 0.12)
                    end
                end

                items[ "sub_text" ].Text = isTable and concat(selected, ", ") or selected[1] or ""
                flags[cfg.flag] = isTable and selected or selected[1]
                
                cfg.callback(flags[cfg.flag]) 
            end
            
            function cfg.refresh_options(list) 
                cfg.y_size = 0

                for _, option in cfg.option_instances do 
                    option:Destroy() 
                end
                
                cfg.option_instances = {} 

                for _, option in list do 
                    local button = cfg.render_option(option)
                    cfg.y_size += button.AbsoluteSize.Y + 6 -- super annoying manual sizing but oh well
                    insert(cfg.option_instances, button)
                    
                    button.MouseButton1Down:Connect(function()
                        if cfg.multi then 
                            local selected_index = find(cfg.multi_items, button.Text)
                            
                            if selected_index then 
                                remove(cfg.multi_items, selected_index)
                            else
                                insert(cfg.multi_items, button.Text)
                            end
                            
                            cfg.set(cfg.multi_items) 				
                        else 
                            cfg.set_visible(false)
                            cfg.open = false 
                            
                            cfg.set(button.Text)
                        end
                    end)
                end
            end

            items[ "dropdown" ].MouseButton1Down:Connect(function()
                cfg.open = not cfg.open 
                
                cfg.set_visible(cfg.open)
            end)

            if cfg.seperator then 
                library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = self.items[ "elements" ];
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 1, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(36, 36, 37)
                });
            end 

            flags[cfg.flag] = {} 
            config_flags[cfg.flag] = cfg.set
            
            cfg.refresh_options(cfg.options)
            cfg.set(cfg.default)
                
            return setmetatable(cfg, library)
        end

        function library:label(options)
            local cfg = {
                enabled = options.enabled or nil,
                name = options.name or "Toggle",
                seperator = options.seperator or options.Seperator or false;
                info = options.info or nil; 

                items = {};
            }

            local items = cfg.items; do 
                items[ "label" ] = library:create( "TextButton" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.items[ "elements" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                items[ "name" ] = library:create( "TextLabel" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(245, 245, 245);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "label" ];
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 16;
                    BackgroundColor3 = rgb(255, 255, 255)
                });

                if cfg.info then 
                    items[ "info" ] = library:create( "TextLabel" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(143, 143, 143);
                        BorderColor3 = rgb(0, 0, 0);
                        TextWrapped = true;
                        Text = cfg.info;
                        Parent = items[ "label" ];
                        Name = "\0";
                        Position = dim2(0, 5, 0, 17);
                        Size = dim2(1, -10, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 16;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                end 
                
                library:create( "UIPadding" , {
                    Parent = items[ "name" ];
                    PaddingRight = dim(0, 5);
                    PaddingLeft = dim(0, 5)
                });
                
                items[ "right_components" ] = library:create( "Frame" , {
                    Parent = items[ "label" ];
                    Name = "\0";
                    Position = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 1, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    FillDirection = Enum.FillDirection.Horizontal;
                    HorizontalAlignment = Enum.HorizontalAlignment.Right;
                    VerticalAlignment = Enum.VerticalAlignment.Center;
                    Parent = items[ "right_components" ];
                    Padding = dim(0, 9);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });

                library:create( "UIPadding" , {
                    Parent = items[ "label" ];
                    PaddingTop = dim(0, 2);
                    PaddingBottom = dim(0, 2)
                });                
            end 

            if cfg.seperator then 
                library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = self.items[ "elements" ];
                    Position = dim2(0, 0, 1, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 1, 0, 1);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(36, 36, 37)
                });
            end 

            return setmetatable(cfg, library)
        end 
        
        function library:colorpicker(options) 
            local cfg = {
                name = options.name or "Color", 
                flag = options.flag or library:next_flag(),

                color = options.color or color(1, 1, 1), -- Default to white color if not provided
                alpha = options.alpha and 1 - options.alpha or 0,
                
                open = false, 
                callback = options.callback or function() end,
                items = {};

                rainbow = options.rainbow == true,
                rainbow_speed = clamp(tonumber(options.rainbow_speed or options.rainbowSpeed) or 0.15, 0.01, 1),
                rainbow_frequency = clamp(library:round(tonumber(options.rainbow_frequency or options.rainbowFrequency) or 60, 1), 1, 120),
                set_rainbow = nil,
                set_rainbow_speed = nil,
                set_rainbow_frequency = nil,

                seperator = options.seperator or options.Seperator or false;
            }

            local dragging_sat = false 
            local dragging_hue = false 
            local dragging_alpha = false 
            local dragging_freq = false
            local dragging_speed = false
            local rainbow_hovered = false
            local rainbow_popup_open = false
            local rainbow_slider_hovered = { frequency = false, speed = false }
            local rainbow_accum = 0

            local RAINBOW_FREQ_MIN, RAINBOW_FREQ_MAX = 1, 120
            local RAINBOW_SPEED_MIN, RAINBOW_SPEED_MAX = 0.01, 1

            local h, s, v = cfg.color:ToHSV() 
            local a = cfg.alpha 
            local popup_scale = 1.4

            local color_formats = {"HEX", "RGB", "RGBA", "HSV"}
            local color_format_index = 1

            flags[cfg.flag] = {Color = cfg.color, Transparency = cfg.alpha}

            local label; 
            if not self.items.right_components then 
                label = self:label({name = cfg.name, seperator = cfg.seperator})
            end

            local items = cfg.items; do 
                -- Component
                    items[ "colorpicker" ] = library:create( "TextButton" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        AutoButtonColor = false;
                        AnchorPoint = vec2(1, 0);
                        Parent = label and label.items.right_components or self.items[ "right_components" ];
                        Name = "\0";
                        Position = dim2(1, 0, 0, 0);
                        Size = dim2(0, 19, 0, 19);
                        BorderSizePixel = 0;
                        BackgroundTransparency = 1;
                        TextSize = 14;
                        BackgroundColor3 = rgb(54, 31, 184)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "colorpicker" ];
                        CornerRadius = dim(0, 5)
                    });

                    items[ "colorpicker_checker" ] = library:create( "ImageLabel" , {
                        Parent = items[ "colorpicker" ];
                        Name = "\0";
                        Size = dim2(1, 0, 1, 0);
                        BackgroundTransparency = 1;
                        Image = "rbxassetid://18274452449";
                        ImageColor3 = rgb(132, 132, 140);
                        ScaleType = Enum.ScaleType.Tile;
                        TileSize = dim2(0, 5, 0, 5);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });

                    library:create( "UICorner" , {
                        Parent = items[ "colorpicker_checker" ];
                        CornerRadius = dim(0, 5)
                    });
                    
                    items[ "colorpicker_inline" ] = library:create( "Frame" , {
                        Parent = items[ "colorpicker" ];
                        Size = dim2(1, 0, 1, 0);
                        Name = "\0";
                        BorderMode = Enum.BorderMode.Inset;
                        BorderColor3 = rgb(0, 0, 0);
                        Position = dim2(0, 0, 0, 0);
                        BorderSizePixel = 0;
                        BackgroundTransparency = a;
                        BackgroundColor3 = rgb(54, 31, 184)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "colorpicker_inline" ];
                        CornerRadius = dim(0, 5)
                    });         
                --
                
                -- Colorpicker
                    items[ "colorpicker_holder" ] = library:create( "Frame" , {
                        Parent = library[ "other" ];
                        Name = "\0";
                        Position = dim2(0.20000000298023224, 20, 0.296999990940094, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 166, 0, 197);
                        BorderSizePixel = 0;
                        Visible = true;
                        BackgroundColor3 = rgb(25, 25, 29)
                    });

                    library:create( "UIScale" , {
                        Parent = items[ "colorpicker_holder" ];
                        Scale = popup_scale
                    });

                    -- Full-popup overlay used for the old dark intro fade. It sat
                    -- above every control, so it swallowed all popup input.
                    items[ "colorpicker_fade" ] = library:create( "Frame" , {
                        Parent = items[ "colorpicker_holder" ];
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        Visible = false;
                        Active = false;
                        ZIndex = 100;
                        BackgroundColor3 = rgb(25, 25, 29)
                    });
                    
                    items[ "colorpicker_components" ] = library:create( "Frame" , {
                        Parent = items[ "colorpicker_holder" ];
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(22, 22, 24)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "colorpicker_components" ];
                        CornerRadius = dim(0, 6)
                    });
                    
                    items[ "saturation_holder" ] = library:create( "Frame" , {
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        Position = dim2(0, 7, 0, 7);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -14, 0, 115);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 39, 39)
                    });
                    
                    items[ "sat" ] = library:create( "TextButton" , {
                        Parent = items[ "saturation_holder" ];
                        Name = "\0";
                        Size = dim2(1, 0, 1, 0);
                        Text = "";
                        AutoButtonColor = false;
                        BorderColor3 = rgb(0, 0, 0);
                        ZIndex = 2;
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "sat" ];
                        CornerRadius = dim(0, 4)
                    });
                    
                    library:create( "UIGradient" , {
                        Rotation = 270;
                        Transparency = numseq{numkey(0, 0), numkey(1, 1)};
                        Parent = items[ "sat" ];
                        Color = rgbseq{rgbkey(0, rgb(0, 0, 0)), rgbkey(1, rgb(0, 0, 0))}
                    });
                    
                    items[ "val" ] = library:create( "Frame" , {
                        Name = "\0";
                        Parent = items[ "saturation_holder" ];
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIGradient" , {
                        Parent = items[ "val" ];
                        Transparency = numseq{numkey(0, 0), numkey(1, 1)}
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "val" ];
                        CornerRadius = dim(0, 4)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "saturation_holder" ];
                        CornerRadius = dim(0, 4)
                    });
                    
                    -- Frames don't sink input, so clicking the handle still
                    -- reaches the saturation button underneath it.
                    items[ "satvalpicker" ] = library:create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 1);
                        Parent = items[ "saturation_holder" ];
                        Name = "\0";
                        Position = dim2(0, 0, 4, 0);
                        Size = dim2(0, 8, 0, 8);
                        ZIndex = 5;
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 0, 0)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "satvalpicker" ];
                        CornerRadius = dim(0, 9999)
                    });
                    
                    library:create( "UIStroke" , {
                        Color = rgb(255, 255, 255);
                        Parent = items[ "satvalpicker" ];
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
                    });
                    
                    items[ "hue_gradient" ] = library:create( "TextButton" , {
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        Position = dim2(0, 10, 0, 131);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 122, 0, 8);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255);
                        AutoButtonColor = false;
                        Text = "";
                    });
                    
                    library:create( "UIGradient" , {
                        Color = rgbseq{rgbkey(0, rgb(255, 0, 0)), rgbkey(0.17, rgb(255, 255, 0)), rgbkey(0.33, rgb(0, 255, 0)), rgbkey(0.5, rgb(0, 255, 255)), rgbkey(0.67, rgb(0, 0, 255)), rgbkey(0.83, rgb(255, 0, 255)), rgbkey(1, rgb(255, 0, 0))};
                        Parent = items[ "hue_gradient" ]
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "hue_gradient" ];
                        CornerRadius = dim(0, 6)
                    });
                    
                    items[ "hue_picker" ] = library:create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 0.5);
                        Parent = items[ "hue_gradient" ];
                        Name = "\0";
                        Position = dim2(0, 0, 0.5, 0);
                        Size = dim2(0, 8, 0, 8);
                        ZIndex = 5;
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 0, 0)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "hue_picker" ];
                        CornerRadius = dim(0, 9999)
                    });
                    
                    library:create( "UIStroke" , {
                        Color = rgb(255, 255, 255);
                        Parent = items[ "hue_picker" ];
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
                    });
                    
                    items[ "alpha_gradient" ] = library:create( "TextButton" , {
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        Position = dim2(0, 10, 0, 149);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(1, -20, 0, 8);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(25, 25, 29);
                        AutoButtonColor = false;
                        Text = "";
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "alpha_gradient" ];
                        CornerRadius = dim(0, 6)
                    });
                    
                    items[ "alpha_picker" ] = library:create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 0.5);
                        Parent = items[ "alpha_gradient" ];
                        Name = "\0";
                        Position = dim2(1, 0, 0.5, 0);
                        Size = dim2(0, 8, 0, 8);
                        ZIndex = 5;
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 0, 0)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "alpha_picker" ];
                        CornerRadius = dim(0, 9999)
                    });
                    
                    library:create( "UIStroke" , {
                        Color = rgb(255, 255, 255);
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
                        Parent = items[ "alpha_picker" ]
                    });
                    
                    library:create( "UIGradient" , {
                        Color = rgbseq{rgbkey(0, rgb(0, 0, 0)), rgbkey(1, rgb(255, 255, 255))};
                        Parent = items[ "alpha_gradient" ]
                    });
                    
                    items[ "alpha_indicator" ] = library:create( "ImageLabel" , {
                        ScaleType = Enum.ScaleType.Tile;
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = items[ "alpha_gradient" ];
                        Image = "rbxassetid://18274452449";
                        ImageColor3 = rgb(132, 132, 140);
                        BackgroundTransparency = 1;
                        Name = "\0";
                        Size = dim2(1, 0, 1, 0);
                        TileSize = dim2(0, 6, 0, 6);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(0, 0, 0)
                    });
                    
                    library:create( "UIGradient" , {
                        Color = rgbseq{rgbkey(0, rgb(112, 112, 112)), rgbkey(1, rgb(255, 0, 0))};
                        Transparency = numseq{numkey(0, 0.8062499761581421), numkey(1, 0)};
                        Parent = items[ "alpha_indicator" ]
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "alpha_indicator" ];
                        CornerRadius = dim(0, 6)
                    });
                    
                    -- Compact rainbow toggle sits just outside the hue bar's
                    -- right edge so it never covers the gradient or picker.
                    items[ "rainbow" ] = library:create( "TextButton" , {
                        Text = "";
                        AutoButtonColor = false;
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        BorderSizePixel = 0;
                        Position = dim2(0, 136, 0, 126);
                        Size = dim2(0, 18, 0, 18);
                        BackgroundColor3 = rgb(33, 33, 35);
                        ZIndex = 40
                    });

                    library:create( "UICorner" , {
                        Parent = items[ "rainbow" ];
                        CornerRadius = dim(0, 4)
                    });

                    items[ "rainbow_icon" ] = library:create( "ImageLabel" , {
                        Parent = items[ "rainbow" ];
                        Name = "\0";
                        AnchorPoint = vec2(0.5, 0.5);
                        Position = dim2(0.5, 0, 0.5, 0);
                        Size = dim2(0, 14, 0, 14);
                        BackgroundTransparency = 1;
                        BorderSizePixel = 0;
                        Image = "rbxassetid://103765621191575";
                        ImageColor3 = rgb(245, 245, 245);
                        ScaleType = Enum.ScaleType.Fit
                    });

                    -- Right-click settings popup, nested inside the picker
                    -- popup. It is wide enough to cover the lower picker rows
                    -- completely while open; the icon button draws above its
                    -- top-right corner. It reuses the picker card's 1px
                    -- frame and inset surface so it reads as part of the UI.
                    items[ "rainbow_popup" ] = library:create( "TextButton" , {
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        Position = dim2(0, 8, 0, 125);
                        Size = dim2(0, 148, 0, 66);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(25, 25, 29);
                        Text = "";
                        AutoButtonColor = false;
                        Active = true;
                        Visible = false;
                        ZIndex = 30
                    });

                    library:create( "UICorner" , {
                        Parent = items[ "rainbow_popup" ];
                        CornerRadius = dim(0, 6)
                    });

                    items[ "rainbow_popup_inline" ] = library:create( "Frame" , {
                        Parent = items[ "rainbow_popup" ];
                        Name = "\0";
                        Position = dim2(0, 1, 0, 1);
                        Size = dim2(1, -2, 1, -2);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(22, 22, 24);
                        ZIndex = 30
                    });

                    library:create( "UICorner" , {
                        Parent = items[ "rainbow_popup_inline" ];
                        CornerRadius = dim(0, 5)
                    });

                    local function create_rainbow_popup_slider(key, label_text, y, value_text, width, value_right)
                        local button = library:create( "TextButton" , {
                            Parent = items[ "rainbow_popup" ];
                            Name = "\0";
                            Position = dim2(0, 8, 0, y);
                            Size = dim2(0, width, 0, 12);
                            BackgroundTransparency = 1;
                            BorderSizePixel = 0;
                            Text = "";
                            AutoButtonColor = false;
                            ZIndex = 31
                        });
                        items[ "rainbow_" .. key .. "_slider" ] = button

                        items[ "rainbow_" .. key .. "_label" ] = library:create( "TextLabel" , {
                            FontFace = fonts.small;
                            Parent = items[ "rainbow_popup" ];
                            Name = "\0";
                            Position = dim2(0, 8, 0, y - 14);
                            Size = dim2(0, width, 0, 12);
                            BackgroundTransparency = 1;
                            BorderSizePixel = 0;
                            Text = label_text;
                            TextSize = 10;
                            TextColor3 = rgb(245, 245, 245);
                            TextXAlignment = Enum.TextXAlignment.Left;
                            ZIndex = 31
                        });

                        items[ "rainbow_" .. key .. "_value" ] = library:create( "TextLabel" , {
                            FontFace = fonts.small;
                            Parent = items[ "rainbow_popup" ];
                            Name = "\0";
                            AnchorPoint = vec2(1, 0);
                            Position = dim2(1, -value_right, 0, y - 14);
                            Size = dim2(0, 70, 0, 12);
                            BackgroundTransparency = 1;
                            BorderSizePixel = 0;
                            Text = value_text;
                            TextSize = 10;
                            TextColor3 = rgb(143, 143, 143);
                            TextXAlignment = Enum.TextXAlignment.Right;
                            ZIndex = 31
                        });

                        items[ "rainbow_" .. key .. "_track" ] = library:create( "Frame" , {
                            Parent = button;
                            Name = "\0";
                            AnchorPoint = vec2(0, 0.5);
                            Position = dim2(0, 0, 0.5, 0);
                            Size = dim2(1, 0, 0, 4);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(33, 33, 35)
                        });

                        library:create( "UICorner" , {
                            Parent = items[ "rainbow_" .. key .. "_track" ];
                            CornerRadius = dim(0, 999)
                        });

                        items[ "rainbow_" .. key .. "_fill" ] = library:create( "Frame" , {
                            Parent = items[ "rainbow_" .. key .. "_track" ];
                            Name = "\0";
                            AnchorPoint = vec2(0, 0.5);
                            Position = dim2(0, 0, 0.5, 0);
                            Size = dim2(0, 0, 0, 3);
                            BorderSizePixel = 0;
                            BackgroundColor3 = themes.preset.accent
                        }); library:apply_theme(items[ "rainbow_" .. key .. "_fill" ], "accent", "BackgroundColor3");

                        library:create( "UICorner" , {
                            Parent = items[ "rainbow_" .. key .. "_fill" ];
                            CornerRadius = dim(0, 999)
                        });

                        items[ "rainbow_" .. key .. "_knob" ] = library:create( "Frame" , {
                            Parent = items[ "rainbow_" .. key .. "_fill" ];
                            Name = "\0";
                            AnchorPoint = vec2(0.5, 0.5);
                            Position = dim2(1, 0, 0.5, 0);
                            Size = dim2(0, 10, 0, 10);
                            BorderSizePixel = 0;
                            BackgroundColor3 = rgb(244, 244, 244)
                        });

                        library:create( "UICorner" , {
                            Parent = items[ "rainbow_" .. key .. "_knob" ];
                            CornerRadius = dim(0, 999)
                        });

                        return button
                    end

                    -- Row 1 ends before the icon button in the top-right corner;
                    -- row 2 sits below the button and uses the full inner width.
                    create_rainbow_popup_slider("frequency", "Frequency", 22, "60 Hz", 112, 28)
                    create_rainbow_popup_slider("speed", "Speed", 52, "0.15", 132, 8)
                    
                    library:create( "UIGradient" , {
                        Rotation = 90;
                        Parent = items[ "colorpicker_components" ];
                        Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(66, 66, 66))}
                    });

                    items[ "format" ] = library:create( "TextButton" , {
                        FontFace = fonts.small;
                        Text = color_formats[ color_format_index ];
                        TextSize = 10;
                        TextColor3 = rgb(143, 143, 143);
                        AutoButtonColor = false;
                        BorderColor3 = rgb(0, 0, 0);
                        AnchorPoint = vec2(0, 1);
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        BorderSizePixel = 0;
                        Position = dim2(0, 8, 1, -10);
                        Size = dim2(0, 38, 0, 16);
                        BackgroundColor3 = rgb(33, 33, 35)
                    });

                    library:create( "UICorner" , {
                        Parent = items[ "format" ];
                        CornerRadius = dim(0, 3)
                    });

                    items[ "input" ] = library:create( "TextBox" , {
                        FontFace = fonts.font;
                        AnchorPoint = vec2(1, 1);
                        Text = "";
                        Parent = items[ "colorpicker_components" ];
                        Name = "\0";
                        TextTruncate = Enum.TextTruncate.AtEnd;
                        BorderSizePixel = 0;
                        PlaceholderColor3 = rgb(143, 143, 143);
                        CursorPosition = -1;
                        ClearTextOnFocus = false;
                        TextSize = 12;
                        BackgroundColor3 = rgb(255, 255, 255);
                        TextColor3 = rgb(79, 79, 79);
                        BorderColor3 = rgb(0, 0, 0);
                        Position = dim2(1, -8, 1, -10);
                        Size = dim2(1, -54, 0, 16);
                        BackgroundColor3 = rgb(33, 33, 35)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "input" ];
                        CornerRadius = dim(0, 3)
                    });

                    library:create( "UIPadding" , {
                        Parent = items[ "input" ];
                        PaddingLeft = dim(0, 5);
                        PaddingRight = dim(0, 4)
                    });
                    
                    items[ "UICorenr" ] = library:create( "UICorner" , { -- fire misstypo (im not fixing this RAWR)
                        Parent = items[ "colorpicker_holder" ];
                        Name = "\0";
                        CornerRadius = dim(0, 4)
                    });
                --                  
            end;

            cfg.popup = items[ "colorpicker_holder" ]
            cfg.trigger = items[ "colorpicker" ]

            local function set_rainbow_popup(bool)
                bool = bool == true

                if rainbow_popup_open == bool then
                    return
                end

                rainbow_popup_open = bool
                items[ "rainbow_popup" ].Visible = bool
            end

            function cfg.set_visible(bool)
                set_rainbow_popup(false)
                items[ "colorpicker_holder" ].Parent = bool and library[ "items" ] or library[ "other" ]

                if bool then
                    local target = dim_offset(items[ "colorpicker" ].AbsolutePosition.X, items[ "colorpicker" ].AbsolutePosition.Y + items[ "colorpicker" ].AbsoluteSize.Y + gui_offset + 6)

                    items[ "colorpicker_holder" ].Position = target + dim_offset(0, 8)

                    library:tween(items[ "colorpicker_holder" ], {Position = target}, Enum.EasingStyle.Quint, 0.2, Enum.EasingDirection.Out)
                end
                
                if not (self.sanity and library.current_open == self and self.open) then 
                    library:close_element(cfg)
                end
            end

            local function format_color(Color)
                local fmt = color_formats[ color_format_index ]
                local r = floor(Color.R * 255 + 0.5)
                local g = floor(Color.G * 255 + 0.5)
                local b = floor(Color.B * 255 + 0.5)

                if fmt == "HEX" then
                    return string.format("#%02X%02X%02X%02X", r, g, b, floor((1 - a) * 255 + 0.5))
                elseif fmt == "RGB" then
                    return string.format("%d, %d, %d", r, g, b)
                elseif fmt == "RGBA" then
                    return string.format("%d, %d, %d, %s", r, g, b, tostring(library:round(1 - a, 0.01)))
                else
                    local hh, ss, vv = Color:ToHSV()
                    return string.format("%d, %d, %d", floor(hh * 360 + 0.5), floor(ss * 100 + 0.5), floor(vv * 100 + 0.5))
                end
            end

            local function parse_color(text)
                local fmt = color_formats[ color_format_index ]

                if fmt == "HEX" then
                    local digits = text:gsub("[^%x]", "")

                    if #digits == 6 or #digits == 8 then
                        local r = tonumber(digits:sub(1, 2), 16) / 255
                        local g = tonumber(digits:sub(3, 4), 16) / 255
                        local b = tonumber(digits:sub(5, 6), 16) / 255
                        local alpha = #digits == 8 and tonumber(digits:sub(7, 8), 16) / 255 or 1

                        return color(r, g, b), 1 - alpha
                    end
                elseif fmt == "RGB" then
                    local r, g, b = text:match("(%d+)%D+(%d+)%D+(%d+)")

                    if r and g and b then
                        return color(
                            clamp(tonumber(r), 0, 255) / 255,
                            clamp(tonumber(g), 0, 255) / 255,
                            clamp(tonumber(b), 0, 255) / 255
                        ), nil
                    end
                elseif fmt == "RGBA" then
                    local r, g, b, alpha = text:match("([%d%.]+)%D+([%d%.]+)%D+([%d%.]+)%D+([%d%.]+)")

                    if r and g and b and alpha then
                        return color(
                            clamp(tonumber(r), 0, 255) / 255,
                            clamp(tonumber(g), 0, 255) / 255,
                            clamp(tonumber(b), 0, 255) / 255
                        ), 1 - clamp(tonumber(alpha), 0, 1)
                    end
                elseif fmt == "HSV" then
                    local hh, ss, vv = text:match("([%d%.]+)%D+([%d%.]+)%D+([%d%.]+)")

                    if hh and ss and vv then
                        return hsv(
                            (tonumber(hh) % 360) / 360,
                            clamp(tonumber(ss), 0, 100) / 100,
                            clamp(tonumber(vv), 0, 100) / 100
                        ), nil
                    end
                end
            end

            function cfg.set(color, alpha, instant)
                if type(color) == "boolean" then 
                    return
                end 

                if color then 
                    h, s, v = color:ToHSV()
                end
                
                if alpha then 
                    a = alpha
                end 
                
                local Color = hsv(h, s, v)

                -- Ok so quick story, should I cache any of this? no...?? anyways I know this code is very bad but its your fault for buying a ui with animations (on a serious note im too lazy to make this look nice)
                -- Also further note, yeah I kind of did this scale_factor * size-valuesize.plane because then I would have to do tomfoolery to make it clip properly.
                local hue_range = (items[ "hue_gradient" ].AbsoluteSize.X - items[ "hue_picker" ].AbsoluteSize.X) / popup_scale
                local alpha_range = (items[ "alpha_gradient" ].AbsoluteSize.X - items[ "alpha_picker" ].AbsoluteSize.X) / popup_scale
                local sat_width = (items[ "saturation_holder" ].AbsoluteSize.X - items[ "satvalpicker" ].AbsoluteSize.X) / popup_scale
                local sat_height = (items[ "saturation_holder" ].AbsoluteSize.Y - items[ "satvalpicker" ].AbsoluteSize.Y) / popup_scale

                if instant then
                    -- Rainbow stepping moves the hue every frame; creating
                    -- short tweens for each step churns objects unnecessarily.
                    items[ "hue_picker" ].Position = dim2(0, hue_range * h, 0.5, 0)
                    items[ "alpha_picker" ].Position = dim2(0, alpha_range * (1 - a), 0.5, 0)
                    items[ "satvalpicker" ].Position = dim2(0, s * sat_width, 1, 1 - v * sat_height)
                else
                    library:tween(items[ "hue_picker" ], {Position = dim2(0, hue_range * h, 0.5, 0)}, Enum.EasingStyle.Linear, 0.05)
                    library:tween(items[ "alpha_picker" ], {Position = dim2(0, alpha_range * (1 - a), 0.5, 0)}, Enum.EasingStyle.Linear, 0.05)
                    library:tween(items[ "satvalpicker" ], {Position = dim2(0, s * sat_width, 1, 1 - v * sat_height)}, Enum.EasingStyle.Linear, 0.05)
                end

                items[ "alpha_indicator" ]:FindFirstChildOfClass("UIGradient").Color = rgbseq{rgbkey(0, rgb(112, 112, 112)), rgbkey(1, hsv(h, 1, 1))}; -- shit code
                
                items[ "colorpicker" ].BackgroundColor3 = Color
                items[ "colorpicker_inline" ].BackgroundColor3 = Color
                items[ "colorpicker_inline" ].BackgroundTransparency = a
                items[ "saturation_holder" ].BackgroundColor3 = hsv(h, 1, 1)

                items[ "hue_picker" ].BackgroundColor3 = hsv(h, 1, 1)
                items[ "alpha_picker" ].BackgroundColor3 = hsv(h, 1, 1 - a)
                items[ "satvalpicker" ].BackgroundColor3 = hsv(h, s, v)

                flags[cfg.flag] = {
                    Color = Color;
                    Transparency = a 
                }
                
                items[ "input" ].Text = format_color(Color)
                
                cfg.callback(Color, a)
            end
            
            function cfg.update_color() 
                local mouse = uis:GetMouseLocation() 
                local offset = vec2(mouse.X, mouse.Y - gui_offset) 

                if dragging_sat then	
                    s = math.clamp((offset - items["sat"].AbsolutePosition).X / items["sat"].AbsoluteSize.X, 0, 1)
                    v = 1 - math.clamp((offset - items["sat"].AbsolutePosition).Y / items["sat"].AbsoluteSize.Y, 0, 1)
                elseif dragging_hue then
                    h = math.clamp((offset - items[ "hue_gradient" ].AbsolutePosition).X / items[ "hue_gradient" ].AbsoluteSize.X, 0, 1)
                elseif dragging_alpha then
                    a = 1 - math.clamp((offset - items[ "alpha_gradient" ].AbsolutePosition).X / items[ "alpha_gradient" ].AbsoluteSize.X, 0, 1)
                end

                cfg.set()
            end

            local function update_rainbow_style()
                local active = cfg.rainbow
                local background
                local icon_color

                if active then
                    background = rainbow_hovered and rgb(255, 255, 255) or rgb(238, 238, 242)
                    icon_color = rgb(16, 16, 18)
                else
                    background = rainbow_hovered and rgb(42, 42, 45) or rgb(33, 33, 35)
                    icon_color = rainbow_hovered and rgb(255, 255, 255) or rgb(245, 245, 245)
                end

                library:tween(items[ "rainbow" ], {
                    BackgroundColor3 = background;
                }, Enum.EasingStyle.Quad, 0.12)

                library:tween(items[ "rainbow_icon" ], {
                    ImageColor3 = icon_color;
                }, Enum.EasingStyle.Quad, 0.12)
            end

            local function update_frequency_slider()
                local fraction = (cfg.rainbow_frequency - RAINBOW_FREQ_MIN) / (RAINBOW_FREQ_MAX - RAINBOW_FREQ_MIN)
                items[ "rainbow_frequency_fill" ].Size = dim2(fraction, 0, 0, 3)
                items[ "rainbow_frequency_value" ].Text = string.format("%d Hz", cfg.rainbow_frequency)
            end

            local function update_speed_slider()
                local fraction = (cfg.rainbow_speed - RAINBOW_SPEED_MIN) / (RAINBOW_SPEED_MAX - RAINBOW_SPEED_MIN)
                items[ "rainbow_speed_fill" ].Size = dim2(fraction, 0, 0, 3)
                items[ "rainbow_speed_value" ].Text = string.format("%.2f", cfg.rainbow_speed)
            end

            -- Match the library slider's hover/drag feedback: track lifts
            -- from control surface to hover to drag, knob grows 10 -> 11 -> 12
            -- (14 -> 15.4 -> 16.8 on screen at the picker's 1.4 scale), and the
            -- muted value brightens from secondary to primary to white.
            local function update_rainbow_slider_style(key, hovered, dragging)
                local track = items[ "rainbow_" .. key .. "_track" ]
                local knob = items[ "rainbow_" .. key .. "_knob" ]
                local value = items[ "rainbow_" .. key .. "_value" ]

                local track_color, knob_size, value_color
                if dragging then
                    track_color = rgb(52, 52, 56)
                    knob_size = dim2(0, 12, 0, 12)
                    value_color = rgb(255, 255, 255)
                elseif hovered then
                    track_color = rgb(45, 45, 49)
                    knob_size = dim2(0, 11, 0, 11)
                    value_color = rgb(210, 210, 210)
                else
                    track_color = rgb(33, 33, 35)
                    knob_size = dim2(0, 10, 0, 10)
                    value_color = rgb(143, 143, 143)
                end

                library:tween(track, {BackgroundColor3 = track_color}, Enum.EasingStyle.Quad, 0.12)
                library:tween(knob, {Size = knob_size}, Enum.EasingStyle.Quad, 0.1)
                library:tween(value, {TextColor3 = value_color}, Enum.EasingStyle.Quad, 0.12)
            end

            function cfg.set_rainbow_frequency(value)
                cfg.rainbow_frequency = clamp(library:round(tonumber(value) or cfg.rainbow_frequency, 1), RAINBOW_FREQ_MIN, RAINBOW_FREQ_MAX)
                update_frequency_slider()
            end

            function cfg.set_rainbow_speed(value)
                cfg.rainbow_speed = clamp(library:round(tonumber(value) or cfg.rainbow_speed, 0.01), RAINBOW_SPEED_MIN, RAINBOW_SPEED_MAX)
                update_speed_slider()
            end

            function cfg.set_rainbow(bool)
                bool = bool == true

                if cfg.rainbow == bool then
                    return
                end

                cfg.rainbow = bool
                -- Seed the accumulator so turning it on refreshes promptly even
                -- at very low update frequencies.
                rainbow_accum = bool and (1 / cfg.rainbow_frequency) or 0
                update_rainbow_style()
            end

            items[ "rainbow" ].MouseButton1Click:Connect(function()
                cfg.set_rainbow(not cfg.rainbow)
            end)

            items[ "rainbow" ].MouseButton2Down:Connect(function()
                set_rainbow_popup(not rainbow_popup_open)
            end)

            items[ "rainbow" ].MouseEnter:Connect(function()
                rainbow_hovered = true
                update_rainbow_style()
            end)

            items[ "rainbow" ].MouseLeave:Connect(function()
                rainbow_hovered = false
                update_rainbow_style()
            end)

            for _, key in ipairs({"frequency", "speed"}) do
                local slider = items[ "rainbow_" .. key .. "_slider" ]

                slider.MouseEnter:Connect(function()
                    rainbow_slider_hovered[key] = true

                    if (key == "frequency" and dragging_freq) or (key == "speed" and dragging_speed) then
                        return
                    end

                    update_rainbow_slider_style(key, true, false)
                end)

                slider.MouseLeave:Connect(function()
                    rainbow_slider_hovered[key] = false

                    if (key == "frequency" and dragging_freq) or (key == "speed" and dragging_speed) then
                        return
                    end

                    update_rainbow_slider_style(key, false, false)
                end)
            end

            items[ "rainbow_frequency_slider" ].MouseButton1Down:Connect(function()
                dragging_freq = true
                local slider = items[ "rainbow_frequency_slider" ]
                local fraction = clamp((uis:GetMouseLocation().X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                cfg.set_rainbow_frequency(RAINBOW_FREQ_MIN + fraction * (RAINBOW_FREQ_MAX - RAINBOW_FREQ_MIN))
                update_rainbow_slider_style("frequency", true, true)
            end)

            items[ "rainbow_speed_slider" ].MouseButton1Down:Connect(function()
                dragging_speed = true
                local slider = items[ "rainbow_speed_slider" ]
                local fraction = clamp((uis:GetMouseLocation().X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                cfg.set_rainbow_speed(RAINBOW_SPEED_MIN + fraction * (RAINBOW_SPEED_MAX - RAINBOW_SPEED_MIN))
                update_rainbow_slider_style("speed", true, true)
            end)

            library:connection(uis.InputBegan, function(input)
                if not rainbow_popup_open then
                    return
                end

                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.MouseButton2 then
                    return
                end

                local mouse = uis:GetMouseLocation()

                local function inside(object)
                    if not object or not object.Parent or not object.Visible then
                        return false
                    end

                    local position = object.AbsolutePosition + vec2(0, gui_offset)
                    local size = object.AbsoluteSize

                    return mouse.X >= position.X and mouse.X <= position.X + size.X
                        and mouse.Y >= position.Y and mouse.Y <= position.Y + size.Y
                end

                -- Clicks on the icon itself are handled by its own button
                -- events (left toggles rainbow, right toggles this popup).
                if inside(items[ "rainbow_popup" ]) or inside(items[ "rainbow" ]) then
                    return
                end

                set_rainbow_popup(false)
            end)

            items[ "colorpicker" ].MouseButton1Click:Connect(function()
                cfg.open = not cfg.open 

                cfg.set_visible(cfg.open)            
            end)

            uis.InputChanged:Connect(function(input)
                if (dragging_sat or dragging_hue or dragging_alpha) and input.UserInputType == Enum.UserInputType.MouseMovement then
                    cfg.update_color() 
                end
            end)

            library:connection(uis.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging_sat = false
                    dragging_hue = false
                    dragging_alpha = false

                    if dragging_freq then
                        dragging_freq = false
                        update_rainbow_slider_style("frequency", rainbow_slider_hovered.frequency, false)
                    end

                    if dragging_speed then
                        dragging_speed = false
                        update_rainbow_slider_style("speed", rainbow_slider_hovered.speed, false)
                    end
                end
            end)    

            library:connection(uis.InputChanged, function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseMovement then
                    return
                end

                if dragging_freq then
                    local slider = items[ "rainbow_frequency_slider" ]
                    local fraction = clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                    cfg.set_rainbow_frequency(RAINBOW_FREQ_MIN + fraction * (RAINBOW_FREQ_MAX - RAINBOW_FREQ_MIN))
                elseif dragging_speed then
                    local slider = items[ "rainbow_speed_slider" ]
                    local fraction = clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                    cfg.set_rainbow_speed(RAINBOW_SPEED_MIN + fraction * (RAINBOW_SPEED_MAX - RAINBOW_SPEED_MIN))
                end
            end)

            items[ "alpha_gradient" ].MouseButton1Down:Connect(function()
                dragging_alpha = true 
                cfg.update_color()
            end)
            
            items[ "hue_gradient" ].MouseButton1Down:Connect(function()
                -- Grabbing the hue bar takes manual control; cycling would
                -- immediately override the hue the user just picked.
                cfg.set_rainbow(false)
                dragging_hue = true 
                cfg.update_color()
            end)
            
            items[ "sat" ].MouseButton1Down:Connect(function()
                dragging_sat = true  
                cfg.update_color()
            end)

            items[ "input" ].FocusLost:Connect(function()
                local parsed, alpha = parse_color(items[ "input" ].Text)
                
                if parsed then 
                    cfg.set(parsed, alpha)
                else
                    -- Invalid text: restore the current value in the active format.
                    cfg.set()
                end 
            end)

            items[ "format" ].MouseButton1Click:Connect(function()
                color_format_index = color_format_index % #color_formats + 1
                items[ "format" ].Text = color_formats[ color_format_index ]

                cfg.set()
            end)

            items[ "format" ].MouseEnter:Connect(function()
                library:tween(items[ "format" ], {BackgroundColor3 = rgb(42, 42, 45), TextColor3 = rgb(165, 165, 168)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "format" ].MouseLeave:Connect(function()
                library:tween(items[ "format" ], {BackgroundColor3 = rgb(33, 33, 35), TextColor3 = rgb(143, 143, 143)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "input" ].Focused:Connect(function()
                -- Stop cycling before the user edits, otherwise the live
                -- color would overwrite the text box every frame.
                cfg.set_rainbow(false)
                library:tween(items[ "input" ], {TextColor3 = rgb(245, 245, 245)})
            end)

            items[ "input" ].FocusLost:Connect(function()
                library:tween(items[ "input" ], {TextColor3 = rgb(79, 79, 79)})
            end)

            update_rainbow_style()
            update_frequency_slider()
            update_speed_slider()

            library:connection(run.RenderStepped, function(delta_time)
                if not cfg.rainbow then
                    return
                end

                -- Advance only the hue. Saturation, value, and alpha stay put,
                -- so pastel/dark/transparent choices keep their character.
                h = (h + delta_time * cfg.rainbow_speed) % 1

                -- Refresh the actual color at the configured frequency; low
                -- frequencies keep the same average speed but step instead of
                -- blending smoothly.
                rainbow_accum += delta_time
                local interval = 1 / cfg.rainbow_frequency

                if rainbow_accum >= interval then
                    rainbow_accum = rainbow_accum % interval
                    cfg.set(nil, nil, true)
                end
            end)

            cfg.set(cfg.color, cfg.alpha)
            config_flags[cfg.flag] = cfg.set

            return setmetatable(cfg, library)
        end 

        function library:textbox(options) 
            local cfg = {
                name = options.name or "TextBox",
                placeholder = options.placeholder or options.placeholdertext or options.holder or options.holdertext or "type here...",
                default = options.default or "",
                flag = options.flag or library:next_flag(),
                callback = options.callback or function() end,
                visible = options.visible or true,
                items = {};
            }

            flags[cfg.flag] = cfg.default

            local items = cfg.items; do 
                items[ "textbox" ] = library:create( "TextButton" , {
                    LayoutOrder = -1;
                    FontFace = fonts.font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    Parent = self.items[ "elements" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                items[ "name" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(245, 245, 245);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "textbox" ];
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIPadding" , {
                    Parent = items[ "name" ];
                    PaddingRight = dim(0, 5);
                    PaddingLeft = dim(0, 5)
                });
                
                items[ "right_components" ] = library:create( "Frame" , {
                    Parent = items[ "textbox" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 4, 0, 19);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, 0, 0, 12);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    Parent = items[ "right_components" ];
                    Padding = dim(0, 7);
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    FillDirection = Enum.FillDirection.Horizontal
                });
                
                items[ "input" ] = library:create( "TextBox" , {
                    FontFace = fonts.font;
                    Text = "";
                    Parent = items[ "right_components" ];
                    Name = "\0";
                    TextTruncate = Enum.TextTruncate.AtEnd;
                    BorderSizePixel = 0;
                    PlaceholderColor3 = rgb(255, 255, 255);
                    CursorPosition = -1;
                    ClearTextOnFocus = false;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255);
                    TextColor3 = rgb(79, 79, 79);
                    BorderColor3 = rgb(0, 0, 0);
                    Position = dim2(1, 0, 0, 0);
                    Size = dim2(1, -4, 0, 24);
                    BackgroundColor3 = rgb(33, 33, 35)
                }); 

                library:create( "UICorner" , {
                    Parent = items[ "input" ];
                    CornerRadius = dim(0, 4)
                });                
                
                library:create( "UIPadding" , {
                    Parent = items[ "right_components" ];
                    PaddingTop = dim(0, 4);
                    PaddingRight = dim(0, 4)
                });
            end 
            
            function cfg.set(text) 
                flags[cfg.flag] = text

                items[ "input" ].Text = text

                cfg.callback(text)
            end 
            
            items[ "input" ]:GetPropertyChangedSignal("Text"):Connect(function()
                cfg.set(items[ "input" ].Text) 
            end)

            items[ "input" ].Focused:Connect(function()
                library:tween(items[ "input" ], {TextColor3 = rgb(245, 245, 245)})
            end)

            items[ "input" ].FocusLost:Connect(function()
                library:tween(items[ "input" ], {TextColor3 = rgb(79, 79, 79)})
            end)
                
            if cfg.default then 
                cfg.set(cfg.default) 
            end

            config_flags[cfg.flag] = cfg.set

            return setmetatable(cfg, library)
        end

        function library:keybind(options) 
            local cfg = {
                flag = options.flag or library:next_flag(),
                callback = options.callback or function() end,
                name = options.name or nil, 
                ignore_key = options.ignore or false, 

                key = options.key or options.Key or Enum.KeyCode.Delete, 
                mode = options.mode or options.Mode or "Toggle",
                active = options.default or false, 
                cancel_binding = options.cancel_binding or options.CancelBinding or false,

                open = false,
                binding = nil, 
                listening = false,
                holding = false,

                hold_instances = {},
                items = {};
            }

            flags[cfg.flag] = {
                mode = cfg.mode,
                key = cfg.key, 
                active = cfg.active
            }

            local items = cfg.items; do 
                -- Component
                    items[ "keybind_element" ] = library:create( "TextButton" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        Parent = self.items[ "elements" ];
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Size = dim2(1, 0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.Y;
                        TextSize = 14;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    items[ "name" ] = library:create( "TextLabel" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(245, 245, 245);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = cfg.name;
                        Parent = items[ "keybind_element" ];
                        Name = "\0";
                        Size = dim2(1, 0, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Left;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 16;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIPadding" , {
                        Parent = items[ "name" ];
                        PaddingRight = dim(0, 5);
                        PaddingLeft = dim(0, 5)
                    });
                    
                    items[ "right_components" ] = library:create( "Frame" , {
                        Parent = items[ "keybind_element" ];
                        Name = "\0";
                        Position = dim2(1, 0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Size = dim2(0, 0, 1, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIListLayout" , {
                        FillDirection = Enum.FillDirection.Horizontal;
                        HorizontalAlignment = Enum.HorizontalAlignment.Right;
                        VerticalAlignment = Enum.VerticalAlignment.Center;
                        Parent = items[ "right_components" ];
                        Padding = dim(0, 7);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });

                    library:create( "UIPadding" , {
                        Parent = items[ "keybind_element" ];
                        PaddingTop = dim(0, 2);
                        PaddingBottom = dim(0, 2)
                    });
                    
                    items[ "keybind_holder" ] = library:create( "TextButton" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        Parent = items[ "right_components" ];
                        AutoButtonColor = false;
                        AnchorPoint = vec2(1, 0.5);
                        Size = dim2(0, 0, 0, 19);
                        Name = "\0";
                        Position = dim2(1, 0, 0.5, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.X;
                        TextSize = 14;
                        BackgroundColor3 = rgb(33, 33, 35)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "keybind_holder" ];
                        CornerRadius = dim(0, 5)
                    });
                    
                    items[ "key" ] = library:create( "TextLabel" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(95, 95, 96);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "LSHIFT";
                        Parent = items[ "keybind_holder" ];
                        Name = "\0";
                        AnchorPoint = vec2(0, 0.5);
                        Position = dim2(0, 0, 0.5, 0);
                        Size = dim2(1, -16, 0, 0);
                        BackgroundTransparency = 1;
                        TextXAlignment = Enum.TextXAlignment.Center;
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 14;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UIPadding" , {
                        Parent = items[ "key" ];
                        PaddingRight = dim(0, 6);
                        PaddingLeft = dim(0, 6)
                    });                                  
                -- 
                
                -- Mode Holder
                    items[ "dropdown" ] = library:create( "Frame" , {
                        BorderColor3 = rgb(0, 0, 0);
                        Parent = library.items;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Position = dim2(0, 0, 0, 0);
                        Size = dim2(0, 0, 0, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.X;
                        BackgroundColor3 = rgb(0, 0, 0)
                    });
                    
                    items[ "inline" ] = library:create( "Frame" , {
                        Parent = items[ "dropdown" ];
                        Size = dim2(1, 0, 1, 0);
                        Name = "\0";
                        ClipsDescendants = true;
                        BorderColor3 = rgb(0, 0, 0);
                        BorderSizePixel = 0;
                        BackgroundColor3 = rgb(22, 22, 24)
                    });
                    
                    library:create( "UIPadding" , {
                        PaddingBottom = dim(0, 6);
                        PaddingTop = dim(0, 3);
                        PaddingLeft = dim(0, 3);
                        Parent = items[ "inline" ]
                    });
                    
                    library:create( "UIListLayout" , {
                        Parent = items[ "inline" ];
                        Padding = dim(0, 5);
                        SortOrder = Enum.SortOrder.LayoutOrder
                    });
                    
                    library:create( "UICorner" , {
                        Parent = items[ "inline" ];
                        CornerRadius = dim(0, 4)
                    });
                    
                    local options = {"Hold", "Toggle", "Always"}
                    
                    cfg.y_size = 20
                    for _, option in options do                        
                        local name = library:create( "TextButton" , {
                            FontFace = fonts.font;
                            TextColor3 = rgb(79, 79, 80);
                            BorderColor3 = rgb(0, 0, 0);
                            Text = option;
                            Parent = items[ "inline" ];
                            Name = "\0";
                            Size = dim2(0, 0, 0, 0);
                            BackgroundTransparency = 1;
                            TextXAlignment = Enum.TextXAlignment.Left;
                            BorderSizePixel = 0;
                            AutomaticSize = Enum.AutomaticSize.XY;
                            TextSize = 14;
                            BackgroundColor3 = rgb(255, 255, 255)
                        }); cfg.hold_instances[option] = name
                        library:apply_theme(name, "accent", "TextColor3")
                        
                        cfg.y_size += name.AbsoluteSize.Y

                        library:create( "UIPadding" , {
                            Parent = name;
                            PaddingTop = dim(0, 1);
                            PaddingRight = dim(0, 5);
                            PaddingLeft = dim(0, 5)
                        });

                        name.MouseButton1Click:Connect(function()
                            cfg.set(option)

                            cfg.set_visible(false)

                            cfg.open = false
                        end)
                    end
                -- 
            end 

            cfg.popup = items[ "dropdown" ]
            cfg.trigger = items[ "keybind_holder" ]
            
            function cfg.modify_mode_color(path) -- ts so frikin tuff 💀
                for _, v in cfg.hold_instances do 
                    v.TextColor3 = rgb(79, 79, 79)
                end 

                cfg.hold_instances[path].TextColor3 = themes.preset.accent
            end

            function cfg.set_mode(mode) 
                cfg.mode = mode 

                if mode == "Always" then
                    cfg.set(true)
                elseif mode == "Hold" then
                    cfg.set(false)
                end

                flags[cfg.flag]["mode"] = mode
                cfg.modify_mode_color(mode)
            end 

            function cfg.update_label()
                local text = tostring(cfg.key) ~= "Enums" and (keys[cfg.key] or tostring(cfg.key):gsub("Enum.", "")) or nil
                local __text = text and (tostring(text):gsub("KeyCode.", ""):gsub("UserInputType.", ""))

                items[ "key" ].Text = __text
            end

            function cfg.set(input)
                if type(input) == "boolean" then 
                    cfg.active = input

                    if cfg.mode == "Always" then 
                        cfg.active = true
                    end
                elseif tostring(input):find("Enum") then 
                    input = input.Name == "Escape" and "NONE" or input
                    
                    cfg.key = input or "NONE"	
                elseif find({"Toggle", "Hold", "Always"}, input) then 
                    if input == "Always" then 
                        cfg.active = true 
                    end 

                    cfg.mode = input
                    cfg.set_mode(cfg.mode) 
                elseif type(input) == "table" then 
                    input.key = type(input.key) == "string" and input.key ~= "NONE" and library:convert_enum(input.key) or input.key
                    input.key = input.key == Enum.KeyCode.Escape and "NONE" or input.key

                    cfg.key = input.key or "NONE"
                    cfg.mode = input.mode or "Toggle"

                    if input.active then
                        cfg.active = input.active
                    end

                    cfg.set_mode(cfg.mode) 
                end 

                cfg.callback(cfg.active)

                cfg.update_label()

                flags[cfg.flag] = {
                    mode = cfg.mode,
                    key = cfg.key, 
                    active = cfg.active
                }
            end

            function cfg.set_visible(bool)
                local size = bool and cfg.y_size or 0
                library:tween(items[ "dropdown" ], {Size = dim_offset(items[ "keybind_holder" ].AbsoluteSize.X, size)})

                items[ "dropdown" ].Position = dim_offset(items[ "keybind_holder" ].AbsolutePosition.X, items[ "keybind_holder" ].AbsolutePosition.Y + items[ "keybind_holder" ].AbsoluteSize.Y + 60)
                library:close_element(cfg)
            end
        
            local swallow_trigger = false

            items[ "keybind_holder" ].MouseButton1Down:Connect(function()
                -- Clicking the chip again while it is listening binds Mouse 1,
                -- so the trigger must not restart the listen.
                if cfg.listening or swallow_trigger then
                    return
                end

                -- Suppress the menu toggle while the user is listening for a
                -- new key, otherwise setting the menu key to Delete would close
                -- the menu before the keybind could capture it.
                cfg.listening = true
                library.binding_key = true
                items[ "key" ].Text = "..."

                -- Let this initiating click finish before listening, or its
                -- own input would be captured as a Mouse 1 bind.
                task.wait()

                if not cfg.listening then
                    return
                end

                if cfg.binding then
                    cfg.binding:Disconnect()
                    cfg.binding = nil
                end

                cfg.binding = library:connection(uis.InputBegan, function(keycode, game_event)  
                    local selected = keycode.KeyCode ~= Enum.KeyCode.Unknown and keycode.KeyCode or keycode.UserInputType

                    -- A mouse press that lands on the chip fires the chip's
                    -- button event in the same input dispatch; swallow that
                    -- event so binding Mouse 1 or Mouse 2 does not relaunch the
                    -- listen or open the mode menu.
                    if keycode.UserInputType == Enum.UserInputType.MouseButton1 or keycode.UserInputType == Enum.UserInputType.MouseButton2 then
                        swallow_trigger = true
                        task.defer(function()
                            swallow_trigger = false
                        end)
                    end

                    cfg.listening = false

                    -- Clear on the next resumption, not inline: the menu-toggle
                    -- listener may run after this one for the same input, and
                    -- would otherwise see the freshly bound key and toggle.
                    task.defer(function()
                        library.binding_key = false
                    end)

                    cfg.binding:Disconnect() 
                    cfg.binding = nil

                    -- Escape cancels the listen instead of clearing the key.
                    -- Clearing the menu key would leave the menu with no way
                    -- to reopen it.
                    if cfg.cancel_binding and selected == Enum.KeyCode.Escape then
                        cfg.update_label()
                        return
                    end

                    cfg.set(selected)
                end)
            end)

            items[ "keybind_holder" ].MouseButton2Down:Connect(function()
                if cfg.listening or swallow_trigger then
                    return
                end

                cfg.open = not cfg.open 

                cfg.set_visible(cfg.open)
            end)

            library:connection(uis.InputBegan, function(input, game_event) 
                if cfg.listening then
                    return
                end

                local is_keyboard = input.UserInputType == Enum.UserInputType.Keyboard
                local selected_key = is_keyboard and input.KeyCode or input.UserInputType

                if selected_key ~= cfg.key then
                    return
                end

                if not is_keyboard and library:mouse_over_menu() then
                    return
                end

                if not game_event then
                    if cfg.mode == "Toggle" then 
                        cfg.active = not cfg.active
                        cfg.set(cfg.active)
                    elseif cfg.mode == "Hold" then 
                        cfg.holding = true
                        cfg.set(true)
                    end
                end
            end)    

            library:connection(uis.InputEnded, function(input, game_event) 
                local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType
    
                if selected_key == cfg.key and cfg.mode == "Hold" then
                    -- Release even when the engine flags the release as
                    -- game-processed (mouse-up over a GUI can do that): the
                    -- press already activated the hold, so ignoring the
                    -- release would leave it stuck active.
                    if not game_event or cfg.holding then
                        cfg.holding = false
                        cfg.set(false)
                    end
                end
            end)
            
            cfg.set({mode = cfg.mode, active = cfg.active, key = cfg.key})           
            config_flags[cfg.flag] = cfg.set

            return setmetatable(cfg, library)
        end

        function library:button(options) 
            local cfg = {
                name = options.name or "TextBox",
                callback = options.callback or function() end,
                items = {};
            }
            
            local items = cfg.items; do 
                items[ "button_element" ] = library:create( "Frame" , {
                    Parent = self.items[ "elements" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                items[ "button" ] = library:create( "TextButton" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = "";
                    AutoButtonColor = false;
                    AnchorPoint = vec2(1, 0);
                    Parent = items[ "button_element" ];
                    Name = "\0";
                    Position = dim2(1, -4, 0, 0);
                    Size = dim2(1, -8, 0, 30);
                    BorderSizePixel = 0;
                    TextSize = 14;
                    BackgroundColor3 = rgb(33, 33, 35)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "button" ];
                    CornerRadius = dim(0, 3)
                });

                items[ "press_scale" ] = library:create( "UIScale" , {
                    Parent = items[ "button" ];
                    Scale = 1
                });
                
                items[ "name" ] = library:create( "TextLabel" , {
                    FontFace = fonts.small;
                    TextColor3 = rgb(245, 245, 245);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "button" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Size = dim2(1, 0, 1, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                }); library:apply_theme(items[ "name" ], "accent", "BackgroundColor3");                            
            end 

            items[ "button" ].MouseEnter:Connect(function()
                library:tween(items[ "button" ], {BackgroundColor3 = rgb(42, 42, 45)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "name" ], {TextColor3 = rgb(255, 255, 255)}, Enum.EasingStyle.Quad, 0.12)
            end)

            items[ "button" ].MouseLeave:Connect(function()
                library:tween(items[ "button" ], {BackgroundColor3 = rgb(33, 33, 35)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "name" ], {TextColor3 = rgb(245, 245, 245)}, Enum.EasingStyle.Quad, 0.12)
                library:tween(items[ "press_scale" ], {Scale = 1}, Enum.EasingStyle.Quad, 0.14)
            end)

            items[ "button" ].MouseButton1Down:Connect(function()
                library:tween(items[ "press_scale" ], {Scale = 0.98}, Enum.EasingStyle.Quad, 0.08)
            end)

            items[ "button" ].MouseButton1Up:Connect(function()
                library:tween(items[ "press_scale" ], {Scale = 1}, Enum.EasingStyle.Quad, 0.14)
            end)

            items[ "button" ].MouseButton1Click:Connect(function()
                cfg.callback()

                items[ "name" ].TextColor3 = themes.preset.accent 
                library:tween(items[ "name" ], {TextColor3 = rgb(245, 245, 245)})
            end)
            
            return setmetatable(cfg, library)
        end 

        function library:settings(options)  
            local cfg = {
                open = false; 
                items = {}; 
                sanity = true; -- made this for my own sanity.
            }

            local items = cfg.items; do 
                items[ "outline" ] = library:create( "Frame" , {
                    Name = "\0";
                    Visible = true;
                    Parent = library[ "items" ];
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 0, 0);
                    ClipsDescendants = true;
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(25, 25, 29)
                });
                
                items[ "inline" ] = library:create( "Frame" , {
                    Parent = items[ "outline" ];
                    Name = "\0";
                    Position = dim2(0, 1, 0, 1);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(1, -2, 1, -2);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(22, 22, 24)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "inline" ];
                    CornerRadius = dim(0, 7)
                });
                
                items[ "elements" ] = library:create( "Frame" , {
                    BorderColor3 = rgb(0, 0, 0);
                    Parent = items[ "inline" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 10, 0, 10);
                    Size = dim2(1, -20, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    Parent = items[ "elements" ];
                    Padding = dim(0, 10);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                library:create( "UIPadding" , {
                    PaddingBottom = dim(0, 15);
                    Parent = items[ "elements" ]
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "outline" ];
                    CornerRadius = dim(0, 7)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "fade" ];
                    CornerRadius = dim(0, 7)
                });
                
                items[ "tick" ] = library:create( "ImageButton" , {
                    Image = "rbxassetid://128797200442698";
                    Name = "\0";
                    AutoButtonColor = false;
                    Parent = self.items[ "right_components" ];
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 16, 0, 16);
                    BorderSizePixel = 0;
                    BackgroundColor3 = rgb(255, 255, 255)
                });                
            end 

            cfg.popup = items[ "outline" ]
            cfg.trigger = items[ "tick" ]

            function cfg.set_visible(bool)                 
                library:tween(items[ "outline" ], {Size = dim_offset(bool and 240 or 0, 0)})
                items[ "outline" ].Position = dim_offset(items[ "tick" ].AbsolutePosition.X, items[ "tick" ].AbsolutePosition.Y + 90)
                library:close_element(cfg)
            end
            
            items[ "tick" ].MouseButton1Click:Connect(function()
                cfg.open = not cfg.open

                cfg.set_visible(cfg.open)
            end)

            return setmetatable(cfg, library)
        end 

        function library:list(properties) 
            local cfg = {
                items = {};
                options = properties.options or {"1", "2", "3"};
                flag = properties.flag or library:next_flag();    
                callback = properties.callback or function() end;
                data_store = {};        
                current_element;
            }

            local items = cfg.items; do
                items[ "list" ] = library:create( "Frame" , {
                    Parent = self.items[ "elements" ];
                    BackgroundTransparency = 1;
                    Name = "\0";
                    Size = dim2(1, 0, 0, 0);
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIListLayout" , {
                    Parent = items[ "list" ];
                    Padding = dim(0, 10);
                    SortOrder = Enum.SortOrder.LayoutOrder
                });
                
                library:create( "UIPadding" , {
                    Parent = items[ "list" ];
                    PaddingRight = dim(0, 4);
                    PaddingLeft = dim(0, 4)
                });
            end 

            function cfg.refresh_options(options_to_refresh) -- ignore goofy parameter
                for _,option in cfg.data_store do 
                    option:Destroy()
                end

                for _, option_data in options_to_refresh do -- haha u skids no next >_<
                    local button = library:create( "TextButton" , {
                        FontFace = fonts.small;
                        TextColor3 = rgb(0, 0, 0);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = "";
                        AutoButtonColor = false;
                        AnchorPoint = vec2(1, 0);
                        Parent = items[ "list" ];
                        Name = "\0";
                        Position = dim2(1, 0, 0, 0);
                        Size = dim2(1, 0, 0, 30);
                        BorderSizePixel = 0;
                        TextSize = 14;
                        BackgroundColor3 = rgb(33, 33, 35)
                    }); cfg.data_store[#cfg.data_store + 1] = button;

                    local name = library:create( "TextLabel" , {
                        FontFace = fonts.font;
                        TextColor3 = rgb(79, 79, 80);
                        BorderColor3 = rgb(0, 0, 0);
                        Text = option_data;
                        Parent = button;
                        Name = "\0";
                        BackgroundTransparency = 1;
                        Size = dim2(1, 0, 1, 0);
                        BorderSizePixel = 0;
                        AutomaticSize = Enum.AutomaticSize.XY;
                        TextSize = 14;
                        BackgroundColor3 = rgb(255, 255, 255)
                    });
                    
                    library:create( "UICorner" , {
                        Parent = button;
                        CornerRadius = dim(0, 3)
                    });     

                    button.MouseButton1Click:Connect(function()
                        local current = cfg.current_element 
                        if current and current ~= name then 
                            library:tween(current, {TextColor3 = rgb(79, 79, 79)})
                        end

                        flags[cfg.flag] = option_data
                        cfg.callback(option_data)
                        library:tween(name, {TextColor3 = rgb(245, 245, 245)})
                        cfg.current_element = name
                    end)

                    button.MouseEnter:Connect(function()
                        library:tween(button, {BackgroundColor3 = rgb(42, 42, 45)}, Enum.EasingStyle.Quad, 0.1)
                    end)

                    button.MouseLeave:Connect(function()
                        library:tween(button, {BackgroundColor3 = rgb(33, 33, 35)}, Enum.EasingStyle.Quad, 0.1)
                    end)

                    name.MouseEnter:Connect(function()
                        if cfg.current_element == name then 
                            return 
                        end 

                        library:tween(name, {TextColor3 = rgb(154, 154, 154)}, Enum.EasingStyle.Quad, 0.1)
                    end)

                    name.MouseLeave:Connect(function()
                        if cfg.current_element == name then 
                            return 
                        end 

                        library:tween(name, {TextColor3 = rgb(79, 79, 79)}, Enum.EasingStyle.Quad, 0.1)
                    end)
                end
            end

            cfg.refresh_options(cfg.options)

            return setmetatable(cfg, library)
        end 

        function library:init_config(window) 
            window:seperator({name = "Settings"})
            local main = window:tab({name = "Configs", tabs = {"Main"}})
            
            local column = main:column({})
            local section = column:section({name = "Configs", size = 1, default = true, icon = "rbxassetid://139628202576511"})
            config_holder = section:list({options = {"Report", "This", "Error", "To", "Finobe"}, callback = function(option) end, flag = "config_name_list"}); library:update_config_list()
            
            local column = main:column({})
            local section = column:section({name = "Settings", side = "right", size = 1, default = true, icon = "rbxassetid://129380150574313"})
            section:textbox({name = "Config name:", flag = "config_name_text"})
            section:button({name = "Save", callback = function() writefile(library.directory .. "/configs/" .. flags["config_name_text"] or flags["config_name_list"] .. ".cfg", library:get_config()) library:update_config_list() notifications:create_notification({name = "Configs", info = "Saved config to:\n" .. flags["config_name_list"] or flags["config_name_text"]}) end}) 
            section:button({name = "Load", callback = function() library:load_config(readfile(library.directory .. "/configs/" .. flags["config_name_list"] .. ".cfg"))  library:update_config_list() notifications:create_notification({name = "Configs", info = "Loaded config:\n" .. flags["config_name_list"]}) end})
            section:button({name = "Delete", callback = function() delfile(library.directory .. "/configs/" .. flags["config_name_list"] .. ".cfg")  library:update_config_list() notifications:create_notification({name = "Configs", info = "Deleted config:\n" .. flags["config_name_list"]}) end})
            section:colorpicker({name = "Menu Accent", callback = function(color, alpha) library:update_theme("accent", color) end, color = themes.preset.accent})
            section:keybind({name = "Menu Bind", callback = function(bool) window.toggle_menu(bool) end, default = true})
        end
    --

    -- Notification Library
        function notifications:refresh_notifs() 
            local offset = 50

            for i, v in notifications.notifs do
                local Position = vec2(20, offset)
                library:tween(v, {Position = dim_offset(Position.X, Position.Y)}, Enum.EasingStyle.Quint, 0.22, Enum.EasingDirection.Out)
                offset += (v.AbsoluteSize.Y + 10)
            end

            return offset
        end
        
        function notifications:fade(path, is_fading)
            local fading = is_fading and 1 or 0 
            
            library:tween(path, {BackgroundTransparency = fading}, Enum.EasingStyle.Quad, 0.2)

            for _, instance in path:GetDescendants() do 
                if not instance:IsA("GuiObject") then 
                    if instance:IsA("UIStroke") then
                        library:tween(instance, {Transparency = fading}, Enum.EasingStyle.Quad, 0.2)
                    end
        
                    continue
                end 
        
                if instance:IsA("TextLabel") then
                    library:tween(instance, {TextTransparency = fading}, Enum.EasingStyle.Quad, 0.2)
                elseif instance:IsA("Frame") then
                    library:tween(instance, {BackgroundTransparency = instance.Transparency and 0.6 and is_fading and 1 or 0.6}, Enum.EasingStyle.Quad, 0.2)
                end
            end
        end 
        
        function notifications:create_notification(options)
            local cfg = {
                name = options.name or "This is a title!";
                info = options.info or "This is extra info!";
                lifetime = options.lifetime or 3;
                items = {};
                outline;
            }

            local items = cfg.items; do 
                items[ "notification" ] = library:create( "Frame" , {
                    Parent = library[ "items" ];
                    Size = dim2(0, 210, 0, 53);
                    Name = "\0";
                    BorderColor3 = rgb(0, 0, 0);
                    BorderSizePixel = 0;
                    BackgroundTransparency = 1;
                    AnchorPoint = vec2(1, 0);
                    AutomaticSize = Enum.AutomaticSize.Y;
                    BackgroundColor3 = rgb(14, 14, 16)
                });
                
                library:create( "UIStroke" , {
                    Color = rgb(23, 23, 29);
                    Parent = items[ "notification" ];
                    Transparency = 1;
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                });
                
                items[ "title" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(255, 255, 255);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.name;
                    Parent = items[ "notification" ];
                    Name = "\0";
                    BackgroundTransparency = 1;
                    Position = dim2(0, 7, 0, 6);
                    BorderSizePixel = 0;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "notification" ];
                    CornerRadius = dim(0, 3)
                });
                
                items[ "info" ] = library:create( "TextLabel" , {
                    FontFace = fonts.font;
                    TextColor3 = rgb(160, 160, 160);
                    BorderColor3 = rgb(0, 0, 0);
                    Text = cfg.info;
                    Parent = items[ "notification" ];
                    Name = "\0";
                    Position = dim2(0, 9, 0, 22);
                    BorderSizePixel = 0;
                    BackgroundTransparency = 1;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    TextWrapped = true;
                    AutomaticSize = Enum.AutomaticSize.XY;
                    TextSize = 14;
                    BackgroundColor3 = rgb(255, 255, 255)
                });
                
                library:create( "UIPadding" , {
                    PaddingBottom = dim(0, 17);
                    PaddingRight = dim(0, 8);
                    Parent = items[ "info" ]
                });
                
                items[ "bar" ] = library:create( "Frame" , {
                    AnchorPoint = vec2(0, 1);
                    Parent = items[ "notification" ];
                    Name = "\0";
                    Position = dim2(0, 8, 1, -6);
                    BorderColor3 = rgb(0, 0, 0);
                    Size = dim2(0, 0, 0, 5);
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    BackgroundColor3 = themes.preset.accent
                });
                
                library:create( "UICorner" , {
                    Parent = items[ "bar" ];
                    CornerRadius = dim(0, 999)
                });
                
                library:create( "UIPadding" , {
                    PaddingRight = dim(0, 8);
                    Parent = items[ "notification" ]
                });
            end
            
            local index = #notifications.notifs + 1
            notifications.notifs[index] = items[ "notification" ]

            notifications:fade(items[ "notification" ], false)

            notifications:refresh_notifs()

            library:tween(items[ "notification" ], {AnchorPoint = vec2(0, 0)}, Enum.EasingStyle.Quint, 0.24, Enum.EasingDirection.Out)
            library:tween(items[ "bar" ], {Size = dim2(1, -8, 0, 5)}, Enum.EasingStyle.Quad, cfg.lifetime)

            task.spawn(function()
                task.wait(cfg.lifetime)
                
                local current_index = find(notifications.notifs, items[ "notification" ])

                if current_index then
                    remove(notifications.notifs, current_index)
                end

                notifications:refresh_notifs()
                notifications:fade(items[ "notification" ], true)
                
                library:tween(items[ "notification" ], {AnchorPoint = vec2(1, 0)}, Enum.EasingStyle.Quad, 0.2)

                task.wait(0.22)
        
                items[ "notification" ]:Destroy() 
            end)
        end
    --
--

    -- Close the open popup when the user clicks anywhere outside it. The
    -- trigger is excluded so its own click can still toggle the popup.
    library:connection(uis.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end

        local open_element = library and library.current_open
        if not open_element or not open_element.open then
            return
        end

        local popup = open_element.popup
        local trigger = open_element.trigger
        if not popup or not trigger then
            return
        end

        local mouse = uis:GetMouseLocation()
        local inset = gui_service:GetGuiInset().Y

        local function inside(object)
            if not object or not object.Parent then
                return false
            end

            local position = object.AbsolutePosition + vec2(0, inset)
            local size = object.AbsoluteSize

            return mouse.X >= position.X and mouse.X <= position.X + size.X
                and mouse.Y >= position.Y and mouse.Y <= position.Y + size.Y
        end

        if inside(popup) or inside(trigger) then
            return
        end

        open_element.set_visible(false)
        open_element.open = false
        library.current_open = nil
    end)

return library