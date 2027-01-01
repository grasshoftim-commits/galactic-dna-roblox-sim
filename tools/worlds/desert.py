"""The pyramid planet: warm sandstone with carved signs, lapis and gold, old gods and a buried ship."""
from kit import *

SAND, STONE, PALE, CLAY = "eebf76", "dca660", "f4d8a0", "c06a44"
RED, DEEP, GOLD, BRONZE = "b4563a", "8a4438", "f6bc3c", "c0802c"
LAPIS, SEA, NIGHT, INK = "2f66ba", "3cb8b0", "40385a", "261f38"
GLOW, SUN = "82f2e2*", "ffcb6a*"
BONE, WOOD, DARKWOOD, CREAM, LEAF, LIME = "f4e6c4", "a06a3e", "6c442e", "fff0d0", "4c9e4a", "9cc850"
ROCKS = [STONE, PALE, CLAY, STONE, RED]


# ---- what the builders of this planet use again and again
def brick(m, size, at, color, rot=(0, 0, 0), tone=None):
    """Plain block for small and flat things, 12 triangles."""
    x, y, z = (k / 2 for k in size)
    with m.push(at, rot):
        m.loft([[(x, -y, -z), (x, -y, z), (-x, -y, z), (-x, -y, -z)], [(x, y, -z), (x, y, z), (-x, y, z), (-x, y, -z)]], color, tone)


_box = Model.box


def _light_box(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), bev=None, top=1.0, tone=None, wild=0.0, lean=(0, 0), edges=True):
    """Blocks with edges=False have a cut edge only on top here, 20 triangles."""
    if edges:
        return _box(s, size, at, color, rot, bev, top, tone, wild, lean)
    x, y, z = (k / 2 for k in size)
    tx, tz = top if isinstance(top, tuple) else (top, top)
    b = min(bev if bev is not None else max(min(x, y, z) * .24, .06), min(x, y, z) * .7, x * tx * .8, z * tz * .8)
    e = min(b, y * .6)
    off = [(s.rng.uniform(-wild, wild) * x * 2, s.rng.uniform(-wild, wild) * y, s.rng.uniform(-wild, wild) * z * 2) for _ in range(4)]

    def ring(h, share, cut):
        kx, kz = x * (1 + (tx - 1) * share) - cut, z * (1 + (tz - 1) * share) - cut
        return [(a * kx + lean[0] * share + o[0], h + o[1] * (share > .5), c * kz + lean[1] * share + o[2])
                for (a, c), o in zip(((1, -1), (1, 1), (-1, 1), (-1, -1)), off)]

    with s.push(at, rot):
        s.loft([ring(-y, 0, 0), ring(y - e, 1 - e / y / 2, 0), ring(y, 1, b * .8)], color, tone)


Model.box = _light_box                              # only in this planet


def block(m, size, at, color, rot=(0, 0, 0), **more):
    m.box(size, at, color, rot, edges=False, **more)


def sign(m, kind, at, s, color, rot=(0, 0, 0), deep=.3):
    """Carved sign that stands out of a wall looking along -z; about s wide and high."""
    with m.push(at, rot, s):
        d = deep / s
        if kind == "ankh":
            brick(m, (.2, .5, d), (0, -.25, 0), color)
            brick(m, (.66, .18, d * .9), (0, .06, 0), color)
            brick(m, (.16, .36, d), (-.16, .32, 0), color, (0, 0, 20))
            brick(m, (.16, .36, d), (.16, .32, 0), color, (0, 0, -20))
            brick(m, (.3, .14, d * .8), (0, .5, 0), color)
        elif kind == "eye":
            m.plate([(-.52, .02), (-.2, .2), (.2, .2), (.52, .02), (.2, -.16), (-.2, -.16)], d, (0, 0, 0), color)
            brick(m, (.2, .24, d * 1.3), (0, .02, 0), INK)
            brick(m, (1, .12, d), (0, .38, 0), color, (0, 0, -5))
            brick(m, (.12, .36, d * .9), (.02, -.3, 0), color, (0, 0, 20))
        elif kind == "sun":
            m.drum(.3, d, (0, .1, 0), color, (90, 0, 0), sides=6, bev=0)
            brick(m, (.9, .14, d * .8), (0, -.34, 0), color)
        elif kind == "wave":
            for k in range(3):
                brick(m, (.4, .15, d * (1 - k % 2 * .2)), (-.3 + k * .3, 0, 0), color, (0, 0, 35 if k % 2 else -35))
        elif kind == "bird":
            m.plate([(-.5, -.3), (-.1, .1), (0, .45), (.3, .5), (.48, .3), (.26, .2), (.2, -.2), (-.1, -.3)], d, (0, 0, 0), color)
            brick(m, (.1, .3, d * .8), (.06, -.42, 0), color)


def wings(m, at, s, feathers=3, colors=(GOLD, LAPIS, SEA), deep=.8):
    """Two spread wings of blocks, s long each."""
    for side in (-1, 1):
        for k in range(feathers):
            long = s * (1 - k * .2)
            with m.push((at[0], at[1] - k * s * .13, at[2] + k * .12 * deep), (0, 0, side * (8 - k * 9))):
                m.plate([(side * s * .12, s * .09), (side * long, s * .1), (side * long * .93, -s * .05), (side * s * .12, -s * .07)], deep, (0, 0, 0), colors[k % len(colors)])


def pharaoh(m, at, s=1.0, rot=(0, 0, 0), rich=True, crown=None, glow=GLOW, cloth=LAPIS, skin=PALE):
    """Head with the striped cloth; `at` is the middle of its chin, 15 high without a crown."""
    with m.push(at, rot, s):
        m.box((8.4, 10.6, 8.4), (0, 5.3, .2), skin, top=1.1, bev=1.3, edges=rich)
        m.box((13, 4.8, 10.6), (0, 12.6, 1.2), cloth, top=(.74, .8), bev=1.5, edges=rich)
        if rich:
            for side in (-1, 1):
                block(m, (1.3, 4.5, 9.4), (side * 3, 12.95, 1.2), GOLD, (0, 0, side * 6), top=(1, .86), bev=.9)
        block(m, (12.6, 13, 4.6), (0, 5, 4.4), cloth, top=.92)
        block(m, (10.6, 1.7, 9.6), (0, 10.4, .2), GOLD, bev=.35)
        for side in (-1, 1):
            n = 4 if rich else 2
            for k in range(n):
                w = 2.3 + k * (.55 if rich else 1.2)
                block(m, (w, 10.2 / n + .1, 5.6 + k % 2 * .5), (side * (4.9 + w / 2), 9.4 - (k + .5) * 10.4 / n, 1), (GOLD, cloth)[(k + (not rich)) % 2], (0, 0, side * 6), bev=.35)
            block(m, (2.6, 1.3, .9), (side * 2.15, 7.1, -4.3), glow, (0, 0, side * 7), bev=.25)
            brick(m, (3.5, .7, 1), (side * 2.3, 8.5, -4.5), NIGHT, (0, 0, side * 7))
            if rich:
                brick(m, (1.3, .5, .6), (side * 4, 6.7, -4.1), NIGHT, (0, 0, side * -18))
        block(m, (1.8, 3.6, 1.8), (0, 5.5, -4.6), STONE, top=.6)
        block(m, (3.8, .9, .8), (0, 2.6, -4.4), CLAY, bev=.2)
        block(m, (2.1, 5, 2), (0, -1.7, -3.6), GOLD, top=.7)
        if rich:
            brick(m, (2.3, .6, 2.2), (0, -1.6, -3.6), cloth)
            brick(m, (2.5, .6, 2.4), (0, -3, -3.6), cloth)
        if crown:
            m.drum(3.6, 7, (0, 17, 1.4), crown, sides=7, top=.72, bev=1)
            m.gem((3.2, 3, 3.2), (0, 21, 1.4), GOLD, sides=6)
        m.chain(GOLD, [(0, 11.4, -4.9, 1.7), (0, 14, -5.9, 1.5), (0, 16.6, -5, 1.2)], edges=False)
        block(m, (1.9, 1.5, 2.2), (0, 16.6, -5.7), GOLD, bev=.3)


def column(m, at, high, whole=True, sides=6):
    """Like a bundle of papyrus, with painted bands."""
    x, y, z = at
    brick(m, (4.8, 1.2, 4.8), (x, y + .6, z), CLAY)
    m.drum(1.95, high - 1.2, (x, y + high / 2 + .6, z), STONE, sides=sides, top=.86, bev=0)
    m.drum(2.1, .8, (x, y + high * .62, z), GLOW, sides=sides, bev=0)
    if whole:
        m.drum(1.9, 2.4, (x, y + high - .2, z), SEA, sides=sides, top=1.45, bev=0)
        brick(m, (4.2, 1.5, 4.2), (x, y + high + 1.75, z), PALE)
    else:
        m.rock((2.9, 1.9, 2.9), (x, y + high - .5, z), PALE, (14, 30, 10), top=.6, edges=False)


# ---- canyon walls, each with its own old carving. Walls are low, everything is drawn twice as tall.
def carving(m, r):
    which = m.name[-1]
    if which == "1":                                # a face that looks out of the rock, beside two columns
        block(m, (13, 21, 3), (0, 12, -4), CLAY, bev=.6)
        with m.push((0, 5, -6.4), (0, 0, 0)):
            m.m = m.m @ Matrix.Diagonal((.72, 1.25, .6, 1))
            pharaoh(m, (0, 0, 0), 1, rich=False)
        for s in (-1, 1):
            m.drum(1.3, 20, (s * 8, 12, -5.4), STONE, sides=6, bev=0)
            block(m, (3.6, 2.6, 3.4), (s * 8, 22.6, -5.4), GOLD, top=1.2)
            block(m, (3.4, 2.6, 3.4), (s * 8, 1.4, -5.4), LAPIS)
    elif which == "2":                              # a band of signs
        block(m, (25, 10, 2), (0, 13, -4.6), PALE, bev=.5)
        block(m, (26, 1.8, 2.8), (0, 18.6, -4.8), LAPIS, bev=.3)
        block(m, (26, 1.8, 2.8), (0, 7.4, -4.8), LAPIS, bev=.3)
        m.m = m.m @ Matrix.Diagonal((1, 1.6, 1, 1))
        for k, kind in enumerate(("eye", "ankh", "bird", "sun", "wave")):
            sign(m, kind, (-9.6 + k * 4.8, 8.2, -5.7), 4, GLOW if k == 0 else (RED, LAPIS)[k % 2], deep=.6)
        m.m = Matrix.Identity(4)
    else:                                           # a tomb with a door and a winged sun
        block(m, (14, 20, 2.4), (0, 9, -4.4), PALE, top=(.86, 1), bev=.5)
        block(m, (7, 14, 2), (0, 6, -5.2), INK, top=(.88, 1), bev=.3)
        brick(m, (.9, 12, .8), (0, 6, -6.1), GLOW)
        block(m, (15, 2.4, 4.4), (0, 19.6, -4.4), RED, top=(1.1, 1.1), bev=.4)
        m.m = m.m @ Matrix.Diagonal((1, 1.8, 1, 1))
        wings(m, (0, 13.4, -5.6), 9, 2)
        m.drum(1.7, 1.6, (0, 13.2, -5.8), GOLD, (90, 0, 0), sides=8, bev=.3)
        m.m = Matrix.Identity(4)
    for k in range(4):                              # what hangs over the edge
        x, long = -11 + k * 7 + r.uniform(-2, 2), r.uniform(3, 7)
        m.spike((x, 29.4, -5), (x + r.uniform(-.4, .4), 29.4 - long, -5.4), r.uniform(1.3, 2.2), .6, (LEAF, LIME, "3c8a48")[k % 3], belly=.15)
    for _ in range(1):                              # grass in the joints
        x, y = r.uniform(-12, 12), r.uniform(20, 26)
        for k in (-1, 0, 1):
            m.spike((x + k * .5, y, -3.4), (x + k * 1.6, y - 4.5 + abs(k), -6), 1, .4, (LEAF, LIME)[k % 2], belly=.3)


