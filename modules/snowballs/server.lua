local lastPick = {}

Bridge.Callback.register('npk-snowballs:collect', function(source)
    local now = GetGameTimer()
    if lastPick[source] and now - lastPick[source] < Config.Cooldown then
        return { status = 'cooldown' }
    end
    lastPick[source] = now

    local amount = math.min(Config.Amount, Config.Max - Bridge.Inventory.getItemCount(source, Config.Item))
    if amount <= 0 or Bridge.Inventory.addItem(source, Config.Item, amount) == false then
        return { status = 'full' }
    end

    return { status = 'ok', amount = amount }
end)

AddEventHandler('playerDropped', function()
    lastPick[source] = nil
end)
