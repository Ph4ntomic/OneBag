<p align="center">
  <img src="assets/Ph4ntomicQoL.png" width="200" height="200" alt="Ph4ntomic OneBag-Logo">
</p>

<h1 align="center">OneBag by Ph4ntomic</h1>

<p align="center">
  <img src="https://img.shields.io/badge/Discord-ph4ntomic__-5865F2?logo=discord&amp;logoColor=white" alt="Discord: ph4ntomic_">
  <a href="https://ph4ntomic.de/"><img src="https://img.shields.io/badge/Website-ph4ntomic.de-24292F" alt="Website: ph4ntomic.de"></a>
  <a href="https://www.curseforge.com/wow/addons/onebag-"><img src="https://img.shields.io/badge/CurseForge-OneBag-B84425?logo=curseforge&amp;logoColor=white" alt="OneBag auf CurseForge"></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.2.36-316548" alt="Version 0.2.36">
  <img src="https://img.shields.io/badge/WoW-Forever-785523" alt="World of Warcraft Forever">
  <a href="addons/Ph4ntomicBags/LICENSE"><img src="https://img.shields.io/badge/license-MIT-3E5F6A" alt="MIT-Lizenz"></a>
  <a href="https://github.com/Ph4ntomic/OneBag-Fresh/releases/latest/download/Ph4ntomicBags.zip"><img src="https://img.shields.io/badge/GitHub-ZIP%20laden-316548?logo=github&amp;logoColor=white" alt="ZIP von GitHub laden"></a>
</p>

<p align="center">
  <a href="README.md" lang="en">English</a> · <strong>Deutsch</strong><br>
  <img src="assets/brand-accent.svg" width="96" height="1" alt="">
</p>

OneBag aus dem **Ph4ntomicQoL**-Paket reduziert die Taschenleiste in **World of Warcraft Forever** auf einen Rucksack-Button und schafft mehr Platz fürs Spiel. Der Farbrand zeigt auf einen Blick, wie viel Platz noch frei ist. Mit Auto-hide erscheint der Rucksack beim Darüberfahren mit der Maus oder wenn du deine Taschen per gewohntem Tastenkürzel öffnest.

[OneBag installieren](#installation) · [Funktionen](#funktionen) · [Einstellungen](#einstellungen) · [Entwicklung](#entwicklung)

## Installation

Installiere OneBag über die CurseForge-App. Die Details findest du auf der [OneBag-Projektseite](https://www.curseforge.com/wow/addons/onebag-).

**Manuelle Installation**

1. Lade [`Ph4ntomicBags.zip`](https://github.com/Ph4ntomic/OneBag-Fresh/releases/latest/download/Ph4ntomicBags.zip) von GitHub herunter.
2. Entpacke die ZIP-Datei in den Ordner `_forever_/Interface/AddOns/` deiner WoW-Installation. Der Ordner `Ph4ntomicBags` liegt dann direkt unter `AddOns`.
3. Aktiviere **Ph4ntomic OneBag Button for Forever** in der Add-on-Liste des Spiels.

## Funktionen

- Aktiviere **Show Free Bag Space**, um die genaue Zahl freier Plätze neben dem Rucksack zu sehen.
- Passe die Grenzen für Grün, Gelb und Rot an und probiere sie in der Vorschau aus.
- Verschiebe die Zahl über Ausrichtung und Richtung der Taschenleiste unter **Edit Mode → Bags**. Im Bearbeitungsmodus bleibt der Rucksack sichtbar.

Die Statusfarben folgen den Taschenupdates von WoW. Auto-hide reagiert auf Maus und Inventarfenster. Eine Prüfung alle **5 Sekunden** greift bei Änderungen ohne Ereignis.

### Vorher und nachher

<p align="center">
  <img src="assets/onebag-comparison.png" width="768" alt="Blizzards Taschenleiste mit sieben Buttons und 27 freien Plätzen wird zu einem OneBag-Rucksack. Der Zähler wechselt zwischen 32 freien Plätzen in Grün, 19 in Gelb und 13 in Rot.">
</p>

### Einstellungen

Gib `/onebag` im Chat ein oder öffne **Options → AddOns → Ph4ntomic QoL → OneBag Button**.

Die Standardfarben richten sich nach dem Anteil freier Taschenplätze.

- **Grün** ab 50 %
- **Gelb** über 25 % und unter 50 %
- **Rot** bis einschließlich 25 %

Du kannst beide Grenzen ändern oder die Statusfarben ausschalten. **Auto-hide backpack display** ist standardmäßig aus.

### Kompatibilität

- Wenn du **Blizzards Inventar** nutzt, aktiviert OneBag **Combine Bags** beim Einloggen oder nach `/reload`.
- Wenn **Bagnon** oder **Baganator** dein Inventar verwaltet, öffnet der Rucksack die dort eingestellte Ansicht.

OneBag gestaltet den Rucksack auf Blizzards Taschenleiste. Wenn ein anderes Add-on den Rucksack auf seine eigene Leiste verschiebt, steuert es das Layout.

## Entwicklung

[Architektur](docs/architecture.de.md) · [Lua-Quellcode](addons/Ph4ntomicBags/src/)

### VS Code

- Syntaxfarben für `.toc`-Dateien bietet [WoW TOC](https://marketplace.visualstudio.com/items?itemName=stanzilla.vscode-wow-toc).
- `.tga`-Texturen siehst du als Bild mit [Xarmina TGA Viewer](https://marketplace.visualstudio.com/items?itemName=Xarmina.tga-preview).

### Autor

<p>
  <a href="https://github.com/Ph4ntomic"><img src="assets/author-portrait.png" width="144" height="144" alt=""><br><strong>Ph4ntomic</strong></a>
</p>

### Lizenz

OneBag steht unter der [MIT-Lizenz](addons/Ph4ntomicBags/LICENSE).
