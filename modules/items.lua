Helix.Items = {}

-- Comprehensive items system for Helix-Core
-- Provides item definitions, usage, crafting, and shop integration

local items = {}
local categories = {}

-- Initialize items system
function Helix.Items.Init()
    Helix.Logger.Info("Initializing Helix Items system...")

    -- Load default items
    Helix.Items.LoadDefaultItems()

    -- Create database table if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `items` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `name` varchar(50) NOT NULL,
                `label` varchar(100) NOT NULL,
                `description` text,
                `category` varchar(50) NOT NULL DEFAULT 'misc',
                `weight` float NOT NULL DEFAULT 0,
                `price` int(11) NOT NULL DEFAULT 0,
                `rare` tinyint(1) NOT NULL DEFAULT 0,
                `can_remove` tinyint(1) NOT NULL DEFAULT 1,
                `usable` tinyint(1) NOT NULL DEFAULT 0,
                `max_amount` int(11) NOT NULL DEFAULT 100,
                `metadata` text,
                PRIMARY KEY (`id`),
                UNIQUE KEY `name` (`name`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Items database table created/verified")
            -- Load items from database
            Helix.Items.LoadItemsFromDatabase()
        end)
    else
        Helix.Logger.Info("Items system initialized (no database)")
    end

    Helix.Logger.Info("Helix Items system initialized")
end

-- Load default items
function Helix.Items.LoadDefaultItems()
    -- Food items
    Helix.Items.RegisterItem({
        name = 'bread',
        label = 'Bread',
        description = 'A loaf of fresh bread',
        category = 'food',
        weight = 0.5,
        price = 5,
        usable = true,
        max_amount = 50
    })

    Helix.Items.RegisterItem({
        name = 'water',
        label = 'Water',
        description = 'A bottle of fresh water',
        category = 'food',
        weight = 1.0,
        price = 3,
        usable = true,
        max_amount = 50
    })

    Helix.Items.RegisterItem({
        name = 'burger',
        label = 'Burger',
        description = 'A delicious hamburger',
        category = 'food',
        weight = 0.8,
        price = 12,
        usable = true,
        max_amount = 20
    })

    -- Medical items
    Helix.Items.RegisterItem({
        name = 'bandage',
        label = 'Bandage',
        description = 'Used to stop bleeding',
        category = 'medical',
        weight = 0.1,
        price = 25,
        usable = true,
        max_amount = 20
    })

    Helix.Items.RegisterItem({
        name = 'medkit',
        label = 'Medkit',
        description = 'Full medical kit for healing',
        category = 'medical',
        weight = 2.5,
        price = 150,
        usable = true,
        max_amount = 5
    })

    -- Tools
    Helix.Items.RegisterItem({
        name = 'lockpick',
        label = 'Lockpick',
        description = 'Used to pick locks',
        category = 'tools',
        weight = 0.2,
        price = 75,
        usable = true,
        max_amount = 10,
        rare = true
    })

    Helix.Items.RegisterItem({
        name = 'repair_kit',
        label = 'Repair Kit',
        description = 'Used to repair vehicles',
        category = 'tools',
        weight = 3.0,
        price = 200,
        usable = true,
        max_amount = 5
    })

    -- Weapons
    Helix.Items.RegisterItem({
        name = 'weapon_pistol',
        label = 'Pistol',
        description = '9mm pistol',
        category = 'weapons',
        weight = 1.2,
        price = 500,
        usable = true,
        max_amount = 1,
        rare = true
    })

    Helix.Items.RegisterItem({
        name = 'ammo_pistol',
        label = '9mm Ammo',
        description = '9mm pistol ammunition',
        category = 'weapons',
        weight = 0.3,
        price = 15,
        usable = false,
        max_amount = 250
    })

    -- Money
    Helix.Items.RegisterItem({
        name = 'cash',
        label = 'Cash',
        description = 'Physical money',
        category = 'misc',
        weight = 0.0,
        price = 0,
        usable = false,
        max_amount = 999999,
        can_remove = false
    })

    -- Crafting materials
    Helix.Items.RegisterItem({
        name = 'iron',
        label = 'Iron',
        description = 'Raw iron material',
        category = 'materials',
        weight = 2.0,
        price = 20,
        usable = false,
        max_amount = 100
    })

    Helix.Items.RegisterItem({
        name = 'steel',
        label = 'Steel',
        description = 'Processed steel material',
        category = 'materials',
        weight = 1.5,
        price = 35,
        usable = false,
        max_amount = 100
    })

    Helix.Logger.Info("Default items loaded")
end

-- Register a new item
function Helix.Items.RegisterItem(itemData)
    if not itemData.name then
        Helix.Logger.Error("Cannot register item: missing name")
        return false
    end

    items[itemData.name] = {
        name = itemData.name,
        label = itemData.label or itemData.name,
        description = itemData.description or '',
        category = itemData.category or 'misc',
        weight = itemData.weight or 0.0,
        price = itemData.price or 0,
        rare = itemData.rare or false,
        can_remove = itemData.can_remove ~= false,
        usable = itemData.usable or false,
        max_amount = itemData.max_amount or 100,
        metadata = itemData.metadata or {}
    }

    -- Add to category
    if not categories[itemData.category] then
        categories[itemData.category] = {}
    end
    table.insert(categories[itemData.category], itemData.name)

    Helix.Logger.Debug("Registered item: %s", itemData.name)
    return true
end

-- Get item data
function Helix.Items.GetItem(name)
    return items[name]
end

-- Get all items
function Helix.Items.GetAllItems()
    return items
end

