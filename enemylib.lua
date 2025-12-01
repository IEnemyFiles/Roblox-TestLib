-- Kontolodon
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- Configuration Defaults (using global config state)
local CurrentConfig = {
    Theme = "Dark",
    FastLegitFishing = false, -- New Toggle value
    DelayAfterCaught = 1.3,    -- New Input value
    WalkSpeed = 20,           -- New Slider value
    AutoBuyWeather = {},       -- New Dropdown (Multi) value
}
-- Ensure all application config keys are initialized here if they are used by components.

local function LoadConfig()
    print("Simulating LoadConfig: Configuration loaded successfully (using defaults).")
    return table.clone(CurrentConfig)
end

local function SaveConfig(config)
    print("\n--- SAVING CONFIGURATION TO EXECUTOR FOLDER ---")
    for k, v in pairs(config) do
        print(string.format("Config[%s]: %s", k, tostring(v)))
    end
    print("--- CONFIG SAVE COMPLETE ---\n")
end

local function table_clone(original)
    local copy = {}
    for k, v in pairs(original) do
        if type(v) == "table" then
            copy[k] = table_clone(v)
        else
            copy[k] = v
        end
    end
    return copy
end

local EnemyLIB = {}
EnemyLIB.__index = EnemyLIB

-- Color Themes and Icon Mapping
local Themes = {
    Dark = {
        Background = Color3.fromRGB(30, 30, 35), Header = Color3.fromRGB(40, 40, 45),
        Border = Color3.fromRGB(50, 50, 55), Accent = Color3.fromRGB(60, 60, 65),
        Highlight = Color3.fromRGB(89, 102, 255), Text = Color3.fromRGB(220, 220, 220),
    },
    Light = {
        Background = Color3.fromRGB(255, 255, 255), Header = Color3.fromRGB(240, 240, 240),
        Border = Color3.fromRGB(200, 200, 200), Accent = Color3.fromRGB(230, 230, 230),
        Highlight = Color3.fromRGB(89, 102, 255), Text = Color3.fromRGB(30, 30, 30),
    }
}

local IconMap = {
    home = "🏠", user = "👤", ['git-branch'] = "🌳", map = "🗺️", target = "🎯",
    eye = "👁️", globe = "🌐", cog = "⚙️", minimize2 = "➖", x = "❌",
    save = "💾", menu = "☰", checkcircle = "✅", sliders = "🎚️", filetext = "📄",
    type = "🔤", info = "ℹ️",
}

local function ApplyTheme(guiObject, themeName)
    local theme = Themes[themeName] or Themes["Dark"]
    
    if guiObject.Name == "Window" then
        guiObject.BackgroundColor3 = theme.Background
        guiObject.BorderColor3 = theme.Border
    -- ... (Theme logic for other elements remains similar)
    elseif guiObject.Name == "Header" then
        guiObject.BackgroundColor3 = theme.Header
    elseif guiObject.Name == "TabButton" then
        guiObject.BackgroundColor3 = theme.Accent
        guiObject.TextColor3 = theme.Text
    elseif guiObject.Name == "ActiveTabButton" then
        guiObject.BackgroundColor3 = theme.Highlight
        guiObject.TextColor3 = Color3.fromRGB(255, 255, 255)
    elseif guiObject.Name == "ContentFrame" then
        guiObject.BackgroundColor3 = theme.Background
    elseif guiObject.Name == "Label" then
        guiObject.TextColor3 = theme.Text
    elseif guiObject.Name == "AccentButton" then
        guiObject.BackgroundColor3 = theme.Highlight
        guiObject.TextColor3 = Color3.fromRGB(255, 255, 255)
    elseif guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") or guiObject:IsA("TextBox") then
        guiObject.TextColor3 = theme.Text
    end
    
    for _, child in ipairs(guiObject:GetChildren()) do
        ApplyTheme(child, themeName)
    end
end

