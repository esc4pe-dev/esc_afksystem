



shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

description 'AFK System'
author 'Esc4pe'

lua54 'yes'

shared_script 'shared/config.lua'
client_script 'client/client.lua'
server_script 'server/server.lua'
escrow_ignore {
    'shared/config.lua'
}