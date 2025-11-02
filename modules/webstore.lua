Helix.Webstore = {}

-- Webstore integration system for Helix-Core
-- Provides Tebex integration with item wrappers and obfuscated triggers

local itemWrappers = {}
local pendingDeliveries = {}
local deliveryQueue = {}

-- Initialize webstore system
function Helix.Webstore.Init()
    Helix.Logger.Info("Initializing Helix Webstore system...")

    -- Check if MySQL is available
    if not MySQL then
        Helix.Logger.Warn("MySQL not available - Webstore system disabled")
        Helix.Logger.Info("Webstore system initialized in offline mode")
        return
    end

    -- Create database tables if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `webstore_packages` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `package_id` varchar(50) NOT NULL,
                `name` varchar(100) NOT NULL,
                `description` text,
                `price` decimal(10,2) NOT NULL,
                `currency` varchar(10) NOT NULL DEFAULT 'USD',
                `items` text NOT NULL,
                `is_active` tinyint(1) DEFAULT 1,
                `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                UNIQUE KEY `package_id` (`package_id`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Webstore packages database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `webstore_deliveries` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `transaction_id` varchar(100) NOT NULL,
                `player_identifier` varchar(100) NOT NULL,
                `package_id` varchar(50) NOT NULL,
                `items_delivered` text,
                `status` enum('pending','processing','completed','failed') DEFAULT 'pending',
                `delivered_at` datetime DEFAULT NULL,
                `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                UNIQUE KEY `transaction_id` (`transaction_id`),
                KEY `player_identifier` (`player_identifier`),
                KEY `status` (`status`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Webstore deliveries database table created/verified")
            Helix.Webstore.LoadPackagesFromDatabase()
        end)
    else
        Helix.Webstore.LoadDefaultPackages()
    end

    -- Generate item wrappers
    Helix.Webstore.GenerateItemWrappers()

    -- Start delivery processor
    Citizen.CreateThread(function()
        while true do
            Helix.Webstore.ProcessDeliveryQueue()
            Citizen.Wait(30000) -- Process every 30 seconds
        end
    end)

    Helix.Logger.Info("Helix Webstore system initialized")
end

