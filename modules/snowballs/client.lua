local L = Bridge.Locale.create(cache.resource)
L.load(Config.Language or Bridge.Config.Language)

local snowWeathers = {}
for _, name in ipairs(Config.SnowWeathers) do
    snowWeathers[GetHashKey(name) & 0xFFFFFFFF] = true
end

local busy, lastPick = false, 0

local function isSnowing()
    local from, to, percent = GetWeatherTypeTransition()
    return snowWeathers[(percent < 0.5 and from or to) & 0xFFFFFFFF] == true
end

local function snowHere()
    local ped = cache.ped
    return isSnowing()
        and not cache.vehicle
        and not IsEntityDead(ped)
        and not IsPedSwimming(ped)
        and not IsPedFalling(ped)
        and GetInteriorFromEntity(ped) == 0
end

local function collect()
    if busy then return end
    if not snowHere() then return Bridge.Notify.showNotify(L.t('noSnow'), 'error') end
    if GetGameTimer() - lastPick < Config.Cooldown then return Bridge.Notify.showNotify(L.t('cooldown'), 'error') end

    busy = true
    local done = Bridge.Progress.Start({
        duration = Config.Anim.duration,
        label = L.t('progress'),
        canCancel = true,
        anim = { dict = Config.Anim.dict, clip = Config.Anim.clip },
        disable = { move = true, car = true, combat = true },
    })

    if done then
        lastPick = GetGameTimer()
        local result = Bridge.Callback.await('npk-snowballs:collect')
        if result and result.status == 'ok' then
            Bridge.Notify.showNotify(L.t('got', result.amount), 'success')
        elseif result then
            Bridge.Notify.showNotify(L.t(result.status), 'error')
        end
    end
    busy = false
end

CreateThread(function()
    local zone, zoneCoords
    while true do
        local coords = GetEntityCoords(cache.ped)
        if snowHere() then
            if not zone or #(coords - zoneCoords) > 1.5 then
                if zone then Bridge.Target.removeSphereZone(zone) end
                zoneCoords = coords
                zone = Bridge.Target.addSphereZone({
                    coords = coords - vec3(0.0, 0.0, 1.0),
                    radius = 1.5,
                    options = {{
                        name = 'npk-snowballs',
                        label = L.t('target'),
                        icon = 'fa-solid fa-snowflake',
                        distance = Config.TargetDistance,
                        onSelect = collect,
                    }},
                })
            end
        elseif zone then
            Bridge.Target.removeSphereZone(zone)
            zone = nil
            if Bridge.Config.Target == 'textui' then Bridge.TextUI.hide() end
        end
        Wait(1000)
    end
end)
