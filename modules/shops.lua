Helix.Shops = {}

-- Comprehensive shops system for Helix-Core
-- Provides buying/selling functionality with NPC shops and vending machines

local shops = {}
local shopItems = {}

-- Initialize shops system
function Helix.Shops.Init()
    Helix.Logger.Info("Initializing Helix Shops system...")

    -- Create database tables if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `shops` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `name` varchar(100) NOT NULL,
                `type` varchar(50) NOT NULL DEFAULT 'general',
                `owner` varchar(100) DEFAULT NULL,
                `location` text,
                `blip` int(11) DEFAULT NULL,
                `marker` text,
                `npc` text,
                PRIMARY KEY (`id`),
                UNIQUE KEY `name` (`name`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Shops database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `shop_items` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `shop_id` int(11) NOT NULL,
                `item` varchar(50) NOT NULL,
                `price` int(11) NOT NULL DEFAULT 0,
                `stock` int(11) NOT NULL DEFAULT -1,
                PRIMARY KEY (`id`),
                KEY `shop_id` (`shop_id`),
                KEY `item` (`item`),
                CONSTRAINT `fk_shop_items` FOREIGN KEY (`shop_id`) REFERENCES `shops` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Shop items database table created/verified")
            Helix.Shops.LoadShopsFromDatabase()
        end)
    else
        Helix.Shops.LoadDefaultShops()
    end

    Helix.Logger.Info("Helix Shops system initialized")
end

-- Load default shops
function Helix.Shops.LoadDefaultShops()
    -- General Store
    Helix.Shops.RegisterShop({
        name = 'general_store',
        type = 'general',
        label = '24/7 Store',
        location = vector3(25.7, -1347.1, 29.5),
        blip = {id = 52, color = 2, scale = 0.8},
        marker = {type = 1, size = vector3(1.5, 1.5, 1.0), color = {r = 0, g = 255, b = 0, a = 100}},
        npc = {
            model = 'mp_m_shopkeep_01',
            position = vector4(24.5, -1344.5, 28.5, 266.0),
            scenario = 'WORLD_HUMAN_STAND_MOBILE'
        },
        items = {
            {item = 'bread', price = 5, stock = -1},
            {item = 'water', price = 3, stock = -1},
            {item = 'burger', price = 12, stock = 20},
            {item = 'bandage', price = 25, stock = 50},
            {item = 'lockpick', price = 75, stock = 10}
        }
    })

    -- Ammunation
    Helix.Shops.RegisterShop({
        name = 'ammunation',
        type = 'weapons',
        label = 'Ammunation',
        location = vector3(-662.1, -935.3, 21.8),
        blip = {id = 110, color = 1, scale = 0.8},
        marker = {type = 1, size = vector3(1.5, 1.5, 1.0), color = {r = 255, g = 0, b = 0, a = 100}},
        npc = {
            model = 's_m_y_ammucity_01',
            position = vector4(-660.0, -933.0, 20.8, 180.0),
            scenario = 'WORLD_HUMAN_COP_IDLES'
        },
        items = {
            {item = 'weapon_pistol', price = 500, stock = 5},
            {item = 'ammo_pistol', price = 15, stock = 250}
        }
    })

    -- Hospital Shop
    Helix.Shops.RegisterShop({
        name = 'hospital_shop',
        type = 'medical',
        label = 'Hospital Store',
        location = vector3(310.7, -596.0, 43.3),
        blip = {id = 61, color = 2, scale = 0.8},
        marker = {type = 1, size = vector3(1.5, 1.5, 1.0), color = {r = 0, g, 150, b = 255, a = 100}},
        npc = {
            model = 's_m_m_doctor_01',
            position = vector4(308.5, -593.5, 42.3, 340.0),
            scenario = 'WORLD_HUMAN_CLIPBOARD'
        },
        items = {
            {item = 'bandage', price = 20, stock = -1},
            {item = 'medkit', price = 125, stock = 10}
        }
    })

    Helix.Logger.Info("Default shops loaded")
end