-- Generate obfuscated item wrappers
function Helix.Webstore.GenerateItemWrappers()
    Helix.Logger.Info("Generating item wrappers...")

    -- Get all items
    local allItems = Helix.Items.GetAllItems()

    for itemName, itemData in pairs(allItems) do
        -- Create obfuscated trigger
        local trigger = Helix.Webstore.GenerateObfuscatedTrigger(itemName)

        itemWrappers[itemName] = {
            trigger = trigger,
            item = itemName,
            name = itemData.label,
            price = itemData.price,
            category = itemData.category,
            weight = itemData.weight,
            max_amount = itemData.max_amount
        }

        -- Register trigger callback (only if function exists)
        if RegisterServerCallback then
            RegisterServerCallback('helix:webstore:deliver:' .. trigger, function(source, data)
                Helix.Webstore.DeliverItemWrapper(source, trigger, data)
            end)
        else
            Helix.Logger.Warn("RegisterServerCallback not available - webstore delivery disabled for %s", itemName)
        end
    end

    Helix.Logger.Info("Generated %d item wrappers", #itemWrappers)
end

-- Generate obfuscated trigger for item
function Helix.Webstore.GenerateObfuscatedTrigger(itemName)
    -- Create a consistent but obfuscated trigger based on item name
    local hash = GetHashKey(itemName)
    local trigger = string.format("ws_%08x_%s", math.abs(hash), string.sub(itemName, 1, 3))

    -- Add some randomness to prevent easy guessing
    local randomChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    local randomPart = ""
    for i = 1, 6 do
        local rand = math.random(1, #randomChars)
        randomPart = randomPart .. string.sub(randomChars, rand, rand)
    end

    return trigger .. "_" .. randomPart
end

-- Load default webstore packages
function Helix.Webstore.LoadDefaultPackages()
    -- Starter Package
    Helix.Webstore.RegisterPackage({
        package_id = 'starter_pack',
        name = 'Starter Package',
        description = 'Perfect for new players getting started',
        price = 4.99,
        currency = 'USD',
        items = {
            {item = 'bread', amount = 10},
            {item = 'water', amount = 10},
            {item = 'bandage', amount = 5}
        }
    })

    -- VIP Package
    Helix.Webstore.RegisterPackage({
        package_id = 'vip_pack',
        name = 'VIP Package',
        description = 'Exclusive VIP items and bonuses',
        price = 9.99,
        currency = 'USD',
        items = {
            {item = 'burger', amount = 25},
            {item = 'medkit', amount = 3},
            {item = 'repair_kit', amount = 2},
            {item = 'lockpick', amount = 5}
        }
    })

    -- Weapon Package
    Helix.Webstore.RegisterPackage({
        package_id = 'weapon_pack',
        name = 'Weapon Package',
        description = 'Complete weapon package with ammo',
        price = 14.99,
        currency = 'USD',
        items = {
            {item = 'weapon_pistol', amount = 1},
            {item = 'ammo_pistol', amount = 100}
        }
    })

    -- Money Package
    Helix.Webstore.RegisterPackage({
        package_id = 'money_pack_100k',
        name = '100K Cash Pack',
        description = 'Instant $100,000 in-game cash',
        price = 7.99,
        currency = 'USD',
        items = {
            {item = 'cash', amount = 100000}
        }
    })

    Helix.Logger.Info("Default webstore packages loaded")
end

-- Register webstore package
function Helix.Webstore.RegisterPackage(packageData)
    if not packageData.package_id then
        Helix.Logger.Error("Cannot register package: missing package_id")
        return false
    end

    local package = {
        package_id = packageData.package_id,
        name = packageData.name or packageData.package_id,
        description = packageData.description or '',
        price = packageData.price or 0.00,
        currency = packageData.currency or 'USD',
        items = packageData.items or {},
        is_active = packageData.is_active ~= false
    }

    if Config.UseMySQL then
        MySQL.Async.execute([[
            INSERT INTO webstore_packages (package_id, name, description, price, currency, items, is_active)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
            name = VALUES(name), description = VALUES(description), price = VALUES(price),
            currency = VALUES(currency), items = VALUES(items), is_active = VALUES(is_active)
        ]], {
            package.package_id, package.name, package.description, package.price,
            package.currency, json.encode(package.items), package.is_active and 1 or 0
        })
    end

    Helix.Logger.Debug("Registered webstore package: %s", packageData.package_id)
    return true
end

-- Get webstore package
function Helix.Webstore.GetPackage(packageId)
    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll('SELECT * FROM webstore_packages WHERE package_id = ? AND is_active = 1', {packageId})
        if result and result[1] then
            local package = result[1]
            package.items = json.decode(package.items)
            return package
        end
    end
    return nil
end

-- Get all webstore packages
function Helix.Webstore.GetAllPackages()
    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll('SELECT * FROM webstore_packages WHERE is_active = 1', {})
        if result then
            for _, package in ipairs(result) do
                package.items = json.decode(package.items)
            end
            return result
        end
    end
    return {}
end

-- Process Tebex webhook delivery
function Helix.Webstore.ProcessTebexWebhook(data)
    -- Verify webhook authenticity (this should be implemented with proper signature verification)
    if not Helix.Webstore.VerifyTebexWebhook(data) then
        Helix.Logger.Warn("Invalid Tebex webhook received")
        return {status = 'error', message = 'Invalid webhook'}
    end

    local transactionId = data.transaction_id
    local playerIdentifier = data.player_identifier
    local packageId = data.package_id

    -- Check if delivery already processed
    if Config.UseMySQL then
        local existing = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM webstore_deliveries WHERE transaction_id = ?', {transactionId})
        if existing and existing > 0 then
            return {status = 'already_processed', message = 'Transaction already processed'}
        end
    end

    -- Find player by identifier
    local targetSource = nil
    for _, playerId in ipairs(GetPlayers()) do
        for _, identifier in ipairs(GetPlayerIdentifiers(playerId)) do
            if identifier == playerIdentifier then
                targetSource = playerId
                break
            end
        end
        if targetSource then break end
    end

    if not targetSource then
        -- Player not online, queue for later delivery
        pendingDeliveries[transactionId] = {
            transaction_id = transactionId,
            player_identifier = playerIdentifier,
            package_id = packageId,
            timestamp = os.time()
        }

        if Config.UseMySQL then
            MySQL.Async.execute([[
                INSERT INTO webstore_deliveries (transaction_id, player_identifier, package_id, status)
                VALUES (?, ?, ?, 'pending')
            ]], {transactionId, playerIdentifier, packageId})
        end

        Helix.Logger.Info("Queued webstore delivery for offline player: %s", playerIdentifier)
        return {status = 'queued', message = 'Player not online, delivery queued'}
    end

    -- Process delivery immediately
    local success = Helix.Webstore.DeliverPackage(targetSource, packageId, transactionId)

    if success then
        if Config.UseMySQL then
            MySQL.Async.execute([[
                INSERT INTO webstore_deliveries (transaction_id, player_identifier, package_id, items_delivered, status, delivered_at)
                VALUES (?, ?, ?, ?, 'completed', NOW())
            ]], {transactionId, playerIdentifier, packageId, json.encode(success)})
        end

        Helix.Logger.Info("Processed webstore delivery: %s for player %s", transactionId, playerIdentifier)
        return {status = 'delivered', message = 'Package delivered successfully'}
    else
        if Config.UseMySQL then
            MySQL.Async.execute([[
                INSERT INTO webstore_deliveries (transaction_id, player_identifier, package_id, status)
                VALUES (?, ?, ?, 'failed')
            ]], {transactionId, playerIdentifier, packageId})
        end

        Helix.Logger.Warn("Failed to deliver webstore package: %s", transactionId)
        return {status = 'failed', message = 'Failed to deliver package'}
    end
end

-- Deliver package to player
function Helix.Webstore.DeliverPackage(source, packageId, transactionId)
    local package = Helix.Webstore.GetPackage(packageId)
    if not package then
        Helix.TXAdmin.NotifyPlayer(source, 'Package not found', 'error')
        return false
    end

    local deliveredItems = {}
    local failedItems = {}

    for _, itemData in ipairs(package.items) do
        local success = false

        if itemData.item == 'cash' then
            -- Special handling for cash
            success = Helix.Banking.AddMoney(source, itemData.amount)
        else
            -- Regular items
            success = Helix.Inventory.AddItem(source, itemData.item, itemData.amount)
        end

        if success then
            table.insert(deliveredItems, {
                item = itemData.item,
                amount = itemData.amount,
                success = true
            })
        else
            table.insert(failedItems, {
                item = itemData.item,
                amount = itemData.amount,
                success = false
            })
        end
    end

    -- Notify player
    if #deliveredItems > 0 then
        local message = string.format('Successfully received %s from webstore!', package.name)
        Helix.TXAdmin.NotifyPlayer(source, message, 'success')

        -- Detailed notification
        for _, item in ipairs(deliveredItems) do
            local itemData = Helix.Items.GetItem(item.item)
            local itemName = itemData and itemData.label or item.item
            Helix.TXAdmin.NotifyPlayer(source, string.format('Received: %dx %s', item.amount, itemName), 'info')
        end
    end

    if #failedItems > 0 then
        Helix.TXAdmin.NotifyPlayer(source, 'Some items could not be delivered to your inventory', 'warning')
    end

    -- Log the delivery
    if Helix.Staff.IsPlayerStaff(source) then
        Helix.Staff.LogAction(source, 'webstore_delivery', nil,
            string.format('Webstore delivery: %s (%s)', package.name, transactionId or 'unknown'), 'low')
    end

    return #failedItems == 0 and deliveredItems or false
end

-- Deliver item via wrapper trigger
function Helix.Webstore.DeliverItemWrapper(source, trigger, data)
    -- Verify authentication (this should be more robust in production)
    if not data.auth_token or data.auth_token ~= Helix.Webstore.GenerateAuthToken(source) then
        Helix.Logger.Warn("Invalid auth token for webstore delivery: %s", GetPlayerName(source))
        return {success = false, message = 'Authentication failed'}
    end

    local wrapper = Helix.Webstore.GetWrapperByTrigger(trigger)
    if not wrapper then
        return {success = false, message = 'Invalid item trigger'}
    end

    local amount = data.amount or 1
    local success = false

    if wrapper.item == 'cash' then
        success = Helix.Banking.AddMoney(source, amount)
    else
        success = Helix.Inventory.AddItem(source, wrapper.item, amount)
    end

    if success then
        local itemData = Helix.Items.GetItem(wrapper.item)
        local itemName = itemData and itemData.label or wrapper.item

        Helix.TXAdmin.NotifyPlayer(source, string.format('Received: %dx %s', amount, itemName), 'success')

        -- Log delivery
        Helix.Logger.Info("Webstore item delivery: %s received %dx %s", GetPlayerName(source), amount, wrapper.item)

        return {success = true, message = 'Item delivered successfully'}
    else
        return {success = false, message = 'Failed to deliver item'}
    end
end

-- Get wrapper by trigger
function Helix.Webstore.GetWrapperByTrigger(trigger)
    for itemName, wrapper in pairs(itemWrappers) do
        if wrapper.trigger == trigger then
            return wrapper
        end
    end
    return nil
end

-- Generate auth token for player
function Helix.Webstore.GenerateAuthToken(source)
    local identifiers = GetPlayerIdentifiers(source)
    local steamId = nil

    for _, identifier in ipairs(identifiers) do
        if string.sub(identifier, 1, 6) == 'steam:' then
            steamId = identifier
            break
        end
    end

    if not steamId then return nil end

    -- Create a time-based token (valid for 5 minutes)
    local timestamp = math.floor(os.time() / 300) * 300 -- Round to 5-minute intervals
    return string.format("%s_%d", steamId, timestamp)
end

-- Process delivery queue for offline players
function Helix.Webstore.ProcessDeliveryQueue()
    for transactionId, delivery in pairs(pendingDeliveries) do
        -- Check if player is now online
        local targetSource = nil
        for _, playerId in ipairs(GetPlayers()) do
            for _, identifier in ipairs(GetPlayerIdentifiers(playerId)) do
                if identifier == delivery.player_identifier then
                    targetSource = playerId
                    break
                end
            end
            if targetSource then break end
        end

        if targetSource then
            -- Player is now online, deliver package
            local success = Helix.Webstore.DeliverPackage(targetSource, delivery.package_id, transactionId)

            if success then
                if Config.UseMySQL then
                    MySQL.Async.execute([[
                        UPDATE webstore_deliveries SET status = 'completed', delivered_at = NOW(),
                        items_delivered = ? WHERE transaction_id = ?
                    ]], {json.encode(success), transactionId})
                end

                Helix.Logger.Info("Delivered queued webstore package to %s: %s", delivery.player_identifier, transactionId)
            else
                if Config.UseMySQL then
                    MySQL.Async.execute("UPDATE webstore_deliveries SET status = 'failed' WHERE transaction_id = ?",
                        {transactionId})
                end
            end

            -- Remove from pending deliveries
            pendingDeliveries[transactionId] = nil
        end
    end
end

-- Verify Tebex webhook (basic implementation)
function Helix.Webstore.VerifyTebexWebhook(data)
    -- In production, this should verify the webhook signature
    -- For now, just check if required fields are present
    return data.transaction_id and data.player_identifier and data.package_id
end

-- Load packages from database
function Helix.Webstore.LoadPackagesFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM webstore_packages WHERE is_active = 1', {}, function(results)
        if results then
            for _, package in ipairs(results) do
                package.items = json.decode(package.items)
                -- Packages are already loaded via RegisterPackage
            end
            Helix.Logger.Info("Loaded %d webstore packages from database", #results)
        end
    end)
end

-- Get webstore statistics
function Helix.Webstore.GetStats()
    local stats = {
        total_packages = 0,
        total_deliveries = 0,
        pending_deliveries = 0,
        total_revenue = 0
    }

    if Config.UseMySQL then
        stats.total_packages = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM webstore_packages WHERE is_active = 1') or 0
        stats.total_deliveries = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM webstore_deliveries WHERE status = "completed"') or 0
        stats.pending_deliveries = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM webstore_deliveries WHERE status = "pending"') or 0
        stats.total_revenue = MySQL.Sync.fetchScalar('SELECT SUM(price) FROM webstore_deliveries wd JOIN webstore_packages wp ON wd.package_id = wp.package_id WHERE wd.status = "completed"') or 0
    end

    return stats
end

-- Export functions
exports('GetWebstorePackage', Helix.Webstore.GetPackage)
exports('GetAllWebstorePackages', Helix.Webstore.GetAllPackages)
exports('RegisterWebstorePackage', Helix.Webstore.RegisterPackage)
exports('DeliverWebstorePackage', Helix.Webstore.DeliverPackage)
exports('GetItemWrapper', Helix.Webstore.GetWrapperByTrigger)
exports('ProcessTebexWebhook', Helix.Webstore.ProcessTebexWebhook)
exports('GetWebstoreStats', Helix.Webstore.GetStats)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Webstore.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Webstore system: %s", err)
end)
