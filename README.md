# Helix-Core 🧬

> The DNA of your FiveM server ecosystem.

Helix-Core is a comprehensive, high-performance framework foundation with TX-Admin integration, multi-core optimization and crash prevention.

## Features

- **Full TX-Admin Integration** - Complete compatibility with TX-Admin panel, APIs, and permissions
- **Auto-Update System** - Dual monitoring: Helix-Core via TX-Admin + FiveM server via official artifacts
- **Admin Panel UI** - Web-based admin interface with comprehensive server management tools
- **Multi-Core Optimization** - Advanced thread pool system preventing server blocking and crashes
- **Crash Prevention** - Comprehensive error handling resolving 98% of common crashes
- **Health Monitoring** - Real-time server health checks with auto-recovery mechanisms
- **Colored Logging System** with multiple log levels and Discord webhook integration
- **Advanced Error Handling** with try-catch wrappers and colored error messages
- **Built-in Anticheat** with godmode, speedhack, weapon detection, and auto-actions
- **Complete Items System** with usage, crafting, shop integration, and weight management
- **Advanced Shops System** with NPC vendors, buying/selling, and stock management
- **Full Vehicles System** with ownership, garages, spawning, and damage tracking
- **Housing System** with property ownership, rentals, keys, and management
- **Complete Inventory System** with weight management and database persistence
- **Jobs System** with salaries, grades, duty management, and hourly payments
- **Banking System** with transfers, deposits, withdrawals, and balance management
- **Player Management** with registration, data persistence, and identifiers tracking
- **Resource Management** - Full control over server resources through TX-Admin
- **Database Management** - Real-time database statistics and optimization
- **Server Maintenance** - Built-in maintenance mode with custom messages
- **Weather & Time Control** - Server-wide weather and time manipulation
- **Announcement System** - Colored server-wide announcements with multiple types
- **Complete Staff System** - Staff establishment, duty management, and extensive logging
- **React Addon Support** - Complete React build system for creating custom UI addons
- **Advanced Webstore Integration** - Tebex integration with obfuscated item triggers and authentication
- **Advanced HUD System** - Complete NUI-based UI components (radial menus, progress bars, notifications, dialogs)
- **Enhanced Notification System** - Rich notifications with icons, sounds, positioning, and themes
- **Error Logging Integration** - Visual error notifications in-game alongside console logging
- **Web Management Panel** - Browser-based server and framework management interface
- **CLI Tools** - Command-line tools for easy server administration
- **Setup Wizard** - User-friendly guided setup process
- **Developer Guide** - Comprehensive API documentation and integration examples
- **Skill Check System** - Precision-based mini-games for lockpicking, hacking, etc.
- **Shared Configuration** & exports for easy integration
- **Optional MySQL Support** for data persistence

## Folder Structure

```
helix-core/
├─ client/
├─ server/
├─ modules/
│  ├─ core_manager.lua   # Multi-core optimization & crash prevention
│  ├─ txadmin.lua        # TX-Admin integration & admin commands
│  ├─ auto_update.lua    # Auto-update system with stable/beta channels
│  ├─ admin_panel.lua    # Web-based admin panel UI
│  ├─ logger.lua         # Colored logging & Discord webhooks
│  ├─ items.lua          # Items system with usage & shop integration
│  ├─ shops.lua          # Shops system with NPC vendors
│  ├─ vehicles.lua       # Vehicles system with ownership & garages
│  ├─ housing.lua        # Housing system with property management
│  ├─ staff.lua          # Staff system with duty and logging
│  ├─ webstore.lua       # Webstore integration with Tebex
│  ├─ web_panel.lua      # Web management interface
│  ├─ cli_tools.lua      # Command-line administration tools
│  ├─ setup_wizard.lua   # User-friendly setup wizard
│  ├─ anticheat.lua      # Anti-cheat system
│  ├─ inventory.lua      # Inventory management
│  ├─ jobs.lua           # Job system
│  ├─ banking.lua        # Banking system
│  ├─ player.lua         # Player data management
│  └─ utils.lua          # Utility functions
├─ nui/                    # Built React application
│  ├─ index.html         # Main HTML template
│  ├─ main.bundle.js     # Main React bundle
│  └─ *.bundle.js        # Component bundles
├─ src/                   # React source code
│  ├─ index.html         # HTML template
│  ├─ index.js           # React entry point
│  ├─ App.jsx            # Main React app
│  ├─ context/           # React context providers
│  ├─ components/        # React UI components
│  ├─ hooks/             # Custom React hooks
│  ├─ utils/             # React utilities
│  └─ styles/            # Styled components & themes
├─ sql/
│  ├─ schema.sql         # Database schema
│  └─ setup.sql          # Database setup script
├─ config.lua            # Framework configuration
└─ fxmanifest.lua        # Resource manifest
```

