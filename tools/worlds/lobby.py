"""The lobby: island of blocks, Tesla towers, DNA tower, stage, avenue, labs, shop and boards.
Measures come from src/server/Build (Island, TeslaTower, Hub, Lab, LabCrown, Reactor, ShopHouse,
SellStand, Board, NewsScreen). White things are painted by the game: lobby_top and lobby_rock get the
colour of the block they replace. Lights in the colour of a lab stay as the server builds them."""
import math
from kit import MODELS, Model, polar, mix
from ground import Slab, circle, spot, DEEP

NIGHT, STEEL, HULL, PALE = "35407c", "5c6cb4", "4a5698", "c4d0f4"
DARK, GOLD, COPPER = "2a3064", "f2b93e", "e0813c"
CYAN, VIOLET, BLUE, LIME, ORANGE = "46dcff*", "a060ff*", "3c78ff*", "aaff46*", "ff8c28*"

# ---------------------------------------------------------------- blocks of the island, 8 studs a cell
CELL = 8


def top(name, seed, w, l):
    """Turf, snow or slate: y = 0 is the surface, 2 thick, with fringes over the edge."""
    m = Model("lobby_top" + name, seed, ground=False, jitter=.09, reach=5)
    r, x = m.rng, -w * CELL / 2
    while x < w * CELL / 2 - 1:
        wide = r.uniform(5.5, 9.5)
        if w * CELL / 2 - x - wide < 4:
            wide = w * CELL / 2 - x
        m.box((wide + .05, 2, l * CELL), (x + wide / 2, -1 - r.uniform(0, .1), 0), "ffffff", bev=.42, edges=False, tone=r.uniform(.9, 1.04))
        x += wide
    hx, hz = w * CELL / 2, l * CELL / 2
    for side, long, far in ((0, hx, hz), (1, hz, hx), (2, hx, hz), (3, hz, hx)):
        n = max(2, round(long * 2 / 4.2))
        for i in range(n):
            a = -long + (i + .5 + r.uniform(-.2, .2)) * long * 2 / n
            px, pz = a, -far
            for _ in range(side):
                px, pz = -pz, px
            deep = r.uniform(1.4, 3.1)
            ox, oz = ((0, -1), (1, 0), (0, 1), (-1, 0))[side]
            m.spike((px + ox * .05, -.5, pz + oz * .05), (px + ox * .18, -1.2 - deep, pz + oz * .18), 2.5 if side % 2 == 0 else .5, .5 if side % 2 == 0 else 2.5,
                    "ffffff", belly=.2, tone=r.uniform(.78, .95))


def rock(name, seed, w, l, high):
    """Blocks of stone; y = 0 is the top."""
    m = Model("lobby_rock" + name, seed, ground=False, jitter=.13, reach=6)
    r = m.rng
    y, hz = 0, l * CELL / 2
    rows = 1 if l <= 2 else 2
    while y < high - .1:
        h = high if high < 6 else r.choice((.42, .58)) * high if y == 0 else high - y
        for row in range(rows):
            deep = l * CELL / rows
            x = -w * CELL / 2
            while x < w * CELL / 2 - .1:
                wide = r.uniform(6, 12)
                if w * CELL / 2 - x - wide < 4.5:
                    wide = w * CELL / 2 - x
                out = r.uniform(-.1, .7)
                m.box((wide + .1, h + .05, deep + out), (x + wide / 2, -y - h / 2, -hz + deep * (row + .5)), "ffffff", bev=.55, edges=False, wild=.006)
                x += wide
        y += h


TOPS = ((1, 1), (1, 1), (1, 1), (2, 1), (2, 1), (3, 1), (2, 2))
for i, (w, l) in enumerate(TOPS):
    same = TOPS[:i].count((w, l))
    top("%dx%d_%d" % (w, l, same + 1), 300 + i, w, l)
for i, (w, l) in enumerate(((1, 1), (2, 1), (4, 1), (2, 2), (4, 2), (4, 4))):
    rock("%dx%d_low" % (w, l), 330 + i, w, l, 4)
    rock("%dx%d_high" % (w, l), 350 + i, w, l, 12)

# ---------------------------------------------------------------- nature
for i, (leaf, light) in enumerate((("28c88c", "6cf0b0"), ("ea55b6", "ff9cdc"), ("38b4ea", "8ce4ff"))):
    m = Model("lobby_tree%d" % (i + 1), 20 + i)
    m.chain("7a4c86", [(0, 0, 0, 1.5), (.2, 2.2, .1, 1.1), (0, 4.2, 0, .9)], "8f5c9a", edges=False)
    for a in (20, 140, 260):
        m.spike((0, .5, 0), polar(a, 1.7, 0), .8, color="6a4076", belly=.15)
    for y, wide, c in ((4.2, 5.6, leaf), (6, 4.3, mix(leaf, light, .4)), (7.6, 2.7, light)):
        m.box((wide, 1.7, wide), (0, y, 0), c, (0, 14 * y, 0), bev=.5, top=.72)
        for a in range(4):
            m.spike(polar(a * 90 + 14 * y, wide * .44, y - .5), polar(a * 90 + 14 * y, wide * .62, y - 1.7), 1.5, .6, color=c, belly=.2)
    m.crystal((0, 8.2, 0), (0, 9.8, 0), .7, light + "*", sides=5)
