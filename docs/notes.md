# Design notes

## Body figure (built in 1.6.0; Expand, 2027-01-01)

First idea: `figure-a-mockup.png` (every part the shade of its limb, total health a line). Expand liked the layout, but low total health did not
show on the figure. Chosen from 8 ideas: **body color**, the whole figure goes white to red with the total health (smooth, from 90 % on). Then:
- A hurt limb as a darker shade of the body looked only greyish on a white body: it turns red by itself. Of no edge / edge in the body's color /
  bright red edge Expand took the last one ("C"): the second one dims with the body and its white makes thin arms look healthy. Later he dropped the bright
  edge: bright means healthier here. Of no edge / dark red / body color / bit darker he took **body color**; inside at 0 (70,8,8) instead of black.
- Hit and danger colors have no white: a hit is bright, dark, bright red, so that it shows on a red body too.
- Refused: layouts without the limb bars (one column, gauges, side lines).
- Radiation stays squares on top. Lines from the panel's top at 1080: PSY 177, stamina 191; all above moved up 14.
- Total health: a thin line did not stand out (Expand). Of thick bar / bar and number / on top / blocks / upright he took the bar in its place, but only as thick as
  the cross: 10 rows with its rim, 165-174. The mockup's 12 rows and bigger cross were too much. A solid slab up to the rim looked rough: of four polished
  versions (flat with a gap / light frame / 10 cells / bright end) he took the one built like the PSY and stamina lines: rim, dark gap, flat bar of 6 rows. Lines: of 4 / 5 / 10 parts and soft lines he took **10 parts, dark gaps**.
- Signs: PSY pale violet, stamina pale green, radiation pale orange (its squares unchanged; refused: pale yellow, the squares' color), the cross stays in the color of the body, lines white. Refused: tinted lines, blue and sand, a cross
  that is always pale red.
- Inventory: the engine draws its PSY bar in the main HUD window, which every dialog hides (`CDialogHolder::StartMenu`); HUD statics and SidHUD's radiation row stay. So the
  PSY line is a picture of our static too. The engine's own bar stays under/over it: its switch `m_ui_psy_bar_show` belongs to other mods (Wearable Devices), we only read it.
  Status icons hide in `main_hud_shown()`; base GAMMA's "G_FLAT's Status Icons Always Shown" already keeps them, nothing of ours is needed.