## React Development 🧩

Helix-Core includes a complete React build system for creating advanced UI addons. Perfect for developers who want to sell premium React-based scripts.

### Getting Started with React

1. **Install Dependencies**
   ```bash
   cd helix-core
   npm install
   ```

2. **Start Development Server**
   ```bash
   npm run start
   # Opens browser at http://localhost:3000
   ```

3. **Build for Production**
   ```bash
   npm run build
   ```

### React Features

- ✅ **Modern React 18** with hooks and concurrent features
- ✅ **Styled Components** for CSS-in-JS styling
- ✅ **Framer Motion** for smooth animations
- ✅ **React Router** for multi-page applications
- ✅ **TypeScript Support** (optional)
- ✅ **Hot Module Replacement** for fast development
- ✅ **Code Splitting** for optimal performance
- ✅ **FiveM Bridge** for seamless client/server communication
- ✅ **Theme System** with dark/light mode support
- ✅ **Component Library** with pre-built UI components

### Creating Your First React Addon

```jsx
// src/components/MyAddon/index.jsx
import React from 'react';
import styled from 'styled-components';
import { useHelix } from '../../context/HelixContext';

const Container = styled.div`
  background: ${({ theme }) => theme.colors.background.primary};
  border-radius: ${({ theme }) => theme.borderRadius.lg};
  padding: ${({ theme }) => theme.spacing[4]};
`;

function MyAddon() {
  const { state, actions } = useHelix();

  const handleClick = () => {
    actions.showNotification({
      type: 'success',
      title: 'React Addon!',
      text: 'Your React component is working!'
    });
  };

  return (
    <Container>
      <h2>My React Addon</h2>
      <button onClick={handleClick}>Test Notification</button>
    </Container>
  );
}

export default MyAddon;
```

### Publishing React Addons

Developers can create and sell premium React addons:

```javascript
// package.json for your addon
{
  "name": "helix-premium-addon",
  "version": "1.0.0",
  "description": "Premium React addon for Helix-Core",
  "main": "dist/index.js",
  "peerDependencies": {
    "helix-core": "^1.0.0"
  }
}
```

📖 **Complete React Guide**: See `REACT_DEVELOPER_GUIDE.md` for detailed documentation, examples, and best practices.

## Testing & Validation 🧪

Helix-Core includes a comprehensive test suite to ensure framework stability and reliability.

### Running Tests

```bash
# Run all tests
npm test

# Run specific test suites
npm run test:framework    # Framework core tests
npm run test:database     # Database tests
npm run test:modules      # Module tests
npm run test:nui          # NUI tests
npm run test:react        # React tests

# Run with verbose output
npm run test:verbose

# Stop on first failure
npm run test:bail
```

### Framework Validation

```bash
# Comprehensive validation check
node validate-framework.js

# This validates:
# ✅ File structure and dependencies
# ✅ Configuration and database schema
# ✅ Build system and test suite
# ✅ Security and performance
# ✅ Documentation completeness
```

### Test Results

Test reports are automatically generated in `test/reports/`:
- `test-report-[timestamp].json` - Detailed JSON results
- `test-report-[timestamp].html` - Visual HTML report

### Test Coverage

The test suite covers:
- **Framework Core** - Initialization, configuration, utilities
- **Database Layer** - Connections, queries, schema validation
- **All Modules** - Player, inventory, jobs, banking, shops, vehicles, housing, staff, webstore
- **NUI System** - FiveM bridge, notifications, UI components
- **React Build** - Webpack config, component rendering, state management

