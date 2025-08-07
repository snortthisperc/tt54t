local DEBUG_KEYBINDS = false

local function DebugLog(...)
    if DEBUG_KEYBINDS then
        print("[KEYBIND DEBUG]", ...)
    end
end

KEYBIND.Handler = KEYBIND.Handler or {}

KEYBIND.Handler.KeyStates = {}

KEYBIND.Handler.KeyCodeMap = {
    ["F1"] = KEY_F1,
    ["F2"] = KEY_F2,
    ["F3"] = KEY_F3,
    ["F4"] = KEY_F4,
    ["F5"] = KEY_F5,
    ["F6"] = KEY_F6,
    ["F7"] = KEY_F7,
    ["F8"] = KEY_F8,
    ["F9"] = KEY_F9,
    ["F10"] = KEY_F10,
    ["F11"] = KEY_F11,
    ["F12"] = KEY_F12,
    
    ["INS"] = KEY_INSERT,
    ["HOME"] = KEY_HOME,
    ["PGUP"] = KEY_PAGEUP,
    ["DEL"] = KEY_DELETE,
    ["END"] = KEY_END,
    ["PGDN"] = KEY_PAGEDOWN,
    
    ["←"] = KEY_LEFT,
    ["→"] = KEY_RIGHT,
    ["↑"] = KEY_UP,
    ["↓"] = KEY_DOWN,
    
    ["KP_0"] = KEY_PAD_0,
    ["KP_1"] = KEY_PAD_1,
    ["KP_2"] = KEY_PAD_2,
    ["KP_3"] = KEY_PAD_3,
    ["KP_4"] = KEY_PAD_4,
    ["KP_5"] = KEY_PAD_5,
    ["KP_6"] = KEY_PAD_6,
    ["KP_7"] = KEY_PAD_7,
    ["KP_8"] = KEY_PAD_8,
    ["KP_9"] = KEY_PAD_9,
    ["KP_/"] = KEY_PAD_DIVIDE,
    ["KP_*"] = KEY_PAD_MULTIPLY,
    ["KP_-"] = KEY_PAD_MINUS,
    ["KP_+"] = KEY_PAD_PLUS,
    ["KP_ENTER"] = KEY_PAD_ENTER,
    ["KP_."] = KEY_PAD_DECIMAL
}

-- Define whitelisted commands
local whitelistedCommands = {
    "!unbox", "!goto", "!return", "!bring", "!tp"
}

-- Create lookup table once
local whitelistedCommandsLookup = {}
for _, cmd in ipairs(whitelistedCommands) do
    whitelistedCommandsLookup[cmd] = true
end

function KEYBIND.Handler:Initialize()
    self.nextCheck = 0
    
    hook.Add("Think", "KEYBIND_KeyHandler", function()
        if CurTime() > self.nextCheck then
            self:CheckKeys()
            self.nextCheck = CurTime() + 0.05
        end
    end)
end

function KEYBIND.Handler:CheckKeys()
    if self.nextCheckFrame and FrameNumber() < self.nextCheckFrame then
        return
    end
    self.nextCheckFrame = FrameNumber() + 2
    
    local profile = KEYBIND.Storage.Profiles[KEYBIND.Storage.CurrentProfile]
    if not profile or not profile.binds then return end

    if IsValid(g_SpawnMenu) and g_SpawnMenu:IsVisible() then return end 
    if IsValid(g_ContextMenu) and g_ContextMenu:IsVisible() then return end 
    if gui.IsConsoleVisible() then return end 
    if gui.IsGameUIVisible() then return end 
    if IsValid(LocalPlayer()) and LocalPlayer():IsTyping() then return end 
    if vgui.CursorVisible() then return end 

    local keyStates = self.KeyStates
    local keyCodeMap = self.KeyCodeMap
    local binds = profile.binds
    
    local isCtrl = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
    local isAlt = input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT)
    local isShift = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)

    if input.IsKeyDown(KEY_F11) and not keyStates["F11"] then
        keyStates["F11"] = true
        if KEYBIND.Settings.Config.debugMode then
            print("[BindMenu] Current profile binds:")
            for k, v in pairs(binds) do
                print("  " .. k .. " -> " .. v)
            end
        end
    elseif not input.IsKeyDown(KEY_F11) then
        keyStates["F11"] = false
    end

    for key, command in pairs(binds) do
        local keyCode = keyCodeMap[key] or input.GetKeyCode(key)
        
        if keyCode then
            if input.IsKeyDown(keyCode) then
                if not keyStates[key] then
                    keyStates[key] = true
                    
                    if not vgui.GetHoveredPanel() or vgui.GetHoveredPanel():GetClassName() == "CGModGameUIPanel" then
                        self:ExecuteCommand(command, {
                            ctrl = isCtrl,
                            alt = isAlt,
                            shift = isShift
                        })
                    end
                end
            else
                if keyStates[key] then
                    keyStates[key] = false
                end
            end
        end
    end
