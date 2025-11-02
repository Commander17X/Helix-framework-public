Helix.Security = {}

-- 🔒 Helix-Core Security Framework
-- Advanced exploit prevention and backdoor blocking system

local blockedIPs = {}
local rateLimits = {}
local suspiciousPatterns = {}
local securityLogs = {}

-- Security configuration
local config = {
    maxRequestsPerMinute = 60,
    blockDurationMinutes = 15,
    enableSQLInjectionProtection = true,
    enableCommandInjectionProtection = true,
    enableFileAccessProtection = true,
    enableMemoryProtection = true,
    enableRateLimiting = true,
    suspiciousPatternDetection = true,
    logSecurityEvents = true
}

-- Initialize security system
function Helix.Security.Init()
    Helix.Logger.Info("🔒 Initializing Helix Security Framework...")

    -- Create security database tables
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `blocked_ips` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `ip_address` varchar(45) NOT NULL,
                `reason` varchar(255) DEFAULT NULL,
                `blocked_at` datetime DEFAULT CURRENT_TIMESTAMP,
                `expires_at` datetime DEFAULT NULL,
                PRIMARY KEY (`id`),
                UNIQUE KEY `ip_address` (`ip_address`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("🛡️ Security database tables created/verified")
        end)

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `security_logs` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `event_type` varchar(100) NOT NULL,
                `player_id` int(11) DEFAULT NULL,
                `player_name` varchar(100) DEFAULT NULL,
                `ip_address` varchar(45) DEFAULT NULL,
                `event_data` text,
                `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (`id`),
                KEY `event_type` (`event_type`),
                KEY `player_id` (`player_id`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("📋 Security logging tables created/verified")
        end)
    end

    -- Load blocked IPs from database/file
    Helix.Security.LoadBlockedIPs()

    -- Register security events
    Helix.Security.RegisterSecurityEvents()

    -- Start security monitoring
    Helix.Security.StartMonitoring()

    Helix.Logger.Info("✅ Helix Security Framework initialized")
end

-- Load blocked IPs
function Helix.Security.LoadBlockedIPs()
    if Config.UseMySQL then
        MySQL.Async.fetchAll('SELECT ip_address FROM blocked_ips', {}, function(results)
            for _, row in ipairs(results or {}) do
                blockedIPs[row.ip_address] = true
            end
            Helix.Logger.Info("📋 Loaded " .. #results .. " blocked IPs from database")
        end)
    end
end

-- Register security events
function Helix.Security.RegisterSecurityEvents()
    -- Monitor for suspicious commands
    AddEventHandler('chatMessage', function(source, name, message)
        if Helix.Security.CheckMessageForExploits(source, message) then
            CancelEvent()
            Helix.Security.LogSecurityEvent('suspicious_chat', source, {message = message})
        end
    end)

    -- Monitor for command injection attempts (only if function exists)
    if RegisterServerCallback then
        RegisterServerCallback('helix:executeCommand', function(source, data)
            if not Helix.Security.ValidateCommand(source, data.command) then
                Helix.Security.LogSecurityEvent('command_injection_attempt', source, data)
                return {success = false, error = 'Command blocked by security'}
            end
            return {success = true}
        end)
    else
        Helix.Logger.Warn("RegisterServerCallback not available - command security validation disabled")
    end
end

-- Check message for exploits
function Helix.Security.CheckMessageForExploits(source, message)
    if not message then return false end

    local playerIP = GetPlayerEndpoint(source)
    if blockedIPs[playerIP] then
        return true -- Block all messages from blocked IPs
    end

    -- Rate limiting check
    if not Helix.Security.CheckRateLimit(source) then
        Helix.Security.BlockIP(playerIP, 'rate_limit_exceeded')
        return true
    end

    -- SQL injection patterns
    if config.enableSQLInjectionProtection then
        local sqlPatterns = {
            "UNION SELECT",
            "DROP TABLE",
            "DELETE FROM",
            "INSERT INTO",
            "UPDATE.*SET",
            ";%s*--",
            ";%s*/%*",
            "EXEC%(",
            "EXECUTE%(",
            "CAST%(",
            "CONVERT%(",
            "DECLARE.*@",
            "SELECT.*FROM.*WHERE.*=",
            "OR.*1.*=.*1",
            "AND.*1.*=.*1"
        }

        for _, pattern in ipairs(sqlPatterns) do
            if string.find(string.upper(message), string.upper(pattern)) then
                Helix.Security.LogSecurityEvent('sql_injection_attempt', source, {pattern = pattern, message = message})
                return true
            end
        end
    end

    -- Command injection patterns
    if config.enableCommandInjectionProtection then
        local cmdPatterns = {
            "%$%(",
            "`",
            "%$%(",
            "|",
            "&",
            ";",
            "rm%s+",
            "del%s+",
            "format%s+",
            "shutdown",
            "taskkill",
            "netstop",
            "sc%s+stop"
        }

        for _, pattern in ipairs(cmdPatterns) do
            if string.find(message, pattern) then
                Helix.Security.LogSecurityEvent('command_injection_attempt', source, {pattern = pattern, message = message})
                return true
            end
        end
    end

    -- File access patterns
    if config.enableFileAccessProtection then
        local filePatterns = {
            "%.%./",
            "%.%\\",
            "C:\\",
            "/etc/",
            "/home/",
            "/root/",
            "/var/",
            "/usr/",
            "server%.cfg",
            "fxmanifest%.lua",
            "__resource%.lua"
        }

        for _, pattern in ipairs(filePatterns) do
            if string.find(message, pattern) then
                Helix.Security.LogSecurityEvent('file_access_attempt', source, {pattern = pattern, message = message})
                return true
            end
        end
    end

    return false