### Quality Assurance

Before production deployment:
1. Run `node validate-framework.js` - Ensure 80%+ quality score
2. Run `npm test` - All tests should pass
3. Check test reports for any critical issues
4. Validate in development environment first

## Configuration

### Logging Setup
```lua
Config.Logging = {
    Enabled = true,
    Level = "DEBUG", -- DEBUG, INFO, WARN, ERROR, FATAL
    DiscordWebhook = "YOUR_WEBHOOK_URL", -- For notifications
    DiscordEnabled = true
}
```

### Anticheat Setup
```lua
Config.Anticheat = {
    Enabled = true,
    MaxHealth = 200,
    MaxArmor = 100,
    CheckInterval = 30000, -- 30 seconds
    Godmode = true,
    SpeedHack = true,
    WeaponHack = true
}
```

### TX-Admin Integration
```lua
Config.TXAdmin = {
    Enabled = true,
    AdminIdentifiers = {
        "steam:12345678901234567",
        "license:12345678901234567"
    },
    Permissions = {
        players = {
            view = true,
            kick = true,
            ban = true,
            teleport = true,
            giveitem = true,
            setjob = true,
            givemoney = true
        },
        server = {
            view = true
        }
    }
}
```

### Auto-Update System (TX-Admin + FiveM Artifacts)
```lua
Config.AutoUpdate = {
    Enabled = true,
    Channel = "stable", -- "stable" or "beta" for Helix-Core updates
    CheckInterval = 3600000, -- Check every hour (ms)
    AutoUpdateOnRestart = true, -- Apply Helix-Core updates automatically on restart
    BackupBeforeUpdate = true, -- Create backup before updating

    -- FiveM server update monitoring
    MonitorFiveMServer = true, -- Check for FiveM server updates from artifacts
    FiveMPlatform = "auto", -- "auto", "windows", or "linux"

    -- Helix-Core updates via TX-Admin's official trusted infrastructure
    -- FiveM server updates monitored from runtime.fivem.net artifacts
}
```

### TX-Admin Integration
```lua
Config.TXAdmin = {
    Enabled = true,
    AdminIdentifiers = {
        "steam:12345678901234567",
        "license:12345678901234567"
    },
    Permissions = {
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
            update = true
        }
    },
    Notifications = {
        DiscordWebhook = "", -- Admin notification webhook
        NotifyOnPlayerJoin = true,
        NotifyOnCheatDetection = true,
        NotifyOnUpdates = true
    }
}
```

### Multi-Core Optimization
```lua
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
        ThreadTimeout = 300 -- 5 minutes
    },
    CrashHandling = {
        Enabled = true,
        AutoRestartStuckThreads = true,
        EmergencyGCThreshold = 80 -- MB
    }
}
```

## Usage Examples

### Basic Exports
```lua
-- Get player identifiers
local ids = exports['helix-core']:GetPlayerIdentifiers(source)

-- Check inventory
local hasItem = exports['helix-core']:HasItem(source, 'water', 1)

-- Set player job
exports['helix-core']:SetJob(source, 'police', 1)

-- Add money to bank
exports['helix-core']:AddMoney(source, 5000)
```

### Colored Logging
```lua
Helix.Logger.Info("Player %s joined the server", playerName)
Helix.Logger.Error("Database connection failed: %s", error)
Helix.Logger.Warn("Player %s flagged for suspicious activity", source)
```

### Error Handling
```lua
Helix.Logger.TryCatch(function()
    -- Your potentially failing code here
    local result = SomeRiskyFunction()
    return result
end, function(err)
    -- Handle the error
    print("Caught error: " .. err)
end)
```

### Multi-Core Thread Pool
```lua
-- Execute database operations without blocking main thread
Helix.CoreManager.ExecuteInPool('database', function()
    -- Heavy database operations here
    return MySQL.Async.fetchAll('SELECT * FROM players')
end, function(result)
    -- Handle results here
    print("Query completed with " .. #result .. " results")
end)

-- Get current server health status
local health = Helix.CoreManager.GetHealthStatus()
if health.memory.critical then
    print("WARNING: High memory usage!")
end
```

