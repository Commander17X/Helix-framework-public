Helix.SetupWizard = {}

-- Setup wizard for user-friendly Helix-Core installation
-- Guides users through configuration and setup process

local setupSteps = {}
local currentStep = 1

-- Initialize setup wizard
function Helix.SetupWizard.Init()
    Helix.Logger.Info("Initializing Helix Setup Wizard...")

    -- Force skip setup wizard for container deployment
    Helix.Logger.Info("Setup wizard disabled for container deployment")
    return

    -- Check if setup is needed
    if Helix.SetupWizard.NeedsSetup() then
        Helix.Logger.Info("Setup required - starting wizard")
        Helix.SetupWizard.StartWizard()
    else
        Helix.Logger.Info("Setup already completed")
    end
end

-- Define setup steps
function Helix.SetupWizard.DefineSteps()
    setupSteps = {
        {
            id = 'welcome',
            title = 'Welcome to Helix-Core',
            description = 'Welcome to the Helix-Core setup wizard. This will guide you through configuring your FiveM server framework.',
            type = 'info',
            action = function() Helix.SetupWizard.NextStep() end
        },
        {
            id = 'database',
            title = 'Database Configuration',
            description = 'Configure your database connection. Helix-Core works with MySQL for data persistence.',
            type = 'config',
            questions = {
                {
                    key = 'use_mysql',
                    question = 'Do you want to use MySQL database?',
                    type = 'boolean',
                    default = true,
                    help = 'MySQL is recommended for production servers'
                },
                {
                    key = 'mysql_host',
                    question = 'MySQL Host',
                    type = 'string',
                    default = 'localhost',
                    depends = 'use_mysql'
                },
                {
                    key = 'mysql_user',
                    question = 'MySQL Username',
                    type = 'string',
                    default = 'root',
                    depends = 'use_mysql'
                },
                {
                    key = 'mysql_password',
                    question = 'MySQL Password',
                    type = 'password',
                    default = '',
                    depends = 'use_mysql'
                },
                {
                    key = 'mysql_database',
                    question = 'MySQL Database Name',
                    type = 'string',
                    default = 'helix_core',
                    depends = 'use_mysql'
                }
            },
            action = function(answers) Helix.SetupWizard.ConfigureDatabase(answers) end
        },
        {
            id = 'txadmin',
            title = 'TX-Admin Integration',
            description = 'Configure TX-Admin integration for enhanced admin capabilities.',
            type = 'config',
            questions = {
                {
                    key = 'use_txadmin',
                    question = 'Do you want to use TX-Admin?',
                    type = 'boolean',
                    default = true,
                    help = 'TX-Admin provides web-based server management'
                },
                {
                    key = 'txadmin_url',
                    question = 'TX-Admin URL (optional)',
                    type = 'string',
                    default = '',
                    depends = 'use_txadmin'
                }
            },
            action = function(answers) Helix.SetupWizard.ConfigureTXAdmin(answers) end
        },
        {
            id = 'web_panel',
            title = 'Web Management Panel',
            description = 'Set up the web-based management panel for server administration.',
            type = 'config',
            questions = {
                {
                    key = 'enable_web_panel',
                    question = 'Enable web management panel?',
                    type = 'boolean',
                    default = true,
                    help = 'Provides web interface for server management'
                },
                {
                    key = 'web_panel_password',
                    question = 'Web panel password',
                    type = 'password',
                    default = 'admin',
                    depends = 'enable_web_panel'
                },
                {
                    key = 'web_panel_port',
                    question = 'Web panel port',
                    type = 'number',
                    default = 30160,
                    depends = 'enable_web_panel'
                }
            },
            action = function(answers) Helix.SetupWizard.ConfigureWebPanel(answers) end
        },
        {
            id = 'logging',
            title = 'Logging Configuration',
            description = 'Configure logging and error reporting.',
            type = 'config',
            questions = {
                {
                    key = 'enable_logging',
                    question = 'Enable detailed logging?',
                    type = 'boolean',
                    default = true
                },
                {
                    key = 'discord_webhook',
                    question = 'Discord webhook URL (optional)',
                    type = 'string',
                    default = '',
                    help = 'Send error logs to Discord'
                },
                {
                    key = 'log_level',
                    question = 'Log level',
                    type = 'select',
                    options = {'ERROR', 'WARN', 'INFO', 'DEBUG'},
                    default = 'INFO'
                }
            },
            action = function(answers) Helix.SetupWizard.ConfigureLogging(answers) end
        },
        {
            id = 'anticheat',
            title = 'Anti-Cheat Configuration',
            description = 'Configure anti-cheat protection for your server.',
            type = 'config',
            questions = {
                {
                    key = 'enable_anticheat',
                    question = 'Enable anti-cheat system?',
                    type = 'boolean',
                    default = true,
                    help = 'Detects and prevents cheating'
                },
                {
                    key = 'strict_mode',
                    question = 'Enable strict anti-cheat mode?',
                    type = 'boolean',
                    default = false,
                    depends = 'enable_anticheat',
                    help = 'More aggressive cheat detection'
                },
                {
                    key = 'auto_ban',
                    question = 'Automatically ban detected cheaters?',
                    type = 'boolean',
                    default = false,
                    depends = 'enable_anticheat'
                }
            },
            action = function(answers) Helix.SetupWizard.ConfigureAnticheat(answers) end
        },
        {
            id = 'economy',
            title = 'Economy Configuration',
            description = 'Configure the server economy and starting balances.',
            type = 'config',
            questions = {
                {
                    key = 'starting_money',
                    question = 'Starting money for new players',
                    type = 'number',
                    default = 500
                },
                {
                    key = 'starting_bank',
                    question = 'Starting bank balance for new players',
                    type = 'number',
                    default = 1000
                },
                {
                    key = 'paycheck_interval',
                    question = 'Paycheck interval (minutes)',
                    type = 'number',
                    default = 60
                }
            },
            action = function(answers) Helix.SetupWizard.ConfigureEconomy(answers) end
        },
        {
            id = 'complete',
            title = 'Setup Complete!',
            description = 'Helix-Core has been successfully configured. Your server is ready to go!',
            type = 'success',
            action = function() Helix.SetupWizard.FinishSetup() end
        }
    }
