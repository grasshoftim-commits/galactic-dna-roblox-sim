"""The dinosaur planet: a valley of layered sandstone full of fossils under a volcano whose lava falls
run past the skull of the king of all T-rexes; with waterfalls, a fallen star, giant mushrooms, amber and
an outpost in a dead tree. Nothing here may look like a living dinosaur: players would hunt it."""
from wild import *

BASALT, ASH = "4c3e44", "7d6a68"
RUST, CLAY, CREAM, SAND = "a9522f", "d5803f", "f0c98c", "deab66"
BONE, BONE2, OLD = "f6e9cb", "d3bd8e", "a98f66"
JADE, FERN, OLIVE, LIME = "1c7462", "36914a", "7c9c36", "b6d24c"
BARK, BARK2, WOOD, HIDE = "8a5a3a", "5a3c30", "b98450", "a4643c"
HOLE, TAR, RED = "2b2026", "241f30", "c8402e"
AMBER, LAVA, CYAN = "ffc46a*", "ff9450*", "92eef0*"
GOLD = "f0a032"
MAGMA, HOT = "ff5a1e*", "ffc24a*"                   # broad streams and their bright middle
NIGHT, NIGHT2, NIGHT3 = "3a2c3c", "52394a", "6e4444"  # rock of the volcano
WATER, DEEP, FOAM = "4cc4d2", "2590b4", "eafcfa"


def bone(m, a, b, wide, color=BONE, knobs=True):
    """Long bone with two thick ends."""
    a, b = V(a), V(b)
    d = (b - a).normalized()
    gap = d * wide * (.71 if knobs else 0)          # the ends of the shaft must not hide in the knobs, or it gets dark
    m.beam(a + gap, b - gap, wide, color=color, edges=None)
    if knobs:
        for p, s in ((a, 1), (b, -1)):
            m.beam(p - d * wide * .5 * s, p + d * wide * .7 * s, wide * 1.7, color=color, edges=False, bev=wide * .3)


def egg(m, at, high, color, spots, rot=(0, 0, 0), sides=7, n=4):
    """Egg that stands on `at`."""
    with m.push(at, rot):
        ring = lambda y, r: [(math.cos(-i / sides * math.tau) * r * high, y * high, math.sin(-i / sides * math.tau) * r * high) for i in range(sides)]
        m.loft([ring(0, .2), ring(.24, .38), ring(.5, .38), ring(.82, .22), ring(1, .07)], color)
        for k in range(n):
            a, y = k * 137 + 20, (.34, .6, .44, .7)[k % 4]
            q = polar(a, high * (.355 if y < .5 else .3 if y < .65 else .25), high * y)
            s = high * (.17, .12, .14, .1)[k % 4]
            m.box((s, s, s * .7), q, spots, (0, -a, 45), edges=None)


def star(m, at, n, far, rise, wide, tints, turned=0, drop=.5, thick=.5):
    """Leaves that rise and hang down again around a point."""
    x, y, z = at
    for k in range(n):
        a = turned + k * 360 / n
        f = far * (.84 if k % 2 else 1)
        q = lambda d, e: (x + polar(a, d)[0], y + e, z + polar(a, d)[2])
        frond(m, [q(far * .03, 0), q(f * .45, rise), q(f, -rise * drop)], wide, tints[k % len(tints)], thick)


def stream(m, pts, color, thick=2.0):
    """Liquid that runs down: [(x, y, z, width, angle), ...]; angle: where it looks to, as in polar."""
    rings = []
    for i, (x, y, z, w, a) in enumerate(pts):
        at, side = V((x, y, z)), V(polar(a + 90, w / 2))
        d = V(pts[min(i + 1, len(pts) - 1)][:3]) - V(pts[max(i - 1, 0)][:3])
        n = d.cross(side).normalized() * thick / 2
        if n.dot(V(polar(a, 1, .6))) < 0:
            n = -n
        rings.append([at - side + n, at + side + n, at + side * .9 - n, at - side * .9 - n])
    m.loft(rings, color, 1)


def snout(m, tone=BONE, dark=BONE2, glow=None):
    """Small skull of a meat eater, 4 wide and 9 long, its jaws are open. Looks to the front."""
    m.box((4, 3.6, 4), (0, 1.2, .6), tone, edges=False, bev=.7, top=.8)
    m.box((3, 2.2, 4.6), (0, .8, -3.2), tone, edges=False, bev=.5, top=.8)
    m.box((2.8, .8, 6.4), (0, -1.6, -2), dark, (-12, 0, 0), edges=False, bev=.2)
    for s in (-1, 1):
        m.box((.6, 1.5, 1.5), (s * 1.85, 1.5, .2), HOLE, (45, 0, 0), edges=None)
        if glow:
            m.box((.7, .7, .7), (s * 1.9, 1.5, .2), glow, (45, 0, 0), edges=None)
        for k in range(3):
            m.spike((s * 1.2, -.1, -5 + k * 1.5), (s * 1.25, -1.3 + k * .2, -5.1 + k * 1.5), .7, color="fff6e0", belly=.1, sides=3)


# ---- the walls: layers of sandstone with what has been buried in them
def strata(name, seed, decor):
    m = Model(name, seed, ground=False, open_back=True, reach=7)
    r = m.rng
    for k, (y, h, color, out) in enumerate(((-.5, 5.5, BASALT, 4.4), (5, 6.4, RUST, 2.9), (11.4, 4.6, CLAY, 3.4), (16, 2.4, CREAM, 4.6),
                                            (18.4, 6.2, RUST, 2.5), (24.6, 4.6, CLAY, 3.2))):
        x = -14.0
        while x < 13.9:
            w = min(r.uniform(6.5, 12), 14 - x)
            if 14 - x - w < 4:
                w = 14 - x
            deep = out + r.uniform(-.8, .8) + 1.5
            m.box((w + .4, h + .25, deep), (x + w / 2, y + h / 2, 1.5 - deep / 2), mix(color, SAND, r.uniform(0, .22)), (r.uniform(-2, 2), r.uniform(-3, 3), 0), edges=False, bev=.5, wild=.02)
            x += w
    x = -14.0
    while x < 13.5:
        w = min(r.uniform(6, 9), 14 - x)
        deep = r.uniform(5.4, 7)
        m.box((w + .3, r.uniform(1.6, 2.4), deep), (x + w / 2, 29.6, 1 - deep / 2), r.choice([OLIVE, FERN]), (0, r.uniform(-3, 3), 0), edges=False, bev=.45)
        for q in (.25, .75):
            px, long = x + q * w, r.uniform(3, 6.5)
            frond(m, [(px, 30.2, 1.4 - deep), (px + r.uniform(-.8, .8), 30.4, -.8 - deep), (px + r.uniform(-1, 1), 30 - long, -1.3 - deep)], r.uniform(1.8, 2.6), r.choice([LIME, FERN, JADE]), .4, .6)
        x += w
    decor(m, r)


def titan_bones(m, r):
    """Skeleton of a runner, as if it still ran."""
    spine = [(-11, 9.6, -5, .8), (-7, 12.4, -5, 1.1), (-2, 13.6, -5, 1.4), (3, 13.8, -5, 1.4), (6.6, 17, -5.2, 1.2)]
    m.chain(BONE, spine, BONE2, edges=None)
    for k in range(4):
        x = -2.4 + k * 1.9
        frond(m, [(x, 13.6, -5), (x + .9, 10.6, -6.2), (x - .2, 7.6 + abs(k - 1.5) * .5, -5.2)], 1, BONE, .7, .8)
    m.box((4.6, 3.2, 2), (8.6, 18.6, -5), BONE, (0, 0, -8), edges=False, bev=.5)
    m.box((3.4, 1, 1.6), (9.4, 16.4, -5), BONE2, (0, 0, -20), edges=False, bev=.2)
    m.box((1.1, 1.1, .6), (8, 19, -6), HOLE, (0, 0, 45), edges=None)
    for k in range(3):
        m.spike((9 + k * .8, 17.4, -5.6), (9 + k * .8, 16.3, -5.6), .7, color="fff6e0", belly=.1, sides=3)
    m.chain(BONE, [(-2, 12.8, -5.4, 1.2), (-.6, 9, -6, 1), (-3.4, 6, -5.4, .9), (-1.4, 4.6, -5.8, .8)], BONE2, edges=None)
    m.chain(BONE2, [(-3.4, 12.8, -4.8, 1.1), (-6.4, 10, -5, .9), (-8.4, 6.2, -5, .8)], BONE, edges=None)


def shells(m, r):
    """Ammonite, a footprint and a lump of amber."""
    for i in range(10):
        k = .84 ** i
        a = math.radians(i * 40)
        m.box((3.9 * k, 2.9 * k, 2.2 * k), (-5 + math.sin(a) * 4 * k, 14 + math.cos(a) * 4 * k, -4.8 - .1 * i), [CREAM, BONE2][i % 2], (0, 0, -i * 40), edges=False, bev=.3 * k)
    for k in (-1, 0, 1):
        m.spike((7 + k * .8, 20, -3.6), (7 + k * 3, 25, -3.9), 1.9, 1.4, HOLE, belly=.4)
    m.box((3.2, 2.8, 1.4), (7, 19.4, -3.6), HOLE, edges=None)
    m.crystal((6, 6, -3.4), (8, 9, -7.4), 2.8, AMBER, sides=5)
    m.crystal((8, 5.6, -3.4), (10.6, 6.4, -6.6), 1.9, GOLD, sides=5)


def den(m, r):
    """Hole in the wall with a nest in it."""
    m.box((8.4, 6.6, 1.2), (-3, 9, -4), HOLE, top=.8, edges=None)
    for k, (x, y, w, h, a) in enumerate(((-7.6, 8.4, 2.4, 7.6, 8), (1.8, 8.4, 2.4, 7.4, -9), (-3, 13.2, 9.6, 2.2, 3))):
        m.box((w, h, 3.4), (x, y, -4.4), [CREAM, SAND, CREAM][k], (0, 0, a), edges=False, bev=.5)
    egg(m, (-4.6, 5, -5.6), 2.8, CREAM, JADE, (8, 0, 10), n=2)
    egg(m, (-1.8, 5, -5.8), 2.3, "9fd4cc", BONE, (0, 0, -8), n=2)
    bone(m, (6, 20, -4.6), (11, 23, -4.6), 1)
    bone(m, (6, 23.4, -4.8), (11.4, 20.4, -4.8), .9, BONE2)


strata("dino_cliff1", 11, titan_bones)
strata("dino_cliff2", 17, shells)
strata("dino_cliff3", 23, den)
step("dino_step", 6, [CREAM, CLAY, SAND, RUST], "9aa648", None, stones=13, wild=.035)
patch("dino_patch1", 25, count=9)
patch("dino_patch2", 29, count=9)

# ---- plants
m = Model("dino_palm", 31)                          # tree fern, 30 high
m.chain(BARK2, [(0, -.3, 0, 3.6), (0, 7, -1, 3.1), (0, 15, -1.8, 2.7), (0, 23, -1, 2.5), (0, 30, 0, 2.6)], BARK, edges=False)
for k in range(6):
    a = k * 137
    m.spike(polar(a, 1, 4 + k * 4), polar(a, 2.8, 6.4 + k * 4), 1.5, color=BARK, sides=3)
