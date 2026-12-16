# OneBag im Code

[English](architecture.md) · [Projekt-README](../README.de.md)

OneBag behält Blizzards Rucksack-Button samt Klick und Tastenkürzel. Das Add-on verkleinert die Leiste, färbt den Rahmen nach freien Plätzen und blendet den Button auf Wunsch aus.

## Die richtige Datei finden

| Was du ändern willst | Wo du anfängst |
| --- | --- |
| Start, Taschenleiste, Zählerposition oder Standardgrenzen | [Ph4ntomicBags.lua](../addons/Ph4ntomicBags/src/Ph4ntomicBags.lua) |
| Farbtöne, Rahmen oder Schrift | [Appearance.lua](../addons/Ph4ntomicBags/src/Appearance.lua) |
| Sichtbarkeit und 5-Sekunden-Timer | [AutoHide.lua](../addons/Ph4ntomicBags/src/AutoHide.lua) |
| Erkennung von Blizzard-Taschen, Bagnon und Baganator | [Inventory.lua](../addons/Ph4ntomicBags/src/Inventory.lua) |
| Einstellungen und Vorschau unter `/onebag` | [Settings.lua](../addons/Ph4ntomicBags/src/Settings.lua) · [SettingsWidgets.lua](../addons/Ph4ntomicBags/src/SettingsWidgets.lua) |

## Was im Spiel passiert

### Beim Einloggen

`PLAYER_LOGIN` lädt die Werte aus `Ph4ntomicBagsDB` und stellt sie dem Einstellungsfenster bereit. [Ph4ntomicBags.lua](../addons/Ph4ntomicBags/src/Ph4ntomicBags.lua)

```lua
LoadSettings()
addon.CreateSettingsPanel(UpdateFreeSlotsColor)
```

Die Leiste wird beim ersten Betreten der Welt eingerichtet, nachdem andere Add-ons den Button platzieren konnten. Ist der Charakter im Kampf, wartet OneBag mit Layoutänderungen auf `PLAYER_REGEN_ENABLED`.

### Wenn sich die freien Plätze ändern

Nach Blizzards Zählerupdate berechnet OneBag den freien Anteil aus Kapazität und freien Plätzen der regulären Taschen. [Ph4ntomicBags.lua](../addons/Ph4ntomicBags/src/Ph4ntomicBags.lua)

```lua
if totalSlots > 0 then
    return freeSlots * 100 / totalSlots
end
```

`Appearance.lua` wählt anhand der Grenzen die Farbe für Rahmen und Zahl. Bei 16 von 32 freien Plätzen ergibt die Rechnung 50 %, mit den Standardgrenzen also Grün.

### Wenn Auto-hide den Rucksack einblendet

Bei aktivem Auto-hide prüfen Maus- und Fensterereignisse, ob der Rucksack sichtbar sein soll. [AutoHide.lua](../addons/Ph4ntomicBags/src/AutoHide.lua)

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

Öffnet das Tastenkürzel ein überwachtes Inventarfenster, löst es dieselbe Prüfung aus. `IsInventoryOpen()` prüft dafür die Fenster von Blizzard, Bagnon und Baganator. Blizzards kombiniertes Fenster hat einen eigenen Frame. [Inventory.lua](../addons/Ph4ntomicBags/src/Inventory.lua)

Die Zusatzprüfung alle fünf Sekunden betrifft die Sichtbarkeit. Wenn Auto-hide ausgeschaltet wird oder der Button Blizzards Leiste verlässt, stellt OneBag die zuvor selbst geänderte Deckkraft wieder her und stoppt den Timer.

## Beim nächsten Update

1. Prüfe `Interface` für den Forever-Client und setze `Version` für das Release. [Forever-TOC](../addons/Ph4ntomicBags/Ph4ntomicBags_Forever.toc)
2. Führe die Lua-Tests mit nachgebildeten WoW-APIs aus. Prüfe im Spiel den Tastendruck, das Einblenden per Maus und die Farbe nach einer Änderung der freien Plätze.
3. Gleiche geänderte Code-Ausschnitte in beiden Sprachen ab. Der Python-Build erstellt die ZIP samt zusätzlicher TOC für CurseForge. Der Git-Tag folgt der Add-on-Version. [Releases](https://github.com/Ph4ntomic/OneBag-Fresh/releases)
