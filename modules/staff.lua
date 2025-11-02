Helix.Staff = {}

-- Comprehensive staff management system for Helix-Core
-- Provides staff establishment, duty management, and extensive logging

local staffMembers = {}
local staffLogs = {}
local dutyStatus = {}

-- Initialize staff system
function Helix.Staff.Init()
    Helix.Logger.Info("Initializing Helix Staff system...")

    -- Check if MySQL is available
    if not MySQL then
        Helix.Logger.Warn("MySQL not available - Staff system disabled")
        Helix.Logger.Info("Staff system initialized in offline mode")
        return
    end

    -- Create database tables if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `staff_members` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `player_id` int(11) NOT NULL,
                `staff_level` int(11) NOT NULL DEFAULT 1,
                `department` varchar(50) NOT NULL DEFAULT 'general',
                `hire_date` datetime DEFAULT CURRENT_TIMESTAMP,
                `last_active` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                `total_duty_time` int(11) DEFAULT 0,
                `actions_count` int(11) DEFAULT 0,
                `warnings` int(11) DEFAULT 0,
                `is_active` tinyint(1) DEFAULT 1,
                PRIMARY KEY (`id`),
                UNIQUE KEY `player_id` (`player_id`),
                KEY `department` (`department`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Staff members database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `staff_duty` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `staff_id` int(11) NOT NULL,
                `clock_in_time` datetime DEFAULT CURRENT_TIMESTAMP,
                `clock_out_time` datetime DEFAULT NULL,
                `total_time` int(11) DEFAULT 0,
                `actions_performed` int(11) DEFAULT 0,
                PRIMARY KEY (`id`),
                KEY `staff_id` (`staff_id`),
                CONSTRAINT `fk_staff_duty` FOREIGN KEY (`staff_id`) REFERENCES `staff_members` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Staff duty database table created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `staff_logs` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `staff_id` int(11) NOT NULL,
                `action` varchar(100) NOT NULL,
                `target_player` int(11) DEFAULT NULL,
                `target_identifier` varchar(100) DEFAULT NULL,
                `details` text,
                `location` varchar(100) DEFAULT NULL,
                `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
                `severity` enum('low','medium','high','critical') DEFAULT 'low',
                PRIMARY KEY (`id`),
                KEY `staff_id` (`staff_id`),
                KEY `action` (`action`),
                KEY `timestamp` (`timestamp`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Staff logs database table created/verified")
            Helix.Staff.LoadStaffMembersFromDatabase()
        end)
    else
        Helix.Logger.Info("Staff system initialized (no database)")
    end

    Helix.Logger.Info("Helix Staff system initialized")
end

-- Staff levels and permissions
local STAFF_LEVELS = {
    [1] = {
        name = 'Trainee',
        color = '~y~',
        permissions = {
            'staff.duty',
            'staff.logs.view_own',
            'basic.kick',
            'basic.warn'
        }
    },
    [2] = {
        name = 'Moderator',
        color = '~o~',
        permissions = {
            'staff.duty',
            'staff.logs.view_own',
            'staff.logs.view_dept',
            'basic.kick',
            'basic.warn',
            'basic.ban_short',
            'player.freeze',
            'player.teleport'
        }
    },
    [3] = {
        name = 'Administrator',
        color = '~r~',
        permissions = {
            'staff.duty',
            'staff.logs.view_all',
            'staff.manage',
            'basic.kick',
            'basic.warn',
            'basic.ban_short',
            'basic.ban_long',
            'basic.ban_permanent',
            'player.freeze',
            'player.teleport',
            'player.godmode',
            'server.announce',
            'server.restart',
            'economy.give_money',
            'economy.take_money'
        }
    },
    [4] = {
        name = 'Senior Administrator',
        color = '~p~',
        permissions = {
            'staff.*', -- All permissions
            'server.shutdown',
            'server.config_edit',
            'database.backup',
            'database.restore'
        }
    }
}

local DEPARTMENTS = {
    'general',
    'administration',
    'moderation',
    'support',
    'development',
    'management'
}

-- Check if player is staff
function Helix.Staff.IsPlayerStaff(source)
    local playerId = Helix.Player.GetPlayerId(source)
    if not playerId then return false end

    if Config.UseMySQL then
        local result = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM staff_members WHERE player_id = ? AND is_active = 1', {playerId})
        return result and result > 0
    else
        return staffMembers[playerId] ~= nil
    end
end

-- Get staff member data
function Helix.Staff.GetStaffMember(source)
    local playerId = Helix.Player.GetPlayerId(source)
    if not playerId then return nil end

    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll('SELECT * FROM staff_members WHERE player_id = ? AND is_active = 1', {playerId})
        return result and result[1]
    else
        return staffMembers[playerId]
    end
end

-- Get staff level
function Helix.Staff.GetStaffLevel(source)
    local staffMember = Helix.Staff.GetStaffMember(source)
    return staffMember and staffMember.staff_level or 0
end

-- Check staff permission
function Helix.Staff.HasPermission(source, permission)
    local staffLevel = Helix.Staff.GetStaffLevel(source)
    if staffLevel == 0 then return false end

    local levelData = STAFF_LEVELS[staffLevel]
    if not levelData then return false end

    -- Check for wildcard permission
    for _, perm in ipairs(levelData.permissions) do
        if perm == permission or perm == 'staff.*' then
            return true
        end
    end

    return false
end

-- Hire staff member
function Helix.Staff.HireStaff(source, targetSource, level, department)
    if not Helix.Staff.HasPermission(source, 'staff.manage') then
        Helix.TXAdmin.NotifyPlayer(source, 'You do not have permission to hire staff', 'error')
        return false
    end

    local targetPlayerId = Helix.Player.GetPlayerId(targetSource)
    if not targetPlayerId then
        Helix.TXAdmin.NotifyPlayer(source, 'Target player not found', 'error')
        return false
    end

    if Helix.Staff.IsPlayerStaff(targetSource) then
        Helix.TXAdmin.NotifyPlayer(source, 'Player is already staff', 'error')
        return false
    end

    level = math.min(math.max(level or 1, 1), 4)
    department = department or 'general'

    if Config.UseMySQL then
        MySQL.Async.execute('INSERT INTO staff_members (player_id, staff_level, department) VALUES (?, ?, ?)',
            {targetPlayerId, level, department}, function(insertId)
                if insertId then
                    Helix.Staff.LogAction(source, 'staff_hire', targetSource, string.format('Hired as %s %s', STAFF_LEVELS[level].name, department))

                    Helix.TXAdmin.NotifyPlayer(source, string.format('Successfully hired %s as %s', GetPlayerName(targetSource), STAFF_LEVELS[level].name), 'success')
                    Helix.TXAdmin.NotifyPlayer(targetSource, string.format('You have been hired as %s', STAFF_LEVELS[level].name), 'success')

                    -- Refresh staff data
                    Helix.Staff.LoadStaffMembersFromDatabase()
                else
                    Helix.TXAdmin.NotifyPlayer(source, 'Failed to hire staff member', 'error')
                end
            end)
    else
        staffMembers[targetPlayerId] = {
            player_id = targetPlayerId,
            staff_level = level,
            department = department,
            hire_date = os.time(),
            last_active = os.time(),
            total_duty_time = 0,
            actions_count = 0,
            warnings = 0,
            is_active = true
        }

        Helix.Staff.LogAction(source, 'staff_hire', targetSource, string.format('Hired as %s %s', STAFF_LEVELS[level].name, department))
        Helix.TXAdmin.NotifyPlayer(source, string.format('Successfully hired %s as %s', GetPlayerName(targetSource), STAFF_LEVELS[level].name), 'success')
        Helix.TXAdmin.NotifyPlayer(targetSource, string.format('You have been hired as %s', STAFF_LEVELS[level].name), 'success')
    end

    return true
end

-- Fire staff member
function Helix.Staff.FireStaff(source, targetSource, reason)
    if not Helix.Staff.HasPermission(source, 'staff.manage') then
        Helix.TXAdmin.NotifyPlayer(source, 'You do not have permission to fire staff', 'error')
        return false
    end

    local targetPlayerId = Helix.Player.GetPlayerId(targetSource)
    if not targetPlayerId then
        Helix.TXAdmin.NotifyPlayer(source, 'Target player not found', 'error')
        return false
    end

    if not Helix.Staff.IsPlayerStaff(targetSource) then
        Helix.TXAdmin.NotifyPlayer(source, 'Player is not staff', 'error')
        return false
    end

    reason = reason or 'No reason provided'

    if Config.UseMySQL then
        MySQL.Async.execute('UPDATE staff_members SET is_active = 0 WHERE player_id = ?',
            {targetPlayerId}, function(affectedRows)
                if affectedRows > 0 then
                    Helix.Staff.LogAction(source, 'staff_fire', targetSource, string.format('Fired: %s', reason))

                    Helix.TXAdmin.NotifyPlayer(source, string.format('Successfully fired %s', GetPlayerName(targetSource)), 'success')
                    Helix.TXAdmin.NotifyPlayer(targetSource, 'You have been fired from staff', 'error')

                    -- Refresh staff data
                    Helix.Staff.LoadStaffMembersFromDatabase()
                else
                    Helix.TXAdmin.NotifyPlayer(source, 'Failed to fire staff member', 'error')
                end
            end)
    else
        if staffMembers[targetPlayerId] then
            staffMembers[targetPlayerId].is_active = false
            Helix.Staff.LogAction(source, 'staff_fire', targetSource, string.format('Fired: %s', reason))
            Helix.TXAdmin.NotifyPlayer(source, string.format('Successfully fired %s', GetPlayerName(targetSource)), 'success')
            Helix.TXAdmin.NotifyPlayer(targetSource, 'You have been fired from staff', 'error')
        end
    end

    return true
end

-- Clock in/out for duty
function Helix.Staff.ToggleDuty(source)
    if not Helix.Staff.IsPlayerStaff(source) then
        Helix.TXAdmin.NotifyPlayer(source, 'You are not authorized for staff duty', 'error')
        return false
    end

    local playerId = Helix.Player.GetPlayerId(source)
    local isOnDuty = dutyStatus[playerId] or false

    if isOnDuty then
        -- Clock out
        Helix.Staff.ClockOut(source)
    else
        -- Clock in
        Helix.Staff.ClockIn(source)
    end

    return true
end

-- Clock in
function Helix.Staff.ClockIn(source)
    local playerId = Helix.Player.GetPlayerId(source)
    local staffMember = Helix.Staff.GetStaffMember(source)

    if not staffMember then return false end

    dutyStatus[playerId] = {
        clock_in = os.time(),
        actions = 0
    }

    if Config.UseMySQL then
        MySQL.Async.execute('INSERT INTO staff_duty (staff_id, clock_in_time) VALUES (?, NOW())',
            {staffMember.id})
    end

    Helix.Staff.LogAction(source, 'duty_clock_in', nil, 'Clocked in for duty')

    local levelData = STAFF_LEVELS[staffMember.staff_level]
    Helix.TXAdmin.NotifyPlayer(source, string.format('You are now on duty as %s%s', levelData.color, levelData.name), 'success')

    -- Update player job to staff
    Helix.Player.SetPlayerJob(source, 'staff', staffMember.staff_level)

    -- Notify all staff
    Helix.Staff.NotifyAllStaff(string.format('%s %s is now on duty', levelData.name, GetPlayerName(source)), 'info')

    TriggerClientEvent('helix:staff:duty_status', source, true)
    return true
end

-- Clock out
function Helix.Staff.ClockOut(source)
    local playerId = Helix.Player.GetPlayerId(source)
    local dutyData = dutyStatus[playerId]

    if not dutyData then return false end

    local totalTime = os.time() - dutyData.clock_in
    dutyStatus[playerId] = nil

    local staffMember = Helix.Staff.GetStaffMember(source)
    if staffMember then
        -- Update total duty time
        if Config.UseMySQL then
            MySQL.Async.execute('UPDATE staff_members SET total_duty_time = total_duty_time + ? WHERE id = ?',
                {totalTime, staffMember.id})
            MySQL.Async.execute('UPDATE staff_duty SET clock_out_time = NOW(), total_time = ?, actions_performed = ? WHERE staff_id = ? AND clock_out_time IS NULL',
                {totalTime, dutyData.actions, staffMember.id})
        else
            staffMember.total_duty_time = (staffMember.total_duty_time or 0) + totalTime
        end

        Helix.Staff.LogAction(source, 'duty_clock_out', nil, string.format('Clocked out after %d minutes, %d actions performed',
            math.floor(totalTime / 60), dutyData.actions))

        local levelData = STAFF_LEVELS[staffMember.staff_level]
        Helix.TXAdmin.NotifyPlayer(source, string.format('You are now off duty (%d minutes)', math.floor(totalTime / 60)), 'info')

        -- Reset player job
        Helix.Player.SetPlayerJob(source, 'unemployed', 0)

        -- Notify all staff
        Helix.Staff.NotifyAllStaff(string.format('%s %s is now off duty', levelData.name, GetPlayerName(source)), 'info')
    end

    TriggerClientEvent('helix:staff:duty_status', source, false)
    return true
end

-- Log staff action
function Helix.Staff.LogAction(source, action, targetPlayer, details, severity)
    local staffMember = Helix.Staff.GetStaffMember(source)
    if not staffMember then return false end

    severity = severity or 'low'
    local targetId = targetPlayer and Helix.Player.GetPlayerId(targetPlayer)
    local targetIdentifier = targetPlayer and GetPlayerIdentifier(targetPlayer, 0)

    -- Get location
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    local location = string.format('%.1f, %.1f, %.1f', coords.x, coords.y, coords.z)

    if Config.UseMySQL then
        MySQL.Async.execute([[
            INSERT INTO staff_logs (staff_id, action, target_player, target_identifier, details, location, severity)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ]], {
            staffMember.id, action, targetId, targetIdentifier, details, location, severity
        })
    else
        table.insert(staffLogs, {
            staff_id = staffMember.id,
            action = action,
            target_player = targetId,
            target_identifier = targetIdentifier,
            details = details,
            location = location,
            timestamp = os.time(),
            severity = severity
        })
    end

    -- Increment action count for duty tracking
    local playerId = Helix.Player.GetPlayerId(source)
    if dutyStatus[playerId] then
        dutyStatus[playerId].actions = dutyStatus[playerId].actions + 1
    end

    -- Update staff member action count
    if Config.UseMySQL then
        MySQL.Async.execute('UPDATE staff_members SET actions_count = actions_count + 1 WHERE id = ?',
            {staffMember.id})
    else
        staffMember.actions_count = (staffMember.actions_count or 0) + 1
    end

    -- Send to Discord if configured and high severity
    if Config.Logging and Config.Logging.DiscordWebhook and (severity == 'high' or severity == 'critical') then
        local levelData = STAFF_LEVELS[staffMember.staff_level]
        local message = string.format('**%s Action:** %s\n**Staff:** %s (%s)\n**Details:** %s\n**Location:** %s',
            severity:upper(), action, GetPlayerName(source), levelData.name, details, location)

        PerformHttpRequest(Config.Logging.DiscordWebhook, function(err, text, headers) end, 'POST',
            json.encode({content = message}), {['Content-Type'] = 'application/json'})
    end

    Helix.Logger.Info("Staff action logged: %s by %s", action, GetPlayerName(source))
    return true
end

-- Get staff logs
function Helix.Staff.GetStaffLogs(source, filters)
    if not Helix.Staff.HasPermission(source, 'staff.logs.view_own') then
        return {}
    end

    filters = filters or {}
    local staffMember = Helix.Staff.GetStaffMember(source)
    if not staffMember then return {} end

    local canViewAll = Helix.Staff.HasPermission(source, 'staff.logs.view_all')
    local canViewDept = Helix.Staff.HasPermission(source, 'staff.logs.view_dept')

    local query = 'SELECT sl.*, sm.staff_level, sm.department FROM staff_logs sl JOIN staff_members sm ON sl.staff_id = sm.id WHERE '
    local params = {}

    if not canViewAll then
        if canViewDept then
            query = query .. 'sm.department = ? AND '
            table.insert(params, staffMember.department)
        else
            query = query .. 'sl.staff_id = ? AND '
            table.insert(params, staffMember.id)
        end
    end

    if filters.action then
        query = query .. 'sl.action = ? AND '
        table.insert(params, filters.action)
    end

    if filters.severity then
        query = query .. 'sl.severity = ? AND '
        table.insert(params, filters.severity)
    end

    if filters.date_from then
        query = query .. 'sl.timestamp >= ? AND '
        table.insert(params, filters.date_from)
    end

    if filters.date_to then
        query = query .. 'sl.timestamp <= ? AND '
        table.insert(params, filters.date_to)
    end

    query = query .. '1 ORDER BY sl.timestamp DESC LIMIT ?'
    table.insert(params, filters.limit or 100)

    if Config.UseMySQL then
        local result = MySQL.Sync.fetchAll(query, params)
        return result or {}
    else
        -- Return from memory (limited functionality)
        return staffLogs
    end
end

-- Notify all staff members
function Helix.Staff.NotifyAllStaff(message, type, excludeSource)
    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if Helix.Staff.IsPlayerStaff(source) and (not excludeSource or source ~= excludeSource) then
            Helix.TXAdmin.NotifyPlayer(source, message, type or 'info')
        end
    end
end

-- Get all active staff
function Helix.Staff.GetActiveStaff()
    local activeStaff = {}

    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if Helix.Staff.IsPlayerStaff(source) and dutyStatus[Helix.Player.GetPlayerId(source)] then
            local staffMember = Helix.Staff.GetStaffMember(source)
            local levelData = STAFF_LEVELS[staffMember.staff_level]

            table.insert(activeStaff, {
                id = source,
                name = GetPlayerName(source),
                level = staffMember.staff_level,
                level_name = levelData.name,
                department = staffMember.department,
                duty_time = os.time() - dutyStatus[Helix.Player.GetPlayerId(source)].clock_in
            })
        end
    end

    return activeStaff
end

-- Load staff members from database
function Helix.Staff.LoadStaffMembersFromDatabase()
    if not Config.UseMySQL then return end

    MySQL.Async.fetchAll('SELECT * FROM staff_members WHERE is_active = 1', {}, function(results)
        if results then
            staffMembers = {}
            for _, staff in ipairs(results) do
                staffMembers[staff.player_id] = staff
            end
            Helix.Logger.Info("Loaded %d staff members from database", #results)
        end
    end)
end

-- Get staff statistics
function Helix.Staff.GetStaffStats(source)
    if not Helix.Staff.HasPermission(source, 'staff.manage') then
        return nil
    end

    local stats = {
        total_staff = 0,
        active_staff = 0,
        departments = {},
        levels = {},
        recent_actions = {}
    }

    if Config.UseMySQL then
        -- Get total staff count
        stats.total_staff = MySQL.Sync.fetchScalar('SELECT COUNT(*) FROM staff_members WHERE is_active = 1') or 0

        -- Get department breakdown
        local deptResults = MySQL.Sync.fetchAll('SELECT department, COUNT(*) as count FROM staff_members WHERE is_active = 1 GROUP BY department')
        for _, row in ipairs(deptResults or {}) do
            stats.departments[row.department] = row.count
        end

        -- Get level breakdown
        local levelResults = MySQL.Sync.fetchAll('SELECT staff_level, COUNT(*) as count FROM staff_members WHERE is_active = 1 GROUP BY staff_level')
        for _, row in ipairs(levelResults or {}) do
            local levelData = STAFF_LEVELS[row.staff_level]
            stats.levels[levelData and levelData.name or 'Unknown'] = row.count
        end

        -- Get recent actions
        stats.recent_actions = MySQL.Sync.fetchAll([[
            SELECT sl.action, sl.details, sl.timestamp, sm.staff_level, sm.department,
                   CONCAT(sl.staff_id, '') as staff_name
            FROM staff_logs sl
            JOIN staff_members sm ON sl.staff_id = sm.id
            ORDER BY sl.timestamp DESC LIMIT 10
        ]]) or {}
    end

    -- Add current active staff
    stats.active_staff = #Helix.Staff.GetActiveStaff()

    return stats
end

-- Export functions
exports('IsPlayerStaff', Helix.Staff.IsPlayerStaff)
exports('GetStaffMember', Helix.Staff.GetStaffMember)
exports('GetStaffLevel', Helix.Staff.GetStaffLevel)
exports('HasStaffPermission', Helix.Staff.HasPermission)
exports('HireStaff', Helix.Staff.HireStaff)
exports('FireStaff', Helix.Staff.FireStaff)
exports('ToggleStaffDuty', Helix.Staff.ToggleDuty)
exports('LogStaffAction', Helix.Staff.LogAction)
exports('GetStaffLogs', Helix.Staff.GetStaffLogs)
exports('NotifyAllStaff', Helix.Staff.NotifyAllStaff)
exports('GetActiveStaff', Helix.Staff.GetActiveStaff)
exports('GetStaffStats', Helix.Staff.GetStaffStats)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Staff.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Staff system: %s", err)
end)
