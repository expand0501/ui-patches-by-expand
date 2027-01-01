# In-game tests

Setup: UI Rework, WearableDevices and this mod enabled (the old separate mods disabled); UI Rework inventory style 3, horizontal weapons.

1. Open the inventory: row under the weapons, frames match the cells, nothing overlaps the F1-F4 row, belt or stats.
2. Bolt and grenade slots (moved down): click, drag, hover.
3. No bracer: locks on forearm, side, patch. Drag the Promin there: "Wear the bracer first".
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

## 0.7.1: trade grid and suit change

Restart the game first (new script file).

35. Trade: no grid lines between the deal rows, the buy / sell row and the item list, on both sides; then inventory and
    loot: the whole grid is back. The same with small icons.
36. Loadout with medium mags, change to another suit with enough medium slots: the mags are in their slots, also with the
    dressing animation. Then take the suit off and put it on again.
37. Change to a suit with fewer slots, with full and empty mags in the loadout: the ones with the most rounds are in, the rest
    is in the backpack and stays there when a pouch is put on later.
38. Change the resolution with a save loaded, then get a PDA message: its background starts where the health display's does.
39. Suit on, loadout full: take a pouch off and put it on again: its mags stay in the backpack.
40. Raise the arm with the Promin, open the inventory, put a module in: move the cursor off the Promin and back: its tooltip
    lists the module. Take the Promin off: no module lines in the tooltip.

## Default inventory (0.8.0; profile `Claude Test without UI rework`)

41. Open the inventory: wearable row between the lower slots and the quick slots; icons, bars, labels and highlights sit in
    their frames; artefact slots (with more than 5: the scroll arrows beside them), locks and stats look right; no seam above the stats.
42. Repeat 2-9 and 12: drag, double-click, right-click, locks, Promin markers, glowstick, loot, trade, repair.
43. Mag slots: strip above the grid in inventory, loot and trade; as wide as the grid; none in repair. Drag and double-click.
44. MCM "Show wearable slots" and "Show magazine slots" off and on, reopen each time. Off: the game's own layout and picture.
45. Item tooltips: all stat icons sharp. Grenades without names, camo dot beside the gun name.
46. Enable UI Rework again (restart): tests 1 and 10, both slot patches as before.
47. Restart the game. Debug spawn menu, pistols, and the inventory: the Colt M1911 Anarchy and the Korth are as big as the other
    pistols (one cell), picture not cut off.
48. After the cleanup, with a little tolerance to a medicine: its tooltip in the inventory has the tolerance line and the quick wheel
    its dot under the pictogram. Open and close the pause menu, look again: the same, in the inventory and in tooltips outside it.

## Aligned health display (1.3.0)

49. UI Rework, then the default interface: all bars and icons start and end at the same edges, white limb bars sit in the middle of their closed red
    frames (no line at the end, edge rows a little darker), letters start and end with the white of the bars,
    the cross, PSY and stamina signs are under each other. Radiation: squares on top, gone when clean.
50. MCM: background 0, 30, 80 % and the radiation bar off and on, at once. Aligned display off, load a save: the installed display is back.

## Health warnings (1.4.0)

51. Danger (head or torso at 3 or less): body part, letter and bar pulse dark to bright red. Hit: they blink bright, dark, bright red, lost part
    of the bar lighter, fades in 1 s; no white in either. Only temporary healing left
    (head, torso): body part and bar pulse yellow, the letter stays white. Weak arm or leg: steady red letter. MCM switch off: none of it, at once; the figure keeps its colors.
52. During a warning press BHS's display key three times: colors are on top of the bars again a few seconds later. Hover a medkit: preview, no colored bars.

## Body figure (1.6.0)

53. Total health 100 to 0 %: body, cross and health bar go from white to red together from 90 % on, dark lines every 10 % in the bar, slow dark red pulse at 30 % or less.
54. A limb hurt at full health is clearly red inside, its edge has the color of the body; at 0 it is very dark red, not black. On a red body it is darker than the body.
55. Medicine with temporary healing: yellow edge on the limb; each lost point (one per minute) flashes yellow and leaves the limb darker.
56. Display key of BHS: bars only shows the figure, the health bar and the PSY line without letters and signs; off shows nothing; nothing of the old figure is ever seen.
57. Open the inventory, a stash, trade and the PDA: figure, health, PSY, stamina, radiation row and status icons stay, unless the window itself covers them. Closing changes nothing.
58. Wearable Devices, HUD tab, "Psy bar" off: the PSY line is gone, also in the inventory.
