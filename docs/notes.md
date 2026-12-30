# Design notes

## Figure A: the body figure shows the limbs (saved for later, Expand, 2026-12-30)

Picture: `figure-a-mockup.png` (top: now, bottom: Figure A). Not built; Expand wants to come back to it.

**Problem.** The figure drains from the top with the total health (`db.actor.health`), which BHS keeps apart from the limbs' points. A healthy
head looks lost at 85 % health, and the figure is all white while a leg is nearly gone. Coloring hurt parts on today's figure was refused for that reason.

**Design.**
- Every body part has the shade of its own limb's health, from white (215) to the dark red of lost health (60, 37, 37). The hit, danger and healing
  colors of the warnings also go on the part.
- Total health is a line with a cross sign, like PSY and stamina, above them. Proposed: it pulses red when low.
- Lines from the top of the panel, in pixels at 1080 lines: health 163, PSY 177, stamina 191 (both as now).
- Everything above the lines moves up 14 pixels, radiation too. **Radiation stays as it is: squares, on top** (Expand).
- Limb bars and letters stay. A compact version without them was shown; exact health and the medicine preview would be lost.

**Open.** Whether total health as a thin line is visible enough in a fight; the danger limit of that line; an MCM switch or not.

**How.** One picture per body part from `FIGURE` in `tools/make_health_hud.py` (parts 0 head, 1-2 torso, 3-4 arms, 5-6 legs), shown like the
warnings' own static and made again after BHS remakes its HUD; `bhs_health` becomes a horizontal line in `patch_bars`.