for i, (c, pale) in enumerate((("3cc8ff", "b8f0ff"), ("9650ff", "d8b8ff"))):
    m = Model("lobby_crystal%d" % (i + 1), 30 + i)
    for k, (a, far, tall, wide) in enumerate(((0, 0, 12, 3), (40, 1.7, 7.5, 2.1), (160, 1.9, 6, 1.9), (280, 1.6, 8.5, 2), (220, 3, 4, 1.4), (100, 3, 3.4, 1.3))):
        x, _, z = polar(a, far)
        m.crystal((x * .5, -.5, z * .5), (x * 2.2, tall, z * 2.2), wide, c + "*" if k % 2 == 0 else pale, sides=6)
    for a in range(0, 360, 60):
        m.rock((2.3, 1.3, 1.9), polar(a, 2.6), "5a4a9c", (0, a, 0), edges=False)
for i, c in enumerate(("3ec47c", "34a08c")):           # size 1, scaled; broken off the island
    m = Model("lobby_chunk%d" % (i + 1), 34 + i, ground=False)
    m.box((10, 1.6, 8.5), (0, 3.8, 0), c, bev=.4, edges=False)
    for a in range(0, 360, 36):
        x, _, z = polar(a, 1)
        m.spike((x * 4.7, 3.6, z * 4), (x * 4.9, 1.3 + a % 3 * .4, z * 4.2), 1.7, .6, color=mix(c, "1c5060", .2), belly=.2)
    for x, y, z, sx, sy, sz in ((-2.2, 1, .3, 5, 4, 7.6), (2.4, 1.2, -.2, 4.8, 3.6, 7.8), (-.9, -2.6, 0, 4.5, 4, 5.6), (1.7, -2.2, .4, 3, 3.3, 4.6)):
        m.box((sx, sy, sz), (x, y, z), m.rng.choice(("6a58b4", "5b4aa2", "7a66c4")), wild=.03, edges=False, bev=.5)
    m.spike((0, -4, 0), (.3, -9.5, 0), 3.4, color="4c3e90", belly=.1, sides=5)
    m.crystal((1.8, -3, 1), (2.6, -7, 1.5), 1, CYAN if i else VIOLET, sides=5)
m = Model("lobby_tuft", 40)
for k in range(7):
    m.spike(polar(k * 51, .25), polar(k * 51 + 20, 1.1, 1.3 + k % 3 * .5), .5, .18, color=("46d68c", "2fb87a", "7cf0aa")[k % 3], belly=.3)
for i, c in enumerate(("ff6ccc", "ffd24a")):
    m = Model("lobby_flower%d" % (i + 1), 41 + i)
    for a, far, tall in ((0, .2, 2.1), (130, .8, 1.5), (250, .8, 1.2)):
        x, _, z = polar(a, far)
        m.beam((x * .3, 0, z * .3), (x, tall, z), .16, color="2f9c6a", edges=False)
        for k in range(4):
            px, _, pz = polar(k * 90 + a, .66)
            m.spike((x, tall, z), (x + px, tall + .25, z + pz), .55, .16, color=c, belly=.6, sides=3)
        m.gem((.34, .3, .34), (x, tall + .12, z), "fff2b0*", sides=4)
m = Model("lobby_shroom", 45)
for a, far, tall, wide in ((0, .3, 2.2, 2.2), (140, 1.3, 1.3, 1.4), (250, 1.1, .9, 1)):
    x, _, z = polar(a, far)
    m.beam((x, 0, z), (x, tall, z), .5, color="d8ccff", end=.7, edges=False)
    m.drum(wide / 2, .7, (x, tall + .2, z), "8a5cf0", sides=8, top=.55)
    m.drum(wide / 2 * .86, .12, (x, tall - .18, z), CYAN, sides=8, bev=0)
m = Model("lobby_pebble", 46)
for a, far, s in ((0, .2, 1.5), (120, 1.3, 1), (230, 1.2, .8)):
    m.rock((s, s * .7, s * .9), polar(a, far), "7468c0", (0, a, 0), edges=False, wild=.08)

# ---------------------------------------------------------------- Tesla towers: radius 10, 60 high
R, H = 10, 60


def foot(m, round_):
    for y, k, c in ((0, 1, STEEL), (3, .76, NIGHT)):
        if round_:
            m.drum(R * k, 2.6, (0, y + 1.3, 0), c, sides=12, bev=.5)
        else:
            m.box((R * 1.8 * k, 2.6, R * 1.8 * k), (0, y + 1.3, 0), c, bev=.6)
    if round_:
        m.drum(R * .84, .7, (0, 2.8, 0), m.glow, sides=12, bev=0)
    else:
        m.box((R * 1.56, .7, R * 1.56), (0, 2.8, 0), m.glow, bev=0, edges=False)
    for a in range(45, 405, 90):
        x, y, z = polar(a, R * (1.02 if round_ else 1.2))
        m.rock((2.4, 4, 2.4), (x * .92, 0, z * .92), GOLD, (0, -a, 0), top=.6, wild=0, edges=False)


def tesla(i, glow, round_=True):
    m = Model("lobby_tesla%d" % i, 50 + i)
    m.glow = glow
    foot(m, round_)
    return m


m = tesla(1, "5ad2ff*")                                  # coil with a fat ring
m.drum(3, 48, (0, 29, 0), STEEL, sides=8, bev=0)
for i in range(8):
    y = 8.5 + i * 4.9
    if i % 4 == 3:
        m.drum(4.1, 2, (0, y, 0), m.glow, sides=10, bev=0)
    else:
        m.drum(4.8, 3, (0, y, 0), COPPER if i % 2 else "f09a50", sides=10, bev=.8)
m.ring(9, 4.6, 4, (0, 55, 0), PALE, sides=12, color2=STEEL, bev=.9)
m.ring(11.4, .5, .9, (0, 55, 0), m.glow, sides=12, bev=0)
m.drum(7, 1.6, (0, 55, 0), NIGHT, sides=10)

m = tesla(2, "ff5ac8*", False)                           # horns
m.box((7, 24, 7), (0, 17, 0), NIGHT, top=.8, bev=.8)
for y in (10, 15, 20, 25):
    m.box((7.3 - y * .05, .9, 7.3 - y * .05), (0, y, 0), m.glow, bev=0, edges=False)
