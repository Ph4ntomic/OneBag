# OneBag code guide

[Deutsch](architecture.de.md) · [Project README](../README.md)

OneBag keeps Blizzard's backpack button, click action and keybind. It shrinks the bag bar, colors the border by free space and can hide the button until needed.

## Find the right file

| What you want to change | Where to start |
| --- | --- |
| Startup, bag bar, counter position or default thresholds | [Ph4ntomicBags.lua](../addons/Ph4ntomicBags/src/Ph4ntomicBags.lua) |
| Color palette, border or text | [Appearance.lua](../addons/Ph4ntomicBags/src/Appearance.lua) |
| Visibility and the five-second timer | [AutoHide.lua](../addons/Ph4ntomicBags/src/AutoHide.lua) |
| Detection of Blizzard bags, Bagnon and Baganator | [Inventory.lua](../addons/Ph4ntomicBags/src/Inventory.lua) |
| Settings and preview under `/onebag` | [Settings.lua](../addons/Ph4ntomicBags/src/Settings.lua) · [SettingsWidgets.lua](../addons/Ph4ntomicBags/src/SettingsWidgets.lua) |

## What happens in game

### At login

`PLAYER_LOGIN` loads values from `Ph4ntomicBagsDB` and makes them available to the settings panel. [Ph4ntomicBags.lua](../addons/Ph4ntomicBags/src/Ph4ntomicBags.lua)

```lua
LoadSettings()
addon.CreateSettingsPanel(UpdateFreeSlotsColor)
```

OneBag sets up the bag bar when the character first enters the world, after other add-ons have had time to place the button. In combat, layout changes wait for `PLAYER_REGEN_ENABLED`.

### When free slots change

After Blizzard updates the counter, OneBag calculates the free percentage using the capacity and free slots of regular bags. [Ph4ntomicBags.lua](../addons/Ph4ntomicBags/src/Ph4ntomicBags.lua)

```lua
if totalSlots > 0 then
    return freeSlots * 100 / totalSlots
end
```

`Appearance.lua` uses the thresholds to choose the color of the border and counter. With 16 of 32 slots free, the result is 50%, which is green with the default thresholds.

### When Auto-hide reveals the backpack

With Auto-hide enabled, mouse and window events trigger a check of whether the button should be visible. [AutoHide.lua](../addons/Ph4ntomicBags/src/AutoHide.lua)

```lua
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
```

Opening a watched bag window with the keybind triggers the same check. `IsInventoryOpen()` checks windows from Blizzard, Bagnon and Baganator. Blizzard's combined bag window has its own frame. [Inventory.lua](../addons/Ph4ntomicBags/src/Inventory.lua)

The five-second fallback rechecks visibility. When Auto-hide is turned off or the button leaves Blizzard's bag bar, OneBag restores any opacity change it made and stops the timer.

## For the next update

1. Check `Interface` for the Forever client and set `Version` for the release. [Forever TOC](../addons/Ph4ntomicBags/Ph4ntomicBags_Forever.toc)
2. Run the Lua tests against simulated WoW APIs. In game, check the keybind, hover to reveal the backpack, and verify the color after changing the number of free slots.
3. Sync any changed snippets in both languages. The Python build produces the ZIP with an extra TOC for CurseForge. The Git tag follows the add-on version. [Releases](https://github.com/Ph4ntomic/OneBag-Fresh/releases)
