local Library = {}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local DefaultTheme = {
    Background = Color3.fromRGB(15, 18, 28),
    Sidebar = Color3.fromRGB(21, 25, 38),
    Card = Color3.fromRGB(29, 34, 50),
    Accent = Color3.fromRGB(65, 145, 255),
    Text = Color3.fromRGB(240, 245, 255),
    Muted = Color3.fromRGB(155, 165, 185)
}

local function create(class, properties, parent)
    local object = Instance.new(class)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local function tween(object, properties)
    TweenService:Create(
        object,
        TweenInfo.new(0.15, Enum.EasingStyle.Quad),
        properties
    ):Play()
end

local function run(callback, ...)
    if type(callback) ~= "function" then return end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[infX Library] " .. tostring(err))
    end
end

function Library:CreateWindow(config)
    config = config or {}

    local theme = table.clone(DefaultTheme)
    for key, value in pairs(config.Theme or {}) do
        if theme[key] and typeof(value) == "Color3" then
            theme[key] = value
        end
    end

    local Window = {}
    local pages = {}
    local connections = {}
    local selected = nil
    local destroyed = false

    local player = Players.LocalPlayer
    local gui = create("ScreenGui", {
        Name = "infXLibrary",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, player:WaitForChild("PlayerGui"))

    local main = create("Frame", {
        Size = UDim2.fromOffset(350, 270),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        Active = true
    }, gui)

    round(main, 8)
    create("UIStroke", {
        Color = theme.Accent,
        Thickness = 2
    }, main)

    local scale = create("UIScale", {
        Scale = 1
    }, main)

    local function resize()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local size = camera.ViewportSize
        scale.Scale = math.max(0.1, math.min(
            1, (size.X - 16) / 350, (size.Y - 16) / 270
        ))
    end

    resize()

    local cameraConnection
    local function watchCamera()
        if cameraConnection then
            cameraConnection:Disconnect()
        end
        local camera = workspace.CurrentCamera
        if camera then
            cameraConnection = camera:GetPropertyChangedSignal(
                "ViewportSize"
            ):Connect(resize)
        end
        resize()
    end

    watchCamera()
    table.insert(connections,
        workspace:GetPropertyChangedSignal("CurrentCamera")
            :Connect(watchCamera)
    )

    local header = create("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = theme.Sidebar,
        BorderSizePixel = 0,
        Active = true
    }, main)
    round(header, 8)

    create("TextLabel", {
        Size = UDim2.new(1, -85, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = config.Title or "infX HUB",
        TextColor3 = theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, header)

    local function headerButton(label, x)
        local button = create("TextButton", {
            Size = UDim2.fromOffset(28, 26),
            Position = UDim2.new(1, x, 0, 5),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
            Text = label,
            TextColor3 = theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 16
        }, header)
        round(button, 5)
        return button
    end

    local minimize = headerButton("-", -64)
    local close = headerButton("X", -32)

    local sidebar = create("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 36),
        Size = UDim2.new(0, 100, 1, -36),
        BackgroundColor3 = theme.Sidebar,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new()
    }, main)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 5),
        PaddingRight = UDim.new(0, 5)
    }, sidebar)

    create("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, sidebar)

    local content = create("Frame", {
        Position = UDim2.fromOffset(105, 42),
        Size = UDim2.new(1, -111, 1, -48),
        BackgroundTransparency = 1
    }, main)

    local restore = create("TextButton", {
        Size = UDim2.fromOffset(46, 36),
        Position = UDim2.new(1, -56, 0, 12),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        Text = "infX",
        TextColor3 = theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        Visible = false
    }, gui)

    round(restore, 6)
    create("UIStroke", {
        Color = theme.Accent,
        Thickness = 2
    }, restore)

    minimize.Activated:Connect(function()
        main.Visible = false
        restore.Visible = true
    end)

    restore.Activated:Connect(function()
        main.Visible = true
        restore.Visible = false
    end)

    -- Drag the window using a mouse or touch.
    local dragInput, start, initial

    header.InputBegan:Connect(function(input)
        if dragInput then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
            start = input.Position
            initial = main.Position
        end
    end)

    table.insert(connections, UIS.InputChanged:Connect(function(input)
        if not dragInput then return end
        if input == dragInput
            or (dragInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            main.Position = UDim2.new(
                initial.X.Scale, initial.X.Offset + delta.X,
                initial.Y.Scale, initial.Y.Offset + delta.Y
            )
        end
    end))

    table.insert(connections, UIS.InputEnded:Connect(function(input)
        if input == dragInput then
            dragInput = nil
        end
    end))

    function Window:Destroy()
        if destroyed then return end
        destroyed = true
        if cameraConnection then cameraConnection:Disconnect() end
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        gui:Destroy()
    end

    close.Activated:Connect(function()
        Window:Destroy()
    end)

    function Window:Notify(message)
        if destroyed then return end
        local notification = create("TextLabel", {
            Size = UDim2.fromOffset(230, 36),
            Position = UDim2.new(0.5, -115, 1, -45),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
            Text = tostring(message),
            TextColor3 = theme.Text,
            TextWrapped = true,
            TextSize = 13,
            Font = Enum.Font.GothamMedium,
            ZIndex = 10
        }, gui)

        round(notification, 6)
        create("UIStroke", {
            Color = theme.Accent,
            Thickness = 1
        }, notification)

        task.delay(2.5, function()
            notification:Destroy()
        end)
    end

    function Window:CreateTab(name)
        local Tab = {}

        local tabButton = create("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
            Text = tostring(name),
            TextColor3 = theme.Text,
            TextSize = 12,
            Font = Enum.Font.GothamMedium,
            LayoutOrder = #pages + 1
        }, sidebar)
        round(tabButton, 5)

        local page = create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = theme.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Visible = false
        }, content)

        create("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, page)

        local function selectTab()
            for _, item in ipairs(pages) do
                item.page.Visible = false
                item.button.BackgroundColor3 = theme.Card
            end
            page.Visible = true
            tabButton.BackgroundColor3 = theme.Accent
            selected = tabButton
        end

        table.insert(pages, {
            page = page,
            button = tabButton
        })

        tabButton.Activated:Connect(selectTab)
        if not selected then selectTab() end

        local order = 0

        local function makeButton(name)
            order = order + 1
            local button = create("TextButton", {
                Size = UDim2.new(1, -4, 0, 34),
                BackgroundColor3 = theme.Card,
                BorderSizePixel = 0,
                Text = tostring(name),
                TextColor3 = theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                TextWrapped = true,
                LayoutOrder = order
            }, page)
            round(button, 5)
            return button
        end

        function Tab:CreateButton(cfg)
            cfg = cfg or {}
            local button = makeButton(cfg.Name or "Button")

            button.Activated:Connect(function()
                tween(button, {BackgroundColor3 = theme.Accent})
                task.delay(0.18, function()
                    if button.Parent then
                        tween(button, {BackgroundColor3 = theme.Card})
                    end
                end)
                run(cfg.Callback)
            end)

            return button
        end

        function Tab:CreateToggle(cfg)
            cfg = cfg or {}
            local enabled = cfg.Default == true
            local name = cfg.Name or "Toggle"
            local button = makeButton(name)

            local function update()
                button.Text = name .. (enabled and "  [ON]" or "  [OFF]")
                tween(button, {
                    BackgroundColor3 = enabled and theme.Accent or theme.Card
                })
            end

            update()
            button.Activated:Connect(function()
                enabled = not enabled
                update()
                run(cfg.Callback, enabled)
            end)

            return button
        end

        return Tab
    end

    return Window
end

return Library
