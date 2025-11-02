Helix.Players = {}

-- Player data cache
local players = {}

-- Register player on first join
function Helix.Players.RegisterPlayer(src)
    if not Config.UseMySQL then return end

    local identifiers = GetPlayerIdentifiers(src)
    local steamId = nil
    local license = nil

    for _, id in ipairs(identifiers) do
        if string.find(id, "steam:") then steamId = id end
        if string.find(id, "license:") then license = id end
    end

    if steamId then
        MySQL.Async.execute('INSERT IGNORE INTO players (steam_id, license, first_join) VALUES (?, ?, NOW())',
            {steamId, license},
            function(rowsChanged)
                if rowsChanged > 0 then
                    print(("[Helix-Core] New player registered: %s"):format(steamId))
                end
            end
        )
    end
end

-- Get player data
function Helix.Players.GetPlayer(src)
    if not Config.UseMySQL then return {} end

    local identifiers = GetPlayerIdentifiers(src)
    local steamId = nil

    for _, id in ipairs(identifiers) do
        if string.find(id, "steam:") then steamId = id break end
    end

    if steamId then
        local result = MySQL.Sync.fetchAll('SELECT * FROM players WHERE steam_id = ?', {steamId})
        return result[1] or {}
    end

    return {}
end

exports('RegisterPlayer', Helix.Players.RegisterPlayer)
exports('GetPlayer', Helix.Players.GetPlayer)
