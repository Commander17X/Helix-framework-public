Helix.AdminPanel = {}

-- Admin Panel UI system for easy server management
-- Provides menu-based interface for admins

local activeMenus = {}

-- Initialize admin panel
function Helix.AdminPanel.Init()
    Helix.Logger.Info("Initializing Admin Panel...")

    -- Register admin panel commands
    Helix.AdminPanel.RegisterCommands()

    -- Register NUI callbacks for web interface
    Helix.AdminPanel.RegisterNUICallbacks()

    Helix.Logger.Info("Admin Panel initialized")
end

-- Register admin panel commands
function Helix.AdminPanel.RegisterCommands()
    -- Main admin menu command
    RegisterCommand('admin:menu', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'server.view') then return end

        Helix.AdminPanel.OpenMainMenu(src)
    end, false)

    -- Quick admin actions
    RegisterCommand('admin:menu:players', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'players.view') then return end

        Helix.AdminPanel.OpenPlayerMenu(src)
    end, false)

    RegisterCommand('admin:menu:server', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'server.view') then return end

        Helix.AdminPanel.OpenServerMenu(src)
    end, false)

    RegisterCommand('admin:menu:database', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'server.database') then return end

        Helix.AdminPanel.OpenDatabaseMenu(src)
    end, false)

    RegisterCommand('admin:menu:resources', function(src)
        if not Helix.TXAdmin.HasPermission(src, 'server.resources') then return end

        Helix.AdminPanel.OpenResourcesMenu(src)
    end, false)
end