m.box((16, 4.6, 9.6), (0, 28, 0), STEEL, bev=1)
for s in (-1, 1):
    pts = [(.55, 0, 5), (1.05, .14, 4.6), (1.3, .36, 4), (1.25, .6, 3.3), (.98, .84, 2.6), (.6, 1.06, 1)]
    m.chain(PALE, [(s * x * R, 28 + y * 32, 0, t) for x, y, t in pts], GOLD, edges=False)
    m.spike((s * 7, 60, 0), (s * 4.6, 65, 0), 1.8, color=m.glow)
m.box((2.4, 30, 2.4), (0, 44, 0), STEEL, edges=False)

m = tesla(3, "5affbe*")                                  # plates
m.drum(3, 54, (0, 31, 0), STEEL, sides=8, bev=0)
for i in range(7):
    y, wide = 10 + i * 7.1, 10.5 - i * 1.03
    m.drum(wide, 2.6, (0, y, 0), PALE if i % 2 else STEEL, sides=12, bev=.7)
    m.drum(wide * .84, 1.1, (0, y + 1.7, 0), m.glow, sides=12, bev=0)

m = tesla(4, "a55fff*", False)                           # crystal in claws
m.crystal((0, 30, 0), (0, 59, 0), 9, "b488ff", sides=6, shoulder=.25, foot=1)
m.crystal((0, 30.2, 0), (0, 5, 0), 9, "9a68f4", sides=6, shoulder=.3, foot=1)
m.drum(4.8, 1.4, (0, 30, 0), m.glow, sides=6, bev=0)
for a in (20, 140, 260):
    x, _, z = polar(a, 5)
    m.crystal((x * .8, 6, z * .8), (x * 1.5, 24 + a * .03, z * 1.5), 2.6, m.glow, sides=5)
for a in range(45, 405, 90):
    p = lambda far, y: polar(a, far, y)
    m.chain(STEEL, [(*p(8, 3), 2.6), (*p(10.8, 16), 2.3), (*p(9.5, 25), 2), (*p(5.6, 33), .5)], GOLD, edges=False)

m = tesla(5, "4682ff*")                                  # cage
for a in (0, 120, 240):
    m.beam(polar(a, 6.2, 4), polar(a, 2.2, 50), 2.6, color=STEEL, end=.8)
for i in range(4):
    m.drum(5.6 - i * .9, 1.1, (0, 13 + i * 9, 0), m.glow if i % 2 else GOLD, sides=8, bev=0 if i % 2 else .3)
m.drum(5.2, 3, (0, 49.5, 0), NIGHT, sides=10)
for i in range(4):
    a = i * 90 + 45
    m.chain(PALE, [(*polar(a, 4, 50), 1.3), (*polar(a, 9.4, 55), 1.3), (*polar(a, 10.6, 60), 1.3), (*polar(a, 8.2, 66.5), 1.3), (*polar(a, 1.5, 70.5), .9)], edges=False)
m.ring(10.6, 1.2, 1.4, (0, 60, 0), GOLD, sides=12)
m.gem((3.4, 2, 3.4), (0, 70.6, 0), m.glow, sides=6)

m = tesla(6, "ffaa3c*", False)                           # portal
for s in (-1, 1):
    m.beam((s * 6.4, 4, 0), (s * 3.8, 36, 0), 3.2, color=STEEL, end=.85)
for y in (10, 17, 24, 31):
    m.box((11.5 - y * .07, 1.9, 5), (0, y, 0), COPPER, bev=.4, edges=False)
with m.push((0, 45.5, 0), (90, 0, 0)):
    m.ring(11.5, 3.4, 3.6, (0, 0, 0), GOLD, sides=14, color2="ffd574", bev=.7)
    m.ring(9.2, 1, 1.4, (0, 0, 0), m.glow, sides=14, bev=0)
for a in (0, 90):
    m.box((1.7, 17, 1.7), (0, 45.5, 0), m.glow, (0, 0, a), edges=False, bev=.1)
m.gem((4.4, 4.4, 3.4), (0, 45.5, 0), "fff0c0", sides=8)

m = tesla(7, "be78ff*")                                  # trident
m.drum(4.2, 20, (0, 14, 0), STEEL, sides=10, bev=0)
for y in (10, 15, 20):
    m.drum(5.6, 2.2, (0, y, 0), COPPER, sides=10, bev=.6)
m.drum(9.5, 2.8, (0, 24, 0), NIGHT, sides=12, bev=.8)
m.drum(8, 1, (0, 25.9, 0), m.glow, sides=12, bev=0)
for a in (0, 120, 240):
    p = lambda far, y: polar(a, far, y)
    m.chain(PALE, [(*p(7.5, 24), 3.4), (*p(11, 36), 3), (*p(11, 46), 2.5), (*p(6, 64), 1.6)], GOLD, edges=False)
    m.spike(p(6.2, 63), p(5.2, 69), 2.2, color=m.glow)
m.crystal((0, 26, 0), (0, 58, 0), 2.6, m.glow, sides=6, foot=1)

# ---------------------------------------------------------------- DNA tower, y = 0 is the plaza
m = Model("lobby_tower", 70, jitter=.05)


def tier(r, low, high, n, colors, light, paving):
    """Round step with armour around it and paving on top."""
    m.drum(r - .9, high - low - .3, (0, (high + low - .3) / 2, 0), DARK, sides=24, bev=0)
    for i in range(n):
        a = i * 360 / n
        m.box((2 * r * math.tan(math.pi / n) * 1.0, high - low - 1.1, 1.8), polar(a, r - .9, low + (high - low - 1.1) / 2), colors[i % len(colors)], (0, -a, 0), bev=0, edges=False)
        m.box((2 * r * math.tan(math.pi / n) * 1.01, .75, paving), polar(a, r - paving / 2 + .15, high - .36), PALE if i % 4 == 0 else STEEL, (0, -a, 0), bev=.2, edges=False)
    m.drum(r - .25, .5, (0, high - 1, 0), light, sides=n, bev=0)


