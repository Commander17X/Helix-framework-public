Helix.Housing = {}

-- Comprehensive housing system for Helix-Core
-- Provides property ownership, management, and rental system

local properties = {}
local playerProperties = {}

-- Initialize housing system
function Helix.Housing.Init()
    Helix.Logger.Info("Initializing Helix Housing system...")

    -- Check if MySQL is available
    if not MySQL then
        Helix.Logger.Warn("MySQL not available - Housing system disabled")
        Helix.Logger.Info("Housing system initialized in offline mode")
        return
    end

    -- Create database tables if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `properties` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `name` varchar(100) NOT NULL,
                `type` varchar(50) NOT NULL DEFAULT 'house',
                `price` int(11) NOT NULL DEFAULT 0,
                `entrance` text NOT NULL,
                `exit_location` text,
                `garage` text,
                `wardrobe` text,
                `storage` text,
                `owner` varchar(100) DEFAULT NULL,
                `rented` tinyint(1) DEFAULT 0,
                `rent_price` int(11) DEFAULT 0,
                `locked` tinyint(1) DEFAULT 1,
                `furnished` tinyint(1) DEFAULT 0,
                PRIMARY KEY (`id`),
                UNIQUE KEY `name` (`name`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Properties database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `property_keys` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `property_id` int(11) NOT NULL,
                `player_id` int(11) NOT NULL,
                `key_type` varchar(20) NOT NULL DEFAULT 'guest',
                PRIMARY KEY (`id`),
                KEY `property_id` (`property_id`),
                KEY `player_id` (`player_id`),
                CONSTRAINT `fk_property_keys` FOREIGN KEY (`property_id`) REFERENCES `properties` (`id`) ON DELETE CASCADE,
                CONSTRAINT `fk_property_keys_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Property keys database table created/verified")
            Helix.Housing.LoadPropertiesFromDatabase()
        end)
    else
        Helix.Housing.LoadDefaultProperties()
    end

    Helix.Logger.Info("Helix Housing system initialized")
end

-- Load default properties
function Helix.Housing.LoadDefaultProperties()
    -- Basic Houses
    Helix.Housing.RegisterProperty({
        name = 'south_ls_apartment',
        type = 'apartment',
        label = 'South LS Apartment',
        price = 250000,
        entrance = vector4(-667.0, -1106.0, 14.6, 242.0),
        exit_location = vector3(-667.0, -1106.0, 14.6),
        wardrobe = vector3(-667.0, -1106.0, 14.6),
        storage = vector3(-667.0, -1106.0, 14.6)
    })

    Helix.Housing.RegisterProperty({
        name = 'motel_room',
        type = 'motel',
        label = 'Motel Room',
        price = 50000,
        entrance = vector4(310.0, -220.0, 54.2, 160.0),
        exit_location = vector3(310.0, -220.0, 54.2),
        wardrobe = vector3(310.0, -220.0, 54.2),
        storage = vector3(310.0, -220.0, 54.2)
    })

    Helix.Housing.RegisterProperty({
        name = 'luxury_house',
        type = 'house',
        label = 'Luxury Mansion',
        price = 1500000,
        entrance = vector4(-830.0, 115.0, 56.0, 180.0),
        exit_location = vector3(-830.0, 115.0, 56.0),
        garage = vector3(-830.0, 115.0, 56.0),
        wardrobe = vector3(-830.0, 115.0, 56.0),
        storage = vector3(-830.0, 115.0, 56.0),
        furnished = true
    })

    -- Government Properties
    Helix.Housing.RegisterProperty({
        name = 'police_station',
        type = 'government',
        label = 'Police Station',
        price = 0,
        entrance = vector4(425.0, -979.0, 30.7, 90.0),
        exit_location = vector3(425.0, -979.0, 30.7),
        wardrobe = vector3(425.0, -979.0, 30.7),
        storage = vector3(425.0, -979.0, 30.7),
        owner = 'government'
    })

    Helix.Housing.RegisterProperty({
        name = 'hospital',
        type = 'government',
        label = 'Pillbox Hospital',
        price = 0,
        entrance = vector4(298.0, -584.0, 43.3, 70.0),
        exit_location = vector3(298.0, -584.0, 43.3),
        wardrobe = vector3(298.0, -584.0, 43.3),
        storage = vector3(298.0, -584.0, 43.3),
        owner = 'government'
    })

    Helix.Logger.Info("Default properties loaded")
end

-- Register a property
function Helix.Housing.RegisterProperty(propertyData)
    if not propertyData.name then
        Helix.Logger.Error("Cannot register property: missing name")
        return false
    end

    properties[propertyData.name] = {
        name = propertyData.name,
        label = propertyData.label or propertyData.name,
        type = propertyData.type or 'house',
        price = propertyData.price or 0,
        entrance = propertyData.entrance,
        exit_location = propertyData.exit_location,
        garage = propertyData.garage,
        wardrobe = propertyData.wardrobe,
        storage = propertyData.storage,
        owner = propertyData.owner,
        rented = propertyData.rented or false,
        rent_price = propertyData.rent_price or 0,
        locked = propertyData.locked ~= false,
        furnished = propertyData.furnished or false
    }

    Helix.Logger.Debug("Registered property: %s", propertyData.name)
    return true
end

-- Get property data
function Helix.Housing.GetProperty(name)
    return properties[name]
end

-- Get all properties
function Helix.Housing.GetAllProperties()
    return properties
end

-- Get properties by type
function Helix.Housing.GetPropertiesByType(propertyType)
    local typeProperties = {}
    for name, property in pairs(properties) do
        if property.type == propertyType then
            typeProperties[name] = property
        end
    end
    return typeProperties
end

-- Get player properties
function Helix.Housing.GetPlayerProperties(src)
    local playerId = Helix.Player.GetPlayerId(src)
    if not playerId then return {} end

    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll('SELECT p.* FROM properties p WHERE p.owner = ? OR p.id IN (SELECT pk.property_id FROM property_keys pk WHERE pk.player_id = ?)',
            {playerId, playerId})
        return result or {}
    else
        local pProperties = {}
        for name, property in pairs(properties) do
            if property.owner == playerId then
                table.insert(pProperties, property)
            end
        end
        return pProperties
    end
end

-- Buy property
function Helix.Housing.BuyProperty(src, propertyName)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then
        Helix.TXAdmin.NotifyPlayer(src, "Property not found", "error")
        return false
    end

    if property.owner then
        Helix.TXAdmin.NotifyPlayer(src, "This property is already owned", "error")
        return false
    end

    if property.price <= 0 then
        Helix.TXAdmin.NotifyPlayer(src, "This property is not for sale", "error")
        return false
    end

    -- Check if player can afford
    if not Helix.Banking.CanAfford(src, property.price) then
        Helix.TXAdmin.NotifyPlayer(src, "You cannot afford this property", "error")
        return false
    end

    -- Process purchase
    if Helix.Banking.RemoveMoney(src, property.price) then
        local playerId = Helix.Player.GetPlayerId(src)

        if Config.UseMySQL then
            MySQL.Async.execute('UPDATE properties SET owner = ? WHERE name = ?',
                {playerId, propertyName}, function(affectedRows)
                    if affectedRows > 0 then
                        property.owner = playerId
                        Helix.TXAdmin.NotifyPlayer(src, string.format("Purchased %s for $%d", property.label, property.price), "success")
                        Helix.Logger.Info("Player %s bought property %s for $%d", src, propertyName, property.price)
                        return true
                    else
                        Helix.Banking.AddMoney(src, property.price) -- Refund
                        Helix.TXAdmin.NotifyPlayer(src, "Failed to register property ownership", "error")
                    end
                end)
        else
            property.owner = playerId
            Helix.TXAdmin.NotifyPlayer(src, string.format("Purchased %s for $%d", property.label, property.price), "success")
            return true
        end
    else
        Helix.TXAdmin.NotifyPlayer(src, "Payment failed", "error")
    end

    return false
end

-- Sell property
function Helix.Housing.SellProperty(src, propertyName, price)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then
        Helix.TXAdmin.NotifyPlayer(src, "Property not found", "error")
        return false
    end

    local playerId = Helix.Player.GetPlayerId(src)
    if property.owner ~= playerId then
        Helix.TXAdmin.NotifyPlayer(src, "You don't own this property", "error")
        return false
    end

    -- Calculate sell price (70% of original price)
    local sellPrice = math.floor((price or property.price) * 0.7)

    if Config.UseMySQL then
        MySQL.Async.execute('UPDATE properties SET owner = NULL WHERE name = ? AND owner = ?',
            {propertyName, playerId}, function(affectedRows)
                if affectedRows > 0 then
                    Helix.Banking.AddMoney(src, sellPrice)
                    property.owner = nil
                    Helix.TXAdmin.NotifyPlayer(src, string.format("Sold %s for $%d", property.label, sellPrice), "success")
                    Helix.Logger.Info("Player %s sold property %s for $%d", src, propertyName, sellPrice)
                    return true
                else
                    Helix.TXAdmin.NotifyPlayer(src, "Failed to sell property", "error")
                end
            end)
    else
        property.owner = nil
        Helix.Banking.AddMoney(src, sellPrice)
        Helix.TXAdmin.NotifyPlayer(src, string.format("Sold %s for $%d", property.label, sellPrice), "success")
        return true
    end

    return false
end

-- Enter property
function Helix.Housing.EnterProperty(src, propertyName)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then
        Helix.TXAdmin.NotifyPlayer(src, "Property not found", "error")
        return false
    end

    local playerId = Helix.Player.GetPlayerId(src)
    if property.owner ~= playerId and not Helix.Housing.HasPropertyKey(src, propertyName) then
        Helix.TXAdmin.NotifyPlayer(src, "You don't have access to this property", "error")
        return false
    end

    if property.locked then
        Helix.TXAdmin.NotifyPlayer(src, "Property is locked", "error")
        return false
    end

    -- Teleport player inside
    if property.exit_location then
        TriggerClientEvent('helix:property:enter', src, property.exit_location)
        Helix.TXAdmin.NotifyPlayer(src, string.format("Entered %s", property.label), "success")
        return true
    else
        Helix.TXAdmin.NotifyPlayer(src, "Cannot enter this property", "error")
    end

    return false
end

-- Exit property
function Helix.Housing.ExitProperty(src, propertyName)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then return false end

    -- Teleport player outside
    if property.entrance then
        TriggerClientEvent('helix:property:exit', src, property.entrance)
        Helix.TXAdmin.NotifyPlayer(src, "Exited property", "success")
        return true
    end

    return false
end

-- Lock/Unlock property
function Helix.Housing.ToggleLock(src, propertyName)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then
        Helix.TXAdmin.NotifyPlayer(src, "Property not found", "error")
        return false
    end

    local playerId = Helix.Player.GetPlayerId(src)
    if property.owner ~= playerId and not Helix.Housing.HasPropertyKey(src, propertyName) then
        Helix.TXAdmin.NotifyPlayer(src, "You don't have access to this property", "error")
        return false
    end

    property.locked = not property.locked

    if Config.UseMySQL then
        MySQL.Async.execute('UPDATE properties SET locked = ? WHERE name = ?',
            {property.locked and 1 or 0, propertyName})
    end

    local status = property.locked and "locked" or "unlocked"
    Helix.TXAdmin.NotifyPlayer(src, string.format("Property %s", status), "success")
    Helix.Logger.Info("Player %s %s property %s", src, status, propertyName)
    return true
end

-- Give property key
function Helix.Housing.GivePropertyKey(src, targetSrc, propertyName, keyType)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then
        Helix.TXAdmin.NotifyPlayer(src, "Property not found", "error")
        return false
    end

    local playerId = Helix.Player.GetPlayerId(src)
    if property.owner ~= playerId then
        Helix.TXAdmin.NotifyPlayer(src, "You don't own this property", "error")
        return false
    end

    local targetPlayerId = Helix.Player.GetPlayerId(targetSrc)
    if not targetPlayerId then
        Helix.TXAdmin.NotifyPlayer(src, "Target player not found", "error")
        return false
    end

    if Config.UseMySQL then
        MySQL.Async.execute('INSERT INTO property_keys (property_id, player_id, key_type) VALUES ((SELECT id FROM properties WHERE name = ?), ?, ?)',
            {propertyName, targetPlayerId, keyType or 'guest'}, function(insertId)
                if insertId then
                    Helix.TXAdmin.NotifyPlayer(src, "Property key given", "success")
                    Helix.TXAdmin.NotifyPlayer(targetSrc, string.format("Received key to %s", property.label), "success")
                    Helix.Logger.Info("Player %s gave property key to %s for %s", src, targetSrc, propertyName)
                    return true
                else
                    Helix.TXAdmin.NotifyPlayer(src, "Failed to give property key", "error")
                end
            end)
    else
        -- In memory storage would need to be implemented
        Helix.TXAdmin.NotifyPlayer(src, "Key system requires database", "error")
    end

    return false
end

-- Check if player has property key
function Helix.Housing.HasPropertyKey(src, propertyName)
    local playerId = Helix.Player.GetPlayerId(src)
    if not playerId then return false end

    if Config.UseMySQL then
        local result = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM property_keys pk JOIN properties p ON pk.property_id = p.id WHERE p.name = ? AND pk.player_id = ?',
            {propertyName, playerId})
        return result and result > 0
    end

    return false
end

-- Open property menu
function Helix.Housing.OpenPropertyMenu(src, propertyName)
    local property = Helix.Housing.GetProperty(propertyName)
    if not property then return false end

    TriggerClientEvent('helix:property:menu', src, property)
    return true
end

-- Load properties from database
function Helix.Housing.LoadPropertiesFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM properties', {}, function(results)
        if results then
            for _, propertyData in ipairs(results) do
                Helix.Housing.RegisterProperty({
                    name = propertyData.name,
                    label = propertyData.label or propertyData.name,
                    type = propertyData.type,
                    price = propertyData.price,
                    entrance = propertyData.entrance and json.decode(propertyData.entrance),
                    exit_location = propertyData.exit_location and json.decode(propertyData.exit_location),
                    garage = propertyData.garage and json.decode(propertyData.garage),
                    wardrobe = propertyData.wardrobe and json.decode(propertyData.wardrobe),
                    storage = propertyData.storage and json.decode(propertyData.storage),
                    owner = propertyData.owner,
                    rented = propertyData.rented == 1,
                    rent_price = propertyData.rent_price,
                    locked = propertyData.locked == 1,
                    furnished = propertyData.furnished == 1
                })
            end
            Helix.Logger.Info("Loaded %d properties from database", #results)
        end
    end)
end

-- Export functions
exports('RegisterProperty', Helix.Housing.RegisterProperty)
exports('GetProperty', Helix.Housing.GetProperty)
exports('GetAllProperties', Helix.Housing.GetAllProperties)
exports('BuyProperty', Helix.Housing.BuyProperty)
exports('SellProperty', Helix.Housing.SellProperty)
exports('EnterProperty', Helix.Housing.EnterProperty)
exports('ExitProperty', Helix.Housing.ExitProperty)
exports('ToggleLock', Helix.Housing.ToggleLock)
exports('GivePropertyKey', Helix.Housing.GivePropertyKey)
exports('OpenPropertyMenu', Helix.Housing.OpenPropertyMenu)
exports('GetPlayerProperties', Helix.Housing.GetPlayerProperties)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Housing.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Housing system: %s", err)
end)
