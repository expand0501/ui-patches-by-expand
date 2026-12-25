# Finds the effect pictograms baked into Kos' GRIP medicine icons (ui_GRIP_meds.dds).
# Usage: python -I grip_pictos.py <GRIP gamedata dir> <out dir>   -> pictos.json + check.png
import sys, re, json
from PIL import Image, ImageDraw
from collections import deque

gd, out = sys.argv[1], sys.argv[2]
im = Image.open(gd + '/textures/ui/ui_GRIP_meds.dds').convert('RGBA')
W, H = im.size
px = im.load()

def cls(r, g, b, a):
    if a < 200: return None
    mx, mn = max(r, g, b), min(r, g, b)
    if mn > 215: return 'white'
    if mx > 150 and (mx - mn) > 0.55 * mx:
        if r >= g and r >= b: return 'red' if g < 130 else ('orange' if g < 175 and b < 100 else 'yellow')
        if g >= r and g >= b: return 'green' if b < 175 else 'cyan'
        return 'blue' if r < 150 else 'purple'
    return None

# item sections of the pack
t = open(gd + '/configs/mod_system_zzzzzzz_GRIP_meds.ltx', encoding='latin-1').read()
items = []
for s in re.split(r'\n!?\[', t)[1:]:
    name = s.split(']')[0]
    d = dict(re.findall(r'(inv_grid_\w+)\s*=\s*(\d+)', s))
    if 'inv_grid_x' in d:
        items.append((name, int(d['inv_grid_x']) * 50 // 2 * 2 // 2 if False else int(d['inv_grid_x']) * 50,
                      int(d['inv_grid_y']) * 50, int(d['inv_grid_width']) * 50, int(d['inv_grid_height']) * 50))

res = {}
dbg = Image.new('RGBA', (W, H), (40, 40, 40, 255)); dbg.alpha_composite(im)
dr = ImageDraw.Draw(dbg)
for name, x0, y0, w, h in items:
    ys = int(h * 0.55)
    seen = set(); comps = []
    for y in range(y0 + ys, y0 + h):
        for x in range(x0 + int(w * 0.25), x0 + w):
            if (x, y) in seen: continue
            c = cls(*px[x, y])
            if not c: continue
            q = deque([(x, y)]); seen.add((x, y)); pts = []
            while q:
                a, b = q.popleft(); pts.append((a, b))
                for da, db in ((1,0),(-1,0),(0,1),(0,-1)):
                    n = (a + da, b + db)
                    if n in seen or not (x0 <= n[0] < x0 + w and y0 + ys <= n[1] < y0 + h): continue
                    if cls(*px[n]) == c: seen.add(n); q.append(n)
            if len(pts) >= 25:
                xs = [p[0] - x0 for p in pts]; yy = [p[1] - y0 for p in pts]
                comps.append((c, min(xs), max(xs), min(yy), max(yy), len(pts)))
    comps = [k for k in comps if k[4] >= 82]            # chevrons and item art sit higher
    comps.sort(key=lambda k: k[1])
    groups = []
    for k in comps:
        if groups and k[1] <= groups[-1]['x2'] + 3:
            g = groups[-1]; g['x2'] = max(g['x2'], k[2]); g['y1'] = min(g['y1'], k[3]); g['y2'] = max(g['y2'], k[4])
            g['c'][k[0]] = g['c'].get(k[0], 0) + k[5]
        else:
            groups.append({'x1': k[1], 'x2': k[2], 'y1': k[3], 'y2': k[4], 'c': {k[0]: k[5]}})
    comps = [(max(g['c'], key=g['c'].get), g['x1'], g['x2'], g['y1'], g['y2'], sum(g['c'].values()), sorted(g['c'])) for g in groups
             if 8 <= g['x2'] - g['x1'] + 1 <= 26 and 8 <= g['y2'] - g['y1'] + 1 <= 22]
    res[name] = {'w': w, 'h': h, 'p': [list(k) for k in comps]}
    for k in comps:
        dr.rectangle((x0 + k[1], y0 + k[3], x0 + k[2], y0 + k[4]), outline=(0, 255, 0, 255))
json.dump(res, open(out + '/pictos.json', 'w'), indent=0)
dbg.crop((0, 0, 1024, 200)).resize((2048, 400), Image.NEAREST).save(out + '/check1.png')
dbg.crop((1024, 0, 2048, 200)).resize((2048, 400), Image.NEAREST).save(out + '/check2.png')
for n, v in res.items(): print(n, [(k[0], k[1], k[2], k[3], k[4]) for k in v['p']])
