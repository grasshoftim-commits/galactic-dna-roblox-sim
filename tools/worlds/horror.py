"""The horror planet: crooked timber, moss and old stone, pumpkins with faces, an old circus."""
from kit import *

WOOD, WOOD_D, WOOD_L, NIGHT = "7a5544", "4e3634", "a67c5a", "2c2533"
ROOF, ROOF_L, ROOF_D = "4c4468", "665a86", "352e4c"
STONE, STONE_D, STONE_L = "84928a", "59675f", "a9b5a4"
MOSS, MOSS_D, MOSS_L = "6c9440", "456030", "94b850"
EARTH, EARTH_D, BARK, BARK_D, BARK_L = "5c5042", "40382f", "6a5148", "463538", "8c6e5c"
BONE, BONE_D = "efe4c2", "c4b48e"
PUMP, PUMP_D, PUMP_L = "f5842c", "cc5c1c", "ffa648"
IRON, IRON_L, CREAM, PLUM, PLUM_D = "464c5c", "6e788a", "f2e2b6", "84488e", "592f68"
GREEN, WARM = "b4f56c*", "ffc060*"
ROCKS = [STONE_D, "4b5a58", STONE, "665a50"]


# ---------------------------------------------------------------- helpers

def slab(m, size, at, color, rot=(0, 0, 0), top=1.0, tone=None):
    """Plain block of 12 triangles, for thin things."""
    x, y, z = size[0] / 2, size[1] / 2, size[2] / 2
    ring = lambda h, k: [(x * k, h, -z * k), (x * k, h, z * k), (-x * k, h, z * k), (-x * k, h, -z * k)]
    with m.push(at, rot):
        m.loft([ring(-y, 1), ring(y, top)], color, tone)


def stick(m, a, b, wide, color, end=1.0, tone=None):
    """Plain beam with three sides."""
    a, b = V(a), V(b)
    d = b - a
    ring = lambda y, k: [(math.cos(-i * math.tau / 3) * wide * .6 * k, y, math.sin(-i * math.tau / 3) * wide * .6 * k) for i in range(3)]
    with m.push(a, along(d)):
        m.loft([ring(0, 1), ring(d.length, end)], color, tone)


def brick(m, size, at, color, rot=(0, 0, 0), **more):
    more.setdefault("edges", False)
    m.box(size, at, color, rot, **more)


def hat(m, wide, high, colors, at=(0, 0, 0), rot=(0, 0, 0), n=3, deep=None, bend=(0, 0)):
    """Roof like the hat of a witch: steps that get narrower and a bent tip."""
    deep = deep or wide
    part = high / (n + 1.1)
    m.push(at, rot)
    for i in range(n):
        k, after = (1 - i / (n + .5)) ** 1.15, (1 - (i + 1) / (n + .5)) ** 1.15
        m.push((0, part if i else 0, 0), (bend[0], 0, bend[1]) if i else (0, 0, 0))
        brick(m, (wide * k, part * 1.1, deep * k), (0, part * .53, 0), colors[i % len(colors)], top=after / k * .9, bev=part * .09)
    k *= .5
    x, z = wide * k / 2, deep * k / 2
    with m.push((0, part, 0), (bend[0] * 2, 0, bend[1] * 2)):
        m.loft([[(x, 0, -z), (x, 0, z), (-x, 0, z), (-x, 0, -z)], [(0, part * 1.35, 0)]], colors[n % len(colors)])
    for _ in range(n + 1):
        m.pop()


def gable(m, size, at=(0, 0, 0), rot=(0, 0, 0), colors=(ROOF, ROOF_D, ROOF_L), under=WOOD_D, rows=3, cols=3, ridge=NIGHT):
    """Roof with its ridge along x out of rows of large shingles."""
    x, y, z = size
    slope = math.degrees(math.atan2(y, z / 2))
    long = math.hypot(y, z / 2)
    with m.push(at, rot):
        m.plate([(-z / 2 * .96, 0), (z / 2 * .96, 0), (0, y * .96)], x * .9, (0, 0, 0), under, (0, 90, 0))
        for s in (-1, 1):
            for i in range(rows):
                share = (i + .5) / rows
                for k in range(cols):
                    wide = x / cols
                    slab(m, (wide * .98, long * .055, long / rows * 1.22),
                          ((k - (cols - 1) / 2) * wide, y * share + long * .02, s * z / 2 * (1 - share)),
                          colors[(i * 2 + k + (s > 0)) % len(colors)], (s * slope + m.rng.uniform(-3, 3) - s * 4, m.rng.uniform(-2, 2), 0), .955)
        brick(m, (x * 1.04, long * .09, long * .1), (0, y * 1.0, 0), ridge, (0, 0, 1.5))


def pane(m, at, w, h, glow=WARM, rot=(0, 0, 0), cross=True, arch=False, frame=NIGHT, d=None):
    """Crooked window that shines; at lies in the wall, it looks along -z."""
    d = d or min(w, h) * .13
    a = [(-w * .64, -h * .58), (w * .62, -h * .62), (w * .57, h * .56), (-w * .66, h * .52)]
    b = [(-w * .46, -h * .46), (w * .46, -h * .48), (w * .42, h * .42), (-w * .48, h * .4)]
    if arch:
        a.insert(3, (-w * .03, h * .86))
        b.insert(3, (-w * .03, h * .68))
    with m.push(at, rot):
        m.plate(a, d * 2, (0, 0, 0), frame, bev=d * .6)
        m.plate(b, d, (0, 0, -d * .85), glow)
        if cross:
            slab(m, (w * .1, h * (1.1 if arch else .96), d * .8), (-w * .02, h * .06 * arch, -d * 1.5), frame, (0, 0, 4))
            slab(m, (w, h * .09, d * .7), (0, 0, -d * 1.52), frame, (0, 0, -3))
        slab(m, (w * 1.45, h * .11, d * 2.6), (0, -h * .62, -d * .9), frame, (0, 0, 2))


def hoop(m, outer, inner, low, high, color, at=(0, 0, 0), rot=(0, 0, 0), sides=8, tone=None):
    """Ring out of one piece; it may be thicker outside than inside."""
    def ring(r, y):
        return [(math.cos(-i / sides * math.tau) * r, y, math.sin(-i / sides * math.tau) * r) for i in range(sides)]
    with m.push(at, rot):
        m.loft([ring(inner, (low + high) / 2 - .01), ring(inner, low), ring(outer, low), ring(outer, high), ring(inner, high), ring(inner, (low + high) / 2 + .01)], color, tone)


def tri(m, at, w, h, side, glow, d=.3, rot=(0, 0, 0)):
    """Eye of a pumpkin: flat below, high towards `side`."""
    m.plate([(-side * w / 2, -h / 2), (side * w / 2, -h * .4), (side * w * .38, h / 2)], d, at, glow, rot)


def pumpkin(m, r, h, at=(0, 0, 0), rot=(0, 0, 0), ribs=8, colors=(PUMP, PUMP_D), glow=WARM, face=True, stem=MOSS_D, leaf=True):
    """Carved pumpkin; r is the radius of its flat front rib."""
    with m.push(at, rot):
        half = math.tan(math.pi / ribs)
        for i in range(ribs):
            def ring(y, k):
                q, w = r * k, r * k * half * 1.04
                return [(-w * .62, y, -q), (w * .62, y, -q), (w, y, -q * .9), (0, y, 0), (-w, y, -q * .9)]
            with m.push((0, 0, 0), (0, i * 360 / ribs, 0)):
                m.loft([ring(0, .62), ring(h * .22, .97), ring(h * .66, 1), ring(h * (.97 + i % 2 * .03), .56)], colors[i % len(colors)])
        m.chain(stem, [(0, h * .9, 0, r * .3), (r * .06, h * 1.1, 0, r * .22), (r * .3, h * 1.24, -r * .06, r * .13)], edges=False)
        if leaf:
            m.spike((0, h * .98, 0), (-r * .75, h * 1.02, -r * .35), r * .42, r * .1, MOSS, belly=.4, roll=20)
        if face:
            d = r * .1
            for s in (-1, 1):
                tri(m, (s * r * .25, h * .62, -r), r * .36, h * .24, s, glow, d)
                # corner of the mouth, on the next rib
                with m.push((0, 0, 0), (0, -s * 360 / ribs, 0)):
                    m.plate([(-s * r * .32, h * .25), (s * r * .22, h * .52), (-s * r * .32, h * .42)], d, (0, 0, -r), glow)
            m.plate([(-r * .4, h * .3), (-r * .14, h * .2), (-r * .1, h * .38), (-r * .4, h * .42)], d, (0, 0, -r), glow)
            m.plate([(r * .4, h * .3), (r * .14, h * .2), (r * .1, h * .38), (r * .4, h * .42)], d, (0, 0, -r), glow)
            m.plate([(-r * .09, h * .17), (r * .09, h * .17), (r * .07, h * .3), (-r * .07, h * .3)], d, (0, 0, -r), glow)


def skull(m, at, s, rot=(0, 0, 0), glow=GREEN):
    """About 5 * s wide, looks along -z."""
    with m.push(at, rot, s):
        brick(m, (5, 3.8, 4.8), (0, .9, 0), BONE, bev=1)
        slab(m, (3.3, 2, 3.4), (0, -1.5, -.5), BONE_D, top=1.1)
        for x in (-1, 1):
            m.plate([(-1, -.8), (.8, -.9), (1, .7), (-.7, .9)], .3, (x * 1.2, .7, -2.4), NIGHT, (0, 0, x * 8))
            slab(m, (.8, .8, .3), (x * 1.2, .7, -2.55), glow)
        m.plate([(-.4, 0), (.4, 0), (0, .8)], .3, (0, -.7, -2.4), NIGHT)
        for k in (-1, 0, 1):
            slab(m, (.28, 1, .3), (k * .9, -2, -2.2), NIGHT)


def roots(m, r, count, long, y, color, thick, seed=0):
    for i in range(count):
        a = i * 360 / count + seed
        m.chain(color, [(*polar(a, r * .5, y), thick), (*polar(a + 9, r * 1.1, y * .45), thick * .8), (*polar(a - 6, r * 1.1 + long, -.3), 0)], edges=False)


# ---------------------------------------------------------------- walls and ground

def crypts(m, r):
    """Roots creep over old masonry; something looks out of the holes."""
    n = int(m.name[-1])
    for i in range(2):                              # thick roots from above
        x = (-9, 7)[i] + r.uniform(-2, 2)
        pts, y = [], 29
        for k in range(4):
            pts.append((x, y, -5.6 + k * .2, 2.3 - k * .45))
            x += r.uniform(-4, 4)
            y -= r.uniform(4.5, 7)
        pts.append((x, y, -4.6, 0))
        m.chain(BARK if i else BARK_D, pts, edges=False)
        m.spike((pts[1][0], pts[1][1], -5), (pts[1][0] + 4, pts[1][1] - 5, -6), 1.3, color=BARK_L, sides=3)
    if n == 1:                                      # eyes in a hollow
        m.gem((9, 6.4, 3), (1, 13, -4.6), "1c1a24", sides=7)
        for s in (-1, 1):
            tri(m, (1 + s * 1.9, 13.2, -6.2), 2.6, 1.9, s, WARM, .5)
        for k in range(4):
            m.spike((-2 + k * 2, 10.3, -5.6), (-2 + k * 2, 12, -6.2), 1.2, color=BONE)
    elif n == 2:                                    # a coffin has come out of the wall
        with m.push((1, 15, -4.6), (0, 0, 24)):
            m.plate([(-1.7, -5), (1.7, -5), (2.8, 2.4), (1.5, 5), (-1.5, 5), (-2.8, 2.4)], 3, (0, 0, 0), WOOD, bev=.5)
            slab(m, (.8, 5.6, .4), (0, 0, -1.6), BONE_D)
            slab(m, (2.8, .8, .4), (0, 1.3, -1.62), BONE_D)
        for k in range(3):
            brick(m, (5.5, 1.1, .7), (-7 + k, 6 + k * 1.6, -5), (WOOD, WOOD_L, WOOD_D)[k], (0, 0, 12 - k * 13))
    else:                                           # window of a crypt with bars
        m.plate([(-4, -4.4), (4, -4.6), (4, 2), (0, 6), (-4, 2)], 3, (-1, 13, -4.6), STONE_L, bev=.6)
        m.plate([(-2.6, -3.2), (2.6, -3.2), (2.6, 1.6), (0, 4), (-2.6, 1.6)], .6, (-1, 13, -6.1), GREEN)
        for k in (-1, 0, 1):
            slab(m, (.5, 7, .5), (-1 + k * 1.3, 13, -6.5), NIGHT, (0, 0, k * 5))
    for _ in range(3):                              # plates of moss
        slab(m, (r.uniform(3, 6), .9, 2.4), (r.uniform(-11, 11), r.uniform(4, 24), -4.5), r.choice([MOSS, MOSS_D]), (r.uniform(-8, 8), 0, r.uniform(-8, 8)))


