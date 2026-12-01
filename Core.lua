local bindingName = "BATATA_HIDE_SEEK_TOGGLE"
BINDING_NAME_BATATA_HIDE_SEEK_TOGGLE = "Toggle Hide & Seek Mode"

local visibilitySettings = {
    "UnitNameOwn",
    "UnitSurnameOwn",
    "UnitNameNPC",
    "UnitNameFriendlySpecialNPCName",
    "UnitNameHostleNPC",
    "UnitNameInteractiveNPC",
    "UnitNameNonCombatCreatureName",
    "UnitNameFriendlyPlayerName",
    "UnitNameFriendlyMinionName",
    "UnitNameEnemyPlayerName",
    "UnitNameEnemyMinionName",
    "nameplateShowAll",
    "nameplateShowFriendlyPlayers",
    "nameplateShowFriendlyPlayerMinions",
    "nameplateShowOnlyNameForFriendlyPlayerUnits",
    "nameplateUseClassColorForFriendlyPlayerUnitNames",
}

local minimapCover
local modeActive          = false
local restoreAfterCombat  = false

local function Notify(message)
    print("|cffffcc66Batata Hide & Seek|r: " .. message)
end

local function GetMinimapCover()
    if not minimapCover then
        minimapCover = CreateFrame("Frame", nil, Minimap)
        minimapCover:SetAllPoints(Minimap)
        minimapCover:SetFrameStrata("TOOLTIP")
        minimapCover:SetIgnoreParentAlpha(true)
        local blackout = minimapCover:CreateTexture(nil, "OVERLAY")
        blackout:SetAllPoints()
        blackout:SetColorTexture(0, 0, 0, 1)
        minimapCover:Hide()
    end
    return minimapCover
end

local function WriteSetting(settingName, value)
    if C_CVar.GetCVar(settingName) ~= value then
        pcall(C_CVar.SetCVar, settingName, value)
    end
    return C_CVar.GetCVar(settingName) == value
end

local function SetGameUI(shown)
    if UIParent:IsShown() ~= shown then
        pcall(SetUIVisibility, shown)
    end
    return UIParent:IsShown() == shown
end

local function RestoreSettings()
    local savedSettings = Batata_Hide_Seek_Restore
    local failedSetting
    if type(savedSettings) == "table" then
        for settingIndex, settingName in ipairs(visibilitySettings) do
            local previousValue = savedSettings[settingName]
            if type(previousValue) == "string" then
                if WriteSetting(settingName, previousValue) then
                    savedSettings[settingName] = nil
                else
                    failedSetting = failedSetting or settingName
                end
            end
        end
    end
    if not failedSetting then
        Batata_Hide_Seek_Restore = nil
    end
    return failedSetting
end

local function FinishMode()
    if modeActive then
        if not SetGameUI(true) then
            restoreAfterCombat = InCombatLockdown()
            Notify("WoW blocked showing the UI. Use the Show User Interface binding if needed.")
            return
        end
        minimapCover:Hide()
        modeActive = false
    end

    if InCombatLockdown() then
        restoreAfterCombat = true
        Notify("Your name and nameplate settings will be restored after combat.")
        return
    end

    restoreAfterCombat = false
    local failedSetting = RestoreSettings()
    if failedSetting then
        Notify("WoW blocked restoring " .. failedSetting .. ". Press the hotkey again to retry.")
    end
end

local function StartMode()
    if InCombatLockdown() then
        Notify("Wait until combat ends to enter Hide & Seek mode.")
        return
    end
    if not Minimap then
        Notify("Wait for the minimap to load before entering Hide & Seek mode.")
        return
    end

    local cover          = GetMinimapCover()
    local savedSettings  = {}
    for settingIndex, settingName in ipairs(visibilitySettings) do
        savedSettings[settingName] = C_CVar.GetCVar(settingName)
    end
    Batata_Hide_Seek_Restore = savedSettings

    for settingIndex, settingName in ipairs(visibilitySettings) do
        if savedSettings[settingName] ~= nil and not WriteSetting(settingName, "0") then
            Notify("WoW blocked disabling " .. settingName .. ".")
            FinishMode()
            return
        end
    end

    cover:Show()
    if not SetGameUI(false) then
        cover:Hide()
        Notify("WoW blocked hiding the UI.")
        FinishMode()
        return
    end
    modeActive = true
end

function Batata_Hide_Seek_Toggle()
    if not GetBindingKey(bindingName) then
        return
    end
    if modeActive or Batata_Hide_Seek_Restore then
        FinishMode()
    else
        StartMode()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_LOGOUT")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:SetScript("OnEvent", function(frame, event)
    if event == "PLAYER_ENTERING_WORLD" then
        frame:UnregisterEvent(event)
        if Batata_Hide_Seek_Restore then
            FinishMode()
        end
    elseif event == "PLAYER_LOGOUT" then
        if not InCombatLockdown() then
            RestoreSettings()
        end
    elseif restoreAfterCombat then
        FinishMode()
    end
end)
