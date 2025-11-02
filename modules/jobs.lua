Helix.Jobs = {}

local playerJobs = {}

-- Initialize jobs system
function Helix.Jobs.Init()
    if not Config.Systems.Jobs.Enabled then
        Helix.Logger.Info("Jobs system disabled")
        return
    end

    Helix.Logger.Info("Initializing Helix Jobs...")

    -- Create database table if using MySQL
    if Config.UseMySQL then
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `player_jobs` (
                `id` int(11) NOT NULL AUTO_INCREMENT,
                `player_id` int(11) NOT NULL,
                `job` varchar(50) NOT NULL DEFAULT 'unemployed',
                `grade` int(11) NOT NULL DEFAULT 0,
                `duty` tinyint(1) NOT NULL DEFAULT 0,
                PRIMARY KEY (`id`),
                KEY `player_id` (`player_id`),
                CONSTRAINT `fk_jobs_player` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]], {}, function()
            Helix.Logger.Info("Jobs database table created/verified")
        end)
    end

    -- Set default job on player join
    AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
        local src = source
        playerJobs[src] = {
            job = Config.Systems.Jobs.DefaultJob,
            grade = 0,
            duty = false,
            salary = 0
        }
    end)

    -- Save job on player leave
    AddEventHandler('playerDropped', function(reason)
        local src = source
        if playerJobs[src] then
            Helix.Jobs.SaveJob(src)
            playerJobs[src] = nil
        end
    end)

    -- Salary thread with multi-core optimization
    Citizen.CreateThread(function()
        while Config.Systems.Jobs.Enabled do
            -- Process salary payments in thread pool to prevent blocking
            Helix.CoreManager.ExecuteInPool('database', function()
                local payments = 0
                for _, player in ipairs(GetPlayers()) do
                    local src = tonumber(player)
                    if src and playerJobs[src] and playerJobs[src].duty and playerJobs[src].salary > 0 then
                        local success = Helix.Logger.TryCatch(function()
                            if Helix.Banking.AddMoney(src, playerJobs[src].salary) then
                                Helix.Logger.Info("Paid salary $%d to player %s", playerJobs[src].salary, src)
                                return true
                            end
                            return false
                        end, function(err)
                            Helix.Logger.Error("Failed to pay salary to player %s: %s", src, err)
                            return false
                        end)

                        if success then
                            payments = payments + 1
                        end
                    end
                end
                return {paid = payments}
            end, function(result)
                if result and result.paid > 0 then
                    Helix.Logger.Info("Salary payment cycle completed: paid %d players", result.paid)
                end
            end)
            Citizen.Wait(3600000) -- Every hour
        end
    end)

    Helix.Logger.Info("Helix Jobs initialized")
end

-- Load player job from database
function Helix.Jobs.LoadJob(src)
    if not Config.UseMySQL then return end

    local playerData = Helix.Players.GetPlayer(src)
    if not playerData or not playerData.id then return end

    MySQL.Async.fetchAll('SELECT * FROM player_jobs WHERE player_id = ? LIMIT 1', {playerData.id}, function(results)
        if results and results[1] then
            local jobData = results[1]
            playerJobs[src] = {
                job = jobData.job,
                grade = jobData.grade,
                duty = jobData.duty == 1,
                salary = Config.Jobs[jobData.job] and Config.Jobs[jobData.job].salary or 0
            }
            Helix.Logger.Debug("Loaded job for player %s: %s", src, jobData.job)
        else
            -- Create default job entry
            Helix.Jobs.SetJob(src, Config.Systems.Jobs.DefaultJob, 0)
        end
    end)
end

-- Save player job to database
function Helix.Jobs.SaveJob(src)
    if not Config.UseMySQL or not playerJobs[src] then return end

    local playerData = Helix.Players.GetPlayer(src)
    if not playerData or not playerData.id then return end

    MySQL.Async.execute('INSERT INTO player_jobs (player_id, job, grade, duty) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE job = VALUES(job), grade = VALUES(grade), duty = VALUES(duty)',
        {playerData.id, playerJobs[src].job, playerJobs[src].grade, playerJobs[src].duty and 1 or 0})

    Helix.Logger.Debug("Saved job for player %s", src)
end

-- Set player job
function Helix.Jobs.SetJob(src, job, grade)
    if not Config.Jobs[job] then
        Helix.Logger.Warn("Attempted to set unknown job: %s", job)
        return false
    end

    grade = grade or 0
    playerJobs[src] = {
        job = job,
        grade = grade,
        duty = false,
        salary = Config.Jobs[job].salary
    }

    -- Save to database
    Helix.Jobs.SaveJob(src)

    -- Notify client
    TriggerClientEvent('helix:jobUpdate', src, Helix.Jobs.GetJob(src))

    Helix.Logger.Info("Set job %s (grade %d) for player %s", job, grade, src)
    return true
end

-- Get player job
function Helix.Jobs.GetJob(src)
    return playerJobs[src] or {
        job = Config.Systems.Jobs.DefaultJob,
        grade = 0,
        duty = false,
        salary = 0
    }
end

-- Set duty status
function Helix.Jobs.SetDuty(src, duty)
    if not playerJobs[src] then return false end

    playerJobs[src].duty = duty
    Helix.Jobs.SaveJob(src)

    -- Notify client
    TriggerClientEvent('helix:jobUpdate', src, Helix.Jobs.GetJob(src))

    Helix.Logger.Info("Player %s %s duty", src, duty and "went on" or "went off")
    return true
end

-- Check if player has job
function Helix.Jobs.HasJob(src, job, grade)
    if not playerJobs[src] then return false end

    if playerJobs[src].job ~= job then return false end

    if grade and playerJobs[src].grade < grade then return false end

    return true
end

-- Get online players with job
function Helix.Jobs.GetPlayersWithJob(job)
    local players = {}
    for _, player in ipairs(GetPlayers()) do
        local src = tonumber(player)
        if src and Helix.Jobs.HasJob(src, job) then
            table.insert(players, src)
        end
    end
    return players
end

-- Export functions
exports('SetJob', Helix.Jobs.SetJob)
exports('GetJob', Helix.Jobs.GetJob)
exports('SetDuty', Helix.Jobs.SetDuty)
exports('HasJob', Helix.Jobs.HasJob)
exports('GetPlayersWithJob', Helix.Jobs.GetPlayersWithJob)

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.Jobs.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize jobs: %s", err)
end)
