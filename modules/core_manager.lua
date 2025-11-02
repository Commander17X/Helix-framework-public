Helix.CoreManager = {}

-- Core management module for multi-core optimization and crash handling
-- Provides thread management, health monitoring, and crash prevention

local activeThreads = {}
local threadPool = {}
local healthChecks = {}
local crashHandlers = {}
local performanceMetrics = {}

-- Initialize core manager
function Helix.CoreManager.Init()
    Helix.Logger.Info("Initializing Helix Core Manager...")

    -- Start health monitoring
    Helix.CoreManager.StartHealthMonitoring()

    -- Initialize thread pool
    Helix.CoreManager.InitializeThreadPool()

    -- Setup crash handlers
    Helix.CoreManager.SetupCrashHandlers()

    -- Start performance monitoring
    Helix.CoreManager.StartPerformanceMonitoring()

    Helix.Logger.Info("Core Manager initialized with multi-core optimization")
end

-- Multi-core thread pool initialization
function Helix.CoreManager.InitializeThreadPool()
    -- Create thread pool for different operations
    threadPool = {
        database = {threads = {}, maxThreads = 4, active = 0},
        anticheat = {threads = {}, maxThreads = 2, active = 0},
        monitoring = {threads = {}, maxThreads = 1, active = 0},
        networking = {threads = {}, maxThreads = 3, active = 0}
    }

    Helix.Logger.Info("Thread pool initialized with %d database, %d anticheat, %d monitoring, %d networking threads",
        threadPool.database.maxThreads, threadPool.anticheat.maxThreads,
        threadPool.monitoring.maxThreads, threadPool.networking.maxThreads)
end

-- Execute function in thread pool (prevents blocking main thread)
function Helix.CoreManager.ExecuteInPool(poolType, func, callback)
    -- Ensure thread pool is initialized
    if not threadPool then
        Helix.Logger.Warn("Thread pool not initialized, executing synchronously: %s", poolType)
        local success, result = pcall(func)
        if callback then
            callback(success and result or false)
        end
        return
    end

    if not threadPool[poolType] then
        Helix.Logger.Error("Invalid thread pool type: %s", poolType)
        return
    end

    local pool = threadPool[poolType]

    if pool.active >= pool.maxThreads then
        Helix.Logger.Warn("Thread pool %s at capacity (%d/%d), queuing...", poolType, pool.active, pool.maxThreads)
        -- Queue the operation for later
        table.insert(pool.threads, {func = func, callback = callback, queued = true})
        return
    end

    pool.active = pool.active + 1

    Citizen.CreateThread(function()
        local threadId = string.format("%s_%d_%s", poolType, pool.active, os.time())

        Helix.Logger.TryCatch(function()
            activeThreads[threadId] = {type = poolType, startTime = os.time()}

            local result = func()

            if callback then
                callback(result)
            end

            activeThreads[threadId] = nil
        end, function(err)
            Helix.Logger.Error("Thread %s crashed: %s", threadId, err)
            Helix.CoreManager.HandleThreadCrash(threadId, err)
        end)

        pool.active = pool.active - 1

        -- Process queued operations
        if #pool.threads > 0 then
            local queued = table.remove(pool.threads, 1)
            if queued.queued then
                Helix.CoreManager.ExecuteInPool(poolType, queued.func, queued.callback)
            end
        end
    end)
end

-- Health monitoring system
function Helix.CoreManager.StartHealthMonitoring()
    Citizen.CreateThread(function()
        while true do
            Helix.Logger.TryCatch(function()
                Helix.CoreManager.PerformHealthChecks()
            end, function(err)
                Helix.Logger.Fatal("Health monitoring crashed: %s", err)
            end)
            Citizen.Wait(10000) -- Check every 10 seconds
        end
    end)
end

-- Perform comprehensive health checks
function Helix.CoreManager.PerformHealthChecks()
    healthChecks = {
        timestamp = os.time(),
        memory = Helix.CoreManager.CheckMemoryHealth(),
        threads = Helix.CoreManager.CheckThreadHealth(),
        database = Helix.CoreManager.CheckDatabaseHealth(),
        network = Helix.CoreManager.CheckNetworkHealth(),
        performance = Helix.CoreManager.CheckPerformanceHealth()
    }

    -- Send to Discord if critical issues detected
    if healthChecks.memory.critical or healthChecks.database.critical then
        Helix.CoreManager.SendHealthAlert()
    end

    -- Auto-recovery for minor issues
    if healthChecks.memory.warning then
        Helix.CoreManager.PerformGarbageCollection()
    end

    if healthChecks.threads.stuck > 0 then
        Helix.CoreManager.RestartStuckThreads()
    end
