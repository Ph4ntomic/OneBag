local _, addon = ...
local IsReadable, ReadValue, CanReadFrame = addon.IsReadable, addon.ReadValue, addon.CanReadFrame
local IsAddOnLoaded, HookIfAvailable = addon.IsAddOnLoaded, addon.HookIfAvailable

local hiddenFrameScale = 0.01

-- Three add-ons can own the inventory window: Blizzard's own bags, Bagnon, or Baganator.
-- This file answers two questions for the rest of OneBag: is an inventory window open right
-- now, and may OneBag switch on Blizzard's combined bag window? It also reports when a known
-- inventory window is shown or hidden, so auto-hide can react without polling.

--[[ Window visibility ]]--

-- True when the frame is shown and actually visible on screen.
local function IsFrameVisible(frame)
    if not CanReadFrame(frame) or ReadValue(frame.IsVisible, frame) ~= true then
        return false
    end

    -- Bag add-ons park Blizzard's windows under tiny or transparent parents instead of hiding them.
    local scale = ReadValue(frame.GetEffectiveScale, frame)
    return (type(scale) ~= "number" or scale > hiddenFrameScale) and ReadValue(frame.GetEffectiveAlpha, frame) ~= 0
end

--[[ Blizzard's bag windows ]]--

local function GetBlizzardBagFrames()
    local container = ContainerFrameContainer
    local containerType = type(container)
    if not IsReadable(container) or (containerType ~= "table" and containerType ~= "userdata") then
        return
    end

    local frames = container.ContainerFrames
    if type(frames) == "table" and IsReadable(frames) then
        return frames
    end
end

-- True when one of Blizzard's individual windows for an equipped bag or the keyring is visible.
local function IsIndividualBlizzardBagVisible()
    local frames = GetBlizzardBagFrames()
    if not frames then
        return false
    end

    local firstBagID, lastBagID = BACKPACK_CONTAINER, NUM_TOTAL_EQUIPPED_BAG_SLOTS
    local hasBagRange = type(firstBagID) == "number" and type(lastBagID) == "number"
    for _, frame in pairs(frames) do
        if IsFrameVisible(frame) then
            local bagID = ReadValue(frame.GetID, frame)
            if type(bagID) == "number" and (bagID == KEYRING_CONTAINER
                or (hasBagRange and bagID >= firstBagID and bagID <= lastBagID)) then
                return true
            end
        end
    end
    return false
end

--[[ Bagnon ]]--

-- Returns whether Bagnon's inventory is enabled (true, false, or nil while unknown) and its Frames module.
local function ReadBagnonInventory()
    local bagnon = Bagnon
    local frames = type(bagnon) == "table" and bagnon.player and bagnon.Frames
    if type(frames) ~= "table" then
        return
    end

    local enabled = ReadValue(frames.IsEnabled, frames, "inventory")
    if type(enabled) ~= "boolean" then
        enabled = nil
    end
    return enabled, frames
end

local function BagnonMayOwnInventory(enabled, frames)
    -- Bagnon can claim the inventory before it reports its enabled state.
    return enabled ~= false and (frames ~= nil or IsAddOnLoaded("Bagnon"))
end

-- Bagnon's Frames:Get returns a plain registry entry until the window has been created.
local function GetBagnonInventoryFrame(frames)
    local frame = ReadValue(frames.Get, frames, "inventory")
    local frameType = type(frame)
    if (frameType == "table" or frameType == "userdata") and type(frame.IsVisible) == "function" then
        return frame
    end
end

local function IsBagnonInventoryVisible(frames)
    local frame = GetBagnonInventoryFrame(frames)
    if frame then
        return IsFrameVisible(frame)
    end
    return ReadValue(frames.IsShown, frames, "inventory") == true
end

--[[ Baganator ]]--

local function IsBaganatorLoaded()
    return type(Baganator) == "table" or IsAddOnLoaded("Baganator")
end

local function IsBaganatorBackpackName(name)
    return type(name) == "string" and IsReadable(name) and name:match("^Baganator_%a+BackpackViewFrame") ~= nil
end

local function GetBaganatorBackpack()
    local viewManagement = type(Baganator) == "table" and Baganator.ViewManagement
    if type(viewManagement) == "table" then
        return ReadValue(viewManagement.GetBackpackFrame)
    end
end

local function IsBaganatorOpen()
    if IsFrameVisible(GetBaganatorBackpack()) then
        return true
    end

    -- Older versions register their backpack views here so Escape can close them.
    if type(UISpecialFrames) ~= "table" then
        return false
    end
    for _, name in pairs(UISpecialFrames) do
        if IsBaganatorBackpackName(name) and IsFrameVisible(_G[name]) then
            return true
        end
    end
    return false
end

--[[ Public API ]]--

-- True when an inventory window is visible, whichever add-on provides it.
function addon.IsInventoryOpen()
    local bagnonEnabled, bagnonFrames = ReadBagnonInventory()
    if bagnonFrames and bagnonEnabled ~= false and IsBagnonInventoryVisible(bagnonFrames) then
        return true
    end

    local baganatorLoaded = IsBaganatorLoaded()
    if baganatorLoaded and IsBaganatorOpen() then
        return true
    end

    -- Replacement inventories can keep Blizzard's frames logically shown under hidden parents,
    -- so Blizzard's own answer only counts while Blizzard owns the inventory.
    if not baganatorLoaded and not BagnonMayOwnInventory(bagnonEnabled, bagnonFrames) then
        local isOpen = ReadValue(IsAnyBagOpen)
        if type(isOpen) == "boolean" then
            return isOpen
        end
    end

    -- Blizzard keeps the combined window separate from the individual bag frames.
    return IsFrameVisible(ContainerFrameCombinedBags) or IsIndividualBlizzardBagVisible()
end

-- Switches on Blizzard's combined bag window unless an inventory add-on owns the inventory.
function addon.EnableCombinedBags()
    -- Without the add-on API there is no way to tell whether Bagnon is loaded, so leave the setting alone.
    if type(C_AddOns) ~= "table" or type(C_AddOns.IsAddOnLoaded) ~= "function" or IsBaganatorLoaded() then
        return
    end

    local bagnonEnabled, bagnonFrames = ReadBagnonInventory()
    if BagnonMayOwnInventory(bagnonEnabled, bagnonFrames) then
        return
    end

    if type(C_CVar) == "table" and type(C_CVar.SetCVar) == "function"
        and ReadValue(C_CVar.GetCVarBool, "combinedBags") == false then
        pcall(C_CVar.SetCVar, "combinedBags", "1")
    end
end

-- Calls onChanged whenever a known inventory window is shown or hidden.
function addon.WatchInventoryVisibility(onChanged)
    local watched = {}
    local function Watch(frame)
        if not CanReadFrame(frame) or watched[frame] or type(frame.HookScript) ~= "function" then
            return false
        end
        watched[frame] = true
        frame:HookScript("OnShow", onChanged)
        frame:HookScript("OnHide", onChanged)
        return true
    end

    Watch(ContainerFrameCombinedBags)
    local bagFrames = GetBlizzardBagFrames()
    if bagFrames then
        for _, frame in pairs(bagFrames) do
            Watch(frame)
        end
    end

    local _, bagnonFrames = ReadBagnonInventory()
    if bagnonFrames then
        Watch(GetBagnonInventoryFrame(bagnonFrames))
        -- Bagnon creates its inventory window during the first Show call.
        HookIfAvailable(bagnonFrames, "Show", function(_, id)
            if id == "inventory" and Watch(GetBagnonInventoryFrame(bagnonFrames)) then
                onChanged()
            end
        end)
    end

    Watch(GetBaganatorBackpack())
    if IsBaganatorLoaded() and type(UISpecialFrames) == "table" then
        for _, name in pairs(UISpecialFrames) do
            if IsBaganatorBackpackName(name) then
                Watch(_G[name])
            end
        end
    end
end
