"""World furniture and landmarks.  python tools/blender/props.py   Origin = floor centre, front faces +Y (Godot -Z)."""
import os, sys, math
sys.path.insert(0, os.path.dirname(__file__)); ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
from kit import *
reset(); D = {}
def P(n, t=1.0): D[n] = Part(n, t); return D[n]
WD, DK, MT, RU, PL, CR, BK = 'wood|#ffffff', 'wood_dark|#ffffff', 'metal|#ffffff', 'rust|#ffffff', 'plaid|#ffffff', 'enamel|#ffffff', 'white|#17131a'
def legs(p, w, d, h, r=.03, m=DK):
    for x in (-w, w):
        for y in (-d, d): p.box((x, y, h / 2), (r * 2, r * 2, h), m)
def sofa(n, w, m):
    p = P(n, .8); p.box((0, 0, .22), (w, .85, .28), m).box((0, -.36, .55), (w, .2, .6), m, (1, .7)); [p.box((x * (w / 2 - .1), .02, .42), (.2, .85, .3), m) for x in (-1, 1)]; k = 2 if w > 1.3 else 1
    for i in range(k): p.box(((i - (k - 1) / 2) * (w - .42) / k, .08, .41), ((w - .46) / k, .66, .12), m)
    legs(p, w / 2 - .08, .35, .08)
