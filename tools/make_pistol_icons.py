# Writes mod_system_zzzzzzzzzzzzzzzzzzzzzz_uip_wide_pistols.ltx: gives the pistols that GAMMA Overhaul for
# Attachable Tacticoolness (OWC) draws in one cell or with a broken icon the pictures they had before it:
# Kos' GRIP 2x1; an older 2x1 picture, shown at full size; else GRIP's larger one (2x2, 3x1). Ships no art.
# Resolves the weapon sections of an MO2 profile (DLTX in file name order, later wins) twice: as the game does,
# and without OWC's world model file, which gives the GRIP icon each pistol had before it.
# Usage: python tools/make_pistol_icons.py [--profile "Claude Test"] [--check]
#   --check: writes nothing, fails if the shipped file differs or a pistol's icon changed.
import argparse, json, os, re, sys
from PIL import Image  # reads the icon textures, to skip empty rectangles

MOD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(os.path.dirname(MOD))
OUT_NAME = 'mod_system_' + 'z' * 22 + '_uip_wide_pistols.ltx'
OUT = os.path.join(MOD, 'src', 'gamedata', 'configs', OUT_NAME)
OWC_FILE = 'owc_world_models.ltx'
KEYS = ('icons_texture', 'inv_grid_x', 'inv_grid_y', 'inv_grid_width', 'inv_grid_height', 'inv_grid_scale')
HEADER = re.compile(r'^(!!|!|@)?\[([^\]]+)\]\s*(?::\s*(.*))?$')


def game_dirs(profile):
    mo2 = json.load(open(os.path.join(ROOT, 'workspace.paths.json')))['mo2']
    names = open(os.path.join(mo2, 'profiles', profile, 'modlist.txt'), encoding='utf-8-sig').read().splitlines()
    dirs = [os.path.join(ROOT, 'reference', 'anomaly-1.5.3')]
    dirs += [os.path.join(mo2, 'mods', n[1:], 'gamedata') for n in reversed(names) if n.startswith('+')]
    return dirs + [os.path.join(mo2, 'overwrite', 'gamedata')]


def has_art(dirs, v, cache):
    """The icon's rectangle lies inside its texture and isn't blank."""
    t = v.get('icons_texture', '').lower()
    if t not in cache:
        cache[t] = None
        for d in reversed(dirs):
            path = os.path.join(d, 'textures', t + '.dds')
            if t and os.path.isfile(path):
                cache[t] = Image.open(path).convert('RGBA').getchannel('A').point(lambda a: 255 if a > 32 else 0)
                break
    im = cache[t]
    if not im or not all(k in v for k in KEYS[1:5]):
        return False
    x, y, w, h = (int(v[k]) * 50 for k in KEYS[1:5])
    return x + w <= im.width and y + h <= im.height and im.crop((x, y, x + w, y + h)).getbbox() is not None


def game_files(dirs):
    files = {}
    for d in dirs:
        for base, _, found in os.walk(os.path.join(d, 'configs')):
            for f in found:
                full = os.path.join(base, f)
                rel = os.path.relpath(full, d).lower()
                if f.lower().endswith('.ltx') and f.lower() != OUT_NAME:
                    files[rel] = full
    return files


def parse(path):
    """-> [(mode, section, parents, {key: value or None for a deleted key})]"""
    out, cur = [], None
    for line in open(path, encoding='cp1251', errors='replace'):
        line = line.split(';', 1)[0].strip()
        if not line:
            continue
        m = HEADER.match(line)
        if m:
            parents = [p.strip().lower() for p in (m.group(3) or '').split(',') if p.strip()]
            cur = (m.group(1) or '', m.group(2).strip().lower(), parents, {})
            out.append(cur)
        elif cur and not line.startswith('#'):
            key, sep, value = line.partition('=')
            key = key.strip().lower()
            if key.startswith('!'):
                cur[3][key[1:]] = None
            elif not key.startswith(('>', '<')):
                cur[3][key] = value.strip() if sep else ''
    return out


def load(files):
    base, patches = {}, {}
    dltx = []
    for rel, full in files.items():
        parts = rel.split(os.sep)
        if len(parts) == 2 and parts[1].startswith('mod_system_'):
            dltx.append((parts[1], full))
        elif (parts[1] == 'weapons' or parts[1:3] == ['items', 'weapons']) and not parts[-1].startswith('mod_'):
            for mode, sec, parents, keys in parse(full):
                if not mode:
                    base[sec] = (parents, keys)
    for name, full in sorted(dltx):
        for mode, sec, parents, keys in parse(full):
            if mode == '!!':
                base.pop(sec, None)
                continue
            if sec not in base:
                if mode == '!':
                    continue
                base[sec] = (parents, {})
            patches.setdefault(sec, []).append((name, keys))
    return base, patches


def resolver(base, patches, skip_owc):
    cache = {}

    def get(sec):
        if sec not in cache:
            cache[sec] = {}
            parents, own = base.get(sec, ([], {}))
            values = {}
            for p in parents:
                values.update(get(p))
            values.update(own)
            for name, keys in patches.get(sec, []):
                for k, v in keys.items():
                    if skip_owc and name.endswith(OWC_FILE) and k in KEYS:
                        continue
                    if v is None:
                        values.pop(k, None)
                    else:
                        values[k] = v
            cache[sec] = values
        return cache[sec]
    return get


def is_grip(v):
    return (v.get('icons_texture', '').lower().endswith(('ui_grip_pistol', 'ui_grip_weapons_scope'))
            and v.get('inv_grid_width') == '4' and v.get('inv_grid_height') == '2')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--profile', default='Claude Test')
    ap.add_argument('--check', action='store_true')
    args = ap.parse_args()
    dirs = game_dirs(args.profile)
    base, patches = load(game_files(dirs))
    game, before = resolver(base, patches, False), resolver(base, patches, True)
    pistols = sorted(s for s in base
                     if game(s).get('kind') == 'w_pistol' and ('owc_world' in game(s).get('visual', '')
                         or any(game(s).get(k) != before(s).get(k) for k in KEYS)))
    done, missing, cache = [], [], {}
    for sec in pistols:
        v = dict(before(sec))
        if v.get('inv_grid_width') == '2' and v.get('inv_grid_height') == '1':
            v['inv_grid_scale'] = '1'  # a 100x50 picture at full size: two cells
        elif not is_grip(v):
            v.setdefault('inv_grid_scale', '2')
        (done if has_art(dirs, v, cache) else missing).append((sec, v))
    lines = ['; UI Patches by Expand: Wide Pistol Icons. Written by tools\\make_pistol_icons.py, don\'t edit by hand.',
             '; The earlier icons of the pistols of GAMMA Overhaul for Attachable Tacticoolness (needs it and Kos\' GRIP).', '']
    for sec, v in done:
        lines.append('![%s]' % sec)
        lines += ['%s = %s' % (k, v.get(k, '2')) for k in KEYS]
        lines.append('')
    text = '\r\n'.join(lines)
    print('pistols with an OWC model: %d, written: %d, left alone (no picture): %d' % (len(pistols), len(done), len(missing)))
    for sec, v in missing:
        now = game(sec)
        print('  no picture: %s  before=%s  now=%s' % (sec, [v.get(k) for k in KEYS], [now.get(k) for k in KEYS]))
    if args.check:
        shipped = open(OUT, 'rb').read().decode('ascii') if os.path.exists(OUT) else ''
        if shipped != text:
            sys.exit('FAIL: the shipped file is not what this profile gives')
        print('OK: the shipped file is up to date')
    else:
        open(OUT, 'wb').write(text.encode('ascii'))


main()