for i in range(3):
    cliff("desert_cliff%d" % (i + 1), 21 + i * 5, ROCKS, SAND, None, carving, chunk=(7, 11), high=(5.5, 8.5), wild=.025)
step("desert_step", 14, ["e8b76e", "f0c67e", "deaa60", "f4d08c"], "f0c47c", None, stones=12, wild=.05)
patch("desert_patch1", 15, count=9)
patch("desert_patch2", 19, count=9)

# ---- the avenue
m = Model("desert_slab", 7, jitter=.1)              # 22 wide, 19 long, as flat as the way is
for k, (x, z, w, d) in enumerate(((-7.6, -4.9, 6.6, 8.6), (-7.6, 4.6, 6.6, 9.2), (7.6, -4.4, 6.6, 9.6), (7.6, 5.1, 6.6, 8.2), (0, -6.4, 7.6, 5.4), (0, 6.4, 7.6, 5.4))):
    block(m, (w, .5, d), (x, -.09, z), (PALE, STONE, SAND)[k % 3], bev=.14)
block(m, (7.6, .5, 6.4), (0, -.09, 0), CLAY, bev=.14)
m.plate([(-3, 0), (0, 2.4), (3, 0), (0, -2.4)], .2, (0, .17, 0), LAPIS, (90, 0, 0))
m.drum(1.2, .2, (0, .23, 0), GOLD, sides=8, bev=0)
for s in (-1, 1):
    brick(m, (.7, .3, 15), (s * 11.6, .05, 0), SEA)

m = Model("desert_obelisk", 31)                     # 48 high, the signs look along -z
block(m, (7.4, 1.8, 7.4), (0, .7, 0), CLAY, bev=.4)
block(m, (6, 1.7, 6), (0, 2.3, 0), PALE, bev=.35)
y = 3.1
for i, (w, h) in enumerate(((4.7, 13), (4.2, 13), (3.7, 13.4))):
    m.box((w, h, w), (0, y + h / 2, 0), (STONE, PALE, STONE)[i], top=.93, bev=.5)
    for k, kind in enumerate((("eye", "ankh"), ("sun", "bird"), ("ankh", "eye"))[i]):
        sign(m, kind, (0, y + 3.6 + k * 5, -w / 2 + .1), 3.1 - i * .2, GLOW if (i + k) % 2 == 0 else LAPIS, (1, 0, 0), .5)
    y += h
    block(m, (w + .7, 1.1, w + .7), (0, y, 0), GOLD, bev=.25)
block(m, (4, 4.6, 4), (0, y + 2.7, 0), GOLD, top=.04, bev=.1)
brick(m, (3.3, .5, 3.3), (0, y + 1.9, 0), GLOW)
for s in (-1, 1):
    block(m, (1.5, 2.6, 1.5), (s * 2.9, 4, -2.9), LAPIS, top=.7)
    block(m, (1.3, 1.2, 1.6), (s * 2.9, 5.7, -3.1), GOLD, bev=.25)

# ---- pyramid of an important person: 64 wide, 50 high, its door looks along -z
m = Model("desert_pyramid", 33, reach=12)
block(m, (65.4, 2, 65.4), (0, 1, 0), CLAY, bev=.5)
N = 7
for i in range(N):
    a, b = 64 * (1 - i * .105), 64 * (1 - (i + 1) * .105)
    y = 1.6 + i * 5.25
    m.box((a - .6, 5.3, a - .6), (0, y + 2.6, 0), (STONE, SAND, PALE, STONE)[i % 4], top=(b + .6) / (a - .6), bev=.7, edges=False)
    if i < 5:
        for k in (0, 1 + i % 3, 1 + (i + 1) % 3):   # stones that stand out
            x = m.rng.uniform(-.36, .36) * a
            with m.push((0, 0, 0), (0, k * 90, 0)):
                block(m, (m.rng.uniform(5, 9), 3.6, 4), (x, y + 2, -(a + b) / 4 + 1.1), (PALE, CLAY, RED)[(i + k) % 3], (39, 0, 0), bev=.5)
for s in (-1, 1):
    for t in (-1, 1):                               # golden ridges
        m.beam((s * 31.4, 2, t * 31.4), (s * 9, 37.4, t * 9), 1.5, color=BRONZE, edges=False)
block(m, (18.8, 1.2, 18.8), (0, 38, 0), GLOW, bev=.2)
block(m, (18.6, 13.4, 18.6), (0, 45, 0), GOLD, top=.03, bev=.3)
for k in range(4):
    with m.push((0, 0, 0), (0, k * 90, 0)):
        sign(m, "eye", (0, 42.6, -6.5), 6, LAPIS, (35, 0, 0), .8)
block(m, (12, 12.4, 7), (0, 6.2, -30), PALE, top=(.88, 1), bev=.5)
block(m, (6.4, 9, 7.6), (0, 4.9, -30.2), INK, top=(.86, 1), bev=.2)
block(m, (4.4, .8, 7.8), (0, 8, -30.3), GLOW, bev=.1)
block(m, (13.6, 1.8, 8.6), (0, 12.9, -30), LAPIS, top=1.08, bev=.3)
for s in (-1, 1):
    m.rock((3, 6, 3), (s * 7.6, 1, -33), CLAY, top=.7)
    m.spike((s * 7.6, 6.6, -33), (s * 7.6, 9.6, -33), 2.2, color=GOLD, belly=.3)

# ---- the lion king: 28 x 64, it lies on a stone and looks along -z
m = Model("desert_sphinx", 35, reach=14)
block(m, (28, 2, 64), (0, 1, 0), CLAY, bev=.5)
block(m, (26, .7, 62), (0, 1.9, 0), PALE, bev=.2)
for s in (-1, 1):
    for k in range(5):
        brick(m, (.8, 1.5, 3), (s * 13.9, 1, -24 + k * 12), GLOW if k % 2 == 0 else LAPIS)
for i in range(4):                                  # the body, course by course
    block(m, (18 + i % 2 * .8 - (i == 3) * 3, 3.9, 40 - i), (0, 4 + i * 3.8, 9.4), (STONE, PALE, STONE, SAND)[i], top=(.97, .99) if i < 3 else (.8, .95), bev=.8)
m.box((17, 19.6, 10), (0, 11.6, -13), STONE, bev=1.6, top=(.86, .9))
for s in (-1, 1):
    block(m, (5.8, 5.4, 25), (s * 7.4, 4.7, -19), PALE, bev=1.1)
    block(m, (6.4, 9, 8), (s * 7.6, 8, -12), SAND, (10, 0, 0), bev=1.4)
    for k in (-1, 0, 1):
        m.spike((s * 7.4 + k * 1.8, 4.2, -30.6), (s * 7.4 + k * 1.8, 2.4, -33), 1.7, color=GOLD, belly=.2)
    m.box((7, 13.4, 17), (s * 8.8, 9, 19.6), SAND, (8, 0, 0), bev=2.6, top=.8)
    block(m, (4.8, 4.2, 16), (s * 11, 4.1, 17.4), PALE, bev=1)
for i in range(3):                                  # broad collar
    block(m, (16.6 - i * 2.8, 2.2, 1.6), (0, 19.6 - i * 2.5, -18.2 + i * .2), (GOLD, LAPIS, GOLD)[i], bev=.4)
m.gem((3.6, 4, 2), (0, 12, -18.3), SEA, sides=6)
m.chain(PALE, [(4, 6, 29, 2.4), (11, 4.2, 29.5, 2.2), (13, 4, 20, 2.1), (12.6, 6.4, 11, 1.9)], edges=False)
m.gem((3.2, 3, 4), (12.6, 7, 9.6), GOLD, sides=6)
pharaoh(m, (0, 24, -13), 1.1)
block(m, (9, 4, 8), (0, 22, -12), PALE)
block(m, (6.4, 11, 1.8), (0, 7.8, -19.4), RED, top=(.9, 1), bev=.4)           # the stone with the dream
for k, kind in enumerate(("wave", "bird", "eye")):
    sign(m, kind, (0, 5 + k * 3, -20.3), 3, GLOW if k == 2 else GOLD, deep=.5)

# ---- temple: 46 x 52, floor at 2.4, columns 22 high, open to the front
m = Model("desert_temple", 37, reach=6, ao=.7)
block(m, (46, 1.2, 52), (0, .6, 0), CLAY, bev=.3)
block(m, (42, 1.24, 48), (0, 1.78, 0), PALE, bev=.3)
for k in range(3):
    brick(m, (5, .2, 9), (0, 2.45, -16 + k * 12), (LAPIS, CLAY)[k % 2])
BROKEN = {3: .45, 8: .3, 9: .62}
for i in range(10):
    s = -1 if i < 5 else 1
    column(m, (s * 16, 2.4, -19 + i % 5 * 9.5), 22 * BROKEN.get(i, 1), i not in BROKEN)
for s, long in ((-1, 26), (1, 24)):
    block(m, (6, 2.8, long), (s * 16, 28.4, -21.5 + long / 2), STONE, bev=.4)
    for k in range(2):
        brick(m, (.8, 1.5, 4.6), (s * 19, 28.5, -16.6 + k * 7.6), (LAPIS, RED)[k % 2])
