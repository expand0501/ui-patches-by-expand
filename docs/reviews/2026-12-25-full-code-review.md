# UI Patches by Expand 0.5.2: full code review

Date: 2026-12-25. Commit: `5f15cba`. MO2 profile: `Claude Test`; winning files also looked up in `G.A.M.M.A` for the
inventory and Body Health System (BHS). Engine source: xray-monolith baseline. No game run; source reading, offline tests
and static checks only.

## Findings

### 1. High: health preview can write to a deleted health bar - FIXED in 0.5.4
`src/gamedata/scripts/bhs_use_preview.script:32-45` (`restore_bar`)

- **Trigger:** preview a medicine once with the BHS HUD on, turn that HUD off with its toggle key, then hover a medicine
  and move the cursor away. Pressing the toggle key while a preview is shown does it too, because BHS rebuilds the bar.
- **Consequence:** a write to freed memory: a crash, or silent corruption. That the write happens is verified in source;
  the crash itself is inference.
- **Evidence:** BHS removes the bar's parent (`zzz_player_injuries.script`, `ParamBar`: `RemoveCustomStatic` when
  `show_hud_type<1` or within 50 ms of a toggle) but keeps the old bar in `progress_health`. The engine deletes the window
  and its children (`UIGameCustom.cpp:141`, `ScriptXMLInit.cpp:30`). BHS checks the parent before it touches the bar;
  `restore_bar` does not, and `last_pos` survives from the earlier preview. The base GAMMA copy of BHS (Voiced Actor
  Refined) has the same `ParamBar` code.
- **Fix:** remove the write-back and `last_pos`. BHS sets the bar in every HUD update by itself, so the comment that it
  only does so when health changes is wrong. Then the proxy is reached only through BHS's own check.
- **Check:** offline test with a bar that errors after removal; in game, the two triggers above. No crash in one game run
  is inconclusive.

### 2. Medium: Shift+click no longer unloads a loadout magazine - FIXED in 0.5.4
`src/gamedata/scripts/ui_mag_slots.script:592` (no `On_CC_Mouse1` hook)

- **Trigger:** Shift+left click on a magazine in the strip.
- **Consequence:** nothing happens. In the grid, where these magazines were before, it unloads them. Regression of 0.5.0.
- **Evidence (verified):** `magazines_keybinds.script:14` accepts only the bags `actor_bag` and `npc_bag`; the strip is
  `actor_mags`. Right-click actions are not affected (`Cont_Custom` is mapped).
- **Fix:** handle Shift+click for the strip and call `magazines.func_unload_ammo(obj)`.

### 3. Medium: health preview ignores drug tolerance - FIXED in 0.5.4 (approved by Expand)
`src/gamedata/scripts/bhs_use_preview.script:64-72` (`get_health_gain`)

- **Trigger:** Gameplay Pharmacokinetics installed and tolerance to healing built up.
- **Consequence:** the bar promises the full effect while our own tooltip shows a tolerance. With heavy tolerance the
  healing over time is about a tenth of what is shown.
- **Evidence (verified):** `item_effect_stacking.script:1226` shortens the effect to `boost_time * f`; the preview uses the
  full `boost_time`.
- **Fix:** multiply the healing over time by the current share for health, read from the tolerance script when it is installed. This changes
  what the preview shows, so it needs Expand's yes.

### 4. Low: category weight leaves out hidden items - FIXED in 0.5.3
`ui_mag_slots.script:570`, `ui_wearable_slots.script:526` (`ParseInventory`)

With a sorting tab other than "all", UI Rework writes the weight of that category from the same list we filter
(`weight_of_catergory.script:23`), so loadout magazines and worn devices are missing from the number. Total weight is
right. Verified by reading.
Fixed by hooking `ParseInventory` after UI Rework, so its count sees the full list; no second count was needed.

### 5. Low: leftovers in the tolerance script - FIXED in 0.5.4
`pharma_tolerance_display.script`: `head`, `name` and `tail` in `text_colors` (134-142) and the second result of `pct_of`
are never used; `patch_wheel` runs twice and logs its "not found" line twice without the wheel mod (511, 542, 536).
No effect in play.

## Checked, no bug found

- Mag slots: size rule against `room_in_pouch`, dropped magazines, trade, loot and repair modes, drops on the strip
  (items cannot reach a corpse by mistake), refresh cost, order of hooks.
- Wearable slots: put on, take off and module install through Wearable Devices' own functions; delayed changes find the
  item again by id and section; all its reason texts exist.
- Transition fade: removing the window inside its own update is safe in the engine; it is removed on level exit.
- Camo dot, grenade names, tolerance tooltips and wheel dots, message background, MCM page.
- Engine: a later texture entry with the same id replaces the earlier one, so the HD stat icons work as intended.
- Installer: every game file is listed, no missing sources; 54 text ids match in English and Russian; all layout files parse.

## Tests

Offline: 37 of 37 pass, but none covers `bhs_use_preview`, `pharma_tolerance_display`, `transition_hud_fade` or
`zzz_xp_no_grenade_names`. `mod-check`: 0 errors, 10 expected warnings.

## Not covered

- In game: only the PDA message background has a run (`docs/history.md`).
- The installer in MO2, GAMMA `dev2` beyond the BHS file, the picture generators, how the pictures look.
- The Quark engine source for finding 1.

## Recommended order

1, then 2, then 3 after Expand's decision. 4 and 5 can wait.
