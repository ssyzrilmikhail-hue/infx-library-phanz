-- infX HUB | Reusable UI Library
-- Original implementation based on the infX layout
-- File: Library.lua

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Library = {}
Library.__index = Library

local DEFAULT_THEME = {
    Background = Color3.fromRGB(12, 12, 18),
    Panel = Color3.fromRGB(20, 20, 30),
    Panel2 = Color3.fromRGB(27, 27, 40),
    Accent = Color3.fromRGB(75, 130, 255),
    Border = Color3.fromRGB(45, 75, 150),
    Text = Color3.fromRGB(245, 245, 250),
    Muted = Color3.fromRGB(150, 150, 165)
}

local function create(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function corner(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local function stroke(object, color, thickness)
    create("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = 0.15
    }, object)
end

local function tween(object, properties)
    TweenService:Create(
        object,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad),
        properties
    ):Play()
end

function Library:CreateWindow(options)
    options = options or {}

    local theme = table.clone(DEFAULT_THEME)

    for key, value in pairs(options.Theme or {}) do
        theme[key] = value
    end

    local self = setmetatable({}, Library)

    self.Theme = theme
    self.Pages = {}
    self.Connections = {}
    self.Destroyed = false

    local old = PlayerGui:FindFirstChild("infX_HUB")
    if old then
        old:Destroy()
    end

    local gui = create("ScreenGui", {
        Name = "infX_HUB",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, PlayerGui)

    self.Gui = gui

    local main = create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(600, 410),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0
    }, gui)

    corner(main, 14)
    stroke(main, theme.Accent, 1.5)

    self.Main = main

    local scale = create("UIScale", {}, main)

    local function updateScale()
        local camera = workspace.CurrentCamera
        if not camera then return end

        local viewport = camera.ViewportSize

        scale.Scale = math.clamp(
            math.min(
                (viewport.X - 65) / 600,
                (viewport.Y - 20) / 410
            ),
            0.4,
            1
        )
    end

    updateScale()

    if workspace.CurrentCamera then
        table.insert(self.Connections,
            workspace.CurrentCamera:GetPropertyChangedSignal(
                "ViewportSize"
            ):Connect(updateScale)
        )
    end

    -- Floating sidebar

    local sidebar = create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 62, 1, 0),
        Position = UDim2.fromOffset(-74, 0),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0
    }, main)

    corner(sidebar, 14)
    stroke(sidebar, theme.Border)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7)
    }, sidebar)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7)
    }, sidebar)

    self.Sidebar = sidebar

    -- Header

    local function label(parent, value, position, size, fontSize, color)
        return create("TextLabel", {
            Text = value,
            Position = position,
            Size = size,
            BackgroundTransparency = 1,
            TextColor3 = color or theme.Text,
            Font = Enum.Font.Gotham,
            TextSize = fontSize,
            TextXAlignment = Enum.TextXAlignment.Left
        }, parent)
    end

    local title = label(
        main,
        options.Title or "infX HUB",
        UDim2.fromOffset(15, 8),
        UDim2.new(1, -70, 0, 28),
        22
    )

    title.Font = Enum.Font.GothamBold

    label(
        main,
        options.Subtitle or "Mobile control panel",
        UDim2.fromOffset(15, 36),
        UDim2.new(1, -70, 0, 18),
        12,
        theme.Muted
    )

    local close = create("TextButton", {
        Name = "Close",
        Size = UDim2.fromOffset(36, 36),
        Position = UDim2.new(1, -48, 0, 12),
        BackgroundColor3 = theme.Panel2,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = theme.Text,
        TextSize = 23,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, main)

    corner(close, 10)

    -- Profile card

    local profile = create("Frame", {
        Name = "ProfileCard",
        Size = UDim2.new(1, -30, 0, 65),
        Position = UDim2.fromOffset(15, 62),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0
    }, main)

    corner(profile, 11)
    stroke(profile, theme.Border)

    local avatar = create("ImageLabel", {
        Size = UDim2.fromOffset(48, 48),
        Position = UDim2.fromOffset(9, 8),
        BackgroundColor3 = theme.Panel2,
        BorderSizePixel = 0
    }, profile)

    corner(avatar, 24)

    task.spawn(function()
        local success, image = pcall(function()
            return Players:GetUserThumbnailAsync(
                Player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)

        if success and avatar.Parent then
            avatar.Image = image
        end
    end)

    local display = label(
        profile,
        Player.DisplayName,
        UDim2.fromOffset(68, 8),
        UDim2.new(1, -78, 0, 25),
        17
    )

    display.Font = Enum.Font.GothamBold

    label(
        profile,
        "@" .. Player.Name .. "  ·  ID: " .. Player.UserId,
        UDim2.fromOffset(68, 33),
        UDim2.new(1, -78, 0, 20),
        11,
        theme.Muted
    )

    -- Page header

    self.PageTitle = label(
        main, "Home",
        UDim2.fromOffset(15, 136),
        UDim2.new(1, -30, 0, 25),
        18
    )

    self.PageTitle.Font = Enum.Font.GothamBold

    self.PageDescription = label(
        main, "",
        UDim2.fromOffset(15, 163),
        UDim2.new(1, -30, 0, 20),
        12,
        theme.Muted
    )

    self.Container = create("Frame", {
        Name = "Pages",
        Size = UDim2.new(1, -30, 1, -198),
        Position = UDim2.fromOffset(15, 188),
        BackgroundTransparency = 1,
        ClipsDescendants = true
    }, main)

    -- Reopen button

    local reopen = create("TextButton", {
        Name = "Reopen",
        Size = UDim2.fromOffset(48, 48),
        Position = UDim2.new(1, -58, 0, 80),
        BackgroundColor3 = theme.Panel,
        TextColor3 = theme.Accent,
        Text = "X",
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        Visible = false
    }, gui)

    corner(reopen, 12)
    stroke(reopen, theme.Accent)

    close.Activated:Connect(function()
        main.Visible = false
        reopen.Visible = true
    end)

    reopen.Activated:Connect(function()
        main.Visible = true
        reopen.Visible = false
    end)

    -- Drag the window using the header

    local dragArea = create("TextButton", {
        Name = "DragArea",
        Size = UDim2.new(1, -65, 0, 52),
        Position = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5
    }, main)

    local dragging = false
    local dragStart
    local startPosition
    local dragInput

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then

            dragging = true
            dragInput = input
            dragStart = input.Position
            startPosition = main.Position
        end
    end)

    table.insert(self.Connections,
        UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end

            local mouseMove =
                input.UserInputType == Enum.UserInputType.MouseMovement

            if input == dragInput or mouseMove then
                local delta = input.Position - dragStart

                main.Position = UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )
            end
        end)
    )

    table.insert(self.Connections,
        UserInputService.InputEnded:Connect(function(input)
            if input == dragInput then
                dragging = false
                dragInput = nil
            end
        end)
    )

    return self
