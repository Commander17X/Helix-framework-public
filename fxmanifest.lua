fx_version 'cerulean'
game 'gta5'

author 'Jaimy Koorndijk'
description 'Helix-Core - The DNA of your FiveM Server Framework'
version '1.0.0'

shared_script 'config.lua'

client_scripts {
    'client/main.lua',
    'client/hud.lua'
}

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/*.js',
    'nui/*.bundle.js'
}

server_scripts {
    -- Global Helix table initialization (must be first)
    'server/init.lua',
    -- Core systems (load first)
    'modules/logger.lua',
    -- Security system (load after logger)
    'modules/security.lua',
    'modules/core_manager.lua',
    'server/main.lua',
    'modules/items.lua',
    -- TX-Admin integration
    'modules/txadmin.lua',
    'modules/auto_update.lua',
    'modules/admin_panel.lua',
    -- Game systems
    'modules/player.lua',
    'modules/utils.lua',
    'modules/anticheat.lua',
    'modules/inventory.lua',
    'modules/jobs.lua',
    'modules/banking.lua',
    'modules/shops.lua',
    'modules/vehicles.lua',
    'modules/housing.lua',
    'modules/staff.lua',
    'modules/webstore.lua',
    'modules/web_panel.lua',
    'modules/cli_tools.lua',
    'modules/setup_wizard.lua'
}

lua54 'yes'
