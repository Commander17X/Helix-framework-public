# Helix-Core Developer Guide 🚀

Welcome to the Helix-Core Developer Guide! This comprehensive guide will help you integrate, extend, and customize Helix-Core for your FiveM server.

## 📋 Table of Contents

- [Quick Start](#quick-start)
- [Core Concepts](#core-concepts)
- [API Reference](#api-reference)
- [Custom Systems](#custom-systems)
- [Integration Examples](#integration-examples)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

## 🚀 Quick Start

### 1. Basic Integration

```lua
-- Example: Basic player notification
TriggerClientEvent('helix:notification', source, {
    type = 'success',
    title = 'Welcome!',
    text = 'Welcome to our server!',
    duration = 5000
})

-- Example: Add money to player
exports['helix']:AddMoney(source, 1000)

-- Example: Give item to player
exports['helix']:AddItem(source, 'bread', 5)

-- Example: Set player job
exports['helix']:SetPlayerJob(source, 'police', 1)
```

### 2. Using the HUD System

```lua
-- Show radial menu
exports['helix']:ShowRadialMenu(source, {
    {
        label = 'Inventory',
        icon = 'fas fa-box',
        action = 'inventory:open'
    },
    {
        label = 'Emotes',
        icon = 'fas fa-user',
        action = 'emotes:open'
    }
})

-- Show progress bar
exports['helix']:ShowProgress(source, {
    label = 'Repairing vehicle...',
    duration = 5000,
    color = '#00ff00'
})

-- Show notification
exports['helix']:ShowNotification(source, {
    type = 'info',
    title = 'Server Info',
    text = 'Server restart in 5 minutes',
    duration = 10000
})
```

### 3. Database Integration

```lua
-- Using MySQL directly (recommended)
MySQL.Async.fetchAll('SELECT * FROM players WHERE steam_id = ?', {steamId}, function(result)
    if result[1] then
        print('Player found: ' .. result[1].name)
    end
end)

-- Using Helix-Core helpers
local playerData = exports['helix']:GetPlayerData(source)
print('Player money: ' .. playerData.money)
```

## 🏗️ Core Concepts

### Framework Architecture

Helix-Core follows a modular architecture:

```
Helix-Core/
├── Core Manager     # Multi-threading & crash prevention
├── Systems          # Core gameplay systems
│   ├── Player       # Player management
│   ├── Items        # Item system
│   ├── Shops        # Shop system
│   ├── Vehicles     # Vehicle system
│   ├── Housing      # Property system
│   ├── Jobs         # Job system
│   └── Banking      # Money system
├── Admin            # Admin tools & TX-Admin integration
├── NUI              # User interface
└── Utils            # Helper functions
```

### Data Flow

```
Client Request → Server Validation → Database → Response → Client Update
      ↓              ↓                ↓         ↓          ↓
   Commands     Permissions       MySQL   Notifications   HUD
```

### Event System

Helix-Core uses a comprehensive event system:

```lua
-- Server Events
AddEventHandler('helix:playerLoaded', function(source)
    print('Player loaded: ' .. source)
end)

-- Client Events
RegisterNetEvent('helix:playerLoaded')
AddEventHandler('helix:playerLoaded', function()
    -- Player loaded on client
end)

-- NUI Events
RegisterNUICallback('closeMenu', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)
```

## 📚 API Reference

### Player System

#### Server Functions

```lua
-- Get player data
local playerData = exports['helix']:GetPlayerData(source)
-- Returns: {id, steam_id, license, money, bank, job, grade, inventory}

-- Set player money
exports['helix']:SetPlayerMoney(source, amount)

-- Add money to player
exports['helix']:AddMoney(source, amount)

-- Remove money from player
exports['helix']:RemoveMoney(source, amount)

-- Set player job
exports['helix']:SetPlayerJob(source, jobName, grade)

-- Get player job
local job = exports['helix']:GetPlayerJob(source)
-- Returns: {name, label, grade, salary}

-- Check player permission
local hasPerm = exports['helix']:HasPermission(source, 'admin.kick')
```

#### Client Functions

```lua
-- Get local player data
local playerData = exports['helix']:GetPlayerData()

-- Show player ID above head
exports['helix']:ShowPlayerID()

-- Hide player ID
exports['helix']:HidePlayerID()
```

### Inventory System

#### Server Functions

```lua
-- Add item to player inventory
exports['helix']:AddItem(source, itemName, amount)

-- Remove item from inventory
exports['helix']:RemoveItem(source, itemName, amount)

-- Check if player has item
local hasItem = exports['helix']:HasItem(source, itemName, amount)

-- Get player inventory
local inventory = exports['helix']:GetPlayerInventory(source)

-- Use item
exports['helix']:UseItem(source, itemName)
```

#### Client Functions

```lua
-- Open inventory
exports['helix']:OpenInventory()

-- Close inventory
exports['helix']:CloseInventory()

-- Get inventory weight
local weight = exports['helix']:GetInventoryWeight()
```

### Banking System

#### Server Functions

```lua
-- Get player bank balance
local balance = exports['helix']:GetBankBalance(source)

-- Deposit money
exports['helix']:DepositMoney(source, amount)

-- Withdraw money
exports['helix']:WithdrawMoney(source, amount)

-- Transfer money
exports['helix']:TransferMoney(fromSource, toSource, amount)
```

### Jobs System

#### Server Functions

```lua
-- Set player job
exports['helix']:SetPlayerJob(source, jobName, grade)

-- Get player job
local job = exports['helix']:GetPlayerJob(source)

-- Check if player is on duty
local onDuty = exports['helix']:IsPlayerOnDuty(source)

-- Set duty status
exports['helix']:SetPlayerDuty(source, true/false)
```

### Shops System

#### Server Functions

```lua
-- Open shop for player
exports['helix']:OpenShop(source, shopName)

-- Buy item from shop
exports['helix']:BuyItem(source, shopName, itemName, amount)

-- Sell item to shop
exports['helix']:SellItem(source, shopName, itemName, amount)
```

### Vehicles System

#### Server Functions

```lua
-- Buy vehicle
exports['helix']:BuyVehicle(source, model, garage)

-- Spawn vehicle
exports['helix']:SpawnVehicle(source, plate, garage)

-- Store vehicle
exports['helix']:StoreVehicle(source, plate, garage)

-- Get player vehicles
local vehicles = exports['helix']:GetPlayerVehicles(source)
```

### Housing System

#### Server Functions

```lua
-- Buy property
exports['helix']:BuyProperty(source, propertyName)

-- Enter property
exports['helix']:EnterProperty(source, propertyName)

-- Lock/unlock property
exports['helix']:TogglePropertyLock(source, propertyName)

-- Give property key
exports['helix']:GivePropertyKey(source, targetSource, propertyName)
```

### HUD System

#### Server Functions

```lua
-- Show notification
exports['helix']:ShowNotification(source, {
    type = 'success', -- success, error, warning, info
    title = 'Title',
    text = 'Message',
    duration = 5000
})

-- Show progress bar
exports['helix']:ShowProgress(source, {
    label = 'Loading...',
    duration = 3000,
    color = '#00ff00'
})

-- Show radial menu
exports['helix']:ShowRadialMenu(source, {
    {
        label = 'Option 1',
        icon = 'fas fa-home',
        action = 'action1'
    },
    {
        label = 'Option 2',
        icon = 'fas fa-car',
        action = 'action2'
    }
})
```

## 🔧 Custom Systems

### Creating Custom Items

```lua
-- Register custom item
exports['helix']:RegisterItem({
    name = 'custom_item',
    label = 'Custom Item',
    description = 'A custom item',
    category = 'misc',
    weight = 1.0,
    price = 100,
    usable = true,
    max_amount = 10
})

-- Custom item usage
AddEventHandler('helix:item:use:custom_item', function(source)
    -- Custom logic here
    exports['helix']:ShowNotification(source, {
        type = 'success',
        title = 'Item Used',
        text = 'You used the custom item!'
    })
end)
```

### Creating Custom Shops

```lua
-- Register custom shop
exports['helix']:RegisterShop({
    name = 'custom_shop',
    label = 'Custom Shop',
    location = vector3(100.0, 200.0, 300.0),
    blip = {id = 52, color = 1},
    items = {
        {item = 'bread', price = 5, stock = -1},
        {item = 'custom_item', price = 100, stock = 5}
    }
})
```

### Creating Custom Jobs

```lua
-- Register custom job
exports['helix']:RegisterJob({
    name = 'custom_job',
    label = 'Custom Job',
    grades = {
        [0] = {label = 'Trainee', salary = 500},
        [1] = {label = 'Worker', salary = 750},
        [2] = {label = 'Manager', salary = 1000}
    }
})
```

## 💡 Integration Examples

### Basic Script Integration

```lua
-- client.lua
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsControlJustPressed(0, 38) then -- E key
            TriggerServerEvent('custom:interact')
        end
    end
end)

-- server.lua
RegisterServerEvent('custom:interact')
AddEventHandler('custom:interact', function()
    local source = source
    exports['helix']:ShowNotification(source, {
        type = 'info',
        title = 'Interaction',
        text = 'You interacted with something!'
    })
end)
```

### Advanced Resource Integration

```lua
-- Example: Integrating with a custom banking system
RegisterServerEvent('custom:withdraw')
AddEventHandler('custom:withdraw', function(amount)
    local source = source

    if exports['helix']:CanAfford(source, amount) then
        exports['helix']:RemoveMoney(source, amount)
        exports['helix']:AddItem(source, 'cash', amount)

        exports['helix']:ShowNotification(source, {
            type = 'success',
            title = 'Withdrawal',
            text = 'You withdrew $' .. amount
        })
    else
        exports['helix']:ShowNotification(source, {
            type = 'error',
            title = 'Insufficient Funds',
            text = 'You don\'t have enough money'
        })
    end
end)
```

### Custom Admin Commands

```lua
-- Register admin command
exports['helix']:RegisterAdminCommand('custom', 'admin', function(source, args)
    local target = args[1]
    local amount = tonumber(args[2])

    if target and amount then
        exports['helix']:AddMoney(target, amount)
        exports['helix']:ShowNotification(source, {
            type = 'success',
            title = 'Success',
            text = 'Gave $' .. amount .. ' to player'
        })
    end
end, 'Give money to player', 'custom <player> <amount>')
```

## 🎯 Best Practices

### Performance Optimization

```lua
-- Use threads efficiently
Citizen.CreateThread(function()
    while true do
        -- Heavy operations
        Citizen.Wait(1000) -- Don't run every frame
    end
end)

-- Cache expensive operations
local cachedData = {}
function GetCachedData(key)
    if not cachedData[key] then
        cachedData[key] = ExpensiveOperation(key)
    end
    return cachedData[key]
end
```

### Error Handling

```lua
-- Use try-catch for critical operations
exports['helix']:TryCatch(function()
    -- Your code here
    local result = SomeRiskyOperation()
    return result
end, function(error)
    print('Error occurred: ' .. error)
    exports['helix']:ShowNotification(source, {
        type = 'error',
        title = 'Error',
        text = 'Something went wrong'
    })
end)
```

### Database Optimization

```lua
-- Use prepared statements
MySQL.Async.fetchScalar('SELECT money FROM players WHERE id = ?', {playerId}, function(money)
    -- Handle result
end)

-- Batch operations when possible
local queries = {}
table.insert(queries, {'UPDATE players SET money = money + ? WHERE id = ?', {amount, playerId}})
MySQL.Async.transaction(queries, function(success)
    if success then
        print('Transaction completed')
    end
end)
```

### Security Best Practices

```lua
-- Validate user input
RegisterServerEvent('custom:setName')
AddEventHandler('custom:setName', function(name)
    if type(name) ~= 'string' or #name > 50 then
        exports['helix']:ShowNotification(source, {
            type = 'error',
            title = 'Invalid Name',
            text = 'Name must be a string under 50 characters'
        })
        return
    end

    -- Sanitize input
    name = name:gsub('[<>]', '') -- Remove HTML tags

    -- Continue with safe name
end)
```

## 🔧 Troubleshooting

### Common Issues

#### "Module not found" errors
- Check if all files are in the correct directories
- Ensure fxmanifest.lua includes all necessary files
- Restart the server after adding new files

#### Database connection issues
- Verify MySQL server is running
- Check connection string in config.lua
- Ensure oxmysql resource is installed and running

#### NUI not loading
- Check browser console (F8) for JavaScript errors
- Verify NUI files are included in fxmanifest.lua
- Ensure no conflicting NUI resources

#### Permission errors
- Check TX-Admin permissions
- Verify player has required permissions
- Use `exports['helix']:HasPermission()` for permission checks

### Debug Commands

```lua
-- Server console commands
helix:status          # Show framework status
helix:reload          # Reload framework (dangerous)
helix:debug           # Enable debug mode

-- In-game commands
/helix status         # Show player status
/helix debug          # Toggle debug mode
/helix coords         # Show current coordinates
```

### Logging

```lua
-- Different log levels
exports['helix']:LogInfo('This is an info message')
exports['helix']:LogWarning('This is a warning')
exports['helix']:LogError('This is an error')
exports['helix']:LogFatal('This is fatal')

-- Custom logging
exports['helix']:Log('CUSTOM', 'Custom message')
```

## 📞 Support & Community

### Getting Help

1. Check this developer guide first
2. Review the main README.md
3. Check server console for error messages
4. Use debug commands to gather information
5. Check GitHub issues for similar problems

### Contributing

We welcome contributions! Please:
1. Follow the coding standards
2. Add proper documentation
3. Test your changes thoroughly
4. Submit a pull request with a clear description

---

**Happy developing with Helix-Core! 🎉**

For more advanced features and examples, check the `/examples` directory in the framework.
