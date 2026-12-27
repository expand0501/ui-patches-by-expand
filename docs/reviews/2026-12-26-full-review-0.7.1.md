# UI Patches by Expand 0.7.1: full code review

Date: 2026-12-26. Working tree on top of commit `5c0cab2`, with the fixes from `2026-12-26-review-0.7.1.md` (not committed,
not built). MO2 profile: `Claude Test`. No game run.

Read: all 13 scripts, the installer, both languages, readmes, layouts, texture descriptions and the art tools. Traced where
needed into UI Rework 1.6.3 beta, GAMMA.Mags.Reloaded 1.05, WearableDevices 0.10.2, Quick Action Wheel Overhaul, Body Health
System (G.A.M.M.A. Medications Balance), the Pharmacokinetics patch and the engine baseline.

No crash, item loss or save problem found. One low finding and two trifles; none is a regression of the last fixes.

## Findings

### 1. Low: the worn Promin's tooltip can miss its module lines - FIXED in 0.7.1
`src/gamedata/scripts/ui_wearable_slots.script:635` (`patch_tooltip`)

- **Trigger:** the forearm device is raised while the inventory is open, so Wearable Devices lowers the arm before it applies
  the change (`wd_inspect.run_swap`). The Promin's tooltip is built during that wait.
- **Consequence:** after the change the tooltip still shows the old text: no module lines, or the old bays. It corrects itself
  after any key or mouse button is released, or after another item is hovered.
- **Evidence (verified in source, not seen in game):** our lines are added in `build_desc_footer`; `ui_item.item_description`
  keeps the finished text of the last item (`last_d_id`) and clears it only on `on_key_release`. The engine sends that for
  mouse buttons too, so a change that is applied at once is not affected.
- **Fix:** add the lines around `ui_item.item_description`, outside the cache, as `pharma_tolerance_display` does.
- **Check:** offline test with a caching stub: describe the Promin, wear it, describe it again: the bays are listed.

### 2. Trifle: garbled English hint of the wheel dot level - FIXED in 0.7.1
`src/gamedata/configs/text/eng/ui_st_ui_patches.xml:43`: "(0 = maximum tolerance is 100)" mixes two sentences. The Russian
text is right. Fix: "above this level (maximum = 100)".

### 3. Trifle: `make_background.py` needs a folder that may be gone - FIXED in 0.7.1
`tools/make_background.py`, `write()`: saves into `reports/wearable-slots-mockup` without creating it, unlike the other tools.
`reports/` is generated output that gets pruned. The folder exists today. Dev only. Fix: one `mkdir` line.

## Checked, no bug found

- Suit change: the engine empties slot 7 before it sends the "to backpack" callback, and a direct swap runs as "old suit to
  backpack", then "new suit to slot". So the check without a suit does happen, and "no suit worn" is the right test.
- Restoring mags does not call the loadout check again, and the mags mod's own check has nothing left to throw out.
- UI Rework skips its style update when no option changed: slot places, the split trade grid and the mag strip stay right.
- Quick wheel: every option gets its own cell, so tolerance dots never belong to another item.
- Health preview: same arithmetic as the installed `MedicineUsed`; closing the inventory ends the preview.
- Tolerance: the installed Pharmacokinetics patch still writes the line format we read.
- Every reject reason of Wearable Devices has a message string; the menu icon functions checked there exist.
- Every texture rectangle lies inside its file, no duplicate ids; the cell layouts match the numbers in their tools.

## Tests

Offline: 7 files, 0 failed. `mod-check`: 0 errors, 2 warnings (`key_state`, an engine function), 14 info.

## Not covered

- In game: nothing was run; tests 35-40 are open.
- How the slot art, icons and HD stat icons look, `-keep_lua`, the installer in MO2, 21:9 screens.

## Follow-up, 2026-12-26

All three fixed in the still unbuilt 0.7.1, finding 1 with an offline test. Line numbers above are those before the fixes.
