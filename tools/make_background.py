"""Builds the six inventory backgrounds with the wearable row from the installed UI Rework sheets.

Usage (workspace root): python mods/ui-patches-by-expand/tools/make_background.py
Reads  <GAMMA>/mods/UI Rework .../textures/ui/ui_actor_menu{,_alt,_alt_bg}.dds (never changed)
Writes src/gamedata/textures/ui/ui_wearable_slots*.dds and reports/wearable-slots-mockup/bg_*.png (previews).
Everything is redrawn from measured frames: 2 px = 1 UI unit; the hatch (8 px period) is drawn again after resizing.
"""
import json
import struct
import subprocess
from pathlib import Path
import numpy as np
from PIL import Image

MOD = Path(__file__).resolve().parents[1]
ROOT = MOD.parents[1]
PATHS = json.loads((ROOT / 'workspace.paths.json').read_text(encoding='utf-8-sig'))
SRC = Path(PATHS['mo2'] + '/mods/UI Rework G.A.M.M.A. Style v1.6.3_beta1_ds/gamedata/textures/ui')
ORIGINS = {False: (1019, 0), True: (1701, 2050)}   # inventory_back / inventory_back_vert in the source sheet
STYLES = {1: '', 2: '_alt', 3: '_alt_bg'}          # color_settings.use_alt_inv
SHEET = (1024, 2048)
X0, X1 = 25, 669                     # outer left / right edge of the slot frames
# source frames (x0, y0, x1, y1)
WEAPON, BELT = (25, 444, 669, 656), (25, 1016, 149, 1140)
QUICK_ROW, QUICK_SHIFT = (0, 876, 694, 980), 56
# new frames
WEAPONS = [(444, 636), (640, 832)]
WEAR_Y = (836, 928)
WEAR_X = [(25, 197), (203, 375), (381, 473), (479, 571), (577, 669)]
BELT_Y = (1040, 1140)
# vertical weapons: (source frame, new frame); weapons and armour 40 px shorter, the slots under them 40 px higher
VERTICAL = [((x0, sy0, x1, sy1), (x0, y0, x1, y1))
            for x0, x1 in ((25, 235), (459, 669))
            for sy0, sy1, y0, y1 in ((12, 656, 12, 616), (660, 764, 620, 724), (768, 872, 728, 832))]
VERTICAL += [((239, sy0, 453, sy1), (239, y0, 453, y1))
             for sy0, sy1, y0, y1 in ((12, 116, 12, 116), (120, 332, 120, 332), (336, 656, 336, 616), (660, 872, 620, 832))]
CORNER = 40                          # frame border + inner shade, kept unscaled