tier(46, 0, 5, 20, (HULL, NIGHT, HULL), BLUE, 7.2)
tier(38, 5, 10, 16, (STEEL, HULL, "6a5cc4"), CYAN, 8.3)
tier(30, 10, 12.6, 14, (NIGHT, HULL), VIOLET, 6.3)
tier(24, 12.6, 15.4, 12, (STEEL, "6a5cc4"), CYAN, 6.3)
m.drum(18, 5, (0, 17.6, 0), NIGHT, sides=12, bev=1.2)
m.drum(17.2, .7, (0, 19, 0), BLUE, sides=12, bev=0)
m.drum(13, 1, (0, 20.3, 0), CYAN, sides=16, bev=0)
m = Model("lobby_towertop", 73, jitter=.05, ground=False)
for i in range(6):
    a = i * 60 + 30
    with m.push((0, 0, 0), (0, -a, 0)):
        m.box((4.6, 5, 4.6), (0, 22, -16), GOLD, bev=.7)
        m.box((3.4, 40, 3.4), (0, 43, -16), STEEL, bev=.7, edges=False)
        m.box((.9, 36, .5), (0, 43, -17.8), BLUE, bev=0, edges=False)
        for y in (34, 50):
            m.box((4.2, 2, 4.2), (0, y, -16), NIGHT, bev=.5, edges=False)
        m.box((4.8, 4, 4.8), (0, 62.6, -16), GOLD, bev=.7)
    with m.push((0, 0, 0), (0, -i * 60, 0)):
        m.beam((0, 65.5, -18), (0, 65, -30), 3.2, 2.4, STEEL)
m.drum(20.5, 4.4, (0, 66.2, 0), HULL, sides=18, bev=1.3)
m.drum(20.8, .7, (0, 65, 0), CYAN, sides=18, bev=0)
m.drum(12, 5, (0, 70.6, 0), STEEL, sides=12, top=.75, bev=1)
m.drum(11.2, .7, (0, 71.4, 0), VIOLET, sides=12, bev=0)
m.crystal((0, 72, 0), (0, 86, 0), 5, CYAN, sides=6, shoulder=.5)
for a in range(0, 360, 72):
    m.crystal(polar(a, 4, 72), polar(a, 7.5, 79), 2.4, "a8e8ff", sides=5)
m.ring(30, 4.4, 3, (0, 65, 0), HULL, sides=18, color2=STEEL, bev=.6)
m.ring(30, 1.6, .5, (0, 66.6, 0), LIME, sides=18, bev=0)
m.ring(31, 1.6, .5, (0, 63.4, 0), CYAN, sides=18, bev=0)
m = Model("lobby_towerstairs", 76, jitter=.05)
for i in range(10):                                      # stairs towards the plaza (+z)
    high = 10 - i - .4
    m.box((20, 1.1, 1.9), (0, high - .5, 37 + (i + .5) * 1.7), STEEL if i % 2 else HULL, bev=.16, edges=False)
    m.box((19, .2, .16), (0, high - .2, 37.02 + (i + 1) * 1.7), CYAN, bev=0, edges=False)
for s in (-1, 1):
    m.beam((s * 11, 10.6, 36.5), (s * 11, 1, 54.6), 2, color=NIGHT)
    m.beam((s * 11, 11.7, 36.8), (s * 11, 2.1, 54.9), .5, color=CYAN, edges=False)
    m.box((3.2, 4, 3.2), (s * 11, 2, 54.6), GOLD, bev=.5)
    m.gem((2, 2.2, 2), (s * 11, 5, 54.6), CYAN, sides=6)
m = Model("lobby_halo", 71, ground=False)                # the wide ring above the tower, radius 64
m.ring(64, 3, 2, (0, 0, 0), HULL, sides=24, color2=STEEL, bev=0)
m.ring(64, 1.4, .6, (0, -1.3, 0), VIOLET, sides=24, bev=0)
for a in range(0, 360, 45):
    m.box((4, 3.2, 5), polar(a, 64), GOLD, (0, 90 - a, 0), bev=.6)
    m.crystal(polar(a, 64, -1), polar(a, 64, -6), 2, CYAN, sides=5)

# ---------------------------------------------------------------- stage of the leaderboards, floor at y = 8
m = Model("lobby_stage", 72, jitter=.05)
m.box((58, 7, 24), (0, 3.6, 0), DARK, bev=.1, edges=False)
for k in range(8):
    x = -28 + k * 8
    for s in (-1, 1):
        if s > 0 or abs(x) > 15:
            m.box((7.9, 5.4, 2.6), (x, 2.7, s * 13.6), HULL if k % 2 else NIGHT, bev=.5, edges=False)
            m.gem((1.6, 1.6, .8), (x, 3, s * 15), GOLD, sides=6)
for k in range(4):
    for s in (-1, 1):
        m.box((2.6, 5.4, 7.9), (s * 30.6, 2.7, -11.2 + k * 7.5), HULL if k % 2 else NIGHT, bev=.5, edges=False)
m.box((64, .5, 30), (0, 5.7, 0), VIOLET, bev=0, edges=False)
m.box((60.3, .5, 26.3), (0, 7.2, 0), "ffc83c*", bev=0, edges=False)
for i in range(6):
    for k in range(3):
        m.box((9.9, 1, 8.6), (-25 + i * 10, 7.5, -8.67 + k * 8.67), (STEEL, HULL, "6a5cc4", STEEL)[(i * 2 + k) % 4], bev=.22, edges=False)
