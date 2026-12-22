# UI Rework - Wearable Slots

Goal: show and control what Wearable Devices says is worn, in a row of slots in the UI Rework inventory.

## Decisions

- UI cells only, no engine slots (Expand, 2026-12-22): slot 14 is script animations, 15 is WearableDevices; nothing is saved.
- Five slots: bracer, forearm (Promin), wrist (watch / Vektor), side (glowstick), accessory (WD slot id `patch`: patch or
  photo). WD's two crossed accessory cells are placeholders, so no slot for them (**fixed**).
- Promin modules have no slots: markers (filled = installed, hollow = free bay), tooltip lines, install by drag onto the
  worn Promin; removal through WD's own menu or window (**fixed**).
- Show wearable slots: **MCM**, on. Off, or a UI Rework style without our background: original layout, worn items stay in
  the grid. On: worn items leave the grid in inventory, loot and trade; the repair window keeps them (**fixed**).
- Forearm, side and accessory show UI Rework's lock while no bracer is worn (**fixed**).
- Slot labels follow UI Rework's own label option (`use_inv_labels`).
- Glowstick: double-click still goes to the detector slot; drag to the side slot wears it (**fixed**).
- Worn state is compared every 200 ms while the inventory is open (**fixed**, `POLL_MS`).
- First version covers style 3 (`_alt_bg`), horizontal. The other five backgrounds wait for Expand's yes on the look.

## How it works

- `ui_wearable_slots.script` wraps `UIInventory` methods in `on_game_start` and moves UI Rework's windows at runtime
  (no DXML, no copied files). `find_missing()` turns the patch off with a `[UIWS]` log line when a needed function is gone.
- `tools/make_background.py` draws the background (and the marker pictures) from the installed UI Rework sheet,
  `tools/make_layout.py` writes the three XML files. Sizes in both and the offsets at the top of the script belong together.
- Unit tests: `tests/unit/slots_test.lua`. In-game test list: `tests.md`.

## Dependencies and conflicts

- Requires UI Rework G.A.M.M.A. Style (1.6.3 beta) and WearableDevices 0.10.2.
- The background is derived from UI Rework's texture: ask its author or credit them before publishing.

## Related installed mods

- UI Rework G.A.M.M.A. Style: `ui_inventory.script`, `utils_ui.script`, layout.
- WearableDevices: `wd_slots`, `d_bracer`, `d_promin`, `wd_customize`, `wd_inspect.run_swap`.
- 447- FDDA Redone: wraps `ParseInventory`, `On_CC_DragDrop`, equip actions.
- DeadTorch, fix-hd-inventory-icon-pos (`zzzz_loot_searching.script`): wrap `ParseInventory`.
- 468- Inventory Antifreeze: patches `UICellContainer`.

## Open items

- In-game test by Expand (`tests.md`), then the other five backgrounds.
