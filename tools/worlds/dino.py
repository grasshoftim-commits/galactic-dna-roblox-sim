"""The dinosaur planet: a valley of layered sandstone full of fossils, with monkey puzzle trees,
giant bones, nests, tar, hot terraces and the skull of the king of all T-rexes."""
from wild import *

BASALT, ASH = "4c3e44", "7d6a68"
RUST, CLAY, CREAM, SAND = "a9522f", "d5803f", "f0c98c", "deab66"
BONE, BONE2, OLD = "f6e9cb", "d3bd8e", "a98f66"
JADE, FERN, OLIVE, LIME = "1c7462", "36914a", "7c9c36", "b6d24c"
BARK, BARK2, WOOD, HIDE = "8a5a3a", "5a3c30", "b98450", "a4643c"
HOLE, TAR, RED = "2b2026", "241f30", "c8402e"
AMBER, LAVA, CYAN = "ffc46a*", "ff9450*", "92eef0*"
GOLD = "f0a032"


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
    """Hole in the wall: somebody is at home."""
    m.box((8.4, 6.6, 1.2), (-3, 9, -4), HOLE, top=.8, edges=None)
    for k, (x, y, w, h, a) in enumerate(((-7.6, 8.4, 2.4, 7.6, 8), (1.8, 8.4, 2.4, 7.4, -9), (-3, 13.2, 9.6, 2.2, 3))):
        m.box((w, h, 3.4), (x, y, -4.4), [CREAM, SAND, CREAM][k], (0, 0, a), edges=False, bev=.5)
    for x, y in ((-5, 9.4), (-1.6, 8.2)):
        for s in (-.55, .55):
            m.box((.6, .9, .4), (x + s, y, -4.7), AMBER, (0, 0, s * 30), edges=None)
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
for k in range(3):
    m.gem((3, 3.6, 3), polar(k * 120 + 30, 11 - k, 48 + k * 4), GOLD, sides=5)

m = Model("dino_horsetail", 39)                     # 34 high
for i in range(4):
    a, out = math.degrees(-i * 2.1) + 180, 4 if i else 0
    x, _, z = polar(a, out)
    tall = 34 * (1 - i * .17)
    for k in range(3):
        h = tall / 3
        m.drum(1.15 - k * .14, h, (x, h * (k + .5), z), [JADE, FERN][(i + k) % 2], sides=5, bev=0)
        for j in range(5 if k < 2 else 0):
            b = j * 72 + k * 36 + i * 20
            q = polar(b, 1)
            far = 4.6 - k * 1.2 - i * .4
            m.spike((x + q[0] * .6, h * (k + 1) - .6, z + q[2] * .6), (x + q[0] * far, h * (k + 1) + 2.4, z + q[2] * far), 1.1, .5, LIME, belly=.3, sides=3)
    m.spike((x, tall - .3, z), (x, tall + 4.4, z), 2.2, color=AMBER if i == 0 else GOLD, sides=5, belly=.4)

# ---- bones
m = Model("dino_longneck", 41)                      # 30 high, runs along z, its head at the front
H = 30
spine = [(0, H * .97, -21), (0, H * .85, -18.6), (0, H * .72, -16), (0, H * .6, -12.6), (0, H * .5, -9.4), (0, H * .46, -5), (0, H * .46, 0), (0, H * .45, 5),
         (0, H * .36, 10.4), (.8, H * .24, 14.6), (2, H * .12, 18), (6, .6, 23)]
for i in range(1, len(spine)):
    w = 2.6 - abs(i - 6) * .2
    m.beam(spine[i - 1], spine[i], w * .7, color=BONE2, edges=None)
    if i < 11:
        x, y, z = spine[i]
        m.box((w * 1.25, w * 1.1, w * 1.2), (x, y, z), BONE, (30 if i < 5 else 0, 0, 0), edges=False, bev=.35)
        m.spike((x, y + w * .3, z), (x, y + w * 1.5, z + 1.2), w * .6, w, BONE2, belly=.1)
for i in range(5):
    z, y = -7 + i * 3.4, H * .46
    w = 6.4 - abs(i - 2) * .8
    for s in (-1, 1):
        frond(m, [(0, y, z), (s * w, y * .84, z), (s * w * 1.02, y * .45, z + .4), (s * w * .5, y * .1, z + .8)], 1.2, BONE, 1, 1)
for s in (-1, 1):
    bone(m, (s * 4.4, H * .42, -9), (s * 5.4, 6, -11), 1.6)
    bone(m, (s * 5.4, 6, -11), (s * 5.6, 1, -9.6), 1.4)
    bone(m, (s * 4.2, H * .38, 9), (s * 5.6, 6.4, 7.6), 1.7)
    bone(m, (s * 5.6, 6.4, 7.6), (s * 5.6, 1, 10.4), 1.5)
    m.box((3, 1.2, 4), (s * 5.6, .5, -10.4), BONE2, edges=False, bev=.3)
    m.box((3, 1.2, 4), (s * 5.6, .5, 9.8), BONE2, edges=False, bev=.3)
