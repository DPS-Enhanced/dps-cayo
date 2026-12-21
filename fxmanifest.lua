fx_version "cerulean"
game "gta5"
name "dps-cayo"
author "DelPerroSands"
description "Switches on the base game's own Cayo Perico island. No map files of its own: it asks the game for its own island files, and draws the island on the map from the map art resource."
version "1.2.0"
lua54 "yes"
dependency "/gameBuild:2189"
client_scripts { "config.lua", "client.lua", "map.lua" }
