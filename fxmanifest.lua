fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ZimRoka'
description 'INF Pings - standalone PD transport and restock sighting alerts'
version '1.1.0'

shared_scripts {
    '@inf_lib/init.lua',
    'config.lua'
}

client_script 'client.lua'
server_script 'server.lua'

dependency 'inf_lib'
