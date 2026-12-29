# Checked facts about game code

fact | source | mirror | date

- With SortingPlus, `UnHighlight_All` does nothing unless `UIInventory:Highlight` ran | `zzz_rax_sortingplus_mcm.script:655-668` | gamma-main, dev2 | 2026-12-28
- Item focus events depend on the cell number only, not on the container | `ui_inventory.script:3176-3189` | anomaly-1.5.3 | 2026-12-28
- `UICellItem` copies `grid_size` only in `__init` | `utils_ui.script:506` | anomaly-1.5.3 | 2026-12-28
- Double-click and drag both send ruck(old), then slot(new) | `script_game_object_inventory_owner.cpp:476-500` | xray-monolith-baseline | 2026-12-28
- Taking a suit off empties the belt into the backpack | `ui_inventory.script:2919` | anomaly-1.5.3 | 2026-12-28
- Cells filled by hand take the condition bar's place from the XML | `utils_ui.script:717-745` | anomaly-1.5.3 | 2026-12-28
- `ChangeLevel` sends `on_before_level_changing` only with `anim` | `_g.script:427-435` | anomaly-1.5.3 | 2026-12-28
- Callbacks run in the order they were registered | `axr_main.script:609-622` | xray-monolith-baseline | 2026-12-28
- `-keep_lua` skips the restart of the script engine | `alife_simulator.cpp:30` | xray-monolith-baseline | 2026-12-28
- The item picker opens only for stacks of weapons, outfits, headgear, ammo or items with `use_condition` (of the wearables: the Promin) | `ui_inventory.script:1931-1936` | anomaly-1.5.3 | 2026-12-28
- `Add_Mag_Icon_Text` leaves out manual cells and places its labels from `self.H`; without a section it only hides them | `z_item_icon_info.script:745-770` | UI Rework 1.6.3, Item UI Improvements | 2026-12-28
- Two clicks within 400 ms in one container are a double-click, also on two different cells | `utils_ui.script:2058-2064` | anomaly-1.5.3 | 2026-12-29
- The mags mod's Alt+click toggles the mag of the cell after every `On_Mouse1`, double-clicks included | `magazines_loadout_sounds.script:60-65` | G.A.M.M.A. Magazine Pouches | 2026-12-29
- `ui_custom_msgs.xml` is read at every level load, before `maingame.xml`; HUD statics take `auto_static` children from it | `UIGameCustom.cpp:276-290`, `UIXmlInit.cpp` (InitWindow) | xray-monolith-baseline | 2026-12-29
- A progress bar with `min_color`, `middle_color`, `max_color` blends its color by its position | `UIProgressBar.cpp` (UpdateProgressBar) | xray-monolith-baseline | 2026-12-29
- HUD statics are drawn in the order they were added; `std::sort` runs over them every frame and keeps equal ones in order only up to 32 | `UIGameCustom.cpp:58-88` | xray-monolith-baseline | 2026-12-29
- BHS makes its bars one per 0.2 s after every switch, `bhs_health_leftleg_bar` last; `hud_blink_timer` = time of a limb's last hit, `timedhp` = points that wear off; head or torso at 0 kills | `zzz_player_injuries.script` (HUDUpdate, PartialDamage) | G.A.M.M.A. Medications Balance | 2026-12-29
- BHS's body bar has the range 0-111 (4:3: 0-100) because its picture is higher than the figure | `ui_body_health.xml` | gamma-main, UI Rework 1.6.3 | 2026-12-29
- SidHUD shows its radiation bar only in `Refresh`, sets it every 100 ms | `ui_sidhud_mcm.script` | gamma-main | 2026-12-29
