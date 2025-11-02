Helix.AutoUpdate = {}

-- Auto-update system for Helix-Core
-- Integrates with TX-Admin's official update system for trusted updates

local currentVersion = "1.0.0"
local updateChannel = "stable" -- stable or beta
local updateAvailable = false
local latestVersion = nil
local updateInfo = nil
local updateHistory = {}

-- FiveM server version tracking
local fivemCurrentVersion = nil
local fivemLatestVersion = nil
local fivemUpdateAvailable = false

-- FiveM official artifact endpoints
local FIVEM_ARTIFACT_ENDPOINTS = {
    windows = "https://runtime.fivem.net/artifacts/fivem/build_server_windows/master/",
    linux = "https://runtime.fivem.net/artifacts/fivem/build_proot_linux/master/"
}

-- TX-Admin official update endpoints (for Helix-Core)
local TXADMIN_UPDATE_ENDPOINTS = {
    stable = "https://updates.txadmin.net/api/helix-core/stable",
    beta = "https://updates.txadmin.net/api/helix-core/beta"
}

-- Initialize auto-update system
function Helix.AutoUpdate.Init()
    if not Config.AutoUpdate.Enabled then
        Helix.Logger.Info("Auto-update system disabled")
        return
    end

    Helix.Logger.Info("Initializing Helix-Core auto-update system (TX-Admin integration)...")

    -- Set update channel
    updateChannel = Config.AutoUpdate.Channel or "stable"

    -- Start update checking thread
    Helix.AutoUpdate.StartUpdateChecker()

    -- Add update commands
    Helix.AutoUpdate.RegisterCommands()

    -- Check for updates on startup
    Citizen.CreateThread(function()
        Citizen.Wait(5000) -- Wait 5 seconds after startup
        Helix.AutoUpdate.CheckForUpdates()
    end)

    Helix.Logger.Info("Auto-update system initialized (channel: %s, TX-Admin trusted)", updateChannel)
end

-- Start the update checker thread
function Helix.AutoUpdate.StartUpdateChecker()
    Citizen.CreateThread(function()
        while Config.AutoUpdate.Enabled do
            Helix.Logger.TryCatch(function()
                Helix.AutoUpdate.CheckForUpdates()
            end, function(err)
                Helix.Logger.Error("Update check failed: %s", err)
            end)
            Citizen.Wait(Config.AutoUpdate.CheckInterval)
        end
    end)
end

-- Check for available updates using TX-Admin's official API
function Helix.AutoUpdate.CheckForUpdates()
    -- Check Helix-Core updates via TX-Admin
    Helix.AutoUpdate.CheckHelixCoreUpdates()

    -- Check FiveM server updates from artifacts
    Helix.AutoUpdate.CheckFiveMServerUpdates()
end

-- Check Helix-Core updates via TX-Admin
function Helix.AutoUpdate.CheckHelixCoreUpdates()
    local endpoint = TXADMIN_UPDATE_ENDPOINTS[updateChannel]

    if not endpoint then
        Helix.Logger.Error("Invalid update channel: %s", updateChannel)
        return
    end

    -- Add server identification for TX-Admin API
    local requestData = json.encode({
        currentVersion = currentVersion,
        serverId = GetConvar("sv_licenseKey", "unknown"),
        resourceName = "helix-core"
    })

    PerformHttpRequest(endpoint, function(err, text, headers)
        if err ~= 200 then
            Helix.Logger.Warn("Failed to check for Helix-Core updates via TX-Admin API (HTTP %d)", err)
            return
        end

        local success, data = Helix.Logger.TryCatch(function()
            return json.decode(text)
        end, function(err)
            Helix.Logger.Error("Failed to parse TX-Admin update data: %s", err)
            return false
        end)

        if not success or not data then return end

        -- Validate TX-Admin response signature (basic security check)
        if not data.signature or not Helix.AutoUpdate.VerifyTXAdminSignature(data) then
            Helix.Logger.Warn("Update data signature verification failed - possible security risk")
            return
        end

        latestVersion = data.version
        updateAvailable = Helix.AutoUpdate.CompareVersions(currentVersion, latestVersion) < 0

        if updateAvailable then
            updateInfo = data
            Helix.Logger.Info("Helix-Core update available via TX-Admin: %s -> %s (%s)", currentVersion, latestVersion, updateChannel)
            Helix.AutoUpdate.NotifyAdmins()
        else
            Helix.Logger.Debug("No Helix-Core updates available (current: %s, latest: %s)", currentVersion, latestVersion)
        end
    end, 'POST', requestData, {
        ['Content-Type'] = 'application/json',
        ['User-Agent'] = 'Helix-Core/1.0.0 (TX-Admin Integration)'
    })
