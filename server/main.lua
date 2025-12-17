local ESX = nil
local QBCore = nil
local Framework = nil

CreateThread(function()
    if GetResourceState('es_extended') ~= 'missing' then
        ESX = exports['es_extended']:getSharedObject()
        Framework = 'esx'
        print('^2[FearX-NpcCrutchRemover]^7 Detected ESX Framework')
    elseif GetResourceState('qb-core') ~= 'missing' then
        QBCore = exports['qb-core']:GetCoreObject()
        Framework = 'qb'
        print('^2[FearX-NpcCrutchRemover]^7 Detected QBCore Framework')
    else
        print('^1[FearX-NpcCrutchRemover]^7 No framework detected!')
    end
end)

local function GetPlayerMoney(source, account)
    if Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            if account == 'cash' then
                local oxMoney = exports.ox_inventory:Search(source, 'count', 'money')
                if oxMoney and oxMoney > 0 then
                    return oxMoney
                end
                return xPlayer.getMoney()
            else
                return xPlayer.getAccount('bank').money
            end
        end
    elseif Framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            return Player.PlayerData.money[account] or 0
        end
    end
    return 0
end

local function RemovePlayerMoney(source, amount, account)
    if Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            if account == 'cash' then
                local oxMoney = exports.ox_inventory:Search(source, 'count', 'money')
                if oxMoney and oxMoney >= amount then
                    exports.ox_inventory:RemoveItem(source, 'money', amount)
                    return true
                elseif xPlayer.getMoney() >= amount then
                    xPlayer.removeMoney(amount)
                    return true
                end
            else
                if xPlayer.getAccount('bank').money >= amount then
                    xPlayer.removeAccountMoney('bank', amount)
                    return true
                end
            end
        end
    elseif Framework == 'qb' then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            if Player.PlayerData.money[account] >= amount then
                Player.Functions.RemoveMoney(account, amount)
                return true
            end
        end
    end
    return false
end

lib.callback.register('fearx-crutchremover:canAfford', function(source, price)
    local money = GetPlayerMoney(source, Config.MoneyAccount)
    return money >= price
end)

lib.callback.register('fearx-crutchremover:chargeMoney', function(source, price)
    local success = RemovePlayerMoney(source, price, Config.MoneyAccount)
    return success
end)