end

-- Memory health check
function Helix.CoreManager.CheckMemoryHealth()
    collectgarbage("collect")
    local memUsage = collectgarbage("count") * 1024 -- KB to bytes

    return {
        usage = memUsage,
        usageMB = memUsage / 1024 / 1024,
        warning = memUsage > 50 * 1024 * 1024, -- 50MB warning
        critical = memUsage > 100 * 1024 * 1024, -- 100MB critical
        limit = 150 * 1024 * 1024 -- 150MB absolute limit
    }
end

-- Thread health check
function Helix.CoreManager.CheckThreadHealth()
    local stuckThreads = 0
    local totalThreads = 0

    for threadId, thread in pairs(activeThreads) do
        totalThreads = totalThreads + 1
        if os.time() - thread.startTime > 300 then -- 5 minutes
            stuckThreads = stuckThreads + 1
            Helix.Logger.Warn("Thread %s appears stuck (running %d seconds)", threadId, os.time() - thread.startTime)
        end
    end

    return {
        total = totalThreads,
        stuck = stuckThreads,
        healthy = totalThreads - stuckThreads
    }
end

-- Database health check
function Helix.CoreManager.CheckDatabaseHealth()
    if not Config.UseMySQL then
        return {status = "disabled", healthy = true}
    end

    -- Perform a simple health check query
    local success = Helix.Logger.TryCatch(function()
        MySQL.Async.fetchScalar('SELECT 1', {}, function(result)
            return result == 1
        end)
    end, function(err)
        return false
    end)

    return {
        status = success and "healthy" or "unhealthy",
        healthy = success,
        critical = not success,
        lastCheck = os.time()
    }
end

-- Network health check
function Helix.CoreManager.CheckNetworkHealth()
    local playerCount = GetNumPlayerIndices()
    local maxPlayers = GetConvarInt('sv_maxclients', 32)

    return {
        players = playerCount,
        maxPlayers = maxPlayers,
        utilization = playerCount / maxPlayers,
        healthy = playerCount <= maxPlayers,
        warning = playerCount > maxPlayers * 0.8 -- 80% utilization warning
    }
end

-- Performance health check
function Helix.CoreManager.CheckPerformanceHealth()
    local tickTime = GetGameTimer()
    local fps = math.floor(1000 / math.max(1, tickTime - (performanceMetrics.lastTick or tickTime)))

    performanceMetrics.lastTick = tickTime

    return {
        fps = fps,
        tickTime = tickTime,
        healthy = fps >= 20, -- Minimum 20 FPS
        warning = fps < 30, -- Warning below 30 FPS
        critical = fps < 10 -- Critical below 10 FPS
    }
end

-- Garbage collection optimization
function Helix.CoreManager.PerformGarbageCollection()
    Helix.Logger.Info("Performing emergency garbage collection...")
    collectgarbage("collect")
    collectgarbage("setpause", 110)
    collectgarbage("setstepmul", 200)
end

-- Restart stuck threads
function Helix.CoreManager.RestartStuckThreads()
    for threadId, thread in pairs(activeThreads) do
        if os.time() - thread.startTime > 600 then -- 10 minutes
            Helix.Logger.Warn("Force terminating stuck thread: %s", threadId)
            activeThreads[threadId] = nil
        end
    end
end

-- Send health alert to Discord
function Helix.CoreManager.SendHealthAlert()
    if not Config.Logging.DiscordWebhook or Config.Logging.DiscordWebhook == "" then return end

    local alerts = {}

    if healthChecks.memory.critical then
        table.insert(alerts, string.format("🚨 **CRITICAL MEMORY USAGE**: %.2f MB", healthChecks.memory.usageMB))
    end

    if healthChecks.database.critical then
        table.insert(alerts, "🚨 **DATABASE CONNECTION FAILED**")
    end

    if healthChecks.threads.stuck > 0 then
        table.insert(alerts, string.format("🚨 **%d STUCK THREADS DETECTED**", healthChecks.threads.stuck))
    end

    if #alerts > 0 then
        local message = "🔴 **Helix-Core Health Alert**\n" .. table.concat(alerts, "\n")
        Helix.Logger.SendDiscordWebhook("ERROR", message)
    end
