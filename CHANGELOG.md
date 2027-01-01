# Changelog

## 1.6.0-test3

- Aligned Health Display: the body figure shows your health. The whole body goes from white to red as your health drops and pulses at 30% or
  less; a hurt body part turns red inside by itself, the darker the worse, and very dark red at 0. A yellow edge means temporary healing, a
  yellow flash that a point of it wore off.
- Aligned Health Display: health is a thick bar with a cross above PSY and stamina, in the color of the body, with a line every 10%. Everything above it sits a little higher.
- Aligned Health Display: the PSY sign is pale violet, the stamina sign pale green, the radiation sign pale orange.
- Aligned Health Display: the PSY line no longer disappears while the inventory or another window is open.
- Health warnings: a hit blinks bright red, dark red, bright red; critical head or torso pulses between dark and bright red. No more white in them.
- Craft List Marks: the tick is a faded moss green on a dark disc and sits a little higher, so it is easier to see on busy icons.
- Context Menu Extra Icons: an icon for Corpse Dragging's "Pour on the body".
- Aligned Health Display: the dark outline of the PSY and stamina lines is even, 1 pixel above and below. It was heavier
  at the bottom.

## 1.5.0

- New patch, Craft List Marks (ticked): a tick on what you can craft now; ammo for your equipped guns shows the gun name (+1: another
  equipped gun takes it too) and is listed first.
  Disable Crafting UI Tweaks, whose idea it is.
- New patch, MCM Remembers Last Tab (ticked): from the mod of that name, search box fixes by simonwdev. Disable the separate mod.
- New patch, Save Name (ticked): the save window suggests "name - hardsave_N". From Manual Save Auto-Titling; disable it.
- New patch, FPS Counter: current, average and 1% low FPS and frame time in a screen corner; off until you turn it on in MCM.
- New patch, Clean Main Menu (ticked in the installer): no corner logos and no disclaimer in the main menu.
- New patch, Grey MCM Bars (not ticked): neutral grey instead of brownish bars in MCM.
- New patch, Minimal Loading Screen (ticked in the installer): black loading screen and side panels, grey progress bar, loading tips off
  (MCM: Show tips on the loading screen). Replaces the separate GAMMA Minimal Loading Screen mod: disable that one. Tip suppression as in
  LCKR's Main Menu & MCM UI Tweaks.
- Aligned Health Display: the limb letters are bigger and bolder. The limb bars have a closed frame instead of a white line at the end, which stuck
  out when the bar was full, and the soft edges of the original display are back. The radiation sign is bigger and clearer.

## 1.4.4

- PDA Message Background is off by default: turn it on in MCM (Dark background behind messages). If you never changed this setting, the
  background disappears with this update.

## 1.4.3

- MCM page reordered into four headed sections: health display, inventory, medicine tolerance, PDA messages and screen. Names and hints are
  shorter, every hint says when a change applies, and the settings of a switch are hidden while it is off. Your saved settings are kept.
- Aligned Health Display: the body figure is the same white as the bars. Before, it was slightly darker and pinkish.

## 1.4.1

- Aligned Health Display: the stamina sign is a solid bolt, as heavy and bright as the PSY sign. In 1.4.0 it was thin and partly grey.

## 1.4.0

- Aligned Health Display, health warnings (MCM switch, on): the head's or torso's letter and bar pulse red at 3 points or less, a limb that was
  hit is red for a second with the lost part in lighter red, the bar pulses yellow when the head or torso has only temporary healing left, and
  the letter of an arm or leg stays red while it is weak enough for a penalty.
- All its pictures have twice the resolution: sharp on 1440p and 4K screens. The body figure has smooth edges and stands in the middle.
- The radiation sign lines up with the PSY and stamina signs, radiation shows whole squares only, the letters are brighter, and there is more
  space above the letters and below the feet.
- The health bars are the same solid white as the PSY and stamina bars. Before, the red behind them showed through.
- Mag Slots: with Mags Reloaded Fork by Priler, its hotkeys (load, unload, loadout) now work on magazines in the slots too. Before,
  a magazine could not be taken out of the loadout with the key.

## 1.3.0

- New option Aligned Health Display: one layout of the Body Health System display for UI Rework and the default interface. All bars and icons
  start and end at the same edges, PSY health is a line at the bottom with its own icon, like stamina.
- Radiation is shown as squares at the top, only while you have radiation, and turns red as it rises (MCM switch).
- The dark plate behind the display can be made darker or removed (MCM, 0 to 80%).
- Without this option, or with it off in MCM, the display of the installed interface stays as it was.

## 1.2.2