-- Register NUI callbacks for web interface
function Helix.AdminPanel.RegisterNUICallbacks()
    -- Only register NUI callbacks if the function exists (not available in all environments)
    if not RegisterNUICallback then
        Helix.Logger.Warn("NUI callbacks not available in this environment - Admin Panel web interface disabled")
        return
    end

    -- Main menu actions
    RegisterNUICallback('admin:getMainStats', function(data, cb)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.view') then return cb({}) end

        local stats = Helix.TXAdmin.GetServerStats()
        local health = Helix.CoreManager.GetHealthStatus()
        local updateStatus = Helix.AutoUpdate.GetStatus()

        cb({
            server = stats,
            health = health,
            updates = updateStatus,
            timestamp = os.time()
        })
    end)

    -- Player management actions
    RegisterNUICallback('admin:getPlayers', function(data, cb)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'players.view') then return cb({}) end

        TriggerEvent('txAdmin:menu:playerList', src)
        -- Response will come from the TX-Admin event
        cb({status = "requested"})
    end)

    RegisterNUICallback('admin:playerAction', function(data, cb)
        local src = source
        local action = data.action
        local targetSrc = data.playerId

        if not targetSrc or not GetPlayerName(targetSrc) then
            return cb({success = false, message = "Player not found"})
        end

        local success = false
        local message = "Action completed"

        if action == "kick" and Helix.TXAdmin.HasPermission(src, 'players.kick') then
            TriggerEvent('txAdmin:action:kickPlayer', targetSrc, data.reason or "Kicked by admin")
            success = true
        elseif action == "ban" and Helix.TXAdmin.HasPermission(src, 'players.ban') then
            TriggerEvent('txAdmin:action:banPlayer', targetSrc, data.reason or "Banned by admin", data.duration or 0)
            success = true
        elseif action == "heal" and Helix.TXAdmin.HasPermission(src, 'players.heal') then
            TriggerEvent('txAdmin:action:healPlayer', targetSrc)
            success = true
        elseif action == "armor" and Helix.TXAdmin.HasPermission(src, 'players.armor') then
            TriggerEvent('txAdmin:action:armorPlayer', targetSrc)
            success = true
        elseif action == "freeze" and Helix.TXAdmin.HasPermission(src, 'players.freeze') then
            TriggerEvent('txAdmin:action:freezePlayer', targetSrc, data.freeze)
            success = true
        elseif action == "givemoney" and Helix.TXAdmin.HasPermission(src, 'players.givemoney') then
            TriggerEvent('txAdmin:action:addMoney', targetSrc, data.amount)
            success = true
        elseif action == "setjob" and Helix.TXAdmin.HasPermission(src, 'players.setjob') then
            TriggerEvent('txAdmin:action:setJob', targetSrc, data.job, data.grade or 0)
            success = true
        elseif action == "teleport" and Helix.TXAdmin.HasPermission(src, 'players.teleport') then
            TriggerEvent('txAdmin:action:teleportPlayer', targetSrc, data.coords)
            success = true
        else
            message = "No permission or invalid action"
        end

        cb({success = success, message = message})
    end)

    -- Server management actions
    RegisterNUICallback('admin:serverAction', function(data, cb)
        local src = source
        local action = data.action

        local success = false
        local message = "Action completed"

        if action == "announce" and Helix.TXAdmin.HasPermission(src, 'server.announce') then
            TriggerEvent('txAdmin:action:sendAnnouncement', data.message, data.type or "info")
            success = true
        elseif action == "setweather" and Helix.TXAdmin.HasPermission(src, 'server.weather') then
            TriggerEvent('txAdmin:action:setWeather', data.weather)
            success = true
        elseif action == "settime" and Helix.TXAdmin.HasPermission(src, 'server.time') then
            TriggerEvent('txAdmin:action:setTime', data.hour, data.minute)
            success = true
        elseif action == "maintenance" and Helix.TXAdmin.HasPermission(src, 'server.maintenance') then
            TriggerEvent('txAdmin:action:setMaintenance', data.enabled, data.message)
            success = true
        elseif action == "console" and Helix.TXAdmin.HasPermission(src, 'server.console') then
            ExecuteCommand(data.command)
            success = true
        else
            message = "No permission or invalid action"
        end

        cb({success = success, message = message})
    end)

    -- Resource management actions
    RegisterNUICallback('admin:getResources', function(data, cb)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.resources') then return cb({}) end

        TriggerEvent('txAdmin:menu:getResources', src)
        cb({status = "requested"})
    end)

    RegisterNUICallback('admin:resourceAction', function(data, cb)
        local src = source
        local action = data.action
        local resourceName = data.resource

        if not resourceName then
            return cb({success = false, message = "No resource specified"})
        end

        local success = false
        local message = "Action completed"

        if action == "restart" and Helix.TXAdmin.HasPermission(src, 'server.resources') then
            TriggerEvent('txAdmin:action:restartResource', resourceName)
            success = true
        elseif action == "start" and Helix.TXAdmin.HasPermission(src, 'server.resources') then
            StartResource(resourceName)
            success = true
            message = "Resource started"
        elseif action == "stop" and Helix.TXAdmin.HasPermission(src, 'server.resources') then
            StopResource(resourceName)
            success = true
            message = "Resource stopped"
        else
            message = "No permission or invalid action"
        end

        cb({success = success, message = message})
    end)

    -- Database management actions
    RegisterNUICallback('admin:getDatabaseStats', function(data, cb)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.database') then return cb({}) end

        TriggerEvent('txAdmin:menu:getDatabaseStats', src)
        cb({status = "requested"})
    end)

    -- Update management actions
    RegisterNUICallback('admin:getUpdateStatus', function(data, cb)
        local src = source
        if not Helix.TXAdmin.HasPermission(src, 'server.update') then return cb({}) end

        local status = Helix.AutoUpdate.GetStatus()
        cb(status)
    end)

    RegisterNUICallback('admin:updateAction', function(data, cb)
        local src = source
        local action = data.action

        if not Helix.TXAdmin.HasPermission(src, 'server.update') then
            return cb({success = false, message = "No permission"})
        end

        local success = false
        local message = "Action completed"

        if action == "check" then
            Helix.AutoUpdate.CheckForUpdates()
            success = true
            message = "Update check initiated"
        elseif action == "apply" then
            success, message = Helix.AutoUpdate.ApplyUpdate()
        elseif action == "channel" then
            success, message = Helix.AutoUpdate.SetChannel(data.channel)
        end

        cb({success = success, message = message})
    end)

    -- Close menu callback
    RegisterNUICallback('admin:closeMenu', function(data, cb)
        local src = source
        Helix.AdminPanel.CloseMenu(src)
        cb({success = true})
    end)
