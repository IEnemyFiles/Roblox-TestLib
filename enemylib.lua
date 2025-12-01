local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

-- Configuration Defaults
local DEFAULT_CONFIG = {
    Theme = "Dark",
    AntiAfk = false,
    Speed = 5,
    TargetName = "",
    FarmMode = "Mode A",
    AutoCollect = true,
    Cooldown = 50,
}

-- Initialize a mock global configuration state
local CurrentConfig = DEFAULT_CONFIG

local function LoadConfig()
    print("Simulating LoadConfig: Configuration loaded successfully (using defaults).")
    return table.clone(DEFAULT_CONFIG)
end

local function SaveConfig(config)
    print("\n--- SAVING CONFIGURATION TO EXECUTOR FOLDER ---")
    for k, v in pairs(config) do
        print(string.format("Config[%s]: %s", k, tostring(v)))
    end
    print("--- CONFIG SAVE COMPLETE ---\n")
end

-- Deep clone function for tables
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

-- Color Themes and Icon Mapping (defined as before)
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
    type = "🔤",
}

local function ApplyTheme(guiObject, themeName)
    local theme = Themes[themeName] or Themes["Dark"]
    -- (Theme application logic remains the same)
    if guiObject.Name == "Window" then
        guiObject.BackgroundColor3 = theme.Background
        guiObject.BorderColor3 = theme.Border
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

-- --- WINDOW CREATION ---

