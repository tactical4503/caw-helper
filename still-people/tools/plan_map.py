"""The overhead development map.  python tools/plan_map.py plan.json out.png"""
import json, sys
from PIL import Image, ImageDraw, ImageFont
d = json.load(open(sys.argv[1])); K = 8; X0, Z0, W, H = -126, -112, 254, 236
im = Image.new('RGB', (W * K, H * K), '#7f8f62'); g = ImageDraw.Draw(im); P = lambda p: ((p[0] - X0) * K, (p[1] - Z0) * K)
def f(s): return ImageFont.load_default(s)
def thick(pts, w, c):
    q = [P(p) for p in pts]; g.line(q, fill=c, width=int(w * K), joint='curve')
    for x, y in (q[0], q[-1]): r = w * K / 2; g.ellipse((x - r, y - r, x + r, y + r), fill=c)
A = {'asphalt': '#6a666e', 'gravel': '#a89c88', 'soil': '#9a7c5a', 'dirt': '#8a7458', 'sidewalk': '#c8c2b6'}
for a in d['areas']: g.polygon([P(p) for p in a[2]], fill=A[a[1]])
for r in d['paths'].values(): thick(r['pts'], r['w'], '#b8a888')
R = d['roads']
for r in R.values():
    if r['s']: thick(r['pts'], 2 * (r['h'] + r['s']), '#cfc9bd')
    if r['bulb']: x, y = P(r['pts'][-1]); q = (r['bulb'] + r['s']) * K; g.ellipse((x - q, y - q, x + q, y + q), fill='#cfc9bd')
for k, r in R.items():
    thick(r['pts'], 2 * r['h'], '#55525c' if k not in ('back',) else '#a89c88')
    if r['bulb']: x, y = P(r['pts'][-1]); q = r['bulb'] * K; g.ellipse((x - q, y - q, x + q, y + q), fill='#55525c')
C = {'ref': '#c8743a', 'apt': '#a85a4a', 'shop': '#d8b048', 'hall': '#d8b048', 'garage': '#d8b048', 'studio': '#8a70c0', 'office': '#8a70c0', 'mill': '#6a5048', 'shed': '#6a5048'}
for k, q in d['lots'].items():
    pts = [P(p) for p in q['c']]; g.polygon(pts, fill=C.get(q['k'], '#d8d0b8' if q['st'] != 'wild' else '#8a8478'), outline='#2a2028'); g.line(pts[:2], fill='#e84830', width=4)
    cx = sum(p[0] for p in pts) / 4; cy = sum(p[1] for p in pts) / 4; g.text((cx, cy), k, fill='#201820', font=f(17), anchor='mm')
for k, r in R.items(): m = r['pts'][len(r['pts']) // 2]; x, y = P(m); g.text((x, y), r['n'], fill='#fff4d8', font=f(20), anchor='mm', stroke_width=3, stroke_fill='#302830')
for n, p in d['districts'].values(): x, y = P(p); g.text((x, y), n.upper(), fill='#ffe08a', font=f(30), anchor='mm', stroke_width=4, stroke_fill='#302830')
g.line([(40, H * K - 40), (40 + 50 * K, H * K - 40)], fill='white', width=5); g.text((40, H * K - 75), '50 m    red edge = front door side', fill='white', font=f(22)); im.save(sys.argv[2])