-- Get items by category
function Helix.Items.GetItemsByCategory(category)
    local categoryItems = {}
    for _, itemName in ipairs(categories[category] or {}) do
        categoryItems[itemName] = items[itemName]
    end
    return categoryItems
end

-- Get all categories
function Helix.Items.GetCategories()
    return categories
end

-- Use an item
function Helix.Items.UseItem(src, itemName, amount)
    amount = amount or 1

    if not Helix.Inventory.HasItem(src, itemName, amount) then
        Helix.TXAdmin.NotifyPlayer(src, "You don't have enough of this item", "error")
        return false
    end

    local item = Helix.Items.GetItem(itemName)
    if not item or not item.usable then
        Helix.TXAdmin.NotifyPlayer(src, "This item cannot be used", "error")
        return false
    end

    -- Remove item from inventory
    if not Helix.Inventory.RemoveItem(src, itemName, amount) then
        return false
    end

    -- Execute item usage
    Helix.Items.ExecuteItemUsage(src, itemName, amount)

    -- Notify player
    Helix.TXAdmin.NotifyPlayer(src, string.format("Used %s", item.label), "success")

    Helix.Logger.Info("Player %s used item %s x%d", src, itemName, amount)
    return true
end

-- Execute item usage effects
function Helix.Items.ExecuteItemUsage(src, itemName, amount)
    local item = Helix.Items.GetItem(itemName)
    if not item then return end

    if itemName == 'bread' or itemName == 'burger' then
        -- Food items - restore hunger
        TriggerClientEvent('helix:status:add', src, 'hunger', 25 * amount)
        Helix.TXAdmin.NotifyPlayer(src, "You feel less hungry", "success")

    elseif itemName == 'water' then
        -- Water - restore thirst
        TriggerClientEvent('helix:status:add', src, 'thirst', 30 * amount)
        Helix.TXAdmin.NotifyPlayer(src, "You feel less thirsty", "success")

    elseif itemName == 'bandage' then
        -- Bandage - stop bleeding and heal
        TriggerClientEvent('helix:heal', src, 25)
        Helix.TXAdmin.NotifyPlayer(src, "You applied a bandage", "success")

    elseif itemName == 'medkit' then
        -- Medkit - full heal
        TriggerClientEvent('helix:heal', src, 100)
        Helix.TXAdmin.NotifyPlayer(src, "You used a medkit", "success")

    elseif itemName == 'lockpick' then
        -- Lockpick - trigger lockpicking event
        TriggerClientEvent('helix:lockpick:start', src)

    elseif itemName == 'repair_kit' then
        -- Repair kit - trigger vehicle repair
        TriggerClientEvent('helix:vehicle:repair', src)

    elseif string.sub(itemName, 1, 7) == 'weapon_' then
        -- Weapons - give weapon
        TriggerClientEvent('helix:weapon:give', src, itemName)
    end
end

-- Load items from database
function Helix.Items.LoadItemsFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM items', {}, function(results)
        if results then
            for _, dbItem in ipairs(results) do
                -- Only load items not already loaded from config
                if not items[dbItem.name] then
                    Helix.Items.RegisterItem({
                        name = dbItem.name,
                        label = dbItem.label,
                        description = dbItem.description,
                        category = dbItem.category,
                        weight = dbItem.weight,
                        price = dbItem.price,
                        rare = dbItem.rare == 1,
                        can_remove = dbItem.can_remove == 1,
                        usable = dbItem.usable == 1,
                        max_amount = dbItem.max_amount,
                        metadata = dbItem.metadata and json.decode(dbItem.metadata) or {}
                    })
                end
            end
            Helix.Logger.Info("Loaded %d items from database", #results)
        end
    end)
end

-- Save item to database
function Helix.Items.SaveItemToDatabase(itemName)
    if not Config.UseMySQL then return end

    local item = Helix.Items.GetItem(itemName)
    if not item then return end

    MySQL.Async.execute([[
        INSERT INTO items (name, label, description, category, weight, price, rare, can_remove, usable, max_amount, metadata)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
        label = VALUES(label), description = VALUES(description), category = VALUES(category),
        weight = VALUES(weight), price = VALUES(price), rare = VALUES(rare),
        can_remove = VALUES(can_remove), usable = VALUES(usable), max_amount = VALUES(max_amount),
        metadata = VALUES(metadata)
    ]], {
        item.name, item.label, item.description, item.category, item.weight, item.price,
        item.rare and 1 or 0, item.can_remove and 1 or 0, item.usable and 1 or 0,
        item.max_amount, json.encode(item.metadata)
    })
end

-- Get item price
function Helix.Items.GetItemPrice(itemName)
    local item = Helix.Items.GetItem(itemName)
    return item and item.price or 0
end

-- Check if item exists
function Helix.Items.ItemExists(itemName)
    return items[itemName] ~= nil
end

-- Get item weight
function Helix.Items.GetItemWeight(itemName)
    local item = Helix.Items.GetItem(itemName)
    return item and item.weight or 0.0
end

-- Get item max amount
function Helix.Items.GetItemMaxAmount(itemName)
    local item = Helix.Items.GetItem(itemName)
    return item and item.max_amount or 100
end

-- Export functions
exports('GetItem', Helix.Items.GetItem)
exports('GetAllItems', Helix.Items.GetAllItems)
exports('RegisterItem', Helix.Items.RegisterItem)
exports('UseItem', Helix.Items.UseItem)
exports('GetItemPrice', Helix.Items.GetItemPrice)
exports('ItemExists', Helix.Items.ItemExists)
exports('GetItemWeight', Helix.Items.GetItemWeight)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Items.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Items system: %s", err)
end)
