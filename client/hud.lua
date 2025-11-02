-- Helix-Core HUD Client Script
-- Provides exports for using the NUI HUD system

local HUD = {}

-- Send NUI message
local function SendNUIMessage(data)
    SendNUIMessage(data)
end

-- Register NUI callback
local function RegisterNUICallback(type, callback)
    RegisterNUICallback(type, callback)
end

-- Initialize HUD system
function HUD.Init()
    -- Set up NUI callbacks
    RegisterNUICallback('radialSelect', function(data, cb)
        -- Trigger event for radial menu selection
        TriggerEvent('helix:hud:radialSelect', data.index, data.data)
        cb('ok')
    end)

    RegisterNUICallback('contextSelect', function(data, cb)
        -- Trigger event for context menu selection
        TriggerEvent('helix:hud:contextSelect', data.index, data.option)
        cb('ok')
    end)

    RegisterNUICallback('dialogSelect', function(data, cb)
        -- Trigger event for dialog selection
        TriggerEvent('helix:hud:dialogSelect', data.index, data.option)
        cb('ok')
    end)

    RegisterNUICallback('actionSelect', function(data, cb)
        -- Trigger event for action panel selection
        TriggerEvent('helix:hud:actionSelect', data.confirmed)
        cb('ok')
    end)

    RegisterNUICallback('inputSubmit', function(data, cb)
        -- Trigger event for input dialog submission
        TriggerEvent('helix:hud:inputSubmit', data.data)
        cb('ok')
    end)

    RegisterNUICallback('inputCancel', function(data, cb)
        -- Trigger event for input dialog cancellation
        TriggerEvent('helix:hud:inputCancel')
        cb('ok')
    end)

    RegisterNUICallback('skillCheckResult', function(data, cb)
        -- Trigger event for skill check result
        TriggerEvent('helix:hud:skillCheckResult', data.success)
        cb('ok')
    end)

    print('[Helix-HUD] Client initialized')
end

-- Radial Menu Functions
function HUD.ShowRadialMenu(items)
    SendNUIMessage({
        type = 'showRadialMenu',
        items = items
    })
    SetNuiFocus(true, false)
end

function HUD.HideRadialMenu()
    SendNUIMessage({
        type = 'hideRadialMenu'
    })
    SetNuiFocus(false, false)
end

-- Progress UI Functions
function HUD.ShowProgress(data)
    SendNUIMessage({
        type = 'showProgress',
        label = data.label or 'Loading...',
        icon = data.icon or 'fas fa-spinner',
        percentage = data.percentage or 0
    })
end

function HUD.UpdateProgress(data)
    SendNUIMessage({
        type = 'updateProgress',
        label = data.label,
        percentage = data.percentage
    })
end

function HUD.HideProgress()
    SendNUIMessage({
        type = 'hideProgress'
    })
end

-- Notification Functions
function HUD.ShowNotification(data)
    local notificationTypes = {
        ['success'] = 'success',
        ['error'] = 'error',
        ['warning'] = 'warning',
        ['info'] = 'info',
        ['primary'] = 'primary',
        ['secondary'] = 'secondary',
        ['light'] = 'light',
        ['dark'] = 'dark'
    }

    -- Enhanced notification data
    local notificationData = {
        type = 'showNotification',
        title = data.title or 'Notification',
        text = data.text or '',
        notificationType = notificationTypes[data.type] or 'info',
        duration = data.duration or 5000,
        position = data.position or 'top-right', -- top-left, top-right, bottom-left, bottom-right, center, top-center, bottom-center
        icon = data.icon, -- FontAwesome icon class
        sound = data.sound or false, -- Play notification sound
        progress = data.progress or false, -- Show progress bar
        theme = data.theme or 'default', -- default, dark, light, colorful, minimal
        size = data.size or 'normal', -- small, normal, large
        closable = data.closable ~= false, -- Show close button
        action = data.action, -- Action to perform on click
        actionLabel = data.actionLabel, -- Action button text
        image = data.image, -- Custom image URL
        customColor = data.customColor -- Custom color override
    }

    SendNUIMessage(notificationData)
end

-- Text UI Functions
local textUIID = 0
function HUD.ShowTextUI(data)
    textUIID = textUIID + 1

    SendNUIMessage({
        type = 'showTextUI',
        id = textUIID,
        text = data.text or '',
        key = data.key,
        position = data.position or 'right',
        style = data.style or 'normal'
    })

    return textUIID
end

function HUD.HideTextUI(id)
    SendNUIMessage({
        type = 'hideTextUI',
        id = id
    })