star(m, (0, 30, 0), 7, 17, 5.4, 4, [JADE, FERN, LIME], 0, .7, .7)
star(m, (0, 31, 0), 4, 10, 7, 3, [LIME, FERN], 30, -.4, .6)
m.gem((4.4, 3.6, 4.4), (0, 30.4, 0), GOLD, sides=6)
for k in range(3):
    m.spike(polar(k * 120, .8, 31), polar(k * 120, 2.4, 35), 1, color=RUST, sides=3)

m = Model("dino_cycad", 33)                         # 10 wide
m.drum(2.5, 4.8, (0, 2.3, 0), BARK2, sides=7, top=.8, bev=0)
for k in range(6):
    m.spike(polar(k * 60, 2, 1 + k % 2 * 1.7), polar(k * 60, 3.4, 2.4 + k % 2 * 1.7), 1.5, color=BARK, sides=3)
star(m, (0, 4.6, 0), 8, 8.6, 3, 2.3, [JADE, FERN, LIME], 0, .2)
m.spike((0, 4.4, 0), (0, 10, 0), 2.4, color=AMBER, sides=6, belly=.35)

m = Model("dino_fern", 35)                          # 2.4 to every side
star(m, (0, 0, 0), 7, 2.5, 1.5, .8, [FERN, LIME, JADE], 0, -.5, .14)

m = Model("dino_monkeytail", 37)                    # monkey puzzle tree, 66 high
for k in range(4):
    m.drum(3 - k * .36, 18, (0, 8.8 + k * 17.4, 0), [BARK2, BARK][k % 2], (0, k * 20, 0), sides=7, top=.86, bev=0)
for k in range(5):
    root(m, k * 72, 6 + k % 2 * 3, 7, 1.5, BARK2, 1.6)
for k in range(5):
    a, y = k * 130, 11 + k * 6.6
    m.spike(polar(a, 1.8, y), polar(a, 4.4, y + 3), 1.8, color=BARK, sides=3)
for t, (y, far, n) in enumerate(((42, 21, 5), (51, 17, 5), (60, 12.4, 4))):
    for k in range(n):
        a = k * 360 / n + t * 35
        m.beam(polar(a, 1, y - 3), polar(a, far * .8, y), 1.5 - t * .2, color=BARK, edges=None)
        with m.push(polar(a, far * .78, y + 1), (0, -a, 0)):
            m.box((9.4 - t, 3.6, far * .66), (0, 0, 0), [JADE, FERN][(k + t) % 2], (9, 0, 0), edges=False, bev=.9, top=.72)
            m.spike((0, .4, -far * .22), (0, 4.4, -far * .48), 3.4, 2.4, LIME, belly=.2, sides=4)
m.box((13, 4, 12), (0, 69, 0), JADE, edges=False, bev=1.2, top=.8)
m.box((8, 3, 8), (0, 72, 0), FERN, (0, 30, 0), edges=False, bev=.9, top=.7)
m.spike((0, 72.6, 0), (0, 79, 0), 4, color=LIME)

# ---- bones
m = Model("dino_remains", 41)                       # half sunk skeleton of a giant: 48 long, 18 high, head at the front
spine = [(3, 1.2, -18, 2.2), (-3.4, 2.4, -13, 2.7), (-3, 8, -8, 3.2), (-.6, 13, -3, 3.6), (0, 14.6, 3, 3.8), (0, 13, 9, 3.6), (1, 8, 14, 3), (4, 2.6, 18, 2.3), (9, .2, 22, 1.6)]
for i in range(1, len(spine)):
    a, b = V(spine[i - 1][:3]), V(spine[i][:3])
    d = (b - a).normalized() * spine[i][3] * .45
    m.beam(a + d, b - d, spine[i][3] * .6, color=OLD, edges=None)
    for t in ((0, .5) if i < 7 else (0,)):
        q, w = a.lerp(b, t), spine[i][3]
        with m.push(q, along(b - a)):
            m.box((w * 1.15, w * .8, w * 1.15), (0, 0, 0), BONE if t else BONE2, edges=False, bev=.4)
    if 3 < i < 7:
        m.spike(b + V((0, 1, 0)), b + V((0, 5.4, 1.6)), 1.5, 2.4, BONE2, belly=.1)
for k in range(5):                                  # ribs
    z = -4.4 + k * 3.5
    y = 13.4 - abs(k - 2.2) * .8
    w = 9.4 - abs(k - 1.8) * 1.2
    for s in (-1, 1):
        if (k, s) != (3, 1):                        # one is missing
            frond(m, [(s * .6, y, z), (s * w * .8, y * .84, z + .3), (s * w, y * .4, z + .8), (s * w * .74, -1.4, z + 1.2)], 2.1, [BONE, BONE2][k % 2], 1.3, 1)
bone(m, (12, .8, 4), (14, .9, 12), 1.5)
m.rock((9, 2.4, 7), (-10, -.6, 13), CLAY, (0, 20, 0), edges=False, bev=.6)
with m.push((5.4, 2.6, -21.4), (6, -18, 9), 1.3):   # its head lies on the ground
    m.box((4.6, 3.6, 5), (0, .4, 0), BONE, bev=.9, top=.8)
    m.box((3.6, 1.8, 4.8), (0, -.5, -4.2), BONE, edges=False, bev=.5)
    m.box((2.4, 1.6, 2.6), (0, 2.5, -.8), BONE2, edges=False, bev=.6, top=.6)
    for s in (-1, 1):
        m.box((.7, 1.7, 1.7), (s * 2.1, .7, -.8), HOLE, (45, 0, 0), edges=None)
        m.box((.5, .5, .4), (s * .8, .2, -6.5), HOLE, edges=None)
m.box((4.6, 1.2, 7), (.4, 16.8, 3.4), OLIVE, (0, 6, 0), edges=False, bev=.4)
for x, z, k in ((-1.8, 1, 0), (2, 4.6, 1), (-1.6, 6, 2)):
    frond(m, [(x, 17, z), (x * 2, 17, z), (x * 2.4, 11 - k, z)], 2, [FERN, LIME, JADE][k], .4, .7)
star(m, (-11, 0, -3), 5, 5, 3, 1.8, [FERN, LIME], 10, -.3, .3)

m = Model("dino_skull", 43)                         # three horns and a collar, 23 high
with m.push((0, 6.9, 0), (5.7, 0, 3)):
    m.box((11, 11.4, 12), (0, 0, 0), BONE, bev=2, top=.8)
    m.box((7.4, 7.8, 9), (0, -1.6, -8.4), BONE, bev=1.4, top=.7)
    m.spike((0, .4, -11), (0, -5.4, -17), 5.4, 5, BONE2, belly=.1, foot=1)
    m.box((6, 2, 8), (0, -6, -8.6), OLD, edges=False, bev=.5)
    for i in range(-2, 3):
        with m.push((0, 1, 6), (0, 0, i * 28.6)):
            m.box((7.6, 12, 2.6), (0, 8, 0), BONE if i % 2 == 0 else BONE2, edges=False, bev=.9, top=1.1)
            m.box((4, 6, .8), (0, 8.4, -1.3), [CLAY, RUST][i % 2], edges=False, bev=.2, top=1.1)
            m.spike((0, 13.4, 0), (0, 17.4, .4), 3.2, 2, RUST, belly=.1)
    for s in (-1, 1):
        m.chain(BONE2, [(s * 3.4, 4.6, -3, 3), (s * 5, 8.4, -8, 2.4), (s * 6.2, 12.6, -12.4, 1.9), (s * 6.4, 18, -15, 0)], BONE, GOLD, edges=False)
        m.box((3, 3.4, 3.4), (s * 4.3, 1.4, -2.6), HOLE, (45, 0, 0), edges=None)
        m.spike((s * 5, -3, 1), (s * 9, -4.6, 1), 3, color=OLD, belly=.1)
    m.spike((0, 1.6, -11), (0, 8.4, -14.4), 2.6, color=BONE2, belly=.1)
m.box((7, 1.2, 6), (2, 12.6, 1.4), OLIVE, (8, 10, 4), edges=False, bev=.35)
star(m, (-7, 0, -6), 5, 4.6, 2.6, 1.5, [FERN, LIME], 0, -.2, .3)

m = Model("dino_rib", 45, ground=False)             # span 100, 58 high: two ribs and a vertebra
for s in (-1, 1):
    pts = []
    for i in range(6):
        a = i / 5 * math.pi / 2
        pts.append((s * max(math.cos(a), 0) ** .75 * 50, math.sin(a) * 58 if i else -2, -i * .8, 9 * (.68 + .08 * i)))
    for i in range(5):
        a, b = V(pts[i][:3]), V(pts[i + 1][:3])
        d = (b - a) * .05
        m.beam(a - d, b + d, pts[i][3], color=[BONE, BONE2][i % 2], end=pts[i + 1][3] / pts[i][3], edges=i < 2, bev=1.6)
    m.box((10, 3, 10), (s * 50, .6, 0), OLD, edges=False, bev=.8)
    m.spike((s * 44, 27, 0), (s * 37, 21, 1), 4, color=BONE2, belly=.1)
with m.push((0, 59, -4)):
    m.box((13, 10, 12), (0, 0, 0), BONE, bev=2.4)
    m.box((4.4, 15, 7), (0, 9, 2), BONE2, (17, 0, 0), edges=False, bev=1.2, top=.7)
    for s in (-1, 1):
        m.spike((s * 5, 1, 0), (s * 13, 4.4, 1), 5, color=BONE2, belly=.1)
    m.box((8, 2, 9), (1, 5.4, -1), OLIVE, edges=False, bev=.5)
    for x, k in ((-4, 9), (3, 13), (5, 7)):
        frond(m, [(x, 5, -5), (x + .6, 4, -8), (x, -k, -7)], 2.6, [FERN, LIME, FERN][k % 3], .4, .7)

m = Model("dino_spine", 47, ground=False)           # between two ribs: 28 long along z
for k in range(3):
    z = -9 + k * 9
    m.box((6, 6, 6.4), (0, 0, z), BONE, edges=False, bev=1.2)
    m.spike((0, 2, z), (0, 9, z + 3), 2.6, 4, BONE2, belly=.1)
m.beam((0, 0, -14), (0, 0, 14), 4, color=OLD, edges=None)

# ---- nests, water, fire
m = Model("dino_nest", 51)                          # radius 11
m.drum(9.8, 1.9, (0, .95, 0), BARK2, sides=10, top=.92, bev=0)
for k in range(9):
    a = k * 40
    with m.push(polar(a, 8.7, 2.5 + k % 2 * .9), (0, -a + 12, (k % 3 - 1) * 9)):
        m.box((10, 2, 2.2), (0, 0, 0), [BARK, WOOD, BARK2][k % 3], edges=None)
for k in range(5):
    a = k * 72 + 15
    m.spike(polar(a, 8.6, 2), polar(a, 12.4, 6.4), 1.1, color=WOOD, sides=3)
    frond(m, [polar(a + 30, 8, 3.4), polar(a + 30, 11, 5), polar(a + 30, 13, 1.6)], 2.4, [FERN, LIME][k % 2], .3, .6)
for k, (c, d) in enumerate((("9adccf", JADE), ("f3b27c", RED), ("c3a4de", "7a4fa8"))):
    egg(m, polar(180 - math.degrees((k + 1) / 3 * math.tau), 4.4, 1.6), 5.4, c, d, (9, k * 60, 6), n=3)
