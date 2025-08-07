KEYBIND.Layout = KEYBIND.Layout or {}
KEYBIND = KEYBIND or {}
KEYBIND.Util = KEYBIND.Util or {}

KEYBIND.Layout.Settings = {
    baseKeySize =     43,
    spacing =         7,
    padding =         20,
    sectionSpacing =  30, 
    animationSpeed =  0.2,
    roundness =       6
}

KEYBIND.Settings.Config = KEYBIND.Settings.Config or {
    showFeedback = false,
    debugMode = false,
    autoScale = true,
    keyboardScale = 1.0,
    keyboardLayout = "StandardKeyboard",
    darkTheme = true,
    accentColor = Color(60, 130, 200)
}

KEYBIND.Themes = {
    dark = {
        background = Color(20, 20, 25, 50),
        keyDefault = Color(40, 40, 45),
        keyHover = Color(50, 50, 55),
        keyBound = Color(57, 255, 20),
        text = Color(230, 230, 230),
        textDim = Color(150, 150, 150),
        textOnBound = Color(0, 0, 0),
        cardBackground = Color(35, 35, 40),
        cardHeader = Color(45, 45, 50),
        shadow = Color(0, 0, 0, 100),
        keyboardBackground = Color(30, 30, 35),
        buttonDefault = Color(45, 45, 50),
        buttonHover = Color(55, 55, 60),
        tooltipBackground = Color(35, 35, 40, 240),
        dialogBackground = Color(25, 25, 30, 245),
        scrollbarGrip = Color(60, 60, 65),
        scrollbarTrack = Color(40, 40, 45, 0)
    },
    light = {
        background = Color(255, 255, 255, 50),
        keyDefault = Color(220, 220, 225),
        keyHover = Color(210, 210, 215),
        keyBound = Color(57, 255, 20),
        text = Color(40, 40, 45),
        textDim = Color(100, 100, 105),
        textOnBound = Color(0, 0, 0),
        cardBackground = Color(230, 230, 235),
        cardHeader = Color(210, 210, 215),
        shadow = Color(0, 0, 0, 30),
        keyboardBackground = Color(225, 225, 230),
        buttonDefault = Color(200, 200, 205),
        buttonHover = Color(190, 190, 195),
        tooltipBackground = Color(230, 230, 235, 240),
        dialogBackground = Color(235, 235, 240, 245),
        scrollbarGrip = Color(180, 180, 185),
        scrollbarTrack = Color(220, 220, 225, 0)
    }
}

function KEYBIND.Settings:GetTheme()
    return self.Config.darkTheme and KEYBIND.Themes.dark or KEYBIND.Themes.light
end

function KEYBIND.Util.ColorEquals(c1, c2)
    if not c1 or not c2 then return false end
    return c1.r == c2.r and c1.g == c2.g and c1.b == c2.b and (c1.a or 255) == (c2.a or 255)
end

