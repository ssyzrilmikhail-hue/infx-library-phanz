local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Library = {}
local Window = {}
Window.__index = Window

local function make(class, parent, props)
    local obj = Instance.new(class)
    for key, value in pairs(props or {}) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", obj, {
        CornerRadius = UDim.new(0, radius)
    })
end

local function stroke(obj, color)
    make("UIStroke", obj, {
        Color = color,
        Thickness = 1,
        Transparency = 0.2
    })
end

local function animate(obj, props)
    TweenService:Create(
        obj,
        TweenInfo.new(0.15),
        props
    ):Play()
end

local function text(parent, value, pos, size, fontSize, color)
    return make("TextLabel", parent, {
        BackgroundTransparency = 1,
        Position = pos,
        Size = size,
        Text = value,
        TextColor3 = color,
        TextSize = fontSize,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    })
end

function Library:CreateWindow(options)
    options = options or {}

    local theme = {
        Background = Color3.fromRGB(17, 19, 25),
        Sidebar = Color3.fromRGB(23, 26, 34),
        Card = Color3.fromRGB(32, 36, 46),
        Accent = Color3.fromRGB(64, 140, 255),
        Text = Color3.fromRGB(245, 247, 255),
        Muted = Color3.fromRGB(155, 165, 185)
    }

    for key, value in pairs(options.Theme or {}) do
        theme[key] = value
    end

    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("INFX_Neo")
    if old then old:Destroy() end

    local self = setmetatable({
        Theme = theme,
        Tabs = {},
        Connections = {}
    }, Window)

    local gui = make("ScreenGui", playerGui, {
        Name = "INFX_Neo",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    self.Gui = gui

    local main = make("Frame", gui, {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(560, 330),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0
    })
    round(main, 12)
    stroke(main, theme.Accent)
    self.Main = main

    local scale = make("UIScale", main)
    local camera = workspace.CurrentCamera

    local function resize()
        if not camera then return end
        local view = camera.ViewportSize
        scale.Scale = math.min(
            1,
            (view.X - 16) / 560,
            (view.Y - 16) / 330
        )
    end
    resize()

    if camera then
        table.insert(self.Connections,
            camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
        )
    end

    local sidebar = make("Frame", main, {
        Position = UDim2.fromOffset(8, 46),
        Size = UDim2.new(0, 130, 1, -54),
        BackgroundColor3 = theme.Sidebar,
        BorderSizePixel = 0
    })
    round(sidebar, 8)

    local title = text(main, options.Title or "INFX HUB",
        UDim2.fromOffset(14, 5), UDim2.fromOffset(260, 36),
        19, theme.Text)
    title.Font = Enum.Font.GothamBold

    local close = make("TextButton", main, {
        Position = UDim2.new(1, -38, 0, 8),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = theme.Card,
        Text = "×",
        TextSize = 20,
        TextColor3 = theme.Text,
        BorderSizePixel = 0
    })
    round(close, 6)

    local content = make("Frame", main, {
        Position = UDim2.fromOffset(148, 46),
        Size = UDim2.new(1, -156, 1, -54),
        BackgroundTransparency = 1
    })
    self.Content = content

    self.PageTitle = text(content, "Home",
        UDim2.fromOffset(8, 0), UDim2.new(1, -16, 0, 30),
        18, theme.Text)
    self.PageTitle.Font = Enum.Font.GothamBold

    local tabList = make("Frame", sidebar, {
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.new(1, -12, 1, -12),
        BackgroundTransparency = 1
    })
    make("UIListLayout", tabList, {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
    self.TabList = tabList

    local open = make("TextButton", gui, {
        Name = "Reopen",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 60),
        Size = UDim2.fromOffset(48, 40),
        BackgroundColor3 = theme.Sidebar,
        Text = "INFX",
        TextColor3 = theme.Accent,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        Visible = false
    })
    round(open, 8)
    stroke(open, theme.Accent)

    close.Activated:Connect(function()
        main.Visible = false
        open.Visible = true
    end)
    open.Activated:Connect(function()
        main.Visible = true
        open.Visible = false
    end)

    -- Drag the window by its title bar.
    local drag = make("TextButton", main, {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -48, 0, 42),
        BackgroundTransparency = 1,
        Text = ""
    })

    local dragging, start, position, touch
    drag.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            start = input.Position
            position = main.Position
            touch = input
        end
    end)

    table.insert(self.Connections, UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input == touch or
            input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - start
            main.Position = UDim2.new(
                position.X.Scale, position.X.Offset + delta.X,
                position.Y.Scale, position.Y.Offset + delta.Y
            )
        end
    end))

    table.insert(self.Connections, UIS.InputEnded:Connect(function(input)
        if input == touch then dragging = false end
    end))

    return self
end

function Window:CreateTab(name)
    local theme = self.Theme
    local tab = {Count = 0}

    tab.Button = make("TextButton", self.TabList, {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = theme.Sidebar,
        Text = name,
        TextColor3 = theme.Muted,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        LayoutOrder = #self.Tabs + 1,
        BorderSizePixel = 0
    })
    round(tab.Button, 6)

    tab.Page = make("ScrollingFrame", self.Content, {
        Position = UDim2.fromOffset(0, 36),
        Size = UDim2.new(1, 0, 1, -36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        Visible = false
    })
    make("UIListLayout", tab.Page, {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder
    })

    table.insert(self.Tabs, tab)

    local function selectTab()
        for _, other in ipairs(self.Tabs) do
            other.Page.Visible = false
            animate(other.Button, {
                BackgroundColor3 = theme.Sidebar,
                TextColor3 = theme.Muted
            })
        end
        tab.Page.Visible = true
        self.PageTitle.Text = name
        animate(tab.Button, {
            BackgroundColor3 = theme.Accent,
            TextColor3 = theme.Text
        })
    end

    tab.Button.Activated:Connect(selectTab)
    if #self.Tabs == 1 then selectTab() end

    function tab:CreateButton(config)
        self.Count += 1
        local button = make("TextButton", self.Page, {
            Size = UDim2.new(1, -6, 0, 36),
            BackgroundColor3 = theme.Card,
            Text = config.Name or "Button",
            TextColor3 = theme.Text,
            TextSize = 13,
            Font = Enum.Font.GothamMedium,
            BorderSizePixel = 0,
            LayoutOrder = self.Count
        })
        round(button, 7)
        button.Activated:Connect(function()
            animate(button, {BackgroundColor3 = theme.Accent})
            task.delay(0.15, function()
                if button.Parent then
                    animate(button, {BackgroundColor3 = theme.Card})
                end
            end)
            if config.Callback then task.spawn(config.Callback) end
        end)
        return button
    end

    function tab:CreateToggle(config)
        local enabled = config.Default == true
        local nameText = config.Name or "Toggle"
        local button = self:CreateButton({Name = nameText})

        local function refresh()
            button.Text = nameText .. (enabled and "  [ON]" or "  [OFF]")
            button.BackgroundColor3 = enabled and theme.Accent or theme.Card
        end
        refresh()
        button.Activated:Connect(function()
            enabled = not enabled
            refresh()
            if config.Callback then task.spawn(config.Callback, enabled) end
        end)
        return button
    end

    function tab:CreateLabel(value)
        self.Count += 1
        return make("TextLabel", self.Page, {
            Size = UDim2.new(1, -6, 0, 32),
            BackgroundTransparency = 1,
            Text = value,
            TextColor3 = theme.Muted,
            TextSize = 13,
            TextWrapped = true,
            LayoutOrder = self.Count
        })
    end

    return tab
end

function Window:Destroy()
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    self.Gui:Destroy()
end

return Library