end

function KEYBIND.Handler:ExecuteCommand(command, modifiers)
    if self.lastCommandTime and (CurTime() - self.lastCommandTime) < 0.25 then
        return false
    end
    self.lastCommandTime = CurTime()
    
    if string.StartWith(command, "say ") then
        local chatText = string.sub(command, 5)
        if #chatText > 256 or string.find(chatText, "[\n\r]") then
            return false
        end
        
        if KEYBIND.Settings.Config.showFeedback then
            surface.PlaySound("buttons/button15.wav")
        end
        
        LocalPlayer():ConCommand(command)
        return true
    elseif string.StartWith(command, "!") then
        local cmdBase = string.match(command, "^(!%w+)")
        if not cmdBase then return false end
        
        -- Use the pre-created lookup table
        if whitelistedCommandsLookup[cmdBase] or 
           (KEYBIND.Config and KEYBIND.Config.WhitelistedCommands and 
            KEYBIND.Config.WhitelistedCommandsLookup and 
            KEYBIND.Config.WhitelistedCommandsLookup[cmdBase]) then
            
            if KEYBIND.Settings.Config.showFeedback then
                surface.PlaySound("buttons/button15.wav")
            end
            
            LocalPlayer():ConCommand("say " .. command)
            return true
        end
    elseif string.StartWith(command, "me ") or string.StartWith(command, "advert ") then
        local text = string.sub(command, string.find(command, " ") + 1)
        if #text > 256 or string.find(text, "[\n\r]") then
            return false
        end
        
        if KEYBIND.Settings.Config.showFeedback then
            surface.PlaySound("buttons/button15.wav")
        end
        
        LocalPlayer():ConCommand("say " .. command)
        return true
    end
    
    return false
end

hook.Add("Initialize", "KEYBIND_Handler_Init", function()
    KEYBIND.Handler:Initialize()
    
    -- If KEYBIND.Config has custom whitelisted commands, create a lookup table for them
    if KEYBIND.Config and KEYBIND.Config.WhitelistedCommands then
        KEYBIND.Config.WhitelistedCommandsLookup = {}
        for _, cmd in ipairs(KEYBIND.Config.WhitelistedCommands) do
            KEYBIND.Config.WhitelistedCommandsLookup[cmd] = true
        end
    end
end)

function KEYBIND.Handler:TestBind(key, command)
    print("[BindMenu] Testing bind: " .. key .. " -> " .. command)
    self:ExecuteCommand(command)
end

concommand.Add("bindmenu_keytest", function()
    print("[BindMenu] Press any key to test...")
    
    hook.Add("Think", "KEYBIND_KeyTest", function()
        for i = 1, KEY_COUNT do
            if input.IsKeyDown(i) then
                print("[BindMenu] Key pressed: " .. input.GetKeyName(i) .. " (code: " .. i .. ")")
                hook.Remove("Think", "KEYBIND_KeyTest")
                break
            end
        end
    end)
    
    timer.Create("KEYBIND_KeyTestTimeout", 5, 1, function()
        hook.Remove("Think", "KEYBIND_KeyTest")
        print("[BindMenu] Key test timed out")
    end)
end)

concommand.Add("bindmenu_dump", function()
    local profile = KEYBIND.Storage.Profiles[KEYBIND.Storage.CurrentProfile]
    if not profile then
        print("[BindMenu] No active profile")
        return
    end
    
    print("[BindMenu] Current profile: " .. KEYBIND.Storage.CurrentProfile)
    print("[BindMenu] Binds:")
    
    if not profile.binds then
        print("  No binds defined")
        return
    end
    
    for key, command in pairs(profile.binds) do
        local keyCode = KEYBIND.Handler.KeyCodeMap[key] or input.GetKeyCode(key)
        print("  " .. key .. " (code: " .. tostring(keyCode) .. ") -> " .. command)
    end
end)

function KEYBIND.Handler:VerifyKeyCodeMap()
    if KEYBIND.Settings.Config.debugMode then
        print("[BindMenu] Verifying key code map...")
        
        local testKeys = {"F1", "F2", "A", "B", "1", "2", "KP_1", "KP_2"}
        
        for _, key in ipairs(testKeys) do
            local keyCode = self.KeyCodeMap[key] or input.GetKeyCode(key)
            print("  " .. key .. " -> " .. tostring(keyCode))
        end
        
        print("[BindMenu] Full key code map:")
        for key, code in pairs(self.KeyCodeMap) do
            print("  " .. key .. " -> " .. tostring(code))
        end
    end
end

hook.Add("InitPostEntity", "KEYBIND_VerifyKeyCodeMap", function()
    timer.Simple(2, function()
        KEYBIND.Handler:VerifyKeyCodeMap()
    end)
end)