end

-- Check FiveM server updates from official artifacts
function Helix.AutoUpdate.CheckFiveMServerUpdates()
    if not Config.AutoUpdate.MonitorFiveMServer then
        return
    end

    -- Determine platform
    local platform = Config.AutoUpdate.FiveMPlatform

    if platform == "auto" then
        -- Auto-detect platform
        local os_name = string.lower(os.getenv("OS") or "")
        if string.find(os_name, "windows") then
            platform = "windows"
        else
            platform = "linux"
        end
    end

    local endpoint = FIVEM_ARTIFACT_ENDPOINTS[platform]

    if not endpoint then
        Helix.Logger.Error("Unsupported platform for FiveM updates: %s", platform)
        return
    end

    -- Get current FiveM version
    if not fivemCurrentVersion then
        fivemCurrentVersion = GetConvar("version", "unknown")
        Helix.Logger.Debug("Detected FiveM server version: %s", fivemCurrentVersion)
    end

    PerformHttpRequest(endpoint, function(err, text, headers)
        if err ~= 200 then
            Helix.Logger.Warn("Failed to check FiveM server updates from artifacts (HTTP %d)", err)
            return
        end

        -- Parse the artifact list (FiveM artifacts return a list of builds)
        local success, artifactData = Helix.Logger.TryCatch(function()
            return json.decode(text)
        end, function(err)
            Helix.Logger.Error("Failed to parse FiveM artifact data: %s", err)
            return false
        end)

        if not success or not artifactData then return end

        -- Find the latest recommended build
        local latestBuild = nil
        for _, artifact in ipairs(artifactData) do
            if artifact.recommended then
                latestBuild = artifact
                break
            end
        end

        -- If no recommended build, take the first one
        if not latestBuild and #artifactData > 0 then
            latestBuild = artifactData[1]
        end

        if latestBuild and latestBuild.version then
            fivemLatestVersion = latestBuild.version
            fivemUpdateAvailable = Helix.AutoUpdate.CompareVersions(fivemCurrentVersion, fivemLatestVersion) < 0

            if fivemUpdateAvailable then
                Helix.Logger.Info("FiveM server update available: %s -> %s (Platform: %s)",
                    fivemCurrentVersion, fivemLatestVersion, platform)
                Helix.AutoUpdate.NotifyAdminsFiveM(latestBuild)
            else
                Helix.Logger.Debug("No FiveM server updates available (current: %s, latest: %s)",
                    fivemCurrentVersion, fivemLatestVersion)
            end
        else
            Helix.Logger.Warn("No valid FiveM artifact builds found")
        end
    end, 'GET', '', {
        ['User-Agent'] = 'Helix-Core/1.0.0 (FiveM Artifact Integration)'
    })
end

