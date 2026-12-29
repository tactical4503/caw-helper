"""Turns the Higgsfield-painted source sheets into the engine's texture arrays.

  python tools/build_atlases.py      reads assets/source/higgsfield/*.webp
                                     writes assets/tex/{world,actor}.png + .json, icons.png, sky_*.png, ui_*.png
WORLD layers: full colour + cutout alpha.   ACTOR layers are data: R shade, G second-dye mask, B wear (or sclera), A cutout.
Every layer is 128px. To replace a surface: repaint its cell in the source sheet and re-run.
"""
import json, os
import numpy as np
from PIL import Image
from collections import deque
N = 128; ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SRC = f'{ROOT}/assets/source/higgsfield'; OUT = f'{ROOT}/assets/tex'
def sheet(n): return Image.open(f'{SRC}/{n}.webp').convert('RGBA')
def cells(n, grid=4, inset=.012, size=N, resample=Image.BOX):
    im = sheet(n); c = im.width / grid; i = c * inset; return [im.crop((round(x * c + i), round(y * c + i), round((x + 1) * c - i), round((y + 1) * c - i))).resize((size, size), resample) for y in range(grid) for x in range(grid)]
def seamless(a, blend=14, ax=(0, 1)):
    """cross-fade opposite edges so the tile repeats"""
    a = a.astype(float)
    for axis in ax:
        b = np.moveaxis(a, axis, 0); n = b.shape[0]; w = np.linspace(.5, 0, blend)[:, None, None]; top, bot = b[:blend].copy(), b[n - blend:][::-1].copy()
        b[:blend] = top * (1 - w) + bot * w; b[n - blend:] = (bot * (1 - w) + top * w)[::-1]; a = np.moveaxis(b, 0, axis)
    return a
def noise(cell, seed):
    r = np.random.default_rng(seed); c = N // cell; g = Image.fromarray((r.random((c, c)) * 255).astype(np.uint8)); g = np.asarray(Image.fromarray(np.tile(np.asarray(g), (3, 3))).resize((N * 3, N * 3), Image.BICUBIC), float)[N:2 * N, N:2 * N] / 255; return g
W, A = {}, {}
TILE = {'hf_exterior': 'siding siding_violet siding_cream brick asphalt sidewalk grass leaves dirt shingle fence garage concrete rust metal enamel',
        'hf_interior': 'wood wood_dark panel hardwood lane checker checker_red lino bath carpet carpet_violet carpet_lanes wain_red wain_teal ceiling plaster',
        'hf_fabric': 'paper_green paper_brown paper_rose paper_blue fabric plaid quilt vinyl curtain cardboard blinds door_plain static paper cork velvet'}
DECAL = {'hf_fixtures': 'door win_dark win_lit win_blinds mural books shoes tins cabinet oven fridge washer bus_side filing speaker breaker',
         'hf_signs': 'sign_office sign_circles sign_jubilee sign_nine sign_sealed sign_shoes sign_diner sign_missing sign_score sign_staff poster_league poster_phone postcards board_kid newspaper sign_phone',
         'hf_machines': 'payphone vending jukebox copier tape tv pegboard map eye_blinds timecard neon_pin door_service car_side car_front bus_front pin_deck'}
KEEP_EDGE = {'fence', 'garage', 'cardboard', 'door_plain', 'paper', 'cork', 'checker', 'checker_red', 'wain_red', 'wain_teal'}
def world():
    W['white'] = np.full((N, N, 4), 255, np.uint8)
    for table in (TILE, DECAL):
        for s, names in table.items():
            for n, im in zip(names.split(), cells(s, inset=.006 if table is TILE else .018)):
                a = np.asarray(im)[..., :3]; a = seamless(a, ax=(1,) if n in KEEP_EDGE else (0, 1)) if table is TILE and n not in ('checker', 'checker_red') else a
                W[n] = np.dstack([np.clip(np.round(a / 6) * 6, 0, 255).astype(np.uint8), np.full((N, N), 255, np.uint8)])
    for n, im in zip('foliage hedge branches weeds'.split(), cells('hf_foliage', 2, .03)):
        a = np.asarray(im).copy(); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); a[..., :3][a[..., 3] == 0] = (60, 36, 24); W[n] = a
def norm(g, lo=.35, hi=1.0): a, b = np.percentile(g, 2), np.percentile(g, 98); return np.clip(lo + (g - a) / (b - a + 1e-6) * (hi - lo), 0, 1.1)
def put(n, r, g=None, b=None, a=None):
    z = np.zeros((N, N)); A[n] = np.dstack([np.clip(np.round(q * 40) / 40, 0, 1) * 255 for q in (r, z if g is None else g, z if b is None else b, z + 1 if a is None else a)]).astype(np.uint8)