m.box((7, 1.6, 4), (0, H * .44, 9), BONE2, edges=False, bev=.4)
with m.push((0, H * .99, -24), (-11, 0, 0)):
    m.box((4.6, 3.6, 5), (0, .4, 0), BONE, bev=.9, top=.8)
    m.box((3.6, 1.8, 4.6), (0, -.2, -4.2), BONE, edges=False, bev=.5)
    m.box((3.2, .8, 7), (0, -2.2, -2.4), BONE2, (-10, 0, 0), edges=False, bev=.2)
    m.box((2.4, 2, 2.6), (0, 2.6, -1), BONE2, edges=False, bev=.6, top=.6)
    for s in (-1, 1):
        m.box((.7, 1.7, 1.7), (s * 2.1, .8, -.8), HOLE, edges=None)
        m.box((.8, .9, .9), (s * 2.14, .8, -.8), CYAN, edges=None)
star(m, (1, 0, 0), 5, 4.6, 2.4, 1.6, [FERN, LIME], 10, -.3, .3)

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
        m.box((1.5, 1.6, 1.6), (s * 5.2, 1.4, -2.7), AMBER, (45, 0, 0), edges=None)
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

m = Model("dino_bones", 49)                         # lost bone, 8 long
with m.push((0, .8, 0), (4, 0, 0)):
    m.beam((0, 0, -3.2), (0, 0, 3.2), 1.3, color=BONE, edges=None)
    for s in (-1, 1):
        for e in (-1, 1):
            m.gem((1.9, 1.7, 1.9), (e * .75, .1, s * 4.1), [BONE, BONE2][e > 0], sides=5)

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
m.box((3.4, 3, 3.2), (0, 6.6, 0), OLIVE, (0, 10, 0), edges=False, bev=.7)
m.box((2.6, 1.3, 1.6), (0, 6, -2.1), LIME, (0, 10, 0), edges=False, bev=.3)
for s in (-1, 1):
    m.box((1, 1.2, .5), (s * .85 + .2, 7.2, -1.6), "fff8e6", (0, 10, 0), edges=None)
    m.box((.5, .7, .5), (s * .75 + .3, 7.1, -1.8), HOLE, (0, 10, 0), edges=None)
m.spike((0, 7.6, .4), (.2, 10.4, 0), 3.6, color=CREAM, sides=6, belly=.05, foot=1)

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
m.drum(4.4, 1.6, (0, y + .6, 0), BARK2, sides=8, top=1.15, bev=0)     # the nest of a flying lizard
for k in range(5):
    m.spike(polar(k * 72, 3.6, y + .6), polar(k * 72, 6.4, y + 3.4), 1, color=WOOD, sides=3)
egg(m, (-1, y + .8, -.6), 3.8, "9adccf", JADE, (0, 0, 9), n=2)
egg(m, (1.6, y + .8, .8), 3.2, CREAM, RED, (6, 0, -12), n=2)

m = Model("dino_crater", 59)                        # radius 13
m.drum(13, .3, (0, .04, 0), ASH, sides=12, bev=0)
m.drum(8.4, .3, (0, .1, 0), HOLE, sides=10, bev=0)
for k in range(9):
    a = k * 40
    with m.push(polar(a, 10.4, .3), (0, -a, 0)):
        m.box((8.4, 4 + k % 3 * 1.3, 3.2), (0, .6, 0), [BASALT, RUST, ASH][k % 3], (-28, 0, (k % 3 - 1) * 10), edges=False, bev=.6, top=.8)
for k in range(5):
    a = k * 72 + 20
    m.crack([polar(a, 2, .3), polar(a + 9, 5, .3), polar(a - 5, 8.4, .3)], 1.1, LAVA, high=.14)
with m.push((0, 2.8, 0), (28, 30, 34)):
    m.gem((7.4, 6.6, 7), (0, 0, 0), BASALT, sides=7, flat=.5)
    m.box((3, 3, 3), (1.6, 2.2, -1.6), ASH, edges=False, bev=.6)
    for k in range(3):
        m.box((2.2, 1.5, 1.2), polar(k * 120 + 20, 3, .4), LAVA, (20, -k * 120 - 20, 30), edges=None)
    m.crystal((0, 2, 0), (.5, 6.4, 0), 2, CYAN, sides=5)
    m.crystal((-1, 2, .6), (-3, 5, 1), 1.4, CYAN, sides=5)

m = Model("dino_amber", 61)                         # the clear block around it is a part of the game: 10 x 19 x 13
for k in range(6):
    a = k * 60 + 15
    m.rock((5, 2.6 + k % 2 * 1.8, 4.2), polar(a, 7, -.3), [RUST, BASALT, CLAY][k % 3], (0, -a, 0), edges=False, bev=.6)
for k, (a, h) in enumerate(((30, 8.4), (150, 6), (265, 7.4))):
    m.crystal(polar(a, 6.4, 0), polar(a, 8.6, h), 3, AMBER if k != 1 else GOLD, sides=5)