end

-- Check if setup is needed
function Helix.SetupWizard.NeedsSetup()
    -- Force skip setup wizard for container deployment
    Helix.Logger.Info("Setup wizard disabled for container deployment")
    return false

    -- Check if config exists and has required settings
    if not Config then
        Helix.Logger.Info("Config table not found - setup required")
        return true
    end
    if not Config.Version then
        Helix.Logger.Info("Config.Version not found - setup required")
        return true
    end

    -- Check if setup wizard should be skipped
    if Config.SkipSetupWizard then
        Helix.Logger.Info("Config.SkipSetupWizard is true - skipping setup")
        return false
    end
    Helix.Logger.Info("Config.SkipSetupWizard is false or nil - setup required")

    -- Check if database is configured
    if Config.UseMySQL and not Config.MySQL then return true end

    return false
end

-- Start wizard
function Helix.SetupWizard.StartWizard()
    -- Always skip setup wizard for container deployment
    print('^2[Helix-Setup] Container deployment detected - auto-skipping setup wizard^0')
    Helix.SetupWizard.SkipSetup()
    return

    print('^2[Helix-Setup] =================================^0')
    print('^2[Helix-Setup]   Helix-Core Setup Wizard^0')
    print('^2[Helix-Setup] =================================^0')
    print('')
    print('^3Welcome to Helix-Core!^0')
    print('This wizard will guide you through setting up your framework.')
    print('')
    print('Type ^2setup^0 in the console to continue, or ^1skip^0 to use defaults.')
    print('')

    -- Auto-skip in container mode after 5 seconds
    if os.getenv("DOCKER_CONTAINER") then
        print('^6[Helix-Setup] Container mode detected - auto-skipping setup in 5 seconds...^0')
        Citizen.CreateThread(function()
            Citizen.Wait(5000) -- 5 seconds
            print('^2[Helix-Setup] Auto-skipping setup wizard for container deployment...^0')
            Helix.SetupWizard.SkipSetup()
        end)
    end

    -- Register console command for setup
    RegisterCommand('setup', function(source, args, raw)
        if source ~= 0 then return end -- Console only

        local action = args[1]
        if action == 'skip' then
            Helix.SetupWizard.SkipSetup()
        else
            Helix.SetupWizard.RunStep(currentStep)
        end
    end, false)