end

-- Context Menu Functions
function HUD.ShowContextMenu(data)
    SendNUIMessage({
        type = 'showContextMenu',
        title = data.title or 'Menu',
        icon = data.icon or 'fas fa-list',
        options = data.options or {}
    })
    SetNuiFocus(true, false)
end

function HUD.HideContextMenu()
    SendNUIMessage({
        type = 'hideContextMenu'
    })
    SetNuiFocus(false, false)
end

-- Dialog Functions
function HUD.ShowDialog(data)
    SendNUIMessage({
        type = 'showDialog',
        title = data.title or 'Dialog',
        description = data.description,
        icon = data.icon,
        header = data.header,
        options = data.options or {},
        selected = data.selected or 0
    })
    SetNuiFocus(true, false)
end

function HUD.HideDialog()
    SendNUIMessage({
        type = 'hideDialog'
    })
    SetNuiFocus(false, false)
end

-- Action Panel Functions
function HUD.ShowActionPanel(data)
    SendNUIMessage({
        type = 'showActionPanel',
        title = data.title or 'Confirm Action',
        description = data.description or 'Are you sure you want to proceed?',
        confirmText = data.confirmText or 'Yes',
        cancelText = data.cancelText or 'No'
    })
    SetNuiFocus(true, false)
end

function HUD.HideActionPanel()
    SendNUIMessage({
        type = 'hideActionPanel'
    })
    SetNuiFocus(false, false)
end

-- Input Dialog Functions
function HUD.ShowInputDialog(data)
    SendNUIMessage({
        type = 'showInputDialog',
        title = data.title or 'Input Dialog',
        fields = data.fields or {}
    })
    SetNuiFocus(true, false)
end

function HUD.HideInputDialog()
    SendNUIMessage({
        type = 'hideInputDialog'
    })
    SetNuiFocus(false, false)
end

-- Skill Check Functions
function HUD.ShowSkillCheck(data)
    SendNUIMessage({
        type = 'showSkillCheck',
        difficulty = data.difficulty or 'medium'
    })
    SetNuiFocus(true, false)
end

function HUD.HideSkillCheck()
    SendNUIMessage({
        type = 'hideSkillCheck'
    })
    SetNuiFocus(false, false)
end

-- Error logging integration
function HUD.LogError(message, title)
    HUD.ShowNotification({
        type = 'error',
        title = title or 'Error',
        text = message,
        duration = 7000
    })
end

function HUD.LogWarning(message, title)
    HUD.ShowNotification({
        type = 'warning',
        title = title or 'Warning',
        text = message,
        duration = 6000
    })
end

function HUD.LogSuccess(message, title)
    HUD.ShowNotification({
        type = 'success',
        title = title or 'Success',
        text = message,
        duration = 5000
    })
end

function HUD.LogInfo(message, title)
    HUD.ShowNotification({
        type = 'info',
        title = title or 'Info',
        text = message,
        duration = 5000
    })
end

-- Event handlers for logger notifications
AddEventHandler('helix:logger:notification', function(data)
    HUD.ShowNotification(data)
end)

-- Initialize on load
Citizen.CreateThread(function()
    HUD.Init()
end)

-- Export functions
exports('ShowRadialMenu', HUD.ShowRadialMenu)
exports('HideRadialMenu', HUD.HideRadialMenu)
exports('ShowProgress', HUD.ShowProgress)
exports('UpdateProgress', HUD.UpdateProgress)
exports('HideProgress', HUD.HideProgress)
exports('ShowNotification', HUD.ShowNotification)
exports('ShowTextUI', HUD.ShowTextUI)
exports('HideTextUI', HUD.HideTextUI)
exports('ShowContextMenu', HUD.ShowContextMenu)
exports('HideContextMenu', HUD.HideContextMenu)
exports('ShowDialog', HUD.ShowDialog)
exports('HideDialog', HUD.HideDialog)
exports('ShowActionPanel', HUD.ShowActionPanel)
exports('HideActionPanel', HUD.HideActionPanel)
exports('ShowInputDialog', HUD.ShowInputDialog)
exports('HideInputDialog', HUD.HideInputDialog)
exports('ShowSkillCheck', HUD.ShowSkillCheck)
exports('HideSkillCheck', HUD.HideSkillCheck)

-- Error logging exports
exports('LogError', HUD.LogError)
exports('LogWarning', HUD.LogWarning)
exports('LogSuccess', HUD.LogSuccess)
exports('LogInfo', HUD.LogInfo)
