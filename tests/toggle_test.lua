local originalSettings = {
    UnitNameOwn                                       = "1",
    UnitNameNPC                                       = "1",
    UnitNameFriendlySpecialNPCName                    = "1",
    UnitNameHostleNPC                                 = "1",
    UnitNameInteractiveNPC                            = "1",
    UnitNameNonCombatCreatureName                     = "1",
    UnitNameFriendlyPlayerName                        = "1",
    UnitNameFriendlyMinionName                        = "0",
    UnitNameEnemyPlayerName                           = "1",
    UnitNameEnemyMinionName                           = "1",
    nameplateShowAll                                  = "1",
    nameplateShowFriendlyPlayers                      = "0",
    nameplateShowFriendlyPlayerMinions                = "1",
    nameplateShowOnlyNameForFriendlyPlayerUnits       = "1",
    nameplateUseClassColorForFriendlyPlayerUnitNames  = "1",
    nameplateShowEnemies                              = "1",
}

local settings  = {}
local messages  = {}
local combat    = false
local bound     = false
local blockedSetting
local blockHideUI  = false
local shown        = true
local eventFrame
local minimapCover

function print(message)
    table.insert(messages, message)
end

function GetBindingKey(binding)
    assert(binding == "BATATA_HIDE_SEEK_TOGGLE")
    return bound and "F12" or nil
end

function InCombatLockdown()
    return combat
end

UIParent = {
    IsShown = function()
        return shown
    end,
}

function SetUIVisibility(visible)
    if visible or not blockHideUI then
        shown = visible
    end
end

Minimap = {}
function CreateFrame(frameType, frameName, parent)
    assert(frameType == "Frame")
    local frame = {}
    if parent == Minimap then
        minimapCover = frame
        function frame:SetAllPoints(anchor)
            assert(anchor == Minimap)
        end
        function frame:SetFrameStrata(strata)
            assert(strata == "TOOLTIP")
        end
        function frame:SetIgnoreParentAlpha(ignore)
            assert(ignore)
        end
        function frame:CreateTexture(textureName, layer)
            assert(layer == "OVERLAY")
            return {
                SetAllPoints     = function()
                end,
                SetColorTexture  = function(texture, red, green, blue, alpha)
                    assert(red == 0 and green == 0 and blue == 0 and alpha == 1)
                end,
            }
        end
        function frame:Show()
            self.shown = true
        end
        function frame:Hide()
            self.shown = false
        end
    else
        eventFrame    = frame
        frame.events  = {}
        function frame:RegisterEvent(event)
            self.events[event] = true
        end
        function frame:UnregisterEvent(event)
            self.events[event] = nil
        end
        function frame:SetScript(script, callback)
            assert(script == "OnEvent")
            self.onEvent = callback
        end
    end
    return frame
end

C_CVar = {
    GetCVar = function(setting)
        return settings[setting]
    end,
    SetCVar = function(setting, value)
        assert(not combat and settings[setting] ~= nil)
        if setting == blockedSetting then
            return false
        end
        settings[setting] = value
        return true
    end,
}

local function Fire(event)
    assert(eventFrame.events[event])
    eventFrame:onEvent(event)
end

local function CheckSettings(hidden, secondaryName)
    for settingName, previousValue in pairs(originalSettings) do
        local expectedValue = previousValue
        if hidden and settingName ~= "nameplateShowEnemies" then
            expectedValue = "0"
        end
        assert(settings[settingName] == expectedValue, settingName)
    end
    local expectedSecondaryName = secondaryName
    if hidden and secondaryName then
        expectedSecondaryName = "0"
    end
    assert(settings.UnitSurnameOwn == expectedSecondaryName)
end

for settingName, value in pairs(originalSettings) do
    settings[settingName] = value
end
dofile("Core.lua")
Fire("PLAYER_ENTERING_WORLD")

Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover and not Batata_Hide_Seek_Restore)
CheckSettings(false)

bound = true
Batata_Hide_Seek_Toggle()
assert(not shown and minimapCover.shown)
CheckSettings(true)
SetUIVisibility(true)
assert(minimapCover.shown)
settings.UnitNameFriendlyMinionName = "1"
Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover.shown and not Batata_Hide_Seek_Restore)
CheckSettings(false)

settings.UnitSurnameOwn = "1"
Batata_Hide_Seek_Toggle()
CheckSettings(true, "1")
combat = true
Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover.shown and Batata_Hide_Seek_Restore)
CheckSettings(true, "1")
combat = false
Fire("PLAYER_REGEN_ENABLED")
CheckSettings(false, "1")
assert(not Batata_Hide_Seek_Restore)

combat = true
Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover.shown and not Batata_Hide_Seek_Restore)
CheckSettings(false, "1")
combat = false

blockedSetting = "UnitNameEnemyPlayerName"
Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover.shown and not Batata_Hide_Seek_Restore)
CheckSettings(false, "1")
blockedSetting = nil

blockHideUI = true
Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover.shown and not Batata_Hide_Seek_Restore)
CheckSettings(false, "1")
blockHideUI = false

Batata_Hide_Seek_Toggle()
blockedSetting = "UnitNameInteractiveNPC"
Batata_Hide_Seek_Toggle()
assert(shown and not minimapCover.shown)
assert(Batata_Hide_Seek_Restore.UnitNameInteractiveNPC == "1")
assert(next(Batata_Hide_Seek_Restore, "UnitNameInteractiveNPC") == nil)
blockedSetting = nil
Batata_Hide_Seek_Toggle()
assert(not Batata_Hide_Seek_Restore)
CheckSettings(false, "1")

Batata_Hide_Seek_Toggle()
Fire("PLAYER_LOGOUT")
assert(not Batata_Hide_Seek_Restore)
CheckSettings(false, "1")

SetUIVisibility(true)
dofile("Core.lua")
Fire("PLAYER_ENTERING_WORLD")
Batata_Hide_Seek_Toggle()
combat = true
Fire("PLAYER_LOGOUT")
assert(Batata_Hide_Seek_Restore)
CheckSettings(true, "1")
combat = false
SetUIVisibility(true)
dofile("Core.lua")
Fire("PLAYER_ENTERING_WORLD")
assert(shown and not Batata_Hide_Seek_Restore)
CheckSettings(false, "1")

io.write("Batata Hide & Seek toggle tests passed.\n")
