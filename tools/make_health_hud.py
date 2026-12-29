"""Pictures of the aligned health HUD (one for UI Rework and the default interface), made from UI Rework's picture.

Writes src/gamedata: textures/ui/uip_health_hud.dds and configs/ui/textures_descr/uip_health_hud.xml
All places are pixels of a 1080-line screen, counted from the panel's top left corner; the same numbers are in
modxml_uip_health_hud.script. Needs the installed UI Rework (mods folder: workspace.paths.json).
"""
import json
import subprocess
import sys
from pathlib import Path
import numpy as np
from PIL import Image

MOD = Path(__file__).resolve().parents[1]
ROOT = MOD.parents[1]
GD = Path(sys.argv[1]) if len(sys.argv) > 1 else MOD / 'src/gamedata'
SOURCE = 'UI Rework G.A.M.M.A. Style v1.6.3_beta1_ds/gamedata/textures/ui/ui_body_health_system3.dds'
W, H = 200, 217             # panel
TOP = 12                    # first row of the panel in the source picture
LEFT, RIGHT, LONG = 29, 163, 44     # left edge, right edge, start of the long bars
PLATE = 76                  # alpha of the source's dark plate
RAD_UP = 133                # radiation row above the PSY row
PSI = """##..##..##
##..##..##
##..##..##
##..##..##
##..##..##
.########.
..######..
....##....
....##....
...####..."""


def over(d, s, x, y):
    h, w = s.shape[:2]
    p = d[y:y + h, x:x + w]
    sa, da = s[..., 3:] / 255, p[..., 3:] / 255
    oa = sa + da * (1 - sa)
    p[..., :3] = np.where(oa > 0, (s[..., :3] * sa + p[..., :3] * da * (1 - sa)) / np.maximum(oa, 1e-6), 0)
    p[..., 3:] = oa * 255


def icon(shape):
    f = np.pad(shape, 1)
    halo = f.copy()
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            halo |= np.roll(np.roll(f, dy, 0), dx, 1)
    s = np.zeros(f.shape + (4,))
    s[halo] = (0, 0, 0, 60)
    s[f] = (215, 215, 215, 255)
    return s


def trefoil(n=12, r_out=6.2, r_in=2.3, r_mid=1.2, up=24):
    g = (np.arange(n * up) + .5) / up - n / 2
    x, y = np.meshgrid(g, g)
    r, a = np.hypot(x, y), np.degrees(np.arctan2(y, x)) % 360
    d = np.min([np.abs((a - 90 - 120 * k + 180) % 360 - 180) for k in range(3)], 0)
    f = (r < r_mid) | ((r < r_out) & (r > r_in) & (d < 30))
    return f.reshape(n, up, n, up).mean((1, 3)) >= .5