ring8 = [(math.cos(-i / 8 * math.tau) * 2.9, math.sin(-i / 8 * math.tau) * 2.9) for i in range(8)]   # the big one hatches
m.loft([[(x * .55, 1.6, z * .55) for x, z in ring8], [(x, 3.4, z) for x, z in ring8], [(x * .98, 5.2 + i % 2 * 1.2, z * .98) for i, (x, z) in enumerate(ring8)], [(x * .7, 4.6, z * .7) for x, z in ring8]], CREAM)
m.drum(1.7, .3, (0, 4.72, 0), AMBER, sides=6, bev=0)
m.box((2.4, .5, 2), (4.2, 2.3, 4.8), CREAM, (16, 30, 20), edges=None, wild=.12)

m = Model("dino_geyser", 53)                        # radius 8, 8.5 high: terraces of hot water
for k, (r, y, c) in enumerate(((7.8, 0, CREAM), (5.9, 2.8, GOLD), (4.1, 5.6, BONE))):
    m.drum(r, 3, (0, y + 1.45, 0), c, (0, k * 20, 0), sides=9, top=1.03, bev=0)
    for j in range(4 - k):
        a = j * 360 / (4 - k) + k * 40
        m.drum(2.3 - k * .3, 1.5 + k * .3, polar(a, r, y + .9), [SAND, CLAY, CREAM][k], sides=7, top=1.25, bev=0)
        m.drum(1.9 - k * .3, .3, polar(a, r, y + 1.7 + k * .15), CYAN, sides=7, bev=0)
m.drum(2.7, .5, (0, 8.6, 0), CYAN, sides=8, bev=0)
for k in range(3):
    m.spike(polar(k * 120 + 20, 3.4, 8.2), polar(k * 120 + 20, 3.8, 10.6), 1.7, color=SAND)

m = Model("dino_mudspring", 55)                     # radius 9
m.drum(9, .3, (0, 0, 0), GOLD, sides=11, bev=0)
m.drum(7.7, .3, (0, .06, 0), "5cbfa2", sides=11, bev=0)
m.drum(6, .3, (0, .12, 0), "a06a62", sides=10, bev=0)
for k in range(8):
    a = k * 45
    m.rock((4.4, 1.6 + k % 3 * .9, 3), polar(a, 7.9, -.2), [CREAM, CLAY, SAND][k % 3], (0, -a, 0), edges=False, bev=.35)
for x, z, s in ((-2, -1.4, 3.4), (2.2, 1, 2.2), (1.4, -3, 1.3)):
    m.gem((s, s * .9, s), (x, .3, z), "b67c70", sides=7)
star(m, polar(200, 9, 0), 5, 3.4, 2, 1.1, [FERN, LIME], 0, -.3, .2)

m = Model("dino_hoodoo", 57)                        # tower of stones 56 high, radius 13
y = 0
for i, (c, c2) in enumerate(((BASALT, RUST), (RUST, CREAM), (CLAY, CREAM), (CREAM, RUST), (RUST, CLAY))):
    h, w = 56 * (.22 - i * .02), 13 * (1.1 - i * .2 + (.3 if i == 4 else 0))
    with m.push((0, y, 0), (0, math.degrees((i + 1) * .35), 0)):
        m.box((w, h * .72, w * .9), (0, h * .36, 0), c, bev=w * .1, wild=.015)
        m.box((w * 1.14, h * .32, w * 1.02), (0, h * .86, 0), c2, edges=False, bev=.7)
    y += h
for s, x, z, h in ((1, 6, 3, 21), (-1, -5, -5, 13)):
    m.rock((7.6, h, 7), (x, -.4, z), [CLAY, RUST][s > 0], (0, 30 * s, 0), edges=False, bev=1)
    m.box((8.6, 2, 7.6), (x, h, z), CREAM, (0, 30 * s, 0), edges=False, bev=.6)
for a in (20, 200):                                  # fire glows in the cracks of its foot
    m.crack([polar(a, 7.4, 9), polar(a + 6, 7.8, 5.6), polar(a - 4, 7.6, 2)], 1.3, LAVA, polar(a, 1), .5)
m.box((8, 2, 7.4), (0, y + .8, 0), OLIVE, (0, 20, 0), edges=False, bev=.6)
star(m, (0, y + 1.6, 0), 5, 5.4, 3, 1.9, [FERN, LIME], 0, .3, .4)

m = Model("dino_amber", 61)                         # the clear block in its middle is a part of the game: 10 x 19 x 13
for k in range(6):
    a = k * 60 + 15
    m.rock((5.6, 2.6 + k % 2 * 1.8, 4.6), polar(a, 7, -.3), [RUST, BASALT, CLAY][k % 3], (0, -a, 0), edges=False, bev=.6)
for k, (a, far, h, w) in enumerate(((20, 10, 11, 4), (62, 9.4, 17, 4.6), (118, 9, 9, 3.4), (165, 8.6, 21, 5), (222, 10, 13, 4), (258, 8, 18, 4.6), (318, 10.6, 9, 3.6))):
    m.crystal(polar(a, 6, 0), polar(a, far, h), w, ["ffb338", AMBER, "f08a1e"][k % 3], sides=6)
frond(m, [(0, 2, 0), (.8, 9, .6), (-1, 15, -1)], 3.4, JADE, .5)   # a leaf and a shell, caught for ever
for i in range(8):
    k = .8 ** i
    w = math.radians(i * 46)
    m.box((2 * k, 1.5 * k, 1.1), (1.4 + math.sin(w) * 1.9 * k, 7.4 + math.cos(w) * 1.9 * k, -2.6), BONE, (0, 0, -i * 46), edges=None)
star(m, polar(190, 8.6, 0), 5, 5, 2.6, 1.6, [FERN, JADE], 0, -.2, .3)

m = Model("dino_tar", 63)                           # radius 22; somebody got stuck
for k in range(9):
    a = k * 40
    m.rock((m.rng.uniform(8, 12), m.rng.uniform(.9, 2.2), 5), polar(a, 21.4, -.3), [RUST, BASALT, ASH][k % 3], (0, -a, 0), edges=False, bev=.4)
for x, z, s in ((-8, 6, 4.4), (-4, -11, 3.2), (9, 9, 2.6), (12, -8, 3.6)):
    m.gem((s, s * .8, s), (x, .2, z), "4a3c66", sides=7)
with m.push((6, 0, 0), (0, 20, 0)):
    for i in range(4):
        z = -5 + i * 3.6
        for s in (-1, 1):
            frond(m, [(s * 4.6, -.6, z), (s * 5, 4.4, z), (s * 1, 7.6 - abs(i - 1.5) * .8, z + .6)], 1.3, BONE if i % 2 else BONE2, 1, 1)
    m.chain(BONE, [(0, 7.4, 7, 1.5), (0, 8, 0, 1.7), (0, 6.4, -6.6, 1.5), (0, 8.4, -11, 1.3), (0, 12, -13, 1.2)], BONE2, edges=None)
    with m.push((0, 13, -14.4), (20, 0, 0), .9):
        snout(m)
    bone(m, (-9, .3, -6), (-12, 5, -8), 1.3)
for k in range(5):
    m.spike(polar(150 + k * 7, 20.4, 0), polar(150 + k * 8, 21, 7 + k % 2 * 2.4), 1, .6, [OLIVE, LIME][k % 2])

m = Model("dino_dig", 67)                           # 24 wide, 18 deep, tent and table behind it
m.box((24, .3, 18), (0, .03, 0), "7c4a38", edges=None)
m.box((20, .3, 14), (0, .1, 0), CLAY, edges=None)
for k in range(8):
    x = -8 + k * 2.2
    z = math.sin(k * .7) * 1.2
    m.box((1.7, 1.5, 1.7), (x, .7, z), [BONE, BONE2][k % 2], edges=False, bev=.3)
    if k in (1, 3, 5):
        for s in (-1, 1):
            frond(m, [(x, .7, z), (x + .3, 1.5, z + s * 3), (x + 1, .3, z + s * (5.2 - abs(k - 3) * .6))], .9, BONE, .6, 1)
with m.push((-10.8, 1.6, .2), (0, 82, 8)):
    snout(m)
for x in (-12, 12):
    for z in (-9, 9):
        m.box((.8, 4.4, .8), (x, 2, z), BARK2, edges=None)
        m.box((1.2, .5, 1.2), (x, 4.2, z), RED, edges=None)
    m.beam((x, 3.4, -9), (x, 3.4, 9), .25, color=GOLD, edges=None)
for z in (-9, 9):
    m.beam((-12, 3.4, z), (12, 3.4, z), .25, color=GOLD, edges=None)
m.box((9, .8, 4), (6, 3, 11.4), WOOD, edges=False, bev=.2)
for s in (-1, 1):
    m.box((.8, 9.2, 3), (6 + s * 4, 4.5, 11.8), BARK2, edges=None)
    for k in range(3):                              # striped cloth over the table
        m.box((4.2, .5, 4.9), (6 + (k - 1) * 4.2, 9.3, 11.4 + s * 2.2), [BONE, RED, BONE][k], (s * 20, 0, 0), edges=None)
m.box((1.3, 1.8, 1.3), (8.6, 4.3, 11.4), AMBER, edges=None)
egg(m, (4, 3.4, 11.4), 2, CREAM, JADE, n=2)
for k, (x, a) in enumerate(((-6, 0), (-1.4, -23))):
    with m.push((x, 1.8, 12), (0, a, 0)):
        m.box((4, 3.6, 3.6), (0, 0, 0), [WOOD, BARK][k], edges=False, bev=.15)
        m.box((4.3, .6, 3.9), (0, .8, 0), BARK2, edges=None)
bone(m, (-7.4, 4, 12), (-3.6, 4.1, 11.4), .7)
m.beam((-1, 3.6, 11), (1.4, 6.6, 9.6), .4, color=WOOD, edges=None)       # shovel
m.box((1.6, 2, .3), (1.8, 7.2, 9.4), ASH, (20, 0, -35), edges=None)
m.rock((6, 2.4, 4), (-9, -.3, -11), CLAY, (0, 15, 0), edges=False, bev=.6)

m = Model("dino_log", 69)                           # hollow trunk 16 long along x
with m.push((0, 2.4, 0), (0, 6, 2)):
    for k in range(3):
        m.drum(2.9 - k % 2 * .2, 5.6, (-5.4 + k * 5.4, 0, 0), [BARK2, BARK][k % 2], (k * 20, 0, 90), sides=8, bev=0)
    m.drum(2.1, 16.6, (0, 0, 0), HOLE, (0, 0, 90), sides=7, bev=0)
    m.box((9, 1, 4), (1, 2.7, 0), OLIVE, edges=False, bev=.3)
    m.beam((3, 1, 0), (6.4, 7, -2), 1.5, color=BARK2, edges=None, end=.6)
    for x, y, w, c in ((-6, 1.2, 2.8, AMBER), (-3.6, 2, 2.2, GOLD), (-1.2, 1, 2.6, AMBER)):
        m.box((w, .8, 2.4), (x, y, -3), c, edges=False, bev=.3, top=.7)
    star(m, (6, 2.6, .6), 5, 3.6, 2, 1, [FERN, LIME], 0, .2, .2)

