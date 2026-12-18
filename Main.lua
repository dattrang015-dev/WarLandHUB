-- Main.lua - Standalone Entry Point for WarLandBlox Modular
-- Author: [ud]VietNam Speed Race (Facebook removed)

local Config = {
    BasePath = "WarLandBlox_Main_v3",
    BaseUrl = "", -- Optional: set raw GitHub/CDN base URL if hosting remotely, e.g. "https://raw.githubusercontent.com/user/repo/main/WarLandBlox_Main_v3/"
    ForceRemote = false,
    Debug = false
}

local function readLocal(relPath)
    if type(isfile) == "function" and type(readfile) == "function" then
        local candidates = {
            relPath,
            Config.BasePath .. "/" .. relPath,
            "workspace/" .. relPath,
            "workspace/" .. Config.BasePath .. "/" .. relPath
        }
        for _, p in ipairs(candidates) do
            local ok, exists = pcall(isfile, p)
            if ok and exists then
                local rOk, content = pcall(readfile, p)
                if rOk and type(content) == "string" then
                    return content
                end
            end
        end
    end
    return nil
end

local function fetchRemote(relPath)
    if Config.BaseUrl == "" then return nil end
    local url = Config.BaseUrl
    if string.sub(url, -1) ~= "/" then
        url = url .. "/"
    end
    url = url .. relPath
    local ok, res = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(res) == "string" and #res > 0 then
        return res
    end
    return nil
end

local function loadModule(relPath, sharedCtx)
    local src = nil
    if not Config.ForceRemote then
        src = readLocal(relPath)
    end
    if not src then
        src = fetchRemote(relPath)
    end
    assert(src, "[Main.lua] Could not load module: " .. tostring(relPath))

    local chunk, err = loadstring(src, "@" .. relPath)
    assert(chunk, "[Main.lua] Syntax error in " .. tostring(relPath) .. ": " .. tostring(err))
    return chunk(sharedCtx)
end

local ctx = {
    Version = "v2.3-main",
    Author = "[ud]VietNam Speed Race",
    Services = {
        Players = game:GetService("Players"),
        TweenService = game:GetService("TweenService"),
        ReplicatedStorage = game:GetService("ReplicatedStorage"),
        RunService = game:GetService("RunService")
    },
    Modules = {}
}

ctx.Modules.State = loadModule("game/modules/state.lua", ctx)
ctx.Modules.Combat = loadModule("game/modules/combat.lua", ctx)
ctx.Modules.Farm = loadModule("game/modules/farm.lua", ctx)
ctx.Modules.Fruit = loadModule("game/modules/fruit.lua", ctx)

local ui = loadModule("gui/fluent_ui.lua", ctx)
ctx.Modules.UI = ui

loadModule("game/loop.lua", ctx)

return ctx
