fx_version 'cerulean'
game 'gta5'

author 'FearX Scripts'
description 'NPC Crutch Remover - Remove crutches from NPCs'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_target'
}
