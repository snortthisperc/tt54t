KEYBIND.Storage = KEYBIND.Storage or {}

if CLIENT then
    CreateClientConVar("KEYBIND_LastProfile", "", true, false, "Last selected keybind profile")
end

function KEYBIND.Storage:Initialize()
    file.CreateDir("bindmenu")
    
    self:LoadBinds()
end

function KEYBIND.Storage:SaveBinds()
    if file.Exists("bindmenu/profiles.txt", "DATA") then
        if file.Exists("bindmenu/profiles_backup.txt", "DATA") then
            file.Delete("bindmenu/profiles_backup.txt")
        end
        file.Write("bindmenu/profiles_backup.txt", file.Read("bindmenu/profiles.txt", "DATA"))
    end

    local data = {
        currentProfile = self.CurrentProfile,
        profiles = {}
    }

    if not self.Profiles then
        print("[BindMenu] Error: No profiles to save")
        self:InitializeDefaultProfiles()
        return
    end

    for profileName, profileData in pairs(self.Profiles) do
        if not profileData.binds then
            profileData.binds = {}
        end
        
        data.profiles[profileName] = {
            binds = profileData.binds,
            name = profileData.name,
            displayName = profileData.displayName,
            icon = profileData.icon
        }
    end

    local success, jsonData = pcall(util.TableToJSON, data, true)
    if not success then
        print("[BindMenu] Error converting profiles to JSON")
        return
    end
    
    if not file.Exists("bindmenu", "DATA") then
        file.CreateDir("bindmenu")
    end
    
    file.Write("bindmenu/profiles_temp.txt", jsonData)
    file.Write("bindmenu/profiles.txt", jsonData)
    
    if not self.silentSave then
        print("[BindMenu] Saved profiles to disk")
    end
    self.silentSave = false
end

function KEYBIND.Settings:LoadSettings()
    local data = file.Read("bindmenu/settings.txt", "DATA")
    if data then
        local settings = util.JSONToTable(data)
        if settings then
            self.Config = settings
        end
    end
end

function KEYBIND.Storage:LoadBinds()
    local jsonData = file.Read("bindmenu/profiles.txt", "DATA")
    
    if not jsonData then
        print("[BindMenu] No saved profiles found, creating default")
        self:InitializeDefaultProfiles()
        return
    end
    
    local success, data = pcall(util.JSONToTable, jsonData)
    if not success or not data then
        print("[BindMenu] Error parsing saved profiles, creating backup and resetting")
        file.Write("bindmenu/profiles_backup_" .. os.time() .. ".txt", jsonData)
        self:InitializeDefaultProfiles()
        return
    end
    
    if not data.profiles or type(data.profiles) ~= "table" then
        print("[BindMenu] Invalid profile data structure, creating backup and resetting")
        file.Write("bindmenu/profiles_backup_" .. os.time() .. ".txt", jsonData)
        self:InitializeDefaultProfiles()
        return
    end
    
    self.Profiles = data.profiles
    self.CurrentProfile = data.currentProfile
    
    self:ValidateProfiles()
    
    print("[BindMenu] Loaded profiles from disk, using profile: " .. self.CurrentProfile)
end

function KEYBIND.Storage:InitializeDefaultProfiles()
    self.CurrentProfile = nil
    self.Profiles = {}
    
    local defaultProfile = {
        name = "Default",
        displayName = "New Profile",
        icon = "Default",
        binds = {}
    }
    
    local internalName = "Default_" .. os.time()
    self.Profiles[internalName] = defaultProfile
    self.CurrentProfile = internalName
    
    self:SaveBinds()
    
    return internalName
end

function KEYBIND.Storage:ValidateProfiles()
    local profileCount = 0
    for _ in pairs(self.Profiles or {}) do
        profileCount = profileCount + 1
    end
    
    if profileCount == 0 then
        local defaultProfile = self:InitializeDefaultProfiles()
        return defaultProfile
    end
    
    if not self.CurrentProfile or not self.Profiles[self.CurrentProfile] then
        for profileName, _ in pairs(self.Profiles) do
            self.CurrentProfile = profileName
            break
        end
    end
    
    for profileName, profileData in pairs(self.Profiles) do
        if not profileData.binds then
            profileData.binds = {}
        end
        
        if not profileData.displayName then
            profileData.displayName = profileName
        end
        
        if not profileData.icon then
            profileData.icon = "Default"
        end
    end
    
    return self.CurrentProfile
end

function KEYBIND.Storage:RenameProfile(oldName, newName)
    if self.Profiles[oldName] then
        self.Profiles[oldName].displayName = newName
        
        self:SaveBinds()
        
        if KEYBIND.Settings.Config.showFeedback then
            chat.AddText(Color(0, 255, 0), "[BindMenu] Profile renamed to " .. newName)
        end
        
        timer.Simple(0.1, function()
            if IsValid(KEYBIND.Menu.Frame) then
                KEYBIND.Menu:RefreshProfilesTab()
                KEYBIND.Menu:RefreshKeyboardLayout()
            end
            if IsValid(KEYBIND.Settings.Frame) then
                KEYBIND.Settings:Create()
            end
        end)
    end
