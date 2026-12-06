fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'ls_advent'
author 'OpenAI'
description '24 napos ESX adventi naptar, egyedi NUI felulettel'
version '1.0.0'

dependency 'es_extended'
dependency 'oxmysql'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}

shared_script 'config.lua'
client_script 'client.lua'
server_script '@oxmysql/lib/MySQL.lua'
server_script 'server.lua'
