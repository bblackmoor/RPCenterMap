local addon = ...
local events = CreateFrame("Frame")
local hooked, pending, category

local function ClearMoveAnyMapPosition()
    if not RPCenterMapDB.enabled or not RPCenterMapDB.clearMoveAnyPosition then return end

    -- MoveAny keeps scale and maximized positions in separate entries.
    local profiles = type(MATAB) == "table" and MATAB.PROFILES
    local name = type(MATABPC) == "table" and MATABPC.CURRENTPROFILE or "DEFAULT"
    local profile = type(profiles) == "table" and profiles[name]
    local frames = type(profile) == "table" and profile.FRAMES
    local points = type(frames) == "table" and frames.POINTS
    if type(points) == "table" then points.WorldMapFrame = nil end
end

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

local function OnMapShown()
    if not RPCenterMapDB or not RPCenterMapDB.enabled then return end
    CenterMap()
    -- Other UI layout callbacks can restore a saved position after OnShow.
    C_Timer.After(0.1, function()
        local map = WorldMapFrame
        if not map or not map:IsShown() then return end
        local point, parent, relative, x, y = map:GetPoint(1)
        if point ~= "CENTER" or parent ~= UIParent or relative ~= "CENTER" or x ~= 0 or y ~= 0 then
            CenterMap()
        end
    end)
end

local function HookMap()
    if hooked or not WorldMapFrame then return end
    hooked = true
    WorldMapFrame:HookScript("OnShow", OnMapShown)
    if WorldMapFrame:IsShown() then OnMapShown() end
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:RegisterEvent("UI_SCALE_CHANGED")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name == addon then
            RPCenterMapDB = RPCenterMapDB or {}
            if RPCenterMapDB.enabled == nil then RPCenterMapDB.enabled = true end
            if RPCenterMapDB.clearMoveAnyPosition == nil then RPCenterMapDB.clearMoveAnyPosition = true end
            ClearMoveAnyMapPosition()
            category = Settings.RegisterVerticalLayoutCategory("RP Center Map")
            local setting = Settings.RegisterAddOnSetting(category, "RPCenterMapEnabled", "enabled", RPCenterMapDB, Settings.VarType.Boolean, "Enable RP Center Map", true)
            Settings.CreateCheckbox(category, setting, "Automatically center the world map when opened or when the display changes.")
            setting:SetValueChangedCallback(function() QueueCenter() end)
            local clearPosition = Settings.RegisterAddOnSetting(category, "RPCenterMapClearMoveAnyPosition", "clearMoveAnyPosition", RPCenterMapDB, Settings.VarType.Boolean, "Clear MoveAny's saved world map position on load", true)
            Settings.CreateCheckbox(category, clearPosition, "When RP Center Map is enabled, clear the active MoveAny profile's normal map position at login or UI reload. Map scale and maximized position are preserved.")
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