for i in range(3):
    cliff("horror_cliff%d" % (i + 1), 23 + i * 5, ROCKS, MOSS_D, [MOSS_D, MOSS, BARK_D], crypts, chunk=(7, 11), high=(7, 13), wild=.07)
step("horror_step", 4, [MOSS_D, EARTH, MOSS, STONE_D], MOSS, stones=14, wild=.04)
patch("horror_patch1", 15, 9)
patch("horror_patch2", 19, 9, size=(2, 4.9))

m = Model("horror_ledge", 81, ground=False, open_back=True)     # boards on crooked struts
for i in range(5):
    brick(m, (3, .9, 7.4 - i % 2 * 1.5), (-6 + i * 3, -.48, -3.5 + i % 2 * .6), (WOOD, WOOD_L, WOOD_D)[i % 3], (0, (i % 3 - 1) * 4, 0))
for s in (-1, 1):
    m.beam((s * 4.6, -5.6, 0), (s * 5.2, -1, -5.4), 1, color=BARK_D, edges=False)
brick(m, (14, .8, .9), (0, -1.3, -4.9), BARK_D)
m = Model("horror_basket", 83, ground=False)        # somebody has hung up a pumpkin
for k in range(3):
    slab(m, (.28, 1.1, .28), (0, -.5 - k * 1, 0), IRON_L, (0, k * 45, 0))
m.gem((3.1, 2.3, 3.1), (0, -4, 0), PUMP, sides=8)
m.gem((2.7, 2.6, 2.7), (0, -4, 0), PUMP_D, (0, 22.5, 0), sides=8)
slab(m, (.5, .7, .5), (0, -2.6, 0), MOSS_D, (0, 0, 8))
for s in (-1, 1):
    tri(m, (s * .5, -3.6, -1.44), .7, .6, s, WARM, .3)
m.plate([(-.9, -4.1), (.9, -4.1), (.5, -4.7), (-.5, -4.7)], .3, (0, 0, -1.44), WARM)
slab(m, (.3, .3, .2), (.15, -4.2, -1.6), PUMP_D)
m = Model("horror_post", 85)                        # the lantern hangs at (0, 8.1, -2)
m.rock((2.5, 1.2, 2.3), (0, -.1, 0), STONE_D, (0, 20, 0), edges=False)
m.chain(BARK_D, [(0, .6, 0, 1.2), (.5, 4, .5, 1), (-.1, 7.6, .3, .85), (0, 8.9, -1.1, .6), (0, 8.5, -2.7, .5), (0, 7.5, -3.3, 0)], edges=False)
m.spike((0, 7.6, .3), (.8, 10.4, 1), .7, color=BARK)
m.spike((.4, 4.6, .4), (2.3, 6.4, .2), .6, color=BARK)
slab(m, (.12, .5, .12), (0, 8.35, -2), IRON)
m = Model("horror_lantern", 87, ground=False)       # a light of 1 x 1.5 x 1 at y = -1.8 in the middle
slab(m, (.16, .6, .16), (0, -.25, 0), IRON)
hat(m, 2, 1.1, [ROOF, ROOF_D], (0, -1.08, 0), n=1)
slab(m, (1.6, .3, 1.6), (0, -2.75, 0), IRON)
for i in range(4):
    slab(m, (.2, 1.9, .2), polar(i * 90 + 45, .95, -1.8), IRON_L)

m = Model("horror_pine", 9)                         # bent black firs on the rim, 50 high and 30 wide
m.beam((0, -2, 0), (0, 12, 0), 5, color=BARK_D, edges=False)
m.push((0, 8, 0))
for i in range(4):
    if i:
        m.push((0, 9.4, 0), (3, 25, 6))
    w = (30, 23, 16, 10)[i]
    m.drum(w / 2, 11, (0, 5.5, 0), ("2f5450", "3c6a58", "29474a", "356050")[i], sides=6, top=.34, bev=0)
for _ in range(4):
    m.pop()

# ---------------------------------------------------------------- small things

m = Model("horror_shroom", 71)
for x, z, h, w, c in ((0, 0, 2.5, 2.5, PLUM), (1.5, .6, 1.5, 1.6, PUMP_D)):
    slab(m, (w * .3, h, w * .3), (x, h / 2, z), BONE_D, (4, 0, 6))
    m.drum(w / 2, w * .5, (x - .1, h + w * .1, z), c, (4, 20, 6), sides=6, top=.5, bev=0)
    for k in range(2):
        slab(m, (w * .18, .2, w * .18), (x + (-.3 + k * .5) * w * .7, h + w * (.2 - k * .1), z - w * (.18 + k * .1)), CREAM, (-30, 0, 20 - k * 50))
m = Model("horror_tuft", 73)
for i in range(6):
    m.spike((0, -.1, 0), polar(i * 61, .6 + i % 3 * .4, 1.3 + i % 2 * .9), .5, .26, (MOSS, MOSS_D, MOSS_L, PLUM)[i % 4], roll=i * 61, sides=3)
m = Model("horror_gourd", 75)                       # wild pumpkins with their vine
m.gem((2.2, 1.6, 2.2), (-.2, .75, 0), PUMP, sides=7)
stick(m, (-.2, 1.5, 0), (.2, 2.1, 0), .36, MOSS_D, .7)
m.gem((1.2, 1, 1.2), (1.4, .4, -.5), PUMP_L, sides=6)
m.spike((.6, .1, .9), (2.6, .3, 1.5), .9, .15, MOSS, belly=.5)
m.spike((-.6, .1, -.6), (-2.3, .2, -1.2), .8, .15, MOSS_L, belly=.5)
m = Model("horror_pebbles", 77)
for i in range(3):
    m.rock((1.6 - i * .25, 1 + i % 2 * .5, 1.3), polar(i * 125, .9, -.1), (STONE, STONE_D, MOSS_D)[i], (0, i * 40, 0), edges=False)
m = Model("horror_bones", 79)                       # skull and two bones
skull(m, (0, .85, 0), .34, (0, 15, 9))
for s in (-1, 1):
    with m.push((.5, .2, .6), (0, s * 38, 4)):
        slab(m, (2.8, .26, .26), (0, 0, 0), BONE_D)
        for k in (-1, 1):
            slab(m, (.4, .4, .6), (k * 1.4, 0, 0), BONE)
m = Model("horror_candles", 80)
for x, z, h in ((0, 0, 3), (1, -.5, 1.9), (-.8, -.9, 1.3)):
    m.drum(.5, h, (x, h / 2, z), CREAM, sides=6, top=.86, bev=.1)
    m.spike((x, h - .1, z), (x + .1, h + 1, z), .42, color=WARM, sides=4)
m.drum(1.8, .3, (0, .1, -.4), BONE_D, sides=7, top=.8, bev=0)

m = Model("horror_lamp", 90)                        # carved pumpkin, 1.9 wide (it is scaled)
pumpkin(m, .95, 1.5, ribs=7, leaf=False, stem=MOSS_D)
m = Model("horror_crow", 91)                        # feet at the ground, 3.6 high
with m.push((0, 1.6, 0), (20, 0, 0)):
    m.box((1.5, 1.5, 2.8), (0, 0, 0), NIGHT, top=.8, edges=False)
    for s in (-1, 1):
        m.spike((s * .8, .4, -1), (s * .7, -.3, 2.9), .4, 1.5, PLUM_D, belly=.3, roll=90)
    slab(m, (.9, .2, 2), (0, .2, 2), "3c3550")
brick(m, (1.25, 1.2, 1.3), (0, 2.9, -1.3), "3a3146")
m.spike((0, 2.75, -1.8), (0, 2.5, -3.2), .55, color=PUMP_L)
slab(m, (1.34, .3, .3), (0, 3.15, -1.6), WARM)
for s in (-1, 1):
    slab(m, (.16, 1, .16), (s * .35, .5, 0), PUMP_L)
m = Model("horror_bat", 92, ground=False)
m.gem((1.8, 2, 2.4), (0, 0, 0), PLUM_D, sides=6)
for s in (-1, 1):
    m.spike((s * .5, .7, -.4), (s * .8, 1.9, -.5), .6, color=PLUM)
    slab(m, (.4, .4, .2), (s * .4, .2, -1.1), WARM)
    m.plate([(0, -.8), (0, .9), (s * 2.6, 2.1)], .3, (s * .6, 0, 0), PLUM, (60, 0, 0))
    m.plate([(0, -.8), (s * 2.6, 2.1), (s * 2.9, -1)], .28, (s * .6, 0, 0), PLUM_D, (60, 0, 0))
    m.plate([(0, -1), (-s * .3, 2.1), (s * 2.9, .2)], .26, (s * 3.5, 0, 0), PLUM, (60, 0, 0))

m = Model("horror_cage", 93, ground=False)          # lantern on a chain, its hook at y = 0
slab(m, (.3, .8, .3), (0, .1, 0), IRON)
hat(m, 2.9, 1.5, [ROOF, ROOF_D], (0, -.7, 0), n=1, bend=(0, 6))
m.gem((1.5, 2.1, 1.5), (0, -1.6, 0), GREEN, sides=5)
for i in range(4):
    slab(m, (.2, 2.3, .2), polar(i * 90 + 45, 1.25, -1.6), IRON_L)
m.drum(1.3, .5, (0, -2.85, 0), IRON, sides=6, bev=.1)
m.spike((0, -3, 0), (0, -4, 0), .7, color=IRON)

m = Model("horror_lamppost", 94)                    # 20 high, its arm ends at (0, 20.9, -5)
m.rock((3.8, 2, 3.6), (0, -.3, 0), STONE_D, (0, 20, 0), edges=False)
m.chain(BARK_D, [(0, 1, 0, 1.9), (1, 9, .9, 1.6), (-.3, 17.4, .8, 1.3), (-.1, 21, -1.4, 1), (0, 20.9, -5.2, .7), (0, 19.2, -6.6, 0)], BARK, edges=False)
m.spike((-.3, 18, .8), (.9, 22.8, 2.4), 1, color=BARK)
m.spike((.9, 8, .9), (3.8, 11.4, .4), 1, color=BARK)
brick(m, (3.6, 1.5, .3), (.7, 9.4, -.2), WOOD_L, (0, 4, 9))
for k in range(2):
    brick(m, (1.9, .5, 1.9), (.9 - k * .9, 6.6 + k * 9, .85), IRON, (0, 0, 6))

# ---------------------------------------------------------------- dead trees with claws, 60 high

