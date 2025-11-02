Helix.Anticheat = {}

-- Detection flags and player data
local playerFlags = {}
local playerData = {}

-- Initialize anticheat
function Helix.Anticheat.Init()
    if not Config.Anticheat.Enabled then
        Helix.Logger.Info("Anticheat system disabled")
        return
    end

    Helix.Logger.Info("Initializing Helix Anticheat...")

    -- Clear flags on player join
    AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
        local src = source
        playerFlags[src] = {}
        playerData[src] = {
            lastPos = nil,
            lastHealth = 200,
            lastArmor = 0,
            joinTime = os.time(),
            explosions = 0,
            lastExplosion = 0
        }
    end)

    -- Clean up on player leave
    AddEventHandler('playerDropped', function(reason)
        local src = source
        playerFlags[src] = nil
        playerData[src] = nil
    end)

    -- Start monitoring thread with multi-core optimization
    Citizen.CreateThread(function()
        while Config.Anticheat.Enabled do
            -- Use thread pool to prevent blocking main thread
            Helix.CoreManager.ExecuteInPool('anticheat', function()
                return Helix.Anticheat.CheckAllPlayers()
            end, function(results)
                if results and results.flagged > 0 then
                    Helix.Logger.Warn("Anticheat flagged %d suspicious activities", results.flagged)
                end
            end)
            Citizen.Wait(Config.Anticheat.CheckInterval)
        end
    end)

    -- Event handlers for cheat detection
    AddEventHandler('explosionEvent', function(sender, ev)
        Helix.Anticheat.CheckExplosion(sender, ev)
    end)

    AddEventHandler('entityCreating', function(entity)
        Helix.Anticheat.CheckEntityCreation(entity)
    end)

    Helix.Logger.Info("Helix Anticheat initialized")
end

-- Main player check function
function Helix.Anticheat.CheckAllPlayers()
    local results = {checked = 0, flagged = 0, errors = 0}

    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if src and playerData[src] then
            results.checked = results.checked + 1

            local success = Helix.Logger.TryCatch(function()
                local flagged = Helix.Anticheat.CheckPlayer(src)
                if flagged then
                    results.flagged = results.flagged + 1
                end
                return flagged
            end, function(err)
                Helix.Logger.Error("Error checking player %s: %s", src, err)
                results.errors = results.errors + 1
                return false
            end)

            if not success then
                results.errors = results.errors + 1
            end
        end
    end

    return results
end

-- Individual player check
function Helix.Anticheat.CheckPlayer(src)
    if not playerData[src] then return false end

    local ped = GetPlayerPed(src)
    local flagged = false

    -- Health check
    if Config.Anticheat.Godmode then
        local health = GetEntityHealth(ped)
        if health > Config.Anticheat.MaxHealth then
            Helix.Anticheat.FlagPlayer(src, "godmode", string.format("Health too high: %d", health))
            flagged = true
        end

        -- Check for instant health regeneration
        if health > playerData[src].lastHealth + 10 then -- Allow some natural regen
            Helix.Anticheat.FlagPlayer(src, "health_regen", "Instant health regeneration detected")
            flagged = true
        end
        playerData[src].lastHealth = health
    end

    -- Armor check
    if Config.Anticheat.Godmode then
        local armor = GetPedArmour(ped)
        if armor > Config.Anticheat.MaxArmor then
            Helix.Anticheat.FlagPlayer(src, "godmode", string.format("Armor too high: %d", armor))
            flagged = true
        end
        playerData[src].lastArmor = armor
    end

    -- Speed check
    if Config.Anticheat.SpeedHack then
        local pos = GetEntityCoords(ped)
        if playerData[src].lastPos then
            local distance = Vdist(playerData[src].lastPos.x, playerData[src].lastPos.y, playerData[src].lastPos.z, pos.x, pos.y, pos.z)
            if distance > 50.0 then -- Too fast movement
                Helix.Anticheat.FlagPlayer(src, "speedhack", string.format("Speed hack detected: %.2f units", distance))
                flagged = true
            end
        end
        playerData[src].lastPos = pos
    end

    -- Weapon check
    if Config.Anticheat.WeaponHack then
        for i = 1, #Config.Anticheat.BannedWeapons do
            local weapon = Config.Anticheat.BannedWeapons[i]
            if HasPedGotWeapon(ped, GetHashKey(weapon), false) then
                Helix.Anticheat.FlagPlayer(src, "weaponhack", string.format("Banned weapon: %s", weapon))
                flagged = true
            end
        end
    end

    -- Infinite ammo check
    if Config.Anticheat.InfiniteAmmo then
        local weapon = GetSelectedPedWeapon(ped)
        if weapon ~= GetHashKey("WEAPON_UNARMED") then
            local ammo = GetAmmoInPedWeapon(ped, weapon)
            if ammo > 999 then
                Helix.Anticheat.FlagPlayer(src, "infiniteammo", "Infinite ammo detected")
                flagged = true
            end
        end
    end

    return flagged