def split_hatch(a, box):
    """Frame -> (shade without hatch, hatch value everywhere, alpha), hatch phase."""
    x0, y0, x1, y1 = box
    g, al = a[y0:y1, x0:x1, 0].astype(float), a[y0:y1, x0:x1, 3]
    h, w = g.shape
    yy, xx = np.mgrid[y0:y1, x0:x1]
    mid = (slice(h // 2 - 8, h // 2 + 8), slice(w // 2 - 8, w // 2 + 8))
    best = min(((g[mid][((xx + s * yy) % 8 == p)[mid]].mean(), s, p) for s in (1, -1) for p in range(8)))
    _, s, p = best
    m = (xx + s * yy) % 8 == p
    base, line = g.copy(), g.copy()
    cols = np.arange(w)
    for r in range(h):
        base[r] = np.interp(cols, cols[~m[r]], g[r][~m[r]])
        line[r] = np.interp(cols, cols[m[r]], g[r][m[r]])
    return base, line, al, s, p


def index(n_src, n_dst, c):
    """Nine-slice map for one axis: corners 1:1, middle stretched."""
    c = min(c, n_dst // 2, n_src // 2)
    mid = np.linspace(c, n_src - c - 1, max(n_dst - 2 * c, 0)).round().astype(int)
    return np.concatenate([np.arange(c), mid, np.arange(n_src - c, n_src)])


def draw(out, parts, box):
    base, line, al, s, p = parts
    x0, y0, x1, y1 = box
    ix, iy = index(base.shape[1], x1 - x0, CORNER), index(base.shape[0], y1 - y0, CORNER)
    grid = np.ix_(iy, ix)
    yy, xx = np.mgrid[y0:y1, x0:x1]
    g = np.where((xx + s * yy) % 8 == p, line[grid], base[grid]).round().clip(0, 255).astype(np.uint8)
    a = al[grid]
    out[y0:y1, x0:x1] = np.dstack([g, g, g, a])


def load(suffix, src=SRC):
    """Uncompressed BGRA sheet -> RGBA array (PIL takes minutes on these)."""
    raw = (src / f'ui_actor_menu{suffix}.dds').read_bytes()
    h, w = struct.unpack('<II', raw[12:20])
    assert struct.unpack('<I', raw[88:92])[0] == 32, 'not a 32-bit DDS'
    return np.frombuffer(raw, np.uint8, h * w * 4, 128).reshape(h, w, 4)[:, :, [2, 1, 0, 3]]


def bottom_part(a, out):
    """Wearable row, quick slots and belt: the same for both weapon layouts."""
    belt = split_hatch(a, BELT)
    for x0, x1 in WEAR_X:
        draw(out, belt, (x0, WEAR_Y[0], x1, WEAR_Y[1]))
    x0, y0, x1, y1 = QUICK_ROW
    out[y0 + QUICK_SHIFT:y1 + QUICK_SHIFT] = a[y0:y1]
    for i in range(5):
        draw(out, belt, (25 + i * 130, BELT_Y[0], 149 + i * 130, BELT_Y[1]))


def horizontal(a):
    out = a.copy()
    out[440:1144] = a[440]           # a row between frames: gap (and panel border) across the width
    weapon = split_hatch(a, WEAPON)
    for y0, y1 in WEAPONS:
        draw(out, weapon, (X0, y0, X1, y1))
    bottom_part(a, out)
    return out


def vertical(a):
    out = a.copy()
    out[8:1144] = a[656]
    for source, target in VERTICAL:
        draw(out, split_hatch(a, source), target)
    bottom_part(a, out)
    return out


def write(sheet, name):
    work = ROOT / 'reports/wearable-slots-mockup'
    work.mkdir(parents=True, exist_ok=True)
    png = work / (name + '.png')
    Image.fromarray(sheet).save(png)
    dst = MOD / 'src/gamedata/textures/ui'
    subprocess.run([str(ROOT / 'tools/texmerge/third_party/atak/bin/texconv.exe'), '-nologo', '-y', '-m', '1', '-f',
                    'B8G8R8A8_UNORM', '-dx9', '-o', str(dst), str(png)], check=True, stdout=subprocess.DEVNULL)


def main():
    for style, suffix in STYLES.items():
        src = load(suffix)
        for vert, (ox, oy) in ORIGINS.items():
            a = np.ascontiguousarray(src[oy:oy + 1536, ox:ox + 694])
            out = vertical(a) if vert else horizontal(a)
            sheet = np.zeros((SHEET[1], SHEET[0], 4), np.uint8)
            sheet[:1536, :694] = out
            main_sheet = style == 3 and not vert
            if main_sheet:
                # module markers, 12 px: filled = module installed, outline = free bay
                for x, filled in ((720, True), (740, False)):
                    sheet[4:16, x:x + 12] = (0, 0, 0, 200)
                    sheet[6:14, x + 2:x + 10] = (225, 225, 225, 255)
                    if not filled:
                        sheet[8:12, x + 4:x + 8] = (0, 0, 0, 200)
            name = 'ui_wearable_slots' if main_sheet else f'ui_wearable_slots_{"vert_" if vert else ""}{style}'
            write(sheet, name)
            view = Image.new('RGBA', (694, 1536), (90, 120, 90, 255))
            view.alpha_composite(Image.fromarray(out))
            view.crop((0, 0, 694, 1180)).save(ROOT / f'reports/wearable-slots-mockup/bg_{name}.png')


if __name__ == '__main__':
    main()
