local addon = ...
local events = CreateFrame("Frame")
local hooked, pending, category

local function CenterMap()
    local map = WorldMapFrame
    if not RPCenterMapDB or not RPCenterMapDB.enabled or not map or not map:IsShown() then return end
    if InCombatLockdown() and map:IsProtected() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    map:ClearAllPoints()
    map:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
end

local function QueueCenter()
    if pending or not RPCenterMapDB or not RPCenterMapDB.enabled then return end
    pending = true
    C_Timer.After(0, function()
        pending = false
        CenterMap()
    end)
end

local function HookMap()
    if hooked or not WorldMapFrame then return end
    hooked = true
    WorldMapFrame:HookScript("OnShow", QueueCenter)
    if WorldMapFrame:IsShown() then QueueCenter() end
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:RegisterEvent("UI_SCALE_CHANGED")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name == addon then
            RPCenterMapDB = RPCenterMapDB or {}
            if RPCenterMapDB.enabled == nil then RPCenterMapDB.enabled = true end
            category = Settings.RegisterVerticalLayoutCategory("RP Center Map")
            local setting = Settings.RegisterAddOnSetting(category, "RPCenterMapEnabled", "enabled", RPCenterMapDB, Settings.VarType.Boolean, "Enable RP Center Map", true)
            Settings.CreateCheckbox(category, setting, "Automatically center the world map when opened or when the display changes.")
            setting:SetValueChangedCallback(function() QueueCenter() end)
            Settings.RegisterAddOnCategory(category)
            SLASH_RPCENTERMAP1 = "/rpcm"
            SlashCmdList.RPCENTERMAP = function() Settings.OpenToCategory(category:GetID()) end
        end
        if RPCenterMapDB then HookMap() end
        if hooked and category then self:UnregisterEvent("ADDON_LOADED") end
    elseif event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent(event)
        QueueCenter()
    elseif WorldMapFrame and WorldMapFrame:IsShown() then
        QueueCenter()
    end
end)
