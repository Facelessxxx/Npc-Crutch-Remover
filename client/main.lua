local locationBlips = {}
local spawnedNPCs = {}

local function ShowNotification(msg, type)
    lib.notify({
        title = 'Crutch Remover',
        description = msg,
        type = type or 'info',
        position = 'top-right'
    })
end

local function CreateLocationBlips()
    for _, location in ipairs(Config.MedicLocations) do
        if location.blip and location.blip.enabled then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, location.blip.sprite)
            SetBlipColour(blip, location.blip.color)
            SetBlipScale(blip, location.blip.scale)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(location.blip.label)
            EndTextCommandSetBlipName(blip)
            table.insert(locationBlips, blip)
        end
    end
end

local function RemoveLocationBlips()
    for _, blip in ipairs(locationBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    locationBlips = {}
end

local function SpawnNPCs()
    for _, location in ipairs(Config.MedicLocations) do
        local model = GetHashKey(Config.NPCModel)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end

        local npc = CreatePed(0, model, location.coords.x, location.coords.y, location.coords.z - 1.0, location.coords.w, false, true)
        SetEntityInvincible(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        FreezeEntityPosition(npc, true)
        SetPedDiesWhenInjured(npc, false)
        SetPedCanPlayAmbientAnims(npc, true)
        SetPedCanRagdollFromPlayerImpact(npc, false)

        table.insert(spawnedNPCs, npc)
    end
end

local function DeleteNPCs()
    for _, npc in ipairs(spawnedNPCs) do
        if DoesEntityExist(npc) then
            DeleteEntity(npc)
        end
    end
    spawnedNPCs = {}
end

local function PlayRemovalAnimation(npc)
    local dict = Config.Animation.dict
    local anim = Config.Animation.anim

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end

    TaskPlayAnim(npc, dict, anim, 8.0, -8.0, Config.Animation.duration, 1, 0, false, false, false)

    local success = lib.progressBar({
        duration = Config.Animation.duration,
        label = 'Removing crutch...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true
        }
    })

    ClearPedTasks(npc)
    return success
end

local function RemoveCrutch()
    local playerId = GetPlayerServerId(PlayerId())

    if GetResourceState('wasabi_crutch') ~= 'missing' then
        pcall(function()
            exports.wasabi_crutch:RemoveCrutch(playerId)
        end)
    end

    if GetResourceState('ak47_crutch') ~= 'missing' then
        TriggerServerEvent('ak47_crutch:remove', playerId)
    end

    if GetResourceState('ak47_qb_crutch') ~= 'missing' then
        TriggerServerEvent('ak47_crutch:remove', playerId)
    end
end

local function AttemptCrutchRemoval(npc)
    local price = Config.ChargeMoney and Config.RemovalPrice or 0

    if Config.ChargeMoney and price > 0 then
        local canAfford = lib.callback.await('fearx-crutchremover:canAfford', false, price)
        if not canAfford then
            ShowNotification(string.format(Config.Notifications.notEnoughMoney, price), 'error')
            return
        end
    end

    local success = PlayRemovalAnimation(npc)

    if not success then
        ShowNotification(Config.Notifications.cancelled, 'error')
        return
    end

    if Config.ChargeMoney and price > 0 then
        local charged = lib.callback.await('fearx-crutchremover:chargeMoney', false, price)
        if not charged then
            ShowNotification(string.format(Config.Notifications.notEnoughMoney, price), 'error')
            return
        end
    end

    RemoveCrutch()
    ShowNotification(Config.Notifications.success .. (price > 0 and ' (-$' .. price .. ')' or ''), 'success')
end

CreateThread(function()
    Wait(1000)
    CreateLocationBlips()
    SpawnNPCs()

    for i, npc in ipairs(spawnedNPCs) do
        exports.ox_target:addLocalEntity(npc, {
            {
                name = 'remove_crutch_' .. i,
                icon = 'fas fa-crutch',
                label = Config.ChargeMoney and ('Remove Crutch ($' .. Config.RemovalPrice .. ')') or 'Remove Crutch',
                onSelect = function(data)
                    AttemptCrutchRemoval(data.entity)
                end
            }
        })
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    RemoveLocationBlips()
    DeleteNPCs()
end)