for i in range(8):
    high = 8 - i - .4
    m.box((28, 1.1, 1.9), (0, high - .5, -13 - (i + .5) * 1.7), STEEL if i % 2 else HULL, bev=.16, edges=False)
    m.box((27, .2, .16), (0, high - .2, -13.02 - (i + 1) * 1.7), "ffc83c*", bev=0, edges=False)
for s in (-1, 1):
    m.beam((s * 15, 8.6, -12.5), (s * 15, 1, -27.2), 2, color=NIGHT)
    m.beam((s * 15, 9.7, -12.8), (s * 15, 2.1, -27.5), .5, color="ffc83c*", edges=False)
    m.box((3.2, 4, 3.2), (s * 15, 2, -27.2), GOLD, bev=.5)
    m.gem((2, 2.2, 2), (s * 15, 5, -27.2), "ffc83c*", sides=6)

for i, c in enumerate((CYAN, VIOLET)):
    m = Model("lobby_planter%d" % (i + 1), 74 + i)
    for s in (-1, 1):
        m.box((1, 2.2, 11.4), (s * 1.8, 1.1, 0), HULL, bev=.3)
        m.box((4.6, 2.6, 1.2), (0, 1.3, s * 5.3), GOLD, bev=.3)
    m.box((4.9, .35, 11), (0, .7, 0), c, bev=0, edges=False)
    m.box((3, 1.9, 10), (0, 1, 0), "4a3a6a", bev=.1, edges=False)
    for z in (-3, 3):
        for k in range(9):
            w = k * 40 + z * 9
            far, up = (2.9, 2.1) if k % 2 else (1.5, 4)
            x, _, pz = polar(w, far)
            m.spike((x * .1, 2, z + pz * .1), (x, 2 + up, z + pz), 1.5, .4, color=("2fc07c", "6ee89a", "28a884")[k % 3], belly=.45)
        m.gem((1.3, 1.5, 1.3), (0, 4.6, z), c, sides=6)
        m.beam((0, 2, z), (0, 4.4, z), .3, color="2f9c6a", edges=False)

# ---------------------------------------------------------------- avenue: pieces of 26 x 22, top at y = 0
for i in (1, 2):
    s = Slab("lobby_avenue%d" % i, 80 + i, "232a5c", size=22, gap=.3, bevel=.3)
    s.solids = []
    s.flat([(-13.1, -11.1), (13.1, -11.1), (13.1, 11.1), (-13.1, 11.1)], "232a5c", -.1, tone=1)
    flat = lambda p, c: s.stone(p, c)
    for k in range(4):
        z = -11 + k * 5.5
        for side in (-1, 1):
            a, b = sorted((side * 7.2, side * 13))
            s.stone([(a, z), (b, z), (b, z + 5.5), (a, z + 5.5)], (STEEL, HULL)[(k + i) % 2])
    for z in (-5.5, 5.5):                                # eight-cornered plates in the middle, pictures on them
        s.stone([(-7.2, z - 3), (-4.6, z - 5.5), (4.6, z - 5.5), (7.2, z - 3), (7.2, z + 3), (4.6, z + 5.5), (-4.6, z + 5.5), (-7.2, z + 3)], "6a62c8" if (z > 0) == (i == 1) else "5a78d0")
    for x, z in ((-7.2, 0), (7.2, 0), (-7.2, -11), (7.2, -11), (-7.2, 11), (7.2, 11)):
        d = 2.3
        p = [(x - d, z), (x, z - d), (x + d, z), (x, z + d)]
        s.stone([(max(-13, min(13, a)), max(-11, min(11, b))) for a, b in p], GOLD, y=.02)
    if i == 1:                                           # double helix along the way
        for z in (-5.5, 5.5):
            wave = lambda k, t: (math.sin(k / 8 * math.pi * 2) * 2.4 * t, z - 4.4 + k * 1.1)
            for k in (1, 2, 3, 5, 6, 7):
                s.line([wave(k, 1), wave(k, -1)], .3, "dfe8ff", .03)
            s.line([wave(k, 1) for k in range(9)], .62, CYAN, .05)
            s.line([wave(k, -1) for k in range(9)], .62, "ff6cd8*", .05)
    else:                                                # star and ringed planet
        s.flat(circle(3.1, (0, -5.5), 12), GOLD, .03, 1)
        s.flat(circle(2.6, (0, -5.5), 12), "a860ff*", .045, 1)
        s.line([(-4.8, -4.3), (4.8, -6.7)], .7, "ffe08a", .06)
        for k in range(4):
            w = k * 90
            s.flat([spot(w, 4.2, (0, 5.5)), spot(w + 45, 1.2, (0, 5.5)), (0, 5.5), spot(w - 45, 1.2, (0, 5.5))], CYAN if k % 2 else "fff0b0*", .04, 1)
s = Slab("lobby_emblem", 83, "232a5c", size=10, gap=.25, bevel=.3)      # radius 15, top at y = 0.3
s.solids = []
s.flat(circle(15, sides=28), "1f9cc8*", -.12, 1)
s.rings([(11.2, 15, 20, [STEEL, HULL, STEEL, GOLD], 0), (9.6, 10.9, 20, ["2c3674"], 9)])
s.stone(circle(9.4, sides=16), "3a4cae")
pt = lambda k, t: (math.sin(k * .5) * 3.4 * t, -7 + k)
for k in range(1, 14):
    s.line([pt(k, 1), pt(k, -1)], .34, "dfe8ff", .03)
for t, c in ((1, CYAN), (-1, "ff6cd8*")):
    s.line([pt(k, t) for k in range(15)], .8, c, .05)

