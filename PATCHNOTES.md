# PriestBiS patch notes

Newest version first. Rankings come from the [Timmer.ninja WoW Forever builds](https://www.timmer.ninja/wow-forever-1.60.1/).

## 1.2.23

- Item stats now match what the game shows. WoW Forever changed some items after release, and the item websites still listed the old numbers. Among the corrections: Premier Grand Marshal's Tome of Restoration (and the High Warlord's Tome of Mending) is +12 Stamina, Intellect and Spirit with +18 healing, not 13 with +28. The other Premier tomes, Premier Mooncloth and Voidcloth pieces, Vestments and Raiments of Conviction, Gloves of Flourishing Grace, Nighthunt Signet and about 20 more items were also corrected, and the rankings were updated to match.
- Spell power on caster weapons now matches the game too. The game works it out from item level, which WoW Forever raised on several weapons. Premier Grand Marshal's Warhammer and High Warlord's Battle Mace are +180 healing and +60 damage, not 176 and 58. The Premier staves, mageblade and spellblade are +96, Soulrip Staff and Astralthorn Dagger are +98, and Fang of the Forlorn is 184 healing and 61 damage.
- Removed an NPC-only staff (Monster - Staff, Lord Valthalak) that players can't get.
- The lists now contain only WoW Forever items. Items that only the item websites list, with no trace in Forever's own data, are gone. These include Blood Ruby Pendant, Tome of Devouring Shadows, Season of Discovery leftovers and unused placeholder items.
- Included WoW Forever's item changes of the last few days. Armor, weapon damage and on-equip bonuses now match the patched items, for example Robes and Garb of Conviction at 110 armor and Astralthorn Dagger's bonus against Elementals at 28. Frozen Shoulderpads is +22 Intellect, not 10. Nighthunt Signet no longer lists Spell Penetration. The top 10 lists didn't change.

## 1.2.22

- Shift-click any item in the rankings to insert its link into an open chat message.

## 1.2.21

- The addon is now marked for both WoW Forever 1.60.1 and 1.60.2, so the game won't flag it as out of date after the update. Rankings still come from the 1.60.1 builds, because Timmer.ninja has no 1.60.2 rankings yet.

## 1.2.20

- Added the PriestBiS logo to the beginning of the README.

## 1.2.19

- README now explains each stat-weight preset's source and methodology.
- Added screenshots of the rankings window and addon options to the README.

## 1.2.18

- Osiris preset: Shadow Spell Pierce now scores **0.2** per 1% instead of 1. Holy stays at 0.
- Rebuilt the Osiris Shadow Raid and Dungeon rankings, tooltip ranks, and owned-item comparisons for the new weight.

## 1.2.17

- Spell Pierce weights for the Pawn (0.08), Wowhead (0.6), WowTBC (0) and Icy Veins (0.55) Shadow presets are back to their source values. Only Osiris uses the custom weight.

## 1.2.16

- Stat weight preset options: **Osiris** (default), **Wowhead**, **Pawn**, **WowTBC**, and an estimated **Icy Veins** preset. The selected preset applies to the ranking window, tooltip ranks, and owned-item comparisons.
- Osiris weights put Nacreous Shell Necklace at #2 for Shadow Raid, the same as the website.
- Spell Pierce now counts toward item scores: 1 point per 1% for Shadow in every preset, and 0 for Holy.
- New **Raid** / **Dungeon** switch in the ranking window. The saved mode also applies to tooltip ranks and owned-item comparisons.
- Tooltips name the active mode, for example `PriestBiS Dungeon (Neck)`.
- `README.txt` was replaced by a development `README.md` with a table of contents and links to the source builds.
- New version scheme: the patch number goes up with every addon change.

## 1.2.1

- The development copy installs from the `PriestBiS-dev` folder as **PriestBiS (Dev)**, with its own saved variables (`PriestBiSDevDB`), window, minimap button and options. It can stay installed alongside the release `PriestBiS` folder.

## 1.2.0

- First release, with Curse and WowUp packages built by GitHub Actions.
- Top 20 Raid items per slot for Holy and Shadow, opened from the minimap shield, Titan Panel, or `/priestbis`.
- Scores count five pieces of Vestments of Conviction (Holy) or Raiments of Conviction (Shadow).
- Items that need a profession you haven't learned are filtered out automatically.
- Item tooltips, including equipped gear, show Holy and Shadow ranks for items in the top 20.
- Each item shows a percentage difference against the best item you own for that slot (equipped or in your bags).
- Options to show Holy, Shadow, or both, and to align the Titan Panel entry to the right.