def tree(name, seed, flip):
    m = Model(name, seed, reach=12)
    way = lambda a: V((-math.sin(a), 0, -math.cos(a)))
    trunk = [V((0, -1.8, 0)), V((4.2, 10.2, 1.2)), V((-3.6, 21.6, -1.2)), V((3, 33.6, 1.2))]
    thick = (9.5, 7.6, 6.2, 4.6)
    for i in range(3):
        m.beam(trunk[i], trunk[i + 1] + (trunk[i + 1] - trunk[i]) * .1, thick[i], color=(BARK, BARK_D, BARK)[i], end=thick[i + 1] / thick[i], edges=False, bev=.8)
    for i in range(3):
        w = way(i * 2.1 + .6)
        m.chain(BARK_D, [(*(w * 2 + V((0, 6, 0))), 3.8), (*(w * 7 + V((0, 2.4, 0))), 3), (*(w * 13 + V((0, -1, 0))), 0)], edges=False)
    for i in range(1, 5):
        w = way(i * 1.62)
        start = trunk[3].lerp(trunk[2], i % 3 * .45)
        knee = start + w * (12 + i % 2 * 3.6) + V((0, 1.8 + i % 3 * 3, 0))
        tip = knee + w * 5.4 + V((0, 12 if i % 2 == 0 else 7.8, 0))
        m.beam(start, knee, 3.6, color=BARK if i % 2 else BARK_D, end=.75, edges=False)
        m.beam(knee - (tip - knee) * .1, tip, 2.5, color=BARK_D if i % 2 else BARK, end=.8, edges=False)
        side = w.cross(V((0, 1, 0)))
        for k in (-1, 0, 1):                        # the claw
            bend = tip + w * (2.6 - abs(k) * .8) + side * k * 3.4 + V((0, 3.4, 0))
            stick(m, tip, bend, 1.3, BARK_L, .8)
            m.spike(bend - V((0, .3, 0)), bend + w * 4.4 * (1 if flip else .4) + V((0, -3.4 if flip else 4, 0)) - side * k * .8, 1.3, color=BARK_L, belly=.1, sides=3)
    # the face
    with m.push((.3, 15.9, -3.9), (-10, 0, 9 if flip else -6)):
        m.plate([(-2.4, -3.4), (2.2, -3.6), (2.8, -.8), (-2.8, -.4)], 1, (0, 0, .1), NIGHT)
        for s in (-1, 1):
            tri(m, (s * 1.9, 1.9, 0), 2.9, 2.5, s, GREEN, .9)
            brick(m, (3.6, 1, 1.5), (s * 2, 4, -.3), BARK_L, (0, 0, s * 22))
        for k in range(4):
            m.spike((-1.9 + k * 1.2, -.6, -.5), (-1.9 + k * 1.2, -2.2, -.5), .9, color=BONE_D, sides=3)
        m.spike((0, 1.6, -.2), (0, -.4, -2.4), 1.5, color=BARK_L)
    return m


tree("horror_tree", 35, True)

m = Model("horror_stump", 37)                       # with a glowing crack, 9 high
m.rock((5.4, 7.6, 5), (0, -.3, 0), BARK, (0, 10, 5), top=.7, wild=.05)
for i in range(4):
    m.spike(polar(i * 90 + 20, 1.2, 6.6), polar(i * 90 + 20, 1.9, 9.4 + i % 2 * 2), 1.9, color=BARK_L, sides=3)
    m.spike(polar(i * 90 + 30, 1.5, 1.6), polar(i * 90 + 36, 5, -.2), 2, color=BARK_D, belly=.2)
m.crack([(-.6, .4, -2.7), (.5, 2.4, -2.5), (-.2, 4.4, -2.3), (.6, 6, -2.1)], .9, GREEN, (0, .1, -1), .5)
m.drum(1.3, .5, (2.2, 4.4, -1.2), PUMP_D, sides=6, top=.6, bev=0)

# ---------------------------------------------------------------- graveyard, tombs 10 high

def mound(m):
    brick(m, (5.6, 1.1, 6), (0, .1, -4.6), EARTH, (3, 4, 0), top=.84, wild=.04)


m = Model("horror_tomb1", 41)
brick(m, (6.8, 1.8, 3.4), (0, .2, 0), STONE_D, bev=.3)
m.plate([(-2.7, .6), (2.7, .6), (2.7, 6.4), (1.5, 8.8), (-1.5, 8.8), (-2.7, 6.4)], 1.9, (0, 0, 0), STONE, bev=.4)
skull(m, (0, 6.4, -.6), .36)
for k in range(2):
    slab(m, (3.4 - k, .4, .3), (0, 3.9 - k * 1, -1), STONE_D, (0, 0, 2))
slab(m, (3, .5, 2.2), (-1.4, 8.7, 0), MOSS, (0, 0, 8))
m.spike((-2.6, 8.4, -.9), (-2.8, 5.6, -1.1), 1, .4, MOSS_D, belly=.1)
mound(m)
m = Model("horror_tomb2", 43)
brick(m, (6, 1.7, 3.6), (0, .2, 0), STONE_D, bev=.3)
brick(m, (1.9, 9.6, 1.8), (0, 5, 0), STONE, top=.86)
brick(m, (5.8, 1.8, 1.7), (0, 6.8, -.02), STONE_L)
hoop(m, 2.5, 1.6, -.5, .5, STONE_D, (0, 6.8, 0), (90, 0, 0))
slab(m, (4, .5, 1.9), (.3, 7.8, 0), MOSS, (0, 0, -2))
m.spike((2.4, 7.7, -.8), (2.5, 5.2, -1), 1, .3, MOSS_D, belly=.1)
m.gem((1, 1, .6), (0, 6.8, -1), GREEN, sides=5)
mound(m)
m = Model("horror_tomb3", 45)                       # little house for somebody small
brick(m, (6.2, 1.7, 3.8), (0, .2, 0), STONE_D, bev=.3)
brick(m, (4.7, 6.2, 2.1), (0, 3.6, 0), STONE, top=.94)
for s in (-1, 1):
    brick(m, (3.9, .8, 2.9), (s * 1.5, 7.6, 0), STONE_L, (0, 0, -s * 40))
    brick(m, (.9, 5.4, .9), (s * 2.1, 3.6, -1.2), STONE_L)
m.plate([(-1.2, 1.2), (1.2, 1.2), (1.2, 4.4), (0, 5.6), (-1.2, 4.4)], .5, (0, 0, -1.05), NIGHT)
for s in (-1, 1):
    slab(m, (.44, .5, .3), (s * .45, 3.9, -1.3), WARM)
m.spike((0, 7.9, 0), (0, 10, 0), 1, color=STONE_D)
mound(m)

m = Model("horror_fence", 47)                       # one field, from x = 0 to 9
for i, (x, h, l) in enumerate(((.3, 7.6, 2), (3.2, 6.8, -5), (6.2, 7.2, 4))):
    with m.push((x, 0, 0), (l, 0, l)):
        slab(m, (.6, h, .6), (0, h / 2, 0), IRON)
        m.spike((0, h - .1, 0), (0, h + 1.7, 0), 1.2, .6, IRON_L, belly=.25)
for y, t in ((2, 2), (5.2, -2)):
    slab(m, (9.1, .5, .44), (4.5, y, 0), IRON, (0, 0, t))
for k in range(2):
    m.spike((1.4 + k * 4.5, 0, -.3), (1.8 + k * 4, 3.4 - k, -.5), 1, .3, MOSS_D)

m = Model("horror_gatepost", 49)                    # 7 wide, 30 high
for i in range(3):
    brick(m, (7.2 - i * .25, 9.9, 7.2 - i * .25), (0, 4.4 + i * 9.5, 0), (STONE_D, STONE, STONE_D)[i], (0, (i % 2) * 5 - 2, 0), wild=.015, bev=.5)
brick(m, (8.6, 1.8, 8.6), (0, 30, 0), STONE_L, bev=.4)
skull(m, (0, 21, -3.4), .8)
for s in (-1, 1):
    m.spike((s * 3.9, 29.6, -1.6), (s * 3.3, 20, -3.4), 2.6, .7, MOSS_D, belly=.1)
m.chain(BARK_D, [(-3.8, 0, -3.6, 1.6), (-1, 6, -4, 1.3), (-3.4, 12, -3.9, 1), (-1.6, 18, -3.8, 0)], edges=False)
m = Model("horror_gatewing", 51)                    # from x = 0 to 10, 24 high
for i in range(4):
    h = 15.4 + i * .9
    slab(m, (.8, h, .8), (1.25 + i * 2.5, h / 2 + .6, 0), IRON)
    m.spike((1.25 + i * 2.5, h + .4, 0), (1.25 + i * 2.5, h + 3.4, 0), 1.7, .8, IRON_L, belly=.25)
for y in (3.9, 12.5):
    slab(m, (10, .9, 1), (5, y, 0), IRON)
hoop(m, 2.3, 1.6, -.4, .4, IRON_L, (5, 8.2, 0), (90, 0, 0), sides=6)

m = Model("horror_crypt", 53)                       # 28 high
brick(m, (28, 2, 24), (0, 1, 0), STONE_D, bev=.5)
brick(m, (20.6, 17.6, 16.6), (0, 10.7, 2.1), STONE, bev=.6)
for s in (-1, 1):
    for i in range(3):
        m.drum((2, 1.6, 2)[i], (2.4, 12.8, 2.2)[i], (s * 9.6, (3.1, 10.4, 17.9)[i], -8.6), (STONE_D, STONE_L, STONE_D)[i], (0, 15, s * 2), sides=6, bev=0)
    brick(m, (4.9, 13.4, 1), (s * 4.4, 9, -7.9), IRON, (0, -s * 32, 0))
    slab(m, (.8, 2.4, .7), (s * 2.9, 9, -8.9), IRON_L)
    for k in range(3):
        slab(m, (.7, 2.6, 4), (s * 10.5, 5 + k * 5, 3), STONE_D)
m.plate([(-4.8, 2), (4.8, 2), (4.8, 12), (0, 16.4), (-4.8, 12)], 1, (0, 0, -6.4), GREEN)
for s in (-1, 1):
    brick(m, (1.3, 11.6, 1.6), (s * 5.3, 7.6, -6.6), STONE_L)
    brick(m, (7, 1.5, 1.6), (s * 2.9, 15.2, -6.6), STONE_L, (0, 0, -s * 40))
with m.push((0, 19.4, 0), (0, 0, 2.3)):
    brick(m, (26, 2.4, 23), (0, 0, 0), STONE_D, bev=.5)
    gable(m, (25, 7.8, 22), (0, 1, 0), (0, 90, 0), (STONE, STONE_D, MOSS_D), STONE_L, rows=2, cols=2, ridge=STONE_L)
    skull(m, (0, 4.2, -12), 1)
    for s in (-1, 1):
        m.spike((s * 10, 1, -11), (s * 11.4, 6.6, -11.4), 2.4, color=STONE_L)
for k in range(3):
    m.spike((-10 + k * 9, 18.6, -11.6), (-9.6 + k * 8.6, 13 + k % 2 * 2, -11.2), 2, .6, MOSS, belly=.1)

# ---------------------------------------------------------------- the village

def house(name, seed, side, wood, trimming):
    """45 high; the upper floor leans over the lower one."""
    m = Model(name, seed, reach=12)
    r = m.rng
    for i in range(3):
        brick(m, (22.9 - i * .3, 5.6, 20.6 - i * .2), (0, 2.5 + i * 5.3, 0), (STONE_D, STONE, STONE_D)[i], (0, i % 2 * 2 - 1, 0), bev=.5)
    for k in range(4):
        slab(m, (3.6, 2.1, 1), (side * (9.4 - k % 2 * 1.4), 2 + k * 3.4, -10.3), STONE_L, top=.92)
    # door and low window
    with m.push((-side * 4.5, 6, -10.6), (0, 0, 3)):
        m.plate([(-3.9, -6), (3.9, -6), (3.9, 4.6), (0, 7.4), (-3.9, 4.6)], 1.2, (0, 0, 0), trimming, bev=.3)
        m.plate([(-2.9, -6), (2.9, -6), (2.9, 4), (0, 6), (-2.9, 4)], .8, (0, 0, -.5), WOOD_D)
        for k in (-3, 2):
            slab(m, (5.4, .7, .3), (0, k, -1), IRON)
        brick(m, (.8, .8, .5), (2, -.6, -1.1), GREEN)
    brick(m, (8.6, 1.3, 4), (-side * 4.5, .5, -12), STONE_L)
    pane(m, (side * 5.4, 9, -10.5), 5, 5.4, WARM)
    with m.push((side * .8, 16.2, 0), (1.7, 0, -side * 4)):
        brick(m, (27.6, 1.7, 24), (0, 0, 0), trimming)
        brick(m, (25.6, 15, 22), (0, 7.6, 0), wood, bev=.4)
        for k in range(4):                          # boards, some stand off
            slab(m, (25.4, 1, .6), (0, 2 + k * 3.7, -11.1), (WOOD_L, WOOD_D)[k % 2], (0, 0, r.uniform(-1.5, 1.5)))
        for s in (-1, 1):
            for z in (-10.9, 10.9):
                slab(m, (1.9, 15.6, 1.9), (s * 13.2, 7.6, z * 1.065), trimming)
            pane(m, (s * 6.75, 7.6, -11.5), 5.6, 7, WARM if s == side else GREEN, (0, 0, -s * 5))
            slab(m, (1.1, 9, 2.8), (s * 13, 7.4, 0), WOOD_L, (0, 0, s * 3))
        with m.push((0, 15, 0), (0, 0, side * 6.9)):
            if side > 0:
                gable(m, (30.6, 16.2, 31.5), rows=3, cols=3, under=wood)
            else:                                   # a hat that somebody has pulled over its eyes
                hat(m, 33, 25, [ROOF_D, ROOF, ROOF_L, ROOF], (0, -.4, 0), n=3, deep=32, bend=(0, 7))
                slab(m, (23.6, 1.6, 22.8), (-.2, 7.2, 0), PUMP_D, (0, 0, 0))
            # the third eye
            brick(m, (7.4, 7, 9), (0, 4, -9.9), wood, bev=.3)
            hat(m, 10, 8, [ROOF_L, ROOF], (0, 7.2, -10), n=1, bend=(0, side * 9))
            m.drum(2.5, 1, (0, 4, -14.5), trimming, (90, 0, 0), sides=6, bev=.2)
            m.drum(1.7, .6, (0, 4, -15), WARM, (90, 0, 0), sides=6, bev=0)
            for i in range(2):
                brick(m, (3.7, 7, 3.7), (-side * 9.45 + i * side * .5, 9 + i * 6.6, 5.4), (STONE_D, STONE)[i], (0, 0, i * side * -7))
            brick(m, (4.8, 1.2, 4.8), (-side * 8.1, 19.6, 5.4), STONE_L, (0, 0, -side * 10))
    return m