with m.push((0, 1.2, .6), (0, 8, 0)):               # a small raptor, caught while it ran
    SKIN, BELLY = "3f9c6e", "d9e08a"
    m.box((2.6, 3, 6), (0, 5.4, .2), SKIN, (10, 0, 0), edges=False, bev=.6)
    m.chain(SKIN, [(0, 6, 2.6, 1.8), (0, 7.4, 4.6, 1.1), (0, 9.6, 5.4, 0)], edges=False)
    m.beam((0, 6, -2.2), (0, 9.4, -3), 1.7, color=SKIN, edges=False)
    m.box((2.3, 2.1, 3), (0, 10.2, -3.4), SKIN, edges=False, bev=.5)
    m.box((1.7, 1, 1.8), (0, 9.8, -5.2), BELLY, edges=False, bev=.3)
    for s in (-1, 1):
        m.box((.3, .8, .8), (s * 1.2, 10.5, -3.8), "fff8e6", edges=None)
        m.chain(SKIN, [(s * 1, 5, 1, 1.3), (s * 1.3, 2.8, -.2 + s, .9), (s * 1.3, .8, 1 + s, .8)], edges=None)
        m.beam((s * 1, 6, -2), (s * 1.4, 4.8, -3.8), .6, color=BELLY, edges=None)
    for k in range(4):
        m.spike((0, 7 + k * .2, 1.6 - k * 1.2), (0, 8.8 + k * .3, 2.4 - k * 1.2), .9, color=RED, sides=3)
star(m, polar(190, 7.6, 0), 5, 5, 2.6, 1.6, [FERN, JADE], 0, -.2, .3)

m = Model("dino_tar", 63)                           # radius 22; somebody got stuck
for k in range(11):
    a = k * 32.7
    m.rock((m.rng.uniform(7, 11), m.rng.uniform(.9, 2.2), 5), polar(a, 21.4, -.3), [RUST, BASALT, ASH][k % 3], (0, -a, 0), edges=False, bev=.4)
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

m = Model("dino_ammonite", 65)                      # shell of stone, 20 high, stands on its edge
m.rock((13, 4, 9), (0, -.4, 0), BASALT, (0, 22, 0), edges=False, bev=.8)
m.rock((6, 2.6, 5), (6, -.4, -3.4), RUST, (0, 50, 0), edges=False, bev=.6)
with m.push((0, 10.4, 0), (7, 0, 0)):
    for i in range(12):
        k = .86 ** i
        w = 5.4 * k
        with m.push((0, 0, 0), (0, 0, math.degrees(i * .68 + .6))):
            m.box((w * 1.3, w, w * .9 + 1), (0, 7.2 * k, 0), [CREAM, CLAY][i % 2], edges=False, bev=w * .18)
            if i < 8:
                m.box((w * .3, w * 1.1, w * .9 + 1.7), (0, 7.3 * k, 0), [RUST, BONE][i % 2], edges=None)
    for s in (-1, 1):
        m.box((3, 3, 1.4), (0, 0, s * 1.3), CYAN, (0, 0, 45), edges=None)
star(m, (-6, 0, -4), 5, 4, 2.2, 1.3, [FERN, LIME], 0, -.3, .3)

m = Model("dino_dig", 67)                           # 24 wide, 18 deep, tent and table behind it
m.box((24, .3, 18), (0, .03, 0), "7c4a38", edges=None)
m.box((20, .3, 14), (0, .1, 0), CLAY, edges=None)
for k in range(8):
    x = -8 + k * 2.2
    z = math.sin(k * .7) * 1.2
    m.box((1.7, 1.5, 1.7), (x, .7, z), [BONE, BONE2][k % 2], edges=False, bev=.3)
    if 1 <= k <= 5:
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

m = Model("dino_log", 69)                           # hollow trunk 16 long along x; dragonfly at 12
with m.push((0, 2.4, 0), (0, 6, 2)):
    for k in range(3):
        m.drum(2.9 - k % 2 * .2, 5.6, (-5.4 + k * 5.4, 0, 0), [BARK2, BARK][k % 2], (k * 20, 0, 90), sides=8, bev=0)
    m.drum(2.1, 16.6, (0, 0, 0), HOLE, (0, 0, 90), sides=7, bev=0)
    m.box((9, 1, 4), (1, 2.7, 0), OLIVE, edges=False, bev=.3)
    m.beam((3, 1, 0), (6.4, 7, -2), 1.5, color=BARK2, edges=None, end=.6)
    for x, y, w, c in ((-6, 1.2, 2.8, AMBER), (-3.6, 2, 2.2, GOLD), (-1.2, 1, 2.6, AMBER)):
        m.box((w, .8, 2.4), (x, y, -3), c, edges=False, bev=.3, top=.7)
    star(m, (6, 2.6, .6), 5, 3.6, 2, 1, [FERN, LIME], 0, .2, .2)
