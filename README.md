<p align="center">
  <img src="assets/Ph4ntomicQoL.png" width="200" height="200" alt="Ph4ntomic OneBag logo">
</p>

<h1 align="center">OneBag by Ph4ntomic</h1>

<p align="center">
  <img src="https://img.shields.io/badge/Discord-ph4ntomic__-5865F2?logo=discord&amp;logoColor=white" alt="Discord: ph4ntomic_">
  <a href="https://ph4ntomic.de/"><img src="https://img.shields.io/badge/Website-ph4ntomic.de-24292F" alt="Website: ph4ntomic.de"></a>
  <a href="https://www.curseforge.com/wow/addons/onebag-"><img src="https://img.shields.io/badge/CurseForge-OneBag-B84425?logo=curseforge&amp;logoColor=white" alt="OneBag on CurseForge"></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-0.2.36-316548" alt="Version 0.2.36">
  <img src="https://img.shields.io/badge/WoW-Forever-785523" alt="World of Warcraft Forever">
  <a href="addons/Ph4ntomicBags/LICENSE"><img src="https://img.shields.io/badge/license-MIT-3E5F6A" alt="MIT license"></a>
  <a href="https://github.com/Ph4ntomic/OneBag-Fresh/releases/latest/download/Ph4ntomicBags.zip"><img src="https://img.shields.io/badge/GitHub-Download%20ZIP-316548?logo=github&amp;logoColor=white" alt="Download ZIP from GitHub"></a>
</p>

<p align="center">
  <strong>English</strong> · <a href="README.de.md" lang="de">Deutsch</a><br>
  <img src="assets/brand-accent.svg" width="96" height="1" alt="">
</p>

OneBag from the **Ph4ntomicQoL** pack reduces the bag bar in **World of Warcraft Forever** to one backpack button, leaving more room for the game. Its color-coded border shows free bag space at a glance. With Auto-hide enabled, the backpack appears on hover or when you open your bags with your usual keybind.

[Install OneBag](#installation) · [Features](#features) · [Settings](#settings) · [Development](#development)

## Installation

Install OneBag through the CurseForge app or visit the [OneBag project page](https://www.curseforge.com/wow/addons/onebag-).

**Manual installation**

1. Download [`Ph4ntomicBags.zip`](https://github.com/Ph4ntomic/OneBag-Fresh/releases/latest/download/Ph4ntomicBags.zip) from GitHub.
2. Extract the ZIP into your WoW installation's `_forever_/Interface/AddOns/` folder. The `Ph4ntomicBags` folder should sit directly inside `AddOns`.
3. Enable **Ph4ntomic OneBag Button for Forever** in the game's AddOns list.

## Features

- Enable **Show Free Bag Space** for the exact number of free slots next to the backpack.
- Adjust the green, yellow, and red thresholds and try them in the preview.
- Move the count using the bag bar's orientation and direction in **Edit Mode → Bags**. The backpack stays visible in Edit Mode.

WoW's bag updates refresh the status colors. Auto-hide responds to hover and inventory window changes, with a **5-second fallback** for changes without an event.

### Before and after

<p align="center">
  <img src="assets/onebag-comparison.png" width="768" alt="The seven-button Blizzard bag bar with 27 free slots becomes a single OneBag backpack. Its count cycles through 32 free slots in green, 19 in yellow, and 13 in red.">
</p>

### Settings

Type `/onebag` in chat, or open **Options → AddOns → Ph4ntomic QoL → OneBag Button**.

The default colors follow the percentage of free bag slots.

- **Green** at 50% or above
- **Yellow** above 25% and below 50%
- **Red** at 25% or below

You can change both thresholds or turn off status colors. **Auto-hide backpack display** is off by default.

### Compatibility

- With **Blizzard's built-in inventory**, OneBag enables **Combine Bags** at login or after `/reload`.
- When **Bagnon** or **Baganator** manages your inventory, the backpack opens that add-on's configured view.

OneBag styles the backpack on Blizzard's bag bar. If another add-on moves the backpack to its own bar, that add-on controls the layout.

## Development

[Architecture](docs/architecture.md) · [Lua source code](addons/Ph4ntomicBags/src/)

### VS Code

- For syntax highlighting in `.toc` files, use [WoW TOC](https://marketplace.visualstudio.com/items?itemName=stanzilla.vscode-wow-toc).
- To view `.tga` textures in the editor, use [Xarmina TGA Viewer](https://marketplace.visualstudio.com/items?itemName=Xarmina.tga-preview).

### Author

<p>
  <a href="https://github.com/Ph4ntomic"><img src="assets/author-portrait.png" width="144" height="144" alt=""><br><strong>Ph4ntomic</strong></a>
</p>

### License

OneBag is released under the [MIT License](addons/Ph4ntomicBags/LICENSE).
