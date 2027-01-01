# History

## 2027-01-01: 1.6.0-test1 (body figure, health bar, sign colors)

Expand tried the new HUD in the game through the live link: "looks good". Which cases came up is not recorded. Offline tests pass.
Not played by autotest: suite uiphud (`figure`, `warnings`, `radiation`, `inventory`; the last one has never run).

## 2026-12-28: 1.2.0 (caliber, slot size, light of fitting magazines)

Run 20261228-151156, profile `Claude Test` (UI Rework), save `claude_test`, Quark, live link: `mag_rows` PASS (53). `mag_options`: every slot size
in one row and the caliber in the grid pass, the caliber in the slots is right on the pictures; 9 fails are the test's (the loadout was full, so no fitting
magazine got in). Test corrected, not played again.
Light: Expand's screenshot shows the right slots lit with the gun under the cursor. Blue refused; now the grey of a lit backpack cell, measured on the
pictures (25 to 48 of 255; the game's own light added only 2 on a slot, cause unknown). Not played: the grey picture, two rows at a chosen size, Item UI Improvements.

## 2026-12-28: 1.1.1 (labels inside the slot)

Expand's screenshot: the label boxes lay on the slot's black rim, left and bottom. `fit_labels` stacks them inside it. Offline tests cover narrow slots,
split names and the count switched off. Released at the request of Expand after a look in game (which state of the script that game had loaded is unknown); `mag_rows` (new check `*_labels_inside`) was not played.

## 2026-12-28: 1.1.0 (labels on magazines in slots)

Run 20261228-134902, profile `Claude Test Default UI` (Item UI Improvements), save `claude_test`, Quark, live link: `mag_rows` 43 checks passed, 4 failed.
The pictures show the labels right on real loaded magazines, in one and two rows, and moving along when a magazine leaves. All 4 fails are the test's:
`get_data` gives a copy, so the faked rounds never arrived, and the next magazine moves up into the freed slot. Test corrected, not played again.
Run 20261228-112502 crashed while loading: PDA Expanded (with the Quark fix for `SetPdaBrightness`) was disabled.
Not played: UI Rework, and the count beside a name label with the mod's own count switched off (offline test).

## 2026-12-28: 1.0.3 (empty rows above the backpack items)

Player report with two clips: every sort and tab switch drew the loadout mags and worn devices in the grid, the next refresh took them out,
their rows stayed empty. So the grid was filled with a list that skipped our `ParseInventory` patch; which mod does it is unknown (not
Inventory Lag Fix v4.4.2, by its code). Suspect not checked: Priler's fork of Mags Reloaded. Fix: both scripts filter `Reinit` of the grids too.
Run 20261228-111109, profile `Claude Test Default UI`, save `claude_test`, Quark, live link: `mag_rows` PASS (38, with an unfiltered refill).
Offline tests red without the fix. Not played: UI Rework (same code), the player's mod list.

## 2026-12-28: 1.0.2 (mag strip width in the default inventory)

Confirmed by Expand in the game. Offline tests pass. No autotest run: `mag_rows` now also checks the right edge, not played since that change.

## 2026-12-28: autotest `uiws`, 1.0.1 (empty second row of the mag strip)

Profile `Claude Test` (UI Rework), save `claude_test`, Quark, live link. Run 20261228-012551: `mag_rows` PASS (27: 11, 12, 14 and 15 slots,
faked numbers), `mouse` PASS (37). Not played: the default inventory (same height code); wide magazines in the narrow row (offline test).

## 2026-12-28: autotest `uiws`, default inventory, code of 0.8.1

Run 20261228-005945, profile `Claude Test Default UI` (`Claude Test` without UI Rework, SortingPlus), save `claude_test`, Quark, live link, 1920x1080.
PASS: `basics` (5), `game_layout` (44), `mouse` (37), `fixes` (17). No Lua error from the mod; layout and picker look right on the screenshots.
- Not played there with 0.8.1: `trade`, `loot`, `repair` (passed 2026-12-26 with 0.8.0).

## 2026-12-28: autotest `uiws` (`fixes`, `mouse`), code of 0.8.1

Run 20261228-005152, profile `Claude Test` (UI Rework, SortingPlus), save `claude_test`, Quark, live link. PASS: `fixes` (17), `mouse` (37).
- Proven in game: a wearable slot goes dark off the grid; the health preview is back after using one of a stack without moving the
  cursor; double-click on a stacked Promin in the item picker. Double-click on the watch, on and off, open since 0.8.0, works too.
- Offline only: icon size without Item UI Improvements, Shift+click in trade, forgotten mags, dot level.

## 2026-12-26: autotest `uiws`, 0.8.0 (default inventory, mouse, loot, trade, repair)

Run 20261226-142436, profile `Claude Test without UI rework`, save `claude_test_without_ui_rework`, Quark 1.5.5, live link, 1920x1080.
PASS: `basics` (5), `game_layout` (44), `trade` (26). FAIL: `mouse` (23 passed), `loot` (33), `repair` (24); no Lua error and no log line from the mod.
- All fails are the test's (verified on the screenshots): the save owns a second watch and patch, the new ones lay in a stack (x2) and the
  runner looked for them as a cell of their own. Runner fixed, run again below.
- Passed by cursor and key handler: bracer, Promin, glowstick on by drag, lock without a bracer, module, glowstick side <-> detector slot,
  mag in and out; trade: nothing offered, drag and double-click change nothing.
- Seen: the Russian label of the accessory slot is about 3 px wider than its slot at the panel's right edge (mod, cosmetic; fixed: the slot is now called Patch / its Russian word).

Run 20261226-144757, same setup, with the renamed bracer and patch labels. PASS: `loot` (37), `repair` (26). FAIL: `mouse` (31 passed,
4 failed: watch off by drag, watch off and on by double-click). No Lua error and no log line from the mod.
- Verified on the screenshots: the cursor was away from the place the runner had set, and moved while the runner only waited. Inference:
  the real mouse was moved. The runner now puts the cursor back before it presses; not run in game yet.
- `loot` took the watch off and put it on by drag. Open: double-click on the watch, both ways.
- Both new Russian labels fit their slots.

## 2026-12-26: messages aligned with the health display (0.6.0)

Expand tested 0.6.0 in game (live link) and reported no problem. Offline: unit tests for 4:3, 16:10, 16:9 and 21:9, both
switches off, and an option change without a level. Not tested in game: screens other than Expand's; the updated `uipmsg` suite was not run.

## 2026-12-25: PDA message background, tests 19-21, run automatically

Run `20261225-201214`, suite `uipmsg`, build 0.5.2 (live link; the patch is unchanged since 0.4.0), profile `Claude Test`,
save `claude_test`, Quark 1.5.5, 1920x1080, PDA Expanded live link. 6 scenarios PASS (62 checks), 0 FAIL, 0 UNCLEAR.
No Lua error from the mod; the log's two are GAMMA's (`aaa_sound_object_patch`, `footstep_script`), also in earlier runs.

- Verified by numbers: panel around icon and text, same margins in every layout; messages end at the game's own place
  (x 15, bottom 632); the soft edges of two neighbours overlap by exactly one edge width; strength and switch follow
  without a load; message height is the same with the switch off.
- Verified by eye (`reports/shots-uipmsg`): 10, 30, 80 % and off differ, text is equally bright on all, panel fades with the text.
- Finding (mod, verified): with PDA Expanded's two-row header a short message's panel is as wide as the name row, so a usual
  place name ("in Cordon, south of Rookie Village") sticks out by about 30 units. Long messages are not affected.
- Untested: the plain modded exes (test 20), other resolutions, a really bright background (the view was a shaded roof).

## 2026-12-25: place name fix (0.5.5), offline only

The panel now also covers PDA Expanded's place name row: `pdax_news_header.sender_place(caption)` (new in PDA Expanded 2.14.5)
returns the place, the patch measures it in the caption's font. Unit tests in both mods; no game run. The plain modded
exes can't be tested on Expand's side.

## 2026-12-26: autotest `uiws`, 0.7.0 (wearable slots, all backgrounds)

Profile `Claude Test`, save `claude_test`, Quark, live link. Run 20261226-010607: `basics` PASS (5), `layouts` 84 PASS,
1 FAIL (`worn_side`); no `[UIWS]` line. Screenshots (vertical style 1 and 3, horizontal): frames match the cells, rifle,
pistol, armor icons and bars sit in their slots. Glowstick not put on by the double-click handler (cause unknown: no
`wd_slots.mount` call was logged; also seen in run 20261226-010147). That first run's other fails were runner faults.
Untested: real mouse drag, loot / trade / repair windows, other screen ratios, message align (0.6.0).
Expand, by hand, 2026-12-26: double-click with a bracer on does put the glowstick on.

## 2026-12-29: aligned health display (1.3.0), autotest `uiphud`

Profile `Claude Test` (UI Rework), save `claude_test`, Quark, 1920x1080, live link. Run 20261229-140400: `display` PASS (plate 30 / 80 / 0 %),
`radiation` FAIL: after a load from the running game BHS's and SidHUD's files kept the old layout, because the script engine restarts after
`ui_custom_msgs` was read. Fixed (`is_applied`), offline test added. Run 20261229-140719: `toggle` and `radiation` PASS; seen in the shots: squares
at 20, 60, 95 % from white to red, nothing at 0. The shots showed the frame, plate and PSY line one pixel off (42.9999 rounded down); fixed after the run
(`NUDGE`), offline only. Review before the run: one finding (BHS's text display), fixed with a test.

## 2026-12-29: health warnings, pictures at 2x, same white (1.4.0), autotest `uiphud`

Profile `Claude Test` (UI Rework), save `claude_test`, Quark, 1920x1080, live link, one launch. Runs 20261229-150205 (`warnings` 10 checks,
`radiation` 2) and 20261229-150446 (`display` 6, `toggle` 3): all PASS. Seen in the shots: danger, healing, penalty and hit colors, 3 and 10 squares,
HP and PSY bars both 215,215,215. Review: one finding (`==` on two SidHUD windows raises an error), made to happen offline, fixed with `rawequal`.
Not played: Mag Slots with Priler's fork (not installed; offline tests only), the default interface, 16:10, 4:3, 21:9, 4K.

## 2026-12-29: MCM page in sections, white body figure (1.4.3), autotest `uiphud`

Profile `Claude Test`, save `claude_test`, Quark, 1920x1080, live link. Run 20261229-155530: `mcm` 3 checks, `display` 6, all PASS. Seen in the shots:
four headings, sub-settings hidden and back with their switch, a hint, body figure as white as the bars. After the run only line ends, the version and
one hint changed. Review: no findings. Not seen: the Russian page in game, a page without some patches (offline test only).

## 2026-12-30: limb bars, letters, FPS Counter, loading screen, menu (1.5.0-test3), autotest `uiphud`

Profile `Claude Test` (UI Rework), save `claude_test`, Quark, 1920x1080, live link. Run 20261230-214023 (`-Stay`): `extras` 3 checks, `mcm` 3,
`display` 6, `warnings` 10, all PASS. Seen in the shots: closed bar frames, bigger letters, hit, danger, healing and penalty colors; FPS line top right
(small) and bottom right (large); black loading screen without tips. The disclaimer was checked in the layout file only. Not seen: the main menu
itself, the default interface, other screen shapes. Run 20261230-203913 tested nothing (save did not fit profile `Claude Test V2`).

Up to 1.5.0-test8 (same day): letters 6 x 7 in line with the white of the bars, long rows end with the limb bars, bigger radiation sign. Run
20261230-223224 on test8 (`display` 6, `radiation` 2): PASS. Seen in the shots: 3 and 10 squares, new sign, letters and right edges in line.

## 2026-12-31: ammo shared by several guns (1.5.0-test10), autotest `uiphud`

Profile `Claude Test` (UI Rework), save `claude_test`, Quark, 1920x1080, live link. `craft` PASS (open game, 20261231-014240): two 5.45 rifles in
slots 3 and 2 give "AK-74N +1", a pistol in the knife slot gives "Makarov PM"; seen in the shots in the small pixel font. Not seen: a name beside a tick
in the new font, one-cell ammo, "+2" (offline tests).