# ---------------------------------------------------------------- labs
s = Slab("lobby_deck", 90, "2a3264", size=32, gap=.35, bevel=.35)       # 26 x 32 beside the hall
s.solids = []
s.flat([(-13, -16), (13, -16), (13, 16), (-13, 16)], "2a3264", -.09, tone=1)
xs, zs = (-13, -4.3, 4.3, 13), (-16, -8, 0, 8, 16)
for i in range(3):
    for k in range(4):
        x0, x1, z0, z1, c = xs[i], xs[i + 1], zs[k], zs[k + 1], 1.3
        s.stone([(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)], (STEEL, HULL, "6058b8")[(i * 2 + k) % 3])
for x in (-4.3, 4.3):
    for z in (-8, 0, 8):
        s.stone(circle(1.25, (x, z), 4), GOLD, gap=.2, bevel=.2)
s = Slab("lobby_step", 91, "2a3264", size=32, gap=.35, bevel=.35)       # 80 x 9.4 in front of the hall
s.solids = []
s.flat([(-40, -4.7), (40, -4.7), (40, 4.7), (-40, 4.7)], "2a3264", -.09, tone=1)
for k in range(10):
    x0, x1, c = -40 + k * 8, -32 + k * 8, 1.3
    s.stone([(x0 + c, -4.7), (x1 - c, -4.7), (x1, -4.7 + c), (x1, 4.7 - c), (x1 - c, 4.7), (x0 + c, 4.7), (x0, 4.7 - c), (x0, -4.7 + c)], (STEEL, "6058b8")[k % 2])
s = Slab("lobby_labfloor", 92, "2a3264", size=46, gap=.3, bevel=.28)    # 52 x 46.5, free in the middle
s.solids = []
for side in (-1, 1):
    a, b = sorted((side * 2.95, side * 25.5))
    s.flat([(a, -23.25), (b, -23.25), (b, 23.25), (a, 23.25)], "2a3264", -.16, tone=1)
    for i in range(3):
        for k in range(6):
            x0, x1 = 2.95 + i * 7.52, 2.95 + (i + 1) * 7.52
            z0, z1, c = -23.25 + k * 7.75, -23.25 + (k + 1) * 7.75, 1.2
            p = [(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)]
            s.stone([(x * side, z) for x, z in p], ("6a78b8", "5866a8", "7068c0", "5866a8")[(i + k * 3) % 4])

m = Model("lobby_wall", 93, jitter=.05, reach=6)         # 50 long along z, +x is outside, window 3 .. 8.5
for k in range(7):
    z = -25 + (k + .5) * 50 / 7
    step = 50 / 7
    m.box((1.4, 3, step), (0, 1.5, z), HULL, bev=.25, edges=False)
    m.box((1, 8.3, step), (0, 12.85, z), HULL if k % 2 else STEEL, bev=.2, edges=False)
    m.box((.9, 5.4, step - 2.6), (.42, 12.9, z + .45), "6a7ac8" if k % 2 else "6058b8", bev=.28, edges=False)
    m.box((.5, 4, step - 2.4), (-.36, 11.6, z + .45), "7c8ad0", bev=.2, edges=False)
    m.box((.3, 1.1, step - 4), (.92, 13, z + .45), NIGHT, bev=.1, edges=False)
for k in range(8):
    z = min(-25 + k * 50 / 7 + .5, 24.4)
    m.box((1.9, 17, 1.2), (0, 8.5, z), NIGHT, bev=.3, edges=False)
    m.rock((3, 3.4, 2.2), (.5, 0, z), GOLD, top=.62, wild=0, edges=False)
    m.box((2.5, 1.4, 1.9), (.25, 9, z), STEEL, bev=.3, edges=False)

m = Model("lobby_gate", 94, jitter=.05, reach=6, ground=False)          # front wall, the avenue is at -z
for s in (-1, 1):
    m.box((12, 17, 1), (s * 20, 8.5, 0), HULL, bev=.25, edges=False)
    m.box((9, 7.6, .5), (s * 20, 8.5, -.42), "6a7ac8", bev=.3)
    for y in (6.6, 8.5, 10.4):
        m.box((6.4, .7, .3), (s * 20, y, -.7), NIGHT, bev=.12, edges=False)
    m.box((9, 7.6, .5), (s * 20, 8.5, .42), "7c8ad0", bev=.3, edges=False)
    for x in (14.6, 25.6):
        m.rock((2.4, 3.6, 2.2), (s * x, 0, 0), GOLD, top=.7, wild=0)
    m.box((1.6, 17.4, 1.7), (s * 25.6, 8.7, 0), NIGHT, bev=.3)
    m.solid([(s * 8, 17, -.5), (s * 26, 17, -.5), (s * 8, 22, -.5), (s * 8, 17, .5), (s * 26, 17, .5), (s * 8, 22, .5)],
            [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], STEEL)
    m.beam((s * 26, 17.3, 0), (s * 8, 22.3, 0), 1.3, 1.5, NIGHT)
m.box((28, 4.8, 1), (0, 14.6, 0), HULL, bev=.2, edges=False)
m.box((16.4, 5, 1), (0, 19.5, 0), STEEL, bev=.2, edges=False)
m.beam((-8.4, 22.3, 0), (8.4, 22.3, 0), 1.5, 1.3, NIGHT)
for x in (-5.4, 0, 5.4):
    m.gem((2, 2, 1), (x, 20.6, -.6), GOLD, sides=6)

m = Model("lobby_roof", 95, jitter=.05, reach=4, ground=False)          # slope of 19.6 x 24, lies flat
for k in range(4):
    for i in range(3):
        m.box((6.5, .7, 5.95), (-6.53 + i * 6.53, 0, -9 + k * 6), (HULL, STEEL, "6058b8", HULL)[(i + k * 2) % 4], bev=.2, edges=False)
