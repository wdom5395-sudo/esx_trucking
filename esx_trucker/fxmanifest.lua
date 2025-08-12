fx_version 'cerulean'
game 'gta5'

author 'YourName'
description 'ESX Trucker Simulator with Passive Drivers and Management UI'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server/main.lua'
}