house("horror_house1", 61, 1, WOOD, NIGHT)
house("horror_house2", 63, -1, "66705a", WOOD_D)

m = Model("horror_church", 65, reach=22)            # 124 high
for s in (-1, 1):                                   # nave
    pane(m, (s * 12.1, 16, 6), 4, 15, GREEN, (0, -s * 90, 0), cross=False, arch=True, d=.8)
    pane(m, (s * 12.1, 16, 17), 4, 15, GREEN, (0, -s * 90, 0), cross=False, arch=True, d=.8)
    for z in (11.5, 21):
        m.rock((3, 20, 3), (s * 13, -.5, z), STONE_D, top=.6, edges=False)
brick(m, (24, 30, 25), (0, 15, 9), STONE, bev=.7)
gable(m, (28, 21, 28), (0, 29.8, 9), (0, 90, 2), rows=3, cols=3, under=STONE_D)
with m.push((0, 0, -8), (1.1, 0, 2.9)):
    for i in range(4):
        brick(m, (17.6 - i * .4, 15, 17.6 - i * .4), (0, 7 + i * 14.2, 0), (STONE_D, STONE, STONE_D, STONE)[i], (0, i % 2 * 3 - 1.5, 0), bev=.7, wild=.01)
    for s in (-1, 1):
        for z in (-8, 8):
            m.rock((4.4, 38, 4.4), (s * 8.4, -.5, z), STONE_L if z < 0 else STONE_D, top=.55, edges=False)
    m.plate([(-5.6, 0), (5.6, 0), (5.6, 13), (0, 20), (-5.6, 13)], 2, (0, 0, -9), STONE_L, bev=.6)
    m.plate([(-4, 0), (4, 0), (4, 12), (0, 17), (-4, 12)], 1, (0, 0, -9.9), WOOD_D)
    slab(m, (1, 15, .6), (0, 7.6, -10.5), GREEN)
    for s in (-1, 1):
        slab(m, (3.2, 1, .5), (s * 2.3, 5, -10.5), IRON)
        slab(m, (3.2, 1, .5), (s * 2.3, 10.5, -10.5), IRON)
    pane(m, (0, 27.4, -8.9), 4.4, 9, GREEN, cross=True, arch=True, d=.8)
    with m.push((0, 42.8, -8.6)):                   # the clock stands still at midnight
        m.drum(6.6, 1.4, (0, 0, 0), NIGHT, (90, 0, 0), sides=8, bev=.3)
        m.drum(5.4, 1, (0, 0, -.6), BONE, (90, 0, 0), sides=8, bev=0)
        for k in range(4):
            a = math.radians(k * 90)
            slab(m, (.8, 1.5, .4), (math.sin(a) * 4, math.cos(a) * 4, -1.2), NIGHT, (0, 0, -k * 90))
        slab(m, (.9, 4.6, .4), (-.3, 1.9, -1.4), NIGHT)
        slab(m, (.9, 3.4, .4), (.5, 1.3, -1.7), NIGHT, (0, 0, -17))
    with m.push((.6, 57, 0), (0, 0, -5.2)):
        brick(m, (21.4, 2.6, 21.4), (0, 0, 0), STONE_L, bev=.6)
        for x in (-1, 1):
            for z in (-1, 1):
                slab(m, (3.5, 18.6, 3.5), (x * 7.4, 9.6, z * 7.4), STONE if x == z else STONE_D)
        m.drum(5, 8, (0, 10, 0), IRON, sides=8, top=.55, bev=.8)      # the bell
        m.drum(5.9, 1.4, (0, 5.6, 0), IRON_L, sides=8, bev=0)
        m.gem((2.6, 3, 2.6), (0, 3.9, 0), WARM, sides=6)
        slab(m, (16, 1.6, 1.6), (0, 15, 0), WOOD_D)
        with m.push((0, 18.8, 0), (0, 0, 6.9)):
            brick(m, (23.4, 2.2, 23.4), (0, 0, 0), NIGHT, bev=.5)
            hat(m, 23, 42.5, [ROOF, ROOF_D, ROOF_L, ROOF], (0, 1, 0), n=3, bend=(1.2, 2.6))
            for x in (-1, 1):
                for z in (-1, 1):
                    m.spike((x * 10, .6, z * 10), (x * 12.4, 7.6, z * 12.4), 2.4, color=STONE_L)
for k in range(3):
    m.spike((-11 + k * 6, 30, -3.6), (-11 + k * 6, 22 + k % 2 * 3, -3.8), 2.4, .7, MOSS_D, belly=.1)

m = Model("horror_well", 67)                        # 26 high, full of green brew
for i in range(8):
    brick(m, (6.6, 6 + i % 3 * .6, 3.1), polar(-i * 45, 7.4, 2.6), (STONE, STONE_D)[i % 2], (4, i * 45, i % 3 * 2 - 2), bev=.5)
    if i % 3 == 1:
        slab(m, (5.2, 1, 3.5), polar(-i * 45, 7.5, 5.9), MOSS_D, (4, i * 45, 0))
m.drum(6.4, 1, (0, 3.7, 0), GREEN, sides=8, bev=0)
for a, k in ((30, 1.6), (160, 2.2), (260, 1.2)):
    slab(m, (k, k, k), polar(a, 3.4, 4.1), MOSS_L, (20, a, 30))
with m.push((0, 19.2, 0), (0, 0, 6.9)):
    gable(m, (19, 7.3, 14.6), rows=2, cols=2)
for s in (-1, 1):
    m.chain(WOOD_D, [(s * 7.6, 0, 0, 2), (s * 8, 10, 0, 1.8), (s * 6.6, 19.2 + s * .8, 0, 1.7)], edges=False)
    m.beam((s * 7.4, 14, 0), (s * 3.4, 19.3 + s * .4, 0), 1, color=WOOD, edges=False)
m.drum(1.1, 15, (0, 15, 0), WOOD, (0, 0, 90), sides=6, bev=.2)
m.drum(1.6, 3, (.2, 15, 0), BONE_D, (0, 0, 90), sides=6, bev=0)
m.chain(IRON_L, [(8.4, 15, 0, .7), (9.4, 13.4, 0, .7), (10.8, 13.3, 0, .7)], edges=False)
stick(m, (0, 15, 0), (0, 10, 0), .5, BONE_D)
m.drum(1.9, 3.1, (0, 9, 0), WOOD_L, (6, 0, 8), sides=7, top=1.25, bev=.3)
m.drum(2.3, .6, (0, 9.6, 0), IRON, (6, 0, 8), sides=7, bev=0)

m = Model("horror_kettle", 69)                      # 9 high, 10 wide
for i in range(3):
    m.beam(polar(i * 60 + 20, 4.8, .6), polar(i * 60 + 200, 4.8, .9), 1.4, color=(WOOD, WOOD_D, BARK_L)[i], edges=False)
for i in range(5):
    m.spike(polar(i * 72, 1.6, .6), polar(i * 72 + 15, 3.6, 3.6 + i % 2), 2, 1.2, WARM, sides=4)
m.loft([[(math.cos(-i / 8 * math.tau) * r, y, math.sin(-i / 8 * math.tau) * r) for i in range(8)] for r, y in ((2, 2), (4.1, 3.6), (4.4, 5.6), (3.6, 7.3))], NIGHT)
hoop(m, 4.8, 3.5, 7.1, 8.1, IRON)
m.drum(3.8, .6, (0, 7.7, 0), GREEN, sides=8, bev=0)
for a, k in ((40, 1.9), (170, 1.3), (280, 1.6)):
    m.gem((k, k, k), polar(a, 1.9, 8.1), GREEN, sides=5)
for i in range(3):
    stick(m, polar(i * 120 + 30, 3.6, 4), polar(i * 120 + 30, 5, -.2), 1.3, IRON_L, .7)
for s in (-1, 1):
    hoop(m, 1.3, .8, -.3, .3, IRON_L, (s * 5, 6, 0), (90, 0, 0), sides=5)
m.beam((.8, 7, .8), (3, 13.6, 2.2), .7, color=WOOD_L, edges=False)
for i, c in enumerate((PLUM, MOSS, PUMP)):          # bottles
    m.drum(.7, 1.5, (-5.4 + i * 1.5, .7, -4 - i % 2), c, sides=6, top=.5, bev=0)
    slab(m, (.4, .7, .4), (-5.4 + i * 1.5, 1.7, -4 - i % 2), CREAM)

m = Model("horror_signpost", 70)                    # 20 high, the boards with letters stand in front of it
m.rock((4, 1.8, 3.6), (0, -.3, 0), STONE_D, (0, 30, 0), edges=False)
with m.push((0, 0, 0), (2.3, 0, -4)):
    brick(m, (1.9, 20, 1.9), (0, 9.6, 0), BARK_D, top=.8)
    for x, y, t in ((0, 17.6, 2.9), (2.4, 13.4, -5.2), (-2.4, 9.2, 6.9)):
        with m.push((x, y, -.9), (0, 0, t)):
            brick(m, (13, 4.3, .6), (0, 0, 0), WOOD_D)
            if x:
                m.plate([(0, -2.8), (0, 2.8), (math.copysign(3.4, x), 0)], .9, (math.copysign(6.5, x), 0, -.1), GREEN if x > 0 else WARM)
            for s in (-1, 1):
                slab(m, (.5, .5, .5), (s * 5.6, 0, -.5), IRON_L)
    m.spike((.6, 15, 0), (4, 20.6, .6), 1, color=BARK)

# ---------------------------------------------------------------- the abandoned circus

m = Model("horror_pumpkin", 101)                    # as large as a house: 20 wide, 18 high
pumpkin(m, 9.4, 15.5, ribs=8)
for s in (-1, 1):
    stick(m, (s * 2, 15, 1), (s * 8.4, 13, 4), 1, MOSS_D)
    m.spike((s * 8.2, 13.2, 4), (s * 12, .3, 4), 1.2, color=MOSS_D, belly=.1, sides=3)
    m.spike((s * 8.6, 11, 4), (s * 13.5, 12, 2), 4, .6, MOSS, belly=.5)
    brick(m, (4.6, 1.2, 1.5), (s * 2.5, 12.2, -9.1), PUMP_L, (0, 0, s * 24))