for z in (-12, -4, 4, 12):
    m.box((19.6, .7, 1.1), (0, .35, z * .95), NIGHT, bev=.25, edges=False)

m = Model("lobby_claw", 96, jitter=.05, ground=False)    # from the wall outwards to +x, 16 high (is stretched)
p = lambda q: (7.5 * math.sin(q * math.pi * .8) - 5.4 * q * q, 16 * q, 0)
m.box((3.6, 2.8, 3.6), (0, .2, 0), GOLD, bev=.6)
for i in range(4):
    a, b, wide = p(i / 4), p((i + 1) / 4), 2.7 - i * .45
    m.beam(a, (b[0] * 1.02, b[1] + .2, 0), wide, color=STEEL if i % 2 else NIGHT, end=.84)
    x, y = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    m.spike((x + wide * .2, y, 0), (x + wide * .5 + 1.5, y + 1.6, 0), 1.4, 1.1, color=GOLD if i % 2 else PALE)
m = Model("lobby_wing", 97, jitter=.05, ground=False)    # frame 9 x 10 (is stretched), starts at x = 0
m.box((1.5, 1.3, 10), (.4, 0, 0), NIGHT, bev=.3)
m.box((1.6, 1.1, 10), (8.5, 0, 0), STEEL, bev=.3)
for s in (-1, 1):
    m.box((9, 1, 1), (4.5, 0, s * 4.5), HULL, bev=.25, edges=False)
    m.rock((2, 1.4, 1.6), (8.5, .2, s * 4.4), GOLD, wild=0, edges=False)
m = Model("lobby_crest", 98, jitter=.05, ground=False)   # on the back wall
for i in range(-3, 4):
    h = 15 - abs(i) * 3
    m.box((4.2, 2, 2.4), (i * 7, .6, 0), GOLD, bev=.5, edges=False)
    m.box((3.2, h * .55, 1.7), (i * 7, h * .275, 0), NIGHT, top=.85, bev=.4, edges=False)
    m.box((2.5, h * .5, 1.3), (i * 7, h * .74, 0), STEEL, top=.55, bev=.3, edges=False)
for i in range(-3, 3):
    m.beam((i * 7 + 1.4, 1.2, 0), (i * 7 + 5.6, 1.2, 0), 1.2, color=HULL, edges=False)

# ---------------------------------------------------------------- crate of size 1, shop, stand, boards
m = Model("lobby_crate", 99, jitter=.04)
m.box((.9, .9, .9), (0, .5, 0), HULL, bev=.04, edges=False)
for s in (-1, 1):
    for q in (-1, 1):
        m.box((.2, 1, .2), (s * .42, .5, q * .42), STEEL, bev=.05, edges=False)
    for y in (.1, .9):
        m.box((.7, .18, .16), (0, y, s * .44), GOLD, bev=.04, edges=False)
        m.box((.16, .18, .7), (s * .44, y, 0), GOLD, bev=.04, edges=False)

RUST, AMBER = "c85a2c", "f29a3c"
m = Model("lobby_shop", 100, jitter=.05, reach=8)        # 30 x 16, the counter is at -z
for i in range(5):
    for k in range(2):
        m.box((5.95, .36, 7.9), (-12 + i * 6, .08, -4 + k * 8), (HULL, STEEL)[(i + k) % 2], bev=.12, edges=False)
m.box((30, 14, 1), (0, 7, 7.5), NIGHT, bev=.2, edges=False)
for s in (-1, 1):
    m.box((1, 14, 15), (s * 14.5, 7, 0), NIGHT, bev=.2, edges=False)
    m.box((4, 14, 3), (s * 13.2, 7, -6.6), STEEL, bev=.6)
    m.box((4.9, 2.4, 4), (s * 13.2, 1.2, -6.6), GOLD, bev=.5)
    m.box((4.9, 1.6, 4), (s * 13.2, 13, -6.6), GOLD, bev=.4)
    m.box((.7, 1.7, 15.2), (s * 15.35, 1, 0), RUST, bev=.25, edges=False)
    for z in (-5.9, 5.9):
        m.box((.5, 9.8, 2.9), (s * 15.25, 7.2, z), HULL, bev=.2)
    for q in (-1, 1):                                    # frame of the window
        m.box((1.9, .7, 9.2), (s * 15.9, 7.2 + q * 3.5, 0), AMBER, bev=.2)
        m.box((1.8, 6.6, .6), (s * 15.9, 7.2, q * 4.3), RUST, bev=.16, edges=False)
    m.box((9.4, 1.7, .7), (s * 10.2, 1, 8.35), RUST, bev=.25, edges=False)
    m.box((7.8, 9.4, .5), (s * 10.2, 7.6, 8.25), HULL, bev=.2)
    m.box((1.3, 8.8, 1.4), (s * 5, 5.2, 8.6), GOLD, bev=.3)
m.box((11.4, 1.4, 1.6), (0, 9.9, 8.7), GOLD, bev=.35)
for i in range(4):                                       # roof
    for k in range(2):
        m.box((8.1, 1.1, 8.7), (-12.15 + i * 8.1, 14.62, -4.35 + k * 8.7), (RUST, "e0702e", AMBER)[(i + k) % 3], bev=.35, edges=False)
for i in range(9):
    m.rock((2, 1.5, 1.2), (-16 + i * 4, 14.9, -8.2), GOLD if i % 2 else STEEL, top=.6, wild=0, edges=False)
