Helix.Vehicles = {}

-- Comprehensive vehicles system for Helix-Core
-- Provides vehicle ownership, garages, spawning, and management

local vehicles = {}
local garages = {}
local playerVehicles = {}

-- Initialize vehicles system
function Helix.Vehicles.Init()
    Helix.Logger.Info("Initializing Helix Vehicles system...")

    -- Create database tables if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `vehicles` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `model` varchar(50) NOT NULL,
                `name` varchar(100) NOT NULL,
                `category` varchar(50) NOT NULL DEFAULT 'car',
                `price` int(11) NOT NULL DEFAULT 0,
                `dealer` varchar(100) DEFAULT NULL,
                PRIMARY KEY (`id`),
                UNIQUE KEY `model` (`model`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Vehicles database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `player_vehicles` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `player_id` int(11) NOT NULL,
                `model` varchar(50) NOT NULL,
                `plate` varchar(20) NOT NULL,
                `garage` varchar(50) DEFAULT 'default',
                `fuel` float DEFAULT 100.0,
                `engine` float DEFAULT 1000.0,
                `body` float DEFAULT 1000.0,
                `mods` text,
                `stored` tinyint(1) DEFAULT 1,
                `purchased_at` datetime DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                UNIQUE KEY `plate` (`plate`),
                KEY `player_id` (`player_id`),
                CONSTRAINT `fk_player_vehicles` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Player vehicles database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `garages` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `name` varchar(100) NOT NULL,
                `type` varchar(50) NOT NULL DEFAULT 'public',
                `location` text NOT NULL,
                `spawn_point` text,
                `marker` text,
                `blip` text,
                PRIMARY KEY (`id`),
                UNIQUE KEY `name` (`name`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Garages database table created/verified")
            Helix.Vehicles.LoadGaragesFromDatabase()
            Helix.Vehicles.LoadVehiclesFromDatabase()
        end)
    else
        Helix.Vehicles.LoadDefaultVehicles()
        Helix.Vehicles.LoadDefaultGarages()
    end

    Helix.Logger.Info("Helix Vehicles system initialized")
end

-- Load default vehicles
function Helix.Vehicles.LoadDefaultVehicles()
    -- Sedans
    Helix.Vehicles.RegisterVehicle({
        model = 'asea',
        name = 'Asea',
        category = 'sedans',
        price = 12000
    })

    Helix.Vehicles.RegisterVehicle({
        model = 'primo',
        name = 'Primo',
        category = 'sedans',
        price = 15000
    })

    -- Coupes
    Helix.Vehicles.RegisterVehicle({
        model = 'cogcabrio',
        name = 'Cognoscenti Cabrio',
        category = 'coupes',
        price = 45000
    })

    -- SUVs
    Helix.Vehicles.RegisterVehicle({
        model = 'baller',
        name = 'Baller',
        category = 'suvs',
        price = 22000
    })

    Helix.Vehicles.RegisterVehicle({
        model = 'cavalcade',
        name = 'Cavalcade',
        category = 'suvs',
        price = 25000
    })

    -- Sports
    Helix.Vehicles.RegisterVehicle({
        model = 'ninef',
        name = '9F',
        category = 'sports',
        price = 65000
    })

    Helix.Vehicles.RegisterVehicle({
        model = 'banshee',
        name = 'Banshee',
        category = 'sports',
        price = 70000
    })

    -- Motorcycles
    Helix.Vehicles.RegisterVehicle({
        model = 'bati',
        name = 'Bati 801',
        category = 'motorcycles',
        price = 15000
    })

    Helix.Vehicles.RegisterVehicle({
        model = 'akuma',
        name = 'Akuma',
        category = 'motorcycles',
        price = 18000
    })

    -- Emergency
    Helix.Vehicles.RegisterVehicle({
        model = 'police',
        name = 'Police Cruiser',
        category = 'emergency',
        price = 0,
        dealer = 'government'
    })

    Helix.Vehicles.RegisterVehicle({
        model = 'ambulance',
        name = 'Ambulance',
        category = 'emergency',
        price = 0,
        dealer = 'government'
    })

    Helix.Logger.Info("Default vehicles loaded")
end

-- Load default garages
function Helix.Vehicles.LoadDefaultGarages()
    -- Public Garage - Legion Square
    Helix.Vehicles.RegisterGarage({
        name = 'legion_square',
        type = 'public',
        label = 'Legion Square Garage',
        location = vector3(215.0, -809.0, 30.0),
        spawn_point = vector4(229.0, -803.0, 30.0, 160.0),
        marker = {type = 36, size = vector3(2.0, 2.0, 1.0), color = {r = 0, g, 255, b = 0, a = 100}},
        blip = {id = 357, color = 2, scale = 0.8}
    })

    -- Airport Garage
    Helix.Vehicles.RegisterGarage({
        name = 'airport',
        type = 'public',
        label = 'Los Santos International',
        location = vector3(-1037.0, -2737.0, 20.0),
        spawn_point = vector4(-1041.0, -2745.0, 20.0, 330.0),
        marker = {type = 36, size = vector3(2.0, 2.0, 1.0), color = {r = 0, g, 255, b = 0, a = 100}},
        blip = {id = 307, color = 2, scale = 0.8}
    })

    -- Police Garage
    Helix.Vehicles.RegisterGarage({
        name = 'police_garage',
        type = 'police',
        label = 'Police Garage',
        location = vector3(454.6, -1024.0, 28.5),
        spawn_point = vector4(438.4, -1018.3, 27.7, 90.0),
        marker = {type = 36, size = vector3(2.0, 2.0, 1.0), color = {r = 255, g, 0, b = 0, a = 100}},
        blip = {id = 60, color = 1, scale = 0.8}
    })

    -- Hospital Garage
    Helix.Vehicles.RegisterGarage({
        name = 'hospital_garage',
        type = 'ambulance',
        label = 'Hospital Garage',
        location = vector3(295.0, -605.0, 43.0),
        spawn_point = vector4(297.0, -616.0, 43.0, 70.0),
        marker = {type = 36, size = vector3(2.0, 2.0, 1.0), color = {r = 255, g, 0, b = 255, a = 100}},
        blip = {id = 61, color = 2, scale = 0.8}
    })

    Helix.Logger.Info("Default garages loaded")
end

-- Register a vehicle
function Helix.Vehicles.RegisterVehicle(vehicleData)
    if not vehicleData.model then
        Helix.Logger.Error("Cannot register vehicle: missing model")
        return false
    end

    vehicles[vehicleData.model] = {
        model = vehicleData.model,
        name = vehicleData.name or vehicleData.model,
        category = vehicleData.category or 'car',
        price = vehicleData.price or 0,
        dealer = vehicleData.dealer
    }

    Helix.Logger.Debug("Registered vehicle: %s", vehicleData.model)
    return true
end

-- Register a garage
function Helix.Vehicles.RegisterGarage(garageData)
    if not garageData.name then
        Helix.Logger.Error("Cannot register garage: missing name")
        return false
    end

    garages[garageData.name] = {
        name = garageData.name,
        type = garageData.type or 'public',
        label = garageData.label or garageData.name,
        location = garageData.location,
        spawn_point = garageData.spawn_point,
        marker = garageData.marker,
        blip = garageData.blip
    }

    -- Create blip if specified
    if garageData.blip and garageData.location then
        TriggerClientEvent('helix:garage:createBlip', -1, garageData)
    end

    Helix.Logger.Debug("Registered garage: %s", garageData.name)
    return true
end

-- Get vehicle data
function Helix.Vehicles.GetVehicle(model)
    return vehicles[model]
end

-- Get all vehicles
function Helix.Vehicles.GetAllVehicles()
    return vehicles
end

-- Get vehicles by category
function Helix.Vehicles.GetVehiclesByCategory(category)
    local categoryVehicles = {}
    for model, vehicle in pairs(vehicles) do
        if vehicle.category == category then
            categoryVehicles[model] = vehicle
        end
    end
    return categoryVehicles
end

-- Get garage data
function Helix.Vehicles.GetGarage(name)
    return garages[name]
end

-- Get all garages
function Helix.Vehicles.GetAllGarages()
    return garages
end

-- Get player vehicles
function Helix.Vehicles.GetPlayerVehicles(src)
    local playerId = Helix.Player.GetPlayerId(src)
    if not playerId then return {} end

    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll('SELECT * FROM player_vehicles WHERE player_id = ? AND stored = 1', {playerId})
        return result or {}
    else
        return playerVehicles[playerId] or {}
    end
end

-- Buy vehicle
function Helix.Vehicles.BuyVehicle(src, model, garage)
    local vehicle = Helix.Vehicles.GetVehicle(model)
    if not vehicle then
        Helix.TXAdmin.NotifyPlayer(src, "Vehicle not found", "error")
        return false
    end

    if vehicle.price <= 0 then
        Helix.TXAdmin.NotifyPlayer(src, "This vehicle is not for sale", "error")
        return false
    end

    -- Check if player can afford
    if not Helix.Banking.CanAfford(src, vehicle.price) then
        Helix.TXAdmin.NotifyPlayer(src, "You cannot afford this vehicle", "error")
        return false
    end

    -- Check if player already owns this vehicle
    local playerVehicles = Helix.Vehicles.GetPlayerVehicles(src)
    for _, pVehicle in ipairs(playerVehicles) do
        if pVehicle.model == model then
            Helix.TXAdmin.NotifyPlayer(src, "You already own this vehicle", "error")
            return false
        end
    end

    -- Process purchase
    if Helix.Banking.RemoveMoney(src, vehicle.price) then
        local playerId = Helix.Player.GetPlayerId(src)
        local plate = Helix.Vehicles.GeneratePlate()

        if Config.UseMySQL then
            MySQL.Async.execute('INSERT INTO player_vehicles (player_id, model, plate, garage) VALUES (?, ?, ?, ?)',
                {playerId, model, plate, garage or 'default'}, function(insertId)
                    if insertId then
                        Helix.TXAdmin.NotifyPlayer(src, string.format("Purchased %s for $%d", vehicle.name, vehicle.price), "success")
                        Helix.Logger.Info("Player %s bought vehicle %s for $%d", src, model, vehicle.price)
                        return true
                    else
                        Helix.Banking.AddMoney(src, vehicle.price) -- Refund
                        Helix.TXAdmin.NotifyPlayer(src, "Failed to register vehicle ownership", "error")
                    end
                end)
        else
            -- Store in memory
            if not playerVehicles[playerId] then
                playerVehicles[playerId] = {}
            end
            table.insert(playerVehicles[playerId], {
                model = model,
                plate = plate,
                garage = garage or 'default',
                fuel = 100.0,
                engine = 1000.0,
                body = 1000.0,
                stored = true
            })
            Helix.TXAdmin.NotifyPlayer(src, string.format("Purchased %s for $%d", vehicle.name, vehicle.price), "success")
            return true
        end
    else
        Helix.TXAdmin.NotifyPlayer(src, "Payment failed", "error")
    end

    return false
end

-- Spawn vehicle
function Helix.Vehicles.SpawnVehicle(src, plate, garageName)
    local playerId = Helix.Player.GetPlayerId(src)
    if not playerId then return false end

    local vehicleData
    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll('SELECT * FROM player_vehicles WHERE player_id = ? AND plate = ? AND stored = 1',
            {playerId, plate})
        vehicleData = result and result[1]
    else
        local pVehicles = playerVehicles[playerId] or {}
        for _, vehicle in ipairs(pVehicles) do
            if vehicle.plate == plate and vehicle.stored then
                vehicleData = vehicle
                break
            end
        end
    end

    if not vehicleData then
        Helix.TXAdmin.NotifyPlayer(src, "Vehicle not found or not stored", "error")
        return false
    end

    local garage = Helix.Vehicles.GetGarage(garageName or vehicleData.garage)
    if not garage or not garage.spawn_point then
        Helix.TXAdmin.NotifyPlayer(src, "Garage not available", "error")
        return false
    end

    -- Check if vehicle is already spawned
    local spawned = Helix.Vehicles.IsVehicleSpawned(plate)
    if spawned then
        Helix.TXAdmin.NotifyPlayer(src, "Vehicle is already spawned", "error")
        return false
    end

    -- Spawn vehicle
    TriggerClientEvent('helix:vehicle:spawn', src, {
        model = vehicleData.model,
        plate = plate,
        spawnPoint = garage.spawn_point,
        fuel = vehicleData.fuel or 100.0,
        engine = vehicleData.engine or 1000.0,
        body = vehicleData.body or 1000.0,
        mods = vehicleData.mods and json.decode(vehicleData.mods) or {}
    })

    -- Mark as not stored
    if Config.UseMySQL then
        MySQL.Async.execute('UPDATE player_vehicles SET stored = 0 WHERE plate = ?', {plate})
    else
        vehicleData.stored = false
    end

    Helix.TXAdmin.NotifyPlayer(src, "Vehicle spawned", "success")
    Helix.Logger.Info("Player %s spawned vehicle %s", src, plate)
    return true
end

-- Store vehicle
function Helix.Vehicles.StoreVehicle(src, plate, garageName)
    local playerId = Helix.Player.GetPlayerId(src)
    if not playerId then return false end

    local garage = Helix.Vehicles.GetGarage(garageName)
    if not garage then
        Helix.TXAdmin.NotifyPlayer(src, "Garage not available", "error")
        return false
    end

    -- Get vehicle data and update storage status
    if Config.UseMySQL then
        MySQL.Async.execute('UPDATE player_vehicles SET stored = 1, garage = ? WHERE player_id = ? AND plate = ? AND stored = 0',
            {garageName, playerId, plate}, function(affectedRows)
                if affectedRows > 0 then
                    Helix.TXAdmin.NotifyPlayer(src, "Vehicle stored", "success")
                    Helix.Logger.Info("Player %s stored vehicle %s", src, plate)
                    return true
                else
                    Helix.TXAdmin.NotifyPlayer(src, "Vehicle not found or not spawned", "error")
                end
            end)
    else
        local pVehicles = playerVehicles[playerId] or {}
        for _, vehicle in ipairs(pVehicles) do
            if vehicle.plate == plate and not vehicle.stored then
                vehicle.stored = true
                vehicle.garage = garageName
                Helix.TXAdmin.NotifyPlayer(src, "Vehicle stored", "success")
                return true
            end
        end
        Helix.TXAdmin.NotifyPlayer(src, "Vehicle not found or not spawned", "error")
    end

    return false
end

-- Generate random license plate
function Helix.Vehicles.GeneratePlate()
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local plate = ""
    for i = 1, 8 do
        local rand = math.random(1, #chars)
        plate = plate .. string.sub(chars, rand, rand)
    end
    return plate
end

-- Check if vehicle is spawned
function Helix.Vehicles.IsVehicleSpawned(plate)
    -- This would need to be implemented with client-side tracking
    -- For now, we'll assume vehicles can be spawned
    return false
end

-- Open garage menu
function Helix.Vehicles.OpenGarage(src, garageName)
    local garage = Helix.Vehicles.GetGarage(garageName)
    if not garage then
        Helix.TXAdmin.NotifyPlayer(src, "Garage not found", "error")
        return false
    end

    -- Check if player has access to this garage type
    if garage.type ~= 'public' then
        local job = Helix.Player.GetJob(src)
        if job.name ~= garage.type then
            Helix.TXAdmin.NotifyPlayer(src, "You don't have access to this garage", "error")
            return false
        end
    end

    local playerVehicles = Helix.Vehicles.GetPlayerVehicles(src)
    TriggerClientEvent('helix:garage:open', src, {
        garage = garage,
        vehicles = playerVehicles
    })

    return true
end

-- Load garages from database
function Helix.Vehicles.LoadGaragesFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM garages', {}, function(results)
        if results then
            for _, garageData in ipairs(results) do
                Helix.Vehicles.RegisterGarage({
                    name = garageData.name,
                    type = garageData.type,
                    label = garageData.label,
                    location = json.decode(garageData.location),
                    spawn_point = garageData.spawn_point and json.decode(garageData.spawn_point),
                    marker = garageData.marker and json.decode(garageData.marker),
                    blip = garageData.blip and json.decode(garageData.blip)
                })
            end
            Helix.Logger.Info("Loaded %d garages from database", #results)
        end
    end)
end

-- Load vehicles from database
function Helix.Vehicles.LoadVehiclesFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM vehicles', {}, function(results)
        if results then
            for _, vehicleData in ipairs(results) do
                Helix.Vehicles.RegisterVehicle({
                    model = vehicleData.model,
                    name = vehicleData.name,
                    category = vehicleData.category,
                    price = vehicleData.price,
                    dealer = vehicleData.dealer
                })
            end
            Helix.Logger.Info("Loaded %d vehicles from database", #results)
        end
    end)
end

-- Export functions
exports('RegisterVehicle', Helix.Vehicles.RegisterVehicle)
exports('RegisterGarage', Helix.Vehicles.RegisterGarage)
exports('GetVehicle', Helix.Vehicles.GetVehicle)
exports('GetAllVehicles', Helix.Vehicles.GetAllVehicles)
exports('BuyVehicle', Helix.Vehicles.BuyVehicle)
exports('SpawnVehicle', Helix.Vehicles.SpawnVehicle)
exports('StoreVehicle', Helix.Vehicles.StoreVehicle)
exports('OpenGarage', Helix.Vehicles.OpenGarage)
exports('GetPlayerVehicles', Helix.Vehicles.GetPlayerVehicles)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Vehicles.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Vehicles system: %s", err)
end)
