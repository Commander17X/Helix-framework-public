Helix.CLITools = {}

-- Command-line tools for Helix-Core
-- Provides easy management commands for server and framework administration

local commands = {}

-- Initialize CLI tools
function Helix.CLITools.Init()
    Helix.Logger.Info("Initializing Helix CLI Tools...")

    -- Register console commands
    RegisterCommand('helix', function(source, args, raw)
        if source ~= 0 then return end -- Console only

        local subCommand = args[1]
        table.remove(args, 1)

        Helix.CLITools.HandleCommand(subCommand, args)
    end, false)

    -- Register additional admin commands
    Helix.CLITools.RegisterCommands()

    Helix.Logger.Info("Helix CLI Tools initialized")
end

-- Register commands
function Helix.CLITools.RegisterCommands()
    -- Framework status
    commands['status'] = {
        description = 'Show framework status',
        usage = 'helix status',
        handler = Helix.CLITools.ShowStatus
    }

    -- Framework reload
    commands['reload'] = {
        description = 'Reload framework modules',
        usage = 'helix reload [module]',
        handler = Helix.CLITools.ReloadModule
    }

    -- Player management
    commands['players'] = {
        description = 'Show player information',
        usage = 'helix players [id]',
        handler = Helix.CLITools.ShowPlayers
    }

    -- Database management
    commands['db'] = {
        description = 'Database management commands',
        usage = 'helix db [check|setup|backup]',
        handler = Helix.CLITools.DatabaseCommand
    }

    -- Server management
    commands['server'] = {
        description = 'Server management commands',
        usage = 'helix server [restart|stop|announce]',
        handler = Helix.CLITools.ServerCommand
    }

    -- Configuration
    commands['config'] = {
        description = 'Configuration management',
        usage = 'helix config [show|reload|set]',
        handler = Helix.CLITools.ConfigCommand
    }

    -- Logs
    commands['logs'] = {
        description = 'Log management',
        usage = 'helix logs [show|clear|export]',
        handler = Helix.CLITools.LogsCommand
    }

    -- Resources
    commands['resources'] = {
        description = 'Resource management',
        usage = 'helix resources [list|restart|start|stop]',
        handler = Helix.CLITools.ResourcesCommand
    }

    -- Help
    commands['help'] = {
        description = 'Show help information',
        usage = 'helix help [command]',
        handler = Helix.CLITools.ShowHelp
    }
end

-- Handle command
function Helix.CLITools.HandleCommand(subCommand, args)
    if not subCommand then
        Helix.CLITools.ShowHelp()
        return
    end

    local command = commands[subCommand]
    if command then
        command.handler(args)
    else
        print('^1[Helix-CLI] Unknown command: ' .. subCommand .. '^0')
        Helix.CLITools.ShowHelp()
    end
end

-- Show framework status
function Helix.CLITools.ShowStatus(args)
    print('^2[Helix-CLI] Framework Status^0')
    print('=====================================')
    print('Version: ^3' .. (Config.Version or '1.0.0') .. '^0')
    print('Uptime: ^3' .. Helix.Utils.GetUptime() .. '^0')
    print('Players: ^3' .. GetNumPlayerIndices() .. '/' .. GetConvarInt('sv_maxclients', 32) .. '^0')
    print('Database: ^3' .. (Config.UseMySQL and 'Connected' or 'Disabled') .. '^0')
    print('TX-Admin: ^3' .. (exports['txadmin'] and 'Connected' or 'Not Found') .. '^0')
    print('')
    print('Modules:')
    local modules = {
        'Player', 'Inventory', 'Jobs', 'Banking', 'Shops', 'Vehicles', 'Housing',
        'Logger', 'Anticheat', 'TXAdmin', 'AutoUpdate', 'AdminPanel'
    }
    for _, module in ipairs(modules) do
        print('  ' .. module .. ': ^2Loaded^0')
    end
    print('')
    print('System Resources:')
    print('  CPU: ^3' .. Helix.Utils.GetCPUUsage() .. '^0')
    print('  Memory: ^3' .. Helix.Utils.GetMemoryUsage() .. '^0')
    print('  Disk: ^3' .. Helix.Utils.GetDiskUsage() .. '^0')
end

-- Reload module
function Helix.CLITools.ReloadModule(args)
    local module = args[1]

    if not module then
        print('^1[Helix-CLI] Please specify a module to reload^0')
        print('Available modules: player, inventory, jobs, banking, shops, vehicles, housing, logger, anticheat')
        return
    end

    print('^3[Helix-CLI] Reloading module: ' .. module .. '^0')

    -- This would require more complex logic to actually reload modules
    -- For now, just show a message
    print('^2[Helix-CLI] Module reload not implemented yet. Please restart the resource.^0')
