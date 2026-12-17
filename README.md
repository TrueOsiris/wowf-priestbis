# PriestBiS

![PriestBiS logo featuring the Priest Tier 2 Halo of Transcendence](img/priestbis-logo.png)

**Addon v1.2.22 · WoW Forever 1.60.1 and 1.60.2 · Holy and Shadow Priest**

PriestBiS brings the [Timmer.ninja WoW Forever builds](https://www.timmer.ninja/wow-forever-1.60.1/) into the game. It shows the top 20 items per slot for Holy and Shadow in Raid and Dungeon view, filters out profession-locked gear you can't use, and compares each candidate with the best item you already own for that slot.

[Download the latest release](https://github.com/TrueOsiris/wowf-priestbis/releases/latest) · [Browse the source rankings](https://www.timmer.ninja/wow-forever-1.60.1/) · [Patch notes](PATCHNOTES.md)

## Table of contents

- [Screenshots](#screenshots)
- [Builds](#builds)
- [Installation](#installation)
- [In-game controls](#in-game-controls)
- [How rankings work](#how-rankings-work)
- [Development setup](#development-setup)
- [Regenerating ranking data](#regenerating-ranking-data)
- [Testing and releases](#testing-and-releases)

## Screenshots

**Rankings and item tooltips**

![PriestBiS rankings window showing Holy Raid headgear, comparisons against owned gear, and an item tooltip with a Holy rank](img/priestbis.png)

**Addon options**

![PriestBiS options for choosing visible specs, stat-weight presets, and Titan Panel alignment](img/priestbis-options.png)

## Builds

| Specialization | Raid rankings | Dungeon rankings |
| --- | --- | --- |
| **Holy** | [Holy Raid](https://www.timmer.ninja/wow-forever-1.60.1/bis-holypriest-raid.php) | [Holy Dungeons](https://www.timmer.ninja/wow-forever-1.60.1/bis-holypriest-dungeon.php) |
| **Shadow** | [Shadow Raid](https://www.timmer.ninja/wow-forever-1.60.1/bis-shadowpriest-raid.php) | [Shadow Dungeons](https://www.timmer.ninja/wow-forever-1.60.1/bis-shadowpriest-dungeon.php) |

## Installation

- **Manual install:** Download `PriestBiS-x.y.z-curse.zip` from [GitHub Releases](https://github.com/TrueOsiris/wowf-priestbis/releases) and extract it into `_forever_\Interface\AddOns`. The result should be `PriestBiS\PriestBiS.toc`, without an extra enclosing folder.
- **WowUp:** The release provides `PriestBiS-vx.y.z-wowup-forever.zip` and `release.json` for the WowUp feed.

## In-game controls

| Action | Where to find it |
| --- | --- |
| Open the rankings | Left-click the minimap shield or the Titan Panel entry, or type `/priestbis`. |
| Link an item in chat | Open chat, then Shift-click anywhere on the item's row to insert its link. |
| Show Holy, Shadow, or both | Right-click either launcher or open **Options → AddOns → PriestBiS**. This setting also filters tooltip ranks. |
| Change stat weights | Use the same options page to select **Osiris** (default), **Wowhead**, **Pawn**, **WowTBC**, or **Icy Veins**. |
| Switch content mode | Select **Raid** (default) or **Dungeon** in the ranking window. Tooltip ranks and owned-item comparisons follow the saved mode. |
| Move the Titan launcher | Add **PriestBiS** under Titan Panel's **General** category, then set **Align right in Titan Panel** in the addon's options. |
| Manage the minimap shield with SexyMap | Use SexyMap's **Buttons** settings. |

Pick a specialization and equipment slot, then scroll through the top 20. Hover a row to see the item tooltip. Ranked items also show their ranks for the selected mode in regular item tooltips, including equipped gear on the character sheet.

## How rankings work

<details open>
<summary><strong>Stat weights and professions</strong></summary>

The selected preset drives the ranking window, tooltip ranks, and owned-item comparisons for both specs. Choose the same preset and profession filters on the website to compare results. The presets use different sources and methods:

| Preset | Source and method |
| --- | --- |
| **Osiris** | Custom weights published on the [Timmer.ninja Holy and Shadow Raid and Dungeon builds](https://www.timmer.ninja/wow-forever-1.60.1/). |
| **Pawn** | [Pawn's WoW Forever weights](https://www.curseforge.com/wow/addons/pawn). Dungeon weights are adjusted from the Raid scale for dungeon content. |
| **Wowhead** | Approximation of the [Holy](https://www.wowhead.com/forever/guide/classes/priest/holy/stat-priority-pve-healer) and [Shadow](https://www.wowhead.com/forever/guide/classes/priest/shadow/stat-priority-pve-dps) Forever stat priorities. Wowhead gives priority order, not numeric weights. |
| **WowTBC** | Estimates based on same-slot item comparisons in [Holy](https://wowtbc.gg/warcraftforever/bis-list/holy-priest/) and [Shadow](https://wowtbc.gg/warcraftforever/bis-list/shadow-priest/) Forever BiS lists. The site does not publish numeric weights. |
| **Icy Veins** | Estimates based on the [Holy](https://www.icy-veins.com/wow-forever/holy-priest-healer-pve-stat-priority) and [Shadow](https://www.icy-veins.com/wow-forever/shadow-priest-ranged-dps-pve-stat-priority) Forever stat priorities. Icy Veins gives priority order, not numeric weights. |

For the **Osiris** preset, Spell Pierce contributes **0.2 score points per 1% for Shadow** and **0 for Holy** in both Raid and Dungeon. Other presets retain their source-specific Shadow weights: Pawn **0.08**, Wowhead **0.6**, WowTBC **0**, and Icy Veins **0.55** per 1%. Holy Spell Pierce remains **0** for every preset. Custom weights remain editable.

The addon detects learned professions automatically. It checks profession membership, not skill level or specialization. Shadow rankings omit pure healer gear.

</details>

<details open>
<summary><strong>What the comparison percentage means</strong></summary>

The right column compares each item with the highest-scoring item you already own for that specialization and slot. Equipped gear and carried bags count; the bank does not. The baseline is named above the list and may be outside the top 20.

| Result | Meaning |
| --- | --- |
| Green `+%` | Higher weighted score than your best owned item |
| Red `-%` | Lower weighted score than your best owned item |
| `0.0%` | A tie at the displayed precision |
| `N/A` | No positively scored owned item to compare against |

Rings and trinkets use the best owned item of their type, not the weaker equipped one. Weapon categories are compared separately. These percentages describe weighted gear scores, not predicted DPS or healing gains.

</details>

<details>
<summary><strong>Five-piece set assumptions</strong></summary>

The rankings assume five pieces of **Vestments of Conviction** for Holy or **Raiments of Conviction** for Shadow. Each matching piece gets one fifth of the scorable set stats active at five pieces. Cooldown reductions are not scored. The addon ranks individual slots; it does not optimize a full outfit or import browser preferences, custom weights, or enchants.

</details>

## Development setup

Clone this repository into `_forever_\Interface\AddOns\PriestBiS-dev`. From that checkout, generate the ignored development TOC with PowerShell:

```powershell
.\.github\new-dev-toc.ps1
```

Re-run this command after changing [PriestBiS.toc](PriestBiS.toc). You can enable the development and release copies together: the dev copy has separate settings, icons, an AddOns category, and `/priestbisdev`. If both are enabled, only the release copy adds ranks to item tooltips.

| File | Role |
| --- | --- |
| [PriestBiS.lua](PriestBiS.lua) | In-game window, launchers, settings, inventory scanning, and tooltip integration |
| [Rankings.lua](Rankings.lua) | Profession-filtered rankings, item rank lookup, and best-owned comparison selection |
| [Data.lua](Data.lua) | Generated Raid and Dungeon ranking candidates and owned-item score data |
| [PriestBiS.toc](PriestBiS.toc) | Canonical install manifest and release version |
| [tests/PriestBiS.spec.lua](tests/PriestBiS.spec.lua) | Lua 5.1 regression tests with mocked WoW APIs |

## Regenerating ranking data

The addon ships with its data and does not contact the website in game. Do not edit [Data.lua](Data.lua) by hand. The exporter lives in the separate `timmer-bis-builder` workspace, not in this checkout. After refreshing the website catalog, run these Node.js commands from the WoW workspace root:

```powershell
node timmer-bis-builder\export-priest-addon.cjs
node timmer-bis-builder\export-priest-addon.cjs --check
```

The exporter uses the website's scoring logic and verifies the Raid and Dungeon top 20 for both specs, every bundled preset, and every relevant profession combination.

## Testing and releases

Run the regression suite with Lua 5.1 from the addon checkout:

```powershell
lua tests\PriestBiS.spec.lua
```

To build the release archives locally, use PowerShell with a fresh output directory:

```powershell
.\.github\package.ps1 -OutputDirectory (Join-Path $env:TEMP "priestbis-release")
```

Increment only the patch number on every addon change unless a different version is requested (`1.2.22` → `1.2.23`). Update [PriestBiS.toc](PriestBiS.toc) and the version at the top of this README, then regenerate the development TOC. Add the change at the top of [PATCHNOTES.md](PATCHNOTES.md), under a heading for the new version.

The [GitHub Actions workflow](.github/workflows/release.yml) builds both ZIPs on `main`, tests the unpacked addon, and publishes the assets if that version does not already have a release. The canonical TOC version supplies both ZIP filenames, `release.json`, and the release tag. Both ZIPs install the `PriestBiS` folder. Upload the CurseForge ZIP to CurseForge manually.