m = Model("dino_boulder", 71)                       # 6 wide, a shell sticks in it
m.rock((5.4, 4.4, 4.8), (0, -.4, 0), RUST, (0, 12, 0), edges=False, bev=.8)
m.rock((3, 2.6, 3), (2.7, -.3, -1.4), CREAM, (0, 40, 6), edges=False, bev=.5)
m.box((4.6, .9, 4.2), (.1, 3.6, 0), CLAY, (4, 16, 3), edges=False, bev=.25)
for i in range(6):
    k = .8 ** i
    a = math.radians(i * 50)
    m.box((1.1 * k, .8 * k, .5), (-.5 + math.sin(a) * 1 * k, 1.7 + math.cos(a) * 1 * k, -2.3), BONE, (0, 0, -i * 50), edges=None)

m = Model("dino_meteor", 73)                        # splinter that is still hot, 7 wide
m.drum(3.4, .2, (0, .05, 0), ASH, sides=8, bev=0)
with m.push((0, 1, 0), (20, 30, 24)):
    m.gem((3, 2.6, 2.8), (0, 0, 0), BASALT, sides=6, flat=.45)
    for k in range(3):
        m.box((1, .8, .6), polar(k * 120, 1.3, .2), LAVA, (20, -k * 120, 20), edges=None)
for k in range(3):
    m.rock((1.2, .8, 1), polar(k * 120 + 50, 2.9, -.1), BASALT, (0, k * 40, 0), edges=None)

m = Model("dino_footprint", 75)                     # three toes, 14 long
m.box((8.4, .3, 8.6), (0, 0, 2.8), "93573a", top=.9, edges=None)
m.box((6, .3, 6.2), (0, .06, 3), "70402e", edges=None)
for k in (-1, 0, 1):
    with m.push((0, 0, 0), (0, -k * 28, 0)):
        m.box((3.4, .3, 8), (0, .02 + k * .012, -5), "93573a", edges=None)
        m.box((2, .3, 6), (0, .07 + k * .012, -4.6), "70402e", edges=None)
        m.spike((0, -.05, -8.4), (0, 0, -12.4), 2.4, .3, "70402e", belly=.1)

# ---- the far end
m = Model("dino_volcano", 81, reach=40)             # middle of the cone; only its front half
EDGES = [(184, -4), (142, 50), (104, 104), (72, 162), (48, 222)]
STREAMS = ((-52, 3, 10), (-17, 4, 22), (17, 3, 14), (50, 3, 11))     # angle, how far down, width


def slope(a, t, out=0.0):
    """Point on the cone: t = 0 at the crater, 4 at the foot."""
    i = min(int(t), 3)
    (r0, y0), (r1, y1) = EDGES[4 - i], EDGES[3 - i]
    return polar(a, r0 + (r1 - r0) * (t - i) + out, y0 + (y1 - y0) * (t - i))


for i in range(4):
    (low, y0), (high, y1) = EDGES[i], EDGES[i + 1]
    n = 9 - i
    lean = math.degrees(math.atan2(low - high, y1 - y0))
    for k in range(n):
        a = -105 + (k + .5) * 210 / n
        wide = 2 * low * math.sin(math.radians(105 / n)) + 10
        with m.push(polar(a, (low + high) / 2 - 15 + m.rng.uniform(0, 13), (y0 + y1) / 2), (0, -a, 0)):
            m.box((wide, math.hypot(low - high, y1 - y0) + 10, 34), (0, 0, 0), [NIGHT, NIGHT2, NIGHT3, NIGHT2][(k * 2 + i) % 4], (lean, 0, m.rng.uniform(-3, 3)), edges=False, bev=7, top=(high / low * 1.05, .9))
for k, a in enumerate((-35, 0, 33)):                            # ridges between the streams
    for t, w in ((0, 22), (1, 30), (2, 38)):
        p, q = V(slope(a, t - .1, 9)), V(slope(a + (k % 2 * 2 - 1) * 2, t + 1, 9))
        with m.push((p + q) / 2, (0, -a, 0)):
            d = (q - p).length
            lean = math.degrees(math.atan2(math.hypot(q.x, q.z) - math.hypot(p.x, p.z), p.y - q.y))
            m.box((w * 1.2, d, w), (0, 0, 0), [NIGHT3, "7d4c46", NIGHT2, NIGHT][(t + k) % 4], (lean, 0, 0), edges=False, bev=w * .22, top=.74)
for k, (a, h, w) in enumerate(((-100, 30, 34), (-72, 46, 34), (-44, 30, 30), (-24, 15, 16), (16, 22, 24), (38, 50, 32), (66, 34, 34), (96, 44, 34))):
    m.rock((w, h, 24), polar(a, 43, 214), [NIGHT2, NIGHT, NIGHT3][k % 3], (0, -a, 0), edges=False, bev=4, top=.5)   # broken edge of the crater
m.drum(40, 8, (0, 227, 0), HOT, sides=10, bev=0)
for a, n, w in STREAMS:                                             # lava falls from step to step
    pts, core = [(*slope(a, -.0, -12)[:1], 232, slope(a, 0, -12)[2], w * .8, a)], []
    for i in range(n):
        b = a + math.sin(i * 1.9 + a) * 3
        wide = w * (1 + i * .22)
        pts += [(*slope(b, i + .12, 16), wide, a), (*slope(b + 1, i + .72, 15), wide * 1.1, a), (*slope(b + 1, i + .9, 25), wide * 1.3, a)]
    stream(m, pts, MAGMA, 7)
    stream(m, [(x + polar(a, 3)[0], y + 2, z + polar(a, 3)[2], ww * (.5 if k % 2 else .32), a) for k, (x, y, z, ww, _) in enumerate(pts)], HOT, 6)
    for i in range(1, min(n, 3)):                                   # lips of stone that it runs over
        for s in (-1, 1):
            b = a + s * (w * (.95 + i * .2)) * 57 / (EDGES[4 - i][0] + 20)
            m.rock((15 + i * 2, 15, 17), slope(b, i - .06, 14), [NIGHT, NIGHT3][(i + s) % 2], (0, -b + s * 12, 0), edges=False, bev=3)
for a, t in ((-34, 2.2), (34, 1.5), (64, 2.3), (-70, 1.8)):         # small craters on its slope
    x, y, z = slope(a, t, 10)
    m.drum(17, 30, (x, y + 6, z), NIGHT3, sides=7, top=.5, bev=0)
    m.drum(7, 2, (x, y + 21, z), HOT, sides=6, bev=0)

m = Model("dino_lavafall", 82, ground=False)        # 74 high, 38 wide: it pours out of the rock beside the skull
for s in (-1, 1):
    for k, (w, h, d, y) in enumerate(((16, 24, 32, -4), (14, 22, 27, 19), (12.6, 20, 23, 40), (11, 15, 19, 59))):
        m.box((w, h + 1, d), (s * (12.4 + k * .3), y + h / 2, 2 + (32 - d) / 4), [NIGHT, NIGHT2, NIGHT3, RUST][k], (0, s * (k * 4 - 5), 0), edges=False, bev=2, top=.94, wild=.02)
        m.box((w + 2, 3, d + 2), (s * (12.6 + k * .3), y + h, 2 + (32 - d) / 4), [RUST, NIGHT3, CLAY, OLIVE][k], (0, s * (k * 4 - 5), 0), edges=False, bev=.8)
m.box((18, 76, 16), (0, 32, 10), NIGHT, edges=None)
stream(m, [(0, 69, 6, 10, 0), (0, 68.6, -3, 12, 0), (0, 41, -5, 12, 0), (0, 39, -11, 14, 0), (0, 16, -13, 14, 0), (0, 14, -19, 16, 0), (0, 1.6, -21, 17, 0), (0, .8, -33, 20, 0)], MAGMA, 3)
stream(m, [(1, 69.8, 4, 4, 0), (1, 69.6, -4, 5, 0), (1, 42, -6.4, 4, 0), (-1, 40, -12.4, 8, 0), (-1, 17, -14.4, 5, 0), (0, 15, -20.4, 9, 0), (0, 2.6, -22.6, 7, 0), (0, 1.6, -31, 12, 0)], HOT, 2.4)
for y, z, w in ((38, -8, 17), (13, -16, 20)):
    m.box((w, 5, 9), (0, y - 2.6, z + 2), NIGHT3, edges=False, bev=1.2)
m.drum(15.4, 1.1, (0, .4, -34), MAGMA, sides=11, bev=0)
m.drum(9, 1.2, (1, .6, -35), HOT, sides=9, bev=0)
for k in range(8):
    a = -132 + k * 37.7
    x, _, z = polar(a, 16)
    m.rock((10.5, 3.4 + k % 3 * 1.4, 5.6), (x, -.5, z - 34), [NIGHT, NIGHT3, RUST][k % 3], (0, -a, 0), edges=False, bev=.9)

m = Model("dino_tower", 83, ground=False)           # 74 high, 38 wide
y = -4
for k, c in enumerate((BASALT, RUST, CLAY, CREAM, CLAY)):
    h = 74 * (.25 - k * .03)
    w = 38 - k * 3
    with m.push((0, y, 0), (0, k * 5.2, 0)):
        m.box((w, h * .74, w), (0, h * .37, 0), c, bev=3.4, wild=.01)
        m.box((w + 3, h * .3, w + 3), (0, h * .87, 0), [RUST, CREAM, CREAM, RUST, OLIVE][k], edges=False, bev=1)
    y += h
for s in (-1, 1):
    m.rock((14, 26, 12), (s * 14, -4, -16), [RUST, CLAY][s > 0], (0, s * 20, 0), edges=False, bev=2)
for k in range(5):
    frond(m, [(-13 + k * 6.5, y, -12), (-14 + k * 7, y + 2, -18), (-15 + k * 7.6, y - 10 - k % 2 * 5, -20)], 6, [FERN, LIME, JADE][k % 3], 1, .6)

m = Model("dino_torch", 85)                         # 15 high: a claw of bone with fire
m.box((5.2, 1.6, 5.2), (0, .7, 0), BASALT, edges=False, bev=.4)
bone(m, (0, 2, 0), (0, 12.4, 0), 2.2)
for k in range(5):
    a = k * 72
    m.chain(BONE2, [(*polar(a, .8, 12.4), 1.4), (*polar(a, 3, 14.4), 1.2), (*polar(a, 3.4, 18.4), 0)], edges=None)
m.drum(2.5, 1.4, (0, 14.4, 0), BASALT, sides=7, top=1.2, bev=0)
m.drum(2.5, .5, (0, 15.2, 0), LAVA, sides=7, bev=0)

m = Model("dino_trex", 87, reach=18)                # the king. Players walk over his jaw into his throat
m.box((50, 17, 20), (0, 47, -46), BONE, bev=5, top=.84)
m.box((60, 20, 28), (0, 48, -27), BONE, bev=5, top=.86)
m.box((72, 21, 28), (0, 49.5, -3), BONE, bev=5, top=.9)
m.box((84, 44, 30), (0, 60, 18), BONE, bev=8, top=.86)
for k in range(5):                                  # ridge on his nose
    m.box((20 + k * 2, 8, 11), (0, (54.6, 57, 58.4, 61, 74)[k], -49 + k * 12.6), BONE2, (-12 if k < 4 else -60, 0, 0), edges=False, bev=2, top=.7)
