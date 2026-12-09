-- NS2Pings file hooks.
--
-- ModsMenuData is the official modder extension point for the Mods tab in the
-- options menu. The post hook appends the PINGS category after the vanilla
-- categories have been built.

ModLoader.SetupFileHook(
    "lua/menu2/NavBar/Screens/Options/Mods/ModsMenuData.lua",
    "lua/NS2Pings/ModsMenuData_Post.lua",
    "post")

ModLoader.SetupFileHook(
    "lua/Commander_Ping.lua",
    "lua/NS2Pings/Commander_Ping_Post.lua",
    "post")

ModLoader.SetupFileHook(
    "lua/GUIRequestMenu.lua",
    "lua/NS2Pings/GUIRequestMenu_Post.lua",
    "post")

ModLoader.SetupFileHook(
    "lua/GUIScoreboard.lua",
    "lua/NS2Pings/GUIScoreboard_Post.lua",
    "post")