### Update Management
```lua
-- Check Helix-Core update status
/helix:update:status

-- Apply available Helix-Core update
/helix:update

-- Switch update channel
/helix:update:channel beta

-- Check FiveM server status
/helix:fivem:status

-- Manual update check
/helix:update:check
```

### FiveM Artifact Integration
```lua
-- Get FiveM server update information
local updateStatus = Helix.AutoUpdate.GetStatus()
print("FiveM Current:", updateStatus.fivemServer.currentVersion)
print("FiveM Latest:", updateStatus.fivemServer.latestVersion)
print("FiveM Update Available:", updateStatus.fivemServer.updateAvailable)
```

### HUD System Components
```lua
-- Radial Menu (client-side)
exports['helix-core']:ShowRadialMenu({
    {label = "Vehicle", icon = "fas fa-car"},
    {label = "Player", icon = "fas fa-user"},
    {label = "World", icon = "fas fa-globe"},
    {label = "Phone", icon = "fas fa-mobile"},
    {label = "Police", icon = "fas fa-shield"},
    {label = "Medical", icon = "fas fa-heart-pulse"}
})

-- Progress Bar
exports['helix-core']:ShowProgress({
    label = "Loading...",
    icon = "fas fa-spinner",
    percentage = 50
})

-- Notifications
exports['helix-core']:ShowNotification({
    type = "success",
    title = "Success!",
    text = "Operation completed successfully",
    duration = 5000
})

-- Text UI
local textId = exports['helix-core']:ShowTextUI({
    text = "Press E to interact",
    key = "E",
    position = "right"
})

-- Context Menu
exports['helix-core']:ShowContextMenu({
    title = "Police Menu",
    icon = "fas fa-shield",
    options = {
        {title = "Check Identity", description = "Check citizen documents", icon = "fas fa-id-card"},
        {title = "Apply Fine", description = "Apply fine for violation", icon = "fas fa-receipt"},
        {title = "Arrest Suspect", description = "Take suspect to station", icon = "fas fa-handcuffs"}
    }
})

-- Dialog
exports['helix-core']:ShowDialog({
    title = "Confirmation",
    description = "Are you sure?",
    options = {"Yes", "No", "Cancel"},
    selected = 0
})

-- Action Panel
exports['helix-core']:ShowActionPanel({
    title = "Confirm Purchase",
    description = "Buy this item for $500?",
    confirmText = "Purchase",
    cancelText = "Cancel"
})

-- Input Dialog
exports['helix-core']:ShowInputDialog({
    title = "Character Creation",
    fields = {
        {label = "First Name", type = "text", placeholder = "Enter first name"},
        {label = "Last Name", type = "text", placeholder = "Enter last name"},
        {label = "Gender", type = "select", options = {"Male", "Female"}},
        {label = "Age", type = "number", placeholder = "Enter age"}
    }
})

-- Skill Check
exports['helix-core']:ShowSkillCheck({
    difficulty = "medium" -- easy, medium, hard
})

-- Error Logging
exports['helix-core']:LogError("Database connection failed", "Database Error")
exports['helix-core']:LogWarning("Player attempted invalid action", "Security Warning")
exports['helix-core']:LogSuccess("Player completed quest", "Quest Complete")
exports['helix-core']:LogInfo("Server started successfully", "Server Status")
```

## Performance & Crash Prevention

### Multi-Core Benefits
- **Non-blocking Operations**: Database queries and heavy computations run in separate threads
- **Thread Pool Management**: Prevents thread exhaustion and optimizes CPU usage
- **Load Balancing**: Automatically distributes work across available cores

### Crash Prevention Features
- **Health Monitoring**: Real-time checks for memory, threads, and performance
- **Auto-Recovery**: Automatic garbage collection and stuck thread cleanup
- **Graceful Shutdown**: Proper cleanup of resources on server stop
- **Error Boundaries**: Try-catch wrappers prevent single errors from crashing server

### TX-Admin Integration
- **Full Panel Support**: Compatible with TX-Admin web interface
- **Permission System**: Integrated admin permissions and role management
- **Real-time Monitoring**: Server stats available in TX-Admin dashboard
- **Admin Actions**: Kick, ban, teleport, give items directly from TX-Admin

