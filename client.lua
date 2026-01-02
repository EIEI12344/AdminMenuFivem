local isMenuOpen = false

function ToggleUI(bool)
    isMenuOpen = bool
    SetNuiFocus(bool, bool)
    SendNUIMessage({ action = "toggleUI", status = bool })
end

RegisterKeyMapping('openDevTool', 'Open Puppeteer Menu', 'keyboard', 'F5')
RegisterCommand('openDevTool', function() ToggleUI(not isMenuOpen) end)
RegisterNUICallback('close', function(data, cb) ToggleUI(false); cb('ok') end)

-- [Executor]
RegisterNUICallback('executeLua', function(data, cb)
    if data.code and data.code ~= "" then
        local fn, err = load(data.code)
        if fn then pcall(fn) else print("^1[Executor Error]:^7 " .. tostring(err)) end
    end
    cb('ok')
end)

-- [txAdmin Style Revive]
RegisterNUICallback('reviveSelf', function(data, cb)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    NetworkResurrectPlayer(coords.x, coords.y, coords.z + 0.5, GetEntityHeading(ped), true, false)
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    ClearPedTasksImmediately(ped)
    cb('ok')
end)

-- [Model Changer]
RegisterNUICallback('changeModel', function(data, cb)
    local model = GetHashKey(data.model)
    if IsModelValid(model) then
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end
        SetPlayerModel(PlayerId(), model)
        SetModelAsNoLongerNeeded(model)
    end
    cb('ok')
end)

-- [Weapon Control]
RegisterNUICallback('giveWeapon', function(data, cb)
    TriggerServerEvent('devTool:serverGiveWeapon', tonumber(data.playerId), data.weapon)
    cb('ok')
end)

RegisterNUICallback('unequipWeapon', function(data, cb)
    TriggerServerEvent('devTool:serverRemoveWeapon', tonumber(data.playerId))
    cb('ok')
end)

-- [Trigger Dumper - Formatted for Execute]
local originalTrigger = TriggerServerEvent
TriggerServerEvent = function(name, ...)
    local args = {...}
    local argsString = json.encode(args)
    -- แปลง format ให้พร้อม Execute เช่น TriggerServerEvent("name", arg1, arg2)
    local formattedLog = string.format('TriggerServerEvent("%s", %s)', name, argsString:sub(2, #argsString-1))
    
    SendNUIMessage({ 
        action = "logEvent", 
        formatted = formattedLog 
    })
    originalTrigger(name, ...)
end

-- [Receive Events]
RegisterNetEvent('devTool:clientReceiveWeapon')
AddEventHandler('devTool:clientReceiveWeapon', function(w)
    GiveWeaponToPed(PlayerPedId(), GetHashKey(w), 999, false, true)
end)

RegisterNetEvent('devTool:clientRemoveWeapon')
AddEventHandler('devTool:clientRemoveWeapon', function()
    RemoveAllPedWeapons(PlayerPedId(), true)
end)

RegisterNUICallback('getPlayers', function(data, cb)
    local p = {}
    for _, i in ipairs(GetActivePlayers()) do
        table.insert(p, { id = GetPlayerServerId(i), name = GetPlayerName(i) })
    end
    cb(p)
end)