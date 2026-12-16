local _, addon = ...
local IsReadable, ReadValue, CanReadFrame = addon.IsReadable, addon.ReadValue, addon.CanReadFrame
local GetBlizzardBackpack, HookIfAvailable = addon.GetBlizzardBackpack, addon.HookIfAvailable

-- Main file: loads the saved settings, restyles Blizzard's backpack button, shrinks the bag
-- bar to that one button, and colors the free-slot count.

--[[ Runtime state ]]--

local eventFrame = CreateFrame("Frame")
-- The backpack button OneBag restyled, or nil while another add-on owns the bag bar.
local styledBackpack
-- The colored ring OneBag draws around the styled backpack.
local backpackBorder

addon.defaults = { greenAt = 50, redAt = 25 }

--[[ Saved settings ]]--

-- Ph4ntomicBagsDB is the table WoW saves for this add-on (SavedVariables in the TOC).
local function LoadSettings()
    if type(Ph4ntomicBagsDB) ~= "table" then
        Ph4ntomicBagsDB = {}
    end

    -- Keep saved thresholds valid across updates: whole numbers, 1 to 100, and red below green.
    local settings = Ph4ntomicBagsDB
    local greenAt = tonumber(settings.greenAt) or addon.defaults.greenAt
    local redAt = tonumber(settings.redAt) or addon.defaults.redAt
    settings.greenAt = math.max(1, math.min(100, math.floor(greenAt)))
    settings.redAt = math.max(0, math.min(settings.greenAt - 1, math.floor(redAt)))
    settings.autoHide = settings.autoHide == true
    settings.showStatusColors = settings.showStatusColors ~= false
    addon.settings = settings
end

--[[ Backpack ownership ]]--

-- True while the given button is that backpack. Bar add-ons can move it away at any time.
local function IsBlizzardBackpack(backpack)
    return backpack ~= nil and backpack == GetBlizzardBackpack()
end

--[[ Free-slot colors ]]--

-- Percentage of free slots across the regular bags. Blizzard's count on the button covers
-- the same bags; reagent and profession bags only hold special items and stay out.
local function GetFreeSlotPercent()
    local container = C_Container
    if type(container) ~= "table" then
        return
    end
    local getNumSlots, getFreeSlots = container.GetContainerNumSlots, container.GetContainerNumFreeSlots
    local firstBag, lastBag = BACKPACK_CONTAINER, NUM_TOTAL_EQUIPPED_BAG_SLOTS
    if type(getNumSlots) ~= "function" or type(getFreeSlots) ~= "function"
        or type(firstBag) ~= "number" or type(lastBag) ~= "number"
        or not IsReadable(firstBag) or not IsReadable(lastBag) then
        return
    end

    local totalSlots, freeSlots = 0, 0
    for bagID = firstBag, lastBag do
        local bagSlots = getNumSlots(bagID)
        local bagFreeSlots, bagFamily = getFreeSlots(bagID)
        if type(bagSlots) ~= "number" or type(bagFreeSlots) ~= "number"
            or not IsReadable(bagSlots) or not IsReadable(bagFreeSlots) or not IsReadable(bagFamily) then
            return
        end
        -- Bag family 0 is a regular bag that can hold any item.
        if bagFamily == 0 or bagFamily == nil then
            totalSlots = totalSlots + bagSlots
            freeSlots = freeSlots + bagFreeSlots
        end
    end
    if totalSlots > 0 then
        return freeSlots * 100 / totalSlots
    end
end

-- Recolors the count and ring after Blizzard updated the count or after a settings change.
local function UpdateFreeSlotsColor()
    local backpack = styledBackpack
    if not IsBlizzardBackpack(backpack) or not backpack.FreeSlots then
        return
    end

    local showStatusColors = addon.settings.showStatusColors
    local freePercent
    if showStatusColors then
        -- A failing container API leaves the count in its neutral color instead of raising an error.
        local ok, percent = pcall(GetFreeSlotPercent)
        if ok then
            freePercent = percent
        end
    end
    addon.ApplyFreeSlotsColors(backpack.FreeSlots, backpackBorder, freePercent, showStatusColors)
end

--[[ Bag bar layout ]]--

-- Leave a five-unit gap on the side where the count meets the backpack.
local counterOffsets = {
    RIGHT = { x = -5, y = 0 },
    LEFT = { x = 5, y = 0 },
    BOTTOM = { x = 0, y = 5 },
    TOP = { x = 0, y = -5 },
}

-- True for a button Blizzard placed on its bag bar, directly or inside the bag slot cluster.
local function IsInBagBar(button, bar)
    local parent = button:GetParent()
    if not IsReadable(parent) then
        return false
    end
    if parent == bar then
        return true
    end
    if CanReadFrame(parent) then
        local grandparent = parent:GetParent()
        return IsReadable(grandparent) and grandparent == bar
    end
    return false
end

-- Bag bar changes wait until combat ends. Returns true when the caller has to wait.
local function DeferUntilCombatEnds()
    if InCombatLockdown() then
        eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return true
    end
    return false