m = Model("horror_tent", 103, reach=14)             # 60 wide, 62 high, its door is a mouth
def sector(i, points, color, half=22.5, tone=None):
    """Eighth of a round thing, points: (radius, height) from below."""
    ring = lambda r, y: [(0, y, 0), (math.sin(math.radians(half)) * r, y, -math.cos(math.radians(half)) * r), (-math.sin(math.radians(half)) * r, y, -math.cos(math.radians(half)) * r)]
    with m.push((0, 0, 0), (0, i * 45, 0)):
        m.loft([ring(r, y) for r, y in points], color, tone)
for i in range(8):
    sector(i, [(29, -.3), (28, 18.6)], (PUMP_D, CREAM)[i % 2])
with m.push((0, 18.6, 0), (1.1, 0, 2.9)):
    for i in range(8):
        sector(i, [(32, -.6), (31.5, 1.2), (17, 15), (7.6, 29), (1, 41)], (CREAM, PLUM)[i % 2])
        for k in (-.5, .5):
            with m.push((0, 0, 0), (0, i * 45, 0)):
                m.plate([(-6, 0), (6, 0), (2.4, -4.4), (-2.4, -4.4)], .7, (k * 12.2, .2, -30.2), (PUMP, CREAM)[(i + (k > 0)) % 2])
        m.drum(1.1, 2, polar(i * 45 + 22.5, 32.4, .8), WARM if i % 3 else NIGHT, sides=5, bev=0)
    with m.push((0, 39, 0), (0, 0, 9)):
        slab(m, (1, 15, 1), (0, 7, 0), WOOD_D)
        m.plate([(.4, 0), (.4, 6), (11, 2.2)], .5, (0, 8, 0), PUMP)
with m.push((0, 0, -28)):                           # the face
    m.plate([(-8.4, 0), (8.4, 0), (9.4, 12), (5, 16.4), (-5, 16.4), (-9.4, 12)], 1.6, (0, 0, 0), PLUM_D, bev=.5)
    m.plate([(-6.6, 0), (6.6, 0), (7.4, 11.4), (4, 14.6), (-4, 14.6), (-7.4, 11.4)], .8, (0, 0, -.8), "1c1624")
    for k in range(5):
        m.spike((-5.4 + k * 2.7, 14.6 - abs(k - 2) * .8, -1.2), (-5.4 + k * 2.7, 10 - k % 2, -1.3), 2.6, 1, CREAM, belly=.05)
    for s in (-1, 1):
        m.spike((s * 5.4, -.2, -1.1), (s * 4.8, 4.4, -1.1), 2.4, 1, CREAM, belly=.05)
        m.drum(4.6, 2, (s * 6.4, 25.2, 2.2), CREAM, (82, 0, 0), sides=8, bev=.5)
        m.drum(2.6, 1, (s * 5.9, 25, .9), GREEN, (82, 0, 0), sides=6, bev=0)
        slab(m, (1.1, 3.6, .7), (s * 5.7, 25, .3), NIGHT)
        brick(m, (8, 2, 2.4), (s * 6.8, 29.6, 2.4), NIGHT, (0, 0, s * 16))

m = Model("horror_ferris", 105, ground=True, reach=14)          # only the legs, 104 high with the wheel
for z in (-7, 7):
    for x in (-1, 1):
        a, b = V((x * 20, 0, z * 1.5)), V((x * .6, 56.2, z))
        m.beam(a, b, 3.2, color=WOOD_D, edges=False)
        brick(m, (7.4, 3.6, 7.4), (x * 20, 1.2, z * 1.5), STONE_D, (0, x * 8, 0), bev=.6)
        slab(m, (4.4, 1.6, 4.4), a.lerp(b, .36), IRON, (0, 0, x * 19))
    slab(m, (26, 1.9, 1.9), (0, 22.9, z * 1.28), WOOD, (0, 0, z * .7))
    m.beam((-9, 23, z * 1.25), (4, 44, z * 1.08), 1.4, color=WOOD_L, edges=False)
m = Model("horror_wheel", 106, ground=False)        # turns around its hub, the gondolas are extra
with m.push():
    m.drum(2.6, 15.6, (0, 0, .6), IRON, (90, 0, 0), sides=8, bev=0)
    for i in range(12):
        with m.push((0, 0, 0), (0, 0, i * 30)):
            for z in (-3.6, 3.6):
                slab(m, (23.2, 2.3, 1.7), (0, 41.6, z), (PUMP_D, PLUM)[i % 2], (0, 0, 16 if i == 4 and z > 0 else 0))
            stick(m, (0, 3, 0), (0, 41.6, 0), 1.5, IRON_L)
            slab(m, (1.2, 1, 7.4), (11.4, 41.6, 0), WOOD_D)
            m.drum(1.4, 1.6, (11.4, 42.4, -4.6), WARM if i % 5 != 3 else NIGHT, (90, 0, 0), sides=5, bev=0)
    with m.push((0, -7, -9)):                       # a pumpkin is the hub
        pumpkin(m, 7, 12, (0, 1, 7), ribs=8, leaf=False)

m = Model("horror_gondola", 107, ground=False)      # hangs 11 below its pin
hat(m, 11.6, 5, [PLUM, PLUM_D], (0, -2.3, 0), n=1, deep=8.6)
for x in (-1, 1):
    slab(m, (.6, 6, .6), (x * 4.4, -4.6, 0), IRON_L)
m.loft([[(x * w, y, z * d) for x, z in ((1, -.5), (1, .5), (.5, 1), (-.5, 1), (-1, .5), (-1, -.5), (-.5, -1), (.5, -1))] for y, w, d in ((-11.6, 3.4, 2.4), (-10, 5.4, 3.8), (-7.2, 5.2, 3.6))], PUMP)
m.loft([[(x * w, y, z * d) for x, z in ((1, -.5), (1, .5), (.5, 1), (-.5, 1), (-1, .5), (-1, -.5), (-.5, -1), (.5, -1))] for y, w, d in ((-7.3, 5.6, 4), (-6.6, 5.6, 4))], CREAM)
for s in (-1, 1):
    tri(m, (s * 1.3, -8.6, -3.75), 1.6, 1.3, s, GREEN, .5)
m.plate([(-1.9, .5), (1.9, .5), (1, -.5), (-1, -.5)], .5, (0, -10.1, -3.7), GREEN)

m = Model("horror_booth", 109)                      # 20 high
with m.push((0, 0, 0), (0, 0, 3.4)):
    brick(m, (10.4, 8.2, 9.4), (0, 3.9, 0), PLUM_D, bev=.4)
    for k in range(3):
        slab(m, (1.9, 7, .4), (-3.6 + k * 3.6, 3.8, -4.8), CREAM)
    brick(m, (11.4, 1, 10.4), (0, 7.55, 0), WOOD_L)
    brick(m, (10, 7.6, 2), (0, 11.8, 3.5), WOOD_D)
    for s in (-1, 1):
        slab(m, (1, 8, 1), (s * 4.6, 11.8, -4), WOOD)
    for i in range(5):
        c = (PUMP_D, CREAM)[i % 2]
        slab(m, (2.62, .9, 13), ((i - 2) * 2.6, 16.2, -1.4), c, (-14, 0, 0))
        m.plate([(-1.3, 0), (1.3, 0), (0, -2.6)], .6, ((i - 2) * 2.6, 15.1, -7.5), c)
    hat(m, 5, 5, [PLUM, PLUM_D], (0, 16.9, 2), n=1, bend=(0, 12))
    for k in range(4):                              # prizes that nobody has fetched
        m.gem((1.7, 1.9, 1.5), (-3.2 + k * 2.2, 13.2, 2), (GREEN, PUMP, CREAM, PLUM)[k], sides=5)

m = Model("horror_wagon", 111)                      # 15 high, 19 long
with m.push((0, 3.6, 0), (0, 0, 2.9)):
    brick(m, (19.6, 1.8, 10.4), (0, 0, 0), WOOD_D, bev=.4)
    brick(m, (18.4, 7.8, 1), (0, 4.2, 4), NIGHT)
    for s in (-1, 1):
        brick(m, (1.4, 8, 9.6), (s * 9, 4.4, 0), PUMP_D)
        m.spike((s * 9, 11.4, -5.4), (s * 11.6, 14.6, -6), 1.6, color=CREAM)
        tri(m, (s * 1.5 - 2, 5.3, 3.3), 2.2, 1.6, s, GREEN, .5)
    for k in range(4):
        m.spike((-4 + k * 1.3, 3.5, 3.4), (-4 + k * 1.3, 2.3, 3.3), .9, .5, BONE, belly=.1, sides=3)
    for i in range(8):
        slab(m, (.5, 7.8, .5), (-7.4 + i * 2.1, 4.4, -4.2), IRON_L, (0, 0, (0, 3, -3, 14, -9, 0, 3, 0)[i]))
    gable(m, (20.6, 3.9, 13), (0, 7.9, 0), rows=1, cols=4, colors=(PLUM, CREAM), under=PLUM_D)
    slab(m, (20, 1.5, .8), (0, 8, -6), PUMP)
for s in (-1, 1):
    for z in (-5.8, 5.8):
        m.drum(3, 1, (s * 6.4, 2.8, z), WOOD_L, (90, 0, 0), sides=8, bev=0)
        m.plate([(1.9, .4), (.4, 1.9), (-1.9, -.4), (-.4, -1.9)], 1.3, (s * 6.4, 2.8, z), NIGHT)
        slab(m, (1.1, 1.1, 1.7), (s * 6.4, 2.8, z), PUMP)

# ---------------------------------------------------------------- the gate at the rockets

m = Model("horror_archleg", 113)                    # dead trunk, 46 high; the middle of the gate is at x = -46
for i, (a, b, w, e) in enumerate((((0, -1, 0), (3, 23, 0), 9, .8), ((3, 22, 0), (-1, 42.6, 0), 7.4, .86))):
    m.beam(a, b, w, color=(BARK_D, BARK)[i], end=e, edges=False, bev=1)
roots(m, 4.4, 5, 4, 6, BARK_D, 3, 20)
m.chain(BARK, [(1, 24, 0, 3.2), (-8, 33, 0, 2.6), (-17, 43.7, 0, 2), (-21, 42, 0, 0)], edges=False)
m.chain(BARK_D, [(3, 25, 0, 3), (10, 31, 1, 2.4), (13, 39, 2, 1.8), (10.4, 45, 1, 0)], edges=False)
for s in (-1, 1):                                   # a face on both sides
    with m.push((1.6, 12.6, 0), (0, 90 - s * 90, 0)):
        for k in (-1, 1):
            tri(m, (k * 1.9, 2, -4.3), 2.7, 2.4, k, GREEN, .8)
        m.plate([(-2.4, -2.6), (2.2, -2.9), (2.6, -.9), (-2.6, -.6)], .8, (0, 0, -4.3), GREEN)
m.spike((3, 20, -3), (4, 12, -4.4), 3, .8, MOSS_D, belly=.1)

m = Model("horror_archboard", 115, ground=False)    # frame around the boards with letters, 82 wide
with m.push((0, 0, 0), (0, 0, 2.3)):
    brick(m, (84, 3, 3.4), (0, 7.4, 0), BARK_D, bev=.6)
    brick(m, (64, 2.2, 3.4), (0, -7.2, 0), WOOD, bev=.4)
    for s in (-1, 1):
        brick(m, (2.6, 16, 3.6), (s * 32.2, 0, 0), WOOD_D, (0, 0, s * 2), bev=.4)
        m.plate([(0, -7), (0, 6), (s * 13, 13)], .8, (s * 33, 0, .6), PLUM_D)
        m.plate([(0, -7), (s * 13, 13), (s * 9, -5)], .7, (s * 33, 0, .6), PLUM)
    for k in range(3):
        m.spike((-20 + k * 20, 8.6, 0), (-20 + k * 20, 15 - k % 2 * 2, 0), 2.6, color=BARK)

# ---------------------------------------------------------------- the haunted mansion

