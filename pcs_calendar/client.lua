local RESOURCE_NAME = GetCurrentResourceName()
local isOpen = false

local function openCalendar()
    if isOpen then
        TriggerServerEvent('ls_advent:requestState', 'christmas')
        return
    end

    isOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ action = 'open' })
    TriggerServerEvent('ls_advent:requestState', 'christmas')
end

local function closeCalendar()
    if not isOpen then
        return
    end

    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

RegisterCommand(Config.Command, openCalendar, false)
RegisterKeyMapping(Config.Command, 'Los Santos eseménynaptár megnyitása', 'keyboard', Config.Key or 'F7')

RegisterNetEvent('ls_advent:sendState', function(state)
    SendNUIMessage({
        action = 'state',
        data = state
    })
end)

RegisterNUICallback('close', function(_, cb)
    closeCalendar()
    cb({ ok = true })
end)

RegisterNUICallback('openEvent', function(data, cb)
    local eventId = data and data.event or 'christmas'
    TriggerServerEvent('ls_advent:requestState', eventId)
    cb({ ok = true })
end)

RegisterNUICallback('claim', function(data, cb)
    local day = tonumber(data and data.day)
    local eventId = data and data.event or 'christmas'
    if day then
        TriggerServerEvent('ls_advent:claim', { event = eventId, day = day })
    end
    cb({ ok = true })
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == RESOURCE_NAME and isOpen then
        SetNuiFocus(false, false)
    end
end)