m.box((56, 5, 72), (0, 39, -14), "8c3a30", edges=False, bev=1)
m.box((88, 9, 20), (0, 42, 22), BONE2, edges=False, bev=2)
FANG = "fff8e4"
for s in (-1, 1):
    m.box((9, 6, 4), (s * 12, 50, -55.4), HOLE, (0, 0, s * 20), edges=None)
    m.box((4, 15, 15), (s * 34.4, 53, -5), HOLE, (45, 0, 0), edges=None)
    m.box((24, 19, 8), (s * 25, 66, 3), HOLE, (0, 0, s * 14), edges=None)
    m.drum(6.6, 4, (s * 25, 66, -1.6), LAVA, (90, 0, 0), sides=7, bev=0)
    stream(m, [(s * 25, 64, -2, 10, 0), (s * 26, 61, -6, 9, 0), (s * 27, 60, -15, 8, 0), (s * 27, 58.4, -20, 7, 0), (s * 31, 57, -24, 7, s * 90), (s * 32, 43, -25, 5, s * 90)], LAVA, 1.6)
    m.box((33, 10, 24), (s * 27, 79, 6), BONE2, (0, 0, -s * 15), bev=2.6, top=.9)
    m.chain(BONE2, [(s * 32, 82, 8, 13), (s * 40, 93, 11, 10), (s * 43, 104, 8, 8), (s * 40, 117, 1, 0)], BONE, RUST, edges=False)
    m.box((13, 54, 20), (s * 38, 25, 16), BONE, bev=3, top=(.9, 1.2))
    m.box((8, 9, 34), (s * 39, 41, 2), BONE2, (8, 0, 0), edges=False, bev=2)        # bow of the cheek
    m.box((9, 24, 16), (s * 36, 30, -2), BONE2, (32, 0, 0), edges=False, bev=2)
    m.spike((s * 42, 16, 20), (s * 58, 10, 32), 12, color=BONE2, belly=.1)
    m.box((10, 11, 58), (s * 32, 4, -12), BONE, (0, -s * 6, 0), bev=2.4)
    m.box((12, 9, 15), (s * 25, 3.4, -44), BONE, (0, -s * 34, 0), bev=2)
    for i in range(6):
        x, z, long = s * (31 - i * 1.4), 2 - i * 10, 17 if i % 2 == 0 else 11
        m.spike((x, 41, z), (x + s, 41 - long, z - 2.4), 7.6, color=FANG, belly=.1)
        if i < 5:
            x, z = s * (32 - i * .7), -i * 9.4
            m.spike((x, 7, z), (x + s * .6, 9 + (8 if i % 2 == 0 else 12), z - 1.4), 6, color=FANG, belly=.1)
    m.spike((s * 16, 5, -50), (s * 16, 17, -52), 6, color=FANG, belly=.1)
for i in range(-2, 3):
    m.spike((i * 8.6, 41, -52), (i * 8.6, 41 - (14 if i % 2 == 0 else 9), -54), 7, color=FANG, belly=.1)
for k in (0, 3):                                    # spikes at the back of his head
    x = -27 + k * 18
    m.spike((x, 78, 26), (x * 1.3, 96 - abs(x) * .2, 38), 11, color=BONE2, belly=.1, tip=RUST)
m.crack([(-15, 81.6, 9), (-12, 80, 3.6), (-14, 74, 2.8)], 2.4, HOLE, (0, .6, -1), .8)
m.box((34, 4, 22), (17, 82, 18), OLIVE, (0, 6, 0), edges=False, bev=1.4)
m.box((20, 3, 14), (-20, 81.4, 22), FERN, (0, -9, 0), edges=False, bev=1)
for k, (x, z, long) in enumerate(((33, 2, 30), (26, -2, 16), (-38, 6, 34), (-31, 4, 18), (4, -12, 9))):
    frond(m, [(x, 82, z), (x * 1.04, 82, z - 7), (x * 1.1, 82 - long, z - 9)], 7, [FERN, LIME, JADE][k % 3], 1.2, .7)
# His throat: a nest of stones with the last egg.
m.box((76, 44, 8), (0, 20, 27), HOLE, edges=None)
for k in range(5):
    m.box((16, 30 + k % 2 * 8, 5), (-30 + k * 15, 17, 23), [BASALT, "5d4440"][k % 2], edges=False, bev=1.6, wild=.02)
m.box((27, .5, 70), (0, .1, -16), "8c3a30", edges=None)
for k in range(3):
    m.box((20, .5, 9), (0, .34, -8 - k * 18), ["b5523e", "a34638"][k % 2], (0, 3 - k % 2 * 6, 0), edges=None)
m.drum(11, 4, (0, 2, 12), BASALT, sides=10, top=.9, bev=0)
for k in range(7):
    a = k * 51.4
    m.spike(polar(a, 9, 2)[:2] + (polar(a, 9)[2] + 12,), (polar(a, 14)[0], 8, polar(a, 14)[2] + 12), 4, color=[BONE, BONE2][k % 2], belly=.1)
egg(m, (0, 3.2, 12), 17, CREAM, LAVA, sides=9, n=8)

# ---- the horizon
m = Model("dino_needle", 91, ground=False, reach=16)  # needles of rock behind the walls, 160 high
for x, z, tall, w, seed in ((0, 0, 150, 46, 0), (-36, 14, 104, 34, 1), (34, 18, 122, 36, 2)):
    y = -6
    for k, share in enumerate((.3, .26, .24, .2)):
        h = tall * share
        c = mix([RUST, CLAY, RUST, CREAM][(k + seed) % 4], "d8a096", .25)
        with m.push((x + math.sin(k * 2.2 + seed) * 2.5, y, z), (0, k * 17 + seed * 25, 0)):
            m.box((w * (1 - k * .13), h * 1.04, w * (.9 - k * .1)), (0, h / 2, 0), c, edges=False, bev=4, top=.93, wild=.02)
            m.box((w * (1.1 - k * .13), h * .13, w * (1.02 - k * .11)), (0, h * .97, 0), mix([CREAM, RUST, CLAY, OLIVE][(k + seed) % 4], "d8a096", .2), edges=False, bev=1.5)
        y += h
    m.box((w * .86, 8, w * .8), (x, y + 2, z), OLIVE, (0, 30, 0), edges=False, bev=3)
    m.box((w * .5, 12, w * .5), (x + 2, y + 9, z), FERN, (0, 55, 0), edges=False, bev=4, top=.7)
    for k in range(2):
        q = polar(k * 90 - 50 + seed * 20, w * .46)
        frond(m, [(x + q[0] * .7, y + 4, z + q[2] * .7), (x + q[0] * 1.15, y + 4, z + q[2] * 1.15), (x + q[0] * 1.2, y - 20 - k * 4, z + q[2] * 1.2)], 9, [FERN, LIME, JADE][k % 3], 2, .7)
stream(m, [(6, 141, -10, 7, 0), (6, 140, -24, 8, 0), (7, 70, -27, 9, 0), (7, -4, -30, 12, 0)], FOAM, 2)
m.box((34, 7, 8), (-18, 88, 6), CLAY, (0, -12, -7), edges=False, bev=2)     # a bridge that the wind has left

m = Model("dino_mesa", 95, ground=False, reach=30)  # table mountain, 150 wide and 120 high
for k, (c, c2) in enumerate(((RUST, CLAY), (CLAY, CREAM), (CREAM, OLIVE))):
    w, h = 150 - k * 28, 40
    c, c2 = mix(c, "d8a096", .35), mix(c2, "d8a096", .3)
    with m.push((k * 5, k * 40 - 6, 0), (0, k * 9, 0)):
        for j in range(3):
            m.box((w * .36, h * .86 + j % 2 * 3, w * .7 + j % 2 * 8), ((j - 1) * w * .33, h * .42, 0), c, edges=False, bev=4)
        m.box((w + 4, 8, w * .72 + 8), (0, h * .92, 0), c2, edges=False, bev=2.4)

# ---- three places to run to
m = Model("dino_shell_giant", 101)                  # empty egg as large as a house, 27 high; open at the front
SHELL = ((6.4, 0), (10.6, 5), (11.6, 11), (10.2, 17.5))
n = 10
for k in range(n):
    a = (k + .5) * 36
    if k == 0 or k == n - 1:
        tall = 1                                    # the door
    else:
        tall = 3
    top = (27, 23.4, 26, 22.4, 25.4, 23)[k % 6]
    def stave(r, b, y):
        return V(polar(b, r, y))
    rings = []
    rows = [*SHELL[:tall + 1]]
    if tall == 3:
        rows.append((7.6, top - 3))
    for j, (r, y) in enumerate(rows):
        b0, b1 = a - 18.2, a + 18.2
        if tall == 1 and j == 1:
            y = 2.6
            r = 8.8
        rings.append([stave(r, b0, y), stave(r, b1, y), stave(r - 1.1, b1, y), stave(r - 1.1, b0, y)])
    if tall == 3:
        rings.append([stave(6.2 if k % 2 else 5.4, a, top)])
    m.loft(rings, ["ffe2ae", "f6cd8e"][k % 2])
for k in range(8):                                  # its spots
    a, y = 54 + k * 36, (7, 13, 9, 14.6)[k % 4]
    r = (10.5, 10.9, 10.7, 10.4)[k % 4]
    w = (4.4, 3.4, 2.6)[k % 3]
    m.box((w, w, 2), polar(a, r + .3, y), [RED, "e88a2c", "8c4aa8"][k % 3], (0, -a, 45), edges=None)
m.drum(8, 1, (0, .6, 0), AMBER, sides=10, bev=0)     # what is left in it still glows
for k, (a, r, h) in enumerate(((180, 5, 9), (140, 5.6, 6.4), (222, 5.4, 7), (95, 6, 4.4), (265, 6, 5))):
    m.crystal(polar(a, r, 0), polar(a, r - 1.4, h), 2.6, [GOLD, AMBER][k % 2], sides=5)
for k, (a, d, h) in enumerate(((16, 14, 1), (-34, 15, .9), (48, 15.4, 1.3))):     # pieces of the shell
    with m.push(polar(a, d, h), (20, -a, 16)):
        m.box((6.4 - k, .9, 5), (0, 0, 0), CREAM, edges=None, wild=.14)
for k in range(8):
    a = 45 + k * 38.5
    m.box((11, 2.4, 2.6), polar(a, 13, 1 + k % 2), [BARK, WOOD, BARK2][k % 3], (0, -a + 10, (k % 3 - 1) * 8), edges=None)
egg(m, polar(112, 13.4, 1.4), 8, "9adccf", JADE, (0, 0, -10), n=4)
egg(m, polar(238, 13.6, 1.4), 7, "f3b27c", RED, (8, 0, 10), n=4)
star(m, polar(150, 14.4, 0), 5, 6, 3.6, 2, [FERN, LIME], 0, -.3, .3)
star(m, polar(-64, 15, 0), 5, 5, 3, 1.8, [JADE, LIME], 20, -.3, .3)

