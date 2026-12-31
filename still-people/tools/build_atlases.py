"""Turns the Higgsfield-painted source sheets into the engine's texture arrays.

  python tools/build_atlases.py      reads assets/source/higgsfield/*.webp
                                     writes assets/tex/{world,actor}.png + .json, icons.png, sky_*.png, ui_*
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
TILE2 = {'hf_exterior2': 'siding_blue siding_ochre shingle_cedar stucco stone brick_tan brick_orange brick_white roof_red roof_green roof_slate deck gravel soil lawn pooltile',
         'hf_interior2': 'paper_circles paper_nursery paper_fern paper_swan paper_fruit paint_mint paint_mustard paint_pink vinyl_hex terracotta parquet carpet_beige rug_red rug_blue tile_pink attic'}
DECAL2 = {'hf_fixtures2': 'door_blue door_green door_screen door_grand sash_dark sash_lit win_round win_lead portraits toys cabinet_cream mirror_cab tv_card tv_news frontpage door_motel'}
DECAL3 = {'hf_signs2': 'sign_mart sign_suds sign_video sign_pizza sign_auto sign_union sign_thrift sign_arcade sign_ch9 sign_press sign_wire sign_stop win_goods win_goods_dark win_flat sign_closed'}
KEEP_EDGE = {'rug_red', 'rug_blue', 'pooltile', 'tile_pink', 'terracotta', 'fence', 'garage', 'cardboard', 'door_plain', 'paper', 'cork', 'checker', 'checker_red', 'wain_red', 'wain_teal'}
def world():
    W['white'] = np.full((N, N, 4), 255, np.uint8)
    for table in (TILE, DECAL):
        for s, names in table.items():
            for n, im in zip(names.split(), cells(s, inset=.006 if table is TILE else .018)):
                a = np.asarray(im)[..., :3]; a = seamless(a, ax=(1,) if n in KEEP_EDGE else (0, 1)) if table is TILE and n not in ('checker', 'checker_red') else a
                W[n] = np.dstack([np.clip(np.round(a / 6) * 6, 0, 255).astype(np.uint8), np.full((N, N), 255, np.uint8)])
    for n, im in zip('foliage hedge branches weeds'.split(), cells('hf_foliage', 2, .03)):
        a = np.asarray(im).copy(); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); a[..., :3][a[..., 3] == 0] = (60, 36, 24); W[n] = a
def world2(): # added later: appended so every earlier layer keeps its place and its pixels
    for table in (TILE2, DECAL2):
        for s, names in table.items():
            for n, im in zip(names.split(), cells(s, inset=.012 if table is TILE2 else .018)):
                a = np.asarray(im)[..., :3]; a = a if table is DECAL2 or n.startswith('rug') else seamless(a, ax=(1,) if n in KEEP_EDGE else (0, 1)); W[n] = np.dstack([np.clip(np.round(a / 6) * 6, 0, 255).astype(np.uint8), np.full((N, N), 255, np.uint8)])
def world3(): # the town overhaul: shop signs and shop windows
    for s, names in DECAL3.items():
        for n, im in zip(names.split(), cells(s, inset=.018)): W[n] = np.dstack([np.clip(np.round(np.asarray(im)[..., :3] / 6) * 6, 0, 255).astype(np.uint8), np.full((N, N), 255, np.uint8)])
def world4(): # Weller County Correctional, and what is under it
    im = sheet('hf_prison'); c = im.width / 4; box = dict(pen_door=(2.2, .0, 2.78, 1), pen_drain=(1.02, 2.01, 1.5, 2.49), pen_grate=(1.28, 2.45, 1.78, 2.95), hell_blankets=(2.02, 3.02, 2.98, 3.98))
    names = 'pen_wall pen_wall2 pen_door pen_bars pen_height sign_weller sign_intake sign_property pen_lockers pen_drain pen_tally sign_wtv hell_drawers hell_tickets hell_blankets hell_ledger pen_grate'.split()
    for i, n in enumerate(names):
        x, y = i % 4, i // 4; e = .02; b = box.get(n, (x + e, y + e, x + 1 - e, y + 1 - e)); a = np.asarray(im.crop([round(v * c) for v in b]).resize((N, N), Image.BOX))[..., :3]
        if n in ('pen_wall', 'pen_drain', 'pen_tally', 'hell_tickets', 'hell_ledger', 'hell_blankets'): a = seamless(a)
        if n == 'pen_wall2': a = seamless(a, ax=(1,))
        W[n] = np.dstack([np.clip(np.round(a / 6) * 6, 0, 255).astype(np.uint8), np.full((N, N), 255, np.uint8)])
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
def actor2(): # added later, appended for the same reason
    wear = np.clip((noise(16, 3) * .6 + noise(8, 5) * .4 - .55) * 6, 0, 1); two = {'houndstooth': 1, 'pinstripe': 1, 'gingham': 1, 'floral': 1, 'hawaiian': 1}
    for n, im in zip('corduroy tweed herringbone houndstooth pinstripe gingham floral hawaiian terry fleece velour lace rib puffer fur croc'.split(), cells('hf_fabrics2')):
        g = seamless(np.repeat(grey(im)[..., None], 1, 2))[..., 0]
        if n in two: m = np.clip((g - np.percentile(g, 50 if n != 'pinstripe' else 90)) * 6 + .5, 0, 1); put(n, .72 + .28 * norm(g, .4), m, wear)
        else: put(n, norm(g, {'lace': .1, 'velour': .3, 'fur': .3, 'croc': .4}.get(n, .45)), None, wear)
    C = cells('hf_skins'); lo = dict(zip('skin_freckle skin_aged skin_scar skin_vitiligo skin_burn skin_grime skin_porcelain skin_stubble'.split(), (.66, .74, .62, .9, .6, .42, .55, .66)))
    for n, im in zip(lo, C[:8]): g = seamless(np.repeat(grey(im)[..., None], 1, 2))[..., 0]; put(n, norm(g, lo[n]), (g > .72).astype(float) if n == 'skin_vitiligo' else None, None)
    for n, im in zip('badge_moth badge_moon badge_sun badge_flame badge_hand badge_house badge_rabbit badge_heart'.split(), C[8:]): put(n, np.full((N, N), .94), np.ones((N, N)), wear * .6, (grey(im) > .5).astype(float))
def geo(names): # exact shapes nobody needs to paint: x, y run -1..1
    y, x = (np.mgrid[0:N, 0:N] - 63.5) / 64; r = np.hypot(x, y); a = np.arctan2(y, x); u, v = (x + 1) / 2, (y + 1) / 2; f = lambda q, n: np.floor(q * n) % 2
    hx = np.minimum.reduce([np.hypot((u * 4 + .5 * (j % 2) + .5) % 1 - .5, (v * 4 - j) * .87) for j in range(-1, 6)]); wx, wy = x + .22 * np.sin(y * np.pi * 2), y + .22 * np.sin(x * np.pi * 2); st = np.cos(a * 5 + np.pi / 2 * 5)
    G = dict(pat_grid=((u * 8) % 1 < .16) | ((v * 8) % 1 < .16), pat_diag=((u + v) * 6) % 1 < .5, pat_hex=hx < .36, pat_chevron=((v * 4 + np.abs((u * 4) % 2 - 1) * .5) * 1.0) % 1 < .5, pat_brick=((v * 8) % 1 > .16) & (((u * 4 + .5 * (np.floor(v * 8) % 2)) % 1) > .08),
        pat_rings=(np.hypot((u * 2) % 1 - .5, (v * 2) % 1 - .5) * 10) % 1 < .5, pat_warp=f((wx + 1) / 2, 8) != f((wy + 1) / 2, 8), pat_tri=((u * 4) % 1 + (v * 4) % 1) < 1, pat_cross=(np.abs((u * 4) % 1 - .5) < .12) & (np.abs((v * 4) % 1 - .5) < .36) | (np.abs((v * 4) % 1 - .5) < .12) & (np.abs((u * 4) % 1 - .5) < .36),
        pat_scallop=np.hypot((u * 4 + .5 * (np.floor(v * 8) % 2)) % 1 - .5, (v * 8) % 1 * .5) < .42, pat_half=u < .5, pat_split=v < .5, pat_quarter=(u < .5) != (v < .5), pat_fade=v > np.tile(np.array([[1, 9, 3, 11], [13, 5, 15, 7], [4, 12, 2, 10], [16, 8, 14, 6]]) / 17., (N // 4, N // 4)), pat_noise=np.random.default_rng(9).random((32, 32)).repeat(4, 0).repeat(4, 1) > .5,
        pat_wave=((v * 6 + .35 * np.sin(u * np.pi * 4)) % 1) < .45, pat_bigdot=np.hypot((u * 2) % 1 - .5, (v * 2) % 1 - .5) < .33, pat_ladder=((u % .5 < .08) | (u % .5 > .42)) | ((v * 8) % 1 < .3) & (u % .5 > .08),
        ink_disc=r < .92, ink_square=np.maximum(abs(x), abs(y)) < .86, ink_tri=(y < .8) & (y > -.85 + 1.9 * abs(x)), ink_bar=(abs(y) < .26) & (abs(x) < .94), ink_ring=(r < .92) & (r > .6), ink_cross=np.minimum(abs(x), abs(y)) < .22, ink_star=r < .56 + .36 * np.clip(st, -.75, 1), ink_dots=np.minimum.reduce([np.hypot(x - q, y) for q in (-.62, 0, .62)]) < .23, ink_arc=(r < .95) & (r > .68) & (y < -.1), ink_halfdisc=(r < .92) & (x < 0), ink_whole=np.maximum(abs(x), abs(y)) < .985, ink_rays=(np.floor((a / np.pi + 1) * 7) % 2 == 0) & (r > .25) & (r < .95))
    return {k: G[k].astype(float) for k in names} if names else G
def actor3(): # the big wardrobe: surfaces, two-dye patterns, face paint, sixteen more eyes and mouths
    wear = np.clip((noise(16, 3) * .6 + noise(8, 5) * .4 - .55) * 6, 0, 1); o = np.ones((N, N)); lo = dict(silk=.5, felt=.6, crackle=.62, steel=.45, rusted=.3, stone=.4, marble=.55, bark=.25, foil=.2, crease=.6, scale=.3, feather=.25, vein=.45, slime=.35, circuit=.35, mud=.4)
    for n, im in zip(lo, cells('hf_materials2')): put(n, norm(seamless(np.repeat(grey(im)[..., None], 1, 2))[..., 0], lo[n]), None, wear if n in ('silk', 'felt', 'steel', 'crease') else None)
    P = 'pat_rose pat_daisy pat_deco pat_damask pat_eyes pat_hands pat_phones pat_moths pat_cracks pat_leopard pat_zebra pat_thorns pat_testcard pat_pins pat_keys pat_drip'.split(), 'pat_houses pat_nightsky pat_rabbits pat_teeth pat_bones pat_webs pat_fish pat_rain pat_brush pat_splat pat_scribble pat_torn pat_folk pat_glass pat_maze pat_flames'.split()
    cl = A['cloth'][..., 0] / 255.
    for s, names in zip(('hf_patterns2', 'hf_patterns3'), P):
        for n, im in zip(names, cells(s, inset=.004)): put(n, cl, (grey(im) > .5).astype(float), wear)
    g = geo(None)
    for n in g:
        if n.startswith('pat_'): put(n, cl, g[n].astype(float), wear)
    I = 'ink_diamond ink_tear ink_smile ink_jagged ink_claws ink_bolt ink_spiral ink_swipe ink_palm ink_rouge ink_wing ink_burst ink_lash ink_weep ink_craze ink_arch'.split(), 'mark_freckles mark_scar mark_moles mark_furrow mark_crow mark_glyph mark_sigil mark_wreath mark_seam mark_gear mark_code mark_keyhole mark_web mark_rose mark_petal mark_stars'.split()
    for s, names in zip(('hf_paint', 'hf_paint2'), I):
        for n, im in zip(names, cells(s, inset=.01)): put(n, .94 * o, o, None, (grey(im) > .42).astype(float))
    for n in g:
        if n.startswith('ink_'): put(n, .94 * o, o, None, g[n].astype(float))
    yy, xx = np.mgrid[0:N, 0:N]; E = 'eye_mono eye_doll eye_smoky eye_sly eye_bulge eye_swollen eye_winged eye_angry eye_pleading eye_aside eye_stitched eye_weeping eye_beady eye_stare eye_laugh eye_blank'.split(); Q = 'mouth_full mouth_bud mouth_polite mouth_smirk mouth_laugh mouth_gap mouth_snarl mouth_bite mouth_tongue mouth_sunken mouth_dummy mouth_rictus mouth_braces mouth_gritted mouth_whistle mouth_pout'.split()
    for s, names in (('hf_eyes2', E), ('hf_mouths2', Q)):
        for n, im in zip(names, cells(s, inset=.02, resample=Image.NEAREST)):
            a = np.asarray(im, float)[..., :3] / 255; R, G, B = a[..., 0], a[..., 1], a[..., 2]; sclera = (B > .5) & (R < .45) & (G < .45); iris = (G > .5) & (R < .5) & (B < .5); gr = a.mean(2)
            skin = .5 + .5 * np.clip((gr - .1) / .72, 0, 1); skin = np.where(gr < .16, .08, skin); fade = np.clip(1.0 - (np.hypot((xx - 63.5) / 62, (yy - 63.5) / 60) - .62) / .36, 0, 1); skin = skin * fade + .97 * (1 - fade); r = np.where(sclera | iris, .95, skin); lips = np.clip(1.6 - np.hypot((xx - 64) / 50, (yy - 64) / 17) * 1.3, 0, 1) * .34 if s == 'hf_mouths2' else 0 * o
            put(n, r, np.where(iris, 1, lips), sclera.astype(float), (np.hypot((xx - 63.5) / 63, (yy - 63.5) / 61) < 1).astype(float))
    C = {} # where each painted iris sits: the shader needs it to give the eye another pupil
    for n, d in A.items():
        if not n.startswith('eye_'): continue
        m = d[..., 1] > 200; k = sum(np.roll(m, (i, j), (0, 1)).astype(int) for i in (-1, 0, 1) for j in (-1, 0, 1)); m &= k > 5; ys, xs = np.where(m); mx, my = np.median(xs), np.median(ys); q = np.hypot(xs - mx, ys - my) < 34; xs, ys = xs[q], ys[q]
        row = np.array([np.ptp(xs[ys == y]) + 1 if (ys == y).any() else 0 for y in range(N)]); rad = max(row.max() / 2, 4); dark = (d[..., 0] < 60) & (np.cumsum(m, 1) > 0) & (np.cumsum(m[:, ::-1], 1)[:, ::-1] > 0); dy, dx = np.where(dark); q = np.hypot(dx - mx, dy - my) < rad
        wide = np.where(row >= row.max() - 1)[0]; cx = (xs.min() + xs.max() + 1) / 2; cy = (ys.min() + ys.max() + 1) / 2 if np.ptp(ys) > rad * 1.6 else wide.mean() + .5; C[n] = [round(float(z) / N, 4) for z in (cx, cy, rad)]
    json.dump(C, open(f'{OUT}/eyes.json', 'w'))
def icons():
    names = 'ruler folding fork coin mints clapper belljaw key parcel leaguecoat transfers tape postcard chair mirror receiver'.split(); out = Image.new('RGBA', (64 * 16, 64)); im0 = cells('hf_icons', inset=.03, size=128, resample=Image.LANCZOS)
    for i, im in enumerate(im0):
        a = np.asarray(im).copy(); lum = a[..., :3].min(2); bg = np.zeros((128, 128), bool); q = deque([(0, 0), (0, 127), (127, 0), (127, 127)] + [(0, k) for k in range(128)] + [(127, k) for k in range(128)] + [(k, 0) for k in range(128)] + [(k, 127) for k in range(128)])
        while q:
            y, x = q.popleft()
            if 0 <= y < 128 and 0 <= x < 128 and not bg[y, x] and lum[y, x] > 205: bg[y, x] = True; q.extend(((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)))
        a[..., 3] = np.where(bg, 0, 255); out.paste(Image.fromarray(a).resize((64, 64), Image.BOX), (i * 64, 0))
    out.save(f'{OUT}/icons.png', optimize=True); json.dump(names, open(f'{OUT}/icons.json', 'w'))
def icons2():
    """second icon sheet, painted on magenta"""
    names = 'knife hammer bat hatchet nailer flare camera umbrella potlid remote motelkey newspaper dialring shavemirror nightlight watch'.split(); old = Image.open(f'{OUT}/icons.png'); had = json.load(open(f'{OUT}/icons.json')); out = Image.new('RGBA', (64 * (len(had) + 16), 64)); out.paste(old, (0, 0))
    for i, im in enumerate(cells('hf_icons2', inset=.012, size=256, resample=Image.LANCZOS)):
        a = np.asarray(im).astype(float).copy(); r, g, b = a[..., 0], a[..., 1], a[..., 2]; key = np.clip((np.minimum(r, b) - g - 40) / 90, 0, 1); key = np.where(np.abs(r - b) > 70, 0, key); a[..., 0] = np.where(key > .1, np.minimum(r, g + 30), r); a[..., 2] = np.where(key > .1, np.minimum(b, g + 30), b); a[..., 3] = np.where(key > .5, 0, 255)
        k = Image.fromarray(a.astype(np.uint8)); m = np.asarray(k)[..., 3:4] / 255.; pm = np.dstack([a[..., :3] * m, a[..., 3]]); s = np.asarray(Image.fromarray(pm.astype(np.uint8)).resize((64, 64), Image.BOX)).astype(float); al = s[..., 3:4] / 255.; s[..., :3] = np.where(al > .01, s[..., :3] / np.maximum(al, .01), 0); s[..., 3] = np.where(s[..., 3] > 110, 255, 0); out.paste(Image.fromarray(np.clip(s, 0, 255).astype(np.uint8)), ((len(had) + i) * 64, 0))
    out.save(f'{OUT}/icons.png', optimize=True); json.dump(had + names, open(f'{OUT}/icons.json', 'w'))
def icons3():
    """the borrowed laws, painted with a soft glow around them: keep only what is solid"""
    names = 'tilt replay standin swap loose dark mirrored shadow sleep door moth watchstop'.split(); names = ['law_' + n for n in names]; old = Image.open(f'{OUT}/icons.png'); had = json.load(open(f'{OUT}/icons.json')); out = Image.new('RGBA', (64 * (len(had) + 12), 64)); out.paste(old, (0, 0)); im = sheet('hf_laws'); c = im.width / 4; r = im.height / 3
    for i in range(12):
        x, y = i % 4, i // 3 * 0 + i // 4; q = im.crop((round(x * c + 6), round(y * r + 6), round((x + 1) * c - 6), round((y + 1) * r - 6))); a = np.asarray(q).copy(); a[..., 3] = np.where(a[..., 3] > 243, 255, 0); q = Image.fromarray(a); q = q.crop(Image.fromarray(np.asarray(Image.fromarray(a[..., 3]).resize((q.width // 4, q.height // 4), Image.BOX)) // 200 * 255).resize(q.size).getbbox()); n = max(q.size); sq = Image.new('RGBA', (n, n)); sq.paste(q, ((n - q.width) // 2, (n - q.height) // 2)); f = np.asarray(sq).astype(float); m = f[..., 3:] / 255; s = np.asarray(Image.fromarray(np.dstack([f[..., :3] * m, f[..., 3]]).astype(np.uint8)).resize((60, 60), Image.BOX)).astype(float); al = s[..., 3:] / 255; s[..., :3] = np.where(al > .01, s[..., :3] / np.maximum(al, .01), 0); s[..., 3] = np.where(s[..., 3] > 110, 255, 0); out.paste(Image.fromarray(np.clip(s, 0, 255).astype(np.uint8)), ((len(had) + i) * 64 + 2, 2))
    out.save(f'{OUT}/icons.png', optimize=True); json.dump(had + names, open(f'{OUT}/icons.json', 'w'))
def world5(): # 0.5.1: signs of life. Shelves, October, the studio, a cell somebody lived in
    cut = dict(oct_pumpkin=lambda a: (a[..., 0] > a[..., 2] + 34) & (a[..., 0] > 92), oct_ghost=lambda a: a.mean(2) > 112, oct_bones=lambda a: a.mean(2) > 84, street_mailbox=lambda a: a.max(2) > 62)
    for s, names in {'hf_dress1': 'cell_notes cell_scratch stu_floor stu_foam stu_monitors stu_mirror stu_console low_drawers shelf_trophies shelf_records shelf_sewing shelf_radio wall_fishing shelf_medicine shelf_toys shelf_faith',
                     'hf_dress2': 'oct_pumpkin oct_bats oct_ghost oct_bones home_calendar home_corkboard home_drawing home_plans ad_coffee ad_bowling ad_tv ad_harvest street_cat street_timetable street_mailbox street_lid'}.items():
        for n, im in zip(names.split(), cells(s, inset=.014)):
            a = np.asarray(im)[..., :3].astype(int); m = np.full((N, N), 255, np.uint8)
            if n in cut:
                k = cut[n](a); k[:3] = k[-3:] = False; k[:, :3] = k[:, -3:] = False; m = np.where(k, 255, 0).astype(np.uint8); hole = np.zeros((N, N), bool); q = deque([(0, 0)]); hole[0, 0] = True  # only what the edge can reach is cut away
                while q:
                    y, x = q.popleft()
                    for j, i in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                        if 0 <= j < N and 0 <= i < N and not hole[j, i] and not k[j, i]: hole[j, i] = True; q.append((j, i))
                m = np.where(hole, 0, 255).astype(np.uint8)
            if n in ('stu_foam', 'low_drawers'): a = seamless(a)
            W[n] = np.dstack([np.clip(np.round(a / 6) * 6, 0, 255).astype(np.uint8), m])
def stamped(s):
    """the same painting pressed in ivory ink on charcoal: a picture has to read at forty pixels, over any room"""
    a = s[..., :3].astype(float) / 255; l = a @ np.array([.35, .5, .15]); lo, hi = np.percentile(l, 35), np.percentile(l, 97); t = np.clip((l - lo) / (hi - lo + 1e-6), 0, 1) ** .8; t = t * t * (3 - 2 * t)
    o = (np.array([24, 24, 25]) + (np.array([240, 228, 200]) - np.array([24, 24, 25])) * t[..., None]) / 255 * .72 + np.clip(a * 1.8 * t[..., None], 0, 1) * .28
    return np.dstack([(np.clip(o, 0, 1) * 255).astype(np.uint8), s[..., 3]])
CARDS = [('hf_powers', 6, """law_wind law_mark law_light law_kneel law_wound law_applause law_thin law_snare law_look law_airwave law_nap law_passenger law_vow law_limp law_fetch law_borrow law_call law_hush
    kind_human kind_killer kind_alien kind_deity kind_mechanical kind_entertainer kind_phantom kind_hunter kind_witness kind_broadcast kind_dreamer kind_host kind_saint kind_doll kind_collector kind_nobody fitting tape2"""),
  ('hf_cards1', 6, """ab_sand ab_talk ab_brick ab_run ab_lid ab_home ab_throw ab_ankle ab_tracks ab_behind ab_stride ab_floor ab_reel ab_hand ab_pose ab_tea ab_headturn ab_thread
    ab_apart ab_sisters - ab_claw - ab_lure ab_battery ab_shutter ab_show ab_arm ab_flat ab_hug ab_button ab_stuffing ab_climb ab_stuffed ab_giant ab_well"""),
  ('hf_cards2', 6, """ab_lift ab_abduct ab_probe ab_disc ab_sideways ab_bubble ab_saucer ab_muscle ab_lookout ab_stagehand ab_order ab_letter ab_trade ab_fallguy ab_board ab_radar ab_saw ab_tripod
    ab_fuse ab_parts ab_hook ab_plate ab_redline ab_paper ab_sandman ab_rooms ab_sheep ab_cut ab_rewind ab_awake ab_sheet ab_cold ab_coat ab_glass ab_puddle ab_outline"""),
  ('hf_cards3', 6, """ab_house ab_tendril ab_grow ab_spit ab_eat ab_arms ab_legs ab_shed ab_hatch ab_circle ab_seance ab_price ab_poppet ab_grimoire bg_registry ab_cards bg_tenant -
    class_doll - class_plush class_alien class_mastermind class_cyborg class_dream class_apparition class_mutant class_occultist mat_flesh mat_felt - mat_tin mat_static mat_chrome mat_chitin mat_fungus"""),
  ('hf_cards4', 3, 'ab_scream ab_eyes class_animatronic class_slasher class_human mat_porcelain bg_convict bg_local ab_descent')]
def cards():
    """painted cards for powers, kinds, classes and bodies: 96 pixels, sixteen to a row"""
    names, ims = [], []
    for src, grid, ns in CARDS:
        ims0 = cells(src, grid=grid, inset=.012, size=384, resample=Image.LANCZOS)
        if src == 'hf_cards4':  # its rows came out uneven
            q = sheet(src); k = q.width / 700; ims0 = [q.crop([round(z * k) for z in (x * 233.3 + (233.3 - w) / 2, y0, x * 233.3 + (233.3 + w) / 2, y1)]) for y0, y1, w in ((1, 206, 206), (209, 423, 214), (428, 699, 231)) for x in range(3)]
        for n, im in zip(ns.split(), ims0):
            if n == '-': continue
            s = np.asarray(im.resize((94, 94), Image.LANCZOS)).copy(); s[..., 3] = 255
            for y, x in ((0, 0), (0, 1), (1, 0)): s[[y, -1 - y], x, 3] = 0; s[[y, -1 - y], -1 - x, 3] = 0
            names.append(n); ims.append(stamped(s) if n.split('_')[0] != 'mat' else s)
    out = Image.new('RGBA', (96 * 16, 96 * -(-len(ims) // 16)))
    for i, s in enumerate(ims): out.paste(Image.fromarray(s), (i % 16 * 96 + 1, i // 16 * 96 + 1))
    out.save(f'{OUT}/cards.png', optimize=True); json.dump(names, open(f'{OUT}/cards.json', 'w')); print('cards', len(names))
def interface():
    sheet('hf_ui_paper').convert('RGB').resize((654, 876), Image.LANCZOS).save(f'{OUT}/ui_paper.webp', quality=92)
    a = np.asarray(sheet('hf_ui_carbon').resize((512, 512), Image.LANCZOS), float)[..., :3]; g = a.mean(2, keepdims=True); a = np.clip((a * .45 + g * .55) * np.array([.62, .5, .74]), 0, 255); Image.fromarray(a.astype(np.uint8)[56:456]).resize((960, 750), Image.LANCZOS).save(f'{OUT}/ui_carbon.webp', quality=92)
    for n in ('vacant', 'desk'): sheet(f'hf_ui_{n}').convert('RGB').resize((960, 540), Image.LANCZOS).save(f'{OUT}/ui_{n}.webp', quality=90)
    im = np.asarray(sheet('hf_ui_form').convert('RGB')).copy(); k = im.shape[1] / 768  # lift the ruled lines out: the game sets its own
    for y0, y1, xs in ((70, 188, (503,)), (108, 143, (370,)), (146, 188, (302, 543)), (739, 786, (310, 506)), (791, 898, (445,))):
        for x in xs: a, b, c, w = int(y0 * k) - 3, int(y1 * k) + 4, int(x * k), 6; im[a:b, c - w:c + w] = im[a:b, c + w:c + 3 * w]
    for y in (107, 144, 190, 737, 788): c, w = int(y * k), 6; im[c - w:c + w, int(108 * k) + 1:int(726 * k)] = im[c + w:c + 3 * w, int(108 * k) + 1:int(726 * k)]
    Image.fromarray(im).resize((im.shape[1] * 3 // 4, im.shape[0] * 3 // 4), Image.LANCZOS).save(f'{OUT}/ui_form.webp', quality=92)
    f = sheet('hf_ui_folder').convert('RGB'); f.crop((36, 14, 1564, 886)).resize((1360, 776), Image.LANCZOS).save(f'{OUT}/ui_folder.webp', quality=90); sheet('hf_ui_record').convert('RGB').resize((600, 800), Image.LANCZOS).save(f'{OUT}/ui_record.webp', quality=90)
    d = np.asarray(sheet('hf_ui_desk').convert('RGB').resize((1280, 720), Image.LANCZOS), float); g = d.mean(2, keepdims=True); Image.fromarray(np.clip(np.where(d[..., 2:] > d[..., :1], g * np.array([.98, 1.0, 1.02]) + 5, d), 0, 255).astype(np.uint8)).save(f'{OUT}/ui_desk.webp', quality=90)
    r = np.random.default_rng(1998); q = np.asarray(Image.fromarray((r.random((90, 160)) * 255).astype(np.uint8)).resize((1280, 720), Image.BICUBIC), float) / 255 - .5; h = r.random((720, 1280)) - .5; b = np.array([24, 24, 25]) + (q * 5 + h * 3)[..., None]; Image.fromarray(np.clip(b, 0, 255).astype(np.uint8)).save(f'{OUT}/ui_board.webp', quality=88)
def skies():
    for n in ('dusk', 'night', 'dawn', 'day'):
        im = sheet(f'hf_sky_{n}').convert('RGB').resize((1024, 384), Image.BOX); a = np.asarray(im, float); w = np.linspace(0, 1, 96)[None, :, None]; body = a[:, :928].copy(); body[:, :96] = a[:, :96] * w + a[:, 928:] * (1 - w); Image.fromarray(body.astype(np.uint8)).resize((1024, 384), Image.BOX).save(f'{OUT}/sky_{n}.png', optimize=True)
def save(kind, d):
    names = list(d); rows = -(-len(names) // 8); s = np.zeros((rows * N, 8 * N, 4), np.uint8)
    for i, n in enumerate(names): s[i // 8 * N:i // 8 * N + N, i % 8 * N:i % 8 * N + N] = d[n]
    Image.fromarray(s).save(f'{OUT}/{kind}.png', optimize=True); json.dump(names, open(f'{OUT}/{kind}.json', 'w')); print(kind, len(names), 'layers')
if __name__ == '__main__':
    import sys
    if len(sys.argv) > 1: [globals()[k]() for k in sys.argv[1:]]; sys.exit()
    world(); world2(); world3(); world4(); world5(); actor(); actor2(); actor3(); save('world', W); save('actor', A); icons(); icons2(); icons3(); cards(); interface(); skies()