with m.push((-2, 12, 0), (8, 40, 0)):
    m.beam((0, 0, -1), (0, 0, 7.6), 1, color=CYAN, edges=None, end=.5)
    m.box((2, 2, 3.2), (0, 0, -2), JADE, edges=False, bev=.5)
    m.box((1.6, 1.4, 1.4), (0, .1, -4.2), OLIVE, edges=False, bev=.3)
    for s in (-1, 1):
        m.gem((1.3, 1.5, 1.3), (s * 1, .4, -4.3), RED, sides=5)
        for k in range(2):
            frond(m, [(s * .6, .9, -2.6 + k * 1.8), (s * 4, 1.5, -3.4 + k * 3), (s * 7.6, .9, -3.6 + k * 4)], 1.9, "d8f4ee", .2, .5)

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
for i in range(4):
    (low, y0), (high, y1) = EDGES[i], EDGES[i + 1]
    n = 9 - i
    for k in range(n):
        a = -105 + (k + .5) * 210 / n
        wide = 2 * low * math.sin(math.radians(105 / n)) + 10
        lean = math.degrees(math.atan2(low - high, y1 - y0))
        out = m.rng.uniform(0, 10)
        mid = (low + high) / 2 - 14 + out
        with m.push(polar(a, mid, (y0 + y1) / 2), (0, -a, 0)):
            m.box((wide, math.hypot(low - high, y1 - y0) + 10, 34), (0, 0, 0), [BASALT, RUST, ASH, "5d4440"][(k * 2 + i) % 4], (lean, 0, m.rng.uniform(-4, 4)), edges=False, bev=7, top=(high / low * 1.05, .9))
for k in range(9):
    a = -105 + (k + .5) * 210 / 9
    m.rock((34, 20 + k % 3 * 8, 20), polar(a, 42, 214), [ASH, BASALT][k % 2], (0, -a, 0), edges=False, bev=4)
m.drum(38, 6, (0, 224, 0), LAVA, sides=9, bev=0)
for a, n in ((-36, 4), (-11, 3), (15, 4), (40, 2)):
    pts = []
    for i in range(n + 1):
        r, y = EDGES[4 - i]
        pts.append(polar(a + math.sin(i * 1.7 + a) * 5, r + 15, y + 10))
    for i in range(n):
        m.beam(pts[i], pts[i + 1], 9 + i * 2.4, 9, LAVA, edges=None)
for a in (-62, -24, 28, 66):                        # old vents on its slope
    m.spike(polar(a, 128, 50), polar(a, 152, 96), 26, color="5d4440", sides=5, tip=RUST)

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
bone(m, (-7, 26, -19), (8, 31, -18.4), 2.6)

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
    m.box((3, 9, 2), (s * 24, 66, -4), HOLE, edges=None)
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
    for k in range(3):                              # old scars
        m.box((1.4, 12 - k * 2, 2), (s * 36.2 if k else s * 36, 62 - k, -8 + k * 4), OLD, (25, 0, 0), edges=None) if s > 0 else None
for i in range(-2, 3):
    m.spike((i * 8.6, 41, -52), (i * 8.6, 41 - (14 if i % 2 == 0 else 9), -54), 7, color=FANG, belly=.1)
for k in range(4):                                  # spikes at the back of his head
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
for k in range(5):
    m.box((20, .5, 7), (0, .34, 6 - k * 13), ["b5523e", "a34638"][k % 2], (0, 3 - k % 2 * 6, 0), edges=None)
m.drum(11, 4, (0, 2, 12), BASALT, sides=10, top=.9, bev=0)
for k in range(7):
    a = k * 51.4
    m.spike(polar(a, 9, 2)[:2] + (polar(a, 9)[2] + 12,), (polar(a, 14)[0], 8, polar(a, 14)[2] + 12), 4, color=[BONE, BONE2][k % 2], belly=.1)
egg(m, (0, 3.2, 12), 17, CREAM, LAVA, sides=9, n=8)

# ---- what moves over the horizon
m = Model("dino_titan", 91, ground=False, reach=16) # living giant that eats over the cliffs, 125 high
SKIN, SKIN2, PALE = "5f9c84", "3d6c60", "d7d7a0"
for x in (-9, 9):
    for z in (-12, 15):
        m.box((9.6, 40, 10), (x, 18, z), SKIN2, edges=False, bev=2)
m.box((28, 28, 46), (0, 47, 2), SKIN, bev=8)
m.box((23, 7, 38), (0, 33, 2), PALE, edges=False, bev=2)
m.box((19, 9, 32), (0, 62, 1), SKIN2, edges=False, bev=3, top=.7)
neck = [(0, 52, -14, 18), (3, 76, -30, 14), (8.4, 96, -36, 11.4), (14, 112, -42, 10)]
m.chain(SKIN, neck, SKIN2)
for k in range(8):
    t = k / 7
    a = V((0, 66, 14)).lerp(V((10, 104, -33)), t) if k > 3 else V((0, 65, 16 - k * 9))
    if k > 3:
        a = V(((k - 3) * 2.2, 62 + (k - 3) * 11.6, -19 - (k - 4) * 4.6))
    m.spike(a, a + V((0, 9 - k * .6, 6)), 5, 3, GOLD, belly=.2)