end

-- Open main admin menu
function Helix.AdminPanel.OpenMainMenu(src)
    activeMenus[src] = "main"

    TriggerClientEvent('helix:admin:openMenu', src, {
        type = "main",
        title = "Helix-Core Admin Panel",
        stats = Helix.AdminPanel.GetMainStats()
    })
end

-- Open player management menu
function Helix.AdminPanel.OpenPlayerMenu(src)
    activeMenus[src] = "players"

    TriggerClientEvent('helix:admin:openMenu', src, {
        type = "players",
        title = "Player Management"
    })
end

-- Open server management menu
function Helix.AdminPanel.OpenServerMenu(src)
    activeMenus[src] = "server"

    TriggerClientEvent('helix:admin:openMenu', src, {
        type = "server",
        title = "Server Management"
    })
end

-- Open database menu
function Helix.AdminPanel.OpenDatabaseMenu(src)
    activeMenus[src] = "database"

    TriggerClientEvent('helix:admin:openMenu', src, {
        type = "database",
        title = "Database Management"
    })
end

-- Open resources menu
function Helix.AdminPanel.OpenResourcesMenu(src)
    activeMenus[src] = "resources"

    TriggerClientEvent('helix:admin:openMenu', src, {
        type = "resources",
        title = "Resource Management"
    })
end

-- Close admin menu
function Helix.AdminPanel.CloseMenu(src)
    if activeMenus[src] then
        activeMenus[src] = nil
        TriggerClientEvent('helix:admin:closeMenu', src)
    end
end

-- Get main stats for admin panel
function Helix.AdminPanel.GetMainStats()
    local serverStats = Helix.TXAdmin.GetServerStats()
    local health = Helix.CoreManager.GetHealthStatus()
    local updateStatus = Helix.AutoUpdate.GetStatus()

    return {
        players = {
            current = serverStats.players,
            max = serverStats.maxPlayers,
            utilization = string.format("%.1f%%", (serverStats.players / serverStats.maxPlayers) * 100)
        },
        performance = {
            memory = string.format("%.1f MB", health.memory.usageMB),
            memoryStatus = health.memory.critical and "critical" or health.memory.warning and "warning" or "good",
            threads = Helix.CoreManager.GetPerformanceMetrics().threads.total,
            fps = Helix.CoreManager.GetPerformanceMetrics().performance.fps
        },
        system = {
            uptime = Helix.TXAdmin.FormatTime(serverStats.uptime),
            entities = serverStats.entities,
            resources = serverStats.resources
        },
        updates = {
            currentVersion = updateStatus.currentVersion,
            latestVersion = updateStatus.latestVersion,
            updateAvailable = updateStatus.updateAvailable,
            channel = updateStatus.channel
        }
    }
end

-- Send notification to admin panel
function Helix.AdminPanel.Notify(src, type, title, message, data)
    TriggerClientEvent('helix:admin:notification', src, {
        type = type, -- success, error, warning, info
        title = title,
        message = message,
        data = data or {},
        timestamp = os.time()
    })
end

-- Broadcast to all admin panels
function Helix.AdminPanel.Broadcast(type, title, message, data)
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if Helix.TXAdmin.HasPermission(src, 'server.view') then
            Helix.AdminPanel.Notify(src, type, title, message, data)
        end
    end
end

-- Export functions
exports('OpenAdminMenu', Helix.AdminPanel.OpenMainMenu)
exports('CloseAdminMenu', Helix.AdminPanel.CloseMenu)
exports('NotifyAdmin', Helix.AdminPanel.Notify)
exports('BroadcastToAdmins', Helix.AdminPanel.Broadcast)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.AdminPanel.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Admin Panel: %s", err)
end)