-- Register a shop
function Helix.Shops.RegisterShop(shopData)
    if not shopData.name then
        Helix.Logger.Error("Cannot register shop: missing name")
        return false
    end

    shops[shopData.name] = {
        name = shopData.name,
        label = shopData.label or shopData.name,
        type = shopData.type or 'general',
        owner = shopData.owner,
        location = shopData.location,
        blip = shopData.blip,
        marker = shopData.marker,
        npc = shopData.npc,
        items = shopData.items or {}
    }

    -- Register items for this shop
    shopItems[shopData.name] = {}
    for _, itemData in ipairs(shopData.items or {}) do
        shopItems[shopData.name][itemData.item] = {
            price = itemData.price,
            stock = itemData.stock
        }
    end

    -- Create blip if specified
    if shopData.blip and shopData.location then
        TriggerClientEvent('helix:shop:createBlip', -1, shopData)
    end

    -- Create NPC if specified
    if shopData.npc then
        TriggerClientEvent('helix:shop:createNPC', -1, shopData)
    end

    Helix.Logger.Debug("Registered shop: %s", shopData.name)
    return true
end

-- Get shop data
function Helix.Shops.GetShop(name)
    return shops[name]
end

-- Get all shops
function Helix.Shops.GetAllShops()
    return shops
end

-- Get shop items
function Helix.Shops.GetShopItems(shopName)
    return shopItems[shopName] or {}
end

-- Buy item from shop
function Helix.Shops.BuyItem(src, shopName, itemName, amount)
    amount = amount or 1

    local shop = Helix.Shops.GetShop(shopName)
    if not shop then
        Helix.TXAdmin.NotifyPlayer(src, "Shop not found", "error")
        return false
    end

    local shopItem = shopItems[shopName] and shopItems[shopName][itemName]
    if not shopItem then
        Helix.TXAdmin.NotifyPlayer(src, "Item not available in this shop", "error")
        return false
    end

    local item = Helix.Items.GetItem(itemName)
    if not item then
        Helix.TXAdmin.NotifyPlayer(src, "Item does not exist", "error")
        return false
    end

    -- Check stock
    if shopItem.stock >= 0 and shopItem.stock < amount then
        Helix.TXAdmin.NotifyPlayer(src, "Not enough stock available", "error")
        return false
    end

    -- Calculate price
    local price = shopItem.price or Helix.Items.GetItemPrice(itemName)
    local totalPrice = price * amount

    -- Check if player can afford
    if not Helix.Banking.CanAfford(src, totalPrice) then
        Helix.TXAdmin.NotifyPlayer(src, "You cannot afford this item", "error")
        return false
    end

    -- Check inventory space
    if not Helix.Inventory.CanCarryItem(src, itemName, amount) then
        Helix.TXAdmin.NotifyPlayer(src, "You don't have enough space in your inventory", "error")
        return false
    end

    -- Process transaction
    if Helix.Banking.RemoveMoney(src, totalPrice) then
        if Helix.Inventory.AddItem(src, itemName, amount) then
            -- Update stock if limited
            if shopItem.stock >= 0 then
                shopItem.stock = shopItem.stock - amount
                Helix.Shops.UpdateShopStock(shopName, itemName, shopItem.stock)
            end

            Helix.TXAdmin.NotifyPlayer(src, string.format("Purchased %dx %s for $%d", amount, item.label, totalPrice), "success")
            Helix.Logger.Info("Player %s bought %dx %s from %s for $%d", src, amount, itemName, shopName, totalPrice)
            return true
        else
            -- Refund money if inventory addition failed
            Helix.Banking.AddMoney(src, totalPrice)
            Helix.TXAdmin.NotifyPlayer(src, "Failed to add item to inventory", "error")
        end
    else
        Helix.TXAdmin.NotifyPlayer(src, "Payment failed", "error")
    end

    return false
end