with m.push((14, 112, -42), (0, 16, 0)):
    m.box((11, 10, 13), (0, 3, -4), SKIN, bev=2.6)
    m.box((9, 5.4, 10), (0, 1.4, -13), PALE, edges=False, bev=1.6)
    m.box((8, 2, 10), (0, -3, -11), SKIN2, (-9, 0, 0), edges=False, bev=.6)
    m.box((5, 6, 8), (0, 9, -3), SKIN2, edges=False, bev=1.6, top=.6)
    for s in (-1, 1):
        m.box((1, 3.4, 3.4), (s * 5.5, 5, -6.4), "fff8e6", edges=None)
        m.box((1, 2, 1.8), (s * 5.8, 4.8, -7), HOLE, edges=None)
    frond(m, [(2, -1, -15), (10, 1, -17), (18, -5, -19)], 5, LIME, .8, .5)
    frond(m, [(-2, -1, -15), (-9, 0, -18), (-14, -7, -18)], 5, FERN, .8, .5)
m.chain(SKIN, [(0, 48, 22, 15), (5, 36, 42, 10), (14, 22, 62, 6), (22, 16, 78, 0)], SKIN2)

m = Model("dino_flyer", 93, ground=False)           # flying lizard, 60 wide
m.box((4.4, 3.8, 12), (0, 0, 0), CLAY, edges=False, bev=1)
m.box((3, 3, 8), (0, 1.4, -8), CREAM, (11, 0, 0), edges=False, bev=.7)
m.spike((0, 2.2, -11), (0, 1.2, -20), 2, 1.8, GOLD, belly=.1)
m.spike((0, 1.2, -11), (0, -.4, -18), 1.5, 1, RUST, belly=.1)
m.spike((0, 3, -8), (0, 8.6, .6), 2.6, 1, RED, belly=.3)
for s in (-1, 1):
    m.box((.5, .9, .9), (s * 1.5, 2.6, -9.4), HOLE, edges=None)
    tip, elbow, hip, neck = V((s * 30, 6, 6)), V((s * 15, 7.4, -7)), V((s * 1.4, .2, 6)), V((s * 1.6, .8, -5))
    for tri, c in (((neck, elbow, hip), CLAY), ((elbow, V((s * 15, 4, 5)), hip), RUST), ((elbow, tip, V((s * 15, 4, 5))), CLAY)):
        m.loft([[p + V((0, .35, 0)) for p in tri], [p - V((0, .35, 0)) for p in tri]], c)
    m.beam(neck, elbow, 1.5, color=CREAM, edges=None)
    m.beam(elbow, tip, 1.3, color=CREAM, edges=None, end=.4)
    m.spike(elbow, elbow + V((s * 1, .6, -3.4)), 1, color=HOLE, sides=3)
    m.beam((s * 1.2, -1, 5), (s * 2, -1.6, 10), 1, color=RUST, edges=None)

m = Model("dino_mesa", 95, ground=False, reach=30)  # table mountain, 150 wide and 120 high
for k, (c, c2) in enumerate(((RUST, CLAY), (CLAY, CREAM), (CREAM, OLIVE))):
    w, h = 150 - k * 28, 40
    c, c2 = mix(c, "d8a096", .35), mix(c2, "d8a096", .3)
    with m.push((k * 5, k * 40 - 6, 0), (0, k * 9, 0)):
        for j in range(3):
            m.box((w * .36, h * .86 + j % 2 * 3, w * .7 + j % 2 * 8), ((j - 1) * w * .33, h * .42, 0), c, edges=False, bev=4)
        m.box((w + 4, 8, w * .72 + 8), (0, h * .92, 0), c2, edges=False, bev=2.4)

# ---- three places to run to
m = Model("dino_hatchling", 101)                    # baby T-rex that looks out of its egg, 25 high
S1, S2, S3 = "6cb848", "3f8a44", "f2e7a0"
n = 9
ring9 = [(math.cos(-(i + .5) / n * math.tau), math.sin(-(i + .5) / n * math.tau)) for i in range(n)]
m.loft([[(x * 5, 0, z * 5) for x, z in ring9], [(x * 9, 4, z * 9) for x, z in ring9], [(x * 9.2, 7.6, z * 9.2) for x, z in ring9],
        [(x * 8.8, 9.6 + (i % 2) * 2.8 + (i % 3 == 0) * 1.2, z * 8.8) for i, (x, z) in enumerate(ring9)], [(x * 7.8, 9, z * 7.8) for x, z in ring9]], CREAM)
for k in range(7):
    a = k * 51.4 + 10
    m.box((2.6 - k % 3 * .5, 2.6 - k % 3 * .5, .8), polar(a, 8.4, 4.2 + k % 2 * 2.4), [RED, GOLD][k % 2], (0, -a, 45), edges=None)