- Mag Slots: Alt+click (the mags mod's shortcut) on several magazines in quick succession now moves every one of them. Before, a second click within
  0.4 seconds put its magazine into a slot and straight out again, back to the end of the backpack. The same in the loot and trade windows,
  where that click also moved the magazine to the other side.

## 1.2.1

- Mag Slots: magazines loaded with 7.62x51 AP rounds show AP again. The rounds' short name was the whole long one, which did not
  fit on a magazine; it is now 7.62x51 AP, like the FMJ one, everywhere the game shows the short name.

## 1.2.0

- Mag Slots: new setting "Hide caliber on magazines": FMJ instead of 5.56x45 FMJ, in the magazine slots (default), in the inventory, in both
  or nowhere. Needs the ammo names of UI Rework or Item UI Improvements.
- Mag Slots: new setting "Magazine slot size": Auto (as before) or 60 to 150% of a backpack cell. It also decides how many slots fit in a row.
- Mag Slots: magazines that fit the gun under the cursor now light up as clearly as items in the backpack, and so does the free slot for a spare magazine.
  Before, the light was almost invisible.

## 1.1.1

- Mag Slots: the ammo name and the round count stay inside the magazine slot. A name too long for the slot goes on in a second line.

## 1.1.0

- Mag Slots: magazines in slots show the ammo name and the round count like magazines in the backpack, with the labels and settings of
  UI Rework or Item UI Improvements. Without them the count alone is shown.
- Mag Slots: the round count shows the capacity too, 20/30 instead of 20.

## 1.0.3

- Mag Slots and Wearable Slots: no more empty rows at the top of the backpack grid when another mod fills the grid with its own item list.

## 1.0.2

- Mag Slots: in the default inventory the slots use the full width of the backpack panel. Slots for 14 columns fit in one row; before, the
  last one stood alone in a second row.

## 1.0.1

- Mag Slots: no more empty second row above the backpack grid. When the slots fit in one row, they take the height of one row, and the
  grid gets a row back. It happened with slots for 12 to 14 columns (a wide drum or box magazine takes two or three).

## 1.0.0

First public release: twelve optional interface patches in one installer.

- Wearable Slots: inventory slots for Wearable Devices. Drag or double-click to put devices on and take them off. Needs WearableDevices 0.10.2.
- Mag Slots: slots for loadout magazines above the backpack grid, also in the loot and trade windows. Magazines go back into the loadout after a suit change. Needs a Mags Redux version.
- No Grenade Names: no names written over grenade and mine icons. Needs UI Rework G.A.M.M.A. Style or Item UI Improvements.
- SVUI HD Stat Icons: sharper stat icons in item tooltips. Needs G.A.M.M.A.
- Trade Grid Fix: no grid lines around the buy and sell buttons. Needs UI Rework G.A.M.M.A. Style.
- Pistol Icon Size: normal icon size for the Colt M1911 Anarchy and the Korth. Needs GAMMA Overhaul for Attachable Tacticoolness.
- Camo Dot Position: the camouflage dot no longer covers the gun name. Needs 3D Shader Scopes.
- Health Use Preview: shows your health after using the medicine under the cursor. Needs Body Health System.
- Pharmacokinetics Tolerance: drug tolerance in tooltips and the quick wheel. Needs Gameplay Pharmacokinetics.
- Context Menu Extra Icons: icons for right-click entries that have none. Needs Context Menu Overhaul.
- PDA Message Background: a dark background behind PDA messages on the HUD.
- Transition HUD Fade: fade to black on level changes.

Wearable Slots and Mag Slots work in the default inventory and in UI Rework G.A.M.M.A. Style.
Settings are in MCM. Safe to add and remove mid-playthrough. Disable the older separate versions of these patches.

## 0.8.1

- Wearable Slots, Mag Slots: with SortingPlus (part of GAMMA) a slot no longer stays lit after the cursor leaves the item.
- Wearable Slots: double-click in the item picker also works for stacked wearables, such as the Promin.
- Mag Slots: magazine icons keep to their slots in Anomaly without Item UI Improvements.
- Mag Slots: Shift+click no longer unloads a magazine during a trade.
- Mag Slots: magazines that fell out on a suit change are forgotten when you switch the option off, load another save or
  take them out by hand. Before, they could go back into the loadout much later.
- Health Preview: also shows for the next item of a stack, for an item in another container and after the health display is rebuilt.
- Tolerance Display: the MCM option is now called "Show dot above tolerance level" and goes up to 99. At 100 no dot could ever appear.

## 0.8.0

- Wearable Slots and Mag Slots now also work in the default inventory (plain Anomaly and GAMMA), not only in UI Rework
  G.A.M.M.A. Style. The mod sees by itself which one you use. In the default inventory the weapon and body armor slots are a bit
  shorter to make room for the wearable row.
- New installer option Trade Grid Fix (UI Rework only): the grid lines no longer run on above and below the row of the buy and
  sell buttons.
- New installer option Pistol Icon Size (GAMMA Overhaul for Attachable Tacticoolness only): the icons of the Colt M1911 Anarchy
  and the Korth are no longer twice as big as those of the other pistols.
- Wearable Slots: the arrows of Artefacts Belt Scroller move with the artefact slots.
- SVUI HD Stat Icons: also for GAMMA without UI Rework.
- Mag Slots: magazines stay in their slots when you change to another suit that has room for them. They used to fall into
  the backpack, because the mags mod counts the slots while no suit is worn. If the new suit has fewer slots, the magazines with the
  most rounds go in first.
- PDA Message Background: messages stay aligned with the health display after a change of resolution or language.
- Wearable Slots: the tooltip of the worn Promin always lists its current modules.
- Corrected the English hint of the MCM option "Show dot from tolerance level".
- Tolerance Display: with D.O.G.M.A. installed, the tolerance lines no longer disappear from some tooltips after the pause menu.
- Wearable Slots: a change refreshes the inventory once, not twice.

## 0.7.0

- Wearable Slots: now work with all three UI Rework inventory styles, with horizontal and vertical weapons. With vertical
  weapons the weapon and armor slots are a little shorter and the slots under them sit higher.

## 0.6.0

- PDA Message Background: messages stand slightly further left, so their dark background starts at the same place as the
  one of the health display. New MCM option "Align PDA messages with the health display" (on).

## 0.5.7

- Health Use Preview: the health bar shows the real health again when the cursor leaves the backpack grid straight from a
  medicine.
- Wearable Slots: the matching slot lights up again when the cursor leaves the grid and returns to the same device.

## 0.5.6

- Tolerance Display: turns itself off when Gameplay Pharmacokinetics is not installed, so MCM writes no error lines to the
  log.

## 0.5.5

- Health Use Preview: no MCM error lines in the log when Gameplay Pharmacokinetics is not installed.
- PDA Message Background: a long place name in the header of a short message no longer sticks out of the dark panel. Needs
  PDA Expanded 2.14.5. Not tested in game (offline unit tests only).

## 0.5.4

- Health Use Preview: fixed a possible crash after the Body Health System HUD was switched while the preview was in use.
- Health Use Preview: healing over time now takes the drug tolerance of Gameplay Pharmacokinetics into account.
- Mag Slots: Shift+click on a loadout magazine unloads it, as in the backpack grid.

## 0.5.3

- Mag Slots, Wearable Slots: the weight of a sorting tab counts the loadout magazines and worn devices that belong to it.

## 0.5.2

- Mag Slots: the slots start at the left edge of the grid again, in line with its columns.

## 0.5.1

- Mag Slots: every row of slots is centred, the gaps above and below the strip are equal, and the round count sits at
  the bottom of its slot.

## 0.5.0

Not tested in game yet.
- New patch: Mag Slots. A strip above the backpack grid shows one slot per magazine your loadout can hold (S, M, L), with
  the loaded magazines and their rounds. Loadout magazines leave the grid. Works in the inventory, loot and trade; on/off
  switch in MCM.

## 0.4.0

Tested in game automatically on Quark (`docs/history.md`); not yet on the plain modded exes.
- New patch: PDA Message Background. A soft dark panel behind every PDA message on the HUD, with an on/off switch and
  a strength slider in MCM (10-80 %, default 30 %, the look of UI Rework's "Alternative BHS Style").

## 0.3.0

Not tested in game yet.
- Renamed to "UI Patches by Expand". Now also includes BHS Use Preview, Context Menu Overhaul Extra Icons,
  Pharmacokinetics Tolerance Display and Transition HUD Fade.
- One MCM page with new on/off switches: health preview, camo dot, grenade names, transition fade.
  Saved settings of earlier test versions reset to defaults.

## 0.2.2

Not tested in game yet.
- Renamed to "UI Rework by Sota - Patches by Expand" (was "UI Rework - Wearable Slots"). Saved settings are kept.
- Installer and readme text: where the camo dot goes when the name line has no room.

## 0.2.1

Not tested in game yet.
- The camo dot fix is now maintained as part of this pack (no separate mod). No change in behaviour.

## 0.2.0

Not tested in game yet. Includes the 0.1.2 changes.
- The zip is now an installer (FOMOD) with four optional parts: wearable slots, no grenade names, SVUI HD stat icons,
  3DSS camo dot position.

## 0.1.2

Not tested in game yet.
- Weapon condition bars sit under their weapon cells again.
- Double-click puts on every wearable device, the glowstick included (drag it to the detector slot as before).

## 0.1.1

First delivered test version, not tested in game.
- Slot labels, shown when UI Rework's own slot label option is on.

## 0.1.0

Internal build, not delivered.
- Row of five slots (bracer, forearm, wrist, side, patch) between the weapons and the quick slots.
- Drag and drop and double-click to put on and take off; worn items leave the backpack grid.
- Lock on slots that need the bracer; markers and tooltip lines for the Promin's module bays; modules install by drag.
- MCM switch "Show wearable slots".
- Only the horizontal weapon layout with the third UI Rework inventory style (`_alt_bg`).