def main():
    paths = json.loads((ROOT / 'workspace.paths.json').read_text(encoding='utf-8-sig'))
    mods = next(Path(v) / 'mods' for v in paths.values() if isinstance(v, str) and (Path(v) / 'mods').is_dir()
                and (Path(v) / 'ModOrganizer.ini').exists())
    src = np.array(Image.open(mods / SOURCE).convert('RGBA')).astype(float)

    # the source without its plate: letters, outlines and tracks only
    bare = src.copy()
    a = bare[..., 3]
    bare[..., 3] = np.where(bare[..., :3].sum(2) == 0, np.clip((a - PLATE) / (255 - PLATE), 0, 1) * 255, a)

    # frame: limb bars and body as they are, PSY and stamina with an icon and a shorter track
    frame = np.zeros((H, W, 4))
    over(frame, bare[TOP + 54:TOP + 174, :W], 0, 54)                    # letters, limb bars, body
    over(frame, bare[TOP + 174:TOP + 176, 60:120], 60, 174)            # feet
    for y in (177, 191):                                                # tracks, 13 rows each
        t = bare[TOP + y:TOP + y + 13, :W]
        track = np.zeros((13, RIGHT - LONG + 2, 4))
        track[:] = t[:, 100:101]
        track[:, :3], track[:, -3:] = t[:, 28:31], t[:, 159:162]
        over(frame, track, LONG - 1, y)
    psi = icon(np.array([[c == '#' for c in r] for r in PSI.split()]))
    over(frame, psi, LEFT - 1, 181 - 6)
    bolt = bare[TOP + 189:TOP + 202, 14:26]
    over(frame, bolt, LEFT - 2, 189)

    # dark plate at full strength; the short one starts lower, for the time without the radiation row
    fx = np.minimum(src[130, :W, 3], PLATE) / PLATE
    fy = np.minimum(src[TOP:TOP + H, 170, 3] / src[130, 170, 3], 1)
    low = fy.copy()
    low[:100] = np.concatenate([np.zeros(14), fy[:86]])
    plate = {}
    for name, f in (('tall', fy), ('short', low)):
        plate[name] = np.zeros((H, W, 4))
        plate[name][..., 3] = 255 * f[:, None] * fx[None]

    def scaled(part, w, h):
        return np.array(Image.fromarray(part.astype(np.uint8)).resize((w, h))).astype(float)

    squares = np.zeros((7, RIGHT - LONG, 4))
    fine = np.zeros((RIGHT - LONG) * 10)
    for i in range(16):
        fine[round(i * 77):round(i * 77) + 34] = 1
    squares[..., :3] = 255                                              # colored by the bar itself
    squares[..., 3] = fine.reshape(-1, 10).mean(1) * 255
    squares[0, :, 3] *= .78
    squares[6, :, 3] *= .17

    # where the white body lies on the dark one: the best match of both outlines
    body, dark = src[0:124, 426:474], src[132:256, 426:474]
    want = dark[..., 0] * dark[..., 3]
    best = min(((np.abs((src[TOP + y:TOP + y + 124, x:x + 48, 0] * src[TOP + y:TOP + y + 124, x:x + 48, 3]) - want).sum(), x, y)
                for x in range(66, 76) for y in range(48, 62)))
    print('body at', best[1:])

    parts = {'frame': frame, 'plate_short': plate['short'], 'plate_tall': plate['tall'], 'body': body,
             'limb': scaled(src[229:234, 0:38], 39, 5), 'limb_green': scaled(src[229:234, 38:76], 39, 5),
             'line': scaled(src[235:249, :134], RIGHT - LONG + 2, 14), 'squares': squares, 'rad': icon(trefoil())}
    sheet = np.zeros((256, 1024, 4))
    ids, x, y = [], 0, 0
    for name, p in parts.items():
        h, w = p.shape[:2]
        if h < 100 and y == 0:
            y = 1                                                       # small parts: one column
        sheet[y:y + h, x:x + w] = p
        ids.append(f'\t\t<texture id="uip_hh_{name}" x="{x}" y="{y}" width="{w}" height="{h}"/>')
        if h < 100:
            y += h + 4
        else:
            x += w + 4
    descr = GD / 'configs/ui/textures_descr/uip_health_hud.xml'
    descr.parent.mkdir(parents=True, exist_ok=True)
    descr.write_bytes(('<w>\n\t<!-- generated by tools/make_health_hud.py -->\n\t<file name="ui\\uip_health_hud">\n'
                       + '\n'.join(ids) + '\n\t</file>\n</w>\n').replace('\n', '\r\n').encode('ascii'))
    work = ROOT / 'reports/bhs-look'
    work.mkdir(parents=True, exist_ok=True)
    png = work / 'uip_health_hud.png'
    Image.fromarray(sheet.round().astype(np.uint8)).save(png)
    (GD / 'textures/ui').mkdir(parents=True, exist_ok=True)
    subprocess.run([str(ROOT / 'tools/texmerge/third_party/atak/bin/texconv.exe'), '-nologo', '-y', '-m', '1', '-f',
                    'B8G8R8A8_UNORM', '-dx9', '-o', str(GD / 'textures/ui'), str(png)],
                   check=True, stdout=subprocess.DEVNULL)


main()