m.crack([polar(-20, 8.9, 10.4), polar(-28, 9, 7.6), polar(-16, 9.1, 5.4), polar(-24, 8.9, 3)], .8, AMBER, polar(-20, 1), .3)
m.crack([polar(32, 8.9, 9.6), polar(26, 9, 6.8), polar(36, 9, 4.6)], .7, AMBER, polar(32, 1), .3)
m.box((10, 8, 9), (0, 10.4, .6), S1, bev=2)
m.box((7, 6, 2), (0, 10.6, -3.8), S3, edges=False, bev=.6)
with m.push((0, 17.4, -1), (-4, 0, 7)):
    m.box((12.6, 9, 10.6), (0, 1, .6), S1, bev=2.4)
    m.box((9.6, 4.4, 6), (0, .2, -6.4), S1, bev=1.4)
    m.box((8.8, 1.6, 6.6), (0, -4.2, -5), S3, (-10, 0, 0), edges=False, bev=.5)
    m.box((7.4, 2, 5), (0, -2.7, -5.4), "8c3a30", edges=None)
    m.box((4, .7, 4.4), (0, -3.3, -6.6), "f08a8a", (-10, 0, 0), edges=None)
    for s in (-1, 1):
        m.box((3.6, 4.4, 1.6), (s * 3.9, 3.2, -4.8), "fffaf0", bev=.6)
        m.box((2, 2.8, 1), (s * 3.5, 3, -5.7), HOLE, edges=False, bev=.3)
        m.box((.8, .9, .5), (s * 3.1, 3.8, -6.3), "ffffff", edges=None)
        m.box((4.2, 1, 2), (s * 3.9, 6, -5), S2, (0, 0, s * 10), edges=False, bev=.25)
        m.box((.8, .8, .5), (s * 1.8, 1.4, -9.5), HOLE, edges=None)
        m.spike((s * 3.4, -1.8, -8.4), (s * 3.4, -3.8, -8.5), 1.3, color=FANG, belly=.1)
        m.spike((s * 1.2, -1.8, -9), (s * 1.2, -3.2, -9), 1, color=FANG, belly=.1, sides=3)
    for k in range(3):
        m.box((5 - k, .8, 1.8), (0, 5.5, 1 + k * 2.4), S2, edges=None)
    ring7 = [(math.cos(-i / 7 * math.tau), math.sin(-i / 7 * math.tau)) for i in range(7)]   # his hat
    m.loft([[(x * 5.8 + 1, 5 - (i % 2) * 1.3, z * 5.4 + 1.6) for i, (x, z) in enumerate(ring7)], [(x * 4.6 + 1.3, 8, z * 4.4 + 1.8) for x, z in ring7], [(x * 1.6 + 1.8, 10.4, z * 1.6 + 2) for x, z in ring7]], CREAM)
    m.box((2, 2, .8), (1.6, 7.4, -2.6), RED, (-24, 0, 45), edges=None)
for s in (-1, 1):
    m.chain(S1, [(s * 5, 11.6, -3.4, 2.4), (s * 6.4, 11.4, -7.4, 2), (s * 6, 10.6, -9.4, 1.8)], S2, edges=False)
    for k in (-1, 0, 1):
        m.spike((s * 6 + k * .8, 10.6, -9.6), (s * 6 + k * 1.1, 9, -10.8), .8, color=BONE, sides=3)
for k, (a, d, h) in enumerate(((35, 12.4, 3), (-40, 12, 2.4), (100, 12.6, 2.6), (200, 12, 3))):     # pieces of the shell
    with m.push(polar(a, d, h * .3), (24, -a, 20)):
        m.box((4.6, .6, 3.8), (0, 0, 0), CREAM, edges=None, wild=.12)
for k in range(8):
    a = k * 45 + 20
    m.box((9, 1.8, 2), polar(a, 10.6, .7 + k % 2 * .8), [BARK, WOOD, BARK2][k % 3], (0, -a + 10, (k % 3 - 1) * 8), edges=None)
star(m, polar(140, 12, 0), 5, 5, 3, 1.8, [FERN, LIME], 0, -.3, .3)
star(m, polar(-75, 12.4, 0), 5, 4.4, 2.6, 1.6, [JADE, LIME], 20, -.3, .3)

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
        snout(m, glow=AMBER)
with m.push((0, 0, -6)):                            # fire with a roast for giants
    for k in range(7):
        m.rock((2, 1.4, 1.7), polar(k * 51.4, 3.2, -.1), [ASH, BASALT][k % 2], (0, k * 40, 0), edges=False, bev=.3)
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
    for x, y, a in ((-2.6, 2.6, 20), (0, 2.2, 0), (2.4, 2.6, -15)):                # hunters with spears
        m.box((.5, 1.7, .4), (x, y, -.3), HOLE, edges=None)
        m.box((.7, .7, .4), (x, y + 1.3, -.3), HOLE, edges=None)
        m.beam((x - .9, y + .2, -.35), (x + .9, y + 1.1, -.35), .24, .3, HOLE, edges=None)
    m.box((1.5, 1.5, .4), (-2.8, 9.2, -.3), RED, (0, 0, 45), edges=None)
with m.push((-11.6, 4, -1), (14, 62, 0)):           # the first wheel
    m.drum(4.2, 1.8, (0, 0, 0), ASH, (90, 0, 0), sides=10, bev=.3)
    m.drum(1.3, 2.4, (0, 0, 0), HOLE, (90, 0, 0), sides=6, bev=0)
    for k in range(4):
        m.box((.6, 2.2, 2.1), (math.sin(k * 1.571 + .4) * 2.8, math.cos(k * 1.571 + .4) * 2.8, 0), BASALT, (0, 0, -k * 90 - 23), edges=None)
