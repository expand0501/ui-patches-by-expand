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
- MCM shows an option only when its script is installed. Every patch turns itself off without its target mod.

## Decisions

- **MCM** `ui_patches/`: `wearable_slots`, `mag_slots`, `health_preview`, `camo_dot`, `grenade_names`, `transition_fade` (all on), `message_bg` (on), `message_bg_align` (on), `message_bg_strength` (10-80, step 5, default 30),
  `tooltip_mode` (0/1/2, default 1), `wheel_dots` (on), `wheel_min_level` (10). Context menu icons and HD stat icons
  have no switch (textures / ltx only). Everything else **fixed**.
- Wearable slots: UI cells only, nothing saved. Five slots: bracer, forearm (Promin), wrist, side (glowstick),
  accessory. Promin modules show as markers and tooltip lines. Forearm, side, accessory locked without a bracer.
  All three UI Rework styles, horizontal and vertical weapons (Expand, 2026-12-26). Vertical: weapons and armor cell 20
  units shorter, the cells under them 20 higher (**fixed**). Style 1: equipment and belt panels merge. One cell container
  per weapon layout. Poll 200 ms (**fixed**).
- Mag slots: UI cells only, nothing saved; the strip covers the top rows of the player's grid (inventory, loot, trade; not
  repair) and works with every UI Rework style. One slot per unit of loadout capacity, filled ones first; two rows
  instead of scrolling; slot width = icon width at two cells of height. Double-click puts in only in the inventory
  mode. **Fixed:** strip size, order, letters, poll 200 ms.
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
- Menu icons: DLTX patch of CMO `menu.ltx`; pictures from `tools/make_icons.py`, new ones at the end of `NAMES`.

## Tools and tests

- `tools/make_background.py`, `make_layout.py` (slot art and layout), `make_mag_slots.py` (mag strip), `make_icons.py`, `make_message_bg.py`, `grip_pictos.py`.
- `tests/unit/`; in-game list `tests.md`.

## Related installed mods

- UI Rework G.A.M.M.A. Style: `ui_inventory`, `utils_ui`, `z_item_icon_info`, layout.
- WearableDevices: `wd_slots`, `d_bracer`, `d_promin`; unlocalizes `zzz_player_injuries` too.
- GAMMA.Mags.Reloaded: `magazine_binder`, `magazines`, `rax_persistent_highlight`; G.A.M.M.A. Magazine Pouches overrides
  `magazines.loadout_func`; HD_Inventory_Icons_Framework replaces `UICellItem:Set` (icon size).
- G.A.M.M.A. Medications Balance: winning `zzz_player_injuries.script`.
- Gameplay Pharmacokinetics; Quest Item Tooltip (same `ui_item` hooks).
- PDA Expanded: `on_news_received` and `messages_window.xml` too (portraits, header, frames).
- context-menu-overhaul-1.4.2; 3D Shader Scopes (`z_3dss_gamma_camo_system`).

## Open items

- Only the PDA message background is tested in game (autotest `uipmsg`, Quark). Not tested
  there: the plain modded exes (Expand can't) and the 0.5.5 place name fix. Test wearable slots and tolerance lines together (both add tooltip lines).
- Before publishing: ask UI Rework's author or credit them for the slot background and stat icons.
- When the game is closed: live link this mod, disable and unlink the old ones, then retire the old folders after the
  in-game test.