function EnemyLIB:CreateWindow(options)
    -- (Window setup, drag logic, minimize/restore, and draggable MinimizedIcon logic as before)
    options = options or {}
    options.Title = options.Title or "EnemySagaHUB"
    options.Size = options.Size or UDim2.fromOffset(500, 450)
    options.Theme = options.Theme or "Dark"
    
    local themeName = options.Theme
    local theme = Themes[themeName]
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "EnemyLIB_HUB_Container"
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ScreenGui.Parent = CoreGui
    
    local Window = Instance.new("Frame")
    Window.Name = "Window"
    Window.Size = options.Size
    Window.Position = UDim2.new(0.5, -options.Size.X.Offset / 2, 0.5, -options.Size.Y.Offset / 2)
    Window.AnchorPoint = Vector2.new(0, 0)
    Window.ClipsDescendants = true
    Window.BorderSizePixel = 1
    Window.Parent = ScreenGui
    
    -- Main Window Dragging Logic (Header)
    local isDragging = false
    local dragStart = Vector2.new(0, 0)
    local startPos = UDim2.new(0, 0, 0, 0)
    
    local function onInputBegan(input, gameProcessed)
        if gameProcessed then return end
        local relativePos = input.Position - Window.AbsolutePosition
        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and
           (relativePos.Y > 0 and relativePos.Y < 35) then
            isDragging = true
            dragStart = UserInputService:GetMouseLocation()
            startPos = Window.Position
        end
    end
    UserInputService.InputBegan:Connect(onInputBegan)
    UserInputService.InputChanged:Connect(function(input, gameProcessed)
        if gameProcessed or not isDragging then return end
        local delta = UserInputService:GetMouseLocation() - dragStart
        Window.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
    end)
    UserInputService.InputEnded:Connect(function() isDragging = false end)

    -- Header and Layout setup (similar to previous)
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 35)
    Header.Parent = Window
    
    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Text = options.Title .. " " .. options.Author
    TitleLabel.Size = UDim2.new(1, -70, 1, 0)
    TitleLabel.Position = UDim2.new(0, 5, 0, 0)
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.TextSize = 18
    TitleLabel.Parent = Header
    
    local Controls = Instance.new("Frame")
    Controls.Size = UDim2.new(0, 65, 1, 0)
    Controls.Position = UDim2.new(1, -65, 0, 0)
    Controls.BackgroundTransparency = 1
    Controls.Parent = Header
    
    local ControlsList = Instance.new("UIListLayout")
    ControlsList.FillDirection = Enum.FillDirection.Horizontal
    ControlsList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    ControlsList.Parent = Controls

    local ContentLayout = Instance.new("Frame")
    ContentLayout.Size = UDim2.new(1, 0, 1, -35)
    ContentLayout.Position = UDim2.new(0, 0, 0, 35)
    ContentLayout.BackgroundTransparency = 1
    ContentLayout.Parent = Window
    
    local SplitLayout = Instance.new("UIListLayout")
    SplitLayout.FillDirection = Enum.FillDirection.Horizontal
    SplitLayout.Parent = ContentLayout

    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0.3, 0, 1, 0)
    Sidebar.Parent = ContentLayout
    
    local SidebarList = Instance.new("UIListLayout")
    SidebarList.Padding = UDim.new(0, 5)
    SidebarList.Parent = Sidebar
    
    local ContentFrame = Instance.new("Frame")
    ContentFrame.Size = UDim2.new(0.7, 0, 1, 0)
    ContentFrame.ClipsDescendants = true
    ContentFrame.Parent = ContentLayout
    
    local ContentList = Instance.new("UIListLayout")
    ContentList.Padding = UDim.new(0, 10)
    ContentList.Parent = ContentFrame

    local WindowObject = {
        Window = Window,
        Sidebar = Sidebar,
        ContentFrame = ContentFrame,
        Tabs = {},
        ActiveTab = nil,
        Config = CurrentConfig,
        Theme = themeName,
    }

    setmetatable(WindowObject, EnemyLIB)

    -- Minimize/Restore and Draggable Minimized Icon Logic (Same as before)
    local isMinimized = false
    local MinimizedIcon = nil
    
    local function ToggleMinimize()
        isMinimized = not isMinimized
        
        if isMinimized then
            TweenService:Create(Window, TweenInfo.new(0.2), {
                Size = UDim2.new(0.01, 0, 0.01, 0),
                BackgroundTransparency = 1
            }):Play()
            
            MinimizedIcon = Instance.new("TextButton")
            MinimizedIcon.Name = "MinimizedIcon"
            MinimizedIcon.Text = IconMap.menu
            MinimizedIcon.Size = UDim2.fromOffset(40, 40)
            MinimizedIcon.Position = UDim2.new(1, -50, 0, 50)
            MinimizedIcon.AnchorPoint = Vector2.new(0, 0)
            MinimizedIcon.BackgroundColor3 = theme.Highlight
            MinimizedIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
            MinimizedIcon.TextSize = 25
            MinimizedIcon.CornerRadius = UDim.new(0, 8)
            MinimizedIcon.Parent = ScreenGui
            
            -- MINIMIZED ICON DRAGGING LOGIC
            local isDraggingIcon = false
            local dragStartIcon = Vector2.new(0, 0)
            local startPosIcon = UDim2.new(0, 0, 0, 0)

            MinimizedIcon.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    isDraggingIcon = true
                    dragStartIcon = UserInputService:GetMouseLocation()
                    startPosIcon = MinimizedIcon.Position
                end
            end)

            UserInputService.InputChanged:Connect(function(input, gameProcessed)
                if gameProcessed or not isDraggingIcon then return end
                local delta = UserInputService:GetMouseLocation() - dragStartIcon
                MinimizedIcon.Position = UDim2.fromOffset(startPosIcon.X.Offset + delta.X, startPosIcon.Y.Offset + delta.Y)
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    isDraggingIcon = false
                end
            end)

            MinimizedIcon.MouseButton1Click:Connect(ToggleMinimize)

        else
            if MinimizedIcon then
                MinimizedIcon:Destroy()
                MinimizedIcon = nil
            end
            
            TweenService:Create(Window, TweenInfo.new(0.2), {
                Size = options.Size,
                BackgroundTransparency = 0
            }):Play()
        end
    end

    local MinimizeButton = Instance.new("TextButton")
    MinimizeButton.Name = "MinimizeButton"
    MinimizeButton.Text = IconMap.minimize2
    MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
    MinimizeButton.TextSize = 20
    MinimizeButton.Parent = Controls
    MinimizeButton.CornerRadius = UDim.new(0, 6)
    MinimizeButton.MouseButton1Click:Connect(ToggleMinimize)

    local CloseButton = Instance.new("TextButton")
    CloseButton.Name = "CloseButton"
    CloseButton.Text = IconMap.x
    CloseButton.Size = UDim2.new(0, 30, 0, 30)
    CloseButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseButton.TextSize = 20
    CloseButton.Parent = Controls
    CloseButton.CornerRadius = UDim.new(0, 6)
    CloseButton.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
    
    function WindowObject:SetActiveTab(tabName)
        -- ... (Active Tab Logic)
        local theme = Themes[WindowObject.Theme]
        if self.ActiveTab then
            self.ActiveTab.Content.Visible = false
            self.ActiveTab.Button.BackgroundColor3 = theme.Accent
            self.ActiveTab.Button.TextColor3 = theme.Text
        end
        local newTab = self.Tabs[tabName]
        if newTab then
            self.ActiveTab = newTab
            newTab.Content.Visible = true
            newTab.Button.BackgroundColor3 = theme.Highlight
            newTab.Button.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    
    function WindowObject:ApplyTheme(newThemeName)
        self.Theme = newThemeName
        ApplyTheme(Window, newThemeName)
        if MinimizedIcon then MinimizedIcon.BackgroundColor3 = Themes[newThemeName].Highlight end
    end
    
    ApplyTheme(Window, themeName)
    
    return WindowObject
