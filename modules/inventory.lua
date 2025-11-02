Helix.Inventory = {}

local inventories = {}

-- Initialize inventory system
function Helix.Inventory.Init()
    if not Config.Systems.Inventory.Enabled then
        Helix.Logger.Info("Inventory system disabled")
        return
    end

    Helix.Logger.Info("Initializing Helix Inventory...")

    -- Create database table if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `player_inventory` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `player_id` int(11) NOT NULL,
                `item` varchar(50) NOT NULL,
                `amount` int(11) NOT NULL DEFAULT 1,
                `metadata` text DEFAULT NULL,
                PRIMARY KEY (`id`),
                KEY `player_id` (`player_id`),
                CONSTRAINT `fk_inventory_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Inventory database table created/verified")
        end)
    end

    -- Clear inventories on player join
    AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
        local src = source
        inventories[src] = {
            items = {},
            weight = 0.0,
            maxWeight = Config.Systems.Inventory.MaxWeight
        }
    end)

    -- Save inventory on player leave
    AddEventHandler('playerDropped', function(reason)
        local src = source
        if inventories[src] then
            Helix.Inventory.SaveInventory(src)
            inventories[src] = nil
        end
    end)

    Helix.Logger.Info("Helix Inventory initialized")
end

-- Load player inventory from database
function Helix.Inventory.LoadInventory(src)
    if not Config.UseMySQL then return end

    local playerData = Helix.Players.GetPlayer(src)
    if not playerData or not playerData.id then return end

    MySQL.Async.fetchAll('SELECT * FROM player_inventory WHERE player_id = ?', {playerData.id}, function(results)
        if results then
            for _, item in ipairs(results) do
                Helix.Inventory.AddItem(src, item.item, item.amount, json.decode(item.metadata or '{}'))
            end
            Helix.Logger.Debug("Loaded inventory for player %s", src)
        end
    end)
end

-- Save player inventory to database
function Helix.Inventory.SaveInventory(src)
    if not Config.UseMySQL or not inventories[src] then return end

    local playerData = Helix.Players.GetPlayer(src)
    if not playerData or not playerData.id then return end

    -- Clear existing items
    MySQL.Async.execute('DELETE FROM player_inventory WHERE player_id = ?', {playerData.id}, function()
        -- Insert current items
        for itemName, itemData in pairs(inventories[src].items) do
            MySQL.Async.execute('INSERT INTO player_inventory (player_id, item, amount, metadata) VALUES (?, ?, ?, ?)',
                {playerData.id, itemName, itemData.amount, json.encode(itemData.metadata or {})})
        end
        Helix.Logger.Debug("Saved inventory for player %s", src)
    end)
end

-- Add item to inventory
function Helix.Inventory.AddItem(src, item, amount, metadata)
    if not inventories[src] then return false end

    amount = amount or 1
    metadata = metadata or {}

    -- Check if item exists in config
    local itemConfig = Config.Items[item]
    if not itemConfig then
        Helix.Logger.Warn("Attempted to add unknown item: %s", item)
        return false
    end

    -- Check weight limit
    local newWeight = inventories[src].weight + (itemConfig.weight * amount)
    if newWeight > inventories[src].maxWeight then
        Helix.Logger.Warn("Player %s inventory full", src)
        return false
    end

    -- Add item
    if inventories[src].items[item] then
        inventories[src].items[item].amount = inventories[src].items[item].amount + amount
    else
        inventories[src].items[item] = {
            amount = amount,
            metadata = metadata,
            weight = itemConfig.weight
        }
    end

    inventories[src].weight = newWeight

    -- Notify client
    TriggerClientEvent('helix:inventoryUpdate', src, Helix.Inventory.GetInventory(src))

    Helix.Logger.Debug("Added %dx %s to player %s inventory", amount, item, src)
    return true
end

-- Remove item from inventory
function Helix.Inventory.RemoveItem(src, item, amount)
    if not inventories[src] or not inventories[src].items[item] then return false end

    amount = amount or 1

    if inventories[src].items[item].amount < amount then
        return false
    end

    inventories[src].items[item].amount = inventories[src].items[item].amount - amount
    inventories[src].weight = inventories[src].weight - (inventories[src].items[item].weight * amount)

    if inventories[src].items[item].amount <= 0 then
        inventories[src].items[item] = nil
    end

    -- Notify client
    TriggerClientEvent('helix:inventoryUpdate', src, Helix.Inventory.GetInventory(src))

    Helix.Logger.Debug("Removed %dx %s from player %s inventory", amount, item, src)
    return true
end

-- Get player inventory
function Helix.Inventory.GetInventory(src)
    return inventories[src] or {items = {}, weight = 0.0, maxWeight = Config.Systems.Inventory.MaxWeight}
end

-- Check if player has item
function Helix.Inventory.HasItem(src, item, amount)
    if not inventories[src] or not inventories[src].items[item] then return false end

    amount = amount or 1
    return inventories[src].items[item].amount >= amount
end

-- Use item
function Helix.Inventory.UseItem(src, item)
    if not Helix.Inventory.HasItem(src, item, 1) then return false end

    local itemConfig = Config.Items[item]
    if not itemConfig or not itemConfig.usable then return false end

    -- Remove item
    Helix.Inventory.RemoveItem(src, item, 1)

    -- Trigger use event
    TriggerEvent('helix:useItem', src, item)

    Helix.Logger.Debug("Player %s used item: %s", src, item)
    return true
end

-- Export functions
exports('AddItem', Helix.Inventory.AddItem)
exports('RemoveItem', Helix.Inventory.RemoveItem)
exports('GetInventory', Helix.Inventory.GetInventory)
exports('HasItem', Helix.Inventory.HasItem)
exports('UseItem', Helix.Inventory.UseItem)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Inventory.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize inventory: %s", err)
end)