m = Model("dino_shroom", 102)                       # mushrooms as high as trees: 26 high, radius 13
def shroom(x, z, h, r, cap, under, lean=0):
    top, n = (x + lean, h, z), 9 if r > 5 else 7
    m.chain("ecd6ac", [(x, -.4, z, r * .5), (x + lean * .3, h * .5, z, r * .36), (x + lean, h + .4, z, r * .32)], "d8bb88", edges=None)
    ring = lambda q, y: [(top[0] + math.cos(-i / n * math.tau) * r * q, h + y * r, z + math.sin(-i / n * math.tau) * r * q) for i in range(n)]
    m.loft([ring(.9, -.04), ring(1, .1), ring(.84, .42), ring(.46, .66), ring(.14, .72)], cap)
    m.loft([ring(.3, -.16), ring(.82, -.05)], under)
    for k in range(7 if r > 8 else 4):              # its warts lie on the cap
        a, lift = k * 51.4 * (1 if k < 5 else 1.7) + x * 7, (.62, .86)[k % 2]
        y = .54 if k % 2 == 0 else .36
        q = polar(a, r * lift)
        w = r * (.32, .25, .2)[k % 3]
        m.box((w, r * .1, w), (top[0] + q[0], h + y * r, z + q[2]), "fff0cf", (math.cos(math.radians(a)) * -(28 if k % 2 == 0 else 58), 0, math.sin(math.radians(a)) * -(28 if k % 2 == 0 else 58)), edges=None, top=.8)
shroom(0, 1, 20, 9, "d2402e", AMBER, 1)
shroom(-8.4, -3.4, 11.4, 5.6, "e8702c", AMBER, -1)
shroom(7.4, -5, 7.4, 4.4, "8c4aa8", CYAN, .6)
shroom(4, 8.4, 5, 3, "e8702c", AMBER, .4)
for k, (x, z) in enumerate(((-4, -9), (9, 3), (-9, 6))):
    m.rock((4.4, 2, 3.6), (x, -.3, z), [RUST, BASALT, CLAY][k], (0, k * 50, 0), edges=False, bev=.5)
star(m, (-3, 0, -6), 5, 5, 3, 1.8, [FERN, LIME], 0, -.3, .3)
star(m, (10, 0, -1), 5, 4, 2.4, 1.5, [JADE, LIME], 30, -.3, .3)

m = Model("dino_camp", 103)                         # of the first hunters: hut, fire, paintings, a wheel
with m.push((0, 0, 7)):                             # hut of hides on ribs
    for k, (a, c) in enumerate(((60, HIDE), (105, "8d5233"), (150, HIDE), (195, "b57448"), (240, "8d5233"), (285, HIDE))):
        with m.push(polar(a, 5.6, 0), (0, -a, 0)):
            m.box((7.6, 11.6, .9), (0, 5.2, 1.2), c, (27, 0, 0), edges=False, bev=.3, top=(.42, 1))
    for k in range(6):
        a = 37 + k * 57
        frond(m, [polar(a, 8.4, -.3), polar(a, 7.8, 6), polar(a, 2.6, 11.4), polar(a + 180, 1.6, 15)], 1.3, [BONE, BONE2][k % 2], 1.1, .9)
    m.box((3.8, 6.4, 2), (0, 3.2, -4.4), HOLE, edges=None, top=.8)
    m.box((7.6, 1.6, 1.8), (0, 7.6, -5.2), BONE, (0, 0, 3), edges=False, bev=.4)
    with m.push((0, 9.8, -4.6), (0, 0, 0), .8):
        snout(m)
with m.push((0, 0, -6)):                            # fire with a roast for giants
    for k in range(6):
        m.rock((2.3, 1.4, 1.7), polar(k * 60, 3.2, -.1), [ASH, BASALT][k % 2], (0, k * 40, 0), edges=False, bev=.3)
    for k in range(3):
        m.beam(polar(k * 120, 2.2, .3), polar(k * 120 + 180, 1, 2), .9, color=BARK2, edges=None)
    for k in range(3):
        m.spike(polar(k * 120 + 50, .7, .6), polar(k * 120 + 50, 1, 3.6 + k), 1.6, color=LAVA)
    for s in (-1, 1):
        m.beam((s * 5, -.2, 0), (s * 5, 7, 0), .8, color=BARK, edges=None)
        m.spike((s * 5, 6.4, 0), (s * 6.4, 8.6, 0), .8, color=BARK, sides=3)
    bone(m, (-6.4, 6.8, 0), (6.4, 6.8, 0), .9)
    m.gem((5.6, 4.4, 4.4), (0, 6.6, 0), "a84a30", (0, 0, 0), sides=7)
    m.box((3.4, .6, 3), (.4, 8.6, 0), "d77c4c", edges=None)
with m.push((12, 0, -1), (0, 32, 0)):               # paintings on a stone
    m.rock((9.4, 11.6, 3), (0, -.3, 1.4), SAND, edges=False, bev=.8, wild=.03, top=.9)
    m.box((4, 2, .4), (.3, 6.6, -.3), RUST, edges=None)          # a long neck
    m.beam((2, 7, -.3), (3, 9.6, -.3), .7, .4, RUST, edges=None)
    m.box((1.5, .8, .4), (3.2, 9.8, -.3), RUST, edges=None)
    m.spike((-1.5, 6.6, -.3), (-4, 5.8, -.3), 1, .4, RUST, sides=4)
    for x in (-1, 1.6):
        m.box((.7, 2, .4), (x, 5, -.3), RUST, edges=None)
    for x, y, a in ((-2.2, 2.6, 20), (1.8, 2.4, -15)):                # hunters with spears
        m.box((.5, 1.7, .4), (x, y, -.3), HOLE, edges=None)
        m.box((.7, .7, .4), (x, y + 1.3, -.3), HOLE, edges=None)
        m.beam((x - .9, y + .2, -.35), (x + .9, y + 1.1, -.35), .24, .3, HOLE, edges=None)
    m.box((1.5, 1.5, .4), (-2.8, 9.2, -.3), RED, (0, 0, 45), edges=None)
with m.push((-11.6, 4, -1), (14, 62, 0)):           # the first wheel
    m.drum(4.2, 1.8, (0, 0, 0), ASH, (90, 0, 0), sides=10, bev=0)
    m.drum(1.3, 2.4, (0, 0, 0), HOLE, (90, 0, 0), sides=6, bev=0)
    for k in range(4):
        m.box((.6, 2.2, 2.1), (math.sin(k * 1.571 + .4) * 2.8, math.cos(k * 1.571 + .4) * 2.8, 0), BASALT, (0, 0, -k * 90 - 23), edges=None)
m.drum(1.5, 7, (-7.4, 1.3, -11), BARK, (0, 30, 90), sides=7, bev=0)       # seat
m.drum(1.1, 7.1, (-7.4, 1.3, -11), WOOD, (0, 30, 90), sides=6, bev=0)
m.drum(1.6, 2.2, (7.4, 1, -10.6), BARK, sides=7, bev=0)
m.beam((9, -.3, 5), (10.6, 11, 3.6), .5, color=WOOD, edges=None)            # spear
m.spike((10.5, 10.4, 3.7), (10.9, 13.6, 3.3), 1.4, .5, ASH, belly=.3)

m = Model("dino_outpost", 105)                      # hut on a dead giant tree, a bridge of ropes, steps up the rock; deck at 20
TREE, ROCK = (-13, 1), (15, 1)
with m.push((TREE[0], 0, TREE[1])):
    for k in range(3):
        m.drum(7.4 - k * .8, 7.4, (0, 3 + k * 6.4, 0), [BARK2, BARK][k % 2], (0, k * 22, 0), sides=8, top=.9, bev=0)
    for k in range(6):
        root(m, k * 60 + 25, 9 + k % 2 * 4, 12.4, 3, [BARK2, BARK][k % 2], 5)
    for k in range(6):                              # deck
        m.box((3.5, 1, (17, 20, 21.4, 21.4, 20, 17)[k]), (-8.6 + k * 3.44, 19.5, 0), [WOOD, BARK, "a8753f"][k % 3], edges=None)
    for a in (20, 110, 200, 290):
        m.beam(polar(a, 5, 12), polar(a, 9.4, 19), 1, color=BARK2, edges=None)
    with m.push((-1, 20, 1.6)):                     # the hut
        for s in (-1, 1):
            m.box((1, 8, 10), (s * 5, 4, 0), [HIDE, CLAY][s > 0], edges=None)
            m.box((3.4, 8, 1), (s * 3.2, 4, -4.8), WOOD, edges=None)
            m.box((8.4, .9, 13), (s * 3.5, 10, 0), [RED, "a8352a"][s > 0], (0, 0, -s * 36), edges=None)
            bone(m, (s * .8, 12.6, -6.4), (-s * 2.6, 15.4, -6.4), .8)
        m.box((9, 8, .8), (0, 4, 4.6), BARK, edges=None)
        m.box((4, 1.6, 1), (0, 7.2, -4.9), BARK2, edges=None)
        m.box((1.2, 1.7, 1.2), (0, 7.2, -6.4), AMBER, edges=None)
        m.plate([(-5, 8), (0, 12), (5, 8)], .8, (0, 0, -4.7), CREAM)
    for a in (125, 180, 235, 300, 340, 20):         # rail
        x, _, z = polar(a, 9.6)
        m.box((.8, 4, .8), (x, 21.8, z), BARK2, edges=None)
    for a, b in ((125, 180), (180, 235), (300, 340), (340, 20)):
        m.beam(polar(a, 9.6, 23), polar(b, 9.6, 23), .45, color=GOLD, edges=None)
    for k, (a, h) in enumerate(((250, 36), (190, 31))):                     # what is left of its crown
        m.chain(BARK2, [(*polar(a, 5, 15), 3), (*polar(a, 9.4, 25), 2.2), (*polar(a + 20, 9, h), 1.3)], BARK, edges=None)
        star(m, polar(a + 20, 9, h), 6, 8, 3, 3.2, [FERN, LIME, JADE], k * 30, .7, .6)
with m.push((ROCK[0], 0, ROCK[1])):
    for k, (w, h, y, c) in enumerate(((17, 7, -.5, BASALT), (15.4, 7, 6.5, RUST), (14, 5.5, 13.5, CLAY))):
        m.box((w, h, w), (0, y + h / 2, 0), c, (0, k * 8 - 8, 0), edges=False, bev=1.2, wild=.02)
    m.box((15.4, 1.5, 15.4), (0, 19.3, 0), OLIVE, (0, 5, 0), edges=False, bev=.5)
    for k, (x, z, y) in enumerate(((10.4, -7.4, 3.4), (10.8, -.6, 6.8), (10.8, 6, 10.2), (5, 10.4, 13.6), (-2, 10.4, 17))):     # steps
        m.box((6.4, y + .6, 6.4), (x, y / 2 - .3, z), [RUST, CLAY][k % 2], (0, k * 4 - 8, 0), edges=False, bev=.5)
        m.box((6.8, .9, 6.8), (x, y - .4, z), CREAM, (0, k * 4 - 8, 0), edges=None)
    m.beam((3.6, 20, -4), (4, 34, -4), .9, color=BARK2, edges=None)         # flag with a claw
    m.plate([(0, 0), (8.6, -1.4), (6.4, -3.4), (8.6, -5.6), (0, -6.4)], .4, (4.2, 33.4, -4), RED)
    for k in (-1, 0, 1):
        m.spike((7 + k * .9, 30.6, -4.3), (7 + k * 1.3, 28.2, -4.3), .9, .4, CREAM, sides=3)
    m.beam((-4, 20, -4), (-4, 23.4, -4), .7, color=BARK2, edges=None)       # telescope
    m.beam((-4, 23, -1.8), (-4, 25, -6.6), 1.5, color=GOLD, edges=None, end=1.3)