end

local ComponentPrototypes = {}

-- Helper function to inject components into a Section
local function InjectSectionComponents(section, windowObject)
    
    local theme = Themes[windowObject.Theme]
    local parentFrame = section.ContentFrame

    function section:Paragraph(options)
        local frame = Instance.new("Frame")
        frame.AutomaticSize = Enum.AutomaticSize.Y
        frame.Size = UDim2.new(1, 0, 0, 60)
        frame.BackgroundColor3 = theme.Accent
        frame.CornerRadius = UDim.new(0, 6)
        frame.Parent = parentFrame

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Text = options.Title
        titleLabel.Size = UDim2.new(1, -10, 0, 18)
        titleLabel.Position = UDim2.new(0, 5, 0, 3)
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.BackgroundTransparency = 1
        titleLabel.Font = Enum.Font.SourceSansBold
        titleLabel.TextSize = 15
        titleLabel.TextColor3 = theme.Text
        titleLabel.Parent = frame

        local contentLabel = Instance.new("TextLabel")
        contentLabel.Text = options.Content
        contentLabel.Size = UDim2.new(1, -10, 1, -25)
        contentLabel.Position = UDim2.new(0, 5, 0, 25)
        contentLabel.TextWrapped = true
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.TextYAlignment = Enum.TextYAlignment.Top
        contentLabel.BackgroundTransparency = 1
        contentLabel.Font = Enum.Font.SourceSans
        contentLabel.TextSize = 13
        contentLabel.TextColor3 = theme.Text:Lerp(Color3.new(1,1,1), 0.2)
        contentLabel.Parent = frame
    end

    function section:Button(options)
        local button = Instance.new("TextButton")
        button.Name = "AccentButton"
        button.Text = options.Title
        button.Size = UDim2.new(1, 0, 0, 30)
        button.CornerRadius = UDim.new(0, 6)
        button.Font = Enum.Font.SourceSansBold
        button.TextSize = 16
        button.BackgroundColor3 = theme.Highlight
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Parent = parentFrame
        
        button.MouseButton1Click:Connect(function()
            if options.Callback then options.Callback() end
        end)
    end

    function section:Toggle(options)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 45)
        frame.BackgroundTransparency = 1
        frame.Parent = parentFrame
        
        local titleLabel = Instance.new("TextLabel")
        titleLabel.Text = options.Title
        titleLabel.Size = UDim2.new(1, -50, 0, 20)
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.BackgroundTransparency = 1
        titleLabel.Font = Enum.Font.SourceSansBold
        titleLabel.TextSize = 14
        titleLabel.TextColor3 = theme.Text
        titleLabel.Parent = frame

        local contentLabel = Instance.new("TextLabel")
        contentLabel.Text = options.Content
        contentLabel.Size = UDim2.new(1, -50, 0, 15)
        contentLabel.Position = UDim2.new(0, 0, 0, 20)
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.BackgroundTransparency = 1
        contentLabel.Font = Enum.Font.SourceSans
        contentLabel.TextSize = 12
        contentLabel.TextColor3 = theme.Text:Lerp(Color3.new(1,1,1), 0.2)
        contentLabel.Parent = frame

        local configKey = options.ConfigKey or options.Title:gsub("%s+", "") -- Internal key, if not provided
        windowObject.Config[configKey] = options.Value -- Initialize or use provided value

        local button = Instance.new("TextButton")
        button.Name = "Toggle"
        button.Size = UDim2.fromOffset(40, 20)
        button.Position = UDim2.new(1, -40, 0.5, -10)
        button.CornerRadius = UDim.new(1, 0)
        button.Parent = frame
        
        local slider = Instance.new("Frame")
        slider.Name = "Slider"
        slider.Size = UDim2.fromOffset(16, 16)
        slider.CornerRadius = UDim.new(1, 0)
        slider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        slider.Parent = button
        
        local function UpdateToggle(isEnabled)
            if isEnabled then
                button.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                TweenService:Create(slider, TweenInfo.new(0.15), { Position = UDim2.new(1, -18, 0.5, -8) }):Play()
            else
                button.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
                TweenService:Create(slider, TweenInfo.new(0.15), { Position = UDim2.new(0, 2, 0.5, -8) }):Play()
            end
            if options.Callback then options.Callback(isEnabled) end
        end

        UpdateToggle(windowObject.Config[configKey])

        button.MouseButton1Click:Connect(function()
            local newState = not windowObject.Config[configKey]
            windowObject.Config[configKey] = newState
            UpdateToggle(newState)
        end)
    end
    
    function section:Slider(options)
        local valueData = options.Value or { Min = 0, Max = 100, Default = 50 }
        local configKey = options.ConfigKey or options.Title:gsub("%s+", "")
        windowObject.Config[configKey] = valueData.Default

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 55)
        frame.BackgroundTransparency = 1
        frame.Parent = parentFrame
        
        local labelText = Instance.new("TextLabel")
        labelText.Text = options.Title .. " (" .. windowObject.Config[configKey] .. ")"
        labelText.Size = UDim2.new(1, 0, 0.4, 0)
        labelText.TextXAlignment = Enum.TextXAlignment.Left
        labelText.BackgroundTransparency = 1
        labelText.Font = Enum.Font.SourceSans
        labelText.TextSize = 14
        labelText.TextColor3 = theme.Text
        labelText.Parent = frame

        local contentLabel = Instance.new("TextLabel")
        contentLabel.Text = options.Content or ""
        contentLabel.Size = UDim2.new(1, 0, 0, 12)
        contentLabel.Position = UDim2.new(0, 0, 0, 18)
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.BackgroundTransparency = 1
        contentLabel.Font = Enum.Font.SourceSans
        contentLabel.TextSize = 11
        contentLabel.TextColor3 = theme.Text:Lerp(Color3.new(1,1,1), 0.3)
        contentLabel.Parent = frame
        
        local sliderFrame = Instance.new("Frame")
        sliderFrame.Size = UDim2.new(1, 0, 0.3, 0)
        sliderFrame.Position = UDim2.new(0, 0, 0.7, 0)
        sliderFrame.BackgroundColor3 = theme.Accent
        sliderFrame.CornerRadius = UDim.new(0, 4)
        sliderFrame.Parent = frame

        local thumb = Instance.new("TextButton")
        thumb.Name = "Thumb"
        thumb.Text = ""
        thumb.Size = UDim2.fromOffset(10, 20)
        thumb.BackgroundColor3 = theme.Highlight
        thumb.CornerRadius = UDim.new(1, 0)
        thumb.Parent = sliderFrame

        local isDraggingSlider = false
        local step = options.Step or 1

        local function UpdateSlider(pos)
            local minVal, maxVal = valueData.Min, valueData.Max
            local range = maxVal - minVal
            local normalizedX = math.min(1, math.max(0, (pos - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X))
            
            local value = minVal + normalizedX * range
            value = math.round(value / step) * step -- Apply step constraint
            value = math.min(maxVal, math.max(minVal, value)) -- Final clamp

            windowObject.Config[configKey] = value
            labelText.Text = options.Title .. " (" .. value .. ")"
            
            local finalNormalizedX = (value - minVal) / range
            thumb.Position = UDim2.new(finalNormalizedX, -5, 0, 0)
            
            if options.Callback then options.Callback(value) end
        end
        
        -- Initial position setting
        UpdateSlider(sliderFrame.AbsolutePosition.X + (windowObject.Config[configKey] - valueData.Min) / (valueData.Max - valueData.Min) * sliderFrame.AbsoluteSize.X)

        thumb.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDraggingSlider = true end end)
        UserInputService.InputChanged:Connect(function(input) if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then UpdateSlider(input.Position.X) end end)
        UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDraggingSlider = false end end)
    end
    
    function section:Input(options)
        local configKey = options.ConfigKey or options.Title:gsub("%s+", "")
        windowObject.Config[configKey] = options.Default or ""

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 60)
        frame.BackgroundTransparency = 1
        frame.Parent = parentFrame
        
        local labelText = Instance.new("TextLabel")
        labelText.Text = options.Title
        labelText.Size = UDim2.new(1, 0, 0.3, 0)
        labelText.TextXAlignment = Enum.TextXAlignment.Left
        labelText.BackgroundTransparency = 1
        labelText.Font = Enum.Font.SourceSans
        labelText.TextSize = 14
        labelText.TextColor3 = theme.Text
        labelText.Parent = frame

        local contentLabel = Instance.new("TextLabel")
        contentLabel.Text = options.Content or ""
        contentLabel.Size = UDim2.new(1, 0, 0, 12)
        contentLabel.Position = UDim2.new(0, 0, 0, 18)
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.BackgroundTransparency = 1
        contentLabel.Font = Enum.Font.SourceSans
        contentLabel.TextSize = 11
        contentLabel.TextColor3 = theme.Text:Lerp(Color3.new(1,1,1), 0.3)
        contentLabel.Parent = frame
        
        local textBox = Instance.new("TextBox")
        textBox.Name = "InputBox"
        textBox.Text = windowObject.Config[configKey]
        textBox.PlaceholderText = options.Placeholder or "Enter value..."
        textBox.Size = UDim2.new(1, 0, 0.45, 0)
        textBox.Position = UDim2.new(0, 0, 0.55, 0)
        textBox.CornerRadius = UDim.new(0, 6)
        textBox.BackgroundColor3 = theme.Accent
        textBox.TextColor3 = theme.Text
        textBox.TextSize = 16
        textBox.Font = Enum.Font.SourceSans
        textBox.Parent = frame
        
        textBox.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                local value = textBox.Text
                if options.Numeric then
                    value = tonumber(value)
                    if not value then
                        print("Error: Input must be numeric.")
                        textBox.Text = tostring(windowObject.Config[configKey]) -- Revert on error
                        return
                    end
                end
                windowObject.Config[configKey] = value
                if options.Callback then options.Callback(value) end
            end
        end)
    end
    
    function section:Dropdown(options)
        local configKey = options.ConfigKey or options.Title:gsub("%s+", "")
        windowObject.Config[configKey] = options.Value -- Value can be string or table of selected items

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 50)
        frame.BackgroundTransparency = 1
        frame.Parent = parentFrame
        
        local labelText = Instance.new("TextLabel")
        labelText.Text = options.Title
        labelText.Size = UDim2.new(1, 0, 0.4, 0)
        labelText.TextXAlignment = Enum.TextXAlignment.Left
        labelText.BackgroundTransparency = 1
        labelText.Font = Enum.Font.SourceSans
        labelText.TextSize = 14
        labelText.TextColor3 = theme.Text
        labelText.Parent = frame
        
        local dropDownButton = Instance.new("TextButton")
        dropDownButton.Name = "DropdownButton"
        
        local function GetDropdownText(value)
            if options.Multi and type(value) == "table" then
                local count = #value
                return count > 0 and ("Selected (" .. count .. ")") or "Select Options"
            elseif type(value) == "string" then
                return value
            else
                return "Select Option"
            end
        end

        dropDownButton.Text = GetDropdownText(windowObject.Config[configKey]) .. " " .. IconMap.sliders
        dropDownButton.Size = UDim2.new(1, 0, 0.6, 0)
        dropDownButton.Position = UDim2.new(0, 0, 0.4, 0)
        dropDownButton.CornerRadius = UDim.new(0, 6)
        dropDownButton.BackgroundColor3 = theme.Accent
        dropDownButton.TextColor3 = theme.Text
        dropDownButton.TextSize = 16
        dropDownButton.Font = Enum.Font.SourceSansSemibold
        dropDownButton.Parent = frame
        
        -- Simplified logic for demonstration: Cycles through values if not Multi, prints a message if Multi
        dropDownButton.MouseButton1Click:Connect(function()
            if options.Multi then
                -- In a real library, this would open an overlay menu for multi-selection.
                print("Multi-Dropdown clicked: Opening selection menu for:", table.concat(options.Values, ", "))
                print("Current selection is:", table.concat(windowObject.Config[configKey], ", "))
                -- For simulation, we'll toggle the first item in the list
                local firstValue = options.Values[1]
                local currentSelection = windowObject.Config[configKey]
                local isSelected = false
                for _, v in ipairs(currentSelection) do
                    if v == firstValue then isSelected = true break end
                end
                if isSelected then
                    -- Remove
                    for i, v in ipairs(currentSelection) do
                        if v == firstValue then table.remove(currentSelection, i) break end
                    end
                else
                    -- Add
                    table.insert(currentSelection, firstValue)
                end
                windowObject.Config[configKey] = currentSelection
            else
                -- Single-select cycle
                local current = windowObject.Config[configKey]
                local index = 0
                for i, v in ipairs(options.Values) do if v == current then index = i end end
                local newIndex = (index % #options.Values) + 1
                local newValue = options.Values[newIndex]
                windowObject.Config[configKey] = newValue
            end
            
            dropDownButton.Text = GetDropdownText(windowObject.Config[configKey]) .. " " .. IconMap.sliders
            if options.Callback then options.Callback(windowObject.Config[configKey]) end
        end)
    end
end

function EnemyLIB:Tab(options)
    local tabTitle = options.Title or "New Tab"
    local iconChar = IconMap[options.Icon] or IconMap.filetext
    
    local TabButton = Instance.new("TextButton")
    TabButton.Name = "TabButton"
    TabButton.Text = iconChar .. " " .. tabTitle
    TabButton.Size = UDim2.new(1, 0, 0, 30)
    TabButton.CornerRadius = UDim.new(0, 6)
    TabButton.TextSize = 16
    TabButton.Font = Enum.Font.SourceSansSemibold
    TabButton.Parent = self.Sidebar

    local TabContent = Instance.new("Frame")
    TabContent.Name = tabTitle .. "Content"
    TabContent.Size = UDim2.new(1, 0, 1, 0)
    TabContent.BackgroundTransparency = 1
    TabContent.Visible = false
    TabContent.Parent = self.ContentFrame

    local ComponentLayout = Instance.new("UIListLayout")
    ComponentLayout.Name = "ComponentLayout"
    ComponentLayout.Padding = UDim.new(0, 10)
    ComponentLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    ComponentLayout.Parent = TabContent

    local tabObject = { Title = tabTitle, Button = TabButton, Content = TabContent, Parent = self }
    self.Tabs[tabTitle] = tabObject
    
    TabButton.MouseButton1Click:Connect(function() self:SetActiveTab(tabTitle) end)
    if not self.ActiveTab then self:SetActiveTab(tabTitle) end

    -- Tab API methods
    local TabMethods = {
        WindowObject = self,
        
        Section = function(self, options)
            local theme = Themes[self.WindowObject.Theme]
            
            local frame = Instance.new("Frame")
            frame.Name = "Section_" .. options.Title
            frame.Size = UDim2.new(1, 0, 0, 30)
            frame.AutomaticSize = Enum.AutomaticSize.Y
            frame.BackgroundTransparency = 1
            frame.Parent = TabContent -- Add the outer frame to the tab content
            
            local titleLabel = Instance.new("TextLabel")
            titleLabel.Text = options.Icon and (IconMap[options.Icon] .. " " .. options.Title) or options.Title
            titleLabel.Size = UDim2.new(1, 0, 0, 20)
            titleLabel.TextXAlignment = Enum.TextXAlignment.Left
            titleLabel.BackgroundTransparency = 1
            titleLabel.TextColor3 = theme.Highlight
            titleLabel.Font = Enum.Font.SourceSansBold
            titleLabel.TextSize = 16
            titleLabel.Parent = frame
            
            local contentFrame = Instance.new("Frame")
            contentFrame.Name = options.Title .. "Content"
            contentFrame.Size = UDim2.new(1, 0, 1, -20)
            contentFrame.Position = UDim2.new(0, 0, 0, 20)
            contentFrame.BackgroundTransparency = 1
            contentFrame.Parent = frame
            
            local contentLayout = Instance.new("UIListLayout")
            contentLayout.Padding = UDim.new(0, 5)
            contentLayout.Parent = contentFrame
            
            local SectionMethods = {}
            SectionMethods.ContentFrame = contentFrame
            SectionMethods.WindowObject = self.WindowObject
            
            InjectSectionComponents(SectionMethods, self.WindowObject) -- Inject component methods
            
            return SectionMethods
        end
    }
    
    -- Helper to allow components to be added directly to the tab (if section is omitted)
    local DirectSection = { ContentFrame = TabContent, WindowObject = self }
    InjectSectionComponents(DirectSection, self)
    TabMethods.Paragraph = DirectSection.Paragraph
    TabMethods.Button = DirectSection.Button
    TabMethods.Toggle = DirectSection.Toggle
    TabMethods.Input = DirectSection.Input
    TabMethods.Dropdown = DirectSection.Dropdown
    TabMethods.Slider = DirectSection.Slider
    
    return TabMethods
end
