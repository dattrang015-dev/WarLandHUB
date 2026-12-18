-- Combat, weapon equipping & mob bringing helpers

local ctx = ...
local Players = ctx.Services.Players
local ReplicatedStorage = ctx.Services.ReplicatedStorage
local LocalPlayer = Players.LocalPlayer
local State = ctx.Modules.State

local CombatModule = {}

function CombatModule.EquipToolByType(toolType)
    local char = State.GetCharacter()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char or not backpack then return end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") then
            if (toolType == "Fruit" and tool.ToolTip == "Blox Fruit")
                or (toolType == "Sword" and tool.ToolTip == "Sword")
                or (toolType == "Melee" and tool.ToolTip == "Melee") then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:EquipTool(tool)
                end
                return tool
            end
        end
    end
end

function CombatModule.AttackNearestMob(maxDist)
    local hrp = State.GetHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end

    local radius = maxDist or 65
    local net = ReplicatedStorage:FindFirstChild("Modules")
        and ReplicatedStorage.Modules:FindFirstChild("Net")
    local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
    local regHit = net and net:FindFirstChild("RE/RegisterHit")

    for _, mob in ipairs(enemies:GetChildren()) do
        local mHRP = mob:FindFirstChild("HumanoidRootPart")
        local hum = mob:FindFirstChild("Humanoid")
        if mHRP and hum and hum.Health > 0 then
            local dist = (hrp.Position - mHRP.Position).Magnitude
            if dist <= radius then
                if State.Data.BringMob then
                    mHRP.CFrame = hrp.CFrame * CFrame.new(0, 0, -5)
                    mHRP.CanCollide = false
                    mHRP.Size = Vector3.new(45, 45, 45)
                end
                if State.Data.FastAttack then
                    if regAttack then pcall(function() regAttack:FireServer(0) end) end
                    if regHit then pcall(function() regHit:FireServer(mHRP, {}) end) end
                end
            end
        end
    end
end

return CombatModule
