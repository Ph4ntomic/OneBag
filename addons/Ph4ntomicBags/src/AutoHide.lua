local _, addon = ...
local CanReadFrame, ReadValue = addon.CanReadFrame, addon.ReadValue
local GetBlizzardBackpack, HookIfAvailable = addon.GetBlizzardBackpack, addon.HookIfAvailable

-- Fades out Blizzard's backpack until the mouse hovers, Edit Mode opens, or inventory is shown.

-- Watch the button even when another add-on lays out the bar.
local autoHideBackpack
-- Fallback check for changes that no hook reports.
local visibilityTicker
local visibilityCheckInterval = 5
-- The opacity the backpack had before OneBag faded it out. nil whenever the current
-- opacity is not OneBag's doing.
local alphaBeforeHide

--[[ Backpack opacity ]]--

local function CanSetBackpackAlpha(backpack)
    return CanReadFrame(backpack) and type(backpack.GetAlpha) == "function"
        and (type(backpack.SetAlpha) == "function" or type(backpack.SetAlphaFromBoolean) == "function")
end

local function ReadBackpackAlpha(backpack)
    local alpha = ReadValue(backpack.GetAlpha, backpack)
    if type(alpha) == "number" then
        return alpha
    end
end

local function SetBackpackAlpha(backpack, alpha)
    if type(backpack.SetAlpha) == "function" then
        backpack:SetAlpha(alpha)
    else
        backpack:SetAlphaFromBoolean(true, alpha, 0)
    end
end

--[[ Visibility ]]--

local function ShouldShowBackpack(backpack)
    if ReadValue(backpack.IsMouseOver, backpack) == true then
        return true
    end
    local editMode = EditModeManagerFrame
    if CanReadFrame(editMode) and ReadValue(editMode.IsEditModeActive, editMode) == true then
        return true
    end
    return addon.IsInventoryOpen() == true
end

local function HideBackpackTooltip(backpack)
    local tooltip = GameTooltip
    if CanReadFrame(tooltip) and ReadValue(tooltip.IsOwned, tooltip, backpack) == true then
        tooltip:Hide()
    end
end

-- Applies the show-or-hide decision while honoring an opacity another add-on may have set.
local function UpdateBackpackVisibility(backpack)
    local currentAlpha = ReadBackpackAlpha(backpack)
    if currentAlpha == nil then
        return
    end
    -- Any opacity other than 0 was set by the UI or another add-on since OneBag last looked.
    if currentAlpha ~= 0 then
        alphaBeforeHide = nil
    end

    local shouldShow = ShouldShowBackpack(backpack)
    local targetAlpha = shouldShow and (alphaBeforeHide or currentAlpha) or 0
    if currentAlpha ~= targetAlpha then
        SetBackpackAlpha(backpack, targetAlpha)
        alphaBeforeHide = not shouldShow and currentAlpha or nil
    end

    if not shouldShow then
        HideBackpackTooltip(backpack)
    end
end

-- Gives the replaced opacity back. Returns false while the backpack cannot be read yet.
local function RestoreBackpackAlpha()
    if alphaBeforeHide == nil then
        return true
    end
    if not CanSetBackpackAlpha(autoHideBackpack) then
        return false
    end

    local currentAlpha = ReadBackpackAlpha(autoHideBackpack)
    if currentAlpha == nil then
        return false
    end
    -- Only undo OneBag's own fade; any other value was set by someone else since.
    if currentAlpha == 0 then
        SetBackpackAlpha(autoHideBackpack, alphaBeforeHide)
    end
    alphaBeforeHide = nil
    return true
end

--[[ Hooks and fallback timer ]]--

local function StartVisibilityTicker()
    if not visibilityTicker then
        visibilityTicker = C_Timer.NewTicker(visibilityCheckInterval, addon.RefreshAutoHide)
    end
end

local function StopVisibilityTicker()
    if visibilityTicker then
        visibilityTicker:Cancel()
        visibilityTicker = nil
    end
end

-- Entry point for every auto-hide trigger: hooks, the ticker, the settings panel, and startup.
function addon.RefreshAutoHide()
    local backpack = autoHideBackpack
    if not addon.settings.autoHide or not backpack or backpack ~= GetBlizzardBackpack()
        or not CanSetBackpackAlpha(backpack) then
        -- Auto-hide is off or the backpack moved to another bar. Give the opacity back and
        -- keep the ticker only until that has worked.
        if RestoreBackpackAlpha() then
            StopVisibilityTicker()
        end
        return
    end

    StartVisibilityTicker()
    UpdateBackpackVisibility(backpack)
end

-- Hook callback. Skips the work while auto-hide is off, unless the ticker still owes a restore.
local function OnVisibilityChanged()
    if addon.settings.autoHide or visibilityTicker then
        addon.RefreshAutoHide()
    end
end

-- Installs the hooks that make auto-hide react immediately. Runs once per session.
function addon.WatchAutoHide()
    local backpack = MainMenuBarBackpackButton
    if autoHideBackpack or not CanReadFrame(backpack) then
        return
    end

    autoHideBackpack = backpack
    -- A bar add-on may take the backpack later or give it back; follow the owner either way.
    HookIfAvailable(backpack, "SetParent", OnVisibilityChanged)
    if type(backpack.HookScript) == "function" then
        backpack:HookScript("OnEnter", OnVisibilityChanged)
        backpack:HookScript("OnLeave", OnVisibilityChanged)
    end
    HookIfAvailable(EditModeManagerFrame, "EnterEditMode", OnVisibilityChanged)
    HookIfAvailable(EditModeManagerFrame, "ExitEditMode", OnVisibilityChanged)
    addon.WatchInventoryVisibility(OnVisibilityChanged)
end
