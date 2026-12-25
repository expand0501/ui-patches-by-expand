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
10. MCM "Show wearable slots" off and on, reopen the inventory each time. Switch UI Rework to another style and to vertical: original layout.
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
