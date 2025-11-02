print('^2[Helix-Config] Config.lua loading...^0')
Config = {}

-- Debug: Config file loaded
print('^2[Helix-Config] Config.lua loaded successfully^0')

-- Helix-Core general configuration
Config.Debug = true
Config.FrameworkName = "Helix-Core"
Config.Locale = "en"
Config.Version = "1.0.0"  -- Required to skip setup wizard
Config.SetupComplete = true  -- Mark setup as complete
Config.SkipSetupWizard = true  -- Force skip setup wizard for container deployment

-- Database options (if applicable)
Config.UseMySQL = false  -- Temporarily disabled to prevent startup crashes

-- Logging system configuration
Config.Logging = {
    Enabled = true,
    Level = "DEBUG", -- DEBUG, INFO, WARN, ERROR, FATAL
    DiscordWebhook = "", -- Set your Discord webhook URL here
    DiscordEnabled = false -- Set to true to enable Discord notifications
}

-- Anticheat configuration
Config.Anticheat = {
    Enabled = true,
    KickMessage = "You have been kicked by Helix Anticheat",
    BanMessage = "You have been banned by Helix Anticheat",

    -- Detection settings
    MaxHealth = 200, -- Maximum allowed health
    MaxArmor = 100, -- Maximum allowed armor
    CheckInterval = 30000, -- Check every 30 seconds (ms)

    -- Cheat detections
    Godmode = true,
    InfiniteAmmo = true,
    SpeedHack = true,
    TeleportHack = true,
    WeaponHack = true,
    ExplosionSpam = true,

    -- Banned weapons for weapon hack detection
    BannedWeapons = {
        "WEAPON_RAILGUN",
        "WEAPON_GRENADELAUNCHER",
        "WEAPON_RPG",
        "WEAPON_MINIGUN"
    }
}

-- Core systems configuration
Config.Systems = {
    Inventory = {
        Enabled = true,
        MaxSlots = 50,
        MaxWeight = 100.0
    },
    Jobs = {
        Enabled = true,
        DefaultJob = "unemployed"
    },
    Banking = {
        Enabled = true,
        StartingBalance = 5000
    }
}

-- TX-Admin integration configuration
Config.TXAdmin = {
    Enabled = true,
    AdminIdentifiers = {
        -- Add admin steam/license identifiers here
        -- "steam:12345678901234567",
        -- "license:12345678901234567"
    },
    Permissions = {
        -- Default permissions for TX-Admin actions
        players = {
            view = true,
            kick = true,
            ban = true,
            teleport = true,
            giveitem = true,
            setjob = true,
            givemoney = true,
            heal = true,
            armor = true,
            freeze = true,
            spectate = true,
            clearinventory = true
        },
        server = {
            view = true,
            console = true,
            resources = true,
            database = true,
            announce = true,
            weather = true,
            time = true,
            maintenance = true,
            update = true,
            restart = false, -- Usually handled by TX-Admin directly
            stop = false
        }
    },
    -- Admin notification settings
    Notifications = {
        DiscordWebhook = "", -- Separate webhook for admin notifications
        NotifyOnPlayerJoin = true,
        NotifyOnPlayerLeave = false,
        NotifyOnCheatDetection = true,
        NotifyOnServerErrors = true,
        NotifyOnUpdates = true
    }
}

-- Core Manager configuration
Config.CoreManager = {
    Enabled = true,
    ThreadPool = {
        DatabaseThreads = 4,
        AnticheatThreads = 2,
        MonitoringThreads = 1,
        NetworkingThreads = 3
    },
    HealthMonitoring = {
        Enabled = true,
        Interval = 10000, -- 10 seconds
        MemoryWarning = 50, -- MB
        MemoryCritical = 100, -- MB
        MemoryLimit = 150, -- MB
        ThreadTimeout = 300, -- 5 minutes
        PerformanceCheckInterval = 60000 -- 1 minute
    },
    CrashHandling = {
        Enabled = true,
        AutoRestartStuckThreads = true,
        GracefulShutdownTimeout = 30, -- seconds
        EmergencyGCThreshold = 80 -- MB
    }
}

-- Auto-update configuration (TX-Admin + FiveM Artifacts)
Config.AutoUpdate = {
    Enabled = true,
    Channel = "stable", -- "stable" or "beta"
    CheckInterval = 3600000, -- Check every hour (ms)
    AutoUpdateOnRestart = true, -- Apply updates automatically on restart
    BackupBeforeUpdate = true, -- Create backup before updating

    -- FiveM server update monitoring
    MonitorFiveMServer = true, -- Check for FiveM server updates from artifacts
    FiveMPlatform = "auto", -- "auto", "windows", or "linux"

    -- Note: Helix-Core updates via TX-Admin's official trusted infrastructure
    -- FiveM server updates monitored from runtime.fivem.net artifacts
}

-- Items configuration
Config.Items = {
    ['water'] = {
        label = 'Water',
        weight = 1.0,
        usable = true,
        description = 'A bottle of water'
    },
    ['bread'] = {
        label = 'Bread',
        weight = 0.5,
        usable = true,
        description = 'A loaf of bread'
    },
    ['phone'] = {
        label = 'Phone',
        weight = 0.2,
        usable = true,
        description = 'A mobile phone'
    },
    ['money'] = {
        label = 'Cash',
        weight = 0.0,
        usable = false,
        description = 'Physical money'
    }
}

-- Jobs configuration
Config.Jobs = {
    ['unemployed'] = {
        label = 'Unemployed',
        salary = 0,
        grade = 0
    },
    ['police'] = {
        label = 'Police Officer',
        salary = 2500,
        grade = 1
    },
    ['mechanic'] = {
        label = 'Mechanic',
        salary = 2000,
        grade = 1
    },
    ['taxi'] = {
        label = 'Taxi Driver',
        salary = 1800,
        grade = 1
    }
}
