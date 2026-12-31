"""Draws the add-on's icons from coordinates in the style of Context Menu Overhaul: flat silhouette, thin cut-out
gaps, grey radial gradient (light centre). Coordinates are on a 64x64 grid.
Usage: python make_icons.py        writes the texture and its description into src\\gamedata
"""
import math, os
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

N, S = 64, 16
LIGHT, DARK = 236, 146  # gradient: centre / edge (r = 30), measured on cmo_icons.dds


class Mask:
    def __init__(self):
        self.im = Image.new("L", (N * S, N * S), 0)
        self.d = ImageDraw.Draw(self.im)

    @staticmethod
    def p(pts): return [(x * S, y * S) for x, y in pts]

    def poly(self, pts, on=1): self.d.polygon(self.p(pts), fill=255 * on); return self

    def rect(self, x0, y0, x1, y1, r=0, on=1):
        self.d.rounded_rectangle((x0 * S, y0 * S, x1 * S - 1, y1 * S - 1), r * S, fill=255 * on); return self

    def circle(self, x, y, r, on=1):
        self.d.ellipse(((x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S), fill=255 * on); return self

    def line(self, pts, w, on=1, caps=True):
        self.d.line(self.p(pts), fill=255 * on, width=round(w * S), joint="curve")
        if caps:
            for x, y in (pts[0], pts[-1]): self.circle(x, y, w / 2, on)
        return self

    def rotate(self, deg, c=(32, 32)):
        self.im = self.im.rotate(deg, Image.BICUBIC, center=(c[0] * S, c[1] * S)); self.d = ImageDraw.Draw(self.im)
        return self

    def move(self, dx, dy):
        self.im = ImageChops.offset(self.im, dx * S, dy * S); self.d = ImageDraw.Draw(self.im); return self

    def arc(self, x, y, r, a0, a1, w, on=1):
        """Ring segment: r = middle of the stroke, angles clockwise from 3 o'clock."""
        o = r + w / 2
        self.d.arc(((x - o) * S, (y - o) * S, (x + o) * S, (y + o) * S), a0, a1, fill=255 * on, width=round(w * S)); return self


def polar(x, y, r, a): return x + r * math.cos(math.radians(a)), y + r * math.sin(math.radians(a))


def struck(fn):
    """The original set's "un-" form: the same icon crossed by a diagonal bar with a gap around it."""
    def f(): return fn().line([(2, 2), (62, 62)], 11, on=0, caps=False).line([(6, 6), (58, 58)], 5, caps=False)
    return f


def bezier(p0, p1, p2, p3, n=40):
    t = np.linspace(0, 1, n)[:, None]
    p = [np.array(q, float) for q in (p0, p1, p2, p3)]
    return [tuple(q) for q in (1-t)**3*p[0] + 3*(1-t)**2*t*p[1] + 3*(1-t)*t*t*p[2] + t**3*p[3]]


def flashlight():
    m = Mask()
    m.rect(6, 26, 33, 38, 2).poly([(35, 26), (43, 20), (43, 44), (35, 38)]).rect(45, 19, 49, 45, 1)
    m.rect(17, 30.5, 26, 33.5, 1.5, on=0)
    m.line([(53, 32), (60, 32)], 3).line([(53, 24), (59, 20.5)], 3).line([(53, 40), (59, 43.5)], 3)
    return m.rotate(35)


def laser():
    m = Mask().rect(4, 22, 28, 42, 3).rect(30, 26, 34, 38, 1).rect(9, 26, 20, 29, 1.5, on=0)
    m.rect(36, 30.3, 46, 33.7)
    for a in range(0, 360, 45):
        m.line([polar(53, 32, 3.5, a), polar(53, 32, 8 if a % 90 else 9.5, a)], 2.6)
    return m


def attachments():
    m = Mask().rect(8, 20, 46, 58, 4).circle(27, 16, 7.5).rect(23, 18, 31, 24).circle(50, 39, 7.5).rect(44, 35, 48, 43)
    return m.circle(12, 39, 6.5, on=0).rect(6, 35.5, 11, 42.5, on=0).circle(27, 54, 6.5, on=0).rect(23.5, 54, 30.5, 60, on=0)


def canted():
    m = Mask().rect(14, 8, 50, 42, 9).rect(20, 14, 44, 36, 5, on=0).circle(32, 25, 3.6).rect(10, 44.5, 54, 54, 2)
    return m.rotate(-28)


def reticle():
    m = Mask().circle(32, 32, 22).circle(32, 32, 16, on=0)
    for _ in range(4): m.rect(29.2, 5, 34.8, 24).rotate(90)
    return m.circle(32, 32, 3.4)


def rail():
    m = Mask().poly([(5, 36), (59, 36), (59, 40), (52, 46), (52, 50), (12, 50), (12, 46), (5, 40)])
    for i in range(4):
        x = 5 + i * 14.4; m.poly([(x + 2, 22), (x + 8.8, 22), (x + 10.8, 25), (x + 10.8, 37), (x, 37), (x, 25)])
    return m


def irons():
    m = Mask().rect(8, 47, 56, 56, 2)
    m.poly([(28.5, 20), (35.5, 20), (37, 45), (27, 45)])
    for k in (1, -1):
        f = lambda x: 32 + k * x
        m.poly([(f(x), y) for x, y in bezier((15, 8), (25, 14), (24, 32), (22, 45)) + bezier((14, 45), (17, 34), (18, 22), (10, 13))])
    return m


def watch():
    m = Mask().poly([(23, 4), (41, 4), (44, 20), (20, 20)]).poly([(20, 44), (44, 44), (41, 60), (23, 60)])
    m.circle(32, 32, 20.5, on=0).circle(32, 32, 18.5).circle(32, 32, 13, on=0).rect(49, 28.5, 54, 35.5, 1.5)
    return m.line([(32, 24), (32, 32), (38, 35)], 3.8)


def sliders():
    m = Mask()
    for y, x in ((14, 42), (32, 20), (50, 37)):
        m.rect(6, y - 2.6, 58, y + 2.6, 2).circle(x, y, 9.5, on=0).circle(x, y, 7.5)
    return m


def chip():
    m = Mask()
    for _ in range(4):
        for x in (22, 32, 42): m.rect(x - 2.2, 5, x + 2.2, 14, 1)
        m.rotate(90)
    return m.rect(12, 12, 52, 52, on=0).rect(14, 14, 50, 50, 4).rect(22, 22, 42, 42, 2, on=0).rect(25, 25, 39, 39, 1.5)


def unjam():
    m = Mask().rect(5, 39, 10, 57, 1).rect(11.5, 40, 37, 56, 1)
    m.poly([(38.5, 40), (43, 40)] + bezier((43, 40), (51, 41), (57, 45), (60, 48)) + bezier((60, 48), (57, 51), (51, 55), (43, 56)) + [(38.5, 56)])
    return m.poly([(32, 5), (46, 20), (36, 20), (36, 34), (28, 34), (28, 20), (18, 20)])


def upgrade():
    m = Mask()
    for y in (8, 24, 40): m.poly([(32, y), (54, y + 13), (54, y + 22), (32, y + 9), (10, y + 22), (10, y + 13)])
    return m.move(0, -2)


def downgrade():
    m = upgrade(); m.im = m.im.transpose(Image.FLIP_TOP_BOTTOM); return m


def fuse():
    m = Mask().circle(13, 17, 9.5).circle(51, 17, 9.5).circle(32, 47, 13.5)
    return m.rect(29.2, 9, 34.8, 21).poly([(24, 20), (40, 20), (32, 30)])


def empower():
    m = Mask().circle(32, 32, 25)
    return m.poly([(37, 11), (19, 35), (30, 35), (27, 53), (45, 28), (34, 28)], on=0)


def transmutate():
    m = Mask().circle(32, 32, 10.5)
    for _ in range(2):
        m.arc(32, 32, 22, 195, 325, 5.5)
        x, y = polar(32, 32, 22, 325)
        m.poly([polar(x, y, 11, 325 + 90), polar(x, y, 9, 325), polar(x, y, 9, 325 + 180)]).rotate(180)
    return m


def sacrifice():
    m = Mask().circle(32, 42, 17)
    dagger = [(26, 24), (38, 24), (38, 41), (32, 52), (26, 41)]
    m.poly([(23, 20), (41, 20), (41, 42), (32, 57), (23, 42)], on=0).poly(dagger)
    return m.rect(18, 17, 46, 22.5, 2).rect(28.5, 4, 35.5, 15.5, 2)


def loot():
    m = Mask()
    right = bezier((38, 21), (50, 28), (57, 40), (54, 51)) + bezier((54, 51), (53, 57), (48, 58), (42, 58))
    m.poly(right + [(64 - x, y) for x, y in reversed(right)])
    m.poly([(22, 6), (28, 9), (32, 6), (36, 9), (42, 6), (38, 15), (26, 15)]).rect(24, 16.8, 40, 19.4, 1)
    return m.poly([(29, 28), (35, 28), (35, 39), (42, 39), (32, 50), (22, 39), (29, 39)], on=0)


def gear():
    m = Mask()
    for _ in range(8): m.poly([(27.5, 5), (36.5, 5), (39, 16), (25, 16)]).rotate(45)
    return m.circle(32, 32, 20).circle(32, 32, 9, on=0)


def fuel():
    m = Mask()
    m.rect(12, 20, 52, 57, 4).poly([(12, 25), (12, 23), (23, 12), (45, 12), (52, 19), (52, 25)]).circle(45, 17, 5).circle(24, 16.5, 4.5)
    m.poly([(26, 17), (42, 17), (43, 21), (24, 21), (23.5, 19.5)], on=0)
    m.line([(9.5, 16.5), (17, 9.5)], 6, caps=False)
    return m.line([(22, 30), (42, 50)], 3.4, on=0).line([(42, 30), (22, 50)], 3.4, on=0)


def recycle():
    m = Mask()
    for _ in range(3):
        m.poly([(12, 46), (36, 46), (36, 40), (49, 50.5), (36, 61), (36, 55), (17.2, 55)]).rotate(120, (32, 36))
    return m


def clock():
    m = Mask().circle(32, 32, 25).circle(32, 32, 19, on=0)
    return m.line([(32, 19), (32, 32), (40.5, 37.5)], 5)


def axe():
    m = Mask()
    blade = [(37, 12)] + bezier((37, 12), (43, 12), (48, 10), (53, 5)) + bezier((53, 5), (58, 14), (58, 25), (53, 34)) \
        + bezier((53, 34), (48, 28), (43, 26), (37, 26))
    return m.rect(29, 6, 35, 60, 2.5).poly(blade).rect(21, 12, 27, 26, 1.5).rotate(-40).move(-5, 1)


def guitar():
    m = Mask().circle(32, 49, 12.5).circle(32, 35, 9.5).rect(24.5, 36, 39.5, 45)
    m.circle(32, 40.5, 4.8, on=0).rect(25.5, 51.5, 38.5, 54.5, 1, on=0)
    return m.rect(28, 10, 36, 30, on=0).rect(29.7, 11, 34.3, 32).rect(27.5, 2, 36.5, 9.4, 1.5).rotate(-40).move(-1, 1)


def mine():
    m = Mask().rect(6, 51, 58, 57, 2).poly([(9, 49), (15, 38), (49, 38), (55, 49)]).rect(24, 31.5, 40, 36.2, 1.5)
    return m.arc(32, 32, 12, 215, 325, 4.4).arc(32, 32, 21, 215, 325, 4.4)


def timer():
    m = Mask()
    for x in (7, 24.5, 42): m.rect(x, 8, x + 15, 56, 3)
    m.rect(5, 14, 59, 16.5, on=0).rect(5, 48, 59, 50.5, on=0)
    m.circle(32, 32, 18.5, on=0).circle(32, 32, 16).circle(32, 32, 11.5, on=0)
    return m.line([(32, 25), (32, 32), (37, 35)], 3.6)


def pour():
    """Jerrycan tipped to pour, cap off, a drop under the spout."""
    tilt, half = 112, 64  # degrees clockwise from upright; middle of the double-size work canvas
    m = Mask()  # upright; spout top right
    m.rect(17, 15, 39, 27, 3.5).rect(21.5, 18.5, 34.5, 22, 1.7, on=0)
    m.poly([(16, 24), (19, 21), (38, 21), (48, 31), (48, 52), (45, 55), (19, 55), (16, 52)])
    m.line([(24.5, 31), (39.5, 46.5)], 3.8, on=0).line([(39.5, 31), (24.5, 46.5)], 3.8, on=0)
    at = lambda a, b: (43 + .7071 * (a + b), 26 + .7071 * (b - a))  # along / across the spout
    m.poly([at(-1, -3.6), at(7, -3.6), at(7, 3.6), at(-1, 3.6)])
    big = Image.new("L", (2 * half * S, 2 * half * S), 0)
    big.paste(m.im, (32 * S, 32 * S))
    big = big.rotate(-tilt, Image.BICUBIC, center=(half * S, half * S))
    a, (x, y) = math.radians(tilt), (c - 32 for c in at(7, 0))  # the spout's mouth, turned the same way
    px, py = half + x * math.cos(a) - y * math.sin(a) + 1.5, half + x * math.sin(a) + y * math.cos(a) + 13
    r, d = 4.6, ImageDraw.Draw(big)
    d.ellipse(((px - r) * S, (py - r) * S, (px + r) * S, (py + r) * S), fill=255)
    d.polygon(Mask.p([(px, py - 9.5), (px + r * .88, py - r * .47), (px - r * .88, py - r * .47)]), fill=255)
    c = big.crop(big.getbbox())
    k = 58 * S / max(c.size)
    c = c.resize((round(c.width * k), round(c.height * k)), Image.LANCZOS)
    out = Mask()
    out.im.paste(c, ((N * S - c.width) // 2, (N * S - c.height) // 2))
    out.im = out.im.filter(ImageFilter.GaussianBlur(.5 * S)).point(lambda v: 255 if v > 127 else 0)  # rounds the corners
    return out


uncanted, unrail, unirons = struck(canted), struck(rail), struck(irons)
unwatch, unchip, unloot, ungear = struck(watch), struck(chip), struck(loot), struck(gear)

# Order = place in the texture (8 per row); append new icons at the end.
NAMES = """flashlight laser attachments canted uncanted reticle rail
unrail irons unirons watch unwatch sliders chip unchip
unjam upgrade downgrade fuse empower transmutate sacrifice loot
unloot gear ungear fuel recycle clock axe guitar
mine timer pour""".split()
ICONS = {n: globals()[n] for n in NAMES}


def render(fn):
    a = np.asarray(fn().im.resize((N, N), Image.BOX))
    y, x = np.mgrid[0:N, 0:N] + 0.5
    r = np.clip(np.hypot(x - 32, y - 32) / 30, 0, 1)
    g = (LIGHT + (DARK - LIGHT) * r).astype(np.uint8)
    return Image.fromarray(np.dstack([g, g, g, a]), "RGBA")


def atlas():
    im = Image.new("RGBA", (8 * N, 8 * N), (0, 0, 0, 0))
    for i, fn in enumerate(ICONS.values()): im.paste(render(fn), (i % 8 * N, i // 8 * N))
    return im


def descr():
    rows = "".join(f'    <texture id="ui_cmoei_{n}" x="{i % 8 * N}" y="{i // 8 * N}" width="{N}" height="{N}"/>\r\n' for i, n in enumerate(ICONS))
    return f'<w>\r\n  <file name="ui\\cmoei_icons">\r\n{rows}  </file>\r\n</w>\r\n'


if __name__ == "__main__":
    g = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "gamedata")
    tex, xml = os.path.join(g, "textures", "ui"), os.path.join(g, "configs", "ui", "textures_descr")
    for p in (tex, xml): os.makedirs(p, exist_ok=True)
    atlas().save(os.path.join(tex, "cmoei_icons.dds"), pixel_format="DXT5")
    with open(os.path.join(xml, "ui_cmoei_icons.xml"), "w", newline="", encoding="ascii") as f: f.write(descr())