for k in range(9):                                  # planks on ropes
    x = -2.4 + k * 1.25
    sag = -((k - 4) ** 2) * -.07 - 1.1
    m.box((1, .5, 5), (x, 19.8 + sag, 1), [WOOD, BARK][k % 2], (0, 0, (k - 4) * 4), edges=None)
for s in (-1, 1):
    for a, b in (((-4, 23), (2.6, 21.4)), ((2.6, 21.4), (9, 23))):
        m.beam((a[0], a[1], 1 + s * 2.6), (b[0], b[1], 1 + s * 2.6), .45, color=GOLD, edges=None)
    for x in (-3.8, 8.8):
        m.box((.9, 4.6, .9), (x, 21.6, 1 + s * 2.6), BARK2, edges=None)
for k, (x, z) in enumerate(((1, -5), (5, 8))):
    star(m, (x, 0, z), 5, 5.4, 3.2, 2, [FERN, LIME, JADE], k * 20, -.3, .3)

# ---- small things
m = Model("dino_sprout", 111)                       # young horsetails, 2.6 high
for x, z, h in ((0, 0, 2.5), (.8, .5, 1.7), (-.7, .6, 1.3)):
    m.box((.34, h, .34), (x, h / 2, z), FERN, edges=None, top=.8)
    for k in (1, 2):
        m.box((1.4 - k * .3, .16, .34), (x, h * k * .36, z), LIME, (0, k * 75, 0), edges=None)
    m.spike((x, h - .1, z), (x, h + .8, z), .5, color=GOLD, sides=4, belly=.4)
m = Model("dino_pebbles", 113)
for i in range(3):
    m.rock((1.7 - i * .25, .9, 1.4 - i * .2), polar(i * 120, .9, -.12), [RUST, CREAM, BASALT][i], (0, i * 33, 0), edges=False)
m.box((.7, .7, .2), (0, .35, -1.55), BONE, (0, 0, 45), edges=None)
m = Model("dino_shell", 115)                        # somebody has hatched here, 2.6 wide
ring6 = [(math.cos(-i / 6 * math.tau), math.sin(-i / 6 * math.tau)) for i in range(6)]
with m.push((0, 0, 0), (0, 0, 8)):
    m.loft([[(x * .5, -.1, z * .5) for x, z in ring6], [(x * 1.05, .7, z * 1.05) for x, z in ring6], [(x * 1, 1.3 + (i % 2) * .6, z * 1) for i, (x, z) in enumerate(ring6)], [(x * .8, 1, z * .8) for x, z in ring6]], CREAM)
    m.box((.5, .5, .3), (0, .8, -.85), JADE, (0, 0, 45), edges=None)
    m.box((.4, .4, .3), (.8, .9, -.4), JADE, (0, -60, 45), edges=None)
m.box((1.3, .24, 1), (1.7, .12, -.6), CREAM, (10, 30, 6), edges=None, wild=.1)
m = Model("dino_bone", 117)                         # 3 long
m.beam((-.98, .5, 0), (.98, .45, .15), .5, color=BONE, edges=None)
for s in (-1, 1):
    for e in (-1, 1):
        m.box((.7, .7, .6), (s * 1.35, .45, e * .32 + s * .15), [BONE, BONE2][e > 0], edges=False, bev=.15)

# ---- the upper half of the rim, above the cliffs: 28 wide, 30 high
def height(name, seed, decor):
    m = Model(name, seed, ground=False, open_back=True, reach=8)
    r = m.rng
    for k, (y, h, color, edge) in enumerate(((-1, 10, RUST, CLAY), (9, 9, CLAY, CREAM), (18, 9, mix(RUST, ASH, .35), CLAY))):
        x = -14.0
        for w in ((10, 8, 10), (8, 11, 9), (11, 9, 8))[(k + seed) % 3]:
            deep = r.uniform(2.6, 5.4) + 1.5
            m.box((w + 1.3, h + .2, deep), (x + w / 2, y + h / 2, 1.5 - deep / 2), mix(color, SAND, r.uniform(0, .2)), (r.uniform(-2, 2), r.uniform(-4, 4), 0), edges=False, bev=.8, wild=.02)
            x += w
        for s, w in ((-1, r.uniform(11, 17)),):
            w2 = 28 - w
            m.box((w + .3, 1.9, 7.4), (-14 + w / 2, y + h - .3, -2.2), edge, (0, r.uniform(-3, 3), 0), edges=False, bev=.45)
            m.box((w2 + .3, 1.5, 6.2), (14 - w2 / 2, y + h - .6, -1.6), mix(edge, SAND, .5), (0, r.uniform(-3, 3), 0), edges=False, bev=.4)
    for k, (w, c) in enumerate(((10, OLIVE), (9, FERN), (9, OLIVE))):
        m.box((w + .3, 2.2 + k % 2 * .6, 7.6 - k % 2), (-14 + sum((10, 9, 9)[:k]) + w / 2, 28.8, -2), c, (0, r.uniform(-4, 4), 0), edges=False, bev=.6)
    decor(m, r)


def gardens(m, r):
    """A cave with a nest and plants on every ledge."""
    m.box((7, 6, 1.4), (-5, 13.4, -4.6), HOLE, edges=None, top=.75)
    egg(m, (-6.2, 10.6, -5.4), 3, "9adccf", JADE, (0, 0, 8), n=2)
    egg(m, (-3.6, 10.6, -5.4), 2.5, CREAM, RED, (0, 0, -9), n=2)
    for k, (x, y, long) in enumerate(((-12, 29.6, 9), (-7.4, 29.6, 6), (1, 29.6, 11), (6, 29.6, 7), (11.6, 29.6, 9), (9, 18, 7), (3.4, 18, 5), (-11, 8.8, 6), (7, 8.8, 7))):
        frond(m, [(x, y, -4), (x + .4, y + .7, -6.8), (x + r.uniform(-1, 1), y - long, -7.2)], 3.2, [FERN, LIME, JADE][k % 3], .5, .7)
    star(m, (8.6, 18.4, -4), 5, 5, 3.4, 2.2, [JADE, LIME], 10, .1, .5)


def leviathan(m, r):
    """Something that swam here when all this was the sea."""
    m.chain(BONE, [(-12, 7, -5.2, 1), (-7, 10.6, -5.4, 1.7), (-1, 12, -5.4, 2.2), (4.4, 15, -5.4, 2)], BONE2, edges=None)
    for k in range(5):
        x, y = -7.4 + k * 2.2, 10.6 + k * .7
        for s in (-1, 1):
            frond(m, [(x, y, -5.2), (x - .6, y + s * 3, -6.6), (x - 2, y + s * (5.4 - abs(k - 3) * .8), -5.4)], 1.1, BONE, .8, .8)
    m.box((8, 5, 2.4), (8.2, 17.4, -5.2), BONE, (0, 0, 20), edges=False, bev=.8)
    m.box((6, 1.5, 1.8), (9.6, 13.8, -5.2), BONE2, (0, 0, 8), edges=False, bev=.3)
    m.box((1.9, 1.9, .8), (6.9, 18, -6.5), HOLE, (0, 0, 45), edges=None)
    for k in range(4):
        m.spike((8 + k * 1.4, 15.8 + k * .5, -5.6), (8.2 + k * 1.4, 13.9 + k * .4, -5.6), 1, color="fff6e0", belly=.1, sides=3)
    for k, (x, long) in enumerate(((-12, 7), (-3, 9), (3, 6), (12, 9))):
        frond(m, [(x, 29.6, -4), (x + .4, 30.3, -6.8), (x + r.uniform(-1, 1), 29.6 - long, -7.2)], 3.4, [LIME, FERN, JADE][k % 3], .5, .7)


height("dino_high1", 3, gardens)
def sunken(m, r):
    with m.push((0, 0, -1.3)):                      # free of the blocks, or those count as hidden
        leviathan(m, r)


height("dino_high2", 8, sunken)

# ---- the great places
m = Model("dino_falls", 131, ground=False, reach=16)  # 58 wide, 70 high, in front of the high wall at z = 0; its lagoon lies around z = -37
for s in (-1, 1):
    for k, (w, h, d, y, c, c2) in enumerate(((19, 19, 20, -1, BASALT, CLAY), (18, 18, 16.6, 18, RUST, CREAM), (17, 17, 13, 36, CLAY, OLIVE), (16, 16, 10, 53, RUST, OLIVE))):
        j = k * 1.3 * (1 if s > 0 else .6)
        m.box((w, h, d), (s * (20 + j * .4), y + h / 2, -d / 2 + .6), c, (0, s * (k * 3 - 4), 0), edges=False, bev=2, wild=.03, top=.96)
        m.box((w * .55, h * .86, 6), (s * (14.6 + j), y + h * .42, -d - .6), mix(c, SAND, .25), (0, s * 9, 0), edges=False, bev=1.4, wild=.04)
        m.box((w + 2.4, 2.8, d + 2.6), (s * (20 + j * .4), y + h - .4, -d / 2 + .2), c2, (0, s * (k * 3 - 4), 0), edges=False, bev=.8)
    for k, (x, y, z, long) in enumerate(((14, 69, -10.6, 15), (24, 69, -10.6, 18), (19, 52.6, -14.4, 13), (17, 17.6, -21, 8))):
        frond(m, [(s * x, y, z + 2), (s * x, y + .6, z - 1.6), (s * (x + .6), y - long * (1 if s > 0 else .8), z - 2)], 4.6, [FERN, LIME, JADE][(k + (s > 0)) % 3], .9, .7)
m.box((26, 70, 6), (0, 34, -1), BASALT, edges=None)
m.box((30, 4, 12), (0, 69, -3), CLAY, edges=False, bev=1.2)
m.box((25, 8, 15), (0, 33, -8), RUST, edges=False, bev=1.6)     # the step in the middle
m.box((27, 2.4, 16.6), (0, 37, -8), CREAM, edges=False, bev=.8)
m.box((15, 21, 2), (0, 10.4, -4.4), HOLE, edges=None, top=.7)   # cave behind the water
stream(m, [(0, 71.4, -2, 14, 0), (0, 71, -9.6, 15, 0), (0, 67, -11, 15, 0), (0, 38.6, -12, 17, 0)], WATER, 1.6)
stream(m, [(0, 38.8, -7, 17, 0), (0, 38.8, -16.4, 20, 0), (0, 35, -18, 20, 0), (0, .2, -19.4, 22, 0)], WATER, 1.6)
for x, w, c in ((-4.4, 3, FOAM), (4.2, 3.6, FOAM)):
    stream(m, [(x, 71.9, -4, w, 0), (x, 71.5, -10, w, 0), (x, 67, -11.8, w, 0), (x, 40, -12.8, w * 1.3, 0)], c, 1)
    stream(m, [(x * 1.4, 39.6, -9, w, 0), (x * 1.4, 39.4, -17, w, 0), (x * 1.4, 35, -18.9, w, 0), (x * 1.4, .4, -20.4, w * 1.4, 0)], c, 1)
for k in range(5):                                  # foam where it lands
    m.gem((7 - k % 3, 3.4 - k % 2, 4.4), (-10 + k * 5, .6, -21 - k % 2 * 1.6), FOAM, sides=5)
for k in range(3):
    m.gem((6, 2.6, 3.4), (-6.4 + k * 6.4, 39, -13.4), FOAM, sides=5)
