# In-game tests

Setup: UI Rework, WearableDevices and this mod enabled (the old separate mods disabled); UI Rework inventory style 3, horizontal weapons.

1. Open the inventory: row under the weapons, frames match the cells, nothing overlaps the F1-F4 row, belt or stats.
2. Bolt and grenade slots (moved down): click, drag, hover.
3. No bracer: locks on forearm, side, accessory. Drag the Promin there: "Wear the bracer first".
4. Put on and take off each device by drag and by double-click; it leaves and returns to the grid; the arm shows it.
5. Right-click on worn devices: WD's own actions (detach, customize, battery, remove module).
6. Promin: markers, tooltip, install a module by drag, remove it by right-click.
7. Glowstick: side slot by double-click, detector slot by drag, and from one to the other.
12. Weapon condition bars sit under their cells: both weapons, after equip and swap, MCM "Show wearable slots" off and on.
8. Loot a box with "put all": worn devices stay. Trade: worn devices are not in the list.
9. Drop a worn device on the ground. Save and load with devices worn.
10. MCM "Show wearable slots" off and on, reopen the inventory each time. Off: original layout.
    Each UI Rework style (1, 2, 3), horizontal and vertical; switch without restarting (autotest `uiws`).
11. Log: no `[UIWS]` line and no Lua error.

## Other patches

13. MCM page: every installed patch has its option, names and hints show in English and Russian, values survive reopen.
14. Health preview: hover a medkit in the inventory and on the quick wheel; switch off: no preview.
15. Camo dot and grenade names: on and off, reopen the inventory each time.
16. Level change: screen fades to black and back; switched off: as before.
17. Tolerance lines and wheel dots after using a medicine twice; with the worn Promin's tooltip too.
18. Context menu: entries of installed mods have icons.
19. PDA message background: one short and one long message at once. Panels cover icon and text, text is not dimmed, the
    space between two messages is not darker or lighter, no hard edge left or below, they fade with the text.
20. The same with PDA Expanded's larger portraits, two-row header and "header above the text", and on Quark and the modded exes.
21. Strength 10, 30, 80 and the switch off: the next message follows without a reload. Messages stand where they stood before.
    "Align PDA messages" on: the left edges of the message's and the health display's shadows meet, nothing is cut off at the
    screen edge. Off: messages jump back at once.

## Mag slots

Setup: UI Rework, a Mags Redux version, this patch.

22. Inventory: the strip sits over the top of the grid, S/M/L slots match the outfit, backpack and pouches; put on or
    take off a pouch: the number follows. More than one row of slots: two rows, no overlap, nothing cut off.
23. Double-click a spare mag, then its slot; the same by drag. Loadout full: message, nothing moves. Sound plays once.
24. 2x2 drum mag: the slot is two cells wide and normal again after taking it out. Three-high mags fit their slot.
25. Rounds on each mag match the tooltip, also after reloading and loading rounds by hand. Drop rounds on a slot and a
    slot on a weapon: they load. Right-click a slot: the mag actions.
26. Loot a stash and trade: strip shown, double-click there still moves spare mags, loadout mags cannot be moved or sold.
27. Repair window, MCM switch off, small icons, another UI Rework style, other resolution: grid at its own size and place.
28. Together with Wearable Slots. Log: no `[UIMS]` line, no Lua error.
29. Sorting tabs: the number in brackets counts the loadout mags and worn devices of that tab, and does not change when
    a mag goes in or out of the loadout. Other tabs do not count them.
30. Shift+click a loaded mag in a slot: it unloads, the round count follows.
31. Health preview: hover a medkit, switch the BHS HUD with its key several times (also while hovering), hover and leave
    again, inventory and wheel: no crash, the bar shows the real health after leaving.
32. With healing tolerance the preview of the same medkit is smaller than without; stacking off in Pharmacokinetics: full.
33. Health preview: hover a medicine at the edge of the grid, move straight out: the bar shows the real health within a
    moment; back on the same medicine: the preview returns. The limbs may keep their preview (BHS does that).
34. Hover a wearable device in the backpack, leave the grid straight from it, return: its slot lights up again.
