Helix.WebPanel = {}

-- Web-based management interface for Helix-Core
-- Provides comprehensive server and framework management through a web UI

local activeSessions = {}

-- Initialize web panel system
function Helix.WebPanel.Init()
    Helix.Logger.Info("Initializing Helix Web Panel...")

    -- Check if MySQL is available
    if not MySQL then
        Helix.Logger.Warn("MySQL not available - Web Panel disabled")
        Helix.Logger.Info("Web Panel initialized in offline mode")
        return
    end

    -- Create database table for sessions
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `web_sessions` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `session_id` varchar(64) NOT NULL,
                `player_id` int(11) NOT NULL,
                `ip_address` varchar(45) NOT NULL,
                `user_agent` text,
                `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
                `last_activity` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                `expires_at` datetime NOT NULL,
                PRIMARY KEY (`id`),
                UNIQUE KEY `session_id` (`session_id`),
                KEY `player_id` (`player_id`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Web sessions database table created/verified")
        end)
    end

    -- Register web endpoints
    Helix.WebPanel.RegisterEndpoints()

    Helix.Logger.Info("Helix Web Panel initialized")
end

-- Register web endpoints
function Helix.WebPanel.RegisterEndpoints()
    -- Only register endpoints if function exists (not available in all environments)
    if not RegisterServerCallback then
        Helix.Logger.Warn("Server callbacks not available in this environment - Web Panel endpoints disabled")
        return
    end

    -- Main dashboard
    RegisterServerCallback('helix:web:getDashboard', function(source, cb)
        if not Helix.WebPanel.HasPermission(source, 'web.access') then
            cb({error = 'Access denied'})
            return
        end

        local dashboardData = {
            server = Helix.WebPanel.GetServerInfo(),
            players = Helix.WebPanel.GetPlayersInfo(),
            framework = Helix.WebPanel.GetFrameworkInfo(),
            system = Helix.WebPanel.GetSystemInfo()
        }

        cb(dashboardData)
    end)

    -- Players management
    RegisterServerCallback('helix:web:getPlayers', function(source, cb)
        if not Helix.WebPanel.HasPermission(source, 'web.players.view') then
            cb({error = 'Access denied'})
            return
        end

        cb(Helix.WebPanel.GetDetailedPlayersInfo())
    end)

    RegisterServerCallback('helix:web:kickPlayer', function(source, cb, data)
        if not Helix.WebPanel.HasPermission(source, 'web.players.kick') then
            cb({error = 'Access denied'})
            return
        end

        local targetId = data.playerId
        local reason = data.reason or 'Kicked by admin'

        if GetPlayerName(targetId) then
            DropPlayer(targetId, reason)
            Helix.Logger.Info("Player %s kicked by web admin %s: %s", targetId, source, reason)
            cb({success = true})
        else
            cb({error = 'Player not found'})
        end
    end)

    RegisterServerCallback('helix:web:banPlayer', function(source, cb, data)
        if not Helix.WebPanel.HasPermission(source, 'web.players.ban') then
            cb({error = 'Access denied'})
            return
        end

        -- Implement ban system
        cb({error = 'Ban system not implemented yet'})
    end)

    -- Framework management
    RegisterServerCallback('helix:web:getFrameworkConfig', function(source, cb)
        if not Helix.WebPanel.HasPermission(source, 'web.config.view') then
            cb({error = 'Access denied'})
            return
        end

        cb(Config)
    end)

    RegisterServerCallback('helix:web:updateFrameworkConfig', function(source, cb, data)
        if not Helix.WebPanel.HasPermission(source, 'web.config.edit') then
            cb({error = 'Access denied'})
            return
        end

        -- Update configuration (this would need file system access)
        cb({error = 'Config update not implemented yet'})
    end)

    -- Server management
    RegisterServerCallback('helix:web:executeCommand', function(source, cb, data)
        if not Helix.WebPanel.HasPermission(source, 'web.server.execute') then
            cb({error = 'Access denied'})
            return
        end

        local command = data.command
        if command then
            ExecuteCommand(command)
            Helix.Logger.Info("Web admin %s executed command: %s", source, command)
            cb({success = true})
        else
            cb({error = 'No command provided'})
        end
    end)

    RegisterServerCallback('helix:web:getResources', function(source, cb)
        if not Helix.WebPanel.HasPermission(source, 'web.resources.view') then
            cb({error = 'Access denied'})
            return
        end

        cb(Helix.WebPanel.GetResourcesInfo())
    end)

    RegisterServerCallback('helix:web:restartResource', function(source, cb, data)
        if not Helix.WebPanel.HasPermission(source, 'web.resources.restart') then
            cb({error = 'Access denied'})
            return
        end

        local resource = data.resource
        if GetResourceState(resource) ~= 'missing' then
            ExecuteCommand('restart ' .. resource)
            cb({success = true})
        else
            cb({error = 'Resource not found'})
        end
    end)

    -- Logs and monitoring
    RegisterServerCallback('helix:web:getLogs', function(source, cb, data)
        if not Helix.WebPanel.HasPermission(source, 'web.logs.view') then
            cb({error = 'Access denied'})
            return
        end

        local logType = data.type or 'all'
        local limit = data.limit or 100

        cb(Helix.WebPanel.GetLogs(logType, limit))
    end)

    -- Authentication
    RegisterServerCallback('helix:web:login', function(source, cb, data)
        local password = data.password
        local expectedPassword = Config.WebPanel and Config.WebPanel.Password or 'admin'

        if password == expectedPassword then
            local sessionId = Helix.WebPanel.CreateSession(source)
            cb({
                success = true,
                sessionId = sessionId,
                permissions = Helix.WebPanel.GetPermissions(source)
            })
        else
            cb({error = 'Invalid password'})
        end
    end)

    RegisterServerCallback('helix:web:logout', function(source, cb, data)
        Helix.WebPanel.DestroySession(data.sessionId)
        cb({success = true})
    end)
end

-- Create web session
function Helix.WebPanel.CreateSession(source)
    local sessionId = Helix.Utils.GenerateUUID()
    local playerId = Helix.Player.GetPlayerId(source)
    local ip = GetPlayerEP(source) or 'unknown'
    local expiresAt = os.date('%Y-%m-%d %H:%M:%S', os.time() + (24 * 60 * 60)) -- 24 hours

    activeSessions[sessionId] = {
        playerId = playerId,
        source = source,
        ip = ip,
        created = os.time(),
        lastActivity = os.time(),
        expires = os.time() + (24 * 60 * 60)
    }

    if Config.UseMySQL then
        MySQL.Async.execute([[
            INSERT INTO web_sessions (session_id, player_id, ip_address, expires_at)
            VALUES (?, ?, ?, ?)
        ]], {sessionId, playerId, ip, expiresAt})
    end

    return sessionId
end

-- Destroy session
function Helix.WebPanel.DestroySession(sessionId)
    if activeSessions[sessionId] then
        activeSessions[sessionId] = nil
    end

    if Config.UseMySQL then
        MySQL.Async.execute('DELETE FROM web_sessions WHERE session_id = ?', {sessionId})
    end
end

-- Check permissions
function Helix.WebPanel.HasPermission(source, permission)
    -- Check if player is admin or has TX-Admin permissions
    local playerId = Helix.Player.GetPlayerId(source)
    if not playerId then return false end

    -- Check TX-Admin permissions
    if exports['txadmin'] and exports['txadmin']:HasPermission(source, permission) then
        return true
    end

    -- Check Helix permissions
    if Helix.TXAdmin.HasPermission(source, permission) then
        return true
    end

    -- Check config-based permissions
    if Config.WebPanel and Config.WebPanel.Admins then
        for _, admin in ipairs(Config.WebPanel.Admins) do
            if admin == GetPlayerIdentifier(source, 0) then -- steam id
                return true
            end
        end
    end

    return false
end

-- Get permissions for player
function Helix.WebPanel.GetPermissions(source)
    return {
        'web.access',
        'web.players.view',
        'web.players.kick',
        'web.players.ban',
        'web.server.view',
        'web.server.execute',
        'web.resources.view',
        'web.resources.restart',
        'web.config.view',
        'web.config.edit',
        'web.logs.view'
    }
end

-- Get server information
function Helix.WebPanel.GetServerInfo()
    return {
        name = GetConvar('sv_hostname', 'Unknown Server'),
        maxPlayers = GetConvarInt('sv_maxclients', 32),
        currentPlayers = GetNumPlayerIndices(),
        uptime = Helix.Utils.GetUptime(),
        version = GetConvar('version', 'Unknown'),
        resources = GetNumResources(),
        gametype = GetConvar('gametype', 'gta5'),
        mapname = GetConvar('mapname', 'gta5')
    }
end

-- Get players information
function Helix.WebPanel.GetPlayersInfo()
    local players = {}
    local playerCount = 0

    for _, playerId in ipairs(GetPlayers()) do
        playerCount = playerCount + 1
        local playerData = Helix.Player.GetPlayerData(tonumber(playerId))

        table.insert(players, {
            id = playerId,
            name = GetPlayerName(playerId),
            ping = GetPlayerPing(playerId),
            identifiers = GetPlayerIdentifiers(playerId),
            job = playerData and playerData.job or 'unemployed',
            money = playerData and playerData.money or 0,
            bank = playerData and playerData.bank or 0
        })
    end

    return {
        count = playerCount,
        list = players
    }
end

-- Get detailed players information
function Helix.WebPanel.GetDetailedPlayersInfo()
    local players = {}

    for _, playerId in ipairs(GetPlayers()) do
        local playerData = Helix.Player.GetPlayerData(tonumber(playerId))
        local identifiers = GetPlayerIdentifiers(playerId)

        table.insert(players, {
            id = playerId,
            name = GetPlayerName(playerId),
            ping = GetPlayerPing(playerId),
            identifiers = identifiers,
            tokens = GetPlayerTokens(playerId),
            coords = GetEntityCoords(GetPlayerPed(playerId)),
            health = GetEntityHealth(GetPlayerPed(playerId)),
            armor = GetPedArmour(GetPlayerPed(playerId)),
            job = playerData and playerData.job or 'unemployed',
            grade = playerData and playerData.grade or 0,
            money = playerData and playerData.money or 0,
            bank = playerData and playerData.bank or 0,
            inventory = playerData and playerData.inventory or {},
            vehicles = Helix.Vehicles.GetPlayerVehicles(tonumber(playerId)),
            properties = Helix.Housing.GetPlayerProperties(tonumber(playerId))
        })
    end

    return players
end

-- Get framework information
function Helix.WebPanel.GetFrameworkInfo()
    return {
        version = '1.0.0',
        status = 'running',
        modules = {
            player = 'loaded',
            inventory = 'loaded',
            jobs = 'loaded',
            banking = 'loaded',
            shops = 'loaded',
            vehicles = 'loaded',
            housing = 'loaded',
            logger = 'loaded',
            anticheat = 'loaded'
        },
        database = Config.UseMySQL and 'connected' or 'disabled',
        txadmin = exports['txadmin'] and 'connected' or 'not found'
    }
end

-- Get system information
function Helix.WebPanel.GetSystemInfo()
    return {
        os = Helix.Utils.GetOS(),
        cpu = Helix.Utils.GetCPUUsage(),
        memory = Helix.Utils.GetMemoryUsage(),
        disk = Helix.Utils.GetDiskUsage(),
        network = Helix.Utils.GetNetworkUsage()
    }
end

-- Get resources information
function Helix.WebPanel.GetResourcesInfo()
    local resources = {}

    for i = 0, GetNumResources() - 1 do
        local resource = GetResourceByFindIndex(i)
        if resource then
            table.insert(resources, {
                name = resource,
                state = GetResourceState(resource),
                author = GetResourceMetadata(resource, 'author') or 'Unknown',
                version = GetResourceMetadata(resource, 'version') or 'Unknown',
                description = GetResourceMetadata(resource, 'description') or 'No description'
            })
        end
    end

    return resources
end

-- Get logs
function Helix.WebPanel.GetLogs(logType, limit)
    -- This would need to read from log files
    -- For now, return empty array
    return {}
end

-- Register server callback helper (disabled - causes recursion)
-- function RegisterServerCallback(name, cb)
--     RegisterServerCallback(name, cb)
-- end

-- Export functions
exports('HasWebPermission', Helix.WebPanel.HasPermission)
exports('GetWebDashboard', Helix.WebPanel.GetServerInfo)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.WebPanel.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Web Panel: %s", err)
end)
