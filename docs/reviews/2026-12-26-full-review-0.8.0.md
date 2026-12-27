# UI Patches by Expand 0.8.0: full code review

Date: 2026-12-26. Working tree on top of commit `5c0cab2` (0.8.0 is neither committed nor built). MO2 profiles checked:
`Claude Test without UI rework` (installed files), `G.A.M.M.A` (index only). No game run for this review; the autotest runs
of the same day are in `docs/history.md`.

Read: all 13 scripts, the installer, the readmes, the pistol icon patch and the texture descriptions. Traced where needed into
vanilla Anomaly 1.5.3 (`ui_inventory`, `utils_ui`, `utils_xml`), GAMMA `main` and `dev2` (inventory layout), GAMMA.Mags.Reloaded
1.05, Mags Redux (base GAMMA), WearableDevices 0.10.2 and Item UI Improvements. Scripts not changed since the 0.7.1 review were
read again, but their target mods were not traced a second time.

No crash, item loss or save problem found. One low finding, one open question about looks, one release leftover.

## Findings

### 1. Low: Mag Slots stays off in plain Anomaly - FIXED in 0.8.0 (not built yet)
`src/gamedata/scripts/ui_mag_slots.script:327` (`rounds_color`) and `:726` (`find_missing`)

- **Trigger:** a mags mod on plain Anomaly, without UI Rework and without Item UI Improvements.
- **Consequence:** no magazine slots. The log says "z_item_icon_info.script not found (needs a Mags Redux version)", which names
  the wrong mod. The changelog and readmes promise the default inventory, the changelog also plain Anomaly.
- **Evidence (verified in source):** `z_item_icon_info` is not part of vanilla 1.5.3. Only three colors for the round count are
  read from it. Base GAMMA has Item UI Improvements enabled, so GAMMA players are not affected.
- **Fix:** keep the three colors in our script as the fallback and drop the module from `find_missing`.
- **Check:** offline test: without `z_item_icon_info` the strip is made and the count gets a color.

### 2. Open question, looks only: our slot picture in plain Anomaly - UNKNOWN
`tools/make_background_game.py:18` builds the picture from GAMMA's `ui_actor_menu.dds`. In plain Anomaly it lies above vanilla's own
stats panel, so the two parts may differ in style or show a seam. The slot positions are the same in vanilla, GAMMA `main` and
`dev2` (verified), so nothing overlaps. Only a look at plain Anomaly, or its unpacked texture, settles it.

### 3. Release leftover: old mod name in the license - FIXED 2026-12-26
`LICENSE:1` still says "UI Rework by Sota - Patches by Expand". Known, on the release list, together with "Test version" in
`README.md`.

## Checked, no bug found

- Default inventory: the game sets the window mode before `Reset`, so both patches see the right mode when it opens; repair turns
  the mag strip off and gives the grid its full height back.
- Slot layout check (`has_game_layout`): all eight measured places match vanilla (4:3 and 16:9), GAMMA `main` and `dev2`.
- All functions we call exist in vanilla `utils_ui` / `ui_inventory`; `GetTextureRect` and `SetTextureRect` exist in the
  engine baseline.
- Everything we need from the mags mod exists in Mags Redux too, the version base GAMMA ships.
- Suit change: putting mags back asks the mags mod for room each time, so the loadout can't be overfilled.
- A device put on or taken off while its arm is lowered: the item is looked up again by id and section before the change.
- The refresh after a change only sets flags; items already in a trade stay there.
- Pistol icons: only the two pistols without a scale are patched. Korth Custom has its own scale from GRIP. A missing section
  gives a log warning, not a crash.
- Installer: every file in `src/gamedata` belongs to an option and every listed file exists. English and Russian have the same
  56 text ids. No texture rectangle leaves its file and no id is used twice.

## Tests

Offline: 7 files, 0 failed. `mod-check`: 0 errors, 2 warnings (`key_state`, an engine function), 14 info.

## Not covered

- Plain Anomaly in game, base GAMMA in game, 4:3 and 21:9 screens, the installer in MO2, `-keep_lua`.
- In-game tests 35-40, 45-47 are open. Double-click on the watch has no automatic proof.

## Order of work

1. Finding 1 with its offline test (done 2026-12-26; line numbers above are those before the fix). 2. License and readme (done 2026-12-26). 3. Finding 2 when someone can look at plain Anomaly.
