# UI Patches by Expand

Goal: one installer of small optional interface patches. Grew out of "UI Rework by Sota - Patches by Expand" (history
kept), which now also holds BHS Use Preview, CMO Extra Icons, Pharmacokinetics Tolerance Display and Transition HUD
Fade (Expand, 2026-12-25).

## Layout

- All game files are in `src/gamedata` (one MO2 live link); `src/fomod/ModuleConfig.xml` picks files per option.
  A new or renamed file must be added there.
- Always installed: `ui_patches_mcm.script` (MCM page, the only defaults table, `get`), `ui_patches_tolerance.script` (reads
  Pharmacokinetics; used by the tolerance display and the health preview) and all text files.
- `pharma_tolerance_display_mcm.script` and `ui_wearable_slots_mcm.script` are deliberate comment-only files: they
  override the old mods' menus, which crash MCM next to the new scripts. Keep them.
- `ui_patches_mcm.script` also holds what patches share: `find_missing` and the strength limits of the message background.
- `ui_inventory.uip_patched_*` marks: patched once even with `-keep_lua`. Never name a mark like a script: a missing field is looked
  up as a global, which finds the script.
- MCM shows an option only when its script is installed. Every patch turns itself off without its target mod.

## Decisions

- Two inventories (Expand, 2026-12-26): the slots work in UI Rework and in the default inventory (plain Anomaly, GAMMA), detected by
  `ui_inventory.ui_rework_support`; hooks: `UpdateStyles` there, `Reset` here. Only the trade grid needs UI Rework: own installer
  option, no MCM switch. Default inventory (**fixed**): weapons and armor cell 25 units shorter, the cells under them 25 higher,
  quick slots 28 and belt 10 lower. Our picture covers the panel's slots only; the stats part stays the game's. A mod that
  moves the slots turns the wearable row off (`has_game_layout`).
- **MCM** `ui_patches/`: `wearable_slots`, `mag_slots`, `mag_slot_size` (0 = Auto, 60/75/100/125/150 %), `mag_caliber` (hidden: 0 nowhere, 1 slots = default, 2 grids, 3 both), `health_preview`, `camo_dot`, `grenade_names`, `transition_fade` (all on), `message_bg` (off, Expand 1.4.4), `message_bg_align` (on), `message_bg_strength` (10-80, step 5, default 30),
  `tooltip_mode` (0/1/2, default 1), `wheel_dots` (on), `wheel_min_level` (0-99, default 10). Context menu icons and HD stat icons
  have no switch (textures / ltx only). Everything else **fixed**.
- Wearable slots: UI cells only, nothing saved. Five slots: bracer, forearm (Promin), wrist, side (glowstick),
  patch (label only; text id and layout name stay `accessory`). Promin modules show as markers and tooltip lines. Forearm, side, patch locked without a bracer.
  All three UI Rework styles, horizontal and vertical weapons (Expand, 2026-12-26). Vertical: weapons and armor cell 20
  units shorter, the cells under them 20 higher (**fixed**). Style 1: equipment and belt panels merge. One cell container
  per weapon layout. Poll 200 ms (**fixed**).
- Mag slots: UI cells only, nothing saved; the strip covers the top rows of the player's grid (inventory, loot, trade; not
  repair) and works with every UI Rework style. One slot per unit of loadout capacity, filled ones first; two rows
  instead of scrolling; slot width = icon width at two cells of height. Double-click puts in only in the inventory
  mode. Ammo name and round count: the item icon mod's own labels and settings (`add_labels`), else our count alone, 20/30
  (Expand, 2026-12-28). Slot size (Expand, 2026-12-28): a chosen size is exact in one or two rows and shrinks only when two are too short;
  Auto is the old layout. Caliber hidden by a patch of `z_item_icon_info.Add_Mag_Icon_Text`, also with `mag_slots` off. Highlight: an own
  frame texture (`*_lit`) with the grey light of a lit backpack cell (Expand, 2026-12-28; blue was refused); the game's own hardly shows on the slots. **Fixed:** highlight, order, letters, poll 200 ms.
