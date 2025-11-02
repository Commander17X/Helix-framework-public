Helix.Banking = {}

local playerAccounts = {}

-- Initialize banking system
function Helix.Banking.Init()
    if not Config.Systems.Banking.Enabled then
        Helix.Logger.Info("Banking system disabled")
        return
    end

    Helix.Logger.Info("Initializing Helix Banking...")

    -- Create database table if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `player_accounts` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `player_id` int(11) NOT NULL,
                `balance` int(11) NOT NULL DEFAULT 0,
                `account_type` varchar(20) NOT NULL DEFAULT 'personal',
                PRIMARY KEY (`id`),
                KEY `player_id` (`player_id`),
                CONSTRAINT `fk_accounts_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Banking database table created/verified")
        end)
    end

    -- Create account on player join
    AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
        local src = source
        playerAccounts[src] = {
            balance = Config.Systems.Banking.StartingBalance,
            account_type = 'personal'
        }
    end)

    -- Save account on player leave
    AddEventHandler('playerDropped', function(reason)
        local src = source
        if playerAccounts[src] then
            Helix.Banking.SaveAccount(src)
            playerAccounts[src] = nil
        end
    end)

    Helix.Logger.Info("Helix Banking initialized")
end

-- Load player account from database
function Helix.Banking.LoadAccount(src)
    if not Config.UseMySQL then return end

    local playerData = Helix.Players.GetPlayer(src)
    if not playerData or not playerData.id then return end

    MySQL.Async.fetchAll('SELECT * FROM player_accounts WHERE player_id = ? AND account_type = "personal" LIMIT 1', {playerData.id}, function(results)
        if results and results[1] then
            playerAccounts[src] = {
                balance = results[1].balance,
                account_type = results[1].account_type
            }
            Helix.Logger.Debug("Loaded bank account for player %s: $%d", src, results[1].balance)
        else
            -- Create new account
            Helix.Banking.SaveAccount(src)
        end
    end)
end

-- Save player account to database
function Helix.Banking.SaveAccount(src)
    if not Config.UseMySQL or not playerAccounts[src] then return end

    local playerData = Helix.Players.GetPlayer(src)
    if not playerData or not playerData.id then return end

    MySQL.Async.execute('INSERT INTO player_accounts (player_id, balance, account_type) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE balance = VALUES(balance)',
        {playerData.id, playerAccounts[src].balance, playerAccounts[src].account_type})

    Helix.Logger.Debug("Saved bank account for player %s", src)
end

-- Add money to account
function Helix.Banking.AddMoney(src, amount)
    if not playerAccounts[src] or amount <= 0 then return false end

    playerAccounts[src].balance = playerAccounts[src].balance + amount
    Helix.Banking.SaveAccount(src)

    -- Notify client
    TriggerClientEvent('helix:bankUpdate', src, Helix.Banking.GetBalance(src))

    Helix.Logger.Debug("Added $%d to player %s account (new balance: $%d)", amount, src, playerAccounts[src].balance)
    return true
end

-- Remove money from account
function Helix.Banking.RemoveMoney(src, amount)
    if not playerAccounts[src] or amount <= 0 then return false end

    if playerAccounts[src].balance < amount then
        return false -- Insufficient funds
    end

    playerAccounts[src].balance = playerAccounts[src].balance - amount
    Helix.Banking.SaveAccount(src)

    -- Notify client
    TriggerClientEvent('helix:bankUpdate', src, Helix.Banking.GetBalance(src))

    Helix.Logger.Debug("Removed $%d from player %s account (new balance: $%d)", amount, src, playerAccounts[src].balance)
    return true
end

-- Transfer money between players
function Helix.Banking.TransferMoney(fromSrc, toSrc, amount)
    if not playerAccounts[fromSrc] or not playerAccounts[toSrc] or amount <= 0 then return false end

    if playerAccounts[fromSrc].balance < amount then
        return false -- Insufficient funds
    end

    playerAccounts[fromSrc].balance = playerAccounts[fromSrc].balance - amount
    playerAccounts[toSrc].balance = playerAccounts[toSrc].balance + amount

    Helix.Banking.SaveAccount(fromSrc)
    Helix.Banking.SaveAccount(toSrc)

    -- Notify clients
    TriggerClientEvent('helix:bankUpdate', fromSrc, Helix.Banking.GetBalance(fromSrc))
    TriggerClientEvent('helix:bankUpdate', toSrc, Helix.Banking.GetBalance(toSrc))

    Helix.Logger.Info("Transferred $%d from player %s to player %s", amount, fromSrc, toSrc)
    return true
end

-- Get account balance
function Helix.Banking.GetBalance(src)
    return playerAccounts[src] and playerAccounts[src].balance or 0
end

-- Check if player can afford amount
function Helix.Banking.CanAfford(src, amount)
    return Helix.Banking.GetBalance(src) >= amount
end

-- Deposit money (from cash to bank)
function Helix.Banking.Deposit(src, amount)
    -- This would integrate with inventory system to remove cash
    -- For now, just add to bank (simplified)
    return Helix.Banking.AddMoney(src, amount)
end

-- Withdraw money (from bank to cash)
function Helix.Banking.Withdraw(src, amount)
    if not Helix.Banking.RemoveMoney(src, amount) then return false end

    -- This would integrate with inventory system to add cash
    -- For now, just remove from bank (simplified)
    return true
end

-- Export functions
exports('AddMoney', Helix.Banking.AddMoney)
exports('RemoveMoney', Helix.Banking.RemoveMoney)
exports('TransferMoney', Helix.Banking.TransferMoney)
exports('GetBalance', Helix.Banking.GetBalance)
exports('CanAfford', Helix.Banking.CanAfford)
exports('Deposit', Helix.Banking.Deposit)
exports('Withdraw', Helix.Banking.Withdraw)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Banking.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize banking: %s", err)
end)