end

function Library:CreateTab(name, icon, description)
    local theme = self.Theme
    local window = self

    local tab = {}
    tab.Name = name
    tab.Description = description or ("About " .. name)

    local button = create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        Text = icon or string.sub(name, 1, 1),
        TextColor3 = theme.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        AutoButtonColor = false,
        LayoutOrder = #self.Pages + 1
    }, self.Sidebar)

    corner(button, 9)

    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false
    }, self.Container)

    corner(page, 11)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15)
    }, page)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8)
    }, page)

    tab.Page = page
    tab.Button = button
    tab.Count = 0

    table.insert(self.Pages, tab)

    function tab:Select()
        for _, other in ipairs(window.Pages) do
            other.Page.Visible = false
            other.Button.BackgroundColor3 = theme.Panel
            other.Button.TextColor3 = theme.Muted
        end

        page.Visible = true
        window.PageTitle.Text = name
        window.PageDescription.Text = self.Description

        tween(button, {
            BackgroundColor3 = theme.Panel2,
            TextColor3 = theme.Accent
        })
    end

    button.Activated:Connect(function()
        tab:Select()
    end)

    if #self.Pages == 1 then
        tab:Select()
    end

    function tab:CreateLabel(text)
        self.Count += 1

        local label = create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = theme.Text,
            Font = Enum.Font.Gotham,
            TextSize = 14,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = self.Count
        }, page)

        return label
    end

    function tab:CreateButton(config)
        self.Count += 1

        local control = create("TextButton", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = theme.Panel2,
            BorderSizePixel = 0,
            Text = config.Name or "Button",
            TextColor3 = theme.Text,
            TextSize = 14,
            Font = Enum.Font.Gotham,
            AutoButtonColor = false,
            LayoutOrder = self.Count
        }, page)

        corner(control, 9)

        control.Activated:Connect(function()
            control.BackgroundColor3 = theme.Accent

            tween(control, {
                BackgroundColor3 = theme.Panel2
            })

            if config.Callback then
                task.spawn(config.Callback)
            end
        end)

        return control
    end

    function tab:CreateToggle(config)
        local enabled = config.Default == true
        local nameText = config.Name or "Toggle"

        self.Count += 1

        local control = create("TextButton", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = theme.Panel2,
            BorderSizePixel = 0,
            TextColor3 = theme.Text,
            TextSize = 14,
            Font = Enum.Font.Gotham,
            AutoButtonColor = false,
            LayoutOrder = self.Count
        }, page)

        corner(control, 9)

        local function refresh()
            control.Text = nameText ..
                (enabled and "  [ON]" or "  [OFF]")

            control.TextColor3 =
                enabled and theme.Accent or theme.Text
        end

        refresh()

        control.Activated:Connect(function()
            enabled = not enabled
            refresh()

            if config.Callback then
                task.spawn(config.Callback, enabled)
            end
        end)

        return control
    end

    return tab
end

function Library:Notify(message)
    if self.Destroyed then return end

    local theme = self.Theme

    local notification = create("TextLabel", {
        Name = "Notification",
        Size = UDim2.fromOffset(240, 42),
        Position = UDim2.new(1, -250, 1, -55),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        Text = tostring(message),
        TextColor3 = theme.Text,
        TextSize = 13,
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        ZIndex = 10
    }, self.Gui)

    corner(notification, 9)
    stroke(notification, theme.Accent)

    task.delay(2.5, function()
        if notification.Parent then
            notification:Destroy()
        end
    end)
end

function Library:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true

    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end

    self.Gui:Destroy()
end

return Library