block(m, (42, 3.4, 7.6), (0, 31.4, -19), PALE, bev=.6)
block(m, (44, 2, 9), (0, 33.8, -19), LAPIS, top=(1.05, 1.12), bev=.4)
block(m, (28, 4.4, 6), (0, 36.6, -19), STONE, top=(.8, .9), bev=.6)
wings(m, (0, 38, -22.4), 17, 3, deep=1.2)
m.drum(3.4, 2.4, (0, 37.6, -23), GOLD, (90, 0, 0), sides=8)
m.drum(2.4, 2.8, (0, 37.6, -23.2), SUN, (90, 0, 0), sides=8, bev=.3)
for s in (-1, 1):
    m.spike((s * 19.4, 34.6, -19), (s * 20.6, 40.4, -19), 2.6, color=GOLD)
block(m, (26, 14.4, 3), (0, 9.4, 21), STONE, bev=.5)
m.rock((12, 5.4, 3), (-6, 16.3, 21), SAND, top=.8)
block(m, (9.6, 12.4, 1.4), (0, 8.4, 19.3), PALE, top=(.88, 1))
block(m, (6.4, 9.8, 1.4), (0, 7.2, 18.9), INK, top=(.88, 1), bev=.2)
block(m, (4, 7.6, 1), (0, 6.4, 18.5), GLOW, top=(.8, 1), bev=.2)
for s in (-1, 1):
    for k, kind in enumerate(("eye",)):
        sign(m, kind, (s * 8.9, 9, 19.5), 5.6, (RED, LAPIS)[k % 2], deep=.6)
    with m.push((s * 7, 2.3, -22), (0, 0, 0)):      # two cats keep watch
        brick(m, (4, 1.6, 5), (0, .8, 0), CLAY)
        block(m, (2.6, 4.6, 3.4), (0, 3.8, .3), NIGHT, (-8, 0, 0), top=.72)
        block(m, (2.4, 2, 2.5), (0, 7, -.5), NIGHT, bev=.4)
        block(m, (2.6, .7, 2.6), (0, 5.8, -.1), GOLD, bev=.15)
        block(m, (2, 1.2, 2), (0, 2, -1.3), GOLD, bev=.25)
        for t in (-1, 1):
            m.spike((t * .8, 7.6, -.3), (t * 1.1, 9.6, -.3), 1.1, .8, NIGHT, belly=.1)
            brick(m, (.6, .36, .3), (t * .6, 7.2, -1.8), GLOW)
for i, (x, z, c) in enumerate(((8, 12, STONE), (-7, 8, CLAY), (6, 1, PALE))):
    m.drum(1.75, 5, (x, 4, z), c, Matrix.Rotation(math.radians((i + 1) * 74.5), 4, "Y") @ Matrix.Rotation(math.pi / 2, 4, "Z"), sides=6, bev=0)

# ---- head of a giant statue, sunk into the sand: 19 high
m = Model("desert_head", 39)
with m.push((0, 2.4, 0), (-12, 0, 11)):
    pharaoh(m, (0, 0, 0))
for a, w, h in ((20, 8, 2.6), (95, 7, 3.4), (165, 9, 4), (235, 7, 3), (310, 7, 2.2)):
    m.rock((w, h, 6), polar(a, 6.6, -.4), (SAND, PALE)[a % 2], (0, -a, 0), top=.5, edges=False, bev=.8)
m.rock((3.6, 2.4, 3), (-7.6, -.3, -6), LAPIS, (20, 30, 12), top=.9, edges=False)

# ---- bones of a desert whale, 18 high, 34 long
m = Model("desert_ribs", 41)
last = (0, 9.9, -8, 2.4)
for i in range(1, 7):
    y = 18 * (.55 + .35 * math.sin(i / 6 * math.pi))
    z = -8 + i * 4
    here = (0, y, z, 2.4 - i * .15)
    m.beam(last[:3], here[:3], last[3], color=BONE, edges=False)
    if i % 2:
        m.spike((0, y + .6, z - .6), (0, y + 3.2 - i * .2, z + 1), 1.2, 1.8, "d8c090", belly=.1)
    if i < 6:
        for s in (-1, 1):
            d = V((s * y * .5, -y * .38, .6))
            with m.push((0, y, z), along(d)):
                brick(m, (1.4, d.length + .6, 1.4), (0, d.length / 2, 0), BONE)
            m.spike((s * y * .5, y * .68, z + .6), (s * y * .34, -1, z + 1.4), 1.6, color="e6d2a6", belly=.15)
    last = here
with m.push((0, 4, -12), (-14, 0, 0)):
    m.box((6.4, 5.4, 6.4), (0, 0, 0), BONE, bev=1)
    block(m, (4.4, 2.8, 5), (0, -1.2, -4.8), "e6d2a6", bev=.6, top=.85)
    for s in (-1, 1):
        block(m, (2, 1.9, .8), (s * 1.8, .6, -3.1), INK, (0, 0, s * 12))
        brick(m, (.8, .8, .6), (s * 1.8, .6, -3.5), SUN)
        for k in range(2):
            m.spike((s * (1.2 + k * .6), -2.4, -6.4 + k * 2), (s * (1.3 + k * .6), -4.2, -6.6 + k * 2), .9, color=CREAM, belly=.1)
        m.chain("d8c090", [(s * 2.8, 2, .6, 1.9), (s * 6.4, 4.6, 0, 1.6), (s * 6.2, 8.4, -2, 0)], edges=False)

