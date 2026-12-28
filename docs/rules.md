# Rules: what must always be true

From the review of 2026-12-28, kept since 0.8.1. Numbers: `reviews/2026-12-28-full-review-0.8.0.md`.

- A cell we light outside its own container goes out on the next hover change, with SortingPlus too | `light_cell`, `highlight` in `ui_mag_slots` (`gui.highlight_set`) | 1
- After changing a container's `grid_size`, its existing cells get it before they are filled | `show_slot` | 2
- The health preview follows the item under the cursor, not the inventory's focus events | `check_hover` | 3
- `thrown_out` holds only mags that are out since the last suit change; a mag seen in the loadout leaves it | `update_strip`, `load_settings`, `on_game_start` | 6
- Loadout mags and worn devices never enter the actor's grids, also when another mod refills them; the repair window keeps them | `ParseInventory` patch, `filter_refill` in both slot scripts | 1.0.3
- A slot shows one round count: the label of the item icon mod, or ours when that label is not drawn; ours never lies on its ammo name | `add_labels`, `show_slot` | 1.1.0
- Every label of a slot lies inside the frame's black rim, whatever the font; too wide: next line; too many lines: the name goes, the count stays | `fit_labels` | 1.1.1
