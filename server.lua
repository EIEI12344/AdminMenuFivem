RegisterNetEvent('devTool:resAction', function(resName, action)
    if action == "restart" then ExecuteCommand("ensure " .. resName)
    elseif action == "start" then ExecuteCommand("start " .. resName)
    elseif action == "stop" then ExecuteCommand("stop " .. resName) end
end)

RegisterNetEvent('devTool:serverGiveWeapon', function(targetId, weapon)
    TriggerClientEvent('devTool:clientReceiveWeapon', targetId, weapon)
end)

RegisterNetEvent('devTool:serverRemoveWeapon', function(targetId)
    TriggerClientEvent('devTool:clientRemoveWeapon', targetId)
end)