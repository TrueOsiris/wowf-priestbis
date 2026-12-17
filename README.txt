PriestBiS for World of Warcraft Forever 1.60.1
============================================

RELEASES

https://github.com/TrueOsiris/wowf-priestbis/releases

Upload PriestBiS-x.y.z-curse.zip to CurseForge, or install it manually.
WowUp uses PriestBiS-vx.y.z-wowup-forever.zip and the release.json asset.
Both ZIPs install the PriestBiS folder with PriestBiS.toc. Bump that TOC's
version before pushing a new release. In the local PriestBiS-dev folder,
run .\.github\new-dev-toc.ps1 to generate the ignored development TOC.
Both copies can be enabled: the dev copy has separate settings, icons,
an AddOns category and /priestbisdev. When both are enabled, only the
release copy adds ranks to item tooltips.
The GitHub workflow builds and tests both ZIPs on main and publishes the
first successful build for each version. CurseForge upload is manual.

Click the minimap shield or type /priestbis to open the rankings.
When SexyMap is enabled, use its Buttons settings to manage the shield.
With Titan Panel enabled, right-click the bar and add PriestBiS from General
if it isn't already shown. Left-click its icon to toggle the same window.
Right-click either launcher, or go to Options > AddOns > PriestBiS, to
choose Holy only, Shadow only, or Both (the default). This filters both
the ranking window and item tooltips. The same page can align the Titan
launcher on the right or left using Titan Panel's saved setting.
Click Holy or Shadow and an equipment slot to see
the raid top 20. Scroll the list to see more entries. Hover a row to view its normal item tooltip. Ranked item
tooltips, including equipped gear on the character sheet, show one Raid line
with the rank for each spec whose top 20 includes the item. A ring can
rank for either finger slot; both use the same list.

The right column shows the weighted-score change versus your highest-scoring
item for the selected spec and slot, counting equipped gear and carried bags
(not the bank). The comparison item is named above the list and may be outside
the top 20. Green +% is higher, red -% is lower, and 0.0% is a tie at the
displayed precision. N/A means there is no positive comparison score.
Rings and trinkets compare against the best owned item of that type, not
against the weaker equipped one. Weapon categories compare separately.

The lists and tooltips use your current character's learned professions.
If it has none, profession-locked gear is hidden. Like the website filter,
this checks profession membership, not skill rank or specialization.

The addon uses only the Timmer.ninja Holy and Shadow Priest Raid BiS pages,
with the Osiris preset for both specs. Select Osiris on the website to compare
ranks; presets saved in your browser do not affect the addon. Shadow omits
pure healer gear. The website's five-piece scoring is
applied for Vestments of Conviction (Holy) and Raiments of Conviction
(Shadow): each matching piece gets one fifth of the scored stats unlocked
at five pieces. The five-piece cooldown reductions are unscored, as on
the website. These are individual slot rankings, not a requirement to wear
five set pieces, and do not use browser custom weights or enchants.

The data is bundled; the addon does not contact the website in game.
After refreshing the website catalog, run from the WoW workspace root:

  node timmer-bis-builder\export-priest-addon.cjs

Add --check to verify that the bundled data is current. The exporter
compares the shortlist against both Raid BiS pages for every
combination of professions that can affect the catalog.

To run the Lua 5.1 addon tests from this folder:

  lua tests\PriestBiS.spec.lua