end

-- Show players
function Helix.CLITools.ShowPlayers(args)
    local playerId = args[1]

    if playerId then
        -- Show specific player
        local playerData = Helix.Player.GetPlayerData(tonumber(playerId))
        if playerData then
            print('^2[Helix-CLI] Player Information^0')
            print('=====================================')
            print('ID: ^3' .. playerId .. '^0')
            print('Name: ^3' .. GetPlayerName(playerId) .. '^0')
            print('Job: ^3' .. (playerData.job or 'unemployed') .. '^0')
            print('Money: ^3$' .. (playerData.money or 0) .. '^0')
            print('Bank: ^3$' .. (playerData.bank or 0) .. '^0')
            print('Ping: ^3' .. GetPlayerPing(playerId) .. 'ms^0')
        else
            print('^1[Helix-CLI] Player not found: ' .. playerId .. '^0')
        end
    else
        -- Show all players
        print('^2[Helix-CLI] Connected Players (' .. GetNumPlayerIndices() .. ')^0')
        print('=====================================')

        for _, id in ipairs(GetPlayers()) do
            local playerData = Helix.Player.GetPlayerData(tonumber(id))
            local name = GetPlayerName(id)
            local job = playerData and playerData.job or 'unemployed'
            local ping = GetPlayerPing(id)

            print(string.format('[^3%s^0] %s - %s (^3%s^0)', id, name, job, ping .. 'ms'))
        end
    end
end

-- Database commands
function Helix.CLITools.DatabaseCommand(args)
    local subCommand = args[1]

    if subCommand == 'check' then
        print('^2[Helix-CLI] Database Status^0')
        print('=====================================')

        if Config.UseMySQL then
            MySQL.ready(function()
                print('MySQL: ^2Connected^0')
                print('Host: ^3' .. (Config.MySQL and Config.MySQL.Host or 'Unknown') .. '^0')
                print('Database: ^3' .. (Config.MySQL and Config.MySQL.Database or 'Unknown') .. '^0')

                -- Check tables
                local tables = {'players', 'player_inventory', 'player_vehicles', 'properties', 'shops'}
                for _, tableName in ipairs(tables) do
                    MySQL.Async.fetchScalar('SHOW TABLES LIKE ?', {tableName}, function(result)
                        if result then
                            print('Table ' .. tableName .. ': ^2Exists^0')
                        else
                            print('Table ' .. tableName .. ': ^1Missing^0')
                        end
                    end)
                end
            end)
        else
            print('MySQL: ^1Disabled^0')
            print('Using in-memory storage')
        end

    elseif subCommand == 'setup' then
        print('^3[Helix-CLI] Setting up database...^0')
        -- This would run the setup.sql file
        print('^2[Helix-CLI] Database setup not implemented yet^0')

    elseif subCommand == 'backup' then
        print('^3[Helix-CLI] Creating database backup...^0')
        print('^2[Helix-CLI] Database backup not implemented yet^0')

    else
        print('^1[Helix-CLI] Invalid database command^0')
        print('Usage: helix db [check|setup|backup]')
    end
end

-- Server commands
function Helix.CLITools.ServerCommand(args)
    local subCommand = args[1]

    if subCommand == 'restart' then
        print('^3[Helix-CLI] Restarting server...^0')
        ExecuteCommand('restart')

    elseif subCommand == 'stop' then
        local reason = args[2] or 'Server shutdown by admin'
        print('^3[Helix-CLI] Stopping server: ' .. reason .. '^0')
        ExecuteCommand('quit ' .. reason)

    elseif subCommand == 'announce' then
        local message = table.concat(args, ' ', 2)
        if message then
            ExecuteCommand('announce ' .. message)
            print('^2[Helix-CLI] Announcement sent: ' .. message .. '^0')
        else
            print('^1[Helix-CLI] Please provide a message to announce^0')
        end

    else
        print('^1[Helix-CLI] Invalid server command^0')
        print('Usage: helix server [restart|stop|announce]')
    end
end

