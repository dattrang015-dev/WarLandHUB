-- Devil Fruit auto-store handler

local ctx = ...
local Players = ctx.Services.Players
local ReplicatedStorage = ctx.Services.ReplicatedStorage
local LocalPlayer = Players.LocalPlayer
local State = ctx.Modules.State

local FruitModule = {}

function FruitModule.StoreAvailableFruits()
    local char = State.GetCharacter()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local commF = ReplicatedStorage:FindFirstChild("Remotes")
        and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
    if not commF then return end

    local containers = {}
    if backpack then table.insert(containers, backpack) end
    if char then table.insert(containers, char) end

    for _, container in ipairs(containers) do
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and string.find(string.lower(item.Name), "fruit") then
                pcall(function()
                    commF:InvokeServer("StoreFruit", item:GetAttribute("OriginalName") or item.Name, item)
                end)
            end
        end
    end
end

return FruitModule