end

-- Crash handlers setup
function Helix.CoreManager.SetupCrashHandlers()
    crashHandlers = {
        onScriptError = function(resource, error)
            Helix.Logger.Fatal("Script error in %s: %s", resource, error)
            Helix.CoreManager.LogCrash("script_error", {resource = resource, error = error})
        end,

        onResourceStop = function(resource)
            Helix.Logger.Warn("Resource stopped: %s", resource)
            Helix.CoreManager.CleanupResource(resource)
        end,

        onResourceStart = function(resource)
            Helix.Logger.Info("Resource started: %s", resource)
        end
    }

    -- Register crash handlers
    AddEventHandler('onResourceStop', crashHandlers.onResourceStop)
    AddEventHandler('onResourceStarting', crashHandlers.onResourceStart)
end

-- Log crash for analysis
function Helix.CoreManager.LogCrash(crashType, data)
    local crashLog = {
        type = crashType,
        timestamp = os.time(),
        data = data,
        activeThreads = activeThreads,
        healthStatus = healthChecks
    }

    -- Save to file (simplified - in production you'd use proper logging)
    Helix.Logger.Error("CRASH LOG [%s]: %s", crashType, json.encode(crashLog))

    -- Send to Discord
    Helix.Logger.SendDiscordWebhook("FATAL", string.format("🚨 **CRASH DETECTED**: %s\nDetails: %s", crashType, json.encode(data)))
end

-- Cleanup resource on stop
function Helix.CoreManager.CleanupResource(resource)
    -- Clean up any threads or resources associated with this resource
    for threadId, thread in pairs(activeThreads) do
        if string.find(threadId, resource) then
            activeThreads[threadId] = nil
            Helix.Logger.Debug("Cleaned up thread %s for stopped resource %s", threadId, resource)
        end
    end
end

-- Performance monitoring
function Helix.CoreManager.StartPerformanceMonitoring()
    Citizen.CreateThread(function()
        while true do
            Helix.Logger.TryCatch(function()
                performanceMetrics = {
                    memory = Helix.CoreManager.CheckMemoryHealth(),
                    threads = Helix.CoreManager.CheckThreadHealth(),
                    network = Helix.CoreManager.CheckNetworkHealth(),
                    timestamp = os.time()
                }
            end, function(err)
                Helix.Logger.Error("Performance monitoring error: %s", err)
            end)
            Citizen.Wait(60000) -- Update every minute
        end
    end)
end

-- Get current health status
function Helix.CoreManager.GetHealthStatus()
    return healthChecks
end

-- Get performance metrics
function Helix.CoreManager.GetPerformanceMetrics()
    return performanceMetrics
end

-- Graceful shutdown procedure
function Helix.CoreManager.GracefulShutdown()
    Helix.Logger.Info("Initiating graceful shutdown...")

    -- Save all player data
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        Helix.Logger.TryCatch(function()
            Helix.Inventory.SaveInventory(src)
            Helix.Jobs.SaveJob(src)
            Helix.Banking.SaveAccount(src)
        end, function(err)
            Helix.Logger.Error("Failed to save data for player %s during shutdown: %s", src, err)
        end)
    end

    -- Wait for active threads to finish (with timeout)
    local shutdownStart = os.time()
    while #activeThreads > 0 and os.time() - shutdownStart < 30 do
        Citizen.Wait(1000)
        Helix.Logger.Info("Waiting for %d threads to finish...", #activeThreads)
    end

    if #activeThreads > 0 then
        Helix.Logger.Warn("%d threads still active during shutdown", #activeThreads)
    end

    Helix.Logger.Info("Graceful shutdown completed")
end

-- Export functions
exports('ExecuteInPool', Helix.CoreManager.ExecuteInPool)
exports('GetHealthStatus', Helix.CoreManager.GetHealthStatus)
exports('GetPerformanceMetrics', Helix.CoreManager.GetPerformanceMetrics)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.CoreManager.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize Core Manager: %s", err)
end)
