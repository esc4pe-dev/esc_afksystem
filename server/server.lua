ESX = exports["es_extended"]:getSharedObject()
local afkPlayers = {}

RegisterServerEvent("afk:setAFK")
AddEventHandler("afk:setAFK", function(state)
    local src = source
    if state then
        afkPlayers[src] = {
            startTime  = os.time(),
            lastHeal   = os.time(),
            lastReward = os.time()
        }
    else
        afkPlayers[src] = nil
    end
end)

CreateThread(function()
    while true do
        Wait(30 * 1000) 
        local now = os.time()
        for src, data in pairs(afkPlayers) do
            if Config.AFKHeal and (now - data.lastHeal) >= (Config.AFKHealInterval or 300) then
                TriggerClientEvent('esx_basicneeds:healPlayer', src)
                TriggerClientEvent('esx:showNotification', src, "❤️ Tu as été soigné automatiquement pendant l'AFK.")
                data.lastHeal = now
            end

            if (now - data.lastReward) >= (Config.RewardInterval or 1200) then
                if Config.RewardType == "money" then
                    local xPlayer = ESX.GetPlayerFromId(src)
                    if xPlayer then
                        xPlayer.addMoney(Config.RewardAmount or 0)
                        TriggerClientEvent('esx:showNotification', src, ("🎁 Tu as reçu $%s pour ton temps AFK."):format(Config.RewardAmount or 0))
                        TriggerClientEvent('afk:addReward', src, "money", Config.RewardAmount or 0)
                    end
                elseif Config.RewardType == "item" then
                    exports.ox_inventory:AddItem(src, Config.ItemName, 1)
                    TriggerClientEvent('esx:showNotification', src, "🎁 Tu as reçu un(e) "..tostring(Config.ItemName).." pour ton temps AFK.")
                    TriggerClientEvent('afk:addReward', src, "item", tostring(Config.ItemName))
                end
                data.lastReward = now
            end
        end
    end
end)

AddEventHandler("playerDropped", function()
    afkPlayers[source] = nil
end)

AddEventHandler("esx:playerLoaded", function(playerId)
    afkPlayers[playerId] = nil
end)

RegisterServerEvent("afk:setBucket")
AddEventHandler("afk:setBucket", function(bucket)
    SetPlayerRoutingBucket(source, bucket or 0)
end)