sofa('sofa', 1.9, PL); sofa('armchair', .95, 'fabric|#8a4a5a'); sofa('armchair_green', .95, 'fabric|#5c7a58')
p = P('table'); p.box((0, 0, .73), (1.4, .85, .05), WD); legs(p, .62, .35, .71)
p = P('coffee_table'); p.box((0, 0, .4), (1.1, .55, .05), WD).box((0, 0, .16), (1.0, .45, .03), DK); legs(p, .5, .23, .38)
p = P('side_table'); p.box((0, 0, .56), (.45, .45, .04), WD); legs(p, .18, .18, .54)
p = P('chair'); p.box((0, .02, .44), (.42, .42, .05), WD); legs(p, .17, .17, .43, .022); p.box((-.17, -.18, .68), (.045, .04, .48), DK).box((.17, -.18, .68), (.045, .04, .48), DK).box((0, -.18, .83), (.36, .03, .16), WD)
p = P('folding_chair'); p.box((0, .03, .45), (.42, .4, .04), WD).box((0, -.17, .8), (.42, .03, .2), WD)
for x in (-.2, .2): p.tube([(x, .24, 0), (x, -.18, .92)], .014, MT, 4).tube([(x, -.24, 0), (x, .2, .45)], .014, MT, 4)
p = P('stool'); p.cyl((0, 0, .5), .19, .07, 'vinyl|#c8602c', 8); [p.tube([(math.cos(a) * .2, math.sin(a) * .2, 0), (math.cos(a) * .12, math.sin(a) * .12, .5)], .018, MT, 4) for a in (.8, 2.35, 3.95, 5.5)]
p = P('bed'); p.box((0, 0, .26), (1.35, 2.0, .24), DK).box((0, .02, .46), (1.3, 1.9, .2), 'fabric|#c8b8a0').box((0, .28, .5), (1.36, 1.36, .18), 'quilt|#ffffff').box((0, -.74, .62), (.95, .36, .13), 'fabric|#d8ccb8').box((0, -1.0, .6), (1.4, .06, 1.0), WD).box((0, 1.0, .36), (1.4, .06, .56), WD)
p = P('floor_lamp'); p.cyl((0, 0, 0), .15, .04, BK, 8).cyl((0, 0, .04), .015, 1.4, BK, 5).loft([(0, 0, 1.36, .23, .23), (0, 0, 1.68, .13, .13)], 'white|#ffd890*', 8)
p = P('table_lamp'); p.loft([(0, 0, 0, .07, .07), (0, 0, .1, .09, .09), (0, 0, .24, .025, .025)], CR, 7).loft([(0, 0, .22, .17, .17), (0, 0, .42, .1, .1)], 'white|#ffcf80*', 8)
p = P('tv_set'); p.box((0, 0, .48), (.85, .5, .62), DK, front='tv!|#ffffff'); legs(p, .34, .18, .18); p.tube([(0, 0, .79), (.25, 0, 1.15)], .007, MT, 3).tube([(0, 0, .79), (-.22, 0, 1.1)], .007, MT, 3)
P('fridge').box((0, 0, .9), (.75, .7, 1.8), CR, front='fridge!|#ffffff'); P('stove').box((0, 0, .46), (.75, .65, .92), CR, front='oven!|#ffffff', top=BK).box((0, -.3, 1.02), (.75, .06, .2), CR)
P('counter').box((0, 0, .45), (1.0, .6, .86), WD, front='cabinet!|#ffffff').box((0, .01, .9), (1.02, .64, .05), 'lino|#c8c0a8'); P('sink').box((0, 0, .45), (1.0, .6, .86), WD, front='cabinet!|#ffffff').box((0, .01, .9), (1.02, .64, .05), 'metal|#ffffff').box((0, .03, .925), (.55, .4, .01), 'metal|#484850').tube([(0, -.22, .92), (0, -.22, 1.16), (0, -.05, 1.18), (0, -.03, 1.1)], .015, MT, 5)
P('wall_cabinet').box((0, 0, 0), (1.0, .32, .65), WD, front='cabinet!|#ffffff'); P('washer').box((0, 0, .47), (.68, .66, .94), CR, front='washer!|#ffffff')
P('bookshelf').box((0, 0, .95), (1.0, .32, 1.9), DK, front='books!|#ffffff'); P('tin_shelf').box((0, 0, .85), (1.0, .35, 1.7), DK, front='tins!|#ffffff'); P('shoe_shelf').box((0, 0, 1.0), (1.3, .35, 2.0), DK, front='shoes!|#ffffff'); P('filing').box((0, 0, .65), (.9, .55, 1.3), MT, front='filing!|#ffffff')
P('dresser').box((0, 0, .42), (1.1, .48, .84), WD, front='filing!|#a07048'); P('wardrobe').box((0, 0, 1.0), (1.1, .58, 2.0), DK, front='cabinet!|#a07858')
p = P('boxes'); p.box((0, 0, .22), (.6, .5, .44), 'cardboard!|#ffffff').at(.08, .03, .44, rz=17).box((0, 0, .17), (.45, .4, .34), 'cardboard!|#e8dcc8')
P('box').box((0, 0, .2), (.5, .45, .4), 'cardboard!|#ffffff')
p = P('crate'); p.box((0, 0, .4), (.85, .85, .8), 'wood|#c0a888'); [p.box((0, 0, z), (.9, .9, .08), WD) for z in (.05, .75)]
p = P('payphone'); p.box((0, -.08, 1.35), (.5, .16, .95), MT).box((0, .04, 1.4), (.38, .16, .66), BK, front='payphone!|#ffffff').box((-.24, .1, 1.45), (.08, .09, .1), BK).box((-.24, .1, 1.18), (.08, .09, .1), BK).box((-.24, .13, 1.32), (.05, .05, .3), BK).tube([(-.24, .1, 1.13), (-.22, .14, .9), (-.05, .14, .82), (-.04, .08, 1.08)], .012, MT, 4).box((0, -.08, 1.9), (.56, .24, .16), 'sign_circles!|#ffffff')
p = P('payphone_post'); p.box((0, -.02, .45), (.12, .12, .9), MT); p.v += D['payphone'].v; b = len(p.v) - len(D['payphone'].v); p.f += [[b + i for i in f] for f in D['payphone'].f]; p.m += D['payphone'].m
p = P('phone_desk', .5); p.box((0, 0, .06), (.24, .22, .12), BK, (.8, .7)).tube([(-.15, 0, .13), (-.09, 0, .17), (.09, 0, .17), (.15, 0, .13)], [.035, .025, .025, .035], BK, 6).at(0, .03, .09, rx=-55).cyl((0, 0, 0), .065, .02, 'white|#d8ccb0', 8)
p = P('mailbox'); p.box((0, 0, .5), (.1, .1, 1.0), 'fence|#d8d0c0').loft([(0, .0, 1.0, .13, .24, .24, .8), (0, 0, 1.2, .13, .24, .24, .7), (0, 0, 1.29, .07, .22)], MT, 8).box((.14, -.05, 1.24), (.02, .05, .16), 'white|#c83a20').quad([(.115, .262, 1.03), (-.115, .262, 1.03), (-.115, .262, 1.25), (.115, .262, 1.25)], 'sign_nine!|#ffffff')
p = P('street_light'); p.cyl((0, 0, 0), .09, 5.4, 'wood_dark|#c0b0a0', 6, .07).tube([(0, 0, 5.2), (0, .5, 5.55), (0, 1.5, 5.6)], .035, MT, 5).box((0, 1.6, 5.56), (.22, .5, .1), MT).box((0, 1.6, 5.5), (.18, .42, .04), 'white|#ffc070*')
p = P('power_pole'); p.cyl((0, 0, 0), .14, 8.5, DK, 6, .1).box((0, 0, 7.9), (2.2, .1, .12), DK).box((0, 0, 7.2), (1.6, .1, .1), DK).cyl((.35, .1, 6.2), .18, .6, MT, 7); [p.cyl((x, 0, 7.96), .035, .12, 'white|#a8c0b8', 5) for x in (-1, -.5, .5, 1)]
def cards(p, layer, c, w, h, k=3, tint='#ffffff', tilt=0):
    for i in range(k):
        a = math.pi * i / k + .3; dx, dy = math.cos(a) * w / 2, math.sin(a) * w / 2; x, y, z = c; p.quad([(x - dx, y - dy, z - h / 2), (x + dx, y + dy, z - h / 2), (x + dx, y + dy, z + h / 2), (x - dx, y - dy, z + h / 2)], f'{layer}!|{tint}', True)