end

-- Validate commands
function Helix.Security.ValidateCommand(source, command)
    if not command then return false end

    -- Check for dangerous commands
    local dangerousCommands = {
        "shutdown",
        "restart",
        "stop",
        "delete",
        "remove",
        "format",
        "fdisk",
        "mkfs",
        "dd",
        "wget",
        "curl",
        "nc",
        "ncat",
        "netcat",
        "bash",
        "sh",
        "zsh",
        "python",
        "perl",
        "ruby",
        "node",
        "npm",
        "yarn"
    }

    local cmdLower = string.lower(command)
    for _, dangerousCmd in ipairs(dangerousCommands) do
        if string.find(cmdLower, dangerousCmd) then
            return false
        end
    end

    return true
end

-- Rate limiting
function Helix.Security.CheckRateLimit(source)
    if not config.enableRateLimiting then return true end

    local playerIP = GetPlayerEndpoint(source)
    local currentTime = os.time()

    if not rateLimits[playerIP] then
        rateLimits[playerIP] = {count = 1, resetTime = currentTime + 60}
        return true
    end

    if currentTime > rateLimits[playerIP].resetTime then
        rateLimits[playerIP] = {count = 1, resetTime = currentTime + 60}
        return true
    end

    rateLimits[playerIP].count = rateLimits[playerIP].count + 1

    if rateLimits[playerIP].count > config.maxRequestsPerMinute then
        return false
    end

    return true
end

-- Block IP
function Helix.Security.BlockIP(ip, reason)
    blockedIPs[ip] = true

    -- Save to database if available
    if Config.UseMySQL then
        MySQL.Async.execute('INSERT INTO blocked_ips (ip_address, reason, blocked_at) VALUES (?, ?, NOW())',
            {ip, reason})
    end

    Helix.Logger.Warn("🚫 Blocked IP: " .. ip .. " - Reason: " .. reason)

    -- Auto-unblock after configured time
    Citizen.SetTimeout(config.blockDurationMinutes * 60 * 1000, function()
        blockedIPs[ip] = nil
        Helix.Logger.Info("✅ Unblocked IP: " .. ip)
    end)
end

-- Log security events
function Helix.Security.LogSecurityEvent(eventType, source, data)
    local logEntry = {
        timestamp = os.date('%Y-%m-%d %H:%M:%S'),
        eventType = eventType,
        source = source,
        playerName = GetPlayerName(source) or "Unknown",
        playerIP = GetPlayerEndpoint(source) or "Unknown",
        data = json.encode(data or {})
    }

    table.insert(securityLogs, logEntry)

    -- Keep only last 1000 entries in memory
    if #securityLogs > 1000 then
        table.remove(securityLogs, 1)
    end

    -- Save to database if available
    if Config.UseMySQL then
        MySQL.Async.execute([[
            INSERT INTO security_logs (event_type, player_id, player_name, ip_address, event_data)
            VALUES (?, ?, ?, ?, ?)
        ]], {
            eventType,
            source and tonumber(source) or nil,
            logEntry.playerName,
            logEntry.playerIP,
            logEntry.data
        })
    end

    if config.logSecurityEvents then
        Helix.Logger.Warn("🛡️ Security Event: " .. eventType ..
            " | Player: " .. logEntry.playerName ..
            " | IP: " .. logEntry.playerIP)
    end
end

-- Get security statistics
function Helix.Security.GetStats()
    return {
        blockedIPs = #blockedIPs,
        securityEvents = #securityLogs,
        rateLimitedIPs = 0, -- TODO: Count rate limited IPs
        lastSecurityEvent = securityLogs[#securityLogs]
    }
end

-- Start monitoring
function Helix.Security.StartMonitoring()
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(60000) -- Check every minute

            -- Clean up old rate limits
            local currentTime = os.time()
            for ip, data in pairs(rateLimits) do
                if currentTime > data.resetTime then
                    rateLimits[ip] = nil
                end
            end

            -- Log security stats
            local stats = Helix.Security.GetStats()
            if stats.blockedIPs > 0 or stats.securityEvents > 0 then
                Helix.Logger.Info("🛡️ Security Status - Blocked IPs: " .. stats.blockedIPs ..
                    " | Security Events: " .. stats.securityEvents)
            end
        end
    end)
end

-- Export functions
exports('CheckSecurity', Helix.Security.CheckMessageForExploits)
exports('GetSecurityStats', Helix.Security.GetStats)
exports('BlockIP', Helix.Security.BlockIP)

-- Initialize on load
local success, err = pcall(function()
    Helix.Security.Init()
end)

if not success then
    print("❌ Failed to initialize Security Framework: " .. tostring(err))
end
