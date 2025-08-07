local Tooltips = {}

surface.CreateFont("KeybindTooltipTitle", {
    font = "Roboto",
    size = 16,
    weight = 600,
    antialias = true
})

surface.CreateFont("KeybindTooltipText", {
    font = "Roboto",
    size = 14,
    weight = 400,
    antialias = true
})

local PANEL = {}

function PANEL:Init()
    self:SetDrawOnTop(true)
    self.Alpha = 0
    self.TargetAlpha = 255
    self.FadeSpeed = 5
    self.Padding = 10
    self.RoundedCorners = 6
    self.MaxWidth = 300
    
    self.StartTime = SysTime()
    self.AnimDuration = 0.2
    self.AnimOffset = 10
    
    self.Title = ""
    self.Description = ""
    self.ExtraInfo = {}
    
    self:SetSize(100, 50)
end

function PANEL:SetTooltipInfo(title, description, extraInfo)
    self.Title = title or ""
    self.Description = description or ""
    self.ExtraInfo = extraInfo or {}
    
    self.StartTime = SysTime()
    self.Alpha = 0
    
    self:CalculateSize()
end

function PANEL:CalculateSize()
    surface.SetFont("KeybindTooltipTitle")
    local titleWidth = surface.GetTextSize(self.Title)
    
    surface.SetFont("KeybindTooltipText")
    local descWidth = 0
    local descHeight = 0
    
    if self.Description ~= "" then
        local descLines = self:WrapText(self.Description, self.MaxWidth - self.Padding * 2)
        descHeight = #descLines * 20
        
        for _, line in ipairs(descLines) do
            local lineWidth = surface.GetTextSize(line)
            descWidth = math.max(descWidth, lineWidth)
        end
    end
    
    local extraHeight = 0
    local extraWidth = 0
    
    for _, info in ipairs(self.ExtraInfo) do
        extraHeight = extraHeight + 20
        local infoWidth = surface.GetTextSize(info.text)
        extraWidth = math.max(extraWidth, infoWidth)
    end
    
    local width = math.max(titleWidth, descWidth, extraWidth) + self.Padding * 2
    width = math.min(width, self.MaxWidth)
    
    local height = self.Padding
    if self.Title ~= "" then height = height + 20 end
    if self.Description ~= "" then height = height + descHeight end
    if #self.ExtraInfo > 0 then height = height + extraHeight end
    height = height + self.Padding
    
    self:SetSize(width, height)
end

function PANEL:WrapText(text, maxWidth)
    local lines = {}
    local words = string.Explode(" ", text)
    local currentLine = ""
    
    for _, word in ipairs(words) do
        local testLine = currentLine .. (currentLine ~= "" and " " or "") .. word
        surface.SetFont("KeybindTooltipText")
        local lineWidth = surface.GetTextSize(testLine)
        
        if lineWidth > maxWidth then
            table.insert(lines, currentLine)
            currentLine = word
        else
            currentLine = testLine
        end
    end
    
    if currentLine ~= "" then
        table.insert(lines, currentLine)
    end
    
    return lines
end

function PANEL:Think()
    local timeElapsed = SysTime() - self.StartTime
    local progress = math.Clamp(timeElapsed / self.AnimDuration, 0, 1)
    
    progress = 1 - (1 - progress) * (1 - progress)
    
    self.Alpha = progress * self.TargetAlpha
    
    local x, y = input.GetCursorPos()
    local offset = self.AnimOffset * (1 - progress)
    
    x = math.Clamp(x + 15, 0, ScrW() - self:GetWide())
    y = math.Clamp(y + 15 + offset, 0, ScrH() - self:GetTall())
    
    self:SetPos(x, y)
end

function PANEL:Paint(w, h)
    local KEYBIND = _G.KEYBIND
    local theme = KEYBIND.Settings:GetTheme()
    local accentColor = KEYBIND.Settings.Config.accentColor
    
    draw.RoundedBox(self.RoundedCorners, 0, 0, w, h, ColorAlpha(theme.cardBackground, self.Alpha))
    
    surface.SetDrawColor(ColorAlpha(accentColor, self.Alpha))
    surface.DrawOutlinedRect(0, 0, w, h, 1)
    
    if self.Title ~= "" then
        draw.SimpleText(self.Title, "KeybindTooltipTitle", self.Padding, self.Padding, 
            ColorAlpha(accentColor, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    
    if self.Description ~= "" then
        local yPos = self.Padding + (self.Title ~= "" and 20 or 0)
        local descLines = self:WrapText(self.Description, w - self.Padding * 2)
        
        for _, line in ipairs(descLines) do
            draw.SimpleText(line, "KeybindTooltipText", self.Padding, yPos, 
                ColorAlpha(theme.text, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            yPos = yPos + 20
        end
    end
    
    if #self.ExtraInfo > 0 then
        local yPos = self.Padding + (self.Title ~= "" and 20 or 0)
        if self.Description ~= "" then
            local descLines = self:WrapText(self.Description, w - self.Padding * 2)
            yPos = yPos + #descLines * 20
        end
        
        for _, info in ipairs(self.ExtraInfo) do
            local color = info.color or theme.text
            draw.SimpleText(info.text, "KeybindTooltipText", self.Padding, yPos, 
                ColorAlpha(color, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            yPos = yPos + 20
        end
    end
end

vgui.Register("KeybindEnhancedTooltip", PANEL, "Panel")

Tooltips.Current = nil

function Tooltips:Show(title, description, extraInfo)
    if not IsValid(self.Current) then
        self.Current = vgui.Create("KeybindEnhancedTooltip")
    end
    
    self.Current:SetTooltipInfo(title, description, extraInfo)
    self.Current:SetVisible(true)
end

function Tooltips:Hide()
    if IsValid(self.Current) then
        self.Current:Remove()
        self.Current = nil
    end
end

hook.Add("OnVGUIMousePressed", "KEYBIND_HideTooltipOnClick", function()
    Tooltips:Hide()
end)

KEYBIND = KEYBIND or {}
KEYBIND.Tooltips = Tooltips