for nm, tint in (('tree', '#ffffff'), ('tree_red', '#e88870')):
    p = P(nm); p.tube([(0, 0, -.1), (.06, .02, 1.2), (-.05, 0, 2.6), (.1, .05, 3.8)], [.24, .17, .14, .08], DK, 6).tube([(0, 0, 2.0), (.7, .3, 3.1), (1.1, .5, 3.7)], [.09, .06, .03], DK, 5).tube([(0, 0, 2.4), (-.7, -.2, 3.3), (-1.1, -.4, 3.9)], [.09, .06, .03], DK, 5)
    for c, w in (((.1, 0, 4.4), 3.4), ((1.2, .5, 3.9), 2.5), ((-1.2, -.4, 4.1), 2.6), ((0, -.9, 3.7), 2.2), ((.1, 1.0, 3.8), 2.2)): cards(p, 'foliage', c, w, w * .85, 3, tint)
p = P('tree_bare'); cards(p, 'branches', (0, 0, 2.9), 5.8, 5.8, 2)
p = P('hedge'); [cards(p, 'hedge', (x, 0, .55), 1.5, 1.35, 3) for x in (-.8, 0, .8)]
p = P('bush'); cards(p, 'hedge', (0, 0, .5), 1.4, 1.2, 3); p = P('weeds'); cards(p, 'weeds', (0, 0, .42), 1.1, .9, 2)
P('fence').box((0, 0, .8), (2.0, .05, 1.6), 'fence!|#ffffff'); p = P('picket'); p.box((0, 0, .5), (2.0, .04, 1.0), 'fence!|#ffffff')
p = P('trash_can'); p.loft([(0, 0, 0, .24, .24), (0, 0, .75, .3, .3)], MT, 9).loft([(0, 0, .75, .32, .32), (0, 0, .84, .2, .2)], MT, 9); p = P('dumpster'); p.box((0, 0, .65), (2.0, 1.1, 1.1), 'metal|#80a088', (1.04, 1.1)).at(0, 0, 1.24, rx=6).box((0, 0, 0), (2.1, 1.25, .08), BK)
def car(n, tint):
    p = P(n); p.box((0, 0, .55), (1.75, 4.3, .55), f'metal|{tint}', front='car_front!|#ffffff').box((0, -.25, 1.05), (1.55, 2.3, .5), 'metal|#302c38', (.84, .72), top=f'metal|{tint}')
    for s_ in (-1, 1):
        p.quad([(s_ * .885, 2.15 * s_, .28), (s_ * .885, -2.15 * s_, .28), (s_ * .885, -2.15 * s_, 1.1), (s_ * .885, 2.15 * s_, 1.1)][::-1] if False else [(s_ * .885, -2.15 * s_, .2), (s_ * .885, 2.15 * s_, .2), (s_ * .885, 2.15 * s_, .84), (s_ * .885, -2.15 * s_, .84)], f'metal|{tint}')
        for y in (-1.35, 1.35): p.at(s_ * .8, y, .32, ry=90); p.cyl((0, 0, -.11), .32, .22, BK, 9); p.cyl((0, 0, -.115), .16, .23, MT, 7); p.M.pop()
        p.box((s_ * .6, -2.16, .62), (.3, .03, .14), 'white|#7a1810')
