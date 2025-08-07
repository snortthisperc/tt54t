if SERVER then
    AddCSLuaFile("bindmenu/sh_init.lua")
    AddCSLuaFile("bindmenu/cl_keybind_storage.lua")
    AddCSLuaFile("bindmenu/cl_keybind_handler.lua")
    AddCSLuaFile("bindmenu/cl_keybind_settings.lua")
    AddCSLuaFile("bindmenu/cl_keybind_layout.lua")
    AddCSLuaFile("bindmenu/cl_keybind_tooltips.lua")
    AddCSLuaFile("bindmenu/cl_keybind_menu.lua")

    include("autorun/server/keybind_init.lua")
    include("autorun/server/keybind_net.lua")

    resource.AddFile("materials/bindmenu/pfp1.png")
    resource.AddFile("materials/bindmenu/pfp2.png")
    resource.AddFile("materials/bindmenu/pfp3.png")
    resource.AddFile("materials/bindmenu/settings.png")
    resource.AddFile("materials/bindmenu/alyx.png")
    resource.AddFile("materials/bindmenu/mayor.png")
    resource.AddFile("materials/bindmenu/gman.png")
    resource.AddFile("materials/bindmenu/gundealer.png")
    resource.AddFile("materials/bindmenu/kleiner.png")
end

if CLIENT then
    include("bindmenu/sh_init.lua")
    include("bindmenu/cl_keybind_storage.lua")
    include("bindmenu/cl_keybind_handler.lua")
    include("bindmenu/cl_keybind_settings.lua")
    
    if KEYBIND and KEYBIND.Settings and KEYBIND.Settings.CreateFonts then
        KEYBIND.Settings:CreateFonts()
    end
    
    include("bindmenu/cl_keybind_layout.lua")
    include("bindmenu/cl_keybind_tooltips.lua")
    include("bindmenu/cl_keybind_menu.lua")
    
    hook.Add("InitPostEntity", "KEYBIND_InitTheme", function()
        timer.Simple(0.5, function()
            if KEYBIND and KEYBIND.Settings and KEYBIND.Settings.InitializeTheme then
                KEYBIND.Settings:InitializeTheme()
            end
        end)
    end)
end
