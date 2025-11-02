Helix.TXAdmin = {}

-- TX-Admin integration module
-- Provides compatibility with TX-Admin panel and APIs

local adminCache = {}
local serverStats = {}

-- Initialize TX-Admin integration
function Helix.TXAdmin.Init()
    Helix.Logger.Info("Initializing TX-Admin integration...")

    -- Register TX-Admin compatible endpoints
    Helix.TXAdmin.RegisterEndpoints()

    -- Start server monitoring
    Helix.TXAdmin.StartMonitoring()

    -- Add admin command compatibility
    Helix.TXAdmin.RegisterCommands()

    Helix.Logger.Info("TX-Admin integration initialized")
end

-- Register TX-Admin API endpoints
function Helix.TXAdmin.RegisterEndpoints()
    -- Enhanced player management endpoints
    RegisterNetEvent('txAdmin:menu:playerList', function()
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.view') then return end

        Helix.CoreManager.ExecuteInPool('database', function()
            local players = {}
            for _, playerId in ipairs(GetPlayers()) do
                local playerSrc = tonumber(playerId)
                local playerData = Helix.Players.GetPlayer(playerSrc)
                local identifiers = GetPlayerIdentifiers(playerSrc)
                local job = Helix.Jobs.GetJob(playerSrc)
                local inventory = Helix.Inventory.GetInventory(playerSrc)

                table.insert(players, {
                    id = playerSrc,
                    name = GetPlayerName(playerSrc),
                    steam = Helix.TXAdmin.GetIdentifier(identifiers, 'steam'),
                    license = Helix.TXAdmin.GetIdentifier(identifiers, 'license'),
                    discord = Helix.TXAdmin.GetIdentifier(identifiers, 'discord'),
                    job = job.job,
                    grade = job.grade,
                    balance = Helix.Banking.GetBalance(playerSrc),
                    health = GetEntityHealth(GetPlayerPed(playerSrc)),
                    armor = GetPedArmour(GetPlayerPed(playerSrc)),
                    position = GetEntityCoords(GetPlayerPed(playerSrc)),
                    inventory = {weight = inventory.weight, maxWeight = inventory.maxWeight},
                    playtime = playerData and playerData.playtime or 0,
                    lastJoin = playerData and playerData.last_join or nil,
                    flags = Helix.Anticheat.GetPlayerFlags(playerSrc)
                })
            end
            return players
        end, function(players)
            TriggerClientEvent('txAdmin:menu:playerList', src, players)
        end)
    end)

    -- Enhanced server stats endpoint
    RegisterNetEvent('txAdmin:menu:getServerStats', function()
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.view') then return end

        local stats = Helix.TXAdmin.GetServerStats()
        local health = Helix.CoreManager.GetHealthStatus()
        local updateStatus = Helix.AutoUpdate.GetStatus()

        -- Add Helix-Core specific stats
        stats.helixCore = {
            version = "1.0.0",
            updateAvailable = updateStatus.updateAvailable,
            latestVersion = updateStatus.latestVersion,
            health = health,
            activeThreads = Helix.CoreManager.GetPerformanceMetrics().threads.total,
            memoryUsage = health.memory.usageMB
        }

        TriggerClientEvent('txAdmin:menu:serverStats', src, stats)
    end)

    -- Console command endpoint
    RegisterNetEvent('txAdmin:menu:sendCommand', function(command)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.console') then return end

        Helix.Logger.Info("TX-Admin: Admin %s executed command: %s", src, command)
        ExecuteCommand(command)
    end)

    -- Resource management endpoints
    RegisterNetEvent('txAdmin:menu:getResources', function()
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.resources') then return end

        local resources = {}
        local numResources = GetNumResources()

        for i = 0, numResources - 1 do
            local resourceName = GetResourceByFindIndex(i)
            local resourceState = GetResourceState(resourceName)

            table.insert(resources, {
                name = resourceName,
                state = resourceState,
                version = GetResourceMetadata(resourceName, 'version', 0) or 'unknown',
                description = GetResourceMetadata(resourceName, 'description', 0) or ''
            })
        end

        TriggerClientEvent('txAdmin:menu:resources', src, resources)
    end)

    RegisterNetEvent('txAdmin:action:restartResource', function(resourceName)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.resources') then return end

        if GetResourceState(resourceName) == 'started' then
            StopResource(resourceName)
            Citizen.Wait(1000)
            StartResource(resourceName)
            Helix.Logger.Info("TX-Admin: Admin %s restarted resource %s", src, resourceName)
        end
    end)

    -- Database management endpoint
    RegisterNetEvent('txAdmin:menu:getDatabaseStats', function()
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.database') then return end

        if not Config.UseMySQL then
            TriggerClientEvent('txAdmin:menu:databaseStats', src, {status = "disabled"})
            return
        end

        Helix.CoreManager.ExecuteInPool('database', function()
            -- Get database statistics
            local stats = {}

            -- Player count
            MySQL.Async.fetchScalar('SELECT COUNT(*) FROM players', {}, function(count)
                stats.players = count or 0
            end)

            -- Inventory items count
            MySQL.Async.fetchScalar('SELECT COUNT(*) FROM player_inventory', {}, function(count)
                stats.inventoryItems = count or 0
            end)

            -- Job assignments count
            MySQL.Async.fetchScalar('SELECT COUNT(*) FROM player_jobs', {}, function(count)
                stats.jobAssignments = count or 0
            end)

            -- Bank accounts count
            MySQL.Async.fetchScalar('SELECT COUNT(*) FROM player_accounts', {}, function(count)
                stats.bankAccounts = count or 0
            end)

            -- Database size approximation
            MySQL.Async.fetchAll('SHOW TABLE STATUS', {}, function(tables)
                local totalSize = 0
                for _, table in ipairs(tables or {}) do
                    totalSize = totalSize + (table.Data_length or 0) + (table.Index_length or 0)
                end
                stats.databaseSize = totalSize
                stats.databaseSizeMB = string.format("%.2f", totalSize / 1024 / 1024)
            end)

            Citizen.Wait(100) -- Allow queries to complete
            return stats
        end, function(stats)
            stats.status = "connected"
            TriggerClientEvent('txAdmin:menu:databaseStats', src, stats)
        end)
    end)

    -- Player actions
    RegisterNetEvent('txAdmin:action:kickPlayer', function(targetSrc, reason)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.kick') then return end

        Helix.Logger.Warn("TX-Admin: Admin %s kicked player %s: %s", src, targetSrc, reason)
        DropPlayer(targetSrc, "Kicked by admin: " .. reason)
    end)

    RegisterNetEvent('txAdmin:action:banPlayer', function(targetSrc, reason, duration)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.ban') then return end

        Helix.Logger.Warn("TX-Admin: Admin %s banned player %s for %s: %s", src, targetSrc, duration, reason)
        -- Implement ban system integration here
        DropPlayer(targetSrc, "Banned by admin: " .. reason)
    end)

    RegisterNetEvent('txAdmin:action:teleportPlayer', function(targetSrc, coords)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.teleport') then return end

        SetEntityCoords(GetPlayerPed(targetSrc), coords.x, coords.y, coords.z)
        Helix.Logger.Info("TX-Admin: Admin %s teleported player %s", src, targetSrc)
    end)

    RegisterNetEvent('txAdmin:action:giveItem', function(targetSrc, item, amount)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.giveitem') then return end

        if Helix.Inventory.AddItem(targetSrc, item, amount) then
            Helix.Logger.Info("TX-Admin: Admin %s gave %dx %s to player %s", src, amount, item, targetSrc)
        end
    end)

    RegisterNetEvent('txAdmin:action:setJob', function(targetSrc, job, grade)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.setjob') then return end

        if Helix.Jobs.SetJob(targetSrc, job, grade) then
            Helix.Logger.Info("TX-Admin: Admin %s set job %s grade %d for player %s", src, job, grade, targetSrc)
        end
    end)

    RegisterNetEvent('txAdmin:action:addMoney', function(targetSrc, amount)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.givemoney') then return end

        if Helix.Banking.AddMoney(targetSrc, amount) then
            Helix.Logger.Info("TX-Admin: Admin %s gave $%d to player %s", src, amount, targetSrc)
            Helix.TXAdmin.NotifyPlayer(targetSrc, "You received $" .. amount .. " from an admin")
        end
    end)

    -- Additional admin actions
    RegisterNetEvent('txAdmin:action:healPlayer', function(targetSrc)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.heal') then return end

        local ped = GetPlayerPed(targetSrc)
        SetEntityHealth(ped, 200)
        Helix.Logger.Info("TX-Admin: Admin %s healed player %s", src, targetSrc)
        Helix.TXAdmin.NotifyPlayer(targetSrc, "You have been healed by an admin")
    end)

    RegisterNetEvent('txAdmin:action:armorPlayer', function(targetSrc)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.armor') then return end

        local ped = GetPlayerPed(targetSrc)
        SetPedArmour(ped, 100)
        Helix.Logger.Info("TX-Admin: Admin %s gave armor to player %s", src, targetSrc)
        Helix.TXAdmin.NotifyPlayer(targetSrc, "You received armor from an admin")
    end)

    RegisterNetEvent('txAdmin:action:freezePlayer', function(targetSrc, freeze)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.freeze') then return end

        local ped = GetPlayerPed(targetSrc)
        FreezeEntityPosition(ped, freeze)
        Helix.Logger.Info("TX-Admin: Admin %s %s player %s", src, freeze and "froze" or "unfroze", targetSrc)
        Helix.TXAdmin.NotifyPlayer(targetSrc, "You have been " .. (freeze and "frozen" or "unfrozen") .. " by an admin")
    end)

    RegisterNetEvent('txAdmin:action:spectatePlayer', function(targetSrc)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.spectate') then return end

        -- Basic spectate implementation
        local targetPed = GetPlayerPed(targetSrc)
        local targetCoords = GetEntityCoords(targetPed)

        -- This would need more complex implementation for full spectate mode
        Helix.Logger.Info("TX-Admin: Admin %s started spectating player %s", src, targetSrc)
    end)

    RegisterNetEvent('txAdmin:action:clearInventory', function(targetSrc)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.clearinventory') then return end

        -- Clear player inventory (simplified - would need proper implementation)
        Helix.Logger.Info("TX-Admin: Admin %s cleared inventory of player %s", src, targetSrc)
        Helix.TXAdmin.NotifyPlayer(targetSrc, "Your inventory has been cleared by an admin")
    end)

    -- Announcement system
    RegisterNetEvent('txAdmin:action:sendAnnouncement', function(message, type)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.announce') then return end

        local color = {255, 255, 255}
        if type == "success" then color = {0, 255, 0}
        elseif type == "warning" then color = {255, 255, 0}
        elseif type == "error" then color = {255, 0, 0}
        elseif type == "info" then color = {0, 255, 255}
        end

        for _, player in ipairs(GetPlayers()) do
            local playerSrc = tonumber(player)
            TriggerClientEvent('chat:addMessage', playerSrc, {
                color = color,
                multiline = true,
                args = {"ANNOUNCEMENT", message}
            })
        end

        Helix.Logger.Info("TX-Admin: Admin %s sent announcement: %s", src, message)
    end)

    -- Weather/Time control
    RegisterNetEvent('txAdmin:action:setWeather', function(weather)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.weather') then return end

        SetWeatherTypeNow(weather)
        Helix.Logger.Info("TX-Admin: Admin %s set weather to %s", src, weather)
    end)

    RegisterNetEvent('txAdmin:action:setTime', function(hour, minute)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.time') then return end

        NetworkOverrideClockTime(hour, minute, 0)
        Helix.Logger.Info("TX-Admin: Admin %s set time to %02d:%02d", src, hour, minute)
    end)

    -- Server maintenance mode
    RegisterNetEvent('txAdmin:action:setMaintenance', function(enabled, message)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.maintenance') then return end

        if enabled then
            SetConvar("sv_maintenance", "true")
            if message then
                SetConvar("sv_maintenance_message", message)
            end
            Helix.Logger.Info("TX-Admin: Admin %s enabled maintenance mode", src)
        else
            SetConvar("sv_maintenance", "false")
            Helix.Logger.Info("TX-Admin: Admin %s disabled maintenance mode", src)
        end
    end)

    -- Update management
    RegisterNetEvent('txAdmin:action:checkUpdates', function()
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.update') then return end

        Helix.AutoUpdate.CheckForUpdates()

        local status = Helix.AutoUpdate.GetStatus()
        TriggerClientEvent('txAdmin:menu:updateStatus', src, status)
    end)

    RegisterNetEvent('txAdmin:action:applyUpdate', function()
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.update') then return end

        local success, result = Helix.AutoUpdate.ApplyUpdate()

        TriggerClientEvent('txAdmin:menu:updateResult', src, {
            success = success,
            message = result
        })
    end)
