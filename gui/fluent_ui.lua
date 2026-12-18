-- Fluent GUI for WarLandBlox (by [ud]VietNam Speed Race, Facebook removed)

local ctx = ...
local StateData = ctx.Modules.State.Data

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"))()

local Window = Fluent:CreateWindow({
    Title = "WarLandBlox",
    SubTitle = ctx.Version .. " by " .. ctx.Author,
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tabs = {
    Main = Window:AddTab({ Title = "Main", Icon = "home" }),
    Farm = Window:AddTab({ Title = "Auto Farm", Icon = "swords" }),
    Boss = Window:AddTab({ Title = "Boss & Raid", Icon = "skull" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" }),
    Info = Window:AddTab({ Title = "Info", Icon = "info" })
}

do
    Tabs.Main:AddParagraph({
        Title = "WarLandBlox Modular",
        Content = "Separated into game/ and gui/ modules so you can update each feature independently."
    })

    Tabs.Main:AddToggle("BringMobToggle", {
        Title = "Bring Mob",
        Default = StateData.BringMob,
        Callback = function(v) StateData.BringMob = v end
    })

    Tabs.Main:AddToggle("FastAttackToggle", {
        Title = "Fast Attack",
        Default = StateData.FastAttack,
        Callback = function(v) StateData.FastAttack = v end
    })

    Tabs.Main:AddSlider("TweenSpeedSlider", {
        Title = "Tween Speed",
        Default = StateData.TweenSpeed,
        Min = 100,
        Max = 450,
        Rounding = 0,
        Callback = function(v) StateData.TweenSpeed = v end
    })

    Tabs.Farm:AddToggle("AutoFarmLevelToggle", {
        Title = "Auto Farm Level / Nearest Mob",
        Default = StateData.AutoFarmLevel,
        Callback = function(v) StateData.AutoFarmLevel = v end
    })

    Tabs.Farm:AddToggle("AutoFarmSwanToggle", {
        Title = "Auto Farm Swan (Don Swan)",
        Default = StateData.AutoFarmSwan,
        Callback = function(v) StateData.AutoFarmSwan = v end
    })

    Tabs.Farm:AddDropdown("MasteryTypeDropdown", {
        Title = "Mastery Weapon Type",
        Values = { "Fruit", "Sword", "Melee" },
        Multi = false,
        Default = StateData.MasteryType,
        Callback = function(v) StateData.MasteryType = v end
    })

    Tabs.Farm:AddToggle("AutoMasteryToggle", {
        Title = "Auto Mastery",
        Default = StateData.AutoMastery,
        Callback = function(v) StateData.AutoMastery = v end
    })

    Tabs.Boss:AddToggle("AutoDarkbeardToggle", {
        Title = "Auto Darkbeard",
        Default = StateData.AutoDarkbeard,
        Callback = function(v) StateData.AutoDarkbeard = v end
    })

    Tabs.Boss:AddToggle("StoreFruitToggle", {
        Title = "Auto Store Fruit",
        Default = StateData.StoreFruit,
        Callback = function(v) StateData.StoreFruit = v end
    })

    Tabs.Info:AddButton({
        Title = "[ud]VietNam Speed Race",
        Description = "Discord",
        Callback = function()
            setclipboard(tostring("https://discord.gg/tenhub"))
        end
    })

    Tabs.Info:AddButton({
        Title = "[ud]VietNam Speed Race",
        Description = "Youtube",
        Callback = function()
            setclipboard(tostring("https://www.youtube.com/@udVietNamspeedrace"))
        end
    })

    Tabs.Info:AddParagraph({
        Title = "Nguoi Lam",
        Content = "[ud]VietNam Speed Race"
    })
end

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})
InterfaceManager:SetFolder("WarLandBlox")
InterfaceManager:SetFolder("WarLandBlox/bloxfruits")
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

Window:SelectTab(1)
SaveManager:LoadAutoloadConfig()

return {
    Window = Window,
    Tabs = Tabs
}
