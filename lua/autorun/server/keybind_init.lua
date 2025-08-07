-- Keep only the main global table
KEYBIND = KEYBIND or {}

-- Create local tables for internal components
local Server = {}
local Storage = {}
Storage.Profiles = {}

-- Attach local tables to the global table
KEYBIND.Server = Server
KEYBIND.Storage = Storage

-- Network strings
util.AddNetworkString("KEYBIND_SelectProfile")
util.AddNetworkString("KEYBIND_SelectedProfile")
util.AddNetworkString("KEYBIND_SaveClientProfile")

-- Player initialization hook
hook.Add("PlayerInitialSpawn", "KEYBIND_AutoSelectProfile", function(ply)
    local storedProfile = ply:GetInfo("KEYBIND_LastProfile")
    
    if storedProfile and storedProfile ~= "" then
        net.Start("KEYBIND_SelectedProfile")
        net.WriteString(storedProfile)
        net.Send(ply)
    end
end)

-- Save player profile function (defined on the local table)
function Server.SavePlayerProfile(ply, profileName)
    if not IsValid(ply) then return end
    
    net.Start("KEYBIND_SaveClientProfile")
    net.WriteString(profileName)
    net.Send(ply)
    
    Server.PlayerProfiles = Server.PlayerProfiles or {}
    Server.PlayerProfiles[ply:SteamID()] = profileName
    
    print("[BindMenu] Saved profile " .. profileName .. " for player " .. ply:Nick())
end

-- Profile selected hook
hook.Add("KEYBIND_ProfileSelected", "KEYBIND_SaveSelectedProfile", function(ply, profileName)
    if IsValid(ply) then
        -- Use the function from the local table
        Server.SavePlayerProfile(ply, profileName)
    else
        print("[BindMenu] Error: Invalid player in KEYBIND_ProfileSelected hook")
    end
end)

-- Network message handler
net.Receive("KEYBIND_SelectProfile", function(len, ply)
    local profileName = net.ReadString()
    
    if IsValid(ply) and profileName and profileName ~= "" then
        -- Call the hook with the player and profile name
        hook.Run("KEYBIND_ProfileSelected", ply, profileName)
    end
end)