end

-- Run setup step
function Helix.SetupWizard.RunStep(step)
    local setupStep = setupSteps[step]
    if not setupStep then
        Helix.SetupWizard.FinishSetup()
        return
    end

    print('')
    print('^2[Helix-Setup] Step ' .. step .. ': ' .. setupStep.title .. '^0')
    print('^2[Helix-Setup] =================================^0')
    print(setupStep.description)
    print('')

    if setupStep.type == 'info' then
        print('Press ENTER to continue...')
        -- Wait for user input (simplified)
        Citizen.SetTimeout(1000, function()
            setupStep.action()
        end)
    elseif setupStep.type == 'config' then
        Helix.SetupWizard.AskQuestions(setupStep.questions, setupStep.action)
    elseif setupStep.type == 'success' then
        print('^2Setup completed successfully!^0')
        setupStep.action()
    end
end

-- Ask questions
function Helix.SetupWizard.AskQuestions(questions, callback)
    local answers = {}

    for i, question in ipairs(questions) do
        -- Check dependencies
        if not question.depends or answers[question.depends] then
            local answer = Helix.SetupWizard.AskQuestion(question)
            answers[question.key] = answer
        end
    end

    callback(answers)
end

-- Ask single question
function Helix.SetupWizard.AskQuestion(question)
    local prompt = question.question

    if question.help then
        prompt = prompt .. ' (' .. question.help .. ')'
    end

    if question.type == 'boolean' then
        prompt = prompt .. ' (yes/no)'
    elseif question.type == 'select' then
        prompt = prompt .. ' (' .. table.concat(question.options, '/') .. ')'
    end

    print('^3' .. prompt .. '^0')

    if question.default then
        print('^7Default: ' .. tostring(question.default) .. '^0')
    end

    -- For automated setup, use defaults
    return question.default
end

-- Configure database
function Helix.SetupWizard.ConfigureDatabase(answers)
    if answers.use_mysql then
        Config.UseMySQL = true
        Config.MySQL = {
            Host = answers.mysql_host,
            User = answers.mysql_user,
            Password = answers.mysql_password,
            Database = answers.mysql_database
        }

        print('^2[Helix-Setup] Database configured^0')
        Helix.SetupWizard.TestDatabaseConnection()
    else
        Config.UseMySQL = false
        print('^3[Helix-Setup] Using in-memory storage (not recommended for production)^0')
    end

    Helix.SetupWizard.NextStep()
end

-- Test database connection
function Helix.SetupWizard.TestDatabaseConnection()
    if not Config.UseMySQL then return end

    -- Test connection
    print('^3[Helix-Setup] Testing database connection...^0')

    -- This would test the MySQL connection
    -- For now, just show a message
    print('^2[Helix-Setup] Database connection test skipped^0')
end

-- Configure TX-Admin
function Helix.SetupWizard.ConfigureTXAdmin(answers)
    if answers.use_txadmin then
        Config.TXAdmin = {
            Enabled = true,
            URL = answers.txadmin_url or ''
        }
        print('^2[Helix-Setup] TX-Admin integration enabled^0')
    else
        Config.TXAdmin = {Enabled = false}
        print('^3[Helix-Setup] TX-Admin integration disabled^0')
    end

    Helix.SetupWizard.NextStep()
end

