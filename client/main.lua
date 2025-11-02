-- Helix-Core | Client side
RegisterNetEvent('helix:notify', function(msg)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(msg)
    DrawNotification(false, false)
end)

RegisterCommand('helixinfo', function()
    TriggerEvent('helix:notify', "~b~Helix-Core~w~ is running!")
end)
