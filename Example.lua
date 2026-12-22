local repo = "https://raw.githubusercontent.com/ssyzrilmikhail-hue/infx-library-phanz/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()

local Window = Library:CreateWindow({
    Title = "infX HUB",
    Subtitle = "Mobile control panel",

    Theme = {
        Background = Color3.fromRGB(12, 12, 18),
        Panel = Color3.fromRGB(20, 20, 30),
        Panel2 = Color3.fromRGB(27, 27, 40),
        Accent = Color3.fromRGB(75, 130, 255),
        Border = Color3.fromRGB(45, 75, 150),
        Text = Color3.fromRGB(245, 245, 250),
        Muted = Color3.fromRGB(150, 150, 165)
    }
})

local Home = Window:CreateTab("Home", "⌂")
local Settings = Window:CreateTab("Settings", "⚙")
local Config = Window:CreateTab("Config", "▣")
local Features = Window:CreateTab("Features", "★")
local Profile = Window:CreateTab("Profile", "●")
local About = Window:CreateTab("About", "?")

Home:CreateLabel("Welcome to infX HUB")

Home:CreateButton({
    Name = "Test Button",
    Callback = function()
        Window:Notify("Button clicked!")
    end
})

Settings:CreateToggle({
    Name = "Test Toggle",
    Default = false,
    Callback = function(value)
        Window:Notify(value and "Enabled" or "Disabled")
    end
})

About:CreateLabel("infX HUB - Mobile UI")
