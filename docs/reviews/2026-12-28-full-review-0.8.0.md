# UI Patches by Expand 0.8.0: full code review

Date: 2026-12-28. Commit `9928129`. MO2 profile: `Claude Test`; also read against base GAMMA (`gamma-main`), `gamma-dev2`
(SortingPlus, Anti-Closing and Item UI Improvements only) and plain Anomaly 1.5.3. No game run.
Method: one line-by-line reader and one event reader over all 13 scripts, then one reader who tried to disprove the 21 merged
suspicions. Configs, texts, textures and installer paths were checked by script.

**Status (0.8.1, 2026-12-28):** 1-7 fixed, each with an offline test that failed before (the label and maximum of 7: plain facts). 8-12 and the
rare list: known limits. 1, 3 and 5 also played in game (run `20261228-005152`, `fixes` PASS); 2, 4, 6, 7 offline only.

**Verdict: fix, then check.** No crash, save damage or lost item found. Two Medium findings, the rest Low.
How shown: *reproduced* = an offline probe failed; *source* = a plain fact in the source; *read* = by reading only, so "likely".

## Medium

### 1. A wearable slot stays lit after the cursor leaves (with SortingPlus, part of GAMMA) - FIXED in 0.8.1, reproduced
`ui_wearable_slots.script:613-652`
- **Trigger:** hover a wearable device in the backpack, move the cursor away.
- **Consequence:** its slot stays lit until something else is highlighted; several can be lit at once. Not seen in game yet.
- **Evidence:** SortingPlus makes `UnHighlight_All` do nothing unless `highlight_set` is true (`zzz_rax_sortingplus_mcm.script:655-668`,
  same in `dev2`). Only `UIInventory:Highlight` sets it; we light the cell directly.
- **Fix:** set `gui.highlight_set = true` after lighting, in `light_cell` and at `ui_mag_slots.script:596`.
- **Other place (rare, read):** the mag strip, when the cursor goes straight to a mag with the same cell number in another container.

### 2. Magazine icons too large in plain Anomaly - FIXED in 0.8.1, reproduced
`ui_mag_slots.script:349-351`
- **Trigger:** Mags Redux without Item UI Improvements and without the HD icons framework; two rows of slots, or a mag 3 cells high.
  Not in GAMMA, which has Item UI Improvements.
- **Consequence:** the icon leaves its slot: 82 units high instead of 58.5 (two rows), 123 instead of 80 (3 high).
- **Evidence:** a cell copies `grid_size` only when it is made (`utils_ui.script:506, 544`).
- **Fix:** `ci.grid_size = cc.grid_size` before filling the cell. The fake in `mag_slots_test.lua:33` hides this: correct it too.

## Low

| # | Place | Trigger -> consequence | Shown | Smallest fix |
|---|---|---|---|---|
| 3 (fixed 0.8.1) | `bhs_use_preview.script:162-182, 254-257, 43-56` | No health preview until the cursor leaves and returns: after using one of a stack; when going straight to the same cell number of another container; after the health display is rebuilt | reproduced | `check_hover` follows the item under the cursor |
| 4 (fixed 0.8.1) | `ui_mag_slots.script:682` | Shift+click on a strip mag unloads it during a trade; the mags mod doesn't allow that | read | not in mode `trade` |
| 5 (fixed 0.8.1) | `ui_wearable_slots.script:599` | Two or more of the same wearable stacked, double-click in the item picker: a glowstick goes to the detector slot, a Promin is not put on | source | `Picker_Ownership`, as in `drag_drop` |
| 6 (fixed 0.8.1) | `ui_mag_slots.script:125` | `thrown_out` is kept too long: option off and on again; another save with `-keep_lua`; a mag put back and taken out by hand. Old mags go back into the loadout | reproduced | clear it in those three places |
| 7 (fixed 0.8.1) | `ui_patches_mcm.script:71`, `pharma_tolerance_display.script:344` | "Show dot from tolerance level" means "above"; at 100 no dot can appear | source | label "above", maximum 99 |
| 8 (known limit) | `ui_mag_slots.script:665`, `ui_wearable_slots.script:711` | Right-click on a strip mag or worn device lacks SortingPlus's favourite / junk and other mods' added entries | read | add our two bags to those lists on `GUI_on_show` |
| 9 (known limit) | `ui_mag_slots.script:670-700`, `ui_wearable_slots.script:717-731` | With Inventory Anti-Closing, mags and devices can still be moved during an item animation | read | stop when `game.only_movekeys_allowed()` |
| 10 (known limit) | `pharma_tolerance_display.script:42` | Effect stacking off, tolerance left on: lines and dots show a tolerance that shortens nothing | source | check both options, as the health preview does |
| 11 (known limit) | `ui_mag_slots.script:390, 440` | D.O.G.M.A. only: its drop key held on a belt mag carrier leaves an old icon in the strip | reproduced | store the signature only for what was drawn |
| 12 (known limit) | `pharma_tolerance_display.script`, `find_head` | D.O.G.M.A. only: tooltips made from an item type can have the tolerance line at the end instead of in the list | read | search past its header |

Rare, no fix proposed or a small one (all read):
- `ui_mag_slots.script:58`: an icon override without a scale; no such magazine section exists today.
- `ui_wearable_slots.script:118`: a queued take-off removes a device swapped in meanwhile (it only goes to the backpack).
- `ui_wearable_slots.script:98, 128`: a queued action whose item is gone does nothing, without a message.
- `modxml_uip_message_bg.script:124`: a message before the first update has no background.
- `modxml_uip_message_bg.script:87`: if another mod changes the message list, gaps grow by 5 units.

## Decisions

- **Suit change with mag carriers on the belt:** the game puts the carriers into the backpack when a suit is changed. Their mags drop out
  and stay out after the carriers are put back. This follows the decision "what does not fit the new suit is forgotten", but
  the comment at `ui_mag_slots.script:178` ("taken off on purpose") is not true here. Keep it, or remember those mags?

## Disproved or intended

- Weapon condition bars move wrongly after a layout switch: wrong, their place comes from the XML.
- Suit change by drag and by double-click differ: wrong, same order in the engine.
- No fade for a travel without the game's own delay: intended, there is no frozen frame to hide.
- Tolerance lines missing or doubled in tooltips: wrong for all hooks that could be read.

## Open

- `ui_item.script` of G.A.M.M.A. Guns Have No Condition was not readable. Test: hover a medicine with tolerance; one line inside the
  property list is right.

## Checks

Offline tests: 7 files, 0 failed. `mod-check`: 0 errors, 2 warnings (`key_state`, an engine function). Installer: every listed file
exists. Texts: the same 56 ids in both languages. No texture leaves its file.

## Not covered

The game itself; the installer in MO2; 16:10 and 21:9 numbers; the installed `wd_customize.script` (not readable); the newest engine.
