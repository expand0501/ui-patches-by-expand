# UI Patches by Expand 0.8.0: bugs, wasted work, excess code

Date: 2026-12-26. Working tree on top of commit `5c0cab2` (0.8.0 is neither committed nor built). MO2 profile checked:
`Claude Test`. Follows `2026-12-26-full-review-0.8.0.md`; this one looks at size, cost and weak points. All 13 scripts read
again. No game run. Everything approved and fixed the same day in 0.8.0 (not built yet); line numbers are those before the fixes.

No crash, item loss or save problem found. Two confirmed bugs, both small.

## Bugs

### 1. Low: tolerance lines vanish from section tooltips after the pause menu, with D.O.G.M.A. - FIXED in 0.8.0
`src/gamedata/scripts/pharma_tolerance_display.script:226-263`

- **Trigger:** D.O.G.M.A. installed; the player opens the pause menu (Esc) once.
- **Consequence:** tooltips made from an item type, not from an item in the inventory, lose their tolerance lines until the
  next load. Tooltips of real items are not affected.
- **Evidence (verified):** the engine makes a new main menu at every Esc (`CMainMenu::ReloadUI`). D.O.G.M.A. then puts its own
  `ui_item.get_sec_desc` back on top (`zzzz_dogma_gui_weapon_tooltips_loadout.script`, `install_desc_hooks`). That one still
  calls our first hook, but our first hook has switched itself off in favour of the second. Reproduced in a temporary offline
  test: lines before the menu, none after. Not seen in game. D.O.G.M.A. is not in base GAMMA 0.9.5.
- **Fix:** drop the "only the newest hook works" rule. Every hook adds the lines unless the text already has them. Shorter than now.
- **Same pattern:** `quest-item-tooltip` (`quest_item_tooltip.script:424`, `stash_item_counter.script:264`): inference, not tested.

### 2. Low, cost: one change of a wearable refreshes the whole inventory twice - FIXED in 0.8.0
`src/gamedata/scripts/ui_wearable_slots.script:460` (`update_row`), `:489` (`has_changed`)

- **Trigger:** putting on or taking off a wearable or installing a module; also the first opening after a load.
- **Consequence:** a second full refresh of all grids up to 200 ms later. Wasted work, maybe a short hitch with a full backpack.
- **Evidence (verified):** only the 200 ms check remembers what was worn. The refresh that has just drawn the change does not,
  so the next check sees it as new. Temporary offline test: 1 extra refresh after opening, 2 instead of 1 per change.
- **Fix:** one line, `update_row` calls `has_changed(row)`. The game refreshes slots and grids in one pass
  (`UIInventory:UpdateInfo`), so nothing is missed.

## Weak points - FIXED in 0.8.0

- **`-keep_lua` (inference):** with this non-default start option scripts survive a load. Then the inventory patches and the trade grid
  would wrap the game's functions once more per load. The camo dot, grenade names and tolerance scripts guard against that, these three
  do not. A normal load re-runs every script (verified in game earlier), so players are not affected.
- **Message background strength:** 10, 80 and 5 stand in both `ui_patches_mcm.script:59` and `modxml_uip_message_bg.script:13`.
  Changing one alone would ask for a texture that does not exist.

## Code that can go (the player loses nothing) - DONE in 0.8.0

| Where | What | Lines, about |
|---|---|---|
| `ui_mag_slots:726`, `ui_wearable_slots:781` | `find_missing`: the same loop twice; one helper in an always installed script | -15 |
| `pharma_tolerance_display:91-116,131-138` | fallback colors, `pcall` and fallback texts: `utils_xml.get_color` always returns a color, our text files are always installed | -20 |
| `pharma_tolerance_display:226-263` | the double section hook, together with bug 1 | -10 |
| `pharma_tolerance_display:417-445` | pictogram search in three nested loops; a table letter -> position does it in one | -8 |
| `pharma_tolerance_display:49-67` | `line_exist` before `r_float_ex`, which checks that itself; `BOOST_LAST` = `#BOOST_KEYS` | -3 |
| `bhs_use_preview:182` | the per-frame test of `real_bar` and the limb preview: both are only set together with `focused_id` or `wheel_section` | shorter |
| `ui_wearable_slots:442` | `a and b or not a and c or nil`: a plain choice | clearer |
| `ui_mag_slots:398` | `not strip.base[anchor_id]`: always filled by then | shorter |
| `transition_hud_fade:41` | empty `__finalize` | -3 |

About 60 of 2,900 script lines. The rest is needed: most guards protect against other mods' updates.

## Looked at, leave as it is

- The 200 ms checks of both inventory patches: a few table reads, only while the inventory is open.
- 48 magazine cells made at once: once per load; the strip is rebuilt only when mags, rounds, capacity or layout change.
- The parts both inventory patches have in common (hooks, own cell container): each must work without the other.
- The two comment-only `_mcm` scripts: they switch off the menus of the old mods.
- Wheel dots: every wheel cell belongs to one item type for its whole life, so dots can't stay from another item.

## Tests and gaps

Offline: 7 files, 0 failed (before and without changes). Both bugs reproduced in temporary tests, removed afterwards.
Not rechecked: 3D Shader Scopes' own camo dot code (file access was blocked), anything in game.

## Order of work

1. Bugs 1 and 2, each with an offline test that stays. 2. The table above, offline tests after each file.
3. One in-game look at tolerance tooltips, wheel dots and the wearable row. The two weak points can wait.
