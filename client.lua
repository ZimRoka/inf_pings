local blips = {}

local function notify(title, description, kind)
    -- inf_lib is expected to expose the ox-style lib.notify API.
    lib.notify({ title = title, description = description, type = kind or 'inform', duration = 10000 })
end

local colorNames = {
    [0] = 'Black', [1] = 'Graphite', [3] = 'Dark Silver', [4] = 'Silver',
    [5] = 'Blue Silver', [12] = 'Matte Black', [27] = 'Red', [28] = 'Red',
    [38] = 'Orange', [42] = 'Yellow', [49] = 'Dark Green', [55] = 'Green',
    [64] = 'Blue', [70] = 'Blue', [73] = 'Blue', [88] = 'Yellow',
    [111] = 'White', [112] = 'White', [120] = 'Chrome'
}

local function getVehicleInfo(ped)
    if not IsPedInAnyVehicle(ped, false) then return 'On Foot', 'N/A' end
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 then return 'On Foot', 'N/A' end
    local model = GetEntityModel(vehicle)
    local displayKey = GetDisplayNameFromVehicleModel(model)
    local label = GetLabelText(displayKey)
    if not label or label == '' or label == 'NULL' then label = displayKey end
    if not label or label == '' or label == 'CARNOTFOUND' then label = 'Unknown Vehicle' end

    local primary, secondary = GetVehicleColours(vehicle)
    local primaryName = colorNames[primary] or ('Color ' .. tostring(primary))
    local secondaryName = colorNames[secondary] or ('Color ' .. tostring(secondary))
    local color = primaryName
    if primary ~= secondary then color = primaryName .. ' / ' .. secondaryName end
    return label, color
end

RegisterNetEvent('inf_pings:client:collect', function(id, requestNumber)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local street = GetStreetNameFromHashKey(streetHash)
    if not street or street == '' then street = 'Unknown Street' end
    local zone = GetNameOfZone(coords.x, coords.y, coords.z)
    local area = GetLabelText(zone)
    if not area or area == '' or area == 'NULL' then area = zone or 'Unknown Area' end
    local vehicle, color = getVehicleInfo(ped)
    TriggerServerEvent('inf_pings:server:snapshot', id, requestNumber, {
        street = street, area = area, vehicle = vehicle, color = color
    })
end)

RegisterNetEvent('inf_pings:client:update', function(owner, command, data)
    local alert = Config.Alerts[command]
    if not alert then return end
    if blips[owner] and DoesBlipExist(blips[owner]) then
        RemoveBlip(blips[owner])
    end
    local blip = AddBlipForCoord(data.x, data.y, data.z)
    SetBlipSprite(blip, alert.sprite)
    SetBlipColour(blip, alert.color)
    SetBlipScale(blip, Config.BlipScale)
    SetBlipAsShortRange(blip, false)
    if Config.BlipFlash then SetBlipFlashes(blip, true) end
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(alert.title .. ' - Last Known Sighting')
    EndTextCommandSetBlipName(blip)
    blips[owner] = blip

    local prisonerLine = (command == 'pdtransport' and data.prisoner) and ('Prisoner: %s\n'):format(data.prisoner) or ''
    notify(alert.title,
        prisonerLine .. ('LAST KNOWN SIGHTING\nLocation: %s, %s\nVehicle: %s\nColor: %s\nNext update in 5 minutes'):format(
            data.street, data.area, data.vehicle, data.color), 'inform')
end)

RegisterNetEvent('inf_pings:client:remove', function(owner)
    if blips[owner] and DoesBlipExist(blips[owner]) then
        RemoveBlip(blips[owner])
    end
    blips[owner] = nil
end)

RegisterNetEvent('inf_pings:client:status', function(message)
    notify('INF Pings', message, 'inform')
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, blip in pairs(blips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
end)