for side in (-1, 0, 1):                                  # counter
    with m.push((side * 7.6, 0, -4 + abs(side)), (0, side * -28, 0)):
        wide = 6.4 if side else 9.4
        m.box((wide, 2.7, 1.7), (0, 1.4, 0), NIGHT, bev=.25, edges=False)
        m.box((wide + .6, .6, 2.7), (0, 2.75, 0), PALE, bev=.2)
        n = 3 if side else 4
        for i in range(n):
            m.box((wide / n - .4, 1.1, .4), ((i + .5) * wide / n - wide / 2, 1.7, -.85), RUST if i % 2 else AMBER, bev=.14, edges=False)

GREEN = "2fb866"
m = Model("lobby_stand", 101, jitter=.05, reach=6)       # 16 x 10 x 8.4, the counter is at -z
for i in range(4):
    for k in range(2):
        m.box((3.95, .34, 4.95), (-6 + i * 4, .13, -2.5 + k * 5), (GREEN, "49d482")[(i + k) % 2], bev=.1, edges=False)
m.box((16, 8.4, .8), (0, 4.2, 4.6), "2c6a58", bev=.2, edges=False)
for s in (-1, 1):
    m.box((.8, 8.4, 6.8), (s * 7.6, 4.2, 1.6), "2c6a58", bev=.2, edges=False)
    for z in (-.4, 3.4):
        m.box((.5, 5.6, 2.8), (s * 8, 4.4, z), "3f9478", bev=.18, edges=False)
    m.box((1.2, 8.4, 1.2), (s * 7.4, 4.2, -4.3), GREEN, bev=.3)
    m.box((1.9, 1.5, 1.9), (s * 7.4, .75, -4.3), GOLD, bev=.3)
for i in range(4):
    for k in range(2):
        m.box((4.3, 1, 5.5), (-6.42 + i * 4.28, 8.8, -2.75 + k * 5.5), (GREEN, "49d482")[(i + k) % 2], bev=.25, edges=False)
for i in range(5):
    m.rock((1.6, 1.3, 1), (-7.6 + i * 3.8, 9.1, 5), GOLD, top=.55, wild=0, edges=False)
m.box((12.6, 2.5, 1.8), (0, 1.55, -3.6), "2c6a58", bev=.25, edges=False)
m.box((13.5, .55, 2.6), (0, 2.85, -3.6), GOLD, bev=.18)

m = Model("lobby_board", 102, jitter=.05, reach=8)       # around a screen of 34 x 24 from y = 3
m.box((42, .55, 9), (0, .27, 0), STEEL, bev=.2, edges=False)
m.box((38, 2.5, 3.2), (0, 1.6, 0), NIGHT, bev=.4)
m.box((35.6, 25.6, 1.4), (0, 15, .1), NIGHT, bev=.2, edges=False)
for s in (-1, 1):
    m.box((2.6, 27, 3), (s * 18.7, 14.5, 0), STEEL, bev=.6)
    for y in (1.8, 14.5, 27.4):
        m.box((3.5, 3, 3.8 if y > 2 else 4.4), (s * 18.7, y, .35), GOLD, bev=.6)
    m.spike((s * 18.7, 28.6, 0), (s * 20.2, 34, 0), 2.6, color=PALE)
    m.beam((s * 17, 28, .3), (s * 4, 29.3, .3), 1.9, 2.2, HULL)
    for z in (-3.4, 3.4):
        m.rock((1.8, 1.6, 1.6), (s * 20.2, .4, z), GOLD, wild=0, edges=False)
for i in range(5):                                       # its back
    m.box((6.2, 20, .7), (-13 + i * 6.5, 15, 1), HULL if i % 2 else "6058b8", bev=.25, edges=False)
m = Model("lobby_boardbase", 103, jitter=.05)            # 40 x 11 x 8, top at y = 11
for i in range(5):
    for k in range(2):
        m.box((7.95, 5.4, 8), (-16 + i * 8, 2.75 + k * 5.5, 0), (HULL, NIGHT, STEEL)[(i + k) % 3], bev=.45, edges=False)

m = Model("lobby_news", 104, jitter=.05, ground=False, reach=10)        # around a screen of 80 x 45 at z = -1.4
m.box((81, 46, 2.2), (0, 0, .15), NIGHT, bev=.3, edges=False)
for s in (-1, 1):
    for i in range(6):
        m.box((13.2, 3.4, 2.6), (-33.3 + i * 13.33, s * 24.3, .2), HULL if i % 2 else STEEL, bev=.5, edges=False)
    for i in range(4):
        m.box((2.9, 10.9, 2.6), (s * 41.6, -16.6 + i * 11.1, .2), STEEL if i % 2 else HULL, bev=.5, edges=False)
    for q in (-1, 1):
        m.box((6, 6, 4), (s * 41, q * 23.6, .5), GOLD, (0, 0, 45), bev=.9)
for i in range(4):
    for k in range(2):
        m.box((17.2, 17.6, 1.8), (-27 + i * 18, -9.2 + k * 18.4, 2), ("6058b8", HULL, STEEL)[(i + k) % 3], bev=.5, edges=False)

m = Model("lobby_plinth", 105, jitter=.1)                # side of a terrace: 16 wide, 8 high (is stretched), +x is outside
for k in range(4):
    for i in range(2):
        wide = 9.2 if (i + k) % 2 else 6.8
        z = -8 + (wide / 2 if i == 0 else 16 - wide / 2)
        m.box((1, 1.98, wide), (-.38, 1 + k * 2, z), (HULL, "6058b8", NIGHT, STEEL)[(i * 2 + k) % 4], bev=.22, edges=False)

# The game shows dark colours brighter than they are written here.
for m in MODELS:
    if m.name.startswith(("lobby_avenue", "lobby_emblem", "lobby_deck", "lobby_step", "lobby_labfloor")):
        for so in m.solids:
            if not so.color.endswith("*"):
                so.tone *= .7
