"""What powers bring with them: things that walk, hover, honk and shoot. Imported by props.py. Front faces +Y."""
import math
def build(P, D, G):
    BK, MT, RU = G['BK'], G['MT'], G['RU']
    # a sheep somebody thought up: lumpy wool in four rolls, a dark patient face, thin legs
    p = P('p_sheep', .5); W = 'felt|#e8e2d4'
    p.ball((0, -.02, .52), .27, W, 9, 6, (.95, 1.45, .95)); [p.ball((x, y, z), r, W, 6, 4) for x, y, z, r in ((-.17, .2, .62, .13), (.17, .2, .62, .13), (-.2, -.1, .64, .14), (.2, -.1, .64, .14), (0, -.3, .62, .15), (0, .05, .74, .15), (-.15, -.32, .5, .12), (.15, -.32, .5, .12))]
    p.loft([(0, .36, .56, .1, .1), (0, .47, .57, .095, .1), (0, .5, .5, .07, .11), (0, .56, .42, .045, .06)], 'felt|#2c2630', 8); p.ball((0, .4, .7), .1, W, 6, 4)
    for s in (-1, 1):
        p.at(.12 * s, .42, .6, ry=70 * s); p.loft([(0, 0, 0, .02, .035), (0, 0, .07, .035, .05), (0, 0, .15, .01, .015)], 'felt|#3a323c', 5); p.M.pop(); p.ball((.055 * s, .545, .56), .014, 'white|#e8c050*', 5, 3)
        for y in (.18, -.26): p.cyl((.12 * s, y, 0), .032, .34, 'felt|#2c2630', 5, .04)
    # something newly out: a soft body on four quick legs, all mouth
    p = P('p_hatch', .3); F = 'flesh|#b06070'; p.ball((0, -.03, .17), .13, F, 8, 5, (.9, 1.25, .85)); p.loft([(0, .08, .17, .1, .09), (0, .17, .19, .105, .09), (0, .22, .19, .08, .07)], F, 9); p.ball((0, .21, .19), .065, 'white|#30101c', 8, 4, (1, .6, .8))
    for i in range(8): a = math.tau * i / 8; x, z = math.cos(a) * .07, math.sin(a) * .055; p.poly([(x * 1.1 - .012, .235, .19 + z * 1.1), (x * 1.1 + .012, .235, .19 + z * 1.1), (x * .6, .25, .19 + z * .6)], [(0, 1, 2), (2, 1, 0)], 'white|#f0e8d0')
    for s in (-1, 1):
        p.ball((.05 * s, .12, .285), .026, 'white|#e8d060*', 6, 4)
        for y, k in ((.09, 1), (-.12, -1)): p.tube([(.08 * s, y, .16), (.19 * s, y + .05 * k, .21), (.21 * s, y + .08 * k, .0)], [.03, .022, .008], F, 5)
    p.tube([(0, -.17, .17), (0, -.28, .24), (.03, -.33, .36)], [.035, .02, .006], F, 5)
    # a saucer the size of a dinner plate: two pressed halves, a rolled seam, a glass dome, lights round the edge
    p = P('p_saucer', .3); C = 'metal|#a8b8b8'; p.loft([(0, 0, .0, .07, .07), (0, 0, .03, .17, .17), (0, 0, .06, .27, .27), (0, 0, .075, .285, .285), (0, 0, .09, .27, .27), (0, 0, .13, .15, .15), (0, 0, .145, .13, .13)], C, 16).loft([(0, 0, .145, .115, .115), (0, 0, .19, .1, .1), (0, 0, .225, .055, .055), (0, 0, .235, .01, .01)], 'white|#80e0d0*', 10); p.cyl((0, 0, -.008), .055, .012, 'white|#c0fff0*', 10)
    for i in range(8): a = math.tau * i / 8; p.ball((math.cos(a) * .235, math.sin(a) * .235, .052), .016, 'white|#ffc060*' if i % 2 else 'white|#60e0d0*', 5, 3)
    # camera tripod, bench motor, two barrels: made on a kitchen table out of what there was
    p = P('p_tripod', .5); 
    for i in range(3): a = math.tau * i / 3 + math.pi / 2; x, y = math.cos(a), math.sin(a); p.tube([(x * .04, y * .04, .66), (x * .19, y * .19, .33)], .02, 'metal|#6a7278', 5).tube([(x * .17, y * .17, .38), (x * .34, y * .34, .02)], .012, MT, 4).ball((x * .34, y * .34, .02), .022, BK, 5, 3)
    p.cyl((0, 0, .64), .05, .08, 'metal|#4a5058', 8).box((0, -.02, .8), (.17, .26, .15), 'enamel|#5a7060', (.9, .95)).box((0, -.16, .8), (.12, .05, .1), 'speaker!|#c0c0b8').cyl((.05, -.05, .87), .03, .06, 'metal|#c8a048', 7)
    for x in (-.04, .04): p.tube([(x, .1, .81), (x, .36, .81)], .016, 'metal|#50565c', 7); p.tube([(x, .33, .81), (x, .38, .81)], .024, BK, 7)
    p.ball((0, .115, .87), .022, 'white|#ff5038*', 6, 4).box((.105, 0, .8), (.04, .12, .1), RU)
    # tinplate goose with a key in its back
    p = P('p_goose', .3); T = 'enamel|#e8e4d8'; p.loft([(0, 0, .06, .05, .08), (0, .0, .11, .1, .16), (0, 0, .18, .105, .17), (0, -.02, .24, .06, .1), (0, -.03, .26, .02, .03)], T, 9).tube([(0, .12, .19), (0, .17, .27), (0, .16, .36), (0, .18, .41)], [.05, .032, .028, .036], T, 7).ball((0, .19, .42), .046, T, 7, 5)
    p.loft([(0, .225, .41, .024, .012), (0, .275, .405, .018, .006)], 'enamel|#d88030', 5); p.at(0, .225, .412, rx=-90); p.loft([(0, 0, 0, .025, .012), (0, 0, .065, .016, .006)], 'enamel|#d88030', 6); p.M.pop(); p.cyl((0, .15, .315), .042, .02, 'enamel|#a83a38', 8)
    for s in (-1, 1): p.ball((.036 * s, .205, .435), .01, BK, 5, 3); p.loft([(.1 * s, -.02, .13, .012, .09), (.115 * s, -.03, .18, .012, .1), (.1 * s, -.06, .22, .01, .06)], 'enamel|#7a9aa8', 6).box((.045 * s, .03, .015), (.06, .11, .02), 'enamel|#d88030').cyl((.045 * s, .0, .02), .01, .06, 'enamel|#d88030', 4)
    p.cyl((0, -.05, .25), .01, .07, 'metal|#c8a048', 5); [p.box((.03 * s, -.05, .34), (.045, .012, .05), 'metal|#c8a048', (.7, 1)) for s in (-1, 1)]