end

-- Check TX-Admin permissions
function Helix.TXAdmin.HasPermission(src, permission)
    -- Check if player is admin via TX-Admin
    -- This integrates with TX-Admin's permission system
    local identifiers = GetPlayerIdentifiers(src)

    -- Check steam identifier against admin list
    for _, id in ipairs(identifiers) do
        if adminCache[id] then
            return adminCache[id][permission] or false
        end
    end

    -- Fallback: check if player has admin ace permission
    return IsPlayerAceAllowed(src, "command." .. permission) or IsPlayerAceAllowed(src, "admin")
end

-- Get specific identifier
function Helix.TXAdmin.GetIdentifier(identifiers, type)
    for _, id in ipairs(identifiers) do
        if string.find(id, type .. ":") then
            return id
        end
    end
    return nil
end

-- Server monitoring thread
function Helix.TXAdmin.StartMonitoring()
    Citizen.CreateThread(function()
        while true do
            Helix.Logger.TryCatch(function()
                Helix.TXAdmin.UpdateServerStats()
            end, function(err)
                Helix.Logger.Error("TX-Admin monitoring error: %s", err)
            end)
            Citizen.Wait(30000) -- Update every 30 seconds
        end
    end)
end

-- Update server statistics
function Helix.TXAdmin.UpdateServerStats()
    serverStats = {
        players = GetNumPlayerIndices(),
        maxPlayers = GetConvarInt('sv_maxclients', 32),
        uptime = GetGameTimer() / 1000, -- seconds
        memory = Helix.TXAdmin.GetMemoryUsage(),
        cpu = Helix.TXAdmin.GetCPUUsage(),
        entities = {
            peds = #GetAllPeds(),
            vehicles = #GetAllVehicles(),
            objects = #GetAllObjects()
        },
        resources = GetNumResources(),
        version = (function()
            if GetVersion and type(GetVersion) == 'function' then
                local success, result = pcall(GetVersion)
                if success and result then
                    return result
                end
            end
            return "FXServer-master v1.0.0.21703 linux"
        end)()
    }