# ---- ruin of four columns, 24 high
m = Model("desert_columns", 43, reach=5, ao=.7)
m.box((17, 1, 17), (0, .3, 0), CLAY, bev=.25)
block(m, (6, .3, 6), (0, .86, 0), LAPIS, (0, 45, 0), bev=.08)
for i, share in enumerate((1, 1, .7, .35)):
    column(m, (i % 2 * 11 - 5.5, .8, i // 2 * 11 - 5.5), 18 * share, i < 2)
block(m, (18, 2.6, 5), (0, 22.3, -5.5), PALE, bev=.4)
block(m, (19, 1.2, 6), (0, 24, -5.5), LAPIS, top=(1.04, 1.1), bev=.25)
for k, kind in enumerate(("sun", "eye", "sun")):
    sign(m, kind, (-5.4 + k * 5.4, 22.3, -8.1), 2.2, GOLD if k != 1 else GLOW, deep=.5)
m.drum(1.8, 4.6, (1, 2.5, 1), STONE, (90, 25, 0), sides=7, bev=.3)
m.rock((3.4, 2.4, 3), (-1, .6, 6), SAND, (0, 30, 8), edges=False)

m = Model("desert_brazier", 45)                     # the fire burns at 13.5
block(m, (5.4, 1.6, 5.4), (0, .7, 0), CLAY, bev=.3)
block(m, (3.4, 9, 3.4), (0, 6, 0), PALE, top=.8, bev=.4)
block(m, (3.9, 1, 3.9), (0, 3, 0), LAPIS, bev=.2)
sign(m, "ankh", (0, 7, -1.55), 3, GLOW, (-2, 0, 0), .5)
m.drum(2.5, 2, (0, 11.4, 0), BRONZE, sides=8, top=1.35, bev=0)
m.drum(3.5, .8, (0, 12.7, 0), GOLD, sides=8, bev=0)
m.drum(2.9, .3, (0, 13.1, 0), GLOW, sides=8, bev=0)
for k in range(4):
    m.chain(GOLD, [polar(k * 90 + 45, 2.6, 11) + (1,), polar(k * 90 + 45, 4.2, 12.6) + (.9,), polar(k * 90 + 45, 4, 15.4) + (0,)], edges=False)

# ---- jackal god that guards the stairs: 36 high
m = Model("desert_guardian", 47)
block(m, (13, 4, 13), (0, 2, 0), PALE, bev=.5)
block(m, (13.8, 1, 13.8), (0, 3.9, 0), CLAY, bev=.25)
for k, kind in enumerate(("ankh", "eye", "ankh")):
    sign(m, kind, (-4 + k * 4, 1.9, -6.5), 2.6, GLOW if k == 1 else LAPIS, deep=.4)
m.box((7.4, 16, 6.6), (0, 11.5, 1), NIGHT, (10, 0, 0), bev=1.5, top=(1.12, .84))
block(m, (6, 5, 5), (0, 20.6, -1), INK, bev=.9)
for i in range(2):
    block(m, (8.8 - i * 1.6, 1.7, 7.4 - i), (0, 19 - i * 1.9, -1.2 - i * .7), (GOLD, LAPIS)[i], bev=.35)
m.box((6, 5.8, 6.6), (0, 25.2, -1.2), NIGHT, bev=1.2, top=.9)
block(m, (3, 3, 6), (0, 24.1, -6.2), NIGHT, (4, 0, 0), bev=.6, top=.8)
block(m, (1.9, 1.3, 1.2), (0, 24.9, -9), GOLD, bev=.3)
brick(m, (3.2, .3, 4.6), (0, 23.2, -6.8), INK, (4, 0, 0))
block(m, (7.6, 2, 7.2), (0, 27.7, -.6), LAPIS, top=.9)
block(m, (8.4, 9, 3), (0, 23, 2.2), LAPIS, bev=.6)
for s in (-1, 1):
    block(m, (2.5, 13, 2.7), (s * 2.6, 10.6, -4.2), NIGHT, bev=.55)
    block(m, (2.9, 1.5, 3.1), (s * 2.6, 12.6, -4.2), GOLD, bev=.25)
    block(m, (3, 1.9, 4.4), (s * 2.6, 4.9, -4.8), GOLD, bev=.4)
    block(m, (3.4, 6.6, 8.6), (s * 4.4, 7.2, 2), INK, bev=1.2)
    m.spike((s * 1.9, 27.6, -.4), (s * 3.2, 36.4, .4), 3, 2, NIGHT, belly=.3, roll=0)
    m.spike((s * 1.95, 28.8, -1.3), (s * 2.9, 34.4, -.5), 1.5, .9, GOLD, belly=.3)
    block(m, (1.7, .9, .6), (s * 1.7, 26.2, -4.4), GLOW, (0, 0, s * 14), bev=.15)
    block(m, (1.8, 7, 2), (s * 4.3, 21.4, -2.4), (LAPIS), (0, 0, s * -6), bev=.3)
m.beam((6.6, 3.9, -6.2), (6.6, 25, -6.2), .8, color=GOLD, edges=False)        # staff
with m.push((6.6, 27, -6.2)):
    sign(m, "ankh", (0, 0, 0), 5, GOLD, deep=.8)

# ---- the golden scarab that lifts the sun: 58 high
m = Model("desert_scarab", 49)
block(m, (25, 3, 20), (0, 1.5, 0), CLAY, bev=.6)
block(m, (21, 3, 16.8), (0, 4.5, 0), PALE, bev=.6)
block(m, (16, 5.2, 12.8), (0, 8.5, 0), STONE, bev=.7)
for k, kind in enumerate(("bird", "sun", "ankh")):
    sign(m, kind, (-5 + k * 5, 8.5, -6.4), 3.6, GLOW if k == 1 else RED, deep=.6)
for s in (-1, 1):
    m.box((8.6, 19, 10.4), (s * 4.2, 20.6, .2), LAPIS, (0, 0, s * 5), bev=2.8, top=(.9, .94))
    for k in range(3):
        block(m, (1, 4.2, 1.2), (s * (3.4 + k * .1), 14.6 + k * 5.4, -4.9), SEA, (0, 0, s * 5), bev=.25)
block(m, (1.6, 19, 2), (0, 20.6, -4.9), GOLD, bev=.4)
m.box((16.4, 7.6, 10.6), (0, 32, -.3), GOLD, bev=2, top=(.86, .9))
block(m, (9, 1.2, .8), (0, 32, -5.5), BRONZE, bev=.25)
m.box((9.6, 5.6, 8.4), (0, 37.4, -.8), LAPIS, bev=1.5)
for k in range(5):
    m.spike(((k - 2) * 1.9, 39, -1.6), ((k - 2) * 2.9, 43 - abs(k - 2) * .7, -2.4), 1.9, color=GOLD, belly=.2)
for s in (-1, 1):
    block(m, (2.2, 1.8, 1.4), (s * 2.8, 37.8, -4.8), SUN, (0, 0, s * 12), bev=.35)
    for leg in range(2):
        m.chain(GOLD, [(s * 7, 24 - leg * 7, -2, 2.1), (s * (13 - leg), 21.4 - leg * 5, -5, 1.8), (s * (10 - leg * 2), 10.8, -5.6, 1)], BRONZE, edges=False)
    m.chain(GOLD, [(s * 6, 33, -1, 2.3), (s * 11.4, 40, -2.4, 2), (s * 7, 47.4, -1, 1.2)], BRONZE, edges=False)
    for i in range(5):
        long = 23.6 - i * 2.6
        with m.push((s * 6, 27, 2 + i * .7), (0, 0, -s * (76 - i * 14))):
            m.plate([(-1.4, 1), (1.4, 1), (2.5, long * .8), (0, long + 2.4), (-2.5, long * .8)], .9, (0, 0, 0), (GOLD, SEA, LAPIS)[i % 3])
            if i % 2 == 0:
                brick(m, (1.2, long * .5, .4), (0, long * .68, -.5), (BRONZE, CREAM, SEA)[i % 3])
m.drum(8.4, 2, (0, 51, -1), GOLD, (90, 0, 0), sides=12, bev=.5)
m.drum(6.6, 2.8, (0, 51, -1.2), SUN, (90, 0, 0), sides=12, bev=.5)
with m.push((0, 51, -1), (90, 0, 0)):
    for k in range(10):
        m.spike(polar(k * 36, 8), polar(k * 36, 14 if k % 2 else 11.6), 2.2, 1.3, GOLD, belly=.1)

# ---- hourglass: 38 high; glass and the trickling grains are parts of the server
m = Model("desert_hourglass", 51)
block(m, (17, 1.8, 17), (0, .7, 0), CLAY, bev=.4)
for y, t in ((2.8, 1), (35.6, -1)):
    m.drum(7.7, 2.4, (0, y, 0), GOLD, sides=8, bev=.5)
    m.drum(8.1, .9, (0, y, 0), LAPIS, sides=8, bev=0)
    for k in range(4):
        m.spike(polar(k * 90, 7.4, y + t * .8), polar(k * 90, 8.8, y + t * 4), 2, color=SEA)
for k in range(4):
    x, _, z = polar(k * 90 + 45, 6.8)
    m.drum(.85, 32, (x, 19.2, z), LAPIS, sides=6, bev=0)
    block(m, (2.5, 2.8, 2.5), (x, 19.2, z), GOLD, (0, k * 90 + 45, 0), bev=.5)
    for y in (9, 29.4):
        brick(m, (2, .9, 2), (x, y, z), GOLD)
m.ring(1.9, 1, 1.4, (0, 19.2, 0), GOLD, sides=6)
m.drum(4.8, 4.6, (0, 6, 0), SAND, sides=7, top=.72, bev=0)
m.drum(3.5, 4.2, (0, 10.2, 0), PALE, sides=7, top=.1, bev=0)
m.drum(2.2, 7.4, (0, 25.2, 0), SAND, sides=7, top=2, bev=0)
block(m, (7, 2.4, 7), (0, 37.9, 0), GOLD, top=.1)

# ---- tent of the traders: 16 x 12, 13 high
m = Model("desert_tent", 53)
block(m, (13.4, .3, 9.4), (0, .1, 0), CLAY, bev=.08)
block(m, (11, .3, 7), (0, .2, 0), LAPIS, bev=.08)
block(m, (4, .3, 4), (0, .3, 0), GOLD, (0, 45, 0), bev=.08)
for x in (-1, 1):
    for z in (-1, 1):
        m.beam((x * 7.4, 0, z * 5), (x * 7.4, 8.6, z * 5), .7, color=WOOD, edges=False)
        m.spike((x * 7.4, 8, z * 5), (x * 10.8, 0, z * 7.2), .3, color="e0c088", belly=.1, tip=None)
        m.spike((x * 10.4, -.3, z * 7), (x * 11, 1.2, z * 7.5), .7, color=DARKWOOD)
m.beam((-9, 12.2, 0), (9, 12.2, 0), .8, color=DARKWOOD, edges=False)
for s in (-1, 1):
    m.gem((1.6, 1.8, 1.6), (s * 9.4, 12.2, 0), GOLD, sides=6)
for i in range(-2, 3):
    c = "a04a96" if i % 2 == 0 else CREAM
    for s in (-1, 1):
        brick(m, (3.21, .6, 6.9), (i * 3.2, 10.4 + i % 2 * .05, s * 3.1), c, (s * 32, 0, 0))
        brick(m, (3.21, 2.2, .5), (i * 3.2, 7.6, s * 6.2 + i % 2 * .05), c, (s * -8, 0, 0))
        if i % 2 or s < 0:
            m.spike((i * 3.2, 7, s * 6.1), (i * 3.2, 5, s * 6.3), 3, .5, GOLD if i % 2 else SEA, belly=.05)
m.box((5.2, 1.6, 2.6), (2.6, .9, 2.6), WOOD, bev=.2)
m.gem((1.4, 1.9, 1.4), (1, 2.6, 2.6), GOLD, sides=6)
m.gem((1.1, 1.2, 1.1), (2.8, 2.3, 2.6), GLOW, sides=5)
block(m, (3, 1.1, 2.8), (-3.8, .8, .6), GOLD, (0, 20, 0), bev=.3)
for k in range(2):
    m.gem((2.3, 3.2, 2.3), (6 + k * .6, 1.5, -2 - k * 2.5), (CLAY, SEA)[k], sides=5)
block(m, (1.3, 1.8, 1.3), (0, 10, 0), SUN, bev=.3)
for k in range(3):
    block(m, (.8, .7, 3.8), (-2, .3, -8.6), DARKWOOD, (0, k * 60, 0), bev=.15)
for k in range(6):
    brick(m, (1.3, 1.1, 1.1), (-2 + math.sin(k * 1.05) * 2.4, -.1, -8.6 + math.cos(k * 1.05) * 2.4), STONE, (9, k * 50, 0))

# ---- dig with a golden coffin, tripod 13 high
m = Model("desert_dig", 55)
block(m, (17, .3, 14), (0, .05, 0), CLAY, bev=.1)
block(m, (12.6, .3, 9.4), (0, .14, 0), INK, bev=.08)
for s in (-1, 1):
    block(m, (14, 1.2, 1), (0, .5, s * 5), WOOD, bev=.15)
    brick(m, (1, 1.3, 9.4), (s * 6.6, .5, 0), WOOD)
with m.push((0, 1.4, .4), (0, 7, 0)):
    m.box((10, 2.5, 4.4), (0, 0, 0), GOLD, bev=.5)
    block(m, (8.8, .5, 3.2), (0, 1.15, 0), INK, bev=.1)
    block(m, (7, .7, 1.9), (.2, 1.2, -.3), GLOW, bev=.2)
    for k in range(4):
        brick(m, (.9, 1.6, .3), (-3.4 + k * 2.3, 0, -2.2), (LAPIS, RED)[k % 2])
    with m.push((.4, 2.1, 1.6), (24, 5, 0)):
        m.box((10.4, 1.3, 4.6), (0, 0, 0), LAPIS, bev=.45)
        block(m, (3.4, 1.4, 3.8), (-3.4, .9, 0), GOLD, top=.85)
        block(m, (2, 1.2, 2.2), (-3.4, 1.6, 0), PALE, bev=.25)
        for s in (-1, 1):
            brick(m, (.5, .3, .6), (-3.7, 2.2, s * .55), INK)
        for k in range(3):
            brick(m, (.9, 1.7, 4.9), (-.6 + k * 2, 0, 0), (GOLD, SEA)[k % 2])
for k in range(3):
    a = Matrix.Rotation(k * 2.1 + .5, 4, "Y") @ V((0, 0, -7.4))
    m.beam((1 + a.x, 0, a.z), (1 - a.x * .06, 14, -a.z * .06), .8, color=(WOOD, DARKWOOD)[k % 2], end=.8, edges=False)
m.drum(1.2, .8, (1, 12, 0), GOLD, (90, 0, 0), sides=8, bev=.1)
brick(m, (.3, 8, .3), (1, 8, .5), "e0c088", (7, 0, 0))
m.spike((1, 5, 1), (1, 3.6, .2), .7, color=BRONZE)
for x, y, z, w, a in ((-8.4, 1.5, -4.6, 3, 23), (-8, 4.1, -4.4, 2.2, 52)):
    with m.push((x, y, z), (0, a, 0)):
        brick(m, (w, w, w), (0, 0, 0), WOOD)
        for s in (-1, 1):
            brick(m, (w * 1.06, w * .18, w * 1.06), (0, s * w * .36, 0), DARKWOOD)
m.rock((7.6, 3, 6.4), (8.8, -.2, 4.6), SAND, (0, 20, 0), top=.35, edges=False, bev=.5)
m.beam((8.3, 1.6, 4.2), (9.8, 7, 3.1), .45, color=WOOD, edges=False)
block(m, (1.7, 2.2, .4), (8, 1.9, 4.3), NIGHT, (12, 0, -16), bev=.1)
m.gem((1.6, 1.9, 1.6), (6.6, .8, -6.4), SEA, (0, 0, 60), sides=6)

m = Model("desert_well", 57)                        # 11 high
m.drum(4, 2, (0, .95, 0), STONE, sides=7, bev=0)
m.ring(3.6, 1.6, 1.1, (0, 2.5, 0), CLAY, (0, 20, 0), sides=7, color2=RED)
m.drum(2.9, .4, (0, 2.3, 0), GLOW, sides=7, bev=0)
for s in (-1, 1):
    block(m, (1, 7.4, 1), (s * 3.6, 6, 0), WOOD, bev=.2)
    for k in range(3):
        brick(m, (3.36, .7, 5), (-3.4 + k * 3.4, 10.2, s * 1.9), (LAPIS, CREAM, LAPIS)[k], (s * 35, 0, 0))
    m.gem((1.3, 1.5, 1.3), (s * 5.4, 11.7, 0), GOLD, sides=6)
m.beam((-5.2, 11.6, 0), (5.2, 11.6, 0), .7, color=DARKWOOD, edges=False)
m.beam((-4.6, 8, 0), (4.6, 8, 0), .9, color=DARKWOOD, edges=False)
block(m, (.5, 2, .5), (5, 7.2, 0), BRONZE, bev=.1)
brick(m, (.25, 3, .25), (.6, 6.6, 0), "e0c088")
m.drum(.8, 1.7, (.6, 4.4, 0), GOLD, sides=7, top=1.3, bev=0)
for k in range(3):
    m.spike((-4.4 + k * .5, 0, -3.3), (-5.4 + k * .9, 3 + k % 2 * 1.6, -4), .7, .35, (LEAF, LIME)[k % 2])

m = Model("desert_hoodoo", 59)                      # balanced rocks, 32 high
y = 0
for i, (w, h, x, z, c) in enumerate(((12.4, 6, 0, 0, RED), (8.8, 4.4, .6, .8, PALE), (8.2, 4.2, 0, 0, CLAY), (6.2, 4.4, -.6, .8, STONE), (5.8, 4.2, 0, 0, RED), (7.8, 4.6, .4, .8, PALE))):
    m.box((w, h + .5, w * .92), (x, y + h / 2, z), c, (0, i * 31, 0), top=.9, bev=.9, wild=.05, edges=False)
    y += h
m.box((13.4, 2.4, 11.4), (.6, y + .9, 0), CLAY, (3, 20, 5), bev=.7, wild=.05)
m.box((12.4, 2.6, 10.6), (.7, y + 3.2, 0), RED, (3, 26, 5), bev=1, wild=.05, top=.8)
m.rock((5, 3, 4.6), (1.6, y + 4, 0), PALE, (6, 50, 8), edges=False)
m.spike((-3, 13.6, -3.6), (-4.4, 17, -6), 1.3, .5, LEAF)
m.spike((-2.6, 13.6, -3.6), (-2, 16.4, -6.4), 1.3, .5, LIME)

# ---- green places
m = Model("desert_palm", 61)                        # 20 high, leans towards -z
trunk = lambda k: (0, 20 * k, -5.6 * k * k)
for i in range(5):
    a, b = trunk(i / 5), trunk((i + 1) / 5)
    m.beam(a, b, 1.5 - i * .1, color=(WOOD, "8a5834")[i % 2], end=1.32, edges=False, bev=.15)
for i in range(6):
    a = i * 60 + 12
    k = i % 3 * .6
    at = lambda d, y: tuple(p + q for p, q in zip(trunk(1), polar(a, d, y)))
    m.spike(at(.2, 0), at(5.4, 2.6 - k), 2.9, .7, (LEAF, "3c8a48", LIME)[i % 3], belly=.75, roll=a)
    m.spike(at(4.4, 2.4 - k), at(10.4, -2.6 - k), 2.9, .6, ("5cae4c", LEAF, "aed458")[i % 3], belly=.2, foot=.9, roll=a)
for i in range(2):
    m.gem((1.7, 1.7, 1.7), tuple(p + q for p, q in zip(trunk(1), polar(i * 120, 1, -1))), (CLAY, GOLD)[i % 2], sides=5)

m = Model("desert_oasis", 63)                       # stones, reeds and lotus around the water; radius 30, water up to 16
for i in range(1, 11):
    a = -math.degrees(i * 2.4) + 180                # as the parts of the server stand
    x, y, z = polar(a, 17.4)
    if i % 3 == 0:
        m.rock((4.6, 3.4, 4), (x, -.5, z), CLAY, (0, i * 30, 6), edges=False)
    else:
        for k in range(2):
            m.spike((x + k * .7 - .7, 0, z), (x + k * 1.5 - 1.5, 4.2 + (i + k) % 3 * 1.3, z + .4), .8, .4, (LEAF, LIME, "3c8a48")[(i + k) % 3])
        brick(m, (.8, 1.9, .8), (x + .2, 5.4, z + .3), WOOD)
for i in range(3):
    x, _, z = polar(i * 125 + 20, 9 + i % 2 * 3)
    m.drum(1.9, .22, (x, .62, z), ("3c8a48", LEAF)[i % 2], sides=7, bev=0)
    if i % 2 == 0:
        for k in range(4):
            m.spike((x, .6, z), tuple(p + q for p, q in zip((x, .6, z), polar(k * 90, 1.4, 1.5))), 1, .5, ("ff9cc8", CREAM)[k % 2], roll=k * 90)
        m.gem((.8, .9, .8), (x, 1.3, z), GOLD, sides=5)

m = Model("desert_cactus", 65)                      # 10 high, with blossoms
GREEN, FRESH = "4a9a5c", "78c070"
m.box((2.2, 9.4, 2.2), (0, 4.5, 0), GREEN, bev=.55, top=.86)
for s, y, h in ((-1, 3.6, 4.6), (1, 5, 3.6)):
    m.beam((0, y, 0), (s * 2.9, y + .5, 0), 1.5, color=GREEN, edges=False)
    block(m, (1.6, h, 1.6), (s * 2.7, y + h / 2, 0), FRESH, bev=.4)
    block(m, (1, .7, 1), (s * 2.7, y + h + .2, 0), "ff7cb0")
for k in range(0, 4, 2):
    with m.push((0, 0, 0), (0, k * 90, 0)):
        brick(m, (.4, 7.6, .3), (0, 4.5, -1.05), FRESH)
for k in range(5):
    m.spike((0, 9, 0), polar(k * 72, 1.3, 10.4), 1, .5, ("ff7cb0", "ffd070")[k % 2], roll=k * 72)
m.rock((2.4, 1, 2), (1.5, -.2, -1.3), STONE, edges=False)

# ---- loose things
m = Model("desert_rock", 67)                        # 6 wide, layers like in the canyon
m.rock((5.8, 1.9, 5), (0, -.5, 0), CLAY, (0, 10, 0), top=.95, edges=False, bev=.5)
m.rock((5.2, 1.7, 4.4), (.2, 1.3, 0), PALE, (0, 16, 2), top=.94, edges=False, bev=.45)
m.rock((4.2, 1.5, 3.6), (-.3, 2.8, .2), RED, (0, 4, 4), top=.8, edges=False, bev=.45)
m.rock((2.6, 1.8, 2.4), (3.2, -.3, -1.4), STONE, (0, 40, 0), edges=False)

m = Model("desert_vase", 69)                        # 3 wide, 4 high
m.drum(.9, 1.4, (0, .7, 0), CLAY, sides=6, top=1.65, bev=0)
m.drum(1.56, .7, (0, 1.7, 0), LAPIS, sides=6, bev=0)
m.drum(1.45, 1, (0, 2.5, 0), CLAY, sides=6, top=.5, bev=0)
m.drum(.7, .9, (0, 3.3, 0), GOLD, sides=6, top=1.4, bev=0)
for s in (-1, 1):
    brick(m, (.3, 1.3, .4), (s * 1.15, 2.9, 0), BRONZE, (0, 0, s * 32))

m = Model("desert_ripple", 71, jitter=.05)          # low wave of sand, 18 long
for k, (x, z, w, h, a) in enumerate(((-6, .8, 7, .5, 14), (0, 0, 7.4, .8, 0), (6, .9, 7, .5, -14))):
    m.solid([(x - w / 2, -.1, z - 1.7 + (k == 0) * .8), (x + w / 2, -.1, z - 1.7 + (k == 2) * .8), (x + w / 2, -.1, z + 1.5), (x - w / 2, -.1, z + 1.5),
             (x - w / 2 * (k != 0) - (k == 0) * w * .3, h, z + .5), (x + w / 2 * (k != 2) + (k == 2) * w * .3, h, z + .5)],
            [(0, 1, 5, 4), (2, 3, 4, 5), (1, 2, 5), (3, 0, 4), (0, 3, 2, 1)], ("f6d090", "f8d89c", "f2ca86")[k])

# ---- new: a mummy steps out of its coffin, 28 high
m = Model("desert_mummy", 73)
WRAP, WRAP2, GAP = "f0e2c0", "d8c294", "8c7454"
block(m, (22, 2, 20), (0, .9, 0), CLAY, bev=.5)
block(m, (18, 1.4, 16), (0, 2.5, 1), PALE, bev=.4)
with m.push((0, 3, 5), (7, 0, 0)):                  # the coffin stands, open to the front
    m.plate([(-5, 0), (5, 0), (7.4, 17), (5.4, 24.6), (-5.4, 24.6), (-7.4, 17)], 1.6, (0, 0, 3), LAPIS)
    m.plate([(-4.2, .8), (4.2, .8), (6.2, 17), (4.6, 23.6), (-4.6, 23.6), (-6.2, 17)], .8, (0, 0, 2), INK)
    for s in (-1, 1):
        m.beam((s * 5.2, 0, .4), (s * 7.4, 17.2, .4), 1.7, 5.4, GOLD, edges=False)
        m.beam((s * 7.4, 16.8, .4), (s * 5.2, 25, .4), 1.7, 5.4, LAPIS, edges=False)
        for k in range(3):
            block(m, (2, 1.5, 5.8), (s * (5.8 + k * .64), 3.6 + k * 5, .4), (RED, SEA)[k % 2], (0, 0, s * -7), bev=.2)
    block(m, (12.4, 2, 5.6), (0, 25, .4), GOLD, bev=.5)
    m.drum(2.6, 1.4, (0, 27.6, .4), SUN, (90, 0, 0), sides=8, bev=.3)
    for s in (-1, 1):
        m.spike((s * 1.8, 25.8, .4), (s * 4.6, 30, .4), 1.6, 1.2, GOLD)
for k in range(4):                                  # body, band by band
    block(m, (8.2 + k * .5 - (k == 1) * .5, 2.9, 5 + k % 2 * .5), ((k % 2) * .3, 11.6 + k * 2.4, -.6 - k * .2), (WRAP, WRAP2)[k % 2], (0, 0, 4 - k % 2 * 9), bev=.4)
m.box((6.8, 6, 6.2), (.3, 24, -1.6), WRAP, (0, 0, 6), bev=1.1)
block(m, (7.1, 1.5, 6.6), (.3, 26, -1.6), WRAP2, (0, 0, -7), bev=.25)
block(m, (7.1, 1.4, 6.6), (.4, 22.2, -1.6), WRAP2, (0, 0, 12), bev=.25)
block(m, (5.6, 1.9, .9), (.3, 24.1, -4.5), INK, (0, 0, 4), bev=.3)
for s in (-1, 1):
    block(m, (1.5, 1.2, .8), (.3 + s * 1.4, 24.1 + s * .1, -4.9), GLOW, (0, 0, 4), bev=.3)
    for k in range(3):                              # arms stretched to the front
        block(m, (2.6 - k * .2, 2.8 - k * .2, 3.4), (s * (5.4 - k * .3), 19 + k * .5 + s * .6, -2.6 - k * 3), (WRAP2, WRAP, WRAP2)[k], (-9, 0, s * (k * 20 - 20)), bev=.35)
    for k in range(3):
        m.spike((s * (4.7 + (k - 1) * .8), 20 + s * .6, -10), (s * (4.7 + (k - 1) * 1.2), 19.2 + s * .6 + (k == 1) * .6, -12.6), 1, color=WRAP, belly=.1)
for s, z, l in ((-1, -3.4, 0), (1, .6, 0)):         # one foot is already outside
    for k in range(3):
        block(m, (3.2, 2.8, 3.3), (s * 2.1, 9.3 - k * 2.5, -.4 + (z + .4) * (k + 1) / 3), (WRAP, WRAP2)[k % 2], (0, 0, 8 - k * 9), bev=.35)
    block(m, (3.2, 1.7, 5), (s * 2.1, 3.9, z - 1.1), WRAP, bev=.45)
for x, y, z, tx, ty, tz in ((4.6, 20.2, -8.4, 5.6, 13, -8), (-5, 18.6, -6, -6.2, 12.6, -5), (2, 14, -3.4, 3.4, 7.6, -5.4), (-3, 25, 1, -5.4, 17, 2)):
    m.spike((x, y, z), (tx, ty, tz), 1.3, .35, WRAP2, belly=.5)               # loose ends
with m.push((-11.4, 4.6, -2), (0, 24, 62)):         # the lid
    m.plate([(-3.6, -9), (3.6, -9), (5, 3), (3.6, 9), (-3.6, 9), (-5, 3)], 1.5, (0, 0, 0), GOLD, (0, 90, 0), bev=.3)
with m.push((12, 2, -6)):                           # jars
    for k in range(3):
        m.drum(1.2, 2.8, (k * .9 - 2, 1.2, k * 2.6 - 1), (PALE, SEA, CLAY)[k], sides=6, top=1.15, bev=0)
        block(m, (1.5, 1.6, 1.6), (k * .9 - 2, 3.2, k * 2.6 - 1), (INK, GOLD, NIGHT)[k], top=.8)

# ---- new: ship of the sun, stranded on the dunes. 44 long, its side looks along -z, deck at 7
m = Model("desert_sunboat", 75)
HULL = (WOOD, "b87a46", DARKWOOD)
prof = [(-23, 15, 2), (-19, 10.5, 4.4), (-13, 7.4, 7.8), (-6, 6.4, 10), (6, 6.4, 10), (13, 7.4, 7.8), (19, 10.5, 4.4), (23, 15, 2)]
for i in range(7):
    a, b = prof[i], prof[i + 1]
    for k in range(2):                              # planks
        hi, lo = 1 - k * .5, 1 - (k + 1) * .5
        fa, fb = [max(0, (abs(p[0]) - 13) * .62) for p in (a, b)]
        def rib(p, f, share, grow):
            y = f + (p[1] - f) * share
            w = p[2] / 2 * (.55 + .45 * share) + grow
            return [(p[0], y, -w), (p[0], y, w)]
        g = .18 if k % 2 == 0 else 0
        A, B, D, E = rib(a, fa, hi, g), rib(b, fb, hi, g), rib(b, fb, lo, g), rib(a, fa, lo, g)
        m.solid([A[0], A[1], B[1], B[0], E[0], E[1], D[1], D[0]], [(0, 1, 2, 3), (4, 7, 6, 5), (0, 3, 7, 4), (1, 5, 6, 2), (0, 4, 5, 1), (3, 2, 6, 7)], HULL[(k + (i % 2) * (k == 1)) % 3])
    for s in (-1, 1):
        d = V((b[0] - a[0], b[1] - a[1], s * (b[2] - a[2]) / 2))
        with m.push((a[0], a[1] + .5, s * a[2] / 2), along(d)):
            brick(m, (1, d.length + .3, 1.1), (0, d.length / 2, 0), GOLD)
m.chain(GOLD, [(-22, 13.6, 0, 2.6), (-25, 18, 0, 2.5), (-24.4, 23, 0, 2.2), (-21, 25.4, 0, 1.8)], BRONZE)
for k in range(5):                                  # lotus at the bow
    m.spike((-21.4, 25.2, 0), (-16.6 + abs(k - 2) * .7, 24.4 + (k - 2) * 1.7, 0), 1.8, 1.4, (SEA, LAPIS)[k % 2], belly=.5)
m.chain(GOLD, [(22, 13.6, 0, 2.6), (25.6, 18.4, 0, 2.4), (25, 24, 0, 2), (21, 26, 0, 1.6), (18.6, 23.4, 0, 0)], BRONZE)
sign(m, "eye", (-13.6, 6, -3.9), 4.4, CREAM, (0, -18, 0), .6)
block(m, (.9, .9, .9), (-13.4, 6.2, -4.2), LAPIS, (0, -18, 0), bev=.1)
block(m, (10, 1, 7.6), (3, 7, 0), CLAY, bev=.2)     # cabin
m.box((8.4, 5.4, 6.2), (3, 10, 0), PALE, bev=.5)
block(m, (2.6, 4, 1), (3, 9.6, -3), INK, bev=.15)
for s in (-1, 1):
    brick(m, (1.6, 2.4, .5), (3 + s * 2.8, 10.4, -3.1), (LAPIS, RED)[s > 0])
    for z in (-1, 1):
        block(m, (.9, 6.4, .9), (3 + s * 5, 10, z * 3.6), LAPIS, bev=.15)
block(m, (12.4, 1.3, 9), (3, 13.6, 0), RED, top=(1.06, 1.1), bev=.3)
for k in range(3):
    brick(m, (2, .3, 9.4), (-1 + k * 4, 14.4, 0), GOLD)
m.drum(4.6, 1.8, (3, 19, 0), GOLD, (90, 0, 0), sides=10, bev=.4)              # the sun it carries
m.drum(3.5, 2.4, (3, 19, 0), SUN, (90, 0, 0), sides=10, bev=.4)
for s in (-1, 1):
    m.chain(BRONZE, [(3 + s * 1.5, 14, 0, 1.4), (3 + s * 5.4, 16.6, 0, 1.3), (3 + s * 6.4, 22, 0, 0)], edges=False)
block(m, (1, 15, 1), (-7.6, 13, 0), DARKWOOD, bev=.2)  # mast with what is left of the sail
m.beam((-7.6, 19.4, -5.6), (-7.6, 19.4, 5.6), .7, color=WOOD, edges=False)
for k, h in enumerate((6, 8.4, 4.6, 7)):
    m.box((.35, h, 2.6), (-7.9, 19 - h / 2, -4.1 + k * 2.7), (CREAM, RED)[k % 2], edges=False, bev=.08)
for k in range(5):                                  # oars stuck in the sand
    x = -7 + k * 4.4
    if k != 1:
        m.beam((x, 7.4, -4.6), (x - 2, .8, -10.4), .5, color=WOOD, edges=False)
        m.spike((x - 1.5, 2.4, -9), (x - 2.5, -.8, -11.8), 1.8, .5, (SEA, GOLD)[k % 2], belly=.6)
m.beam((-4.6, .1, -16), (-4.6, 7, -4.4), 4, .6, "b87a46", edges=False)  # way up
for k in range(4):
    brick(m, (3.6, .5, .5), (-4.6, 1.3 + k * 1.6, -14.5 + k * 2.65), DARKWOOD)
for a, d, w, h in ((200, 7, 15, 3), (165, 9, 14, 2.4), (270, 14, 11, 3), (325, 11, 9, 2)):
    m.rock((w, h, 7), polar(a, d, -.5), (SAND, PALE)[a % 2], (0, a * 2 % 30 - 15, 0), top=.45, edges=False, bev=.6)

# ---- new: the golden cobra on its treasure, 33 high
m = Model("desert_cobra", 77)
SKIN, BELLY = "3a9c8c", "f2d08a"
m.ring(9, 5, 4.6, (0, 1.9, 1), SKIN, sides=9, color2="2c7c78", bev=1.1)
m.ring(6.6, 4.4, 4, (.6, 5.8, 2), "46ac98", (4, 15, 3), sides=8, color2=SKIN, bev=1)
for k in range(10):
    a = (k + .5) * 36
    x, _, z = polar(a, 9)
    if k % 2 == 0:
        block(m, (2.6, .8, 2.6), (x, 4.2, z + 1), GOLD, (0, 45 - a, 0), bev=.2)
m.chain(SKIN, [(0, 6, 7, 5), (0, 11, 7.6, 5.4), (0, 16, 5.4, 5.6), (0, 21.6, 2.4, 5.4), (0, 27, 0, 4.6)], "2c7c78", edges=False)
for s in (-1, 1):                                   # hood
    m.plate([(0, 11), (s * 5, 13.6), (s * 9.4, 19), (s * 9, 24), (s * 5.4, 28.4), (0, 29.6)], 1.8, (0, 0, 2.4), SKIN, (-16, s * 9, 0))
    m.plate([(s * 1.6, 14), (s * 4.8, 15.6), (s * 7.4, 19.6), (s * 7, 23.2), (s * 4.4, 26), (s * 1.6, 26.4)], 1, (0, 0, .9), GOLD, (-16, s * 9, 0))
    m.plate([(s * 2.6, 17.6), (s * 5, 18.4), (s * 6, 20.8), (s * 5, 23), (s * 2.6, 23.6)], .8, (0, 0, .2), LAPIS, (-16, s * 9, 0))
    block(m, (1.5, 2.6, .7), (s * 4, 20.4, -5.2), GLOW, (-16, s * 9, 0), bev=.2)
for k in range(6):
    block(m, (5 - abs(k - 2) * .3, 2.3, 1.4), (0, 11.4 + k * 2.8, 4.1 - k * 1.25), (BELLY, GOLD)[k % 2], (-24, 0, 0), bev=.35)
with m.push((0, 29, -2.6), (8, 0, 0)):              # head
    m.box((7.6, 4.4, 8.4), (0, 1, 0), SKIN, bev=1.2, top=.84)
    m.box((5.8, 2.8, 5), (0, .6, -5.4), "46ac98", bev=.8, top=.86)
    m.box((5.4, 1.3, 7.6), (0, -2.9, -3), BELLY, (16, 0, 0), bev=.35)
    block(m, (4, .8, 6), (0, -1.6, -2.8), "b0304c", (8, 0, 0), bev=.2)
    for s in (-1, 1):
        block(m, (1.2, 1.7, 2.2), (s * 3.5, 1.6, -2.6), GLOW, (0, s * -12, s * 16), bev=.3)
        block(m, (1.8, 1, 3.6), (s * 3.4, 3, -2.4), GOLD, (6, 0, s * 18), bev=.25)
        m.spike((s * 1.9, -.4, -7), (s * 1.9, -4.2, -6.6), 1.1, color=CREAM, belly=.1)
        m.spike((s * .2, -2, -6.4), (s * 1.3, -2.6, -11.6), .7, .4, "e0405c")
    m.drum(2.4, 1.2, (0, 5.6, .4), GOLD, (90, 0, 0), sides=8, bev=.25)
    m.drum(1.6, 1.6, (0, 5.6, .3), RED, (90, 0, 0), sides=8, bev=.25)
for k in range(6):                                  # treasure
    x, _, z = polar(k * 62 + 160, 12.4 + k % 3 * 1.1)
    if k % 3 == 0:
        m.gem((2, 2, 2), (x, .8, z), (RED, SEA, LAPIS)[k // 3], (20, k * 30, 10), sides=6)
    else:
        m.drum(1.3, .5, (x, .2 + k % 2 * .2, z), GOLD, (k % 2 * 14, k * 40, 0), sides=7, bev=0)
m.chain(SKIN, [(9, 2, 4, 3.2), (13, 1.4, 6.4, 2.6), (15.6, 1.2, 3, 1.8), (14.6, 1.2, -1.4, 0)], "2c7c78", GOLD, edges=False)

# ---- four kings in the canyon wall: 98 wide, 72 high, wall at z = 6
m = Model("desert_kings", 79, open_back=True, reach=14)


def king(x, broken):
    with m.push((x, 4, 2)):
        block(m, (12, 15, 9), (0, 7.5, 2), CLAY, bev=.9)
        block(m, (10.6, 14, 8), (0, 22, 3), STONE, bev=1.4, top=(1.14, 1))
        block(m, (14, 5.4, 8.4), (0, 30, 2.8), PALE, bev=1.4)
        block(m, (10, 2, 1.4), (0, 31, -1.6), GOLD, bev=.35)
        block(m, (10.4, 3.4, 9.6), (0, 15.4, -1.4), GOLD, bev=.5)
        block(m, (3.2, 9, 1), (0, 10.4, -6), LAPIS, bev=.25)
        for s in (-1, 1):
            block(m, (4.4, 14, 5), (s * 2.9, 7, -5), STONE, bev=.8)
            brick(m, (4.6, 2.2, 8), (s * 2.9, 1.1, -6.2), PALE)
            block(m, (3.5, 12, 4), (s * 6.4, 24.4, 2.4), STONE, bev=.7)
            block(m, (3.4, 3.4, 11), (s * 5.3, 18, -1.4), PALE, bev=.6)
        if not broken:
            pharaoh(m, (0, 33.6, 1.8), .72, rich=False, crown=(RED, CREAM)[abs(x) == 31])


m.box((92, 66, 24), (0, 30, 18), DEEP, bev=1.5, edges=False)
block(m, (99, 5.4, 28), (0, 65, 17), PALE, top=(1.03, 1.1), bev=1)
block(m, (94, 2, 26), (0, 61.4, 17), LAPIS, bev=.4)
block(m, (90, 4.2, 14), (0, 2, 2), CLAY, bev=.6)
for k in range(-3, 4):
    block(m, (6.6, 5, 5), (k * 13, 70, 8), (GOLD, STONE)[k % 2], top=.8, bev=.7)
for k in (-4.6, -2.3, 2.3, 4.6):
    brick(m, (5, 57, 4), (k * 10, 32, 6.4), RED)
block(m, (15, 30, 3), (0, 18, 5.4), PALE, top=(.88, 1), bev=.6)
block(m, (10, 24, 3), (0, 15.6, 4.6), INK, top=(.88, 1), bev=.3)
m.plate([(-3, -10), (3, -10), (2.4, 9), (0, 11), (-2.4, 9)], 1, (0, 15, 3), GLOW)
block(m, (19, 3.4, 5), (0, 34.6, 5), LAPIS, top=(1.1, 1.2), bev=.5)
wings(m, (0, 47.4, 4.6), 11.6, 2, deep=1.4)
m.drum(4.6, 2.6, (0, 46, 4.4), GOLD, (90, 0, 0), sides=10, bev=.5)
m.drum(3.3, 3.2, (0, 46, 4.2), SUN, (90, 0, 0), sides=10, bev=.5)
for k, x in enumerate((-31, -15, 15, 31)):
    king(x, k == 2)
with m.push((9, 5, -7), (17, 34, 28)):
    block(m, (6.8, 8, 6.6), (0, 0, 0), PALE, bev=1)
    block(m, (9, 5, 7.6), (0, 2.6, 1), LAPIS, bev=1)
    for s in (-1, 1):
        block(m, (1.8, .9, .6), (s * 1.6, .2, -3.4), INK, bev=.1)

# ---- the colossal pyramid: 252 wide, steps of 12. The model looks along -z, its middle is the origin.
m = Model("desert_colossus", 81, open_back=True, reach=18, ao=.8)
half = lambda l: 126 * (1 - (l - 1) / 15.2)
r = m.rng
for l in range(1, 15):
    h, y = half(l), (l - 1) * 12
    c = CLAY if l % 4 == 0 else (STONE, SAND, PALE)[l % 3]
    block(m, (h * 2, 12, h * 2), (0, y + 6, 0), c, bev=.3)
    glows = l % 4 == 3
    block(m, (h * 2 + 2, 1.6 if glows else 2.6, h * 2 + 2), (0, y + 10.4, 0), GLOW if glows else (PALE, CLAY)[l % 4 == 1], bev=.5)
    for k in range(2 if l < 12 else 1):             # stones that stand out
        x = r.uniform(.24, .9) * h * (-1 if k % 2 else 1)
        w = r.uniform(.7, 1.2)
        block(m, (17 * w, 6.4, 5), (x, y + 3.6 + k % 2 * 2, -h + 1.4), (CLAY, PALE, RED, STONE)[(l + k) % 4], bev=.9)
    if l < 11 and l % 2:
        for s in (-1, 1):
            block(m, (5, 6.4, 18), (s * (h - 1.4), y + 4.6, -h * r.uniform(.2, .7)), (RED, PALE, STONE)[l % 3], bev=.9)
    for s in (-1, 1):                               # golden corners
        if l % 2 == 1 and l < 14:
            block(m, (6, 12.6, 6), (s * (h - 1.6), y + 6.3, -h + 1.6), GOLD, top=.8, bev=1)
with m.push((0, 96, -64)):                          # the winged eye, as wide as a street
    for s in (-1, 1):
        for k in range(4):
            long = 60 - k * 9
            with m.push((0, 27 - k * 6, 2 + k * .8), (0, 0, s * (7 - k * 5))):
                m.plate([(s * 14, 3.4), (s * long, 4.6), (s * (long - 5), -2.4), (s * 14, -3)], 4, (0, 0, 0), (GOLD, LAPIS, SEA, BRONZE)[k])
    m.drum(20, 6, (0, 19, 2), GOLD, (90, 0, 0), sides=12, bev=1.4)
    m.drum(16.4, 8, (0, 19, 2), LAPIS, (90, 0, 0), sides=12, bev=1)
    m.plate([(-14, 20), (-6, 27), (6, 27), (14, 20.6), (6, 13.4), (-6, 13.4)], 4, (0, 0, -3), CREAM)
    m.drum(5.2, 4, (0, 20.2, -4.4), GLOW, (90, 0, 0), sides=8, bev=.8)
    m.drum(2.4, 4, (0, 20.2, -5.6), INK, (90, 0, 0), sides=6, bev=0)
    brick(m, (28, 2.6, 5), (0, 30, -3.2), INK, (0, 0, -3))
    block(m, (16, 4, 10), (0, 1.6, 2), CLAY, bev=.8)

# ---- stairs: start at z = 0 and climb to (36, 54.6), 34 wide
m = Model("desert_stairs", 83, jitter=.03)
RUN, RISE = 54.6, 36
m.solid([(s * 17, y, z) for s in (1, -1) for y, z in ((-.6, 0), (-.6, RUN), (RISE - .6, RUN))], [(0, 1, 2), (3, 5, 4), (0, 2, 5, 3), (1, 4, 5, 2), (0, 3, 4, 1)], CLAY)
for i in range(18):
    k = (i + .5) / 18
    brick(m, (32.4, 2.8, RUN / 18), (0, RISE * k - .7, RUN * k), (PALE, STONE)[i % 2])
    if i % 2 == 0:
        brick(m, (9, 2.2, RUN / 18 - .4), (0, RISE * k - .1, RUN * k - .3), GOLD if i % 6 == 0 else RED)
for s in (-1, 1):
    for i in range(4):
        a, b = i / 4, (i + 1) / 4
        m.beam((s * 18.5, RISE * a, RUN * a), (s * 18.5, RISE * b, RUN * b), 6, color=(CLAY, RED)[i % 2], edges=False, bev=.5)
    m.beam((s * 18.5, 3.7, 0), (s * 18.5, RISE + 3.7, RUN), 1, color=GLOW, edges=False, bev=.1)
    m.box((7.4, 8.4, 7.4), (s * 18.5, 4, 0), PALE, bev=.7)
    block(m, (8.4, 1.6, 8.4), (s * 18.5, 8.4, 0), LAPIS, top=1.06, bev=.3)
    sign(m, "eye", (s * 18.5, 4.6, -3.7), 5, LAPIS, deep=.5)
    with m.push((s * 18.5, 9.2, 0)):                # falcons
        m.box((4, 6, 5), (0, 3, .6), GOLD, (-14, 0, 0), bev=.9, top=.8)
        block(m, (3.4, 3.2, 3.6), (0, 7.2, -.8), BRONZE, bev=.7)
        m.spike((0, 7, -2.2), (0, 5.8, -4.4), 1.4, color=INK, belly=.1)
        for t in (-1, 1):
            block(m, (1, 5.4, 4.6), (t * 2.1, 3, 1.4), LAPIS, (-20, 0, 0), top=.7, bev=.25)
            brick(m, (.4, .9, .9), (t * 1.6, 7.5, -1.4), INK)

# ---- gate on top of the stairs: two towers, 46 high, looks along -z
m = Model("desert_gate", 85, open_back=True, reach=12)
for s in (-1, 1):
    for i in range(3):
        block(m, (17 - i * 1.6, 15.5, 13 - i * 1.6), (s * 19, 46 * (i + .5) / 3, 0), (STONE, PALE, STONE)[i], top=.95, bev=.8)
        if i:
            block(m, (17.4 - i * 1.6, 1.4, 13.6 - i * 1.6), (s * 19, 15.33 * i, 0), (CLAY, LAPIS)[i - 1], bev=.3)
    block(m, (15, 3, 11.4), (s * 19, 47.2, 0), LAPIS, top=(1.16, 1.2), bev=.5)
    block(m, (17.4, 1.6, 13.4), (s * 19, 49.2, 0), GOLD, bev=.4)
    for k, kind in enumerate(("bird", "ankh", "eye")):
        sign(m, kind, (s * 18, 7.4 + k * 15, (-6.5, -5.6, -4.8)[k]), 9 - k, GLOW if k != 1 else LAPIS, deep=.9)
    block(m, (1, 50, 1), (s * 27, 24, -7.6), DARKWOOD, bev=.2)                 # flags
    for k in range(3):
        block(m, (3.4, 9.6, .5), (s * 25, 41 - k * 9.4, -7.6), (RED, CREAM, RED)[k], (0, 0, s * k), bev=.1)
    m.spike((s * 25, 18, -7.6), (s * 25, 12.4, -7.6), 3.2, .5, GOLD, belly=.1)
    m.spike((s * 27, 48, -7.6), (s * 27, 53, -7.6), 1.8, color=GOLD)
    block(m, (4, 34, 6), (s * 9.6, 17, -1), RED, bev=.5)
    block(m, (4.6, 2.4, 6.6), (s * 9.6, 32.6, -1), GOLD, top=1.1, bev=.4)
    block(m, (4.6, 3, 6.6), (s * 9.6, 1.5, -1), INK, bev=.4)
block(m, (23, 7, 9), (0, 37.2, 0), PALE, bev=.7)
block(m, (24, 2, 10), (0, 41.4, 0), LAPIS, top=1.05, bev=.4)
block(m, (22, 1, 9.6), (0, 33.9, 0), RED, bev=.2)
wings(m, (0, 47.6, -3), 13.6, 3, deep=1.4)
m.drum(5, 2.4, (0, 47, -3.2), GOLD, (90, 0, 0), sides=10, bev=.5)
m.drum(3.7, 3, (0, 47, -3.4), SUN, (90, 0, 0), sides=10, bev=.4)

# ---- the tip that floats above it all: 38 wide, 28 high
m = Model("desert_tip", 87, ground=False)
block(m, (34, 2.6, 34), (0, -5.6, 0), GOLD, bev=.5)
for i, (a, b, lo, hi, c) in enumerate(((38, 28.4, 0, 7, GOLD), (27, 19, 8.2, 14, PALE), (18, 9.4, 15, 21.2, LAPIS), (9.6, .6, 21.2, 28, GOLD))):
    m.box((a, hi - lo, a), (0, (lo + hi) / 2, 0), c, top=b / a, bev=.5, edges=False)
block(m, (26, 1.6, 26), (0, 7.6, 0), GLOW, bev=.2)
block(m, (17.4, 1.4, 17.4), (0, 14.5, 0), GLOW, bev=.2)
m.box((34, 4.6, 34), (0, -1.9, 0), BRONZE, top=1.1, bev=.5, edges=False)
for k in range(4):
    with m.push((0, 0, 0), (0, k * 90, 0)):
        sign(m, "eye", (0, 3.6, -16.7), 9, LAPIS, (34, 0, 0), 1)
for k in range(12):
    brick(m, (2.4, 1.8, 13), polar(k * 30, 30, 3), (GOLD, LAPIS)[k % 3 == 0], (0, 90 - k * 30, 0))
    if k % 2:
        brick(m, (1.4, 1.2, 9), polar(k * 30, 25, 10), GLOW, (0, 90 - k * 30, 0))

# ---- table mountain on the horizon: 120 wide, 200 high
m = Model("desert_mesa", 89, open_back=True, reach=40)
for i, (w, d, h, c) in enumerate(((150, 84, 34, DEEP), (128, 70, 50, RED), (118, 62, 22, STONE), (120, 64, 54, CLAY), (112, 58, 14, PALE), (122, 66, 28, RED))):
    y = (-22, 10, 58, 78, 130, 142)[i]
    for k in range(3):
        m.box((w / 3 + 4, h + 4, d * (.86 + (i + k) % 3 * .12)), ((k - 1) * w / 3, y + h / 2, 0), c, (0, (k - 1) * -7, 0), wild=.04, top=.95, bev=4, edges=False)
m.rock((54, 30, 44), (-22, 168, 0), CLAY, top=.7, edges=False, bev=5)
m.rock((30, 176, 30), (98, -10, -6), RED, top=.62, edges=False, bev=4)
m.rock((40, 18, 38), (98, 158, -6), PALE, (0, 20, 4), top=.8, edges=False, bev=4)

# ---- small things
m = Model("desert_tuft", 91)
for i in range(6):
    a = i * 60 + 10
    m.spike((0, -.1, 0), polar(a, .7 + i % 3 * .3, 1.3 + i % 2 * .8), .5, .26, ("c8a848", "e0c468", "a8b048")[i % 3], roll=a)
m = Model("desert_pebbles", 93)
for i in range(4):
    m.rock((1.6 - i * .25, .8, 1.3), polar(i * 100, 1.1, -.12), ROCKS[i], (0, i * 33, 0), edges=False, top=.86)
m = Model("desert_barrel", 95)                      # round cactus
m.gem((2, 1.9, 2), (0, .8, 0), GREEN, sides=7)
m.gem((1.2, 1.1, 1.2), (1.3, .4, -.7), FRESH, sides=5)
for k in range(5):
    m.spike((0, 1.6, 0), polar(k * 72, .8, 2.3), .6, .3, ("ff7cb0", "ffd070")[k % 2], roll=k * 72)
for k in range(4):
    m.spike(polar(k * 90 + 45, .9, .9), polar(k * 90 + 45, 1.5, 1.2), .2, color=CREAM, sides=3)
m = Model("desert_lily", 97)                        # blue flower of the Nile
for i in range(3):
    m.spike((0, -.1, 0), polar(i * 120 + 30, 1.2, .9), .8, .3, (LEAF, LIME)[i % 2], roll=i * 120 + 30)
brick(m, (.2, 1.9, .2), (0, .9, 0), LEAF)
for i in range(5):
    m.spike((0, 1.7, 0), polar(i * 72, .9, 2.8), .6, .3, ("6c9cf0", "f4f0ff")[i % 2], roll=i * 72)
m.gem((.5, .5, .5), (0, 2.1, 0), GOLD, sides=5)
m = Model("desert_beetle", 99)                      # rolls a ball of sand
m.box((1.6, 1.1, 2), (0, .8, .8), LAPIS, bev=.3, top=.7)
block(m, (1.4, .8, .8), (0, .75, -.4), GOLD, bev=.2)
brick(m, (.16, .2, 1.6), (0, 1.36, .8), GOLD)
m.gem((2.2, 2.2, 2.2), (0, 1.1, -2), CLAY, sides=6)
for s in (-1, 1):
    for k in range(3):
        m.spike((s * .6, .7, k * .7 - .1), (s * 1.6, 0, k * 1 - .4), .3, color=INK, sides=3)

# ---- on the walls and along the ways
m = Model("desert_ledge", 101, ground=False, open_back=True)
for i in range(-2, 3):
    deep = 7.5 - abs(i) * 1.2
    block(m, (3.3, 1.3, deep), (i * 3, -.65, -deep / 2), (PALE, STONE)[i % 2], bev=.3)
    block(m, (2.2, 2.4, deep * .6), (i * 3, -2.3, -deep * .3), CLAY, top=(1, 1), bev=.3)
    m.spike((i * 3, -1.2, -deep + .2), (i * 3, -3.4, -deep + .1), 2, .3, (LAPIS, RED)[i % 2], belly=.1)
m = Model("desert_basket", 103, ground=False)       # vase with a hanging plant
for s in (-1, 1):
    m.beam((0, 0, 0), (s * 1.3, -4, 0), .22, color="e0c088", edges=False, bev=.05)
m.drum(1.3, 1.5, (0, -4.7, 0), CLAY, sides=7, top=1.15, bev=0)
m.drum(1.45, .5, (0, -4.2, 0), LAPIS, sides=7, bev=0)
m.spike((0, -5.3, 0), (0, -6.6, 0), 1.7, color=BRONZE, belly=.05)
for k in range(6):
    a = k * 60
    m.spike(polar(a, .5, -4), polar(a, 2 + k % 2 * .4, -5.6 - k % 3 * .6), .9, .3, (LEAF, LIME)[k % 2], belly=.3, roll=a)
m = Model("desert_post", 105)                       # the lantern hangs at (0, 8.1, -2)
block(m, (2.8, 1, 2.8), (0, .4, 0), CLAY, bev=.25)
block(m, (1.9, 1.2, 1.9), (0, 1.4, 0), PALE, bev=.25)
m.drum(.6, 6.4, (0, 5, 0), LAPIS, sides=6, bev=0)
for y in (2.6, 7.4):
    m.drum(.85, .5, (0, y, 0), GOLD, sides=6, bev=0)
m.drum(.7, 1.3, (0, 8.6, 0), GOLD, sides=6, top=1.6, bev=0)
m.chain(GOLD, [(0, 9, 0, .7), (0, 9.8, -1, .6), (0, 8.5, -2.2, .5)], edges=False)
block(m, (1.1, 1.1, 1.1), (0, 9.8, .1), BRONZE, top=.1, bev=.1)
m = Model("desert_lantern", 107, ground=False)      # frame around a light of 1 x 1.5 x 1 at y = -1.8
brick(m, (.2, .6, .2), (0, -.3, 0), BRONZE)
m.drum(1.1, .8, (0, -.75, 0), GOLD, sides=6, top=.3, bev=0)
m.drum(1.05, .35, (0, -2.75, 0), LAPIS, sides=6, bev=0)
for k in range(6):
    x, _, z = polar(k * 60 + 30, .9)
    brick(m, (.2, 1.7, .2), (x, -1.8, z), BRONZE)
m.spike((0, -2.8, 0), (0, -3.7, 0), .8, color=GOLD)