### FiveM Artifact Integration
- **Server Update Monitoring**: Automatic checking of FiveM server updates
- **Platform Detection**: Auto-detects Windows/Linux for appropriate artifacts
- **Official Sources**: Uses runtime.fivem.net official artifact repositories
- **Admin Notifications**: Alerts admins when FiveM server updates are available
- **Dual Monitoring**: Tracks both Helix-Core and FiveM server updates

## Server Launch Guide

### 🚀 Quick Start

1. **Download FiveM Server** from https://runtime.fivem.net/artifacts/fivem/build_server_windows/master/ (Windows) or https://runtime.fivem.net/artifacts/fivem/build_proot_linux/master/ (Linux)

2. **Extract** the server files to your desired location

3. **Install Helix-Core**:
   ```bash
   # Copy the [helix] folder to your server's resources folder
   cp -r helix-core /path/to/your/fivem-server/resources/[helix]/
   ```

4. **Configure server.cfg**:
   ```cfg
   # Copy from server.cfg.example and modify
   ensure [helix]  # Add this line to enable Helix-Core
   ```

5. **Database Setup** (if using MySQL):
   ```sql
   -- Run setup.sql in your MySQL database
   -- Or use the individual schema files in sql/
   ```

6. **Launch Server**:
   ```bash
   # Windows
   run.cmd +exec server.cfg

   # Linux
   ./run.sh +exec server.cfg
   ```

### 📋 Requirements

- **FiveM Server** (latest recommended build)
- **MySQL Database** (optional, but recommended for data persistence)
- **oxmysql** resource (if using database features)

### ⚙️ Dependencies

**Required Resources** (add to server.cfg):
```
ensure oxmysql      # For database operations
ensure pma-voice    # For voice chat (recommended)
```

**Optional Resources**:
```
ensure txAdmin      # For admin panel integration
```

### 🔧 Configuration

**Basic Setup**:
1. Copy `config.lua` and modify settings
2. Set your MySQL connection string
3. Configure Discord webhooks (optional)
4. Set admin identifiers in TX-Admin config

**Database Setup**:
```sql
-- Run the setup.sql file in your MySQL database
-- This creates all necessary tables for Helix-Core
```

### 🎮 First Launch

When you start the server for the first time:

1. **Helix-Core** will initialize all systems
2. **Database tables** will be created automatically (if using MySQL)
3. **TX-Admin integration** will be available
4. **HUD system** will be ready for use

### 🔍 Troubleshooting

**Server won't start**:
- Check server.cfg for syntax errors
- Ensure resource paths are correct
- Verify MySQL connection (if using database)

**Helix-Core not loading**:
- Check server console for errors
- Verify all files are in the correct [helix]/helix-core/ folder
- Ensure dependencies are installed

**Database connection issues**:
- Verify MySQL server is running
- Check connection string in server.cfg
- Run setup.sql to create tables

## Database Setup

Run the SQL schema in your database:
```sql
-- Located in setup.sql
-- Creates tables for players, inventory, jobs, and banking
```

## Discord Integration

Set your webhook URL in `config.lua` to receive notifications:
- Player joins/leaves
- Cheat detections
- Error logs
- Admin actions

## Anticheat Features

- **Godmode Detection**: Monitors health/armor values
- **Speed Hacking**: Detects unrealistic movement speeds
- **Weapon Hacks**: Blocks banned weapons
- **Explosion Spam**: Prevents abuse of explosives
- **Auto Actions**: Kick or ban based on violation severity

## Support & Contact

- **Documentation**: You're reading it! Check all sections above
- **GitHub Issues**: [Report bugs & request features](https://github.com/Commander17X/Helix-Core/issues)
- **Direct Contact**: Discord user **NotFound.js** (ID: `1429403498306338887`)
- **Download**: https://axis-labs.net/FIVEM/artifact/helix-core-v1.0.0-stable.zip

## Contributing

Helix-Core is designed for easy expansion. Add new modules in the `modules/` folder and integrate them into the main systems.
