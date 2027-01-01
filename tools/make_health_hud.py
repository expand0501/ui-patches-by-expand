"""Pictures of the aligned health HUD (one for UI Rework and the default interface), made from UI Rework's picture.

Writes src/gamedata: textures/ui/uip_health_hud.dds and configs/ui/textures_descr/uip_health_hud.xml
All places are pixels of a 1080-line screen, counted from the panel's top left corner; the same numbers are in
modxml_uip_health_hud.script. The pictures have twice as many pixels (UP), one for each pixel of a 4K screen: straight edges
are doubled, the PSY sign gets finer corners, the letters, the frames of the limb bars and the stamina sign are our own, the body figure, its parts, the cross and the
radiation sign are drawn from coordinates. Needs the installed UI Rework (mods folder: workspace.paths.json).
"""
import json
import subprocess
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

MOD = Path(__file__).resolve().parents[1]
ROOT = MOD.parents[1]
GD = Path(sys.argv[1]) if len(sys.argv) > 1 else MOD / 'src/gamedata'
SOURCE = 'UI Rework G.A.M.M.A. Style v1.6.3_beta1_ds/gamedata/textures/ui/ui_body_health_system3.dds'
W, H = 200, 217             # panel
TOP = 12                    # first row of the panel in the source picture
LEFT, RIGHT, LONG = 29, 162, 44     # left edge, one pixel behind the white of the bars, start of the long bars
PLATE = 76                  # alpha of the source's dark plate
UP = 2                      # picture pixels for one screen pixel at 1080 lines
LINES = 177, 191            # PSY and stamina tracks in the source
HEALTH = 165                # bar of the total health, as thick as the cross (10 rows)
DOWN = 3                    # both lie this much lower here, more room for the feet
VIOLET, GREEN, ORANGE = (179, 168, 216), (168, 201, 163), (219, 180, 143)      # PSY, stamina and radiation signs, pale
BODY = 73, 49, 48, 109      # window of the figure
LIMBS = {'head': (29, 54), 'torso': (123, 54), 'leftarm': (29, 92), 'rightarm': (123, 92), 'leftleg': (29, 130), 'rightleg': (123, 130)}
UPPER = 14                  # rows by which everything above the lines lies higher than in the source
BODY_PARTS = {'head': [0], 'torso': [1, 2], 'leftarm': [3], 'rightarm': [4], 'leftleg': [5], 'rightleg': [6]}     # numbers in FIGURE
# UI Rework's figure traced as curves, in pixels of its 48 x 124 picture; (x, y, 1) is a corner. The first row is 12
FIGURE = [
    [(23.4, 12.7), (26.3, 13.7), (28, 16.6), (28, 20), (27.2, 24.3, 1), (19, 24.3, 1), (18.7, 20), (19, 16)],
    [(18.2, 28.7, 1), (21, 28.1), (27.5, 28.1), (30.9, 29, 1), (29.7, 32.5), (29.8, 38), (31.2, 41.6), (32, 45), (30.9, 48.6, 1),
     (27, 47.2), (22, 46.4), (17, 46.7), (12.9, 47.6, 1), (14, 41), (15.8, 34)],
    [(12.9, 51.3, 1), (17, 50.1), (21.5, 49.7), (26, 50.3), (29.2, 51.9, 1), (29, 60, 1), (25.4, 60.7), (23.3, 62.6), (21.4, 63.9),
     (19.5, 62.6), (17.4, 60.7), (13, 60, 1)],
    [(11.3, 33, 1), (10.7, 40), (10, 46), (7.5, 50.5), (5.5, 55.5), (4.1, 60.5), (4, 65), (5.2, 69), (3.4, 70.4), (1.7, 67), (1, 61),
     (1.2, 54), (3, 47.5), (5.8, 42), (8.6, 37)],
    [(33.2, 33.8), (35, 31.9), (37.2, 32.8), (39.2, 37), (41.6, 42.6), (43.9, 48), (45.1, 54), (44.6, 61), (43.5, 66.8), (42, 70.2),
     (40, 69.4), (40.5, 66), (41.7, 61), (41.8, 55.5), (40.2, 51), (37.3, 45.5), (34.7, 39.5)],
    [(11.7, 63.4), (14.2, 62.9), (17.6, 64.2), (19.8, 68.3), (19.6, 74), (17.5, 80.8), (15, 88), (14.2, 95), (13.4, 102), (12.2, 108.5),
     (11.8, 113.4), (9.6, 115.6), (7.7, 118), (6, 117.3), (7.3, 114.6), (9.1, 111.5), (9, 100), (9.2, 86), (10.2, 73)],
    [(30.8, 63.4), (27.4, 63.2), (24.3, 66), (23.1, 71), (24.3, 77.5), (27, 84.5), (29.6, 91.5), (31.8, 98), (33.4, 105), (34, 112),
     (34.2, 119.6), (35.5, 121), (36.8, 119.6), (36.9, 112), (36.2, 105), (35.5, 97.5), (34.4, 90), (33.7, 81), (32.6, 72)],
]
BOLT = """.....##..
....###..
...###...
..####...
.########
########.
...####..
...###...
..###....
..##....."""         # stamina, full white: smoothed thin strokes turn grey at 1080 lines
GLYPHS = {              # letters of the limbs, 6 x 7 screen pixels: strokes and the gaps between them are 2 wide
    'H': '##..## ##..## ##..## ###### ##..## ##..## ##..##', 'T': '###### ###### ..##.. ..##.. ..##.. ..##.. ..##..',
    'R': '#####. ##..## ##..## #####. ##.##. ##..## ##..##', 'A': '.####. ##..## ##..## ###### ##..## ##..## ##..##',
    'L': '##.... ##.... ##.... ##.... ##.... ###### ######',
}
NAMES = {'head': 'H', 'torso': 'T', 'leftarm': 'RA', 'rightarm': 'LA', 'leftleg': 'RL', 'rightleg': 'LL'}   # BHS mixes up left and right
CROSS = np.array([[2 < x < 7 or 2 < y < 7 for x in range(10)] for y in range(10)])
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