KEYBIND.Layout.StandardKeyboard = {
    sections = {
        main = {
            id = "main",
            name = "",
            position = { x = 35, y = 40 },
            rows = {
                {
                    { key = "ESC", width = 1.2 },
                    { key = "", width = 0.5 },
                    { key = "F1" },
                    { key = "F2" },
                    { key = "F3" },
                    { key = "F4" },
                    { key = "", width = 0.5 },
                    { key = "F5" },
                    { key = "F6" },
                    { key = "F7" },
                    { key = "F8" },
                    { key = "", width = 0.5 },
                    { key = "F9" },
                    { key = "F10" },
                    { key = "F11" },
                    { key = "F12" }
                },
                {
                    { key = "`", width = 0.9 },
                    { key = "1", width = 1.1 },
                    { key = "2", width = 1.1 },
                    { key = "3", width = 1.1 },
                    { key = "4", width = 1.1 },
                    { key = "5", width = 1.1 },
                    { key = "6", width = 1.1 },
                    { key = "7", width = 1.1 },
                    { key = "8", width = 1.1 },
                    { key = "9", width = 1.1 },
                    { key = "0", width = 1.1 },
                    { key = "-", width = 0.9 },
                    { key = "=", width = 0.9 },
                    { key = "BACKSPACE", width = 3 }
                },
                {
                    { key = "TAB", width = 1.3 },
                    { key = "Q", width = 1.2 },
                    { key = "W", width = 1.2 },
                    { key = "E", width = 1.2 },
                    { key = "R", width = 1.2 },
                    { key = "T", width = 1.2 },
                    { key = "Y", width = 1.2 },
                    { key = "U", width = 1.2 },
                    { key = "I", width = 1.2 },
                    { key = "O", width = 1.2 },
                    { key = "P", width = 1.2 },
                    { key = "[", width = 1.1 },
                    { key = "]", width = 1.15 },
                    { key = "\\", width = 1.15 }
                },
                {
                    { key = "CAPS", width = 1.75 },
                    { key = "A", width = 1.1 },
                    { key = "S", width = 1.1 },
                    { key = "D", width = 1.1 },
                    { key = "F", width = 1.1 },
                    { key = "G", width = 1.1 },
                    { key = "H", width = 1.1 },
                    { key = "J", width = 1.1 },
                    { key = "K", width = 1.1 },
                    { key = "L", width = 1.1 },
                    { key = ";", width = 1.2 },
                    { key = "'", width = 1.2 },
                    { key = "ENTER", width = 2.9 }
                },
                {
                    { key = "SHIFT", width = 2.25 },
                    { key = "Z", width = 1.3 },
                    { key = "X", width = 1.3 },
                    { key = "C", width = 1.3 },
                    { key = "V", width = 1.3 },
                    { key = "B", width = 1.3 },
                    { key = "N", width = 1.3 },
                    { key = "M", width = 1.3 },
                    { key = ",", width = 1.2 },
                    { key = ".", width = 1.2 },
                    { key = "/", width = 1.2 },
                    { key = "SHIFT", width = 2.25 }
                },
                {
                    { key = "CTRL", width = 1.5 },
                    { key = "WIN", width = 1.25 },
                    { key = "ALT", width = 1.25 },
                    { key = "SPACE", width = 9 },
                    { key = "ALT", width = 1.25 },
                    { key = "WIN", width = 1.25 },
                    { key = "MENU", width = 1.25 },
                    { key = "CTRL", width = 1.45 }
                }
            }
        },
        nav = {
            id = "nav",
            name = "",
            position = { relativeToSection = "main", offsetX = "end+30", offsetY = 0 },
            rows = {
                {
                    { key = "PRSC", width = 1, prefix = "" },
                    { key = "SCRLK", width = 1, prefix = "" },
                    { key = "PAUSE", width = 1, prefix = "" }
                },
                {
                    { key = "INS", width = 1, prefix = "" },
                    { key = "HOME", width = 1, prefix = "" },
                    { key = "PGUP", width = 1, prefix = "" }
                },
                {
                    { key = "DEL", width = 1, prefix = "" },
                    { key = "END", width = 1, prefix = "" },
                    { key = "PGDN", width = 1, prefix = "" }
                },
                {
                    { key = "", width = 1 }
                },
                {
                    { key = "", width = 1 },
                    { key = "↑", width = 1, prefix = "" },
                    { key = "", width = 1 }
                },
                {
                    { key = "←", width = 1, prefix = "" },
                    { key = "↓", width = 1, prefix = "" },
                    { key = "→", width = 1, prefix = "" }
                }
            }
        },
        numpad = {
            id = "numpad",
            name = "",
            position = { relativeToSection = "nav", offsetX = "end+30", offsetY = 0 },
            rows = {
                {
                    { key = "NMLK", width = 1, prefix = "KP_" },
                    { key = "/", width = 1, prefix = "KP_" },
                    { key = "*", width = 1, prefix = "KP_" },
                    { key = "-", width = 1, prefix = "KP_" }
                },
                {
                    { key = "7", width = 1, prefix = "KP_" },
                    { key = "8", width = 1, prefix = "KP_" },
                    { key = "9", width = 1, prefix = "KP_" },
                    { key = "+", width = 1, height = 2, prefix = "KP_" }
                },
                {
                    { key = "4", width = 1, prefix = "KP_" },
                    { key = "5", width = 1, prefix = "KP_" },
                    { key = "6", width = 1, prefix = "KP_" }
                },
                {
                    { key = "1", width = 1, prefix = "KP_" },
                    { key = "2", width = 1, prefix = "KP_" },
                    { key = "3", width = 1, prefix = "KP_" },
                    { key = "ENTER", width = 1, height = 2, prefix = "KP_", isVertical = true }
                },
                {
                    { key = "0", width = 2, prefix = "KP_" },
                    { key = ".", width = 1, prefix = "KP_" }
                }
            }
        }
    }
}

KEYBIND.KeyCategories = {
    movement = {
        name = "Movement Keys",
        color = Color(100, 200, 100),
        keys = {"W", "A", "S", "D", "SPACE", "SHIFT", "CTRL", "↑", "↓", "←", "→"}
    },
    numbers = {
        name = "Number Keys",
        color = Color(200, 100, 100),
        keys = {"1", "2", "3", "4", "5", "6", "7", "8", "9", "0", 
                "KP_1", "KP_2", "KP_3", "KP_4", "KP_5", "KP_6", "KP_7", "KP_8", "KP_9", "KP_0"}
    },
    function_keys = {
        name = "Function Keys",
        color = Color(100, 100, 200),
        keys = {"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12"}
    },
    special = {
        name = "Special Keys",
        color = Color(200, 150, 50),
        keys = {"TAB", "CAPS", "ENTER", "BACKSPACE", "INS", "HOME", "PGUP", "DEL", "END", "PGDN"}
    }
}

function KEYBIND.IsKeyInCategory(key, categoryName)
    local category = KEYBIND.KeyCategories[categoryName]
    if not category then return false end
    
    for _, catKey in ipairs(category.keys) do
        if key == catKey then
            return true
        end
    end
    
    return false
end