def grey(im): return np.asarray(im.convert('L'), float) / 255
def actor():
    wear = np.clip((noise(16, 3) * .6 + noise(8, 5) * .4 - .55) * 6, 0, 1); o = np.ones((N, N)); put('plain', o * .96, None, wear)
    lo = {'skin': .88, 'cloth': .5, 'denim': .45, 'knit': .4, 'leather': .5, 'rubber': .75, 'patent': .28, 'enamel': .55, 'brass': .42, 'wood': .5, 'paper': .72, 'hair': .3, 'pleat_plain': .35, 'slats': .4, 'quilt': .5, 'burlap': .4}
    M = {}
    for n, im in zip(lo, cells('hf_materials')):
        g = seamless(np.repeat(grey(im)[..., None], 1, 2))[..., 0]; s = norm(g, lo[n]); M[n] = s; put(n, s, None, np.clip((.62 - g) * 6, 0, 1) if n == 'enamel' else wear)
    P = {n: (grey(im) > .5).astype(float) for n, im in zip('stripe_v stripe_h check plaid dots stars argyle zig camo badge_star badge_circles badge_pin badge_eye teardrop crescent badge_phone'.split(), cells('hf_patterns', inset=.004))}
    for n, m in P.items():
        if n.startswith('badge') or n in ('teardrop', 'crescent'): put(n, .8 + .2 * M['quilt'] if n == 'badge_star' else .92 * o, o, wear * .6, m)
        else: put(n, M['cloth'], m, wear)
    put('pleat', M['pleat_plain'], (np.floor(np.arange(N) / 16)[None, :] % 2) * o, wear); put('knit_band', M['knit'], ((np.arange(N)[:, None] % 64) < 14) * o, wear)
    lens, cnt, grl, mesh = [grey(c) for c in cells('hf_optics', 2, .02)]
    yy, xx = np.mgrid[0:N, 0:N]; put('lens', lens * 1.1); put('counter', cnt); put('grille', norm(grl, .06)); put('mesh', norm(mesh, .2), None, wear, (mesh > .3).astype(float))
    names = 'eye_tired eye_wide eye_stern eye_sad eye_narrow eye_soft eye_old eye_hollow mouth_flat mouth_frown mouth_crooked mouth_pursed mouth_open mouth_teeth mouth_thin mouth_stitched'.split()
    for n, im in zip(names, cells('hf_faces', inset=.02, resample=Image.NEAREST)):
        a = np.asarray(im, float)[..., :3] / 255; R, G, B = a[..., 0], a[..., 1], a[..., 2]; sclera = (B > .5) & (R < .45) & (G < .45); iris = (G > .5) & (R < .5) & (B < .5); g = a.mean(2)
        skin = .5 + .5 * np.clip((g - .1) / .72, 0, 1); skin = np.where(g < .16, .08, skin); fade = np.clip(1.0 - (np.hypot((xx - 63.5) / 62, (yy - 63.5) / 60) - .62) / .36, 0, 1); skin = skin * fade + .97 * (1 - fade)
        r = np.where(sclera, .95, np.where(iris, .95, skin)); lips = np.clip(1.6 - np.hypot((xx - 64) / 50, (yy - 64) / 17) * 1.3, 0, 1) * .34 if n.startswith('mouth') else np.zeros((N, N))
        put(n, r, np.where(iris, 1, lips), sclera.astype(float), (np.hypot((xx - 63.5) / 63, (yy - 63.5) / 61) < 1).astype(float))
def icons():
    names = 'ruler folding fork coin mints clapper belljaw key parcel leaguecoat transfers tape postcard chair mirror receiver'.split(); out = Image.new('RGBA', (64 * 16, 64)); im0 = cells('hf_icons', inset=.03, size=128, resample=Image.LANCZOS)
    for i, im in enumerate(im0):
        a = np.asarray(im).copy(); lum = a[..., :3].min(2); bg = np.zeros((128, 128), bool); q = deque([(0, 0), (0, 127), (127, 0), (127, 127)] + [(0, k) for k in range(128)] + [(127, k) for k in range(128)] + [(k, 0) for k in range(128)] + [(k, 127) for k in range(128)])
        while q:
            y, x = q.popleft()
            if 0 <= y < 128 and 0 <= x < 128 and not bg[y, x] and lum[y, x] > 205: bg[y, x] = True; q.extend(((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)))
        a[..., 3] = np.where(bg, 0, 255); out.paste(Image.fromarray(a).resize((64, 64), Image.BOX), (i * 64, 0))
    out.save(f'{OUT}/icons.png', optimize=True); json.dump(names, open(f'{OUT}/icons.json', 'w'))
def skies():
    for n in ('dusk', 'night', 'dawn'):
        im = sheet(f'hf_sky_{n}').convert('RGB').resize((1024, 384), Image.BOX); a = np.asarray(im, float); w = np.linspace(0, 1, 96)[None, :, None]; body = a[:, :928].copy(); body[:, :96] = a[:, :96] * w + a[:, 928:] * (1 - w); Image.fromarray(body.astype(np.uint8)).resize((1024, 384), Image.BOX).save(f'{OUT}/sky_{n}.png', optimize=True)
    for n, im in zip('mint bone ink orange'.split(), cells('hf_panels', 2, .008, 96, Image.LANCZOS)): im.convert('RGB').save(f'{OUT}/ui_{n}.png', optimize=True)
def save(kind, d):
    names = list(d); rows = -(-len(names) // 8); s = np.zeros((rows * N, 8 * N, 4), np.uint8)
    for i, n in enumerate(names): s[i // 8 * N:i // 8 * N + N, i % 8 * N:i % 8 * N + N] = d[n]
    Image.fromarray(s).save(f'{OUT}/{kind}.png', optimize=True); json.dump(names, open(f'{OUT}/{kind}.json', 'w')); print(kind, len(names), 'layers')
world(); actor(); save('world', W); save('actor', A); icons(); skies()