m.drum(1.5, 7, (-7.4, 1.3, -11), BARK, (0, 30, 90), sides=7, bev=0)       # seat
m.drum(1.1, 7.1, (-7.4, 1.3, -11), WOOD, (0, 30, 90), sides=6, bev=0)
m.drum(1.6, 2.2, (7.4, 1, -10.6), BARK, sides=7, bev=0)
m.beam((9, -.3, 5), (10.6, 11, 3.6), .5, color=WOOD, edges=None)            # spear
m.spike((10.5, 10.4, 3.7), (10.9, 13.6, 3.3), 1.4, .5, ASH, belly=.3)

m = Model("dino_stego", 105)                        # asleep for so long that grass grows on it; 46 long
S1, S2, S3 = "4f8f80", "346459", "d9c98e"
m.box((15, 11.6, 23), (0, 6, 1), S1, bev=3.6)
m.box((10, 5, 15), (0, 11.6, 1), S1, edges=False, bev=2, top=.7)
m.box((16, 2.6, 20), (0, 1.1, 1), S3, edges=False, bev=.6)
m.chain(S1, [(0, 6.4, -9, 8.4), (-1.6, 4.4, -14.4, 6.6), (-2.6, 3, -17, 6)], edges=True)
with m.push((-3.4, 2.9, -19.6), (0, 14, 0)):
    m.box((6.4, 5.4, 7), (0, 0, 0), S1, bev=1.4)
    m.box((4.8, 3.4, 4.4), (0, -.7, -4.8), S3, edges=False, bev=.9, top=.8)
    for s in (-1, 1):
        m.box((.5, .5, 1.9), (s * 3.15, .7, -1.4), HOLE, (12, 0, 0), edges=None)   # closed eyes
        m.box((1.4, .9, 3), (s * 2.7, 1.9, -1.2), S2, (0, 0, -s * 12), edges=False, bev=.25)
        m.box((.6, .6, .4), (s * 1, .2, -7), HOLE, edges=None)
for s in (-1, 1):
    m.box((6, 9, 9.4), (s * 8, 4.2, 7), S2, (0, 0, s * 5), edges=False, bev=2, top=.74)
    m.box((4.6, 2.4, 6), (s * 9.4, 1, 1.4), S2, edges=False, bev=.6)
    m.box((4.6, 7, 5), (s * 7.6, 3.4, -6.4), S2, edges=False, bev=1.4, top=.8)
    m.box((4, 2, 5), (s * 8.4, .9, -9.6), S2, edges=False, bev=.5)
    for z in (-12.3, 1.6):
        for k in (-1, 0, 1):
            x = s * (8.4 if z < 0 else 9.4) + k * 1.3
            m.spike((x, .7, z - (-.4 if z < 0 else 3)), (x, .4, z - (1.6 if z < 0 else 4.8)), 1.1, color=BONE, sides=3)