m = Model("horror_terrace", 121, ao=.5)             # one layer of its hill: radius 124 to the edge, 8.4 high
m.drum(122 / math.cos(math.pi / 8), 8.3, (0, 4.15, 0), MOSS_D, (0, 22.5, 0), sides=8, bev=0)
for i in range(8):
    with m.push((0, 0, 0), (0, i * 45, 0)):
        for k in range(3):
            slab(m, (34.6, 7.6 + k % 2 * .6, 10), ((k - 1) * 34, 3.4, -119.4 - k % 2 * .8), (EARTH, STONE_D, EARTH_D)[(i + k) % 3], (0, 0, 0), .985)
        slab(m, (101, 1.5, 9), (0, 7.68, -120.3), (MOSS, MOSS_D)[i % 2])
        m.spike((-20 + i * 5, 8, -124.6), (-22 + i * 5, 1, -125), 7, 1.4, MOSS, belly=.1)

m = Model("horror_stairs", 123)                     # up to 42 in 14 steps
for i in range(14):
    y = (i + 1) * 3
    slab(m, (26 - i * .5, 6.4 if i else 3.6, 6), (math.sin(i * .9) * 2, y + .25 - (3.2 if i else 1.8), i * 4.6), (STONE, STONE_D)[i % 2], (0, math.sin(i * 1.7) * 3.4, 0), .985)
    if i % 3 == 1:                                  # worn edges, a skull grins at the side
        slab(m, (5, 1, 1), (math.sin(i * .9) * 2 + (i % 2 * 2 - 1) * 9, y - .1, i * 4.6 - 2.9), STONE_L, (0, 0, 4))

m = Model("horror_mansion", 125, reach=26)          # the towers are extra; the door is its mouth
brick(m, (68, 5, 46), (0, 2, 0), STONE_D, bev=1)
brick(m, (61, 34, 39), (0, 21, 0), WOOD, bev=.8)
for k in range(5):
    slab(m, (61.6, 1.2, 1), (0, 8 + k * 6, -19.6), (WOOD_L, WOOD_D)[k % 2], (0, 0, m.rng.uniform(-1, 1)))
for s in (-1, 1):
    slab(m, (4, 34, 4), (s * 31.2, 21, -19.4), NIGHT)
    pane(m, (s * 23, 22, -20.2), 8, 14, WARM, (0, 0, s * 3), arch=True, d=1)
with m.push((1, 38, 0), (0, 0, -2)):
    brick(m, (68, 2.8, 45), (0, 0, 0), NIGHT, bev=.6)
    brick(m, (57, 30, 37), (0, 15, 0), "66705a", bev=.8)
    for k in range(4):
        slab(m, (57.6, 1.2, 1), (0, 4 + k * 7, -18.6), (WOOD_L, WOOD_D)[k % 2], (0, 0, m.rng.uniform(-1, 1)))
    for s in (-1, 1):
        slab(m, (3.4, 30, 3.4), (s * 29.4, 15, -18.6), NIGHT)
        pane(m, (s * 22, 14, -19), 7, 12, GREEN if s < 0 else WARM, (0, 0, -s * 4), d=1)
    with m.push((0, 30, 0), (0, 0, 3.4)):
        gable(m, (70, 34, 53), rows=3, cols=4)
        for s in (-1, 1):
            m.chain(ROOF_L, [(s * 33, 33, 0, 3.4), (s * 40, 39, 0, 2.6), (s * 39, 49, 0, 0)], edges=False)
        for i in range(3):
            brick(m, (7.4, 12, 7.4), (-20 - i * .9, 12 + i * 11, 10), (STONE_D, STONE, STONE_D)[i], (0, 0, i * 6 - 4), bev=.8)
        brick(m, (9.4, 2, 9.4), (-22, 40, 10), STONE_L, (0, 0, 9))
    with m.push((0, 17, -21)):                      # the face
        brick(m, (30, 34, 8), (0, 0, 0), WOOD, bev=.7)
        for s in (-1, 1):
            slab(m, (2.4, 34, 2.4), (s * 15.7, 0, -3.8), NIGHT)
            m.plate([(-6, -6.4), (6, -6.4), (6, 6), (-6, 6)], 1.4, (s * 7, 3, -4.3), NIGHT, (0, 0, s * 9), bev=.4)
            tri(m, (s * 7, 3, -5.3), 10, 10, s, WARM, 1)
            slab(m, (1.6, 4.6, .8), (s * 6.4, 1, -6), NIGHT, (0, 0, s * 8))
            brick(m, (13, 2.6, 3), (s * 7.4, 11, -5), WOOD_D, (0, 0, s * 20))
        m.spike((0, 3, -4), (0, -7, -8.6), 4.4, 4, WOOD_L, belly=.75)
        hat(m, 37, 30, [ROOF_D, ROOF, ROOF_L], (0, 17, 3), n=2, deep=18, bend=(0, 5))
        m.drum(3.4, 1.4, (0, 23, -5.6), NIGHT, (90, 0, 0), sides=6, bev=.3)
        m.drum(2.3, 1, (0, 23, -6.4), WARM, (90, 0, 0), sides=6, bev=0)
# porch: lips, teeth and the green mouth
brick(m, (34, 3.2, 14), (0, 3, -26), STONE, bev=.6)
brick(m, (26, 1.5, 6), (0, 1.2, -35.4), STONE_D, bev=.3)
m.plate([(-8, 4.5), (8, 4.5), (8, 18), (4.4, 23), (-4.4, 23), (-8, 18)], 2, (0, 0, -20.4), NIGHT, bev=.5)
m.plate([(-6, 4.5), (6, 4.5), (6, 17), (3.2, 20.8), (-3.2, 20.8), (-6, 17)], 1, (0, 0, -21.3), GREEN)
slab(m, (1.2, 16, .8), (0, 12.4, -22), NIGHT)
with m.push((0, 24, -26), (-9, 0, 2.9)):
    brick(m, (39, 2.2, 18.6), (0, 0, 0), ROOF, bev=.5)
    brick(m, (40.4, 2.4, 2.4), (0, -.4, -9.4), WOOD_D, bev=.4)
    for k in range(6):
        m.spike((-11.5 + k * 4.6, -1, -9.4), (-11.5 + k * 4.6, -5.6 + abs(k - 2.5) * .6, -9.6), 3.2, 1.6, BONE, belly=.05)
for x in (-15, -7.6, 7.6, 15):
    m.beam((x - .6 * (x > 0) + .3, 4, -31.5), (x, 23.4, -31.5), 2.3, color=NIGHT, edges=False)

m = Model("horror_tower", 127, reach=20)            # 20 wide, 90 high without its hat
brick(m, (20, 30, 20), (0, 14, 0), STONE_D, bev=.8)
brick(m, (19.4, 26, 19.4), (0, 41, 0), WOOD, bev=.6)
for k in range(3):
    slab(m, (20.2, 1.3, 20.2), (0, 31 + k * 8.4, 0), (NIGHT, WOOD_L)[k % 2], (0, 0, k * 2 - 2))
pane(m, (0, 40, -9.9), 6, 11, WARM, (0, 0, -3.4), arch=True, d=1)
pane(m, (-3, 16, -10.2), 4, 8, GREEN, (0, 0, 4), cross=False, arch=True, d=.9)
with m.push((.8, 54, 0), (1.1, 0, 3.4)):
    brick(m, (24.6, 2.6, 24.6), (0, 0, 0), NIGHT, bev=.5)
    brick(m, (21.2, 35, 21.2), (0, 18, 0), "66705a", bev=.6)
    for x in (-1, 1):
        for z in (-1, 1):
            slab(m, (2.6, 35, 2.6), (x * 11.5, 18, z * 11.5), WOOD_D)
        m.beam((x * 9.6, 1, -8), (x * 5, -8, -8), 2, color=NIGHT, edges=False)
        pane(m, (x * 10.9, 18, 0), 6, 14, WARM, (0, -x * 90, 0), cross=False, arch=True, d=1)
    pane(m, (0, 18, -11), 8, 16, WARM, arch=True, d=1.1)
    with m.push((0, 36, 0), (0, 0, -2.9)):
        brick(m, (28, 2.8, 28), (0, 0, 0), NIGHT, bev=.5)
        hat(m, 29, 54, [ROOF, ROOF_D, ROOF_L, ROOF], (0, 1, 0), n=3, bend=(2, 6))

m = Model("horror_moon", 129, ground=False, ao=0)   # 172 high, it smiles
m.drum(86, 6, (0, 0, 3), "ffc468*", (90, 0, 0), sides=12, bev=0)
for x, y, r in ((-52, 36, 13), (46, 46, 10), (62, -6, 12), (-64, -18, 9), (8, 66, 8)):
    m.drum(r, 4, (x, y, 0), "eda04c*", (90, 0, 0), sides=7, bev=0)
for s in (-1, 1):
    m.plate([(-s * 13, -7), (s * 14, -9), (s * 10, 10)], 4, (s * 25, 10, 0), "b4682c", (0, 0, 0))
for k in range(6):
    x = -37 + k * 15
    q = lambda x: -46 + (x / 7) ** 2 * .62
    m.plate([(x, q(x) * .98), (x + 14, q(x + 14) * .98), (x + 14, q(x + 14) + 13 - abs(x + 14) * .2), (x, q(x) + 13 - abs(x) * .2)], 4, (0, 6, 0), "b4682c", tone=1)

m = Model("horror_gargoyle", 131)                   # on a pillar of 14
brick(m, (8.4, 12, 8.4), (0, 5.6, 0), STONE_D, bev=.7)
brick(m, (9.8, 2.4, 9.8), (0, 12.8, 0), STONE, bev=.5)
with m.push((0, 14, 0)):
    brick(m, (5.4, 6.4, 6), (0, 3, 1), STONE, (-24, 0, 0), bev=1, top=.85)
    brick(m, (4.6, 3.8, 4.4), (0, 7.4, -2), STONE_L, bev=.8)
    brick(m, (3.4, 1.6, 2), (0, 6.2, -4.4), STONE)
    for s in (-1, 1):
        tri(m, (s * 1.1, 7.9, -4.2), 1.5, 1, s, WARM, .5)
        m.chain(STONE_D, [(s * 1.5, 9, -1.4, 1.2), (s * 2.6, 10.8, -.8, 1), (s * 2.2, 13, -1.6, 0)], edges=False)
        brick(m, (2, 4.4, 2.2), (s * 2.3, 1.7, -2.8), STONE_D)
        m.spike((s * 1, 5.8, -5.2), (s * 1, 4.4, -5.3), .8, color=BONE, sides=3)
        m.plate([(0, -1), (0, 2), (s * 7, 8.6)], .8, (s * 2, 5, 2.6), STONE_D, (0, -s * 14, 0))
        m.plate([(0, -1), (s * 7, 8.6), (s * 6, -1.4)], .7, (s * 2, 5, 2.6), STONE, (0, -s * 14, 0))

m = Model("horror_fartower", 133)                   # crooked tower on its mountain, 150 high
for i in range(4):
    m.rock((92, 96 + i % 2 * 30, 70), polar(i * 90 + 20, 26, -8), ("2e4a50", "35565a")[i % 2], (0, i * 50, 0), top=.34, edges=False, bev=5)
with m.push((0, 60, -8), (0, 0, 5)):
    brick(m, (18, 70, 18), (0, 34, 0), "2b2c3c", bev=2)
    with m.push((1, 68, 0), (0, 0, -9)):
        brick(m, (24, 26, 24), (0, 12, 0), "353448", bev=2)
        for a in (0, 90, 180, 270):
            x, _, z = polar(a, 12)
            slab(m, (7, 11, 1.6), (x, 12, z), WARM, (0, -a, 3))
        hat(m, 34, 58, [ROOF_D, "3c3656"], (0, 25, 0), n=2, bend=(0, 9))

# ---------------------------------------------------------------- wonders

m = Model("horror_ship", 141, ground=False, reach=20)           # 140 long, looks along -z
def strake(wide, front, back, low, high, color, flare):
    def ring(y, w, f):
        return [(0, y, f), (w * .72, y, f + 17), (w, y, f + 36), (w, y, back - 8), (w * .78, y, back), (-w * .78, y, back), (-w, y, back - 8), (-w, y, f + 36), (-w * .72, y, f + 17)]
    m.loft([ring(low, wide, front), ring(high, wide + flare, front - flare * 1.5)], color)
