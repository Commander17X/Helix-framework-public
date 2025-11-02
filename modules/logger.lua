Helix.Logger = {}

-- ANSI Color codes for colored console output
local colors = {
    reset = "^0",
    black = "^0",
    red = "^1",
    green = "^2",
    yellow = "^3",
    blue = "^4",
    magenta = "^5",
    cyan = "^6",
    white = "^7",
    bright_red = "^8",
    bright_green = "^9"
}

-- Log levels
local levels = {
    DEBUG = {name = "DEBUG", color = colors.cyan, priority = 1},
    INFO = {name = "INFO", color = colors.green, priority = 2},
    WARN = {name = "WARN", color = colors.yellow, priority = 3},
    ERROR = {name = "ERROR", color = colors.red, priority = 4},
    FATAL = {name = "FATAL", color = colors.bright_red, priority = 5}
}

-- Current log level (default to INFO, will be overridden by config)
local currentLevel = levels.INFO.priority
local loggingEnabled = true

-- Initialize logger with config values when available
Citizen.CreateThread(function()
    while not Config or not Config.Logging do
        Citizen.Wait(100)
    end

    if Config.Logging then
        loggingEnabled = Config.Logging.Enabled or true
        if Config.Logging.Level and levels[Config.Logging.Level] then
            currentLevel = levels[Config.Logging.Level].priority
        end
        Helix.Logger.Info("Logger initialized with level: %s", Config.Logging.Level or "INFO")
    end
end)

function Helix.Logger.SetLogLevel(level)
    if levels[level] then
        currentLevel = levels[level].priority
        Helix.Logger.Info("Log level changed to: %s", level)
    end
end

function Helix.Logger.Log(level, message, ...)
    if not loggingEnabled then return end
    if not levels[level] or levels[level].priority < currentLevel then return end

    local formatted = string.format(message, ...)
    local timestamp = os.date("%H:%M:%S")
    local prefix = string.format("[%sHelix-Core^0] [%s%s^0] ", colors.blue, levels[level].color, levels[level].name)

    print(prefix .. formatted)

    -- Send to Discord if enabled (check config safely)
    if Config and Config.Logging and Config.Logging.DiscordWebhook and Config.Logging.DiscordWebhook ~= "" then
        Helix.Logger.SendDiscordWebhook(level, formatted)
    end

    -- Send in-game notification for errors and warnings
    if level == "ERROR" or level == "FATAL" then
        Helix.Logger.SendInGameNotification('error', levels[level].name, formatted)
    elseif level == "WARN" then
        Helix.Logger.SendInGameNotification('warning', levels[level].name, formatted)
    end
end

function Helix.Logger.Debug(message, ...)
    Helix.Logger.Log("DEBUG", message, ...)
end

function Helix.Logger.Info(message, ...)
    Helix.Logger.Log("INFO", message, ...)
end

function Helix.Logger.Warn(message, ...)
    Helix.Logger.Log("WARN", message, ...)
end

function Helix.Logger.Error(message, ...)
    Helix.Logger.Log("ERROR", message, ...)
end

function Helix.Logger.Fatal(message, ...)
    Helix.Logger.Log("FATAL", message, ...)
end

-- In-game notification integration
function Helix.Logger.SendInGameNotification(type, title, message)
    -- Only send to clients if we're on the server side
    if IsDuplicityVersion() then
        -- Send to all players (can be filtered by permission if needed)
        TriggerClientEvent('helix:logger:notification', -1, {
            type = type,
            title = title,
            text = message
        })
    end
end

-- Discord webhook integration
function Helix.Logger.SendDiscordWebhook(level, message)
    if not Config.Logging.DiscordWebhook or Config.Logging.DiscordWebhook == "" then return end

    local embeds = {{
        title = string.format("Helix-Core %s", levels[level].name),
        description = message,
        color = level == "ERROR" and 16711680 or level == "WARN" and 16776960 or 65280,
        timestamp = os.date("!%Y-%m-%dT%H:%M:%S")
    }}

    PerformHttpRequest(Config.Logging.DiscordWebhook, function(err, text, headers)
        if err ~= 200 then
            print(string.format("[Helix-Core] Failed to send Discord webhook: %s", err))
        end
    end, 'POST', json.encode({embeds = embeds}), {['Content-Type'] = 'application/json'})
end

-- Error handling wrapper
function Helix.Logger.TryCatch(func, errorHandler)
    local success, result = pcall(func)
    if not success then
        Helix.Logger.Error("Caught error: %s", result)
        if errorHandler then
            pcall(errorHandler, result)
        end
        return false
    end
    return true, result
end

-- Initialize logger
Helix.Logger.Info("Logger system initialized")