def double(p):
    return p.repeat(UP, 0).repeat(UP, 1)


def finer(shape):
    """a pixel sign with twice the pixels: steps of diagonal strokes get a pixel in between (Scale2x)"""
    p = np.pad(shape, 1)
    e, up, down, left, right = p[1:-1, 1:-1], p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]
    out = double(shape)
    out[0::2, 0::2] = np.where((left == up) & (left != down) & (up != right), left, e)
    out[0::2, 1::2] = np.where((up == right) & (up != left) & (right != down), right, e)
    out[1::2, 0::2] = np.where((down == left) & (down != right) & (left != up), left, e)
    out[1::2, 1::2] = np.where((right == down) & (right != up) & (down != left), right, e)
    return out


def grow(f):
    """the shape and one screen pixel around it"""
    n = UP
    out = f
    for dy in range(-n, n + 1):
        for dx in range(-n, n + 1):
            out = np.maximum(out, np.roll(np.roll(f, dy, 0), dx, 1))
    return out


def letters_of(limb):
    """a limb's letters in their window of 27 x 10 screen pixels, one pixel free below them; they start and end with the white of the limb's bar"""
    out = np.zeros((10, 27))
    glyphs = [[[c == '#' for c in row] for row in GLYPHS[letter].split()] for letter in NAMES[limb]]
    sign = np.hstack([np.pad(g, ((0, 0), (0, 1))) for g in glyphs])[:, :-1]
    x = 3 if LIMBS[limb][0] < W / 2 else 21 - sign.shape[1]
    out[2:9, x:x + sign.shape[1]] = sign
    return out


def icon(fine, color=(215, 215, 215)):
    """sign in picture pixels -> picture with a dark edge of one screen pixel around it"""
    f = np.pad(fine.astype(float), UP)
    s = np.zeros(f.shape + (4,))
    s[..., :3] = np.array(color) * (f[..., None] > 0)
    s[..., 3] = np.maximum(f * 255, grow(f) * 60)
    return s


def trefoil(n=12 * UP, r_out=6 * UP, r_in=2.5 * UP, r_mid=1.45 * UP, up=24):
    g = (np.arange(n * up) + .5) / up - n / 2
    x, y = np.meshgrid(g, g)
    r, a = np.hypot(x, y), np.degrees(np.arctan2(y, x)) % 360
    d = np.min([np.abs((a - 90 - 120 * k + 180) % 360 - 180) for k in range(3)], 0)
    f = (r < r_mid) | ((r < r_out) & (r > r_in) & (d < 30))
    return f.reshape(n, up, n, up).mean((1, 3))


def body_part(limb):
    """a body part as two white pictures, the whole one (its edge) and one a screen pixel smaller (its inside), and its window in the figure"""
    whole = figure([FIGURE[i] for i in BODY_PARTS[limb]])
    inside = 1 - grow(1 - whole)
    ys, xs = np.nonzero(whole > 0)
    x0, x1, y0, y1 = xs.min() // UP, xs.max() // UP + 1, ys.min() // UP, ys.max() // UP + 1
    out = []
    for f in (whole, inside):
        p = np.full((*f.shape, 4), 255.)
        p[..., 3] = f * 255
        out.append(p[y0 * UP:y1 * UP, x0 * UP:x1 * UP])
    return *out, (int(x0) - 1, int(y0) - 1, int(x1 - x0), int(y1 - y0))


