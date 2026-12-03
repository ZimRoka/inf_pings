-- Server-authoritative alert sessions and permissions.
local sessions = {}
local nextSessionId = 0

local function status(src, message)
    TriggerClientEvent('inf_pings:client:status', src, message)
end

local function endSession(src, reason)
    if not sessions[src] then return end
    sessions[src] = nil
    TriggerClientEvent('inf_pings:client:remove', -1, src)
    if reason then status(src, reason) end
end

local function requestSnapshot(src, session)
    if not GetPlayerName(src) then
        endSession(src)
        return
    end
    session.requestNumber = session.requestNumber + 1
    session.awaiting = session.requestNumber
    TriggerClientEvent('inf_pings:client:collect', src, session.id, session.requestNumber)
end

for command, alert in pairs(Config.Alerts) do
    RegisterCommand(command, function(src, args)
        if src == 0 then
            print(('[inf_pings] /%s is an in-game command.'):format(command))
            return
        end

        -- Stopping your own alert is always permitted, even if your role changed.
        local active = sessions[src]
        if active then
            if active.command == command then
                endSession(src, alert.title .. ' alert stopped.')
            else
                status(src, ('You already have a %s alert running. Stop it with /%s first.'):format(
                    Config.Alerts[active.command].title, active.command))
            end
            return
        end

        -- ACE permissions allow the resource to remain framework-independent.
        local ace = (command == 'pdtransport') and Config.TransportAce or Config.AdminAce
        if not IsPlayerAceAllowed(src, ace) then
            status(src, 'You do not have permission to use this command.')
            return
        end

        local prisoner = nil
        if command == 'pdtransport' then
            prisoner = table.concat(args, ' '):gsub('[%c]', ''):gsub('^%s+', ''):gsub('%s+$', '')
            if prisoner == '' then
                status(src, 'Usage: /pdtransport [prisoner name]')
                return
            end
            if #prisoner > 80 then
                status(src, 'Prisoner name must be 80 characters or fewer.')
                return
            end
        end

        nextSessionId = nextSessionId + 1
        local session = {
            id = nextSessionId,
            command = command,
            prisoner = prisoner,
            started = os.time(),
            lastRequest = os.time(),
            requestNumber = 0,
            awaiting = nil
        }
        sessions[src] = session
        status(src, ('%s started. Updates every 5 minutes for up to 1 hour. Use /%s to stop.'):format(alert.title, command))
        requestSnapshot(src, session)
    end, false)
end

RegisterNetEvent('inf_pings:server:snapshot', function(id, requestNumber, data)
    local src = source
    local session = sessions[src]
    if not session or session.id ~= id or session.awaiting ~= requestNumber then return end
    session.awaiting = nil
    if type(data) ~= 'table' or type(data.street) ~= 'string' or
        type(data.area) ~= 'string' or type(data.vehicle) ~= 'string' or
        type(data.color) ~= 'string' then return end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local coords = GetEntityCoords(ped)
    if not coords then return end
    local function clean(s)
        return s:sub(1, 80):gsub('[\r\n]', ' ')
    end
    TriggerClientEvent('inf_pings:client:update', -1, src, session.command, {
        x = coords.x, y = coords.y, z = coords.z,
        street = clean(data.street), area = clean(data.area),
        vehicle = clean(data.vehicle), color = clean(data.color),
        prisoner = session.prisoner
    })
end)

CreateThread(function()
    while true do
        Wait(1000)
        local now = os.time()
        for src, session in pairs(sessions) do
            if now - session.started >= Config.DurationSeconds then
                endSession(src, 'Your PD alert automatically ended after 1 hour.')
            elseif now - session.lastRequest >= Config.UpdateSeconds then
                session.lastRequest = now
                requestSnapshot(src, session)
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    endSession(source)
end)