strake(3, -44, 36, -.5, 5, NIGHT, 3)
strake(7, -50, 38, 4.9, 10, WOOD_D, 2.4)
strake(10, -55, 40, 9.9, 15, WOOD, 1.6)
strake(12.2, -58, 42, 14.9, 19.4, WOOD_D, .8)
strake(13.6, -61, 43, 19.3, 23.6, WOOD_L, .4)
strake(14.6, -63, 43.6, 23.5, 25, NIGHT, 0)
for s in (-1, 1):
    for i in range(4):
        m.plate([(-2, -1.8), (2, -1.8), (2, 1.8), (-2, 1.8)], .8, (s * 13.3, 17.3, -24 + i * 15), WARM, (0, -s * 90, 0))
        slab(m, (1.1, 4, 1.1), (s * 13.9, 26.6, -26 + i * 16), WOOD)
    slab(m, (1.3, 1.1, 74), (s * 13.9, 28.8, 3), WOOD_D)
    m.plate([(-5, -2.4), (3.6, -3), (5, 2), (-2, 3)], 1, (s * 9.4, 9, 12), GREEN, (0, -s * 90, 0))
# castle at the stern
brick(m, (28, 19, 22), (0, 33.5, 34), WOOD_D, bev=.8)
brick(m, (31.4, 2.4, 25.4), (0, 43.8, 34), NIGHT, bev=.5)
for s in (-1, 1):
    pane(m, (s * 8.4, 34, 22.9), 5, 7, WARM, cross=False, d=.8)
    pane(m, (s * 8.4, 34, 45.1), 5, 7, WARM, (0, 180, 0), cross=False, d=.8)
    slab(m, (1.6, 4.6, 24), (s * 14.6, 47, 34), WOOD)
    stick(m, (s * 12, 44, 42), (s * 12, 56.5, 42), 1, IRON_L)
pane(m, (0, 33.4, 22.9), 5, 9, GREEN, cross=False, arch=True, d=.8)
for i, (z, h) in enumerate(((-24, 62), (2, 80), (34, 60))):         # masts with torn sails
    m.beam((0, 22, z), (i - 1, 22 + h, z + 3), 3, color=BARK_D, end=.6, edges=False)
    for k in range(2 if i < 2 else 1):
        w, top, long = (34, 14 + h, 25) if k == 0 else (44, 46 + i * 12, 24)
        with m.push((0, top, z - 1.7), (0, -34.4, 0)):
            stick(m, (-w * .58, 0, 0), (w * .58, 0, 0), 1.7, BARK)
            for j in (-1, 0, 1):
                n = long * (.74 + (i * 3 + j * 5 + k * 2) % 7 * .05)
                u = w / 6 - .3
                m.plate([(-u, 0), (u, 0), (u * 1.05, -n * .8), (u * (.2 * j + .1), -n), (-u * 1.05, -n * .72)], .6, (j * w / 3, 0, -1), ("9cc8b0", "b4dcc2", "84b0a0")[(i + j + k) % 3], (8, 0, 0))
with m.push((0, 99, 13), (0, -90, 0)):              # the flag
    m.plate([(-9, -5.5), (9, -4), (8, 0), (9.6, 5), (-9, 5.5)], .6, (0, 0, .4), PLUM_D)
    skull(m, (0, 0, -.1), 1.1)
m.beam((0, 24, -52), (0, 36, -78), 2.4, color=BARK_D, end=.6, edges=False)
skull(m, (0, 21, -68), 2)
for s in (-1, 1):                                   # the skull spreads wings along the bow
    m.plate([(0, -2), (0, 3), (20, 8)], 1, (s * 4, 20, -67), BONE_D, (0, -s * 66 + (0 if s > 0 else 180), 0))

m = Model("horror_anchor", 143)                     # 12 high, stuck in the ground
brick(m, (9.4, 2, 7.4), (0, .4, 0), EARTH, (3, 23, 0), top=.7, wild=.05)
with m.push((0, 0, 0), (9, 0, 8)):
    brick(m, (2.1, 12, 2.1), (0, 6, 0), IRON)
    brick(m, (8.6, 1.7, 1.7), (0, 10.3, 0), WOOD)
    hoop(m, 1.9, 1.1, -.4, .4, IRON_L, (0, 12.8, 0), (90, 0, 0), sides=6)
    for s in (-1, 1):
        m.beam((0, 1, 0), (s * 5, 4.6, 0), 2.2, color=IRON, edges=False)
        m.plate([(-2, -.6), (2, -.6), (0, 3.2)], 1.5, (s * 5, 4.6, 0), IRON_L, (0, 0, -s * 30))
    m.spike((-.6, 8, -1), (.6, 2.4, -1.4), 1.5, .5, MOSS, belly=.3)

m = Model("horror_hand", 145)                       # of bones, 24 high, with a ring
for i in range(5):
    m.rock((5.4, 2.6, 4), polar(i * 72 + 10, 4.6, -.6), (EARTH, EARTH_D)[i % 2], (16, -i * 72, 0), edges=False)
for x, w, z in ((-1.6, 2.8, 0), (1.9, 2, .4)):
    m.beam((x, -1, z), (x, 7.4, z), w, color=BONE_D, edges=False)
brick(m, (9, 6, 3), (0, 9, 0), BONE, top=1.1, bev=.6)
for i in range(-2, 2):
    long = 6.4 - abs(i + .5) * .8
    a = V((i * 2.5 + 1.2, 11.6, 0))
    b = a + V((i * .7 + .3, long, -1.4))
    c = b + V((i * .2, long * .62, -3.6))
    m.beam(a, b, 1.8, color=BONE, end=.8, edges=False)
    slab(m, (1.9, 1.5, 1.9), b, BONE_D, (20, 0, 0))
    m.spike(b, c + (c - b) * .3, 1.7, color=BONE, belly=.1)
    if i == 0:
        m.drum(1.7, 1.2, a.lerp(b, .5), PUMP_L, (-12, 0, 0), sides=6, bev=0)
        m.gem((1.7, 1.7, 1.4), a.lerp(b, .5) + V((0, 0, -1.7)), GREEN, sides=5)
m.beam((3.6, 8, 0), (8.4, 12.6, -2), 1.9, color=BONE, edges=False)
m.spike((8.2, 12.2, -1.9), (8.7, 18, -4.6), 1.8, color=BONE, belly=.1)

m = Model("horror_web", 147)                        # 26 high, its owner is at home
for s in (-1, 1):
    m.chain(BARK_D, [(s * 10, -1, 0, 3), (s * 10.8, 12, .5, 2.6), (s * 9, 26, 0, 2.2), (s * 15, 31, 1, 0)], edges=False)
    m.spike((s * 9, 25, 0), (s * 5, 32, .6), 1.5, color=BARK)
    m.spike((s * 10, 14, 0), (s * 15, 18, 1), 1.4, color=BARK)
hub = V((0, 13.5, 0))
ends = [hub + V((math.cos(i * math.pi / 4 + .2) * 9.4, math.sin(i * math.pi / 4 + .2) * 11.6, 0)) for i in range(8)]
for i in range(8):
    stick(m, hub, ends[i], .3, "e4ecec")
    for k in (.5, .86):
        stick(m, hub.lerp(ends[i], k), hub.lerp(ends[(i + 1) % 8], k), .26, "e4ecec")
with m.push((1.4, 14.6, -1.6)):
    m.gem((4.6, 5, 3.6), (0, 1.8, 0), PLUM, sides=7)
    m.plate([(-.9, 0), (.9, 0), (0, 1.5)], .4, (0, 2, -1.9), PUMP)
    m.plate([(-.9, 0), (.9, 0), (0, -1.5)], .4, (0, 2, -1.88), PUMP)
    m.gem((3, 2.8, 2.8), (0, -1.9, -.3), PLUM_D, sides=6)
    for s in (-1, 1):
        slab(m, (.8, .9, .4), (s * .7, -2, -1.7), WARM, (0, 0, s * 12))
        m.spike((s * .5, -2.9, -1.4), (s * .3, -4, -1.5), .5, color=BONE, sides=3)
        for i in (-1, 0, 1):
            knee = V((s * 4.4, i * 2.6 + 1, -1.8))
            stick(m, (s * 1, i * .8, 0), knee, .7, PLUM)
            stick(m, knee, (s * 5.8, i * 4 - .8, 1.2), .6, PLUM_D, .4)

m = Model("horror_coffins", 149)                    # three, one is open and shines
SHAPE = [(-1.5, -5.6), (1.5, -5.6), (2.5, 1.8), (1.4, 5.6), (-1.4, 5.6), (-2.5, 1.8)]
for i, (at, rot) in enumerate((((-3, 1.5, 0), 0), ((3.6, 1.5, .6), 14), ((-1.6, 4.7, .2), -29))):
    with m.push(at, (0, rot, 0)):
        m.plate(SHAPE, 2.9, (0, 0, 0), (WOOD, WOOD_D, WOOD_L)[i], (90, 0, 0))
        if i == 1:
            m.plate([(x * .8, y * .86) for x, y in SHAPE], .3, (0, 1.45, 0), GREEN, (90, 0, 0))
            m.plate([(x * 1.08, y * 1.04) for x, y in SHAPE], .8, (4, 1.2, 0), WOOD_L, (90, 0, -58))
            for k in range(3):                      # somebody is waving
                m.spike((-.8 + k * .7, 1.2, -1), (-1 + k * .9, 3.6, -1.4), .6, color=BONE)
        else:
            m.plate([(x * 1.08, y * 1.04) for x, y in SHAPE], .7, (0, 1.7, 0), WOOD_D if i == 0 else WOOD, (90, 0, 0), bev=.2)
            slab(m, (.8, .3, 6.4), (0, 2.15, 0), BONE)
            slab(m, (2.8, .3, .8), (0, 2.17, 1.6), BONE)

m = Model("horror_ghost", 151, ground=False)        # friendly, floats, about 6 high
GHOST_L, GHOST_D = "d8fff0", "a4dcc8"
m.loft([[(x * w, y, z * d + back) for x, z in ((1, -.5), (1, .5), (.5, 1), (-.5, 1), (-1, .5), (-1, -.5), (-.5, -1), (.5, -1))]
        for y, w, d, back in ((3.4, 1.5, 1.2, .5), (6.9, 1.75, 1.45, 0), (8.5, .95, .85, 0))], GHOST_L)
for i in range(5):
    m.spike(polar(i * 72 + 36, 1.05, 4), (polar(i * 72 + 36, 1.3)[0], 1.3 + i % 2 * .8, polar(i * 72 + 36, 1.3)[2] + 1.1), 1.4, color=(GHOST_L, GHOST_D)[i % 2], belly=.1)
for s in (-1, 1):
    m.chain(GHOST_D, [(s * 1.5, 5.8, -.2, .9), (s * 2.7, 6.3, -.7, .8), (s * 3.3, 7.6, -1.1, .7)], edges=False)
    m.plate([(-.3, -.5), (.3, -.5), (.34, .5), (-.34, .5)], .3, (s * .62, 6.9, -1.4), NIGHT)
    slab(m, (.5, .25, .2), (s * 1.05, 6.05, -1.38), "ffb0a0")
m.plate([(-.35, 0), (.35, 0), (.25, -.75), (-.25, -.75)], .3, (0, 6.1, -1.42), NIGHT)

m = Model("horror_scarecrow", 153)                  # its head is a pumpkin and extra, at 10.8
slab(m, (.9, 11, .9), (0, 5.4, 0), WOOD_D, (0, 0, 2))
with m.push((0, 9, 0), (0, 0, 5.7)):
    slab(m, (12.4, .8, .8), (0, 0, 0), WOOD)
    brick(m, (8.6, 2.1, 2.1), (0, 0, 0), PLUM)
    for s in (-1, 1):
        for k in range(3):
            m.spike((s * 4.2, 0, 0), (s * 6.6, -.9 + k * .8, k - 1), .6, color=PUMP_L, sides=3)
brick(m, (4.2, 5.4, 2.5), (0, 7, 0), PLUM_D, top=.8)
slab(m, (1.6, 1.5, .3), (.8, 7.4, -1.35), PUMP_D, (8, 0, 9))
slab(m, (4.4, .6, 2.7), (0, 5.2, 0), BONE_D)
for k in range(5):
    m.spike((-1.8 + k * .9, 4.8, 0), (-2.2 + k * 1.1, 2.6 + k % 2 * .7, -.3), 1.2, color=(PLUM, PUMP_L)[k % 2], belly=.1)