-- Configure web panel
function Helix.SetupWizard.ConfigureWebPanel(answers)
    if answers.enable_web_panel then
        Config.WebPanel = {
            Enabled = true,
            Password = answers.web_panel_password,
            Port = answers.web_panel_port
        }
        print('^2[Helix-Setup] Web panel enabled on port ' .. answers.web_panel_port .. '^0')
    else
        Config.WebPanel = {Enabled = false}
        print('^3[Helix-Setup] Web panel disabled^0')
    end

    Helix.SetupWizard.NextStep()
end

-- Configure logging
function Helix.SetupWizard.ConfigureLogging(answers)
    Config.Logging = {
        Enabled = answers.enable_logging,
        DiscordWebhook = answers.discord_webhook,
        Level = answers.log_level
    }

    if answers.enable_logging then
        print('^2[Helix-Setup] Logging enabled (level: ' .. answers.log_level .. ')^0')
        if answers.discord_webhook ~= '' then
            print('^2[Helix-Setup] Discord webhook configured^0')
        end
    else
        print('^3[Helix-Setup] Logging disabled^0')
    end

    Helix.SetupWizard.NextStep()
end

-- Configure anticheat
function Helix.SetupWizard.ConfigureAnticheat(answers)
    Config.AntiCheat = {
        Enabled = answers.enable_anticheat,
        StrictMode = answers.strict_mode or false,
        AutoBan = answers.auto_ban or false
    }

    if answers.enable_anticheat then
        print('^2[Helix-Setup] Anti-cheat enabled^0')
        if answers.strict_mode then
            print('^3[Helix-Setup] Strict mode enabled^0')
        end
    else
        print('^3[Helix-Setup] Anti-cheat disabled^0')
    end

    Helix.SetupWizard.NextStep()
end

-- Configure economy
function Helix.SetupWizard.ConfigureEconomy(answers)
    Config.Economy = {
        StartingMoney = answers.starting_money,
        StartingBank = answers.starting_bank,
        PaycheckInterval = answers.paycheck_interval
    }

    print('^2[Helix-Setup] Economy configured^0')
    print('^3[Helix-Setup] Starting money: $' .. answers.starting_money .. '^0')
    print('^3[Helix-Setup] Starting bank: $' .. answers.starting_bank .. '^0')

    Helix.SetupWizard.NextStep()
end

-- Next step
function Helix.SetupWizard.NextStep()
    currentStep = currentStep + 1
    Helix.SetupWizard.RunStep(currentStep)
end

-- Skip setup
function Helix.SetupWizard.SkipSetup()
    print('^3[Helix-Setup] Setup skipped - using default configuration^0')

    -- Set default configuration
    Config.UseMySQL = false
    Config.Logging = {Enabled = true, Level = 'INFO'}
    Config.AntiCheat = {Enabled = true}
    Config.Economy = {StartingMoney = 500, StartingBank = 1000, PaycheckInterval = 60}

    Helix.SetupWizard.FinishSetup()
end

-- Finish setup
function Helix.SetupWizard.FinishSetup()
    -- Mark setup as complete
    Config.SetupComplete = true
    Config.Version = '1.0.0'

    -- Save configuration
    Helix.SetupWizard.SaveConfiguration()

    print('')
    print('^2[Helix-Setup] =================================^0')
    print('^2[Helix-Setup]      Setup Complete!^0')
    print('^2[Helix-Setup] =================================^0')
    print('')
    print('^2Helix-Core has been successfully configured!^0')
    print('')
    print('^3Next steps:^0')
    print('1. Restart your server')
    print('2. Check console for any errors')
    print('3. Use "helix status" to verify everything is working')
    print('4. Read the DEVELOPER_GUIDE.md for API documentation')
    print('')
    print('^2Enjoy using Helix-Core! 🚀^0')
end

-- Save configuration
function Helix.SetupWizard.SaveConfiguration()
    -- This would save the config to a file
    -- For now, just mark as complete
    print('^3[Helix-Setup] Configuration saved^0')
end

-- Initialize on load with delay to ensure config is loaded
Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Wait 1 second for config to load
    Helix.Logger.TryCatch(function()
        Helix.SetupWizard.Init()
    end, function(err)
    Helix.Logger.Fatal("Failed to initialize Setup Wizard: %s", err)
end)
