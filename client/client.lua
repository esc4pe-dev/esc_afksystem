local ESX = exports["es_extended"]:getSharedObject()
local isAFK = false
local afkStartTime = 0
local OriginalTriggerEvent = TriggerEvent
local afkRewards = { money = 0, items = {} }

RegisterCommand("afk", function()
    local ped = PlayerPedId()

    if IsPedInAnyVehicle(ped, false) then
        TriggerEvent('esx:showNotification', "❌ Tu ne peux pas te mettre en AFK dans un véhicule.")
        return
    end

    isAFK = not isAFK
    if isAFK then
        afkStartTime = GetGameTimer()
        SetEntityAlpha(ped, 150, false)
        SetEntityCollision(ped, false, false)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)

        afkRewards = { money = 0, items = {} }

        TriggerServerEvent("afk:setBucket", 999)

        TriggerEvent = function(eventName, ...)
            if isAFK and eventName == 'esx_status:remove' then
                local args = { ... }
                local name = args[1]
                if name == 'hunger' or name == 'thirst' then
                    return
                end
            end
            return OriginalTriggerEvent(eventName, ...)
        end

        TriggerServerEvent("afk:setAFK", true)
    else
        ResetAFK()
    end
end, false)

function ResetAFK()
    isAFK = false
    local ped = PlayerPedId()

    ResetEntityAlpha(ped)
    SetEntityCollision(ped, true, true)
    FreezeEntityPosition(ped, false)

    CreateThread(function()
        Wait(500)
        SetEntityInvincible(ped, false)
    end)

    TriggerServerEvent("afk:setBucket", 0)

    TriggerEvent = OriginalTriggerEvent

    TriggerServerEvent("afk:setAFK", false)
end

CreateThread(function()
    while true do
        Wait(0)
        if isAFK then
            local elapsed = math.floor((GetGameTimer() - afkStartTime) / 1000)
            local minutes = math.floor(elapsed / 60)
            local seconds = elapsed % 60
            local text = string.format("AFK depuis %02d:%02d\nAppuie sur CLIQUE DROIT DE LA SOURIS ou SUPPR pour quitter l'AFK", minutes, seconds)

            ShowAFKText(text)

            if IsPauseMenuActive() then SetPauseMenuActive(false) end

            DisableAllControlActions(0)
            EnableControlAction(0, 177, true)

            if IsControlJustPressed(0, 200) or IsControlJustPressed(0, 177) then
                ResetAFK()
                TriggerEvent('esx:showNotification', "🟢 Tu as quitté le mode AFK.")
            end
        end
    end
end)

function ShowAFKText(text)
    SetTextFont(4)
    SetTextScale(0.6, 0.6)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    SetTextOutline()
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(0.5, 0.45)

    local rewardMinutes = math.max(1, math.floor((Config.RewardInterval or 600) / 60))
    local topText = "🎁 Récompense toutes les " .. rewardMinutes .. " minute(s)"
    local rewardsLine = {}

    if afkRewards.money > 0 then
        table.insert(rewardsLine, "$" .. afkRewards.money)
    end

    for itemName, qty in pairs(afkRewards.items) do
        table.insert(rewardsLine, itemName .. " x" .. qty)
    end

    if #rewardsLine > 0 then
        topText = topText .. "\nTu as gagné : " .. table.concat(rewardsLine, ", ")
    end

    SetTextFont(0)
    SetTextScale(0.4, 0.4)
    SetTextColour(255, 255, 255, 200)
    SetTextOutline()
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(topText)
    DrawText(0.5, 0.05)
end

RegisterNetEvent('afk:addReward', function(type, value)
    if type == "money" then
        afkRewards.money = afkRewards.money + value
    elseif type == "item" then
        afkRewards.items[value] = (afkRewards.items[value] or 0) + 1
    end
end)