with m.push((0, 14, 0), (6, 0, 6)):
    m.drum(3.5, .6, (0, 0, 0), NIGHT, sides=7, bev=0)
    hat(m, 4, 5, [NIGHT, PLUM_D], (0, .2, 0), n=1, bend=(0, 16))

# ---------------------------------------------------------------- new: what children run to

m = Model("horror_ghosttrain", 161, reach=16)       # a monster has swallowed the rails; one can walk through
GOB, GOB_D, GOB_L = "5f8a4c", "42633c", "8ab460"
for s in (-1, 1):
    for i in range(3):
        brick(m, (8, 15, 9.4), (s * 11.4, 7, -7.6 + i * 9), (GOB, WOOD_D, WOOD)[i], (0, s * 2, 0), bev=.8)
    m.box((7.4, 9, 7), (s * 11.2, 9, -13), GOB_L, (0, s * 12, 0), bev=1.8)      # cheeks
    # eyes, brows, horns, ears
    m.drum(5.4, 3, (s * 7.4, 24.6, -13.6), CREAM, (-90, 0, 0), sides=8, bev=.9)
    m.drum(3.2, 1.2, (s * 6.6, 24, -15.4), WARM, (90, 0, 0), sides=7, bev=0)
    slab(m, (1.5, 4.4, .9), (s * 6.2, 24, -16.2), NIGHT)
    m.box((11.6, 3.4, 5), (s * 7.4, 29.6, -14.4), GOB_D, (0, 0, s * 17), bev=.9)
    m.chain(BONE_D, [(s * 11, 31, -6, 5), (s * 17, 35, -6, 4.2), (s * 19.6, 41, -8, 3), (s * 16.4, 47, -11, 0)], BONE, edges=False)
    m.plate([(0, -4), (0, 4), (s * 11, 7)], 2, (s * 15, 20, -7), GOB, (0, s * 14, 0), bev=0)
    for k in range(3):                              # claws hold the ground
        m.spike((s * (9 + k * 2.8), 2.6, -15), (s * (9 + k * 2.8), -.2, -19.6), 2.8, color=BONE, sides=3)
    slab(m, (.8, .8, 34), (s * 2.6, .7, -4), IRON_L)
brick(m, (31, 14, 10), (0, 21.4, -7.8), GOB, top=.9, bev=1.6)
for i in range(2):
    brick(m, (30.4 - i, 7, 9.4), (0, 17.6, 1.6 + i * 9), (WOOD, WOOD_D)[i], top=.8, bev=.9)
    brick(m, (20 - i, 4.4, 9.2), (0, 22.8, 1.6 + i * 9), (WOOD_D, WOOD)[i], top=.7, bev=.9)
m.box((7, 5.4, 6), (0, 19.4, -14.6), GOB_L, (8, 0, 0), bev=1.6)
for s in (-1, 1):
    slab(m, (1.3, 1.5, .8), (s * 1.6, 18.6, -17.7), NIGHT)
brick(m, (17, 2.4, 4.4), (0, 14.6, -12.6), GOB_D, bev=.6)
for k in range(5):
    m.spike((-6 + k * 3, 14, -13.6), (-6 + k * 3, 9.6 + abs(k - 2) * -.5, -14), 3, 1.8, BONE, belly=.05)
m.loft([[(x, .28, z) for x, z in ((6, -6), (-6, -6), (-5.4, -17), (-2.4, -21), (2.4, -21), (5.4, -17))], [(x * .94, .62, z) for x, z in ((6, -6), (-6, -6), (-5.4, -17), (-2.4, -20.6), (2.4, -20.6), (5.4, -17))]], "c85a78")
for i in range(8):
    slab(m, (7.4, .5, 1.5), (0, .32, -18.4 + i * 4.4), WOOD_D if i % 2 else WOOD, (0, i % 3 * 3 - 3, 0))
for s in (-1, 1):                                   # green light inside
    for i in range(2):
        m.plate([(-1.6, -2), (1.6, -2), (0, 2.6)], .5, (s * 7.1, 8, 1.5 + i * 9), GREEN, (0, s * 90, 0))
for k in range(5):
    m.spike((-8 + k * 4, 27.6, -6), (-9 + k * 4.5, 35 - k % 2 * 2, -4), 3.6, color=PLUM, belly=.15)

m = Model("horror_jackbox", 163, reach=14)          # box of 15 with a jester on a spring, 44 high
brick(m, (15, 13.6, 15), (0, 7.4, 0), PLUM, bev=.6)
for y in (1, 13.8):
    brick(m, (16.2, 2, 16.2), (0, y, 0), PUMP_L, bev=.4)
for a in range(4):
    with m.push((0, 0, 0), (0, a * 90, 0)):
        slab(m, (1.6, 12, 1.6), (7.95, 7.4, -7.95), PUMP_D)
        m.plate([(0, -4.6), (4, 0), (0, 4.6), (-4, 0)], .8, (0, 7.4, -7.94), (CREAM, PUMP)[a % 2])
        if a % 2 == 0:
            for s in (-1, 1):
                tri(m, (s * 1.3, 8, -8.4), 1.8, 1.5, s, NIGHT, .4)
            m.plate([(-1.6, 0), (1.6, 0), (.6, -1.3), (-.6, -1.3)], .4, (0, 6.5, -8.4), NIGHT)
brick(m, (16, 1.6, 15.4), (0, 21.2, 10.4), PLUM_D, (-68, 0, 0), bev=.4)
m.chain(IRON_L, [(-8, 7, 0, 1.3), (-10, 7, 0, 1.3), (-10, 10.6, 0, 1.3), (-12.4, 10.6, 0, 1.6)], edges=False)
m.gem((2.6, 2.6, 2.6), (-12.6, 10.6, 0), PUMP, sides=6)
for i in range(4):                                  # the spring
    m.drum(3.6, .9, (math.sin(i * .8) * 1, 15.9 + i * 2.3, math.cos(i) * .4), (IRON_L, CREAM)[i % 2], (0, 0, 13 * (-1) ** i), sides=7, bev=0)
with m.push((.6, 25, 0), (0, 0, -7)):
    for i in range(6):                              # collar
        m.spike((0, 1, 0), polar(i * 60, 7, -.6), 5, 1, (PUMP, CREAM)[i % 2], belly=.6, roll=-i * 60, sides=3)
    m.box((10.4, 9.6, 9.4), (0, 6, 0), CREAM, bev=2)
    m.gem((2.9, 2.9, 2.6), (0, 5.8, -5.6), PUMP_D, sides=7)
    for s in (-1, 1):
        m.plate([(-1.5, -1.6), (1.5, -1.6), (1.1, 1.8), (-1.1, 1.8)], .6, (s * 2.4, 8, -4.7), NIGHT, (0, 0, -s * 8))
        slab(m, (1.1, 1.3, .5), (s * 2.2, 8, -5.1), GREEN)
        slab(m, (1.6, 1.3, .4), (s * 4, 4.6, -4.7), PUMP)
        m.chain((PLUM, PUMP)[s > 0], [(s * 2.6, 10.4, 0, 6), (s * 7, 14.6, 0, 4.6), (s * 11.4, 13, -.6, 3), (s * 12.6, 9.6, -1, 1.6)], edges=False)
        m.gem((2.5, 2.5, 2.5), (s * 12.7, 8.4, -1), WARM, sides=5)
        stick(m, (s * 4, 0, 0), (s * 9.2, 1.4, -2), 2.3, PLUM)
        stick(m, (s * 9, 1, -1.9), (s * 12, 5, -4), 2.1, PLUM_D)
        for k in range(3):
            m.spike((s * 12, 5, -4), (s * (11 + k * 1.8), 9 - abs(k - 1), -5.4), 1.7, color=CREAM, sides=3)
    m.plate([(-3.4, 3.6), (-1.8, 2), (1.8, 2), (3.4, 3.6)], .7, (0, .2, -4.7), NIGHT)
    for k in range(4):
        m.spike((-2 + k * 1.35, 3.9, -5), (-2 + k * 1.35, 2.7, -5), 1, .5, BONE, belly=.05, sides=3)
    m.chain(PLUM_D, [(0, 11, 1, 6.4), (0, 16, 2.4, 4.6), (0, 20, 6, 2.6), (0, 18.4, 9, 1.6)], edges=False)
    m.gem((2.5, 2.5, 2.5), (0, 17.4, 9.4), WARM, sides=6)

m = Model("horror_witchhut", 165, reach=14)         # hut on the legs of a chicken, 48 high
for s in (-1, 1):
    m.chain(PUMP_D, [(s * 4.6, 18, 0, 4.2), (s * 6, 10.6, 4.4, 2.6), (s * 5.4, 1.4, -.4, 2.2)], edges=False)
    brick(m, (3.4, 3, 3.2), (s * 6, 10.4, 4.2), PUMP, (30, 0, 0))
    for a in (-38, 0, 38, 180):
        x, _, z = polar(a, 5.6 if a != 180 else 3.6)
        m.spike((s * 5.4, 1.4, -.4), (s * 5.4 + x, 0, z - .4), 2.2, 1.8, PUMP, belly=.15, tip=BONE)
with m.push((0, 17, 0), (0, 0, -4)):
    brick(m, (18.6, 2, 16.6), (0, 0, 0), WOOD_D, bev=.4)
    for k in range(4):
        m.spike((-7 + k * 4.6, .6, -7.6), (-7.6 + k * 5, -4 + k % 2, -8), 3.6, 1.2, (CREAM, BONE_D)[k % 2], belly=.1)
    brick(m, (16, 12, 14), (0, 6.8, 0), WOOD, top=1.06, bev=.5)
    for k in range(3):
        slab(m, (16.8, 1, .6), (0, 2.4 + k * 2.9, -7.3), (WOOD_L, WOOD_D)[k % 2], (0, 0, (2, -2, 1)[k]))
    for s in (-1, 1):
        for z in (-7, 7):
            slab(m, (1.7, 12.4, 1.7), (s * 8.9, 6.8, z * 1.11), NIGHT)
        pane(m, (s * 8.4, 7.6, 0), 5, 5.4, GREEN, (0, -s * 90, 0), d=.6)
    m.plate([(-2.6, 0), (2.6, 0), (2.6, 6), (0, 9), (-2.6, 6)], .9, (-2.8, 1, -7.5), NIGHT, bev=.2)
    m.plate([(-1.9, 0), (1.9, 0), (1.9, 5.6), (0, 7.8), (-1.9, 5.6)], .7, (-2.8, 1.2, -7.9), PLUM)
    m.drum(2, .8, (4.3, 7.6, -7.6), NIGHT, (90, 0, 0), sides=6, bev=0)
    m.drum(1.4, .6, (4.3, 7.6, -8), WARM, (90, 0, 0), sides=6, bev=0)
    brick(m, (7, .9, 4), (-2.8, .8, -9.4), WOOD_L)
    for k in range(4):                              # ladder out of rope
        slab(m, (3.6, .5, .7), (-2.8 + k * .25, -2.6 - k * 3.4, -11), WOOD_L, (0, 0, k * 5 - 6))
    for s in (-1, 1):
        stick(m, (-2.8 + s * 1.5, .6, -11), (-2 + s * 1.5, -13.8, -11), .4, BONE_D)
    hat(m, 24, 25, [PLUM_D, PLUM, PUMP_L, PLUM], (0, 12.6, 0), n=3, deep=22, bend=(0, 8))
    brick(m, (3.2, 9, 3.2), (7, 18.4, 3), STONE_D, (0, 0, 7), bev=.3)
    brick(m, (4.2, 1.1, 4.2), (6.5, 23, 3), STONE, (0, 0, 7))
    with m.push((8.6, 3.6, -8.4), (0, 0, -18)):     # the broom
        stick(m, (0, -3, 0), (0, 8, 0), .6, WOOD_L)
        m.drum(1.5, 3.4, (0, -4.4, 0), PUMP_L, sides=6, top=.45, bev=0)

from flicker import settle
settle()