def curve(pts, n=12):
    out = []
    for i, p1 in enumerate(pts):
        p0, p2, p3 = pts[i - 1], pts[(i + 1) % len(pts)], pts[(i + 2) % len(pts)]
        a, b = np.array(p1[:2], float), np.array(p2[:2], float)
        ta = b - a if len(p1) > 2 else (b - np.array(p0[:2])) / 2
        tb = b - a if len(p2) > 2 else (np.array(p3[:2]) - a) / 2
        for t in np.arange(n) / n:
            out.append((2*t**3 - 3*t*t + 1) * a + (t**3 - 2*t*t + t) * ta + (3*t*t - 2*t**3) * b + (t**3 - t*t) * tb)
    return out


def figure(shapes=FIGURE, up=8):
    """how much of every picture pixel these shapes of the figure cover, with one screen pixel of margin"""
    k = UP * up
    w, h = BODY[2] + 2, BODY[3] + 2
    im = Image.new('L', (w * k, h * k))
    draw = ImageDraw.Draw(im)
    for part in shapes:
        draw.polygon([((x + 1) * k, (y - 12 + 1) * k) for x, y in curve(part)], fill=255)
    return np.array(im).reshape(h * UP, up, w * UP, up).mean((1, 3)) / 255


def main():
    paths = json.loads((ROOT / 'workspace.paths.json').read_text(encoding='utf-8-sig'))
    mods = next(Path(v) / 'mods' for v in paths.values() if isinstance(v, str) and (Path(v) / 'mods').is_dir()
                and (Path(v) / 'ModOrganizer.ini').exists())
    src = np.array(Image.open(mods / SOURCE).convert('RGBA')).astype(float)

    # the source without its plate
    bare = src.copy()
    a = bare[..., 3]
    bare[..., 3] = np.where(bare[..., :3].sum(2) == 0, np.clip((a - PLATE) / (255 - PLATE), 0, 1) * 255, a)

    # frame: tracks of the limb bars, letters, health, PSY and stamina with an icon and a shorter track
    frame = np.zeros((H * UP, W * UP, 4))
    letters = {}
    for limb, (x, y) in LIMBS.items():
        track = np.zeros((5, 39, 4))                                    # closed dark red frame around the part for the bar
        track[:] = 89, 8, 8, 122
        track[1:4, 1:38] = 80, 45, 45, 138
        over(frame, double(track), x * UP, y * UP)
        x0 = 27 if x < 100 else 140
        sign = np.zeros((10 * UP, 27 * UP, 4))
        sign[..., :3] = 255                                             # white: the script colors it for a warning
        sign[..., 3] = double(letters_of(limb)) * 255
        letters[limb] = sign
        white = sign.copy()
        white[..., :3] = 235
        shadow = np.zeros_like(sign)
        shadow[..., 3] = grow(sign[..., 3]) * .24
        over(frame, shadow, x0 * UP, (y - 13) * UP)
        over(frame, white, x0 * UP, (y - 13) * UP)
    fig = figure()
    shade = np.zeros(fig.shape + (4,))                                  # dark edge around and between the body parts
    shade[..., :3] = 30, 10, 10
    shade[..., 3] = grow(fig) * 150
    for y in LINES:                                                     # tracks, 13 rows each
        t = bare[TOP + y:TOP + y + 13, :W]
        track = np.zeros((13, RIGHT - LONG + 2, 4))
        track[:] = t[:, 100:101]
        track[:, :3], track[:, -3:] = t[:, 28:31], t[:, 159:162]
        track[2] = track[5] = track[6].copy()                          # one rim row above the white line and one below
        track[6:] = 0
        over(frame, double(track), (LONG - 1) * UP, (y + DOWN) * UP)
    over(frame, icon(double(CROSS)), (LEFT - 1) * UP, (HEALTH - 1) * UP)
    psi = np.array([[c == '#' for c in r] for r in PSI.split()])
    round_, tips = finer(psi), double(psi)
    round_[:3 * UP], round_[-UP:] = tips[:3 * UP], tips[-UP:]           # only the bowl is round
    psi = icon(round_, VIOLET)
    over(frame, psi, (LEFT - 1) * UP, (175 + DOWN) * UP)
    bolt = np.array([[c == '#' for c in r] for r in BOLT.split()])
    over(frame, icon(double(bolt), GREEN), LEFT * UP, (189 + DOWN) * UP)       # its middle under the middle of the PSY sign

    # dark plate at full strength; the short one starts lower, for the time without the radiation row
    fx = np.minimum(src[130, :W, 3], PLATE) / PLATE
    fy = np.minimum(src[TOP:TOP + H, 170, 3] / src[130, 170, 3], 1)
    fy[:150] = fy[UPPER:150 + UPPER]
    low = fy.copy()
    low[:100] = np.concatenate([np.zeros(14), fy[:86]])
    plate = {}
    for name, f in (('tall', fy), ('short', low)):
        plate[name] = np.zeros((H, W, 4))
        plate[name][..., 3] = 255 * f[:, None] * fx[None]
        plate[name] = np.array(Image.fromarray(plate[name].astype(np.uint8)).resize((W * UP, H * UP), Image.BILINEAR)).astype(float)

    def scaled(part, w, h):
        return np.array(Image.fromarray(part.astype(np.uint8)).resize((w, h))).astype(float)

    squares = np.zeros((7 * UP, (RIGHT - LONG) * UP, 4))
    fine = np.zeros((RIGHT - LONG) * 10)
    for i in range(16):
        fine[round(i * 75.7):round(i * 75.7) + 34] = 1
    squares[..., :3] = 255                                              # colored by the bar itself
    squares[..., 3] = fine.reshape(-1, 10 // UP).mean(1) * 255
    squares[:UP, :, 3] *= .78
    squares[-UP:, :, 3] *= .17

    limb = np.zeros((5, 39, 4))                                         # its first and last column are the frame's
    limb[1:4, 1:38] = 215, 215, 215, 255
    limb[[1, 3], 1:38, :3] = 181, 177, 177                              # soft edge rows as in the original, where some of the red shows through; solid
                                                                        # here, because the bar of temporary healing lies between the two
    limb = double(limb)
    green = scaled(src[229:234, 38:76], 39, 5)
    green[:, 1:3] = green[:, 3:4]                                       # the source starts with a white pixel
    green[:, [0, 38]] = 0
    mask = np.zeros((5, 39, 4))                                         # colored bar, the same edge rows
    mask[1:4, 1:38] = 255
    mask[[1, 3], 1:38, :3] = 210
    mask = double(mask)
    line = double(scaled(src[235:249, :134], RIGHT - LONG + 2, 14))
    track = np.zeros((10 * UP, (RIGHT - LONG + 2) * UP, 4))             # total health, built like the lines below it: rim, dark gap, flat bar
    track[:] = 74, 72, 67, 235
    ground = track[UP:-UP, UP:-UP]
    ground[..., :3] = np.array([20, 19, 17]) + np.linspace(1, 21, len(ground))[:, None, None]
    ground[..., 3] = 200
    track[[0, 0, -1, -1], [0, -1, 0, -1], 3] = 80                       # corners a little round
    health = np.zeros_like(track)                                       # colored by the script
    health[2 * UP:-2 * UP, 2 * UP:-2 * UP] = 255
    for x in range(12 * UP, 120 * UP, 12 * UP):                         # a line every 10 %: dark in the bar, faint where it is empty
        track[2 * UP:-2 * UP, x:x + UP, :3] = 62, 60, 56
        health[2 * UP:-2 * UP, x:x + UP, :3] = 26                       # not see-through: the track's faint line lies below
    cross = np.full((10 * UP, 10 * UP, 4), 255.)
    cross[..., 3] = double(CROSS) * 255
    body = {}
    for name in LIMBS:
        body['edge_' + name], body['fill_' + name], window = body_part(name)
        print(name, window)                                             # FIGURE in the script
    parts = {'frame': frame, 'plate_short': plate['short'], 'plate_tall': plate['tall'], 'shade': shade,
             'limb': limb, 'limb_green': double(green), 'limb_warn': mask,
             'line': line, 'health': health, 'health_track': track, 'cross': cross, 'squares': squares, 'rad': icon(trefoil(), ORANGE),
             **{'letter_' + limb: sign for limb, sign in letters.items()}, **body, 'none': np.zeros((4, 4, 4))}
    sheet = np.zeros((512, 2048, 4))
    ids, x, y, wide = [], 0, 0, 0
    for name, p in parts.items():
        h, w = p.shape[:2]
        if h < 200 and y == 0:
            y = 1                                                       # small parts: columns
        if y + h > 512 and h < 200:
            x, y, wide = x + wide + 4, 1, 0
        sheet[y:y + h, x:x + w] = p
        ids.append(f'\t\t<texture id="uip_hh_{name}" x="{x}" y="{y}" width="{w}" height="{h}"/>')
        if h < 200:
            y += h + 4
            wide = max(wide, w)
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
