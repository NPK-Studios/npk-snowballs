fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Zbieranie śnieżek z ziemi podczas śniegu'

dependencies {
    'npk-bridge',
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@npk-bridge/imports.lua',
    'shared/config.lua',
}

client_scripts {
    'modules/**/client.lua',
}

server_scripts {
    'modules/**/server.lua',
}

files {
    'locales/*.json',
}

escrow_ignore {
    'shared/config.lua',
}