m.drum(22.5, .5, (0, 0, -37), "8fe0cf", sides=14, bev=0)
m.drum(20, .5, (0, .1, -37), WATER, (0, 9, 0), sides=14, bev=0)
m.drum(13, .5, (1, .2, -35), DEEP, (0, 20, 0), sides=12, bev=0)
for k in range(11):
    a = -125 + k * 25
    x, _, z = polar(a, 22.6)
    m.rock((9.4 - k % 3 * 2, 1.5 + k % 3 * .9, 4.4), (x, -.4, z - 37), [CREAM, CLAY, RUST, SAND][k % 4], (0, -a, 0), edges=False, bev=.5)
for k, (x, z, r) in enumerate(((-9, -48, 2.6), (-13, -43, 1.9), (10, -50, 2.3), (14, -41, 2.8))):
    m.drum(r, .3, (x, .5, z), [FERN, OLIVE][k % 2], (0, k * 30, 0), sides=7, bev=0)
    if k % 2 == 0:
        for j in range(4):
            m.spike((x, .6, z), (x + polar(j * 90, 1.3)[0], 2.2, z + polar(j * 90, 1.3)[2]), 1, color="f58ab0", sides=3)
for k, (x, z) in enumerate(((-24, -31), (25, -34), (19, -53), (-18, -55))):
    star(m, (x, 0, z), 5, 7.4, 4.6, 2.8, [FERN, LIME, JADE], k * 25, -.2, .4)

m = Model("dino_impact", 133)                       # where a star fell: radius 22, 27 high, open at the front
VIOLET, GLOW = "8a5cf0*", "7cf0e8*"
m.drum(22, .3, (0, .04, 0), ASH, sides=14, bev=0)
m.drum(17, .3, (0, .1, 0), NIGHT2, sides=12, bev=0)
m.drum(10.6, .3, (0, .16, 0), HOLE, sides=11, bev=0)
for k in range(11):                                 # broken ground, higher at the back
    a = 38 + k * 28.4
    h = 7.4 + 6 * math.sin(math.radians(k * 18)) + k % 2 * 2
    with m.push(polar(a, 18, -1), (0, -a, 0)):
        m.box((11, h + 2, 5), (0, h / 2 - .6, 0), [NIGHT, RUST, NIGHT3, CLAY][k % 4], (-24, 0, (k % 3 - 1) * 9), edges=False, bev=1, top=.66)
for k in range(8):
    a = k * 45 + 12
    m.crack([polar(a, 5, .34), polar(a + 9, 9.6, .34), polar(a - 4, 13.6, .34), polar(a + 3, 17, .34)], 1.7, VIOLET if k % 2 else GLOW, high=.16)
with m.push((0, 7.4, 1), (16, 30, 22)):
    m.gem((16, 14.6, 15), (0, 0, 0), NIGHT, sides=8, flat=.5)
    for k in range(5):
        a = k * 72
        m.rock((6.4, 4, 5), polar(a, 5.6, 2.4 - k % 2 * 5), [NIGHT2, NIGHT3][k % 2], (k * 30, -a, 20), edges=False, bev=.9)
        m.box((3.4, 2.4, 1.4), polar(a + 36, 7.3, -.4 + k % 2), [VIOLET, GLOW][k % 2], (10, -a - 36, 30), edges=None)
for k, (a, lean, h, w) in enumerate(((10, 1.5, 27, 5), (80, 6, 22, 4), (150, 5, 19, 4), (215, 7, 23, 4.4), (290, 6.4, 18, 3.6))):
    m.crystal(polar(a, 2.6, 9), polar(a, 2.6 + lean, h), w, [GLOW, "6a48c8", GLOW, VIOLET, "6a48c8"][k], sides=5)
for k, (a, r, h) in enumerate(((60, 12.6, 7), (130, 13, 9), (200, 13.4, 6), (262, 12.4, 8), (312, 13, 5))):
    m.crystal(polar(a, r, 0), polar(a, r + 2, h), 2.6, ["6a48c8", VIOLET, GLOW][k % 3], sides=5)

m = Model("dino_lookout", 135)                      # the hunters watch the herds from here, 27 high
for a in (45, 135, 225, 315):
    m.beam(polar(a, 7.4, -.3), polar(a, 4.6, 16), 1.5, color=BONE, edges=None)
    m.rock((3, 1.6, 3), polar(a, 7.4, -.2), BASALT, (0, a, 0), edges=None)
for k, y in enumerate((5.4, 10.8)):
    f = 4.9 - k * .8
    for s in (-1, 1):
        m.beam((-f - .8, y, s * f), (f + .8, y + .5 * s, s * f), .7, color=WOOD, edges=None)
        m.beam((s * f, y + .7, -f - .8), (s * f, y + .7 - .5 * s, f + .8), .7, color=BARK, edges=None)
for k in range(5):
    m.box((2.3, .8, 11.6 + k % 2), (-4.8 + k * 2.4, 16.3, 0), [WOOD, BARK][k % 2], edges=None)
for a in (45, 135, 225, 315):
    m.beam(polar(a, 6.6, 16.6), polar(a, 6, 22.6), .7, color=BARK2, edges=None)
for s in (-1, 1):
    m.box((9.6, 2.6, .5), (0, 18.3, s * 4.9), HIDE if s < 0 else CLAY, edges=None)
    m.box((.5, 2.6, 9.6), (s * 4.9, 18.3, 0), CLAY, edges=None)
m.box((3.4, 1.2, .3), (0, 18.4, -5.2), RED, (0, 0, 8), edges=None)
for a, c in ((0, HIDE), (90, "8d5233"), (180, HIDE), (270, "8d5233")):
    with m.push((0, 23.6, 0), (0, a, 0)):
        m.box((13, .6, 7.4), (0, .2, -3.5), c, (-28, 0, 0), edges=None, top=1)
with m.push((0, 27, -1), (8, 0, 0), .62):
    snout(m)
for k in range(5):                                  # ladder
    m.box((2.6, .5, .5), (0, 2 + k * 3.2, -6.9 + k * .5), WOOD, edges=None)
for s in (-1, 1):
    m.beam((s * 1.4, -.2, -7.3), (s * 1.4, 17, -4.9), .5, color=BARK2, edges=None)
m.box((1.2, 1.7, 1.2), (3.4, 21.4, -5), AMBER, edges=None)

m = Model("dino_arch", 137)                         # wind has cut a gate into the rock: 15 wide, 16 high
for s, h in ((-1, 0), (1, 1)):
    for k, c in enumerate((BASALT, RUST, CLAY)):
        m.box((11 - k * .8 + h, 6.2, 11 - k), (s * (13 - k * .9), 2.6 + k * 5.9, 0), c, (0, s * (8 + k * 9), 0), edges=False, bev=.8, wild=.02)
        m.box((12 - k * .8 + h, 1.3, 11.8 - k), (s * (13 - k * .9), 5.6 + k * 5.9, 0), [CLAY, CREAM, RUST][k], (0, s * (5 + k * 9), 0), edges=False, bev=.35)
m.box((20, 5.6, 9.4), (-6.4, 20, 0), CREAM, (0, 4, 7), edges=False, bev=1)
m.box((18, 5.2, 9), (7.4, 20.4, 0), SAND, (0, -6, -6), edges=False, bev=1)
m.box((24, 2.4, 10), (0, 23.8, 0), RUST, (0, 3, 1), edges=False, bev=.7)
m.box((15, 1.8, 8.4), (-2, 25.6, 0), OLIVE, (0, -5, 0), edges=False, bev=.5)
for k, (x, long) in enumerate(((-9, 7), (-5, 11), (1, 6), (5.4, 9))):
    frond(m, [(x, 25, -3.6), (x + .4, 25.4, -6), (x, 25 - long, -6.4)], 2.6, [FERN, LIME, JADE][k % 3], .4, .7)
star(m, (4, 26, 0), 5, 6, 4, 2.2, [FERN, LIME], 10, .1, .4)
m.chain(BONE, [(-16, 6, -5.9, .9), (-12.6, 9.4, -5.9, 1.3), (-9.4, 13, -5.4, 1)], edges=None)

# ---- on the walls and along the ways
m = Model("dino_ledge", 121, ground=False, open_back=True)
for i in range(-2, 3):
    deep = 7.5 - abs(i) * 1.5
    m.box((3.3, .8, deep), (i * 3, -.4, -deep / 2), [CREAM, SAND][i % 2], edges=False, bev=.25)
    m.box((3.2, 1, deep * .8), (i * 3, -1.25, -deep * .4), RUST, edges=None)
    m.box((3.1, 1.2, deep * .5), (i * 3, -2.3, -deep * .25), CLAY, edges=None)
for x, y in ((-3.4, -3.6), (2.6, -4.2)):
    frond(m, [(x, 0, -5), (x + .3, .3, -7.6), (x, y, -7.8)], 1.9, [FERN, LIME][x > 0], .3, .7)
m = Model("dino_basket", 123, ground=False)         # hanging nest
m.box((.3, 4, .3), (0, -2, 0), BARK2, edges=None)
for k in range(3):
    m.beam((0, -3, 0), polar(k * 120, 1.5, -4.8), .2, color=WOOD, edges=None)
m.drum(.9, 1.2, (0, -5.3, 0), BARK, sides=7, top=1.9, bev=0)
for k in range(5):
    m.spike(polar(k * 72, 1.3, -4.9), polar(k * 72, 2.6, -4.2), .5, color=WOOD, sides=3)
egg(m, (-.4, -5, -.2), 1.7, CREAM, JADE, (0, 0, 10), sides=6, n=2)
egg(m, (.6, -5, .4), 1.4, "9adccf", BONE, (0, 0, -14), sides=6, n=0)
m = Model("dino_post", 125)                         # bones; the lantern hangs at (0, 8.1, -2)
m.rock((2.6, 1.2, 2.6), (0, -.1, 0), RUST, edges=False, bev=.25)
bone(m, (0, 1.4, 0), (0, 7.2, 0), 1)
m.box((1.7, .5, 1.7), (0, 4.4, 0), HIDE, edges=None)
m.beam((0, 8.3, 1), (0, 8.5, -2.6), .6, color=BARK2, edges=None)
with m.push((0, 8.9, .2), (0, 0, 0), .45):
    m.box((4, 3.6, 4), (0, 1.2, .6), BONE, edges=False, bev=.7, top=.8)
    m.box((3, 2.2, 3.4), (0, .8, -2.6), BONE2, edges=False, bev=.5, top=.8)
    for s in (-1, 1):
        m.box((.8, 1.5, 1.5), (s * 1.8, 1.6, .2), HOLE, (45, 0, 0), edges=None)
        m.spike((s * 1.4, 2.6, 1), (s * 3, 6.4, 1.6), 1.4, color=RUST)
m = Model("dino_lantern", 127, ground=False)        # ribs around a light of 1 x 1.5 x 1 at y = -1.8
m.box((.2, .6, .2), (0, -.3, 0), BARK2, edges=None)
m.box((1.3, .6, 1.3), (0, -.8, 0), BONE2, top=.6, edges=False)
m.box((1.2, .4, 1.2), (0, -2.8, 0), BONE2, edges=None)
for i in range(6):
    a = i * 60 + 30
    frond(m, [polar(a, .4, -.9), polar(a, 1.25, -1.7), polar(a, .5, -2.9)], .34, BONE, .3, 1)