car('car', '#a06a50'); car('car_blue', '#6a7a98')
p = P('bus'); p.box((0, 0, 1.7), (2.4, 9.0, 2.5), CR, front='bus_front!|#ffffff', top=MT)
for s_ in (-1, 1):
    for i in range(3): y0 = -4.5 + i * 3; q = [(s_ * 1.215, y0 if s_ > 0 else y0 + 3, .45), (s_ * 1.215, y0 + 3 if s_ > 0 else y0, .45), (s_ * 1.215, y0 + 3 if s_ > 0 else y0, 2.95), (s_ * 1.215, y0 if s_ > 0 else y0 + 3, 2.95)]; p.quad(q, 'bus_side!|#ffffff')
    for y in (-2.8, 2.9): p.at(s_ * 1.1, y, .45, ry=90); p.cyl((0, 0, -.15), .45, .3, BK, 10); p.M.pop()
p = P('water_tower'); [p.tube([(math.cos(a) * 3.4, math.sin(a) * 3.4, 0), (math.cos(a) * 2.2, math.sin(a) * 2.2, 13)], .16, RU, 4) for a in (.78, 2.36, 3.93, 5.5)]; p.cyl((0, 0, 0), .5, 13, MT, 7).loft([(0, 0, 12, .8, .8), (0, 0, 13.4, 3.6, 3.6), (0, 0, 17, 3.7, 3.7), (0, 0, 19.2, .4, .4)], MT, 12)
for a in (0, 180): p.at(0, 0, 0, rz=a); p.quad([(1.6, 3.62, 13.9), (-1.6, 3.62, 13.9), (-1.6, 3.62, 16.8), (1.6, 3.62, 16.8)], 'sign_circles!|#ffffff'); p.M.pop()
p = P('desk'); p.box((0, 0, .74), (1.6, .75, .05), WD).box((.55, 0, .36), (.42, .68, .72), DK, front='filing!|#a07048').box((-.75, 0, .36), (.05, .7, .72), DK).box((0, -.33, .5), (1.5, .03, .45), DK)
P('desk_counter').box((0, 0, .53), (2.0, .55, 1.06), 'panel|#ffffff').box((0, 0, 1.08), (2.06, .7, .06), DK); P('copier').box((0, 0, .5), (.95, .7, 1.0), 'enamel|#e0dcc8', front='copier!|#ffffff').box((0, -.04, 1.05), (.9, .6, .1), BK); p = P('photo_booth'); p.box((-.55, 0, 1.05), (1.0, .95, 2.1), 'wain_teal|#ffffff', front='sign_phone!|#c0c0c0').box((.5, -.42, 1.05), (1.1, .1, 2.1), 'wain_teal|#ffffff').box((0, 0, 2.15), (2.15, 1.0, .12), 'white|#c8602c').box((.5, .4, 1.4), (1.1, .04, 1.2), 'curtain|#c86848')
P('vending').box((0, 0, .95), (.95, .8, 1.9), BK, front='vending!|#ffffff*'); P('jukebox').box((0, 0, .75), (.95, .6, 1.5), DK, front='jukebox!|#ffffff*'); P('speaker').box((0, 0, 0), (.5, .35, .7), 'wain_red|#ffffff', front='speaker!|#ffffff'); P('breaker').box((0, 0, 0), (.42, .12, .55), MT, front='breaker!|#ffffff'); P('postcard_rack').box((0, 0, 1.1), (.55, .3, 1.2), MT, front='postcards!|#ffffff').cyl((0, 0, 0), .04, .55, MT, 6).cyl((0, 0, 0), .24, .04, MT, 8)
p = P('radio', .5); p.box((0, 0, .12), (.38, .18, .24), DK, front='speaker!|#d0b090').tube([(.15, 0, .24), (.22, 0, .55)], .005, MT, 3); p = P('tape_deck'); p.box((0, 0, .07), (.5, .4, .14), DK, top='tape!|#ffffff')
P('parcel').box((0, 0, .11), (.42, .3, .22), 'cardboard!|#ffffff').box((0, 0, .11), (.43, .03, .225), 'white|#d8ccb0').box((0, 0, .11), (.03, .31, .225), 'white|#d8ccb0')
p = P('workbench'); p.box((0, 0, .86), (2.0, .7, .08), WD); legs(p, .92, .28, .84, .045); p.box((0, 0, .25), (1.8, .6, .04), DK).box((.6, .1, .95), (.3, .18, .1), RU); P('pegboard').quad([(1, 0, 0), (-1, 0, 0), (-1, 0, 1.2), (1, 0, 1.2)], 'pegboard!|#ffffff')
p = P('coat_rack'); p.cyl((0, 0, 0), .2, .04, DK, 7).cyl((0, 0, .04), .025, 1.75, DK, 5); [p.tube([(0, 0, 1.65), (math.cos(a) * .2, math.sin(a) * .2, 1.78)], .014, DK, 4) for a in (0, 1.57, 3.14, 4.7)]; p.loft([(.0, .16, .75, .25, .1), (0, .15, 1.35, .22, .1), (0, .1, 1.6, .1, .06)], 'fabric|#3a4060', 7)
P('ladder').box((-.22, 0, 1.2), (.05, .08, 2.4), WD).box((.22, 0, 1.2), (.05, .08, 2.4), WD); [D['ladder'].box((0, 0, .3 + i * .35), (.44, .05, .05), WD) for i in range(6)]
p = P('laundry_line'); p.box((-1.9, 0, 1.05), (.08, .08, 2.1), DK).box((1.9, 0, 1.05), (.08, .08, 2.1), DK).tube([(-1.9, 0, 2.05), (0, 0, 1.95), (1.9, 0, 2.05)], .01, BK, 3); [p.box((x, 0, 1.95 - h / 2), (w, .02, h), 'fabric|' + c) for x, w, h, c in ((-1.1, 1.1, 1.3, '#c8bca8'), (.15, .8, 1.0, '#a898b8'), (1.15, .9, 1.35, '#c8bca8'))]
p = P('furnace'); p.box((0, 0, .8), (.8, .8, 1.6), 'metal|#b0a090').cyl((.1, 0, 1.6), .14, 1.0, RU, 7).cyl((-.75, 0, 0), .28, 1.5, CR, 9).box((0, .41, .4), (.4, .03, .3), 'white|#ff7028*')
# --- Jubilee Lanes
p = P('lane_seat'); p.box((0, .02, .42), (1.7, .5, .12), 'vinyl|#8a1c24').box((0, -.24, .78), (1.7, .1, .62), 'vinyl|#8a1c24'); [p.box((x, y, z), (.24, d, h), 'vinyl|#e0d4b8') for x in (-.45, .45) for y, z, d, h in ((.02, .425, .51, .125), (-.24, .785, .11, .625))]; [p.box((x, 0, .18), (.08, .4, .36), BK) for x in (-.7, .7)]
p = P('ball_return'); p.box((0, 0, .3), (.7, 2.0, .6), 'wain_teal|#ffffff', (.8, .95)).box((0, 0, .64), (.55, 1.8, .08), BK); [p.ball((x, y, .76), .108, f'vinyl|{c}', 8, 5) for x, y, c in ((-.13, .6, '#8a2a20'), (.13, .35, '#4a3a88'), (-.12, .05, '#287878'), (.12, -.3, '#b06a20'), (-.1, -.6, '#28242c'))]
P('ball', .4).ball((0, 0, .108), .108, 'vinyl|#8a2a20', 8, 5); p = P('ball_rack'); p.box((0, 0, .55), (2.0, .5, 1.1), 'wain_red|#ffffff'); [p.ball((-.8 + i * .32, .22, .35 + j * .45), .108, 'vinyl|' + ['#8a2a20', '#4a3a88', '#287878', '#b06a20'][(i + j) % 4], 7, 4) for i in range(6) for j in range(2)]
P('pin', .4).loft([(0, 0, 0, .028, .028), (0, 0, .11, .06, .06), (0, 0, .24, .024, .024), (0, 0, .33, .032, .032), (0, 0, .38, .012, .012)], CR, 7).loft([(0, 0, .22, .028, .028), (0, 0, .255, .027, .027)], 'white|#a02018', 7, False)
P('pin_deck').box((0, 0, 1.0), (1.05, .1, 2.0), BK, front='pin_deck!|#ffffff'); p = P('score_desk'); p.box((0, 0, .45), (.9, .55, .9), 'wain_teal|#ffffff').at(0, .05, .95, rx=18).box((0, 0, 0), (.95, .6, .06), MT, top='sign_score!|#ffffff')
P('score_board').box((0, 0, 0), (2.6, .3, 1.7), BK, front='sign_score!|#ffffff*'); P('ashtray_table').cyl((0, 0, 0), .05, .55, BK, 6).cyl((0, 0, .55), .32, .05, DK, 9).cyl((0, 0, .6), .1, .035, MT, 7)
p = P('roof_pin'); p.loft([(0, 0, 0, .55, .55), (0, 0, 1.7, 1.1, 1.1), (0, 0, 3.7, .45, .45), (0, 0, 5.0, .62, .62), (0, 0, 5.9, .2, .2)], CR, 10).loft([(0, 0, 3.35, .55, .55), (0, 0, 3.6, .5, .5)], 'white|#ff3020*', 10, False).loft([(0, 0, 3.9, .5, .5), (0, 0, 4.15, .52, .52)], 'white|#ff3020*', 10, False)
P('tube_light').box((0, 0, 0), (1.3, .22, .07), MT).box((0, .0, -.05), (1.2, .07, .05), 'white|#ffffff*'); P('ceiling_lamp').cyl((0, 0, -.35), .01, .35, BK, 4).loft([(0, 0, -.52, .22, .22), (0, 0, -.35, .06, .06)], 'metal|#506a58', 8, False).ball((0, 0, -.47), .07, 'white|#ffe0a0*', 6, 4)
P('mech_board').box((0, 0, 1.2), (2.2, .35, 1.5), RU, front='breaker!|#ffffff').box((0, .02, .3), (2.0, .4, .6), MT); P('locker').box((0, 0, .95), (1.2, .5, 1.9), 'metal|#90b0a0', front='cabinet!|#a0c0b0'); P('stairs_step').box((0, 0, 0), (1, 1, 1), 'concrete|#ffffff'); P('basin').loft([(0, 0, .75, .1, .1), (0, 0, .9, .28, .22)], CR, 8).cyl((0, 0, 0), .07, .78, CR, 6)
for q in D.values(): q.build()
export('props', ROOT)
