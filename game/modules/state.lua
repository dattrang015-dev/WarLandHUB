-- State & character/tween helpers for WarLandBlox

local ctx = ...
local Players = ctx.Services.Players
local TweenService = ctx.Services.TweenService
local LocalPlayer = Players.LocalPlayer

local StateModule = {
    Data = {
        AutoFarmLevel = false,
        AutoFarmSwan = false,
        AutoMastery = false,
        MasteryType = "Fruit",
        AutoDarkbeard = false,
        StoreFruit = false,
        BringMob = true,
        FastAttack = true,
        TweenSpeed = 280,
        LoopInterval = 0.25
    }
}

function StateModule.GetCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

function StateModule.GetHRP()
    local char = StateModule.GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

function StateModule.Tween(targetCFrame)
    local hrp = StateModule.GetHRP()
    if not hrp or not targetCFrame then return end
    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    local speed = math.max(tonumber(StateModule.Data.TweenSpeed) or 280, 50)
    local duration = math.clamp(dist / speed, 0.05, 8)
    local tween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = targetCFrame }
    )
    tween:Play()
    return tween
end

return StateModule
