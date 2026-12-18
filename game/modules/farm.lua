-- Boss & Level/Mastery farming routines

local ctx = ...
local State = ctx.Modules.State
local Combat = ctx.Modules.Combat

local FarmModule = {}

local function findBoss(names)
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    for _, n in ipairs(names) do
        local boss = enemies:FindFirstChild(n)
        if boss then return boss end
    end
    return nil
end

function FarmModule.StepSwan()
    local boss = findBoss({ "Don Swan", "Swan" })
    local bHRP = boss and boss:FindFirstChild("HumanoidRootPart")
    local bHum = boss and boss:FindFirstChild("Humanoid")
    if bHRP and bHum and bHum.Health > 0 then
        State.Tween(bHRP.CFrame * CFrame.new(0, 12, 0))
        Combat.AttackNearestMob(80)
        return true
    end
    return false
end

function FarmModule.StepDarkbeard()
    local boss = findBoss({ "Darkbeard" })
    local bHRP = boss and boss:FindFirstChild("HumanoidRootPart")
    local bHum = boss and boss:FindFirstChild("Humanoid")
    if bHRP and bHum and bHum.Health > 0 then
        State.Tween(bHRP.CFrame * CFrame.new(0, 12, 0))
        Combat.AttackNearestMob(80)
        return true
    end
    return false
end

function FarmModule.StepLevelOrMastery()
    if State.Data.AutoMastery then
        Combat.EquipToolByType(State.Data.MasteryType)
    end

    local hrp = State.GetHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return false end

    local closestHRP, bestDist = nil, math.huge
    for _, mob in ipairs(enemies:GetChildren()) do
        local mHRP = mob:FindFirstChild("HumanoidRootPart")
        local hum = mob:FindFirstChild("Humanoid")
        if mHRP and hum and hum.Health > 0 then
            local d = (hrp.Position - mHRP.Position).Magnitude
            if d < bestDist then
                bestDist = d
                closestHRP = mHRP
            end
        end
    end

    if closestHRP then
        State.Tween(closestHRP.CFrame * CFrame.new(0, 10, 0))
        Combat.AttackNearestMob(70)
        return true
    end
    return false
end

return FarmModule