m.chain(S1, [(0, 6, 11, 8.6), (2.4, 4.2, 17, 6.4), (7.4, 2.8, 21.4, 4.6), (13.6, 2, 21, 3.2), (18, 2, 17.4, 2.4)], S2)
for k in range(4):                                  # thorns of the tail
    m.spike((15.4 + k % 2 * 2, 2.6, 19.6 - k % 2 * 1.8), (17 + k * 1.6, 8 - k % 2, 21 - (k // 2) * 6), 1.5, color=BONE, belly=.1)
plates = [(-.4, 8, -12, 3.4), (.2, 12.6, -7.6, 5.4), (0, 14.4, -2.6, 7.4), (0, 14.4, 3, 8), (.2, 12.8, 8.6, 6.4), (1.4, 8.8, 13.6, 4.4), (4.6, 5.8, 18.6, 3)]
for k, (x, y, z, h) in enumerate(plates):           # two rows of plates
    for s in (-1, 1):
        with m.push((x + s * 2.4, y - 1.6, z + s * 1.2), (0, 0, -s * 15)):
            m.plate([(-h * .3, 0), (-h * .55, h * .62), (0, h * 1.24), (h * .55, h * .62), (h * .3, 0)], 1, (0, 0, 0), [CLAY, GOLD][k % 2], (0, 90, 0))
            m.plate([(-h * .14, h * .2), (-h * .28, h * .62), (0, h * .98), (h * .28, h * .62), (h * .14, h * .2)], 1.3, (0, 0, 0), RUST, (0, 90, 0))
m.box((5, 1.2, 8), (5.2, 11.9, 2), OLIVE, (0, 8, -20), edges=False, bev=.4)
m.box((4, 1, 5), (-5.4, 11.8, 4), LIME, (0, -14, 22), edges=False, bev=.3)
star(m, (5.6, 12, 4), 5, 3.4, 2.2, 1.2, [FERN, LIME], 0, .2, .3)
for x, y, z in ((6, 12.6, -.6), (-5.6, 12.6, 2.6), (-6.4, 12, 5.4)):
    m.box((1.1, 1.1, 1.1), (x, y + .5, z), ["f07a9c", "fff0c0"][z > 2], (40, 0, 40), edges=None)
for k in range(3):
    star(m, [(-10.6, 0, -2), (11.6, 0, -4), (-9, 0, 13)][k], 5, 4, 2.4, 1.4, [FERN, LIME, JADE], k * 20, -.3, .3)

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
    for s in (-.8, .8):
        m.box((.9, 1.2, .5), (-5 + s, 13.6, -5.4), AMBER, (0, 0, s * 20), edges=None)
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

# ---- who lives here today
m = Model("dino_trike", 131)                        # three horns and a collar, 27 long, 15 high
T1, T2, T3 = "b8674a", "8a4a44", "f0cf9a"
m.box((11, 9.6, 14), (0, 7.6, 3.6), T1, bev=2.6)
m.box((8, 2.6, 11), (0, 12.6, 3.6), T2, edges=False, bev=.9, top=.7)
m.box((9, 2, 12), (0, 2.9, 3.4), T3, edges=False, bev=.4)
for k in range(3):
    m.box((8.4 - k, .9, 1.3), (0, 13.6, .6 + k * 3.2), GOLD, edges=None)
for s in (-1, 1):
    for z in (-1, 8):
        m.box((3.8, 5.6, 4), (s * 3.8, 2.5, z), T2, edges=False, bev=.6, top=1.1)
        m.box((3.4, 1, 1), (s * 3.8, .5, z - 2.2), T3, edges=None)
m.chain(T1, [(0, 8.4, 10, 5), (1, 6, 14, 3.2), (3, 4.4, 17, 0)], T2, edges=False)
with m.push((0, 8.4, -6), (5, 0, 0)):
    for i in range(-2, 3):                          # collar
        with m.push((0, 0, .6), (0, 0, i * 36)):
            m.box((5.2, 8, 1.8), (0, 4.4, 0), [T2, T1][i % 2], edges=False, bev=.6, top=1.15)
            m.box((2.6, 3.6, .5), (0, 5.4, -1), [GOLD, T3][i % 2], edges=None, top=1.15)
            m.spike((0, 8, 0), (0, 10.4, .3), 1.9, color=T3, sides=4, belly=.1)
    m.box((7.4, 6.6, 7), (0, 0, -3.2), T1, bev=1.5, top=.85)
    m.box((5, 4.4, 4.4), (0, -1.1, -7.8), T3, edges=False, bev=1, top=.8)
    m.spike((0, .2, -9), (0, -3.4, -11.6), 3, color=T2, belly=.1, foot=1)
    m.spike((0, .9, -8.4), (0, 4.4, -9.6), 1.9, color=BONE, belly=.1)
    for s in (-1, 1):
        m.chain(BONE, [(s * 2.3, 2.6, -4, 1.8), (s * 3, 5, -7.6, 1.3), (s * 3.2, 7.6, -10.6, 0)], edges=None)
        m.box((.6, 1.9, 1.9), (s * 3.6, .8, -4.6), "fff8e6", edges=None)
        m.box((.6, 1.2, 1.1), (s * 3.8, .8, -5), HOLE, edges=None)
        m.box((.9, .7, 2.4), (s * 3.6, 2.1, -4.6), T2, (0, 0, -s * 14), edges=None)

m = Model("dino_raptor", 133)                       # thief on two legs, 15 long, 10 high
R1, R2, R3 = "4b8fb0", "2f5f86", "f3e3ac"
m.box((3.4, 3.6, 6), (0, 5.4, .4), R1, (8, 0, 0), edges=False, bev=.9)
m.box((2.6, 1.2, 5), (0, 3.7, .2), R3, (8, 0, 0), edges=None)
m.chain(R1, [(0, 5.8, 3, 2.4), (0, 6.4, 6, 1.6), (.8, 7.6, 10, 0)], R2, edges=None)
m.beam((0, 6, -1.8), (0, 8.6, -3.6), 2, color=R1, edges=None)
m.box((2.8, 2.6, 3.4), (0, 9, -4.4), R1, edges=False, bev=.6)
m.box((2.1, 1.1, 3), (0, 8.8, -7), R1, edges=False, bev=.3)
m.box((1.9, .6, 3.2), (0, 7.5, -6.2), R3, (-14, 0, 0), edges=None)
for s in (-1, 1):
    m.box((.4, 1.1, 1.1), (s * 1.42, 9.5, -5), GOLD, edges=None)
    m.box((.4, .8, .4), (s * 1.5, 9.5, -5.2), HOLE, edges=None)
    m.chain(R2, [(s * 1.6, 5, 1, 1.9), (s * 1.9, 2.6, -.6 + s, 1.2), (s * 1.9, .8, 1.2 + s, .9)], R1, edges=None)
    m.box((1.5, .6, 2.4), (s * 1.9, .3, .3 + s), R2, edges=None)
    m.spike((s * 1.6, .5, -.6 + s), (s * 1.6, 1.1, -2 + s), .7, color=BONE, sides=3)
    m.beam((s * 1.6, 5.4, -1.8), (s * 2, 4, -4), .7, color=R2, edges=None)
    m.spike((s * .6, 8.3, -8.2), (s * .6, 7.3, -8.3), .5, color=FANG, sides=3)
for k in range(5):
    m.spike((0, (10, 8.6, 7, 7, 6.8)[k], -3.6 + k * 1.5), (0, (12.6, 11, 9.4, 9, 8.4)[k], -2 + k * 1.6), 1.1, .5, [RED, GOLD][k % 2], belly=.2)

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
