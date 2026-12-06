local ESX = exports['es_extended']:getSharedObject()
local RESOURCE_NAME = GetCurrentResourceName()
local claims = {}

local function eventClock()
    local offsetHours = tonumber(Config.UtcOffsetHours) or 0
    return os.date('!*t', os.time() + (offsetHours * 3600))
end

local function eventYear(now)
    local configuredYear = tonumber(Config.SeasonYear) or 0
    if configuredYear > 0 then
        return math.floor(configuredYear)
    end
    return now.year
end

local function dayKey(year, day)
    return ('%04d-%02d'):format(year, day)
end

local function isLeapYear(year)
    return year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0)
end

local function daysInMonth(year, month)
    local days = { 31, isLeapYear(year) and 29 or 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    return days[month] or 31
end

local function addCalendarDays(date, delta)
    local result = { year = date.year, month = date.month, day = date.day }
    while delta > 0 do
        result.day = result.day + 1
        if result.day > daysInMonth(result.year, result.month) then
            result.day = 1
            result.month = result.month + 1
            if result.month > 12 then
                result.month = 1
                result.year = result.year + 1
            end
        end
        delta = delta - 1
    end
    while delta < 0 do
        result.day = result.day - 1
        if result.day < 1 then
            result.month = result.month - 1
            if result.month < 1 then
                result.month = 12
                result.year = result.year - 1
            end
            result.day = daysInMonth(result.year, result.month)
        end
        delta = delta + 1
    end
    return result
end

local function easterSunday(year)
    local a = year % 19
    local b = math.floor(year / 100)
    local c = year % 100
    local d = math.floor(b / 4)
    local e = b % 4
    local f = math.floor((b + 8) / 25)
    local g = math.floor((b - f + 1) / 3)
    local h = (19 * a + b - d - g + 15) % 30
    local i = math.floor(c / 4)
    local k = c % 4
    local l = (32 + 2 * e + 2 * i - h - k) % 7
    local m = math.floor((a + 11 * h + 22 * l) / 451)
    local value = h + l - 7 * m + 114
    return { year = year, month = math.floor(value / 31), day = (value % 31) + 1 }
end

local function eventWindow(eventId, year)
    local definition = Config.Events and Config.Events[eventId]
    if not definition then
        return nil, nil
    end

    local startDate
    if definition.easterOffset then
        startDate = addCalendarDays(easterSunday(year), definition.easterOffset)
    else
        startDate = { year = year, month = definition.startMonth, day = definition.startDay }
    end
    return startDate, addCalendarDays(startDate, definition.days - 1)
end

local function dateNumber(date)
    return date.year * 10000 + date.month * 100 + date.day
end

local function dayOfYear(date)
    local total = date.day
    for month = 1, date.month - 1 do
        total = total + daysInMonth(date.year, month)
    end
    return total
end

local function getEventStatus(eventId, now, year)
    local startDate, endDate = eventWindow(eventId, year)
    if not startDate or not endDate then
        return 'future', 0, nil, nil
    end

    if now.year < year then
        return 'future', 0, startDate, endDate
    elseif now.year > year then
        return 'ended', Config.Events[eventId].days, startDate, endDate
    end

    local todayNumber = dateNumber(now)
    if todayNumber < dateNumber(startDate) then
        return 'future', 0, startDate, endDate
    elseif todayNumber > dateNumber(endDate) then
        return 'ended', Config.Events[eventId].days, startDate, endDate
    end

    return 'open', dayOfYear(now) - dayOfYear(startDate) + 1, startDate, endDate
end

local function claimKey(eventId, year, day)
    if eventId == 'christmas' then
        return dayKey(year, day)
    end
    return eventId .. ':' .. dayKey(year, day)
end

local function formatDateRange(startDate, endDate)
    local months = { 'JAN', 'FEB', 'MÁRC', 'ÁPR', 'MÁJ', 'JÚN', 'JÚL', 'AUG', 'SZEPT', 'OKT', 'NOV', 'DEC' }
    if startDate.month == endDate.month then
        return ('%s %02d–%02d'):format(months[startDate.month], startDate.day, endDate.day)
    end
    return ('%s %02d — %s %02d'):format(months[startDate.month], startDate.day, months[endDate.month], endDate.day)
end
local function loadClaims()
    local raw = LoadResourceFile(RESOURCE_NAME, Config.StorageFile or 'claims.json')
    if not raw or raw == '' then
        claims = {}
        return
    end

    local ok, decoded = pcall(json.decode, raw)
    if ok and type(decoded) == 'table' then
        claims = decoded
    else
        claims = {}
        print(('[ls_advent] Could not read %s; starting with empty claim data.'):format(Config.StorageFile or 'claims.json'))
    end
end

local function saveClaims()
    local ok, encoded = pcall(json.encode, claims)
    if not ok then
        print('[ls_advent] Could not encode claim data.')
        return false
    end

    SaveResourceFile(RESOURCE_NAME, Config.StorageFile or 'claims.json', encoded, #encoded)
    return true
end

local function getIdentifier(source, xPlayer)
    if xPlayer and type(xPlayer.identifier) == 'string' and xPlayer.identifier ~= '' then
        return xPlayer.identifier
    end

    if GetPlayerIdentifierByType then
        local license = GetPlayerIdentifierByType(source, 'license')
        if license then
            return license
        end
    end

    return GetPlayerIdentifier(source, 0)
end

local function getPlayerClaims(identifier)
    if type(claims[identifier]) ~= 'table' then
        claims[identifier] = {}
    end
    return claims[identifier]
end

local function canUseEditor(xPlayer)
    if not xPlayer then
        return false
    end

    local groupName
    if type(xPlayer.getGroup) == 'function' then
        local ok, value = pcall(xPlayer.getGroup)
        if ok and type(value) == 'string' then
            groupName = value
        end
    end

    if (not groupName or groupName == '') and type(xPlayer.group) == 'string' then
        groupName = xPlayer.group
    end

    if type(groupName) ~= 'string' then
        return false
    end

    local groups = Config.EditorGroups or {}
    groupName = string.lower(groupName)
    for configuredGroup, allowed in pairs(groups) do
        if allowed == true and string.lower(tostring(configuredGroup)) == groupName then
            return true
        end
    end

    return false
end
local function publicReward(reward)
    if not reward then
        return nil
    end

    return {
        label = reward.label or 'Napi meglepetés',
        type = reward.type or 'cash',
        amount = tonumber(reward.amount) or 0,
        item = reward.item,
        model = reward.model
    }
end

local function buildState(source, toast, eventId)
    local now = eventClock()
    local year = eventYear(now)
    if type(eventId) ~= 'string' or not (Config.Events and Config.Events[eventId]) then
        eventId = 'christmas'
    end

    local definition = Config.Events[eventId]
    local seasonStatus, currentDay, startDate, endDate = getEventStatus(eventId, now, year)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = getIdentifier(source, xPlayer)
    local playerClaims = identifier and getPlayerClaims(identifier) or {}
    local rewardTable = (Config.EventRewards and Config.EventRewards[eventId]) or {}
    local dayList = {}
    local progress = 0
    local editorAllowed = canUseEditor(xPlayer)

    for day = 1, definition.days do
        local claimed = playerClaims[claimKey(eventId, year, day)] == true
        local status

        if claimed then
            status = 'claimed'
            progress = progress + 1
        elseif seasonStatus == 'open' and day <= currentDay then
            status = 'available'
        elseif seasonStatus == 'ended' then
            status = 'ended'
        else
            status = 'locked'
        end

        local entry = { day = day, status = status }
        local reward = rewardTable[day]
        if reward and (claimed or status == 'available') then
            entry.reward = publicReward(reward)
        end
        dayList[#dayList + 1] = entry
    end

    local eventStates = {}
    for id, event in pairs(Config.Events or {}) do
        local status = getEventStatus(id, now, year)
        eventStates[id] = { status = status, label = event.label }
    end

    return {
        eventId = eventId,
        eventLabel = definition.label,
        theme = definition.theme,
        title = definition.title,
        accent = definition.accent,
        tag = definition.tag,
        subtitle = definition.subtitle,
        footer = definition.footer,
        rangeLabel = formatDateRange(startDate, endDate),
        year = year,
        today = currentDay,
        dayCount = definition.days,
        season = seasonStatus,
        progress = progress,
        days = dayList,
        events = eventStates,
        toast = toast,
        editorAllowed = editorAllowed
    }
end

local function sendState(source, toast, eventId)
    TriggerClientEvent('ls_advent:sendState', source, buildState(source, toast, eventId))
end

local function createVehiclePlate()
    for _ = 1, 100 do
        local plate = ('XMAS%04d'):format(math.random(0, 9999))
        local exists = MySQL.scalar.await(
            'SELECT 1 FROM owned_vehicles WHERE plate = ? LIMIT 1',
            { plate }
        )
        if not exists then
            return plate
        end
    end

    error('Could not generate a unique vehicle plate.')
end

local function registerVehicleLabelWithOPGarages(reward, modelHash)
    if GetResourceState('op-garages') ~= 'started' then
        return
    end

    local model = tostring(modelHash)
    local label = tostring(reward.label or reward.model)
    local ok, err = pcall(function()
        local exists = MySQL.scalar.await(
            'SELECT 1 FROM opgarages_vehicles WHERE model = ? LIMIT 1',
            { model }
        )

        if exists then
            MySQL.update.await(
                'UPDATE opgarages_vehicles SET label = ? WHERE model = ?',
                { label, model }
            )
        else
            MySQL.insert.await(
                'INSERT INTO opgarages_vehicles (model, label) VALUES (?, ?)',
                { model, label }
            )
        end
    end)

    if not ok then
        error(('Could not register the reward vehicle in OP Garages: %s'):format(tostring(err)))
    end

    TriggerClientEvent('op-garages:registerVehicleLabel', -1, {
        model = model,
        label = label
    })
end
local function grantVehicle(xPlayer, reward)
    if type(reward.model) ~= 'string' or reward.model == '' then
        error('Vehicle rewards need a model name in config.lua.')
    end

    local modelHash = GetHashKey(reward.model)
    registerVehicleLabelWithOPGarages(reward, modelHash)
    local previousVehicles = MySQL.query.await(
        'SELECT plate, vehicle FROM owned_vehicles WHERE owner = ? AND plate LIKE ? AND stored = 1 ORDER BY id DESC',
        { xPlayer.identifier, 'XMAS%' }
    ) or {}

    for _, previousVehicle in ipairs(previousVehicles) do
        local decoded, properties = pcall(json.decode, previousVehicle.vehicle or '{}')
        if decoded and type(properties) == 'table' and tonumber(properties.model) == tonumber(modelHash) then
            local updated = MySQL.update.await(
                'UPDATE owned_vehicles SET stored = 0, vehicleGarage = 1 WHERE owner = ? AND plate = ?',
                { xPlayer.identifier, previousVehicle.plate }
            )
            if updated and tonumber(updated) > 0 then
                return { plate = previousVehicle.plate }
            end
        end
    end

    local plate = createVehiclePlate()
    local properties = {
        model = GetHashKey(reward.model),
        plate = plate,
        engineHealth = 1000.0,
        bodyHealth = 1000.0,
        tankHealth = 1000.0,
        fuelLevel = 100.0,
        dirtLevel = 0.0,
        color1 = 0,
        color2 = 0,
        pearlescentColor = 0,
        wheelColor = 0
    }

    local inserted = MySQL.insert.await(
        'INSERT INTO owned_vehicles (owner, plate, vehicle, stored, vehicleGarage) VALUES (?, ?, ?, 0, 1)',
        { xPlayer.identifier, plate, json.encode(properties) }
    )
    if not inserted then
        error('Could not save the reward vehicle in owned_vehicles.')
    end

    return { plate = plate }
end

local function grantReward(xPlayer, reward)
    if reward.type == 'vehicle' then
        return grantVehicle(xPlayer, reward)
    end

    local amount = tonumber(reward.amount)
    if not amount or amount < 1 or amount % 1 ~= 0 then
        error('Reward amount must be a positive whole number.')
    end

    if reward.type == 'cash' then
    xPlayer.addMoney(amount, 'Adventi naptár')
    elseif reward.type == 'bank' or reward.type == 'black_money' then
        xPlayer.addAccountMoney(reward.type, amount, 'Adventi naptár')
    elseif reward.type == 'item' then
        if type(reward.item) ~= 'string' or reward.item == '' then
            error('Item rewards need an item name in config.lua.')
        end
        local added = xPlayer.addInventoryItem(reward.item, amount)
        if added == false then
            error(('Could not add item %s to the inventory.'):format(reward.item))
        end
    else
        error(('Unknown reward type: %s'):format(tostring(reward.type)))
    end
end

loadClaims()

RegisterNetEvent('ls_advent:requestState', function(eventId)
    sendState(source, nil, eventId)
end)

RegisterNetEvent('ls_advent:claim', function(payload)
    local sourceId = source
    local eventId = 'christmas'
    local dayInput = payload

    if type(payload) == 'table' then
        eventId = payload.event or 'christmas'
        dayInput = payload.day
    end
    if type(eventId) ~= 'string' or not (Config.Events and Config.Events[eventId]) then
        eventId = 'christmas'
    end

    local definition = Config.Events[eventId]
    local day = tonumber(dayInput)
    if not day or day % 1 ~= 0 or day < 1 or day > definition.days then
        sendState(sourceId, { kind = 'error', text = 'Erre a napra nem lehet jutalmat kérni.' }, eventId)
        return
    end

    local now = eventClock()
    local year = eventYear(now)
    local seasonStatus, currentDay = getEventStatus(eventId, now, year)
    if seasonStatus ~= 'open' or day > currentDay then
        sendState(sourceId, { kind = 'error', text = 'Ez az ajtó még zárva van.' }, eventId)
        return
    end

    local xPlayer = ESX.GetPlayerFromId(sourceId)
    if not xPlayer then
        return
    end

    local identifier = getIdentifier(sourceId, xPlayer)
    if not identifier then
        sendState(sourceId, { kind = 'error', text = 'Nem sikerült azonosítanunk a karakteredet.' }, eventId)
        return
    end

    local playerClaims = getPlayerClaims(identifier)
    local key = claimKey(eventId, year, day)
    if playerClaims[key] then
        sendState(sourceId, { kind = 'error', text = 'Ezt az ajtót már kinyitottad.' }, eventId)
        return
    end

    local rewardTable = (Config.EventRewards and Config.EventRewards[eventId]) or {}
    local reward = rewardTable[day]
    if type(reward) ~= 'table' then
        sendState(sourceId, { kind = 'error', text = 'Ehhez a naphoz nincs beállítva jutalom.' }, eventId)
        return
    end

    playerClaims[key] = true
    saveClaims()

    local ok, rewardResult = pcall(grantReward, xPlayer, reward)
    if not ok then
        playerClaims[key] = nil
        saveClaims()
        print(('[ls_advent] Reward error for %s on %s day %d: %s'):format(identifier, eventId, day, tostring(rewardResult)))
        local errorText = reward.type == 'vehicle'
            and 'Az autót nem sikerült a garázsba menteni. Próbáld újra.'
            or 'A jutalmat most nem sikerült kiosztani.'
        sendState(sourceId, { kind = 'error', text = errorText }, eventId)
        return
    end

    local successText = 'Az ünnepi jutalom megérkezett. Jó játékot!'
    if reward.type == 'vehicle' then
        successText = ('Az autó bekerült a garázsodba. Rendszám: %s'):format(rewardResult.plate)
    end

    sendState(sourceId, {
        kind = 'success',
        text = successText
    }, eventId)
end)