- Suit change (Expand, 2026-12-26; part of the mag slots, same switch): mags the mags mod throws out while no suit is worn
  go back in at the first loadout check with room, most rounds first (Expand, 2026-12-26); what does not fit the new suit is
  forgotten (a suit without any slots makes no check, so nothing is forgotten then). Kept in memory only.
- Trade grid (**fixed**, installer option, no MCM switch, Expand, 2026-12-26): in trade UI Rework's grid is cut around the button row; the lower part
  is a child of the grid, so it stays under the items.
- Pistol icon size (**fixed**, installer option, no MCM switch): `mod_system_uip_pistol_icon_size.ltx` adds the missing
  `inv_grid_scale = 2`; only right with GAMMA Overhaul for Attachable Tacticoolness (its 2x2 icons).
- Camo dot: left of the gun name, above it when there is no room; equipment slots left alone.
- Grenade names: hidden for `kind = w_explosive` items that are not `WP_*`.
- Health preview: never writes to the BHS bar itself (BHS deletes it with its HUD); healing over time counts tolerance.
  Inventory and quick wheel; wheel check per frame while open, limbs every 250 ms (Expand's OK).
  `set_limbs` copies BHS `MedicineUsed`: recheck when BHS changes.
- Tolerance: data from `item_effect_stacking.tolerance_dump()` only. Other icon packs register pictograms with the
  item key `ptd_pictos`.
- Fade: `on_before_level_changing` only; out 1 s, in from 3.5 s for 1 s.
- PDA message background: `modxml_uip_message_bg.script`, event only. One texture per strength, because the engine's fade
  overwrites the alpha. First handler of `on_news_received` adds the panel, the last one sizes it (order = registration
  order; keep the file name early in the alphabet). PDA Expanded's place name row is measured through its `pdax_news_header.sender_place` (2.14.5+; older: it can stick out).
- Message align (Expand, 2026-12-26; not a wider panel): `ActorMenu.get_messages_menu()` moves left, 6.9 units (13 px) on 16:9, so
  that the panel's edge meets the one of `ui_hud_bhs_bg`; only with `message_bg` on. **Fixed:** the distance.
- Aligned health display (Expand, 2026-12-29; `modxml_uip_health_hud.script`): one layout and look (UI Rework's) for UI Rework and the default
  interface, the current size, letters above the bars (own 6 x 7 bold glyphs, Expand 1.5.0; 6 x 8 was too big, 5 x 7 bold hard to read; in line with the white of the bars, not their frames; the long rows end there too). Total health (cross) is a bar as thick as the cross with a dark line every 10 %, PSY (psi sign) and stamina are lines at the bottom; all stay while the inventory is open; radiation is squares on top only above 1 %
  (**fixed**), the whole bar from white to a brighter version of the lost-health red (**fixed**). **MCM:** `health_hud` (on; after loading a save),
  `health_hud_plate` (0-80 %, default 30, 0 = none; at once), `health_hud_radiation` (on; at once). The radiation bar is SidHUD's own, so what other
  mods write into it counts (Radiation FX: 0 without a charged Geiger counter); drawn by our own bar in whole squares. **Warnings** (Expand, 1.4.0; **MCM**
  `health_hud_warnings`, on, at once; **fixed:** 3 points, 1 s, pulse 1.5 s): colors of body part, letter and bar, table in `tests.md` 51; never white (Expand, 2027-01-01). Pictures at 2x. Limb bars (Expand, 2026-12-30, "bars A"): closed dark red frame, no end line, darker edge rows as in the original. Off with Dynamic Aspect Ratio Tweaks.
  **Body figure** (Expand, 2027-01-01; why: `docs/notes.md`; **fixed**, no own switch): own HUD static `uip_hh_figure`. Body white to red from 90 % total health, pulse at 30 % or less;
  hurt limb red inside by itself, the darker the worse, edge in the body's color (a bright edge read as healthier), at 0 very dark red (70,8,8; black looked off to Expand); yellow edge and flash = temporary healing. Warnings off: colors stay, no pulse or blink.
- Minimal Loading Screen (Expand, 2026-12-30; from `gamma-minimal-loading-screen`): installer option, ticked (`Recommended`). `loadscreen.script`
  (marker `uip_loadscreen`), opaque atlas (backdrop alpha, pixel rows 0-1539 except the bar slot x 516-1535 y 1196-1207) and black side panels.
  **MCM** `loading_tips` (off). Must win over G.A.M.M.A. UI and CS Eden loading screens.
- Clean Main Menu (Expand, 2026-12-30): installer option, ticked. Blank `LogoAMCM`, `LogoGAMMA`, `moty2018/2019`; disclaimer moved off screen by
  `modxml_uip_clean_menu.script`. Grey MCM Bars: own option, unticked. The logo stays the game's. Pictures: `tools/make_menu_textures.py`.
- FPS Counter (Expand, 2026-12-30; own code instead of Simple FPS Monitor by Private Pirate, which has no license): installer option, ticked;
  **MCM** `fps_counter` (off), `fps_current/avg/low/frametime` (on), `fps_corner` (1 = top right), `fps_size`. **Fixed:** 10 s window, 0.5 s refresh.
  Wall clock (`time_continual`), not `f_time_delta` (smoothed, capped).
- Menu icons: DLTX patch of CMO `menu.ltx`; pictures from `tools/make_icons.py`, new ones at the end of `NAMES`.

## Tools and tests

- `tools/make_background.py` (UI Rework), `make_background_game.py` (default inventory), `make_layout.py` (slot art and layout), `make_mag_slots.py` (mag strip), `make_icons.py`, `make_message_bg.py`, `make_health_hud.py` (health display), `grip_pictos.py`.
- `tests/unit/`; in-game list `tests.md`.

## Related installed mods

- G.A.M.M.A. Accurate Defense Values: the default `ui_inventory.script`, its layout and `ui_actor_menu.dds`.
- UI Rework G.A.M.M.A. Style: `ui_inventory`, `utils_ui`, `z_item_icon_info`, layout.
- WearableDevices: `wd_slots`, `d_bracer`, `d_promin`; unlocalizes `zzz_player_injuries` too.
- GAMMA.Mags.Reloaded: `magazine_binder`, `magazines`, `rax_persistent_highlight`; G.A.M.M.A. Magazine Pouches overrides
  `magazines.loadout_func`; HD_Inventory_Icons_Framework replaces `UICellItem:Set` (icon size).
- G.A.M.M.A. Medications Balance: winning `zzz_player_injuries.script`. G.A.M.M.A. Minimalist HUD: `ui_sidhud_mcm` (radiation bar), default HUD layout.
- Gameplay Pharmacokinetics; Quest Item Tooltip (same `ui_item` hooks).
- PDA Expanded: `on_news_received` and `messages_window.xml` too (portraits, header, frames).
- context-menu-overhaul-1.4.2; 3D Shader Scopes (`z_3dss_gamma_camo_system`).

## Open items

- **1.5.0 released 2026-12-31** (= test10). In it (Expand, 2026-12-31): gun name in the small pixel font; ammo several equipped guns take: "AK-74N +1" (first gun by slot 3, 2, 1;
  same name counted once). A pistol in the knife slot (1) counts.
- **1.5.0-test9 (Expand, 2026-12-30), seen in game 2026-12-31 on `Claude Test`:** craft list marks (own code; idea: Crafting UI
  Tweaks): faded moss tick (118,128,84; Expand wanted it grimmer than the olive 150,172,112) on a dark disc (18 px at 1080p; as high as the list allows, `TICK_Y`) top right = craftable, toolkit included; amber gun name (214,180,108) top left
  on a soft shadow = ammo for an equipped gun (several: see test10), sorted to the top; beside a tick a long name is cut.
  Pictures: `tools/make_craft_marks.py`. MCM Remembers Last Tab and Manual Save Auto-Titling, taken over with credit (search
  fixes: simonwdev). Each an installer option with an MCM switch (**MCM** `craft_marks`, `mcm_memory`, `save_name`, all on).
  Not seen in game: one-cell ammo (no Kos GRIP icons).
- **1.6.0 body figure (Expand, 2027-01-01, "C"):** Expand tried it in game: looks good. Autotest (suite uiphud) not run on it; tests 53-58 not ticked one by one.
- 1.0.0 (2026-12-28): first public release, same code as 0.8.1. 1.0.1: no empty second row in the mag strip (`arrange`: one normal row,
  one row of narrower cells, then two rows). 1.0.2: in the default inventory narrower cells use the whole panel width (10.7 cells).
- 1.0.3: the grids drop hidden items themselves (`filter_refill`); the mod that fills them unfiltered on a player's setup is unknown (`docs/history.md`).
  With the mags mod's option "Sort inventory as magazines are updated" off, gaps stay until the next sort (Expand, 2026-12-28).
- 1.4.3 (1.4.2 was built with wrong line ends, never handed over): MCM page in four headed sections, sub-settings hidden with their switch (Expand: one page, no sub-pages); option ids unchanged. Body figure 215 white.
- 1.4.1: solid stamina bolt (Expand's pick; the psi sign stays); picture only, compared with the mockup, no game run.
- 1.4.0: health warnings, pictures at 2x, HP bars the same white; `uiphud` all PASS (`docs/history.md`). Not seen in game: the default interface,
  16:10, 4:3, 21:9 and 4K; Mag Slots hotkeys with Priler's fork (not installed; offline only).
- 1.2.2: quick Alt+clicks on several mags (player report); autotest `mag_alt` and `mouse` pass (`20261229-123133`, inventory window only; loot and trade offline).
- 1.2.1: the 7.62x51 AP sections use our short name (`mod_system_uip_ammo_names.ltx`, installed with Mag Slots, string `st_uip_ammo_762x51_ap`); GAMMA's text mod leaves them the long one. Seen in game (`20261228-170644`).
- 1.1.1: `fit_labels` keeps the item icon mod's labels inside the slot frame. The autotest `mag_rows` has not run on it (`docs/history.md`).
- Full review of 0.8.0 (2026-12-28): findings 1-7 fixed in 0.8.1; 8-12 are known limits:
  `docs/reviews/2026-12-28-full-review-0.8.0.md`. Not in game: 2, 4, 6, 7.
- Belt mag carriers go to the backpack on a suit change and their mags stay out: kept as is unless Expand decides otherwise.
- Only the PDA message background is tested in game (autotest `uipmsg`, Quark). Not tested
  there: the plain modded exes (Expand can't) and the 0.5.5 place name fix. Test wearable slots and tolerance lines together (both add tooltip lines).
- 0.7.0 slot row autotested (`uiws`, 2026-12-26); glowstick double-click checked by hand by Expand (works; the run's
  `worn_side` fail is the test's, cause unknown).
- 0.8.0 (default inventory; includes the unreleased 0.7.1: trade grid, suit change): autotest 2026-12-26: default inventory layout, trade, loot, repair pass;
  `mouse` and `fixes` pass in both inventories with 0.8.1 (2026-12-28). In-game tests 35-40, 45-48 open; the code cleanup of 2026-12-26 (after the autotest) is only tested offline.
  Default inventory tests: profile `Claude Test Default UI`, save `claude_test`; or profile `Claude Test without UI rework`, save
  `claude_test_without_ui_rework`. Without UI Rework, HD_Inventory_Icons_Framework.19 needs its option 060 GAMMA (070 needs momopate's Accurate
  Stats, 080 needs UI Rework: both crash the item tooltip).
- Art credit: naming Sota in the readmes is enough, no permission request (Expand, 2026-12-26; done).
- When the game is closed: live link this mod, disable and unlink the old ones, then retire the old folders after the
  in-game test.
