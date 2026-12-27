"""Builds the upper part of the default inventory's slot panel (plain Anomaly and GAMMA) with the wearable row.

Usage (workspace root): python mods/ui-patches-by-expand/tools/make_background_game.py
Reads  <GAMMA>/mods/G.A.M.M.A. Accurate Defense Values/.../ui_actor_menu.dds (never changed)
Writes src/gamedata/textures/ui/ui_wearable_slots_game.dds and reports/wearable-slots-mockup/bg_ui_wearable_slots_game.png.
Only the slots are drawn (to row END): below them the game keeps its own picture, the stat icons differ between mods.
The hatch repeats every 25 px (nearly at 42, 469 and 561 px): only such pieces are taken out, so it stays unbroken. 2 px = 1 UI unit in height.
"""
from pathlib import Path
import numpy as np
from make_background import PATHS, load, write

SRC = Path(PATHS['mo2'] + '/mods/G.A.M.M.A. Accurate Defense Values/gamedata/textures/ui')
ORIGIN, WIDTH, END = (1620, 0), 684, 1130
CUT = (400, 450)                     # taken out of the weapons and the armour: the slots under them move up
QUICK = (853, 976)                   # quick slot panel with its dark edge
QUICK_SHIFT = 56
WEAR_Y = 803                         # wearable frames: the quick slot panel, made smaller
WEAR_CUT = 25                        # rows taken out of it
WEAR_X = [(20, 191), (206, 377), (392, 471), (486, 565), (581, 660)]  # inside of the frames
INSIDE, EDGE = (20, 660), 4          # inside of the panel, dark edge around it
LOCK, LOCK_TO = (1892 + 25, 1702 + 28, 72, 72), (720, 0)  # padlock of the game's artefact lock picture
BELT_TOP, BELT_BOTTOM = (1000, 1048), (1082, 1130)  # rows kept of the artefact slots


def shorten(part, size):
    """Takes rows out of the middle."""
    top = size // 2
    return np.concatenate([part[:top], part[len(part) - size + top:]])


def build(a):
    out = np.zeros((END, WIDTH, 4), np.uint8)
    up = CUT[1] - CUT[0]
    out[:CUT[0]] = a[:CUT[0]]
    out[CUT[0]:QUICK[0] - up] = a[CUT[1]:QUICK[0]]
    # panel border at both sides, plain between the frames
    first = END - (BELT_TOP[1] - BELT_TOP[0]) - (BELT_BOTTOM[1] - BELT_BOTTOM[0])
    y0 = QUICK[0] - up
    out[y0:first] = a[900]
    out[y0:first, 19:661] = (14, 14, 14, 255)
    frame = shorten(a[QUICK[0]:QUICK[1], INSIDE[0] - EDGE:INSIDE[1] + EDGE], QUICK[1] - QUICK[0] - WEAR_CUT)
    for x0, x1 in WEAR_X:
        part = shorten(frame.transpose(1, 0, 2), x1 - x0 + 2 * EDGE).transpose(1, 0, 2)
        out[WEAR_Y:WEAR_Y + len(part), x0 - EDGE:x1 + EDGE] = part
    out[QUICK[0] + QUICK_SHIFT:QUICK[1] + QUICK_SHIFT] = a[QUICK[0]:QUICK[1]]
    out[first:first + BELT_TOP[1] - BELT_TOP[0]] = a[slice(*BELT_TOP)]
    out[END - (BELT_BOTTOM[1] - BELT_BOTTOM[0]):] = a[slice(*BELT_BOTTOM)]
    # the two panels are one now: no round corners between them
    out[y0:first + 20, :19] = a[900, :19]
    out[y0:first + 20, 661:] = a[900, 661:]
    return out


def padlock(sheet):
    """The padlock alone: the game's picture has a slot frame around it."""
    x, y, w, h = LOCK
    g = sheet[y:y + h, x:x + w, 0].astype(float)
    return np.dstack([np.full((h, w, 3), 66, np.uint8), ((g - 34) / 24 * 255).clip(0, 255).astype(np.uint8)])


def main():
    source = load('', SRC)
    a = np.ascontiguousarray(source[ORIGIN[1]:ORIGIN[1] + 1536, ORIGIN[0]:ORIGIN[0] + WIDTH])
    sheet = np.zeros((2048, 1024, 4), np.uint8)
    sheet[:END, :WIDTH] = build(a)
    x, y = LOCK_TO
    sheet[y:y + LOCK[3], x:x + LOCK[2]] = padlock(source)
    write(sheet, 'ui_wearable_slots_game')


main()
