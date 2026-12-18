-- Main execution loop for WarLandBlox game modules

local ctx = ...
local StateData = ctx.Modules.State.Data
local Farm = ctx.Modules.Farm
local Fruit = ctx.Modules.Fruit

task.spawn(function()
    while task.wait(StateData.LoopInterval or 0.25) do
        if StateData.StoreFruit then
            Fruit.StoreAvailableFruits()
        end

        if StateData.AutoFarmSwan then
            Farm.StepSwan()
        elseif StateData.AutoDarkbeard then
            Farm.StepDarkbeard()
        elseif StateData.AutoFarmLevel or StateData.AutoMastery then
            Farm.StepLevelOrMastery()
        end
    end
end)
