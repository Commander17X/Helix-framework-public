-- Helix-Core | Server side

-- Initialize core systems (logger initializes itself with config values)

-- Graceful shutdown handler
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        Helix.Logger.Info("Helix-Core shutting down...")
        Helix.CoreManager.GracefulShutdown()
    end
end)

-- Example exportable function
function Helix.GetPlayerIdentifiers(src)
    local ids = GetPlayerIdentifiers(src)
    return ids
end
exports('GetPlayerIdentifiers', Helix.GetPlayerIdentifiers)

-- Player join/leave events
AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    local src = source
    deferrals.defer()
    deferrals.update(("Loading %s..."):format(Config.FrameworkName))

    -- Use thread pool for database operations to prevent blocking
    Helix.CoreManager.ExecuteInPool('database', function()
        Helix.Logger.TryCatch(function()
            -- Register player if using database
            if Config.UseMySQL then
                Helix.Players.RegisterPlayer(src)

                -- Load player data after registration
                Citizen.Wait(100) -- Small delay to ensure registration completes
                Helix.Inventory.LoadInventory(src)
                Helix.Jobs.LoadJob(src)
                Helix.Banking.LoadAccount(src)
            end
            return true
        end, function(err)
            Helix.Logger.Error("Error loading player %s: %s", src, err)
            return false
        end)
    end, function(success)
        if success then
            Helix.Logger.Info("Player %s data loaded successfully", src)
        else
            Helix.Logger.Warn("Failed to load data for player %s", src)
        end
        deferrals.done()
    end)
end)

AddEventHandler('playerDropped', function(reason)
    local src = source
    Helix.Logger.Info("Player %s disconnected: %s", src, reason)

    -- Update playtime if using database
    if Config.UseMySQL then
        Helix.Logger.TryCatch(function()
            local playerData = Helix.Players.GetPlayer(src)
            if playerData.id then
                -- Could add playtime tracking here
            end
        end, function(err)
            Helix.Logger.Error("Failed to update player playtime: %s", err)
        end)
    end
end)

-- Example command
RegisterCommand('helixid', function(src)
    Helix.Logger.TryCatch(function()
        local ids = Helix.GetPlayerIdentifiers(src)
        Helix.Logger.Info("Player %s identifiers: %s", src, table.concat(ids, ", "))
    end, function(err)
        Helix.Logger.Error("Failed to get player identifiers: %s", err)
    end)
end)

Helix.Logger.Info("Helix-Core initialized successfully ✅")