end

-- Explosion detection
function Helix.Anticheat.CheckExplosion(sender, ev)
    if not Config.Anticheat.ExplosionSpam then return end

    if not playerData[sender] then return end

    local now = GetGameTimer()
    if now - playerData[sender].lastExplosion < 1000 then -- Less than 1 second apart
        playerData[sender].explosions = playerData[sender].explosions + 1
        if playerData[sender].explosions > 3 then
            Helix.Anticheat.FlagPlayer(sender, "explosion_spam", "Explosion spam detected")
        end
    else
        playerData[sender].explosions = 1
    end

    playerData[sender].lastExplosion = now
end

-- Entity creation check
function Helix.Anticheat.CheckEntityCreation(entity)
    -- Basic entity spam protection
    -- This is a simplified version - in production you'd want more sophisticated checks
    local entityType = GetEntityType(entity)
    if entityType == 2 or entityType == 3 then -- Vehicles or objects
        -- Could add rate limiting here
    end
end

-- Flag player for cheating
function Helix.Anticheat.FlagPlayer(src, cheatType, reason)
    if not playerFlags[src] then playerFlags[src] = {} end

    if not playerFlags[src][cheatType] then
        playerFlags[src][cheatType] = 0
    end

    playerFlags[src][cheatType] = playerFlags[src][cheatType] + 1

    Helix.Logger.Warn("Player %s flagged for %s: %s (count: %d)", src, cheatType, reason, playerFlags[src][cheatType])

    -- Auto kick/ban after multiple flags
    local totalFlags = 0
    for _, count in pairs(playerFlags[src]) do
        totalFlags = totalFlags + count
    end

    if totalFlags >= 5 then
        Helix.Anticheat.BanPlayer(src, "Multiple cheat detections")
    elseif totalFlags >= 3 then
        Helix.Anticheat.KickPlayer(src, "Suspicious activity detected")
    end
end

-- Kick player
function Helix.Anticheat.KickPlayer(src, reason)
    Helix.Logger.Warn("Kicking player %s: %s", src, reason)
    DropPlayer(src, Config.Anticheat.KickMessage .. " - " .. reason)
end

-- Ban player
function Helix.Anticheat.BanPlayer(src, reason)
    Helix.Logger.Error("Banning player %s: %s", src, reason)

    -- In a real implementation, you'd save bans to database
    -- For now, just kick with ban message
    DropPlayer(src, Config.Anticheat.BanMessage .. " - " .. reason)
end

-- Get player flags (for admin commands)
function Helix.Anticheat.GetPlayerFlags(src)
    return playerFlags[src] or {}
end

-- Clear player flags (admin command)
function Helix.Anticheat.ClearFlags(src)
    if playerFlags[src] then
        playerFlags[src] = {}
        Helix.Logger.Info("Cleared flags for player %s", src)
        return true
    end
    return false
end

-- Export functions
exports('GetPlayerFlags', Helix.Anticheat.GetPlayerFlags)
exports('ClearPlayerFlags', Helix.Anticheat.ClearFlags)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Anticheat.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize anticheat: %s", err)
end)
