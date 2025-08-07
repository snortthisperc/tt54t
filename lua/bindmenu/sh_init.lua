KEYBIND = KEYBIND or {}
KEYBIND.Menu = KEYBIND.Menu or {}
KEYBIND.Config = KEYBIND.Config or {}
KEYBIND.Storage = KEYBIND.Storage or {}
KEYBIND.Settings = KEYBIND.Settings or {}
KEYBIND.Colors = KEYBIND.Colors or {}
KEYBIND.Handler = KEYBIND.Handler or {}
KEYBIND.Storage.Profiles = KEYBIND.Storage.Profiles or {}

if SERVER then
    util.AddNetworkString("KEYBIND_SelectProfile")
    util.AddNetworkString("KEYBIND_SelectedProfile")
end

-- Define menu colors
KEYBIND.Colors = {
    background = Color(25, 25, 25, 255),
    keyDefault = Color(35, 35, 35, 255),
    keyHover = Color(45, 45, 45, 255),
    keyBound = Color(0, 0, 0, 0),
    text = Color(200, 200, 200, 255),
    profileSelected = Color(221, 225, 221, 255),
    profileUnselected = Color(45, 45, 45, 255),
    sectionBackground = Color(25, 25, 25, 255),
    border = Color(60, 60, 60, 255),
    shadow = Color(0, 0, 0, 100),
    accent = Color(100, 150, 200, 255),
    keyBackground = Color(50, 50, 55),
    keyBackgroundHover = Color(60, 60, 65),
    sectionHeader = Color(30, 30, 35, 255)
}

-- Define default configuration
KEYBIND.Config = {
    DefaultProfiles = {
        "My Profile",
    },
}

KEYBIND.Config.CommandRules = {
    -- Basic chat commands
    {
        pattern = "^say (.+)",
        validate = function(match)
            return #match <= 256 -- Max chat length
        end
    },
    -- Me commands
    {
        pattern = "^me (.+)",
        validate = function(match)
            return #match <= 256
        end
    },
    -- Advert command
    {
        pattern = "^advert (.+)",
        validate = function(match)
            return #match <= 256
        end
    },
    -- Special commands with specific formats
    {
        pattern = "^!goto (%w+)$",
        validate = function(playerName)
            return true
        end
    }
}

function KEYBIND.Handler:ValidateCommand(command)
    for _, rule in ipairs(KEYBIND.Config.CommandRules) do
        local match = string.match(command, rule.pattern)
        if match and rule.validate(match) then
            return true
        end
    end
    return false
end

KEYBIND.Storage = {
    CurrentProfile = KEYBIND.Config.DefaultProfiles[1],
    Profiles = {}
}

for _, profile in pairs(KEYBIND.Config.DefaultProfiles) do
    KEYBIND.Storage.Profiles[profile] = {
    }
end

function KEYBIND:Initialize()
    if SERVER then
        print("[BindMenu] Server-side initialization")
    end
    
    if CLIENT then
        print("[BindMenu] Client-side initialization")
        
        timer.Simple(1, function()
            if KEYBIND.Storage and KEYBIND.Storage.Initialize then
                KEYBIND.Storage:Initialize()
            end
            
            if KEYBIND.Handler and KEYBIND.Handler.Initialize then
                KEYBIND.Handler:Initialize()
            end
            
            if KEYBIND.Settings and KEYBIND.Settings.LoadSettings then
                KEYBIND.Settings:LoadSettings()
            end
        end)
    end
end

hook.Add("InitPostEntity", "KEYBIND_Initialize", function()
    KEYBIND:Initialize()
end)