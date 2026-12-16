local _, addon = ...

-- Shared helpers for reading values from WoW. Every other file goes through them, so a
-- value the game restricts is treated as "unknown" instead of raising an error.

--[[ Restricted values ]]--
-- WoW can hand add-ons "secret" values that may be stored and passed on but not compared,
-- used in arithmetic, or tested as a condition. Frames owned by the game can also be
-- forbidden to add-ons.

-- True when the value can be compared and used normally.
function addon.IsReadable(value)
    return not issecretvalue or not issecretvalue(value)
end

-- Calls a getter and returns its first result, or nil when the getter is missing,
-- raises an error, or returns a restricted value.
function addon.ReadValue(getter, ...)
    if type(getter) ~= "function" then
        return
    end

    local ok, value = pcall(getter, ...)
    if ok and addon.IsReadable(value) then
        return value
    end
end

-- True for a frame the add-on may inspect: a readable widget that is not forbidden.
function addon.CanReadFrame(frame)
    if not addon.IsReadable(frame) or (type(frame) ~= "table" and type(frame) ~= "userdata") then
        return false
    end
    return type(frame.IsForbidden) ~= "function" or addon.ReadValue(frame.IsForbidden, frame) == false
end

--[[ Native bag bar ]]--

-- Returns Blizzard's backpack while it is a direct child of the native bag bar.
function addon.GetBlizzardBackpack()
    local backpack, bagBar = MainMenuBarBackpackButton, BagsBar
    if addon.CanReadFrame(backpack) and addon.CanReadFrame(bagBar)
        and addon.ReadValue(backpack.GetParent, backpack) == bagBar then
        return backpack
    end
end

--[[ Optional game APIs ]]--

-- True when WoW reports the add-on as loaded.
function addon.IsAddOnLoaded(name)
    return type(C_AddOns) == "table" and type(C_AddOns.IsAddOnLoaded) == "function"
        and C_AddOns.IsAddOnLoaded(name) == true
end

-- Runs callback after the named method, but only when the frame and method exist in this client.
function addon.HookIfAvailable(frame, method, callback)
    if frame and type(frame[method]) == "function" then
        hooksecurefunc(frame, method, callback)
    end
end
