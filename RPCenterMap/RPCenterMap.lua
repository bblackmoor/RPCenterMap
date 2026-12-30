local addon = ...
local events = CreateFrame("Frame")
local hooked, pending, category

local function SyncMoveAnyMapPosition()
    if not RPCenterMapDB.enabled or not RPCenterMapDB.clearMoveAnyPosition then return end

    -- MoveAny keeps scale and maximized positions in separate entries.
    local profiles = type(MATAB) == "table" and MATAB.PROFILES
    local name = type(MATABPC) == "table" and MATABPC.CURRENTPROFILE or "DEFAULT"
    local profile = type(profiles) == "table" and profiles[name]
    local frames = type(profile) == "table" and profile.FRAMES
    local points = type(frames) == "table" and frames.POINTS
    if type(points) ~= "table" then return end
    local point = points.WorldMapFrame
    if type(point) ~= "table" or point.AN ~= "CENTER" or point.RE ~= "CENTER"
        or point.PX ~= 0 or point.PY ~= 0 or point.PA ~= nil then
        points.WorldMapFrame = { AN = "CENTER", RE = "CENTER", PX = 0, PY = 0 }
    end
end

-- MapNotes stores top-left coordinates in UIParent units, including for dragging.
local function MapNotesLayout()
    if not RPCenterMapDB or not RPCenterMapDB.enabled or not RPCenterMapDB.mapNotesUI then return end
    local db = HandyNotes_MapNotesRetailDB
    if not db or not db.profileKeys or not db.profiles then return end
    local player, realm = UnitName("player"), GetRealmName()
    if not player or not realm then return end
    local profile = db.profiles[db.profileKeys[player .. " - " .. realm]]
    local layout = profile and profile.worldMapLayout
    if layout and layout.enabled ~= false then return layout end
end

local function CenterMap()
    local map = WorldMapFrame
    if not RPCenterMapDB or not RPCenterMapDB.enabled or not map or not map:IsVisible() then return end
    if InCombatLockdown() and map:IsProtected() then
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    SyncMoveAnyMapPosition()
    local layout = MapNotesLayout()
    if layout and not map:IsMaximized() then
        local factor = map:GetEffectiveScale() / UIParent:GetEffectiveScale()
        layout.x = (UIParent:GetWidth() - map:GetWidth() * factor) / 2
        layout.y = (UIParent:GetHeight() + map:GetHeight() * factor) / 2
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

local retry

local function CancelRetry()
    if retry then
        retry:Cancel()
        retry = nil
    end
end

local function ScheduleCheck(mapNotesOnly)
    local map = WorldMapFrame
    if not map or not map:IsVisible() or not RPCenterMapDB or not RPCenterMapDB.enabled then return end
    local layout = MapNotesLayout()
    if mapNotesOnly and (not layout or map:IsMaximized() or IsMouseButtonDown("LeftButton")) then return end
    CancelRetry()
    -- MapNotes reapplies its anchor for 0.5 seconds after each layout change.
    retry = C_Timer.NewTimer(layout and 0.75 or 0.5, function()
        retry = nil
        if not RPCenterMapDB.enabled or not map:IsVisible() or IsMouseButtonDown("LeftButton") then return end
        if layout and (not MapNotesLayout() or map:IsMaximized()) then return end
        if InCombatLockdown() and map:IsProtected() then
            events:RegisterEvent("PLAYER_REGEN_ENABLED")
            return
        end
        local point, parent, relative, x, y = map:GetPoint(1)
        if map:GetNumPoints() ~= 1 or point ~= "CENTER" or parent ~= UIParent or relative ~= "CENTER" or x ~= 0 or y ~= 0 then
            QueueCenter()
        end
    end)
end

local function OnLayoutChanged()
    ScheduleCheck(true)
end

local dragToolbar

local function OnMapShown()
    local toolbar = HandyNotes_MapNotesWorldMapToolbar
    if toolbar and toolbar ~= dragToolbar and toolbar.drag and toolbar.resize then
        toolbar.drag:HookScript("OnDragStart", CancelRetry)
        toolbar.resize:HookScript("OnDragStart", CancelRetry)
        dragToolbar = toolbar
    end
    QueueCenter()
    CenterMap()
    ScheduleCheck(false)
end

local function HookMap()
    if hooked or not WorldMapFrame then return end
    -- A child follows map visibility even if another addon replaces the map's OnShow.
    hooked = CreateFrame("Frame", nil, WorldMapFrame)
    hooked:SetScript("OnShow", OnMapShown)
    hooked:SetScript("OnHide", CancelRetry)
    if HandyNotes_MapNotesRetailDB then
        for _, method in ipairs({ "Minimize", "OnMapChanged", "OnFrameSizeChanged", "UpdateSpacerFrameAnchoring" }) do
            if WorldMapFrame[method] then hooksecurefunc(WorldMapFrame, method, OnLayoutChanged) end
        end
        local quests = WorldMapFrame.QuestLog
        if quests then
            quests:HookScript("OnShow", OnLayoutChanged)
            quests:HookScript("OnHide", OnLayoutChanged)
        end
    end
    if WorldMapFrame:IsVisible() then OnMapShown() end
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
            if RPCenterMapDB.mapNotesUI == nil then RPCenterMapDB.mapNotesUI = true end
            SyncMoveAnyMapPosition()
            category = Settings.RegisterVerticalLayoutCategory("RP Center Map")
            local setting = Settings.RegisterAddOnSetting(category, "RPCenterMapEnabled", "enabled", RPCenterMapDB, Settings.VarType.Boolean, "Enable RP Center Map", true)
            Settings.CreateCheckbox(category, setting, "Automatically center the world map when opened or when the display changes.")
            setting:SetValueChangedCallback(OnMapShown)
            local moveAny = Settings.RegisterAddOnSetting(category, "RPCenterMapClearMoveAnyPosition", "clearMoveAnyPosition", RPCenterMapDB, Settings.VarType.Boolean, "Keep MoveAny's world map centered", true)
            Settings.CreateCheckbox(category, moveAny, "Save the centered position in the active MoveAny profile on load and when centering. Map scale and maximized position are preserved.")
            moveAny:SetValueChangedCallback(function()
                if RPCenterMapDB.enabled and RPCenterMapDB.clearMoveAnyPosition then
                    SyncMoveAnyMapPosition()
                    QueueCenter()
                end
            end)
            local mapNotes = Settings.RegisterAddOnSetting(category, "RPCenterMapMapNotesUI", "mapNotesUI", RPCenterMapDB, Settings.VarType.Boolean, "Keep MapNotes UI centered", true)
            Settings.CreateCheckbox(category, mapNotes, "Update the active MapNotes profile's map position when centering and recheck after layout changes. Keeps MapNotes scale and toolbar settings.")
            mapNotes:SetValueChangedCallback(function()
                if MapNotesLayout() then
                    QueueCenter()
                    OnLayoutChanged()
                end
            end)
            Settings.RegisterAddOnCategory(category)
            SLASH_RPCENTERMAP1 = "/rpcm"
            SlashCmdList.RPCENTERMAP = function() Settings.OpenToCategory(category:GetID()) end
        end
        if category then HookMap() end
        if hooked and category then self:UnregisterEvent("ADDON_LOADED") end
    elseif event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent(event)
        QueueCenter()
    elseif WorldMapFrame and WorldMapFrame:IsShown() then
        QueueCenter()
        OnLayoutChanged()
    end
end)