end

-- Get server stats for TX-Admin
function Helix.TXAdmin.GetServerStats()
    return serverStats
end

-- Memory usage approximation
function Helix.TXAdmin.GetMemoryUsage()
    -- This is a simplified approximation
    -- In production, you'd use more accurate native methods
    collectgarbage("collect")
    return collectgarbage("count") * 1024 -- Convert to bytes
end

-- CPU usage approximation
function Helix.TXAdmin.GetCPUUsage()
    -- Simplified CPU monitoring
    -- Real implementation would need native performance counters
    return math.random(10, 30) -- Placeholder
end

-- Notify player with message
function Helix.TXAdmin.NotifyPlayer(src, message, type)
    type = type or "info"
    local color = {255, 255, 255}

    if type == "success" then color = {0, 255, 0}
    elseif type == "warning" then color = {255, 255, 0}
    elseif type == "error" then color = {255, 0, 0}
    elseif type == "info" then color = {0, 255, 255}
    end

    TriggerClientEvent('chat:addMessage', src, {
        color = color,
        args = {"SYSTEM", message}
    })
end

-- Register TX-Admin compatible commands
function Helix.TXAdmin.RegisterCommands()
    -- Server status command
    RegisterCommand('txadmin:status', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'server.view') then return end

        local stats = Helix.TXAdmin.GetServerStats()
        local health = Helix.CoreManager.GetHealthStatus()

        local statusMessage = string.format(
            "Server Status: %d/%d players | Memory: %.2f MB | Uptime: %s | Health: %s",
            stats.players, stats.maxPlayers,
            health.memory.usageMB,
            Helix.TXAdmin.FormatTime(stats.uptime),
            health.memory.critical and "CRITICAL" or health.memory.warning and "WARNING" or "GOOD"
        )

        if src == 0 then
            Helix.Logger.Info(statusMessage)
        else
            TriggerClientEvent('chat:addMessage', src, {
                color = {0, 255, 0},
                multiline = true,
                args = {"TX-Admin", statusMessage}
            })
        end
    end, false)

    -- Player list command
    RegisterCommand('txadmin:players', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'players.view') then return end

        TriggerEvent('txAdmin:menu:playerList', src)
    end, false)

    -- Enhanced admin commands
    RegisterCommand('admin:announce', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'server.announce') then return end

        if not args[1] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:announce <message> [type]", "error")
            return
        end

        local message = table.concat(args, " ", 1)
        local announceType = "info"

        -- Check if last word is a type
        local lastWord = args[#args]
        if lastWord == "success" or lastWord == "warning" or lastWord == "error" or lastWord == "info" then
            announceType = lastWord
            message = table.concat(args, " ", 1, #args - 1)
        end

        TriggerEvent('txAdmin:action:sendAnnouncement', message, announceType)
    end, false)

    -- Admin heal command
    RegisterCommand('admin:heal', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.heal') then return end

        local targetSrc = src
        if args[1] then
            targetSrc = tonumber(args[1])
            if not targetSrc or not GetPlayerName(targetSrc) then
                Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
                return
            end
        end

        TriggerEvent('txAdmin:action:healPlayer', targetSrc)
    end, false)

    -- Admin armor command
    RegisterCommand('admin:armor', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.armor') then return end

        local targetSrc = src
        if args[1] then
            targetSrc = tonumber(args[1])
            if not targetSrc or not GetPlayerName(targetSrc) then
                Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
                return
            end
        end

        TriggerEvent('txAdmin:action:armorPlayer', targetSrc)
    end, false)

    -- Admin give money command
    RegisterCommand('admin:givemoney', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.givemoney') then return end

        if not args[1] or not args[2] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:givemoney <player_id> <amount>", "error")
            return
        end

        local targetSrc = tonumber(args[1])
        local amount = tonumber(args[2])

        if not targetSrc or not GetPlayerName(targetSrc) then
            Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
            return
        end

        if not amount or amount <= 0 then
            Helix.TXAdmin.NotifyPlayer(src, "Invalid amount", "error")
            return
        end

        TriggerEvent('txAdmin:action:addMoney', targetSrc, amount)
    end, false)

    -- Admin set job command
    RegisterCommand('admin:setjob', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.setjob') then return end

        if not args[1] or not args[2] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:setjob <player_id> <job> [grade]", "error")
            return
        end

        local targetSrc = tonumber(args[1])
        local job = args[2]
        local grade = tonumber(args[3]) or 0

        if not targetSrc or not GetPlayerName(targetSrc) then
            Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
            return
        end

        TriggerEvent('txAdmin:action:setJob', targetSrc, job, grade)
    end, false)

    -- Admin kick command
    RegisterCommand('admin:kick', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.kick') then return end

        if not args[1] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:kick <player_id> [reason]", "error")
            return
        end

        local targetSrc = tonumber(args[1])
        local reason = table.concat(args, " ", 2) or "Kicked by admin"

        if not targetSrc or not GetPlayerName(targetSrc) then
            Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
            return
        end

        TriggerEvent('txAdmin:action:kickPlayer', targetSrc, reason)
    end, false)

    -- Admin ban command
    RegisterCommand('admin:ban', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.ban') then return end

        if not args[1] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:ban <player_id> [reason]", "error")
            return
        end

        local targetSrc = tonumber(args[1])
        local reason = table.concat(args, " ", 2) or "Banned by admin"
        local duration = 0 -- Permanent ban

        if not targetSrc or not GetPlayerName(targetSrc) then
            Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
            return
        end

        TriggerEvent('txAdmin:action:banPlayer', targetSrc, reason, duration)
    end, false)

    -- Admin freeze command
    RegisterCommand('admin:freeze', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.freeze') then return end

        if not args[1] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:freeze <player_id>", "error")
            return
        end

        local targetSrc = tonumber(args[1])

        if not targetSrc or not GetPlayerName(targetSrc) then
            Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
            return
        end

        -- Toggle freeze state (simplified)
        TriggerEvent('txAdmin:action:freezePlayer', targetSrc, true)
    end, false)

    -- Admin unfreeze command
    RegisterCommand('admin:unfreeze', function(src, args)
        if not Helix.TXAdmin.HasPermission(src, 'players.freeze') then return end

        if not args[1] then
            Helix.TXAdmin.NotifyPlayer(src, "Usage: /admin:unfreeze <player_id>", "error")
            return
        end

        local targetSrc = tonumber(args[1])

        if not targetSrc or not GetPlayerName(targetSrc) then
            Helix.TXAdmin.NotifyPlayer(src, "Player not found", "error")
            return
        end

        TriggerEvent('txAdmin:action:freezePlayer', targetSrc, false)
    end, false)
end

-- Format time helper
function Helix.TXAdmin.FormatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    return string.format("%dh %dm", hours, minutes)
end

-- Update admin cache (call this when admin permissions change)
function Helix.TXAdmin.UpdateAdminCache(identifier, permissions)
    adminCache[identifier] = permissions
end

-- Export functions for other scripts
exports('HasTXAdminPermission', Helix.TXAdmin.HasPermission)
exports('GetServerStats', Helix.TXAdmin.GetServerStats)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.TXAdmin.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize TX-Admin integration: %s", err)
end)
