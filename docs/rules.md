# Rules: what must always be true

From the review of 2026-12-28, kept since 0.8.1. Numbers: `reviews/2026-12-28-full-review-0.8.0.md`.

- A cell we light outside its own container goes out on the next hover change, with SortingPlus too | `light_cell`, `highlight` in `ui_mag_slots` (`gui.highlight_set`) | 1
- After changing a container's `grid_size`, its existing cells get it before they are filled | `show_slot` | 2
- The health preview follows the item under the cursor, not the inventory's focus events | `check_hover` | 3
- `thrown_out` holds only mags that are out since the last suit change; a mag seen in the loadout leaves it | `update_strip`, `load_settings`, `on_game_start` | 6
- Loadout mags and worn devices never enter the actor's grids, also when another mod refills them; the repair window keeps them | `ParseInventory` patch, `filter_refill` in both slot scripts | 1.0.3
- A slot shows one round count: the label of the item icon mod, or ours when that label is not drawn; ours never lies on its ammo name | `add_labels`, `show_slot` | 1.1.0
- The bright frame follows the cell's own highlight: on for the game's "fits" color, off with every other call and every refill | `add_highlight`, `set_frame`, `show_slot` | 1.2.0
- Never more than two rows of slots, whatever the size; the grid starts right below | `arrange` | 1.2.0
- An ammo name never ends up empty: a name that is only a caliber stays | `caliber_length` | 1.2.0
- Every label of a slot lies inside the frame's black rim, whatever the font; too wide: next line; too many lines: the name goes, the count stays | `fit_labels` | 1.1.1
- All four layout files of one load get the same decision; the script engine restarts between `ui_custom_msgs` / `maingame` and BHS's / SidHUD's files when a save is loaded from a running game. Known limit: setting changed, then the resolution, without a load: mixed until the next load | `is_applied` in `modxml_uip_health_hud` | 1.3.0
- The plate has the right picture and strength also after BHS remakes its statics | `actor_on_update` there | 1.3.0
- Warning colors lie exactly on the bar's and letters' own pixels (same picture, colored), never outside; no box around a bar (Expand) | `cut`, `paint`, `make_health_hud.py` there | 1.4.0
- No hit or danger color of the figure, letters and bars is white or pale, also on the way (Expand) | `color_limb` there, test "no hit or danger color is white" | 1.6.0
- One HUD static of ours, there while BHS's display is on: above 32 HUD statics the engine's sort may mix their order. It must be younger than BHS's last bar | `update_ours` | 1.6.0
- The PSY line is ours, so it stays with a window open; it shows only while `m_ui_psy_bar_show` is true, which we never write (Wearable Devices does) | `update_ours`, test "PSY line" | 1.6.0
- Order: hit, red danger, yellow healing; a steady red letter only when none of them shows. While BHS previews a medicine its bars are not colored | `color_limb`, `update_ours` | 1.4.0
- With Alt held only the mags mod moves a mag; our double-click and the game's do nothing to it | `double_click` | 1.2.2
- A craft tick shows only when the window itself would allow the craft: unlocked, toolkit, all parts (carried not belt, workshop stash, stashes in range) | `can_craft`, `count_items` in `uip_craft_marks` | 1.5.0
- Every listed cell gets its marks set again, shown or hidden: cells are reused between categories | `mark` | 1.5.0
- With its switch off a 1.5.0 patch behaves as the game; with the separate mod it replaces enabled it patches nothing | `enabled`, `on_game_start` / `on_mcm_load` in `uip_craft_marks`, `uip_mcm_tab_mcm`, `uip_save_name` | 1.5.0
- The save count rises only on a confirmed save and travels in the save | `SaveFile` patch, `save_state` in `uip_save_name` | 1.5.0