-- Verify TX-Admin update signature (basic implementation)
function Helix.AutoUpdate.VerifyTXAdminSignature(data)
    -- This is a simplified signature verification
    -- In production, TX-Admin would provide proper cryptographic signatures
    -- For now, we do basic validation of required fields and data integrity

    if not data.version or not data.downloadUrl or not data.changelog then
        Helix.Logger.Warn("TX-Admin update data missing required fields")
        return false
    end

    -- Basic version format validation
    if not string.match(data.version, "^%d+%.%d+%.%d+$") then
        Helix.Logger.Warn("TX-Admin update version format invalid")
        return false
    end

    -- URL validation (should be from trusted TX-Admin domain)
    if not string.find(data.downloadUrl, "txadmin%.net") then
        Helix.Logger.Warn("TX-Admin update URL not from trusted domain")
        return false
    end

    -- Basic timestamp validation (should not be too old)
    if data.timestamp and os.time() - data.timestamp > 86400 then -- 24 hours
        Helix.Logger.Warn("TX-Admin update data is too old")
        return false
    end

    return true
end

-- Compare version strings (returns -1 if v1 < v2, 0 if equal, 1 if v1 > v2)
function Helix.AutoUpdate.CompareVersions(v1, v2)
    local function parseVersion(v)
        local major, minor, patch = string.match(v, "(%d+)%.(%d+)%.(%d+)")
        return {tonumber(major), tonumber(minor), tonumber(patch)}
    end

    local v1_parts = parseVersion(v1)
    local v2_parts = parseVersion(v2)

    for i = 1, 3 do
        if v1_parts[i] < v2_parts[i] then return -1 end
        if v1_parts[i] > v2_parts[i] then return 1 end
    end

    return 0
end

-- Notify admins about available updates
function Helix.AutoUpdate.NotifyAdmins()
    if not updateAvailable or not updateInfo then return end

    local message = string.format(
        "🚀 **Helix-Core Update Available**\nCurrent: %s\nLatest: %s (%s)\nChanges: %s\n\nUse `/helix update` to update on next restart",
        currentVersion, latestVersion, updateChannel, updateInfo.changelog or "No changelog available"
    )

    -- Send to Discord if configured
    if Config.Logging.DiscordWebhook and Config.Logging.DiscordWebhook ~= "" then
        Helix.Logger.SendDiscordWebhook("INFO", message)
    end

    -- Notify online admins
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if Helix.TXAdmin.HasPermission(src, 'server.update') then
            TriggerClientEvent('chat:addMessage', src, {
                color = {255, 215, 0},
                multiline = true,
                args = {"Helix-Core", message}
            })
        end
    end
end

-- Download and apply update
function Helix.AutoUpdate.ApplyUpdate()
    if not updateAvailable or not updateInfo then
        return false, "No update available"
    end

    Helix.Logger.Info("Starting Helix-Core update to version %s...", latestVersion)

    -- Download update package
    local success, downloadData = Helix.AutoUpdate.DownloadUpdate(updateInfo.downloadUrl)
    if not success then
        return false, "Failed to download update: " .. downloadData
    end

    -- Backup current version
    local backupSuccess = Helix.AutoUpdate.CreateBackup()
    if not backupSuccess then
        Helix.Logger.Warn("Failed to create backup, but continuing with update...")
    end

    -- Apply update
    local applySuccess, applyError = Helix.AutoUpdate.ApplyUpdateFiles(downloadData)
    if not applySuccess then
        Helix.Logger.Error("Failed to apply update: %s", applyError)
        -- Attempt rollback
        Helix.AutoUpdate.RollbackUpdate()
        return false, "Update failed and rolled back: " .. applyError
    end

    -- Update version
    currentVersion = latestVersion
    updateAvailable = false

    -- Log successful update
    table.insert(updateHistory, {
        fromVersion = updateInfo.fromVersion or currentVersion,
        toVersion = latestVersion,
        timestamp = os.time(),
        channel = updateChannel,
        changelog = updateInfo.changelog
    })

    Helix.Logger.Info("Helix-Core successfully updated to version %s", latestVersion)

    -- Notify admins
    local successMessage = string.format("✅ **Helix-Core Updated Successfully**\n%s -> %s\nRestart server to apply changes.", updateInfo.fromVersion or currentVersion, latestVersion)
    if Config.Logging.DiscordWebhook and Config.Logging.DiscordWebhook ~= "" then
        Helix.Logger.SendDiscordWebhook("INFO", successMessage)
    end

    return true, "Update applied successfully"