end

function KEYBIND.Storage:SwitchProfile(profileName)
    if self.Profiles[profileName] then
        self.CurrentProfile = profileName
        self:SaveBinds()
        
        LocalPlayer():ConCommand("KEYBIND_LastProfile " .. profileName)
        
        if KEYBIND.Settings.Config.showFeedback then
            local displayName = self.Profiles[profileName].displayName or profileName
            chat.AddText(Color(0, 255, 0), "[BindMenu] Switched to profile: " .. displayName)
        end
        
        return true
    end
    
    return false
end

function KEYBIND.Storage:DeleteProfile(profileName)
    local profileCount = 0
    for _ in pairs(self.Profiles) do
        profileCount = profileCount + 1
    end
    
    if profileCount <= 1 then
        if KEYBIND.Settings.Config.showFeedback then
            chat.AddText(Color(255, 80, 80), "[BindMenu] Cannot delete your only profile")
        end
        return false
    end
    
    local displayName = self.Profiles[profileName] and self.Profiles[profileName].displayName or profileName
    
    self.Profiles[profileName] = nil
    
    if self.CurrentProfile == profileName then
        for name, _ in pairs(self.Profiles) do
            self.CurrentProfile = name
            break
        end
    end
    
    self:SaveBinds()
    
    if KEYBIND.Settings.Config.showFeedback then
        chat.AddText(Color(255, 80, 80), "[BindMenu] Deleted profile: " .. displayName)
    end
    
    return true
end

function KEYBIND.Storage:CreateProfile(displayName, icon)
    local internalName = "Custom_" .. os.time() .. "_" .. math.random(1000, 9999)
    
    self.Profiles[internalName] = {
        name = internalName,
        displayName = displayName,
        icon = icon or "Default",
        binds = {}
    }
    
    self:SaveBinds()
    
    if KEYBIND.Settings.Config.showFeedback then
        chat.AddText(Color(0, 255, 0), "[BindMenu] Created new profile: " .. displayName)
    end
    
    return internalName
end

function KEYBIND.Storage:GetMaxProfilesForUser(ply)
    local userGroup = ply:GetUserGroup()
    
    if userGroup == "loyalty" then
        return 7
    elseif userGroup == "premium" then
        return 5
    else
        return 3
    end
end

function KEYBIND.Storage:DebugProfiles()
    print("[BindMenu] Current profile: " .. tostring(self.CurrentProfile))
    
    if not self.Profiles then
        print("[BindMenu] No profiles table found!")
        return
    end
    
    print("[BindMenu] Available profiles:")
    for name, profile in pairs(self.Profiles) do
        print("  - " .. name .. " (display: " .. (profile.displayName or name) .. ", binds: " .. table.Count(profile.binds or {}) .. ")")
        
        if profile.binds then
            for key, command in pairs(profile.binds) do
                print("    * " .. key .. " -> " .. command)
            end
        end
    end
end

function KEYBIND.Storage:EnsureBindsTables()
    if not self.Profiles then
        self.Profiles = {}
    end
    
    for profileName, profileData in pairs(self.Profiles) do
        if not profileData.binds then
            profileData.binds = {}
        end
    end
end

net.Receive("KEYBIND_SaveClientProfile", function()
    local profileName = net.ReadString()
    if profileName and profileName ~= "" then
        LocalPlayer():ConCommand("KEYBIND_LastProfile " .. profileName)
        
        KEYBIND.Storage.CurrentProfile = profileName
        KEYBIND.Storage:SaveBinds()
        
        if KEYBIND.Settings.Config.debugMode then
            print("[BindMenu] Client received profile save: " .. profileName)
        end
    end
end)

hook.Add("Initialize", "KEYBIND_Storage_Init", function()
    KEYBIND.Storage:Initialize()
end)

hook.Add("InitPostEntity", "KEYBIND_LoadData", function()
    timer.Simple(1, function()
        KEYBIND.Storage:LoadBinds()
    end)
end)

hook.Add("InitPostEntity", "KEYBIND_EnsureBindsTables", function()
    timer.Simple(1, function()
        KEYBIND.Storage:EnsureBindsTables()
    end)
end)

hook.Add("InitPostEntity", "KEYBIND_EnsureDefaultProfile", function()
    timer.Simple(2, function()
        if KEYBIND and KEYBIND.Storage then
            local profileCount = 0
            for _ in pairs(KEYBIND.Storage.Profiles or {}) do
                profileCount = profileCount + 1
            end
            
            if profileCount == 0 then
                KEYBIND.Storage:InitializeDefaultProfiles()
                print("[BindMenu] Created default profile")
            end
        end
    end)
end)

hook.Add("ShutDown", "KEYBIND_SaveData", function()
    if KEYBIND and KEYBIND.Storage and KEYBIND.Storage.SaveBinds then
        pcall(function()
            KEYBIND.Storage:SaveBinds()
        end)
    end
end)

timer.Create("KEYBIND_AutoSave", 300, 0, function() 
    if KEYBIND and KEYBIND.Storage then
        KEYBIND.Storage.silentSave = true  
        KEYBIND.Storage:SaveBinds()
    end
end)