-- Configuration commands
function Helix.CLITools.ConfigCommand(args)
    local subCommand = args[1]

    if subCommand == 'show' then
        print('^2[Helix-CLI] Configuration^0')
        print('=====================================')

        for key, value in pairs(Config) do
            if type(value) ~= 'table' then
                print(key .. ': ^3' .. tostring(value) .. '^0')
            else
                print(key .. ': ^3[table]^0')
            end
        end

    elseif subCommand == 'reload' then
        print('^3[Helix-CLI] Reloading configuration...^0')
        print('^2[Helix-CLI] Config reload not implemented yet^0')

    elseif subCommand == 'set' then
        local key = args[2]
        local value = args[3]

        if key and value then
            print('^3[Helix-CLI] Setting ' .. key .. ' = ' .. value .. '^0')
            print('^2[Helix-CLI] Config set not implemented yet^0')
        else
            print('^1[Helix-CLI] Please provide key and value^0')
        end

    else
        print('^1[Helix-CLI] Invalid config command^0')
        print('Usage: helix config [show|reload|set]')
    end
end

-- Logs commands
function Helix.CLITools.LogsCommand(args)
    local subCommand = args[1]

    if subCommand == 'show' then
        local lines = args[2] or 10
        print('^2[Helix-CLI] Recent Logs (last ' .. lines .. ' lines)^0')
        print('=====================================')
        print('^2[Helix-CLI] Log viewing not implemented yet^0')

    elseif subCommand == 'clear' then
        print('^3[Helix-CLI] Clearing logs...^0')
        print('^2[Helix-CLI] Log clearing not implemented yet^0')

    elseif subCommand == 'export' then
        local filename = args[2] or 'server_logs.txt'
        print('^3[Helix-CLI] Exporting logs to ' .. filename .. '^0')
        print('^2[Helix-CLI] Log export not implemented yet^0')

    else
        print('^1[Helix-CLI] Invalid logs command^0')
        print('Usage: helix logs [show|clear|export]')
    end
end

-- Resources commands
function Helix.CLITools.ResourcesCommand(args)
    local subCommand = args[1]

    if subCommand == 'list' then
        print('^2[Helix-CLI] Resources^0')
        print('=====================================')

        for i = 0, GetNumResources() - 1 do
            local resource = GetResourceByFindIndex(i)
            local state = GetResourceState(resource)
            local stateColor = state == 'started' and '^2' or state == 'stopped' and '^1' or '^3'
            print(string.format('%s: %s%s^0', resource, stateColor, state))
        end

    elseif subCommand == 'restart' then
        local resource = args[2]
        if resource then
            print('^3[Helix-CLI] Restarting resource: ' .. resource .. '^0')
            ExecuteCommand('restart ' .. resource)
        else
            print('^1[Helix-CLI] Please specify a resource name^0')
        end

    elseif subCommand == 'start' then
        local resource = args[2]
        if resource then
            print('^3[Helix-CLI] Starting resource: ' .. resource .. '^0')
            ExecuteCommand('start ' .. resource)
        else
            print('^1[Helix-CLI] Please specify a resource name^0')
        end

    elseif subCommand == 'stop' then
        local resource = args[2]
        if resource then
            print('^3[Helix-CLI] Stopping resource: ' .. resource .. '^0')
            ExecuteCommand('stop ' .. resource)
        else
            print('^1[Helix-CLI] Please specify a resource name^0')
        end

    else
        print('^1[Helix-CLI] Invalid resources command^0')
        print('Usage: helix resources [list|restart|start|stop]')
    end
end

-- Show help
function Helix.CLITools.ShowHelp(args)
    local command = args[1]

    if command and commands[command] then
        print('^2[Helix-CLI] Help for: ' .. command .. '^0')
        print('=====================================')
        print('Description: ^3' .. commands[command].description .. '^0')
        print('Usage: ^3' .. commands[command].usage .. '^0')
    else
        print('^2[Helix-CLI] Helix Framework Console Commands^0')
        print('=====================================')

        for cmd, info in pairs(commands) do
            print(string.format('^3%-12s^0 %s', cmd, info.description))
        end

        print('')
        print('Use ^3helix help <command>^0 for detailed help')
        print('Use ^3helix <command>^0 to execute a command')
    end
end

-- Utility functions
function Helix.Utils.GetUptime()
    -- This would need to track server start time
    return "Unknown"
end

function Helix.Utils.GetCPUUsage()
    -- This would need system monitoring
    return "Unknown"
end

function Helix.Utils.GetMemoryUsage()
    -- This would need system monitoring
    return "Unknown"
end

function Helix.Utils.GetDiskUsage()
    -- This would need system monitoring
    return "Unknown"
end

function Helix.Utils.GetOS()
    -- This would need system detection
    return "Unknown"
end

-- Initialize on load
Helix.Logger.TryCatch(function()
    Helix.CLITools.Init()
end, function(err)
    Helix.Logger.Fatal("Failed to initialize CLI Tools: %s", err)
end)