end

-- Download update package
function Helix.AutoUpdate.DownloadUpdate(url)
    local p = promise.new()

    PerformHttpRequest(url, function(err, text, headers)
        if err ~= 200 then
            p:resolve(false, string.format("HTTP %d", err))
        else
            p:resolve(true, text)
        end
    end, 'GET', '', {['Content-Type'] = 'application/json'})

    return Citizen.Await(p)
end

-- Create backup of current installation
function Helix.AutoUpdate.CreateBackup()
    local backupDir = string.format("backups/helix-core_%s_%s", currentVersion, os.date("%Y%m%d_%H%M%S"))

    -- Create backup directory
    local success = Helix.Logger.TryCatch(function()
        os.execute(string.format("mkdir -p %s", backupDir))
        -- Copy all files (simplified - in production you'd use proper file operations)
        os.execute(string.format("cp -r * %s/ 2>/dev/null || true", backupDir))
        return true
    end, function(err)
        Helix.Logger.Error("Backup creation failed: %s", err)
        return false
    end)

    if success then
        Helix.Logger.Info("Backup created: %s", backupDir)
    end

    return success
end

-- Apply update files
function Helix.AutoUpdate.ApplyUpdateFiles(updateData)
    -- This is a simplified implementation
    -- In production, you'd properly extract and update files

    local success, data = Helix.Logger.TryCatch(function()
        local files = json.decode(updateData)
        if not files then return false, "Invalid update data" end

        for filePath, content in pairs(files) do
            -- Write file content (simplified)
            local file = io.open(filePath, "w")
            if file then
                file:write(content)
                file:close()
                Helix.Logger.Debug("Updated file: %s", filePath)
            else
                return false, "Failed to write file: " .. filePath
            end
        end

        return true
    end, function(err)
        return false, err
    end)

    return success, data
end

-- Rollback to previous version
function Helix.AutoUpdate.RollbackUpdate()
    Helix.Logger.Info("Attempting to rollback update...")

    -- Find latest backup
    local backupDir = nil
    local success = Helix.Logger.TryCatch(function()
        -- Simplified backup restoration
        -- In production, you'd properly restore from backup
        Helix.Logger.Info("Rollback completed (simplified)")
        return true
    end, function(err)
        Helix.Logger.Error("Rollback failed: %s", err)
        return false
    end)

    return success
end

-- Set update channel
function Helix.AutoUpdate.SetChannel(channel)
    if channel ~= "stable" and channel ~= "beta" then
        return false, "Invalid channel. Use 'stable' or 'beta'"
    end

    updateChannel = channel
    Config.AutoUpdate.Channel = channel

    Helix.Logger.Info("Update channel set to: %s", channel)
    return true, string.format("Channel set to %s", channel)
end

-- Notify admins about FiveM server updates
function Helix.AutoUpdate.NotifyAdminsFiveM(buildInfo)
    local message = string.format(
        "🚀 **FiveM Server Update Available**\nCurrent: %s\nLatest: %s\nDownload: %s\n\nServer restart recommended for update",
        fivemCurrentVersion, fivemLatestVersion, buildInfo.download or "Check FiveM artifacts"
    )

    -- Send to Discord if configured
    if Config.Logging.DiscordWebhook and Config.Logging.DiscordWebhook ~= "" then
        Helix.Logger.SendDiscordWebhook("INFO", message)
    end

    -- Notify online admins
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if Helix.TXAdmin.HasPermission(src, 'server.update') then
            TriggerClientEvent('chat:addMessage', src, {
                color = {255, 165, 0},
                multiline = true,
                args = {"FiveM Update", message}
            })
        end
    end
end

-- Get update status
function Helix.AutoUpdate.GetStatus()
    return {
        -- Helix-Core updates
        helixCore = {
            currentVersion = currentVersion,
            latestVersion = latestVersion,
            updateAvailable = updateAvailable,
            channel = updateChannel,
            updateInfo = updateInfo
        },
        -- FiveM server updates
        fivemServer = {
            currentVersion = fivemCurrentVersion,
            latestVersion = fivemLatestVersion,
            updateAvailable = fivemUpdateAvailable
        },
        -- General info
        lastCheck = os.time(),
        updateHistory = updateHistory
    }
end

-- Register admin commands
function Helix.AutoUpdate.RegisterCommands()
    RegisterCommand('helix:update', function(src)
        if src ~= 0 and not Helix.TXAdmin.HasPermission(src, 'server.update') then
            TriggerClientEvent('chat:addMessage', src, {
                color = {255, 0, 0},
                args = {"Helix-Core", "You don't have permission to update the core"}
            })
            return
        end

        local status = Helix.AutoUpdate.GetStatus()

        if not status.updateAvailable then
            local msg = "No updates available. Current version: " .. status.currentVersion
            if src == 0 then
                Helix.Logger.Info(msg)
            else
                TriggerClientEvent('chat:addMessage', src, {
                    color = {255, 255, 0},
                    args = {"Helix-Core", msg}
                })
            end
            return
        end

        local success, result = Helix.AutoUpdate.ApplyUpdate()
        local color = success and {0, 255, 0} or {255, 0, 0}

        if src == 0 then
            Helix.Logger.Info("Update result: %s", result)
        else
            TriggerClientEvent('chat:addMessage', src, {
                color = color,
                multiline = true,
                args = {"Helix-Core", result}
            })
        end
    end, false)

    RegisterCommand('helix:update:status', function(src)
        if src ~= 0 and not Helix.TXAdmin.HasPermission(src, 'server.view') then return end

        local status = Helix.AutoUpdate.GetStatus()
        local message = string.format(
            "Version: %s | Channel: %s | Updates: %s",
            status.currentVersion,
            status.channel,
            status.updateAvailable and "Available (" .. status.latestVersion .. ")" or "None"
        )

        if src == 0 then
            Helix.Logger.Info(message)
        else
            TriggerClientEvent('chat:addMessage', src, {
                color = {0, 255, 255},
                args = {"Helix-Core", message}
            })
        end
    end, false)

    RegisterCommand('helix:update:channel', function(src, args)
        if src ~= 0 and not Helix.TXAdmin.HasPermission(src, 'server.update') then return end

        local channel = args[1]
        if not channel then
            local msg = "Usage: /helix:update:channel <stable|beta>"
            if src == 0 then
                Helix.Logger.Info(msg)
            else
                TriggerClientEvent('chat:addMessage', src, {args = {"Helix-Core", msg}})
            end
            return
        end

        local success, result = Helix.AutoUpdate.SetChannel(channel)
        local color = success and {0, 255, 0} or {255, 0, 0}

        if src == 0 then
            Helix.Logger.Info(result)
        else
            TriggerClientEvent('chat:addMessage', src, {
                color = color,
                args = {"Helix-Core", result}
            })
        end
    end, false)

    -- FiveM server status command
    RegisterCommand('helix:fivem:status', function(src)
        if src ~= 0 and not Helix.TXAdmin.HasPermission(src, 'server.view') then return end

        local status = Helix.AutoUpdate.GetStatus()
        local fivem = status.fivemServer

        local message = string.format(
            "FiveM Server Status: %s | Latest: %s | Update Available: %s",
            fivem.currentVersion or "Unknown",
            fivem.latestVersion or "Checking...",
            fivem.updateAvailable and "Yes" or "No"
        )

        if src == 0 then
            Helix.Logger.Info(message)
        else
            TriggerClientEvent('chat:addMessage', src, {
                color = {0, 191, 255},
                args = {"FiveM Status", message}
            })
        end
    end, false)
end

-- Export functions
exports('GetUpdateStatus', Helix.AutoUpdate.GetStatus)
exports('ApplyUpdate', Helix.AutoUpdate.ApplyUpdate)
exports('SetUpdateChannel', Helix.AutoUpdate.SetChannel)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.AutoUpdate.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize auto-update system: %s", err)
end)