function EnemyLIB:CreateWindow(options)
    options = options or {}
    options.Title = options.Title or "EnemySagaHUB"
    options.Size = options.Size or UDim2.fromOffset(500, 450) -- Default size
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
    
    -- Main Window Dragging Logic (Header) (same as before)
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

    -- Header, Controls, and Content Layout creation (same as before)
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

    -- Content Frame Setup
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
    
    local SidebarPadding = Instance.new("UIPadding")
    SidebarPadding.PaddingBottom = UDim.new(0, 5)
    SidebarPadding.PaddingTop = UDim.new(0, 5)
    SidebarPadding.Parent = Sidebar

    local ContentFrame = Instance.new("Frame")
    ContentFrame.Size = UDim2.new(0.7, 0, 1, 0)
    ContentFrame.ClipsDescendants = true
    ContentFrame.Parent = ContentLayout
    
    local ContentList = Instance.new("UIListLayout")
    ContentList.Padding = UDim.new(0, 10)
    ContentList.Parent = ContentFrame

    local ContentPadding = Instance.new("UIPadding")
    ContentPadding.Padding = UDim.new(0, 10)
    ContentPadding.Parent = ContentFrame
    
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

    -- Minimize/Restore and Draggable Minimized Icon Logic
    local isMinimized = false
    local MinimizedIcon = nil
    
    local function ToggleMinimize()
        isMinimized = not isMinimized
        
        if isMinimized then
            TweenService:Create(Window, TweenInfo.new(0.2), {
                Size = UDim2.new(0.01, 0, 0.01, 0),
                BackgroundTransparency = 1
            }):Play()
            
            -- Create Mobile/Minimized Icon (Draggable)
            MinimizedIcon = Instance.new("TextButton")
            MinimizedIcon.Name = "MinimizedIcon"
            MinimizedIcon.Text = IconMap.menu
            MinimizedIcon.Size = UDim2.fromOffset(40, 40)
            MinimizedIcon.Position = UDim2.new(1, -50, 0, 50) -- Top Right Corner Default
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
            -- Restore animation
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
    CloseButton.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)
    
    function WindowObject:SetActiveTab(tabName)
        -- (Set active tab logic remains the same)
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
        if MinimizedIcon then
            MinimizedIcon.BackgroundColor3 = Themes[newThemeName].Highlight
        end
    end
    
    -- Component helpers (Paragraph, Button, Toggle, Slider, Input, Dropdown, Label, ThemeSelector)
    
    function EnemyLIB:Tab(options)
        -- (Tab and component definition logic is included below the CreateWindow function)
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

        local tabObject = { Title = tabTitle, Button = TabButton, Content = TabContent, Parent = WindowObject }
        self.Tabs[tabTitle] = tabObject
        TabButton.MouseButton1Click:Connect(function() self:SetActiveTab(tabTitle) end)
        if not self.ActiveTab then self:SetActiveTab(tabTitle) end

        -- Component Methods for the Tab
        local TabMethods = table_clone(tabObject)
        function TabMethods:AddComponent(component) component.Parent = TabContent end
        
        function TabMethods:Paragraph(text) 
            local frame = Instance.new("Frame")
            frame.AutomaticSize = Enum.AutomaticSize.Y
            frame.Size = UDim2.new(1, 0, 0, 40)
            frame.BackgroundColor3 = Themes[self.Parent.Theme].Accent
            frame.CornerRadius = UDim.new(0, 6)
            
            local label = Instance.new("TextLabel")
            label.Text = text
            label.Size = UDim2.new(1, -10, 1, -10)
            label.Position = UDim2.new(0.5, 0, 0.5, 0)
            label.AnchorPoint = Vector2.new(0.5, 0.5)
            label.BackgroundTransparency = 1
            label.TextWrapped = true
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextYAlignment = Enum.TextYAlignment.Top
            label.Font = Enum.Font.SourceSans
            label.TextSize = 14
            label.TextColor3 = Themes[self.Parent.Theme].Text
            label.Parent = frame
            self:AddComponent(frame)
        end
        
        function TabMethods:Button(text, icon, callback)
            local iconChar = IconMap[icon] or ""
            local button = Instance.new("TextButton")
            button.Name = "AccentButton"
            button.Text = iconChar .. " " .. text
            button.Size = UDim2.new(1, 0, 0, 30)
            button.CornerRadius = UDim.new(0, 6)
            button.Font = Enum.Font.SourceSansBold
            button.TextSize = 16
            button.Parent = TabContent
            button.MouseButton1Click:Connect(function() if callback then callback() end end)
            self:AddComponent(button)
        end
        
        function TabMethods:Toggle(label, configKey)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 0, 30)
            frame.BackgroundTransparency = 1
            frame.Parent = TabContent
            
            local labelText = Instance.new("TextLabel")
            labelText.Text = label
            labelText.Size = UDim2.new(1, -50, 1, 0)
            labelText.TextXAlignment = Enum.TextXAlignment.Left
            labelText.BackgroundTransparency = 1
            labelText.Font = Enum.Font.SourceSans
            labelText.TextSize = 14
            labelText.Parent = frame

            local button = Instance.new("TextButton")
            button.Name = "Toggle"
            button.Size = UDim2.fromOffset(40, 20)
            button.Position = UDim2.new(1, -40, 0, 5)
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
            end
            UpdateToggle(self.Parent.Config[configKey])
            button.MouseButton1Click:Connect(function()
                self.Parent.Config[configKey] = not self.Parent.Config[configKey]
                UpdateToggle(self.Parent.Config[configKey])
            end)
            self:AddComponent(frame)
        end
        
        function TabMethods:Slider(label, configKey, minVal, maxVal)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 0, 40)
            frame.BackgroundTransparency = 1
            frame.Parent = TabContent
            
            local labelText = Instance.new("TextLabel")
            labelText.Text = label .. " (" .. self.Parent.Config[configKey] .. ")"
            labelText.Size = UDim2.new(1, 0, 0.5, 0)
            labelText.TextXAlignment = Enum.TextXAlignment.Left
            labelText.BackgroundTransparency = 1
            labelText.Font = Enum.Font.SourceSans
            labelText.TextSize = 14
            labelText.Parent = frame
            
            local sliderFrame = Instance.new("Frame")
            sliderFrame.Size = UDim2.new(1, 0, 0.5, 0)
            sliderFrame.Position = UDim2.new(0, 0, 0.5, 0)
            sliderFrame.BackgroundColor3 = Themes[self.Parent.Theme].Accent
            sliderFrame.CornerRadius = UDim.new(0, 4)
            sliderFrame.Parent = frame

            local thumb = Instance.new("TextButton")
            thumb.Name = "Thumb"
            thumb.Text = ""
            thumb.Size = UDim2.fromOffset(10, 20)
            thumb.BackgroundColor3 = Themes[self.Parent.Theme].Highlight
            thumb.CornerRadius = UDim.new(1, 0)
            thumb.Parent = sliderFrame

            local function UpdateSlider(pos)
                local range = maxVal - minVal
                local normalizedX = math.min(1, math.max(0, (pos - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X))
                local value = math.round(minVal + normalizedX * range)
                self.Parent.Config[configKey] = value
                labelText.Text = label .. " (" .. value .. ")"
                thumb.Position = UDim2.new(normalizedX, -5, 0, 0)
            end
            UpdateSlider(sliderFrame.AbsolutePosition.X + (self.Parent.Config[configKey] - minVal) / (maxVal - minVal) * sliderFrame.AbsoluteSize.X)

            local isDraggingSlider = false
            thumb.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDraggingSlider = true end end)
            UserInputService.InputChanged:Connect(function(input) if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then UpdateSlider(input.Position.X) end end)
            UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then isDraggingSlider = false end end)
            self:AddComponent(frame)
        end
        
        function TabMethods:Dropdown(label, configKey, options)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 0, 50)
            frame.BackgroundTransparency = 1
            frame.Parent = TabContent
            
            local labelText = Instance.new("TextLabel")
            labelText.Text = label
            labelText.Size = UDim2.new(1, 0, 0.4, 0)
            labelText.TextXAlignment = Enum.TextXAlignment.Left
            labelText.BackgroundTransparency = 1
            labelText.Font = Enum.Font.SourceSans
            labelText.TextSize = 14
            labelText.Parent = frame
            
            local dropDownButton = Instance.new("TextButton")
            dropDownButton.Name = "DropdownButton"
            dropDownButton.Text = self.Parent.Config[configKey] .. " " .. IconMap.sliders
            dropDownButton.Size = UDim2.new(1, 0, 0.6, 0)
            dropDownButton.Position = UDim2.new(0, 0, 0.4, 0)
            dropDownButton.CornerRadius = UDim.new(0, 6)
            dropDownButton.BackgroundColor3 = Themes[self.Parent.Theme].Accent
            dropDownButton.TextColor3 = Themes[self.Parent.Theme].Text
            dropDownButton.TextSize = 16
            dropDownButton.Font = Enum.Font.SourceSansSemibold
            dropDownButton.Parent = frame
            
            dropDownButton.MouseButton1Click:Connect(function()
                local current = self.Parent.Config[configKey]
                local index = 0
                for i, v in ipairs(options) do if v == current then index = i end end
                local newIndex = (index % #options) + 1
                local newValue = options[newIndex]
                self.Parent.Config[configKey] = newValue
                dropDownButton.Text = newValue .. " " .. IconMap.sliders
            end)

            self:AddComponent(frame)
        end

        function TabMethods:Input(label, configKey)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, 0, 0, 50)
            frame.BackgroundTransparency = 1
            frame.Parent = TabContent
            
            local labelText = Instance.new("TextLabel")
            labelText.Text = label
            labelText.Size = UDim2.new(1, 0, 0.4, 0)
            labelText.TextXAlignment = Enum.TextXAlignment.Left
            labelText.BackgroundTransparency = 1
            labelText.Font = Enum.Font.SourceSans
            labelText.TextSize = 14
            labelText.Parent = frame
            
            local textBox = Instance.new("TextBox")
            textBox.Name = "InputBox"
            textBox.Text = self.Parent.Config[configKey] or ""
            textBox.PlaceholderText = "Enter value..."
            textBox.Size = UDim2.new(1, 0, 0.6, 0)
            textBox.Position = UDim2.new(0, 0, 0.4, 0)
            textBox.CornerRadius = UDim.new(0, 6)
            textBox.BackgroundColor3 = Themes[self.Parent.Theme].Accent
            textBox.TextColor3 = Themes[self.Parent.Theme].Text
            textBox.TextSize = 16
            textBox.Font = Enum.Font.SourceSans
            textBox.Parent = frame
            
            textBox.FocusLost:Connect(function(enterPressed)
                if enterPressed then self.Parent.Config[configKey] = textBox.Text end
            end)
            self:AddComponent(frame)
        end

        function TabMethods:Label(text)
            local label = Instance.new("TextLabel")
            label.Name = "Label"
            label.Text = text
            label.Size = UDim2.new(1, 0, 0, 20)
            label.BackgroundTransparency = 1
            label.TextColor3 = Themes[self.Parent.Theme].Highlight
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextSize = 12
            label.Font = Enum.Font.SourceSansBold
            label.Parent = TabContent
            self:AddComponent(label)
        end

        function TabMethods:ThemeSelector(configKey)
            local options = {"Dark", "Light"}
            self:Dropdown("UI Theme", configKey, options)
            local oldTheme = self.Parent.Config[configKey]
            RunService.Heartbeat:Connect(function()
                local currentTheme = self.Parent.Config[configKey]
                if currentTheme ~= oldTheme then
                    self.Parent:ApplyTheme(currentTheme)
                    oldTheme = currentTheme
                end
            end)
        end

        return TabMethods
    end
    
    -- Final Initialization
    ApplyTheme(Window, themeName)
    
    return WindowObject
end