end

-- Hides the other bag buttons, shrinks the bar to the backpack, and places the count.
-- Runs after every Blizzard layout, because Blizzard sizes the bar for all buttons again.
local function LayoutBackpack()
    if DeferUntilCombatEnds() then
        return
    end
    local backpack = styledBackpack
    local bar = BagsBar
    local manager = MainMenuBarBagManager
    if not IsBlizzardBackpack(backpack) or not backpack.FreeSlots or type(bar.GetBagButtonAnchorPoints) ~= "function"
        or not manager or type(manager.EnumerateBagButtons) ~= "function" then
        return
    end

    -- Blizzard's Edit Mode anchors say on which side the bag buttons line up.
    local counterPoint, backpackPoint = bar:GetBagButtonAnchorPoints()
    if not IsReadable(counterPoint) or not IsReadable(backpackPoint) then
        return
    end
    local offset = counterOffsets[counterPoint]
    if not offset or not counterOffsets[backpackPoint] then
        return
    end

    for _, button in manager:EnumerateBagButtons() do
        if CanReadFrame(button) and button ~= backpack and IsInBagBar(button, bar)
            and ReadValue(button.IsShown, button) == true then
            button:Hide()
        end
    end

    -- WoW reserves space for hidden bag buttons.
    bar:SetSize(backpack:GetSize())
    if bar.BorderArt then
        bar.BorderArt:Hide()
    end
    if type(bar.UpdateDividers) == "function" then
        bar:UpdateDividers()
    end

    -- Put the count on the side the bag buttons used to be on.
    local counter = backpack.FreeSlots
    counter:ClearAllPoints()
    counter:SetPoint(counterPoint, backpack, backpackPoint, offset.x, offset.y)
end

--[[ Backpack styling ]]--

local backpackTextureGetters = { "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture" }

-- Makes Blizzard's own border textures transparent; OneBag draws its own ring instead.
local function HideDefaultBackpackBorder(backpack)
    if backpack ~= styledBackpack or not IsBlizzardBackpack(backpack) then
        return
    end

    for _, getter in ipairs(backpackTextureGetters) do
        local getTexture = backpack[getter]
        local texture = type(getTexture) == "function" and getTexture(backpack)
        if texture then
            texture:SetAlpha(0)
        end
    end
    if backpack.SlotHighlightTexture then
        backpack.SlotHighlightTexture:SetAlpha(0)
    end
end

-- Adds OneBag's artwork to Blizzard's button and hooks the Blizzard functions that would undo it.
local function StyleBackpack(backpack)
    styledBackpack = backpack

    local shadow = backpack:CreateTexture(nil, "BACKGROUND", nil, -7)
    shadow:SetTexture("Interface\\AddOns\\Ph4ntomicBags\\textures\\BackpackShadow.tga")
    shadow:SetPoint("TOPLEFT", backpack, "TOPLEFT", -4, 4)
    shadow:SetPoint("BOTTOMRIGHT", backpack, "BOTTOMRIGHT", 4, -4)

    HookIfAvailable(backpack, "UpdateTextures", HideDefaultBackpackBorder)
    HideDefaultBackpackBorder(backpack)
    backpackBorder = addon.CreateBackpackBorder(backpack, 7)
    addon.CreateBackpackIcon(backpack)
    addon.StyleFreeSlotsCounter(backpack.FreeSlots)
    -- Blizzard lays the bar out again after Edit Mode changes and item pickups.
    HookIfAvailable(BagsBar, "Layout", LayoutBackpack)
    HookIfAvailable(backpack, "UpdateFreeSlots", UpdateFreeSlotsColor)
    UpdateFreeSlotsColor()
end

--[[ Startup and events ]]--

-- Another add-on with the same job. OneBag then leaves the layout alone and only offers auto-hide.
local competingAddOn = "ForeverOneBagButton"

local function InitializeBackpack()
    if DeferUntilCombatEnds() then
        return
    end

    -- Auto-hide only changes opacity, so it also works next to another bag bar layout.
    addon.WatchAutoHide()
    local backpack = GetBlizzardBackpack()
    if backpack and backpack.FreeSlots and not addon.IsAddOnLoaded(competingAddOn) then
        addon.EnableCombinedBags()
        StyleBackpack(backpack)
        LayoutBackpack()
    end
    addon.RefreshAutoHide()
end

eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        -- Saved variables are loaded by now, so the settings panel can read them.
        self:UnregisterEvent("PLAYER_LOGIN")
        LoadSettings()
        addon.CreateSettingsPanel(UpdateFreeSlotsColor)
    elseif event == "PLAYER_ENTERING_WORLD" then
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        -- Let other add-ons finish attaching the backpack to their bars first.
        C_Timer.After(0, InitializeBackpack)
    elseif event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent(event)
        if styledBackpack then
            LayoutBackpack()
        else
            InitializeBackpack()
        end
    end
end)