-- Sell item to shop
function Helix.Shops.SellItem(src, shopName, itemName, amount)
    amount = amount or 1

    local shop = Helix.Shops.GetShop(shopName)
    if not shop then
        Helix.TXAdmin.NotifyPlayer(src, "Shop not found", "error")
        return false
    end

    local shopItem = shopItems[shopName] and shopItems[shopName][itemName]
    if not shopItem then
        Helix.TXAdmin.NotifyPlayer(src, "This shop doesn't buy this item", "error")
        return false
    end

    -- Check if player has the item
    if not Helix.Inventory.HasItem(src, itemName, amount) then
        Helix.TXAdmin.NotifyPlayer(src, "You don't have this item", "error")
        return false
    end

    local item = Helix.Items.GetItem(itemName)
    if not item then
        Helix.TXAdmin.NotifyPlayer(src, "Item does not exist", "error")
        return false
    end

    -- Calculate sell price (usually lower than buy price)
    local sellPrice = math.floor((shopItem.price or Helix.Items.GetItemPrice(itemName)) * 0.6) -- 60% of buy price
    local totalSellPrice = sellPrice * amount

    -- Remove item from inventory
    if Helix.Inventory.RemoveItem(src, itemName, amount) then
        -- Add money to player
        if Helix.Banking.AddMoney(src, totalSellPrice) then
            -- Update stock if limited
            if shopItem.stock >= 0 then
                shopItem.stock = shopItem.stock + amount
                Helix.Shops.UpdateShopStock(shopName, itemName, shopItem.stock)
            end

            Helix.TXAdmin.NotifyPlayer(src, string.format("Sold %dx %s for $%d", amount, item.label, totalSellPrice), "success")
            Helix.Logger.Info("Player %s sold %dx %s to %s for $%d", src, amount, itemName, shopName, totalSellPrice)
            return true
        else
            -- Return item if money addition failed
            Helix.Inventory.AddItem(src, itemName, amount)
            Helix.TXAdmin.NotifyPlayer(src, "Failed to process payment", "error")
        end
    else
        Helix.TXAdmin.NotifyPlayer(src, "Failed to remove item from inventory", "error")
    end

    return false
end

-- Update shop stock
function Helix.Shops.UpdateShopStock(shopName, itemName, newStock)
    if shopItems[shopName] and shopItems[shopName][itemName] then
        shopItems[shopName][itemName].stock = newStock

        if Config.UseMySQL then
            MySQL.Async.execute('UPDATE shop_items SET stock = ? WHERE shop_id = (SELECT id FROM shops WHERE name = ?) AND item = ?',
                {newStock, shopName, itemName})
        end
    end
end

-- Load shops from database
function Helix.Shops.LoadShopsFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM shops', {}, function(shopResults)
        if shopResults then
            for _, shopData in ipairs(shopResults) do
                -- Load shop items
                MySQL.Async.fetchAll('SELECT * FROM shop_items WHERE shop_id = ?', {shopData.id}, function(itemResults)
                    local items = {}
                    if itemResults then
                        for _, itemData in ipairs(itemResults) do
                            table.insert(items, {
                                item = itemData.item,
                                price = itemData.price,
                                stock = itemData.stock
                            })
                        end
                    end

                    -- Register shop
                    Helix.Shops.RegisterShop({
                        name = shopData.name,
                        label = shopData.label or shopData.name,
                        type = shopData.type,
                        owner = shopData.owner,
                        location = shopData.location and json.decode(shopData.location),
                        blip = shopData.blip and json.decode(shopData.blip),
                        marker = shopData.marker and json.decode(shopData.marker),
                        npc = shopData.npc and json.decode(shopData.npc),
                        items = items
                    })
                end)
            end
            Helix.Logger.Info("Loaded %d shops from database", #shopResults)
        end
    end)
end

-- Open shop for player
function Helix.Shops.OpenShop(src, shopName)
    local shop = Helix.Shops.GetShop(shopName)
    if not shop then
        Helix.TXAdmin.NotifyPlayer(src, "Shop not found", "error")
        return false
    end

    local shopData = {
        name = shop.name,
        label = shop.label,
        type = shop.type,
        items = {}
    }

    -- Get available items with prices
    for itemName, itemData in pairs(Helix.Shops.GetShopItems(shopName)) do
        local item = Helix.Items.GetItem(itemName)
        if item then
            table.insert(shopData.items, {
                name = itemName,
                label = item.label,
                description = item.description,
                price = itemData.price or item.price,
                stock = itemData.stock,
                weight = item.weight,
                category = item.category
            })
        end
    end

    TriggerClientEvent('helix:shop:open', src, shopData)
    return true
end

-- Export functions
exports('RegisterShop', Helix.Shops.RegisterShop)
exports('GetShop', Helix.Shops.GetShop)
exports('GetAllShops', Helix.Shops.GetAllShops)
exports('BuyItem', Helix.Shops.BuyItem)
exports('SellItem', Helix.Shops.SellItem)
exports('OpenShop', Helix.Shops.OpenShop)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Items.Init() -- Initialize items first
    Helix.Shops.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Shops system: %s", err)
end)
