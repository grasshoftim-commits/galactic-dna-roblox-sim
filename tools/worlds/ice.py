"""The ice age planet: blue glacier, snow on everything, frozen vikings and mammoths, northern lights."""
from kit import *

SNOW, FROST, PALE, ICE, DEEP, NAVY = "f2f7ff", "c6def6", "a6d0f4", "6fb0e8", "3f76c8", "2c4680"
CYAN, AURORA, VIOLET, WARM = "a4f0ff*", "a0ffd0*", "c4a6ff*", "ffc476*"
OAK, DARKOAK, RED, TEAL, CREAM, GOLD = "96603a", "5e3c2c", "cc4048", "2c9c9c", "f4e4c2", "ecb444"
IRON, STEEL, BONE, OLD, FUR, MANE, STONE = "4e5a7c", "9aa8c8", "f4e8cc", "d2bc96", "86543a", "5a3628", "66749c"


class Model(Model):
    """Small pieces have fewer cut edges: nobody sees it, and a thin box costs 12 triangles, not 28."""
    def box(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), bev=None, edges=True, **how):
        edges = edges and min(size) > 2.3
        if edges or min(size) > .85 or "wild" in how or "top" in how:
            return super().box(size, at, color, rot, bev, edges=edges, **how)
        x, y, z = (k / 2 for k in size)
        with s.push(at, rot):
            s.loft([[(x, k, -z), (x, k, z), (-x, k, z), (-x, k, -z)] for k in (-y, y)], color)

    def drum(s, radius, high, at=(0, 0, 0), color="808080", rot=(0, 0, 0), bev=None, **how):
        super().drum(radius, high, at, color, rot, bev=0 if bev is None and (radius < 2 or high < .7) else bev, **how)

    def gem(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), sides=8, flat=.55, **how):
        if max(size) > 2.5:
            return super().gem(size, at, color, rot, sides, flat, **how)
        with s.push(at, rot):
            s.loft([[(math.cos(-i / sides * math.tau) * size[0] / 2 * k, y * size[1] / 2, math.sin(-i / sides * math.tau) * size[2] / 2 * k)
                     for i in range(sides)] for y, k in ((-1, flat), (0, 1), (1, flat))], color)


def slab(m, a, b, wide, high, color, more=0.0, **how):
    """Plank from a to b that stays upright: wide is level, high points up."""
    a, b = V(a), V(b)
    z = (b - a).normalized()
    x = V((0, 1, 0)).cross(z)
    x = x.normalized() if x.length > .05 else V((1, 0, 0))
    y = z.cross(x)
    with m.push((a + b) / 2, Matrix((x, y, z)).transposed().to_4x4()):
        m.box((wide, high, (b - a).length + more), (0, 0, 0), color, **how)


def horn(m, color, points, color2=None, sides=4, **_):
    """Bent horn, rib, pole or trunk in one piece: [(x, y, z, thickness), ...]; thin at the end: a tip.
    Much cheaper than chain. color2: of the last piece."""
    at = [V(p[:3]) for p in points]
    ways = [(at[min(i + 1, len(at) - 1)] - at[max(i - 1, 0)]).normalized() for i in range(len(at))]
    q = V((0, 1, 0)).rotation_difference(ways[0])
    rings = []
    for i, p in enumerate(points):
        if i:
            q = ways[i - 1].rotation_difference(ways[i]) @ q
        if i == len(points) - 1 and p[3] < points[i - 1][3] * .35:
            rings.append([at[i]])
        else:
            k = p[3] * (.58 if sides > 4 else .68)
            rings.append([at[i] + q @ V((math.cos(-(j + .5) / sides * math.tau) * k, 0, math.sin(-(j + .5) / sides * math.tau) * k)) for j in range(sides)])
    if color2:
        m.loft(rings[:-1], color)
        m.loft(rings[-2:], color2)
    else:
        m.loft(rings, color)


def pole(m, a, b, wide, color):
    horn(m, color, [tuple(a) + (wide,), tuple(b) + (wide * .95,)])


def snow(m, r, high, at=(0, 0, 0), sides=7, turn=0, color=SNOW, flat=.66):
    """Heap of snow, `at` is its foot."""
    m.drum(r, high, (at[0], at[1] + high / 2, at[2]), color, (0, turn, 0), sides=sides, top=flat, bev=high * .35)


def drops(m, points, long, wide=.7, color=FROST):
    """Icicles that hang from points."""
    for p in points:
        k = m.rng.uniform(.55, 1.1)
        m.spike(p, (p[0], p[1] - long * k, p[2]), wide * (.7 + k * .4), color=color, belly=.05, sides=3, roll=m.rng.uniform(0, 90))


def shield(m, r, at, rot, one, two, sides=8):
    """Round shield, looks along -z of its frame."""
    with m.push(at, rot):
        m.drum(r, .5, (0, 0, 0), one, (-90, 0, 0), sides=sides, bev=0)
        m.box((r * 1.75, r * .42, .2), (0, 0, -.28), two, edges=False, bev=.06)
        m.box((r * .6, r * .6, .5), (0, 0, -.45), GOLD, (0, 0, 45), edges=False, bev=.12)


def rune(m, at, size, kind, color=CYAN, rot=(0, 0, 0)):
    """Glowing sign on a face that looks along -z."""
    strokes = (((0, 0, 1, 2), (.35, .55, .8, 40), (.35, -.05, .8, 40)),
               ((0, 0, 1, 2), (.35, .5, .9, -50), (-.35, .5, .9, 50)),
               ((-.4, 0, 1, 2), (.4, 0, 1, 2), (0, .1, 1, 50)),
               ((0, 0, 1, 2), (.3, .6, .75, -50), (.3, .1, .75, 50)))[kind % 4]
    with m.push(at, rot, size):
        for x, y, long, lean in strokes:
            m.box((.26, 2 if lean == 2 else long, .2), (x, y, 0), color, (0, 0, 0 if lean == 2 else lean), edges=False, bev=.05)


# ---- glacier around the plateau: tall columns, snow on top, every piece hides something else
def frozen_in(m, r):
    n = m.name[-1]
    if n == "1":                                    # rune stone of the vikings with shields
        m.box((7, 15, 3), (-3, 8, -4.4), STONE, (3, 0, -3), top=.8, wild=.04, bev=.6)
        for i in range(3):
            rune(m, (-3.1 + i * .15, 4.2 + i * 3.9, -6.1 + i * .15), 1.4, i)
        shield(m, 2.3, (4.6, 4, -5), (14, 0, 12), RED, CREAM)
        pole(m, (8, -.5, -4.6), (7, 11, -4.2), .5, OAK)
        m.spike((7, 10.6, -4.2), (6.7, 14, -4.1), 1.3, .5, STEEL, belly=.2)
        m.box((6.6, 1.4, 3.6), (-3.5, 15.6, -4.2), SNOW, (0, 0, -3), edges=False, bev=.4)
    elif n == "2":                                  # crystals of the northern lights
        for i, (x, y, l, w) in enumerate(((-5, 3, 8, 2.6), (-2.5, 2, 11, 3), (1.4, 2, 7, 2.4), (-7.4, 1, 5, 2), (7, 14, 6, 2.2), (9, 12.5, 4, 1.6))):
            a = math.radians((x + 3 if y < 5 else x - 7) * 7)
            m.crystal((x, y, -2), (x + math.sin(a) * l, y + math.cos(a) * l * .8, -4 - l * .5), w, [AURORA, DEEP, VIOLET, ICE][i % 4], sides=5)
        m.box((15, 1.8, 6), (-2, .7, -4), SNOW, (0, 4, 0), edges=False, bev=.5, wild=.05)
    else:                                           # tusks and the rib cage of a mammoth
        for i in range(4):
            horn(m, BONE, [(-8 + i * 3, 1, -3, 1.3), (-8.6 + i * 3, 6 - i * .4, -7, 1.1), (-7.4 + i * 3, 10 - i * .8, -7.4, .3)], edges=False)
        for s in (-1, 1):
            horn(m, BONE, [(6 + s * 1.4, 14, -3, 1.6), (6 + s * 3.4, 10.4, -7, 1.4), (6 + s * 3, 11.4, -11, .2)], edges=False)
        m.box((4.6, 5.4, 4), (6, 16, -4), BONE, bev=.8, top=.85)
        for s in (-1, 1):
            m.box((1.3, 1.3, .4), (6 + s * 1.2, 16, -6.05), NAVY, edges=False)
        m.box((6, 1.8, 5), (6, 19, -4), SNOW, edges=False, bev=.5)
        m.box((17, 1.6, 6), (-3, .6, -4), SNOW, (0, -3, 0), edges=False, bev=.5)


for i in range(3):
    cliff("ice_cliff%d" % (i + 1), (14, 21, 30)[i], [ICE, PALE, DEEP, "8ab8f0"], SNOW, [FROST, PALE, SNOW], frozen_in,
          chunk=(3.8, 5.8), high=(9, 19), wild=.06)
step("ice_step", 6, [SNOW, FROST, PALE], SNOW, ICE, stones=13, wild=.05)
patch("ice_patch1", 15, 9)
patch("ice_patch2", 19, 9)

# ---- nature
m = Model("ice_boulder", 3)                         # about 6 wide
m.rock((5.8, 4.2, 4.8), (0, -.3, 0), ICE, (0, 12, 0))
m.rock((3, 2.6, 3), (2.8, -.3, -1.4), DEEP, (0, 40, 6))
m.rock((4.9, 1.5, 4.2), (0, 3.3, 0), SNOW, (4, 14, 3), top=.7, edges=False, bev=.4)
m.rock((2.6, 1, 2.6), (2.9, 1.9, -1.4), SNOW, (0, 40, 6), top=.7, edges=False, bev=.3)
m.crystal((-2.4, -.2, -1.4), (-3.4, 2.8, -2.4), 1.3, PALE, sides=5)

m = Model("ice_crystal", 5)                         # solid light, up to 8 high
for i, (w, h) in enumerate(((0, 8), (50, 5), (125, 4), (195, 5.8), (265, 3.6), (320, 4.6))):
    d = 1 if i else 0
    m.crystal(polar(w, d, -.2), polar(w, d + h * (.42 if i else .06), h), 1 + h * .15, [CYAN, DEEP, VIOLET, ICE, CYAN, PALE][i], sides=5)
snow(m, 2.9, .9, turn=10, sides=7)

m = Model("ice_drift", 9)                           # blown snow, 20 long
for x, z, w, h, d in ((-4, 0, 11, 1.1, 5), (4, .5, 11, 1.5, 5.6), (0, -.6, 9, 2, 3.8)):
    m.rock((w, h, d), (x, -.1, z), SNOW if h > 1.2 else FROST, (0, x * 2, 0), top=.62, wild=.05, edges=False)
m.crystal((7, .6, -2), (8.2, 2.9, -2.8), .9, ICE, sides=5)

m = Model("ice_spikes", 6)                          # landmark, radius 14 and 66 high
for i, (w, d, top, h, wide, c) in enumerate(((0, 0, 1.5, 66, 11, PALE), (-143, 6.4, 10, 32, 8, DEEP), (-263, 6.4, 16, 41, 8.4, ICE), (-23, 6.4, 15, 24, 7.6, DEEP),
                                             (60, 5, 7, 46, 6, ICE), (170, 5, 9, 50, 6, "8ab8f0"))):
    m.crystal(polar(w, d, -1), polar(w, top, h), wide, c, sides=6, shoulder=.62, foot=.9)
for w, h in ((18, 15), (100, 11), (205, 17), (300, 12)):
    m.crystal(polar(w, 8.5, -1), polar(w, 13, h), 3.4, CYAN if h > 14 else VIOLET, sides=5)
m.crack([(-2.9, 10, -4.6), (-1.6, 20, -5.2), (-2.8, 29, -5.5), (-.9, 41, -5.7)], 1.3, CYAN, (0, 0, -1), .5)
snow(m, 13.4, 2.4, sides=9)
for i in range(5):
    snow(m, 4, 3.4, polar(i * 72 + 15, 8.5), 6, i * 20, FROST if i % 2 else SNOW)

m = Model("ice_pine", 8)                            # 24 high, bent down by the snow
m.drum(1, 8, (0, 3.9, 0), DARKOAK, sides=6)
for i, (y, r) in enumerate(((4.4, 5.7), (10, 4.5), (15.4, 3.2))):
    m.drum(r, 6.4, (0, y + 3, 0), ["2a7478", "35868a", "48989c"][i], (4 - i * 3, i * 31, 2), sides=7, top=.3, bev=.1)
    m.drum(r * .82, 4, (.1, y + 4.9, 0), SNOW, (4 - i * 3, i * 31 + 20, 2), sides=7, top=.3, bev=.1)
    drops(m, [polar(k * 103 + i * 40, r * .86, y) for k in range(2)], 2, .8)
m.spike((0, 20, 0), (0, 25, 0), 1.6, color=CYAN, belly=.35)
snow(m, 3, 1.2, sides=7)

m = Model("ice_skeleton", 11)                       # mammoth, 20 high, nothing but bones
last = V((0, 16.4, -5))
for i in range(1, 6):
    z = -5 + i * 3.8
    p = V((0, 20 * (.82 - .018 * i * i), z))
    m.beam(last, p, 1.9, color=BONE, edges=False)
    m.spike(p, p + V((0, 3.2 - i * .3, .9)), 1.2, 1.7, OLD, belly=.1)
    for s in (-1, 1):
        k = p.y
        horn(m, BONE if i % 2 else OLD, [(s * .6, k, z - .2, 1.2), (s * 5.4, k * .74, z, 1.3), (s * 3.4, k * .25, z + .8, .3)], edges=False)
    last = p
horn(m, OLD, [(0, 7.5, 14, 1.2), (0, 3.5, 18, .9), (.6, .6, 21, .2)], edges=False)
for s in (-1, 1):
    horn(m, BONE, [(s * 4, 13, -4.4, 2), (s * 4.7, 6.4, -5.8, 1.5), (s * 4.6, 0, -4.6, 2)], OLD)
    horn(m, BONE, [(s * 3.4, 9, 13, 2), (s * 4.4, 4.6, 12.4, 1.5), (s * 4.2, 0, 13.6, 1.9)], OLD)
with m.push((0, 16, -9.5), (6, 0, 0)):
    m.box((6.6, 7.4, 6), (0, .4, 0), BONE, bev=1.3, top=.8)
    m.box((4.6, 5.6, 4), (0, -4, -2.2), OLD, bev=.8, top=1.15)
    m.box((3.6, 1.1, 5), (0, -6.8, .4), OLD, edges=False)
    for s in (-1, 1):
        m.box((2, 1.9, .9), (s * 1.75, .6, -2.9), NAVY, (0, 0, s * 12), bev=.2)
        m.gem((1, 1, .8), (s * 1.75, .5, -3.3), CYAN, sides=6)
        horn(m, BONE, [(s * 1.8, -4.8, -3.6, 1.7), (s * 4.6, -9.8, -7, 1.5), (s * 5.2, -10.4, -10.6, 1.2), (s * 2.8, -6.6, -13, .2)], OLD)
    m.box((5, .9, 4.6), (0, 4.1, .3), SNOW, edges=False, bev=.3)
for x, z, r in ((0, 4, 6.5), (3, 12, 4.5), (-3, -2, 4)):
    snow(m, r, 1.7 + r * .1, (x, 0, z), 8, r * 9, SNOW if x else FROST)

m = Model("ice_mammoth", 13)                        # woolly giant, 20 high, its legs stand at z -3 and 8.6
m.box((11, 10, 16), (0, 11, 3.4), FUR, (-3, 0, 0), bev=2, top=.82)
m.box((9.4, 5, 9), (0, 16.6, -.6), MANE, bev=1.5, top=.7)
for s in (-1, 1):
    for z in (-3, 8.6):
        m.box((4.2, 9, 4.4), (s * 3.7, 4.4, z), MANE, bev=.8, top=1.1)
        for k in (-1, 1):
            m.box((1.4, 1, .6), (s * 3.7 + k * .9, .5, z - 2.1), OLD, edges=False)
    for k in range(5):                              # long hair
        z = -4 + k * 3.5
        m.spike((s * 5.3, 9.4, z), (s * 5.1, 2.6 + k % 2 * 1.5, z + .5), 3.2, 1.3, MANE if k % 2 else "714632", belly=.1, roll=90)
    m.box((1.4, 5.8, 4.4), (s * 5, 14.2, -6.6), MANE, (0, s * -28, s * -14), bev=.5, top=1.15)
    m.gem((1.3, 1.5, 1), (s * 2.7, 15.4, -11.7), WARM, sides=6)
    m.box((3, 1, 1.5), (s * 2.5, 16.7, -11.6), MANE, (0, 0, s * -14), edges=False)
    m.box((2.4, 2.4, 2), (s * 2.5, 11.8, -11), OLD, bev=.5)
    horn(m, BONE, [(s * 2.5, 11.8, -11.4, 1.8), (s * 5.6, 6.6, -14.4, 1.7), (s * 5.9, 6.2, -18.6, 1.3), (s * 2.9, 10.4, -21.6, .2)], "fff6de", sides=5)
m.box((8.4, 9.4, 7.6), (0, 15, -8), FUR, bev=1.8, top=.84)
m.box((5.4, 3.6, 5), (0, 20.2, -7.4), MANE, bev=1.2, top=.7)
horn(m, FUR, [(0, 14.4, -11.6, 3.2), (0, 9.4, -13.6, 2.7), (0, 4.8, -13.2, 2.2), (0, 2.2, -14.8, 1.7), (0, 2.6, -16.6, 1.2)], "714632")
m.box((8, 1.3, 11), (0, 16.6, 5.4), SNOW, (-5, 0, 0), bev=.5, edges=False, top=.8)
m.box((4.4, 1, 4), (0, 22.1, -7.4), SNOW, edges=False, bev=.35)
m.spike((0, 13, 11), (0, 6.5, 13), 1.6, color=MANE, belly=.1)

m = Model("ice_frozen", 17)                         # sabre cat; the server keeps the clear block 11 x 17 x 14.5 around it
COAT, STRIPE = "e49a50", "8c4c30"
m.box((4.4, 4.4, 8.4), (0, 7.6, 1.6), COAT, (-5, 0, 0), bev=1)
for z in (-.6, 1.6, 3.8):
    m.box((4.5, 1.4, .8), (0, 9.5, z), STRIPE, edges=False)
m.box((4.4, 4, 4), (0, 10.4, -3), COAT, bev=1)
m.box((2.6, 1.8, 1.8), (0, 9.5, -5.2), CREAM, bev=.4)
m.box((1, .7, .5), (0, 10.3, -6.1), DARKOAK, edges=False)
m.box((2, .7, 2), (0, 7.9, -4.3), RED, (14, 0, 0), edges=False)
for s in (-1, 1):
    m.spike((s * .85, 9, -5.9), (s * .85, 5.9, -5.4), .75, color=BONE, belly=.1)
    m.box((1, .8, .4), (s * 1.15, 11.1, -5.05), WARM, (0, 0, s * -14), edges=False)
    m.spike((s * 1.5, 12, -2.6), (s * 1.9, 14, -2.4), 1.4, .9, COAT, belly=.1)
    m.beam((s * 1.6, 8, -1.4), (s * 2, 3.2, -4.2), 1.7, color=COAT, edges=False)
    m.box((1.9, 1, 2.4), (s * 2, 2.9, -4.8), CREAM, edges=False)
    m.beam((s * 1.6, 7.6, 4.6), (s * 1.8, 2.6, 5), 1.9, color=COAT, edges=False)
    for k in range(2):
        m.crystal((s * 5.8, -.5, k * 9 - 5), (s * 7, 6 + k * 4, k * 10 - 6), 2.8, [ICE, DEEP][k], sides=5)
horn(m, COAT, [(0, 8.6, 5.6, 1), (.8, 11.4, 6.6, .9), (.2, 13.2, 5.2, .7)], STRIPE, edges=False)
m.box((11.8, 1.6, 15.2), (0, 17, 0), SNOW, (2, 0, 3), bev=.6, wild=.03)
drops(m, [(x, 16.4, -7.4) for x in (-4.4, -2, 1.6, 4)], 3, 1.1)
snow(m, 9, 1.9, sides=9)

m = Model("ice_boreal", 19)                         # shrine of the northern lights, 16 in radius
m.drum(15.4, .8, (0, .3, 0), FROST, sides=14, bev=.2)
m.drum(7, 1.6, (0, 1.4, 0), DEEP, sides=8, bev=.3)
m.drum(5, 1.4, (0, 2.8, 0), PALE, (0, 22, 0), sides=8, bev=.3)
for i in range(6):
    w, h = i * 60 + 30, 9.5 + i * 5 % 4 * 1.3
    x, _, z = polar(w, 12.6)
    with m.push((x, .4, z), (0, -w + 180, 0)):        # the signs look to the middle
        m.rock((4.4, h, 2.3), (0, 0, 0), STONE if i % 2 else "54618a", (0, 0, (i % 3 - 1) * 3), top=.74, wild=.05)
        m.box((3.9, .9, 2.4), (0, h + .1, 0), SNOW, (0, 0, (i % 3 - 1) * 6), edges=False, bev=.3)
        rune(m, (0, h * .52, -1.16), 1.5, i, AURORA)
with m.push((0, 14.4, 0), (0, 0, 9)):
    m.crystal((0, 0, 0), (0, 10, 0), 5.6, AURORA, sides=6, shoulder=.35, foot=.98)
    m.crystal((0, .01, 0), (0, -6.8, 0), 5.6, VIOLET, sides=6, shoulder=.2, foot=.98)
    m.ring(4.6, .8, .8, (0, 0, 0), SNOW, (12, 0, 0), sides=6, gap=.3)
for i in range(4):
    m.spike(polar(i * 90 + 45, 5.6, 1.5), polar(i * 90 + 45, 4.4, 9), 2.2, 1.6, ICE, belly=.25, tip=CYAN.strip("*"))
for k, c in ((0, AURORA), (1, VIOLET)):             # two ribbons that wave above it
    pts = [(-13 + i * 2.9, 24 + k * 3.4 + math.sin(i * 1.1 + k) * 1.6, math.sin(i * .8 + k * 2) * 5) for i in range(10)]
    for i in range(9):
        slab(m, pts[i], pts[i + 1], .35, 3 - abs(i - 4) * .45, c, .3, edges=False, bev=.1)

# ---- arch of the landing zone: 112 wide, 64 high, feet of 9
m = Model("ice_gate", 21, ground=False)
at = lambda i, n, x, y: (-math.cos(math.pi * i / n) * x, math.sin(math.pi * i / n) * y, 0)
for i in range(11):
    a, b = V(at(i, 11, 56, 64)), V(at(i + 1, 11, 56, 64))
    high = math.sin(math.pi * (i + .5) / 11)
    t = 9 * (1.35 - .6 * high)
    w = math.degrees(math.atan2(b.y - a.y, b.x - a.x))
    with m.push((a + b) / 2, (0, 0, w)):
        m.box(((b - a).length + t * .25, t * (1.12 if i % 2 else 1), t * (1.04 if i % 2 else 1.1)), (0, 0, 0), [ICE, PALE, DEEP][i % 3], bev=1.3, wild=.02, edges=False)
        if high > .55:
            m.box(((b - a).length + 1, t * .34, t * 1.24), (0, t * .6, 0), SNOW, edges=False, bev=.6)
    if high > .6:
        drops(m, [(a.lerp(b, k) - V((0, t * .5, 0))) for k in (.25, .75)], 9 + i % 3 * 4, 2.3)
for s in (-1, 1):
    with m.push((s * 56, 0, 0)):
        m.rock((15, 7, 15), (0, -1, 0), DEEP, (0, 20, 0), top=.85)
        for k in range(3):                          # the signs look to the rockets
            rune(m, (0, 12 + k * 7, 6.9 - k * .35), 2.6, k + (s > 0), CYAN)
        for k in range(4):
            m.crystal(polar(k * 90 + 30, 7, -1), polar(k * 90 + 30, 11, 9 + k % 2 * 6), 4, [PALE, ICE][k % 2], sides=5)
        snow(m, 11, 2.6, turn=12)
m.gem((11, 11, 9), (0, 64, 0), NAVY, sides=8)       # shield of ice in the middle
for z in (-1, 1):
    m.gem((6, 6, 3), (0, 64, z * 4.4), CYAN, sides=6)
for s in (-1, 1):                                   # horns on it
    horn(m, BONE, [(s * 5, 67, 0, 3.4), (s * 11, 71, 0, 3), (s * 14, 79, 0, .3)], OLD)

m = Model("ice_tusks", 23, ground=False)            # two giant tusks tied together, 56 wide, 39 high
for s in (-1, 1):
    for i in range(6):
        a, b = V(at(i, 13, 28, 39)), V(at(i + 1, 13, 28, 39))
        a.x, b.x = a.x * -s, b.x * -s
        m.beam(a - (b - a) * .08, b + (b - a) * .08, 8.8 - i * .62, color=BONE if i % 2 else "fff4da", end=.95, bev=1.6, edges=False)
        if i in (1, 3):
            m.beam(a.lerp(b, .35), a.lerp(b, .65), 9.6 - i * .6, color=RED if i == 1 else TEAL, bev=.5, edges=False)
    a = V(at(6, 13, 28, 39))
    m.spike((a.x * -s, a.y, 0), (a.x * s * 2.6, a.y + 6.4, s * 1.2), 5, color=BONE, belly=.1)
    snow(m, 9, 3, (s * 28, 0, 0), 8, 9)
    m.rock((4, 5, 4), (s * 32, 0, 4), STONE, (0, 30, 0))
m.box((7, 8.6, 7.6), (0, 38.6, 0), OAK, bev=.8)
for k in (-1, 1):
    m.box((1.2, 9.4, 8.4), (k * 2.4, 38.6, 0), DARKOAK, edges=False, bev=.3)
    shield(m, 3.4, (0, 38.4, k * 4.3), (0, 0 if k < 0 else 180, 0), TEAL, CREAM)
m.box((8, 1.6, 9), (0, 43.4, 0), SNOW, edges=False, bev=.6)
drops(m, [(x, 34.8, 0) for x in (-5, -2, 2.4, 5.4)], 5, 1.2)

m = Model("ice_shelf", 25, ao=.3)                   # broken edge around a frozen lake of radius 20
for i in range(11):
    w = i * 32.7 + m.rng.uniform(-4, 4)
    m.box((m.rng.uniform(6.4, 9.4), .5, m.rng.uniform(2, 3.4)), polar(w, 19.2, .12), [SNOW, FROST, PALE][i % 3], (0, -w, 0), wild=.1, edges=False, bev=.12)

m = Model("ice_fall", 27, ground=False, open_back=True)   # waterfall that froze, 16 wide and 28 high
for i, (x, h, z) in enumerate(((-5.4, 20, -1.6), (0, 27.6, -2.6), (5.2, 23, -1.8), (-2.8, 15, -4.4), (2.8, 11, -4.8))):
    m.box((5.4, h, 4), (x, h / 2 - .5, z), [ICE, PALE, "8ab8f0", FROST, PALE][i], (1.5, 0, 0), top=.8, bev=.9, wild=.03, edges=False)
    for k in range(2):
        m.spike((x - 1.2 + k * 2.2, h - 1 - k % 2 * 3, z - 1.9), (x - 1.2 + k * 2.2, h * .45, z - 3.1), 1.7, color=[SNOW, FROST][k % 2], belly=.1)
m.crack([(-2.8, 23, -4.6), (-2, 19, -5), (-2.9, 15.4, -5.2)], 1, CYAN, (0, 0, -1), .4)
for x, z, r in ((-5, -5, 4.4), (4, -6, 5)):
    snow(m, r, 2.2, (x, 0, z), 7, x * 9)

m = Model("ice_mountain", 29, reach=40)             # on the horizon, 200 wide and 150 high
for w, d, h, wide, c in ((0, 0, 158, 104, PALE), (52, 42, 104, 74, ICE), (128, 46, 122, 78, "8ab8f0"), (196, 40, 90, 76, DEEP), (262, 50, 112, 76, ICE),
                         (322, 46, 80, 70, DEEP), (20, 74, 52, 58, NAVY), (92, 78, 60, 62, DEEP), (160, 76, 46, 56, NAVY), (230, 78, 54, 60, ICE), (296, 78, 48, 56, DEEP)):
    m.spike(polar(w, d, -8), polar(w, d * 1.06, h), wide, color=c, belly=.12, sides=6, foot=.95, tip=SNOW if h > 50 else None, roll=w)

m = Model("ice_peak", 31, ground=False)             # teeth on top of the glacier, 30 wide and 60 high
for x, z, h, w, c in ((0, 0, 60, 20, PALE), (-9, 2, 38, 13, ICE), (9, -1, 30, 12, DEEP), (3, -7, 20, 9, FROST)):
    m.spike((x, -3, z), (x * 1.3, h, z), w, color=c, belly=.2, sides=5, tip=SNOW)

# ---- what people have left behind
m = Model("ice_igloo", 33)                          # dome of radius 9, tunnel to z = -10.8
for i, (r, y, h, n) in enumerate(((8.2, 1.2, 2.7, 10), (7.5, 3.7, 2.5, 9), (5.8, 6, 2.3, 7))):
    m.ring(r, 2, h, (0, y, 0), [SNOW, FROST, SNOW][i], (0, i * 16, 0), sides=n, color2=[FROST, SNOW, PALE][i], bev=.4)
m.drum(8.4, 7, (0, 3.3, 0), DEEP, sides=10, top=.66, bev=0)
m.drum(5.2, 2.2, (0, 7.6, 0), SNOW, sides=8, top=.5, bev=.5)
for z, r in ((-9.4, 3.7),):
    for k in range(5):
        a = math.radians(-72 + k * 36)
        m.box((2.6, 1.4, 4), (math.sin(a) * r, math.cos(a) * r + .2, z), [PALE, SNOW][(k + int(r)) % 2], (0, 0, -math.degrees(a)), edges=False, bev=.25)
m.box((5, 4.4, .5), (0, 1.6, -9), WARM, bev=.2, edges=False)
m.box((2, 3.6, .5), (-1.5, 1.6, -9.5), FUR, (0, 12, 4), edges=False)
for s in (-1, 1):                                   # antlers above the door
    horn(m, OLD, [(s * .5, 4.6, -11, .7), (s * 2, 6, -11.4, .6), (s * 3.6, 8.4, -11, .1)], edges=False)
    m.spike((s * 2.2, 6.2, -11.3), (s * 1.6, 8.2, -11.6), .6, color=OLD)
m.box((1.8, 1.8, 1.2), (0, 5, -10.9), BONE, edges=False)
m.drum(1, 2.4, (3.4, 7.6, 2.6), IRON, sides=6)
snow(m, 2.6, 1.2, (5.6, 0, -8.6), 7)

m = Model("ice_snowman", 35)                        # wears the helmet of a viking
m.gem((5.4, 4.6, 5.4), (0, 2, 0), SNOW, sides=8)
m.gem((4, 3.6, 4), (0, 5.4, 0), SNOW, (0, 20, 0), sides=8)
m.gem((3, 2.8, 3), (0, 7.9, 0), SNOW, (0, 10, 0), sides=8)
m.drum(1.75, .8, (0, 6.7, 0), RED, sides=8)
m.box((.9, 2.4, .5), (.9, 5.6, -1.9), RED, (8, 0, 8), edges=False)
m.drum(1.7, 1.5, (0, 9.4, 0), STEEL, sides=8, top=.55, bev=.3)
m.ring(1.55, .4, .6, (0, 8.8, 0), GOLD, sides=8)
m.spike((0, 7.9, -1.3), (.2, 7.7, -3.4), .7, color="ff8c3c")
for s in (-1, 1):
    horn(m, BONE, [(s * 1.4, 9.3, 0, .8), (s * 2.6, 9.8, 0, .7), (s * 3.1, 11.4, -.2, .1)], edges=False)
    m.box((.5, .55, .3), (s * .55, 8.35, -1.42), NAVY, edges=False)
    pole(m, (s * 1.6, 5.6, 0), (s * 4.2, 7.4, 0), .35, DARKOAK)
    m.spike((s * 3.6, 7, 0), (s * 4, 8.6, -.4), .3, color=DARKOAK)
for y in (4.6, 5.6):
    m.box((.45, .45, .3), (0, y, -2), NAVY, edges=False)
with m.push((-4.1, 0, -.2), (0, 0, 3)):
    pole(m, (0, 0, 0), (0, 9.6, 0), .4, OAK)
    m.plate([(0, 9), (-2.2, 9.9), (-2.4, 6.6), (0, 7.5)], .35, color=STEEL)
snow(m, 3.6, .9, sides=8, color=FROST)

m = Model("ice_brazier", 37)                        # cold fire, 14 high
m.rock((5.4, 1.9, 5.4), (0, -.2, 0), STONE, top=.84)
m.box((2.6, 7.6, 2.6), (0, 5.2, 0), DEEP, top=.75, bev=.5)
for i in range(4):
    w = i * 90 + 45
    horn(m, ICE, [polar(w, 2, 1.4) + (1.2,), polar(w, 2.1, 7) + (1,), polar(w, 3.9, 11) + (1,), polar(w, 3.7, 15.6) + (.1,)], PALE, edges=False)
rune(m, (0, 5.4, -1.36), 1.3, 1, VIOLET)
m.drum(2.2, 2.4, (0, 11.6, 0), PALE, sides=8, top=1.5)
m.drum(2.7, .5, (0, 12.9, 0), CYAN, sides=8)
m.ring(3.2, .7, .8, (0, 12.5, 0), SNOW, sides=8)

m = Model("ice_geyser", 39)                         # froze while it sprang, 30 high, basin of 7.6
m.ring(6.4, 2.6, 1.9, (0, .7, 0), PALE, sides=9, color2=ICE, bev=.5)
m.drum(5.3, 1.3, (0, .8, 0), CYAN, sides=10)
y = .8
for i in range(4):
    h = 30 * (.34 - i * .03)
    m.drum(3.1 - i * .6, h, (0, y + h / 2, 0), [ICE, "8ab8f0", PALE, FROST][i], (0, i * 25, 0), sides=7, top=.72, bev=.4)
    y += h * .84
for i in range(7):
    w, big = i * 360 / 7, i % 2 == 0
    k, r = 30 * (.78 if big else .94), 6.4 if big else 4.6
    horn(m, [PALE, ICE][i % 2], [polar(w, .4, k - 3) + (1.6,), polar(w, r * .55, k + 3) + (1.5,), polar(w, r, k - 1) + (1.3,), polar(w, r + .6, k - 9 - i % 3 * 2) + (.1,)], SNOW, edges=False)
for i in range(4):
    w = i * 90 + 20
    m.spike(polar(w, 3.4, 1), polar(w, 2.5, 9 + i % 2 * 4), 1.6, color=DEEP if i % 2 else ICE, belly=.15)
    snow(m, 2.6, 1.3, polar(w, 8), 6, w)

m = Model("ice_camp", 41)                           # tent at z = 4, fire at (1, 0, -6)
for s in (-1, 1):
    for k in range(3):
        with m.push((s * 3.1, 3.4, .2 + k * 3.8), (0, 0, s * 43.5)):
            m.box((.6, 9.4, 3.7), (0, 0, 0), ["ec7a3c", CREAM, "ec7a3c"][k], edges=False, bev=.15)
    pole(m, (s * 5.4, 0, -1.9), (s * -1.6, 8.6, -1.9), .5, DARKOAK)
    horn(m, BONE, [(s * 1.4, 8.2, -2, .6), (s * 2.6, 9.2, -2, .5), (s * 2.8, 10.8, -2.2, .1)], edges=False)
    m.box((3.4, .8, 10), (s * 3.9, 2.9, 4.4), SNOW, (0, 0, s * 43.5), edges=False, bev=.3)
m.box((.9, .9, 12.4), (0, 7, 3.9), DARKOAK, edges=False)
m.box((6.4, 4.8, .4), (0, 2.3, 8.9), WARM, top=(.3, 1), edges=False)
m.box((6.4, .4, 9), (0, .15, 3.4), RED, edges=False)
m.box((4, .5, 8), (0, .35, 3), FUR, edges=False)
for i in range(6):
    m.rock((1.5, 1.1, 1.2), (1 + math.sin(i * 1.05) * 2, -.1, -6 + math.cos(i * 1.05) * 2), STONE if i % 2 else IRON, (0, i * 60, 0), edges=False)
for i in range(3):
    m.spike((1 + i * .5 - .5, .3, -6), (1 + i * .8 - .8, 2.6 + i % 2, -6), 1.1, color=WARM, belly=.25, roll=i * 40)
pole(m, (-1.6, 0, -6), (1.4, 5.6, -6), .35, DARKOAK)
pole(m, (3.6, 0, -6), (.6, 5.6, -6), .35, DARKOAK)
m.gem((2, 1.7, 2), (1, 3.7, -6), IRON, sides=7)
m.box((3.1, 3.1, 3.1), (7.6, 1.5, 0), OAK, (0, 17, 0), bev=.3)
for y in (.5, 2.5):
    m.box((3.3, .5, 3.3), (7.6, y, 0), DARKOAK, (0, 17, 0), edges=False)
m.drum(1.3, 2.4, (7.3, 4.2, .2), OAK, sides=7)
m.ring(1.25, .25, .4, (7.3, 4.3, .2), IRON, sides=7)
shield(m, 1.9, (7.2, 2, -2.3), (16, 10, 0), TEAL, CREAM)
for s in (-1, 1):                                   # skis
    m.box((.8, 8, .3), (-7.4 + s * .7, 3.9, 0), TEAL, (6, 0, s * 7), edges=False)
    m.box((.8, 1.4, .3), (-7.4 + s * 1.15, 8, -.05), GOLD, (-18, 0, s * 7), edges=False)
pole(m, (-6, 0, -5), (-6, 11.4, -5), .5, IRON)
m.plate([(-5.8, 11), (-1.4, 10.4), (-2.6, 9.5), (-1.4, 8.3), (-5.8, 8)], .3, (0, 0, -5), RED)
m.gem((1.2, 1.2, .5), (-4.5, 9.5, -5), GOLD, sides=6)
pole(m, (-3.4, .8, -9), (-.6, .8, -9.6), 1.3, OAK)

m = Model("ice_sledge", 43)                         # 12 long, the front at z = -7
for s in (-1, 1):
    m.box((.6, .6, 10.6), (s * 2.2, .5, 0), STEEL, edges=False)
    horn(m, STEEL, [(s * 2.2, .6, -5, .7), (s * 2.2, 2, -7, .7), (s * 2.2, 3.6, -6.6, .5)], edges=False)
    for z in (-3, 3):
        m.box((.6, 1.7, .7), (s * 2.2, 1.4, z), DARKOAK, edges=False)
    pole(m, (s * 2.2, 2.4, 4.6), (s * 1.9, 6.2, 6.4), .55, DARKOAK)
for k in (-1, 0, 1):
    m.box((1.7, .7, 10), (k * 1.8, 2.4, 0), OAK if k else "a87048", edges=False)
m.box((4.6, .6, .6), (0, 6.2, 6.4), DARKOAK, edges=False)
m.box((4.4, 2.7, 4), (0, 4.1, 1.8), TEAL, bev=.6)
m.box((.8, 2.9, 4.2), (0, 4.1, 1.8), CREAM, edges=False)
m.box((4.6, 2.9, .8), (0, 4.1, 1.8), CREAM, edges=False)
m.drum(1.25, 4.8, (0, 4, -1.7), FUR, (0, 0, 90), sides=7)
for s in (-1, 1):
    m.drum(1.3, .6, (s * 1.3, 4, -1.7), RED, (0, 0, 90), sides=7)
m.crystal((0, 2.7, -4), (1, 7.4, -4.6), 1.9, VIOLET, sides=6)
m.crystal((-.8, 2.7, -3.8), (-1.9, 5, -4.4), 1.2, CYAN, sides=5)
m.box((3.4, .6, 3), (0, 5.6, 1.8), SNOW, edges=False, bev=.2)
pole(m, (0, 2.4, -5), (.6, .2, -9), .25, CREAM)

m = Model("ice_totem", 45)                          # mammoth, bear and owl, 26 high
snow(m, 4.6, 1.3)
m.box((5.2, 7, 5), (0, 4.4, 0), FUR, bev=.8)
m.box((5.8, 6.6, 5.4), (0, 11.7, 0), TEAL, bev=.9)
m.box((5.2, 6.2, 5), (0, 18.4, 0), OAK, bev=.9)
horn(m, MANE, [(0, 5.4, -2.3, 1.7), (0, 3, -3.6, 1.4), (0, 1.4, -4.6, 1)], edges=False)
m.box((2.6, 1.9, 1.6), (0, 11, -3), CREAM, bev=.4)
m.box((1, .7, .5), (0, 11.7, -3.9), NAVY, edges=False)
m.spike((0, 18.7, -2.3), (0, 17.2, -4.2), 1.2, color=GOLD, belly=.1)
for s in (-1, 1):
    m.box((1.1, .8, .4), (s * 1.5, 6.3, -2.6), CYAN, (0, 0, s * -14), edges=False)
    horn(m, BONE, [(s * 1.7, 4, -2.4, .9), (s * 3, 2.6, -4.2, .8), (s * 2.6, 4, -6, .1)], edges=False)
    m.box((1, 4.4, 3.2), (s * 3, 5.2, -.2), MANE, (0, 0, s * -10), edges=False, bev=.25)
    m.box((1, .8, .4), (s * 1.5, 13.2, -2.85), NAVY, edges=False)
    m.box((1.8, 1.8, 1.4), (s * 2.1, 15.3, -.6), TEAL, bev=.4)
    m.spike((s * .8, 10.3, -3.5), (s * .8, 9, -3.6), .5, color=BONE)
    m.drum(1.35, .5, (s * 1.3, 19.6, -2.6), CREAM, (-90, 0, 0), sides=8)
    m.gem((1.1, 1.1, .6), (s * 1.3, 19.6, -2.95), CYAN, sides=6)
    for k in range(2):                              # wings
        m.box((6 - k * 1.7, 1.9, 1 - k * .15), (s * (5 - k * .5), 19.4 - k * 1.9, 0), [RED, CREAM][k], (0, 0, s * 17), edges=False, bev=.2)
    m.spike((s * 1.9, 21, 0), (s * 2.5, 24, 0), 1.5, color=OAK, belly=.1)
m.box((6.4, .9, 6), (0, 8.1, 0), RED, edges=False)
m.box((6.4, .9, 6), (0, 15, 0), GOLD, edges=False)
m.box((4.4, 1, 4.6), (0, 21.8, 0), SNOW, edges=False, bev=.35)
drops(m, [(-2.4, 7.8, -2.9), (2, 14.7, -2.9)], 1.6, .6)

m = Model("ice_fishing", 47)                        # hole in the ice, nothing to bump into
m.ring(2.7, 1.1, .5, (0, .25, 0), SNOW, sides=8, color2=PALE, bev=.15)
m.drum(2.2, .3, (0, .15, 0), NAVY, sides=8)
m.drum(1.3, .7, (1, 1.2, 5), OAK, sides=7)
m.drum(1.35, .3, (1, 1.65, 5), RED, sides=7)
for k in range(3):
    x, _, z = polar(k * 120, .8)
    pole(m, (1 + x, 0, 5 + z), (1 + x * .7, 1, 5 + z * .7), .3, DARKOAK)
pole(m, (1.4, .8, 4), (.5, 5, .8), .28, OAK)
pole(m, (.5, 5, .8), (0, .4, 0), .1, CREAM)
for i in range(2):
    with m.push((-3.6, .5, 1.4 + i * 1.8), (0, 30 + i * 50, 0)):
        m.gem((2.4, .8, 1.1), (0, 0, 0), [TEAL, "ec7a3c"][i], sides=6)
        m.spike((1, 0, 0), (2.1, 0, 0), .4, 1.2, GOLD, belly=.9)
m.drum(.9, 1.6, (-2, .8, 5.6), IRON, sides=7, top=1.2)

# ---- longship: 56 long along z, the dragon looks along -z; everything leans with it
m = Model("ice_ship", 49, ground=False)
edge = lambda k, s, y: (s * 8.4 * math.sqrt(max(1 - k * k, .02)) * (.72 + y * .045), y + k * k * 7, k * 28)
for s in (-1, 1):
    for i in range(5):
        a, b = -1 + i * .4, -.6 + i * .4
        for row in range(3):
            y = -.4 + row * 2.6
            slab(m, edge(a, s, y), edge(b, s, y), 1.1 + row * .25, 2.9, [DARKOAK, OAK, "a87048"][row], .7, edges=False, bev=.25)
        slab(m, edge(a, s, 6.8), edge(b, s, 6.8), 1.7, .8, GOLD, .6, edges=False)
    for i in range(4):
        x, y, z = edge(i * .34 - .51, s, 5.4)
        shield(m, 2.1, (x + s * 1.15, y, z), (0, -s * 90, 0), [RED, TEAL][i % 2], CREAM)
    for i in range(-1, 2):
        x, y, z = edge(i * .3, s, 4)
        pole(m, (x, y, z), (x + s * 8, y - 6.4, z + 4), .6, OAK)
    pole(m, (0, 39, 1), (s * 7, 7, 9), .3, CREAM)
m.box((11, 1, 37), (0, 2, 0), DARKOAK, edges=False)
m.box((6, 1, 48), (0, 2.5, 0), OAK, edges=False)
for z in (-12, 12):
    m.box((10.4, .9, 2), (0, 4.4, z), "a87048", edges=False)
horn(m, OAK, [(0, 3, -27, 4), (0, 12, -31, 3.8), (0, 19, -30, 3.4), (0, 24.5, -32.5, 3)], DARKOAK)
for i in range(5):
    m.spike((0, 8 + i * 3.6, -28 + i * -.5), (0, 10.4 + i * 3.8, -25.4 - i * .4), 1, 2.6, RED, belly=.1, roll=90)
with m.push((0, 25.4, -34.4), (4, 0, 0)):
    m.box((4, 3.8, 5.4), (0, .2, 0), OAK, bev=.8)
    m.box((3, 1.7, 5), (0, .2, -4.6), "a87048", (6, 0, 0), bev=.5, top=.85)
    m.box((2.6, .9, 4.6), (0, -1.6, -3.9), DARKOAK, (-14, 0, 0), edges=False)
    m.box((1.4, .4, 5), (0, -1, -4.8), RED, (-9, 0, 0), edges=False)
    for s in (-1, 1):
        m.box((.5, 1, 1.5), (s * 2, .9, -1.2), CYAN, (18, 0, 0), edges=False)
        m.box((.9, .8, 2.6), (s * 1.9, 1.9, -1.2), GOLD, (18, 0, 0), edges=False)
        horn(m, GOLD, [(s * 1.3, 2, 1.4, 1.1), (s * 2.4, 4.4, 3, .9), (s * 2, 7, 3.4, .1)], edges=False)
        for k in range(3):
            m.spike((s * 1.2, -.6, -4 - k * 1.2), (s * 1.2, -1.9, -4.1 - k * 1.2), .5, color=BONE)
horn(m, OAK, [(0, 4, 27, 2.8), (0, 13, 31, 2.3), (0, 18.4, 29.4, 1.9), (0, 17.4, 26.2, 1.5)], DARKOAK, edges=False)
m.drum(1.1, 39, (0, 21, 1), DARKOAK, sides=7, top=.7)
m.drum(1.9, 2.6, (0, 40, 1), OAK, sides=8, top=1.35)
m.plate([(0, 45.4), (6.4, 44.6), (4.8, 43.4), (6, 42), (0, 42.2)], .4, (0, 0, 1), RED, (0, -90, 0))
with m.push((0, 0, 1), (0, 48.7, 0)):
    m.drum(.75, 27.6, (0, 36, -1), DARKOAK, (0, 0, 90), sides=6)
    for i in range(-2, 3):
        long = 21 - abs(i) * 2.6 - (7 if i == 1 else 0)
        out, c = -2.6 + abs(i) * .5, RED if i % 2 == 0 else CREAM
        m.box((4.9, long * .52, .6), (i * 4.8, 35.8 - long * .26, out + .7), c, (9, 0, 0), edges=False)
        m.box((4.9, long * .5, .6), (i * 4.8, 35.6 - long * .75, out + .6), c, (-9, 0, 0), edges=False)
        drops(m, [(i * 4.8 + k, 35.4 - long, out + 1) for k in (-1.2, 1)], 2.6, .9)
    m.box((26, .7, 1.8), (0, 36.9, -1), SNOW, edges=False)
    m.gem((6, 6, 1), (0, 26.5, -2.9), NAVY, sides=8)
    m.gem((3, 3, 1), (0, 26.5, -3.3), GOLD, sides=6)
m.box((1.7, 2.2, 1.7), (0, 12, 28.6), WARM, edges=False)
m.box((2.2, .6, 2.2), (0, 13.4, 28.6), IRON, edges=False)
m.box((7, 1.3, 12), (1.6, 3.6, 2), SNOW, (0, 8, 0), edges=False, bev=.4)
drops(m, [edge(k, s, 6.2) for s in (-1, 1) for k in (-.72, -.4, .14, .68)], 3, 1)

m = Model("ice_floe", 51)                           # the ice that holds the ship, 66 long
for i in range(1, 8):
    s, z = 1 if i % 2 == 0 else -1, -26 + i * 6.6
    x = s * (10 - abs(z) * .1)
    m.crystal((x, -1, z), (x + s * 4.6, 8 + i % 3 * 4, z + 2), 6.6, [DEEP, PALE, ICE][i % 3], sides=6, shoulder=.6, foot=.95)
    if i % 2:
        m.rock((7, 3.4, 6), (x + s * 3, -.5, z - 3), [PALE, FROST][i % 2], (0, i * 40, s * 8), edges=False)
for x, z, r, h in ((-8, 20, 7, 3), (10, 14, 8.5, 3.6), (-10, -14, 7.5, 2.6), (7, -20, 6.4, 2.4), (0, 30, 6, 2)):
    snow(m, r, h, (x, 0, z), 8, r * 20)

# ---- hall of the vikings: 20 wide, 30 long, the door (6 x 8) at the front, everybody can walk in
m = Model("ice_longhall", 53)
m.box((21, .9, 31), (0, .2, 0), STONE, edges=False, bev=.3)
for s in (-1, 1):
    for k in range(4):
        m.box((1.6, 8.2, 7.2), (s * 9.2, 4.6, -11.1 + k * 7.4), [OAK, "a87048"][k % 2], edges=False, bev=.3)
    for k in range(3):
        m.box((1.2, 9.4, 1.4), (s * 10.2, 4.7, -14.4 + k * 14.4), DARKOAK, (0, 0, s * 5), edges=False)
    for k in range(3):
        shield(m, 2.2, (s * 10.3, 5.6, -9 + k * 9), (0, -s * 90, 0), [RED, TEAL][k % 2], CREAM, sides=7)
    for k in range(3):                              # roof
        m.box((1, 15, 10.8), (s * 5.4, 13.6, -10.8 + k * 10.8), ["7c4c34", DARKOAK][k % 2], (0, 0, s * 46), edges=False, bev=.3)
    m.box((1.2, 12.4, 32.4), (s * 6, 14.3, 0), SNOW, (0, 0, s * 46), edges=False, bev=.5, wild=.01)
    drops(m, [(s * 11.2, 9, z) for z in (-14, -9, -3, 4, 10, 14)], 2.6, .9)
    for z in (-1, 1):                               # front and back: planks, crossed dragons on top
        m.beam((s * 11.4, 7.6, z * 16.4), (s * -2.6, 22, z * 16.4), 1.3, color=GOLD if z < 0 else OAK, edges=False)
    horn(m, OAK, [(s * -2, 21.4, -16.4, 1.8), (s * -4.6, 24, -17.2, 1.6), (s * -4, 26.6, -19, 1.5), (s * -3.4, 26, -21.6, .5)], DARKOAK)
    m.box((.4, .6, .8), (s * -4.9, 26.5, -18.8), CYAN, edges=False)
    m.box((6, 8.2, 1.5), (s * 6.4, 4.6, -14.6), OAK, edges=False, bev=.3)
    m.box((1.5, 8.8, 2.2), (s * 3.6, 4.8, -15), DARKOAK, bev=.4)
    rune(m, (s * 3.6, 5, -16.2), 1, 2 + s, CYAN)
    m.box((3, 2.6, .5), (s * 6.8, 5, -15.4), WARM, edges=False)
    m.box((.5, 3, .5), (s * 6.8, 5, -15.7), DARKOAK, edges=False)
    m.box((1.6, 1.2, 15), (s * 5.4, 1.6, 0), "a87048", edges=False)
m.box((18, 8.2, 1.5), (0, 4.6, 14.6), OAK, edges=False, bev=.3)
for z in (-14.4, 14.4):
    m.plate([(-9.6, 8.4), (9.6, 8.4), (0, 18.6)], 1.3, (0, 0, z), "a87048")
m.box((9, 1.5, 2.4), (0, 9.2, -15), GOLD, bev=.4)
m.box((1.2, 1, 33), (0, 20.2, 0), SNOW, edges=False)
with m.push((0, 13, -15.6)):                        # skull above the door
    m.box((3.4, 3, 1.8), (0, 0, 0), BONE, bev=.6)
    m.box((2, 2, 1.6), (0, -1.9, -.3), OLD, top=1.2, edges=False)
    for s in (-1, 1):
        m.box((.8, .8, .3), (s * .85, 0, -.95), NAVY, edges=False)
        horn(m, BONE, [(s * 1.5, .8, 0, 1), (s * 3.8, 1.2, -.3, .8), (s * 4.6, 3.6, -.4, .1)], edges=False)
m.box((3, .7, 12), (0, 1, 0), STONE, edges=False)   # long fire
for i in range(4):
    m.spike((0, 1, -4.4 + i * 3), (.3, 3.4 + i % 2, -4.4 + i * 3), 1.9, color=WARM, belly=.25, roll=i * 30)
m.box((5, 2.6, 3.4), (0, 1.8, 12), DARKOAK, bev=.4)  # seat of the chief
m.box((5.4, 7.6, 1), (0, 5, 13.5), RED, top=.8, bev=.3)
m.box((2.8, 7, 2.8), (6.4, 15.4, 7), STONE, edges=False)
m.box((3.4, 1, 3.4), (6.4, 19, 7), SNOW, edges=False, bev=.3)
for x, z in ((12.4, -12), (13.6, -9.4)):
    m.drum(1.4, 3, (x, 1.5, z), OAK, sides=7)
    m.ring(1.4, .25, .5, (x, 2, z), IRON, sides=7)
for x, z, r in ((-13, -8, 3.4), (-12.6, 8, 4), (12.6, 9, 4)):
    snow(m, r, 1.8, (x, 0, z), 7, r * 31)

m = Model("ice_viking", 55)                         # the last one of them; the server keeps clear ice 17 x 21 x 12 around him
SKIN, BEARD = "f0bc98", "e07a34"
for s in (-1, 1):
    m.box((3, 2, 4), (s * 2.1, 2.9, -.6), FUR, bev=.5)
    m.box((2.5, 4, 2.6), (s * 2, 5.4, 0), IRON, edges=False, bev=.4)
m.box((7, 7.6, 4.6), (0, 10.6, 0), TEAL, bev=1, top=1.1)
m.box((7.6, 1.5, 5), (0, 7.8, 0), DARKOAK, edges=False, bev=.3)
m.gem((2, 2, 1), (0, 7.8, -2.6), GOLD, sides=6)
m.box((9.6, 2.8, 5.6), (0, 14, 0), FUR, bev=.9, top=.8)
m.box((4.2, 4, 4), (0, 16.6, -.4), SKIN, bev=.8)
m.box((4.8, 3.2, 2), (0, 15, -2), BEARD, bev=.5, top=1.05)
for k in (-1, 0, 1):
    m.spike((k * 1.5, 14, -2.2), (k * 1.1, 10.6 + abs(k), -3.2), 1.7, color=BEARD, belly=.15)
m.box((1.1, 1.1, .9), (0, 16.6, -2.7), "e4a684", edges=False)
m.drum(2.9, 2.8, (0, 19, -.3), STEEL, sides=8, top=.55, bev=.5)
m.ring(2.6, .5, .9, (0, 18, -.3), GOLD, sides=8)
m.box((.7, 2, .5), (0, 17.6, -2.9), GOLD, edges=False)
for s in (-1, 1):
    m.box((.9, .6, .3), (s * 1, 17, -2.5), CYAN, edges=False)
    horn(m, BONE, [(s * 2.4, 18.8, -.3, 1.3), (s * 4.4, 19.6, -.3, 1.2), (s * 5.2, 23.4, -.6, .1)], OLD)
m.beam((-4.4, 13.6, 0), (-6, 9.4, -2.6), 2.4, color=SKIN, edges=False)
shield(m, 3.5, (-5.2, 8.6, -4.6), (0, 14, 0), RED, CREAM)
m.beam((4.4, 13.6, 0), (6.2, 18.4, -1), 2.4, color=SKIN, edges=False)
m.box((1.9, 1.9, 1.9), (6.4, 19.2, -1.2), SKIN, bev=.4)
with m.push((6.4, 19, -1.2), (0, 0, -8)):            # his axe has broken through the ice
    pole(m, (0, -5, 0), (0, 12, 0), .9, OAK)
    m.plate([(.3, 7.4), (4.6, 5), (5.4, 9), (4.6, 13), (.3, 10.6)], .9, color=STEEL, bev=.3)
    m.plate([(-.3, 7.6), (-3, 6.4), (-3.4, 9), (-3, 11.6), (-.3, 10.4)], .9, color=STEEL, bev=.3)
    rune(m, (2.5, 9, -.55), .9, 1, CYAN)
m.rock((19, 2.4, 14), (0, -.3, 0), DEEP, top=.86, wild=.04)
for w, h, c in ((40, 9, ICE), (100, 13, DEEP), (150, 8, PALE), (215, 14, ICE), (265, 7, DEEP), (325, 6, PALE)):
    m.crystal(polar(w, 7.6, -.6), polar(w, 10, h), 3.4, c, sides=5)
m.box((13, 1.5, 10), (-2, 22, .6), SNOW, (-4, 0, 4), edges=False, bev=.5)
snow(m, 10.4, 1.3, sides=9)

# ---- fortress: towers 30 wide and 100 high up to the roof, they are stretched to their place
def tower(name, seed, body, second, glow, crooked):
    m = Model(name, seed, reach=18)
    for i, (w, y, h, c) in enumerate(((32, -2, 34, body), (28.4, 32, 32, second), (29.6, 63, 36, body))):
        m.box((w, h, w * .84), (0, y + h / 2, 0), c, (0, crooked * (i - 1), 0), bev=3.4, top=.94)
    for s in (-1, 1):
        for z in (-1, 1):
            m.crystal((s * 14, -4, z * 11.6), (s * 15.4, [58, 74, 46][(s + z * 2) % 3], z * 12.6), 7.6, [ICE, DEEP, PALE][(s + z) % 3], sides=5, shoulder=.8)
            m.spike((s * 11.6, 99, z * 9.4), (s * 15.4, 122 + s * z * 5, z * 12.6), 7, color=PALE, belly=.2, tip=SNOW)
        m.box((4.6, 26, 1.6), (s * 5.6, 74, -12.4), NAVY, top=.7, edges=False, bev=.6)
        m.box((2.2, 20, 1.4), (s * 5.6, 73.4, -12.9), glow, top=.5, edges=False, bev=.4)
    m.box((19, 4.6, 28.8), (0, 32, 0), SNOW, edges=False, bev=1.5)
    m.box((33.4, 4.5, 14), (0, 32, 0), SNOW, edges=False, bev=1.5)
    m.box((34.5, 5, 29.5), (0, 99, 0), SNOW, bev=1.6, wild=.02)
    m.crystal((0, 100, 0), (0, 163, 0), 25, second, sides=6, shoulder=.3, foot=.9)
    m.spike((0, 123, 0), (0, 165, 0), 20, color=SNOW, belly=.02, sides=6, foot=1)
    drops(m, [(x, 97, -14.6) for x in (-13, 0, 12)], 15, 3)
    return m


m = tower("ice_tower1", 61, ICE, "8ab8f0", CYAN, 3)
m.box((15, 3.4, 5), (0, 56, -14), SNOW, bev=1, edges=False)       # balcony
m.box((13, 5, 3.4), (0, 52.4, -13.4), DEEP, top=(1, 1.3), edges=False, bev=.8)
m = tower("ice_tower2", 64, DEEP, PALE, VIOLET, -4)
m.plate([(-5, 52), (5, 52), (5, 28), (0, 21), (-5, 28)], 1.2, (0, 0, -15.6), RED)     # banner
m.gem((6, 6, 1.6), (0, 42, -16.4), GOLD, sides=8)

# The spire in their middle: 50 wide, roof from 158 to 256, a heart of light floats above it at 282.
m = Model("ice_spire", 67, reach=24)
for i, (w, y, h, c) in enumerate(((52, -2, 50, DEEP), (47, 46, 44, ICE), (49, 88, 74, "8ab8f0"))):
    m.box((w, h, w * .84), (0, y + h / 2, 0), c, bev=6, top=.95)
for s in (-1, 1):
    for z in (-1, 1):
        m.crystal((s * 23, 40, z * 18), (s * 26, 128 + z * 9, z * 21), 12, [PALE, DEEP][(s * z + 1) // 2], sides=6, shoulder=.8)
    m.crystal((s * 30, 146, 0), (s * 33, 212, 0), 13, DEEP, sides=5, shoulder=.45)
    m.box((3.6, 34, 2), (s * 15.6, 120, -21.6), VIOLET, top=.4, edges=False, bev=.6)
for z in (-1, 1):
    m.crystal((0, 146, z * 26), (0, 200, z * 30), 13, ICE, sides=5, shoulder=.45)
m.box((56, 7, 47), (0, 160, 0), SNOW, bev=2.4)
m.box((32, 6, 45), (0, 88.6, 0), SNOW, edges=False, bev=1.8)
m.box((52, 5.9, 20), (0, 88.6, 0), SNOW, edges=False, bev=1.8)
m.crystal((0, 160, 0), (0, 262, 0), 42, PALE, sides=8, shoulder=.3, foot=.92)
m.spike((0, 194, 0), (0, 264, 0), 36, color=SNOW, belly=.03, sides=8, foot=1)
m.drum(13.5, 3, (0, 124, -20.8), NAVY, (-90, 0, 0), sides=12)
for i in range(6):                                  # a snowflake shines on its front
    with m.push((0, 124, -22.6), (0, 0, i * 60)):
        m.box((1.7, 11.5, .8), (0, 5.7, 0), CYAN, edges=False, bev=.3)
        for s in (-1, 1):
            m.box((1.3, 5, .6), (s * 1.7, 8.4, 0), CYAN, (0, 0, s * -48), edges=False, bev=.3)
m.crystal((0, 282, 0), (0, 305, 0), 16, CYAN, sides=6, shoulder=.3, foot=.98)
m.crystal((0, 282.02, 0), (0, 267, 0), 16, VIOLET, sides=6, shoulder=.3, foot=.98)
m.ring(19, 2.4, 2, (0, 282, 0), SNOW, (10, 0, 6), sides=14, gap=.4)
drops(m, [(x, 157, -23.4) for x in (-22, -12, 10, 21)], 20, 4.6)

# The gate: face of a frost giant with a helmet, his open mouth is the cave. z = 0 is its front, the
# mouth is 60 wide and 52 high, 62 deep.
m = Model("ice_cave", 71, ground=False, reach=20)
for k in range(4):                                  # ribs
    wide, tall, t = 30 - k, 52 - 2 * k, 13 - k
    pt = lambda i: V((-math.cos(math.pi * i / 6) * (wide + t / 2), math.sin(math.pi * i / 6) * (tall + t / 2), 8 + k * 15))
    for i in range(6):
        a, b = pt(i), pt(i + 1)
        with m.push((a + b) / 2, (0, 0, math.degrees(math.atan2(b.y - a.y, b.x - a.x)))):
            m.box(((b - a).length + t * .36, t, 15.6 if k else 16), (0, 0, 0), [PALE, DEEP, ICE, NAVY][k], edges=k == 0, bev=1.6, wild=.01)
for s in (-1, 1):
    m.box((16, 62, 58), (s * 47, 26, 33), DEEP, edges=False, bev=2)
    for i, (x, z, y, h, w) in enumerate(((41, 4.5, -3, 46, 13), (50, 7, -3, 58, 13), (55, 15, -3, 48, 12), (35, -1, 20, 30, 9))):
        m.box((w, h, 11), (s * x, y + h / 2, z + 3), [FROST, PALE, ICE, SNOW][i], (0, 0, s * 2), bev=2, top=(1.15, 1.1), wild=.02, edges=False)  # beard
        m.box((w * .6, h * .5, 9), (s * (x + 1.4), y + h * .62, z + .4), [SNOW, FROST, PALE, FROST][i], (2, 0, s * 4), edges=False, bev=1.6)
    m.box((34, 13, 13), (s * 18, 59, -2), FROST, (0, s * 8, s * -19), bev=2.6, top=.85)          # moustache
    m.box((24, 15, 12), (s * 25, 77, 3), NAVY, bev=2)
    m.gem((15, 9, 6), (s * 24, 77, -2.6), CYAN, (0, 0, s * 10), sides=8)
    m.box((33, 7, 13), (s * 23.5, 86.4, -2), SNOW, (-8, s * 8, s * 13), bev=2.4)                 # brows
    m.box((14, 24, 26), (s * 49, 76, 16), ICE, (0, s * -14, 0), bev=3)
    horn(m, BONE, [(s * 52, 101, 20, 17), (s * 70, 106, 18, 16), (s * 84, 120, 14, 12.5), (s * 88, 138, 8, 8), (s * 83, 154, 2, 1)], OLD, sides=6)
    m.drum(11.6, 8, (s * 55, 102, 20), GOLD, (0, 0, s * -84), sides=8, bev=1.4)
    rune(m, (s * 30, 100, -2.4), 4, 1 + s, CYAN)
    for k in range(3):                              # light between the ribs
        m.crystal((s * (39 - k), -1, 15.6 + k * 15), (s * (35 - k), 17 - k * 3, 16 + k * 15), 3.6, VIOLET, sides=5)
m.box((100, 34, 52), (0, 82, 33), ICE, bev=5, edges=False)
m.box((13, 21, 14), (0, 73, -5), PALE, (-9, 0, 0), bev=3, top=.62)                               # nose
m.box((106, 12, 60), (0, 100, 28), IRON, bev=3)                                                  # helmet
m.box((98, 20, 52), (0, 114, 32), STONE, bev=5, top=.72)
m.box((56, 12, 34), (0, 127, 33), STONE, bev=4, top=.6)
m.box((12, 36, 58), (0, 116, 30), GOLD, bev=3, top=(.7, .5))
m.box((9, 14, 5), (0, 91, -3.6), GOLD, bev=1.5, top=1.2)
m.spike((0, 130, 34), (0, 158, 34), 13, color=PALE, belly=.2, sides=6, tip=SNOW)
for x in (-44, -15, 15, 44):
    m.box((5, 5, 3), (x, 100, -2.6), GOLD, (0, 0, 45), edges=False, bev=1)
for s in (-1, 1):
    m.box((26, 5, 40), (s * 33, 124.6, 31), SNOW, (0, 0, s * -8), edges=False, bev=2, top=.8)
m.box((78, 70, 8), (0, 33, 65), NAVY, edges=False, bev=1)
for i, (x, h) in enumerate(((-21, 30), (21, 34))):
    m.crystal((x, -1, 60), (x * 1.1, h, 57), 7, [ICE, DEEP][i % 2], sides=5)
for i in range(-4, 5):                              # teeth
    x = i * 6
    y = 52 * math.sqrt(1 - (x / 31) ** 2) + 2
    m.spike((x, y, 3), (x, y - 15 + abs(i) * 1.7 - i % 2 * 3, 2), 4.6, color=SNOW if i % 2 else FROST, belly=.05)

# ---- small things
m = Model("ice_tuft", 81)                           # grass full of frost
for i in range(6):
    m.spike((0, -.1, 0), polar(i * 60, .5 + i % 3 * .4, 1.2 + i % 2 * .9), .5, .3, ["5aa0b0", FROST, "78c0cc", SNOW][i % 4], roll=i * 60)
m = Model("ice_berry", 83)                          # bush with snow and berries
m.drum(1.5, 1.3, (0, .6, 0), "35868a", sides=6, top=.8, bev=.2)
m.drum(1.25, .7, (0, 1.4, 0), SNOW, sides=6, top=.6, bev=.25)
for i in range(4):
    m.spike(polar(i * 90 + 30, 1.1, .7), polar(i * 90 + 30, 2.1, 1), .6, color="48989c")
    m.box((.42, .42, .42), polar(i * 90 + 75, 1.45, .7 + i % 2 * .3), RED, (0, -i * 90 - 75, 0), edges=False)
m = Model("ice_pebbles", 85)
for i in range(4):
    m.rock((1.6 - i * .2, 1, 1.3), polar(i * 100, 1.1, -.12), [ICE, SNOW, DEEP, PALE][i], (0, i * 33, 0), edges=False)
m = Model("ice_shards", 87)                         # little crystals, they do not shine
for i, (w, d, h) in enumerate(((0, .2, 2.6), (90, .9, 1.7), (200, .8, 2), (300, .9, 1.3))):
    m.crystal(polar(w, d * .6, -.1), polar(w, d * 1.7, h), .8, ["8f7ce8", ICE, PALE, "b4a4ff"][i], sides=5)
m = Model("ice_axe", 89)                            # somebody has lost it
pole(m, (0, -.2, 0), (.9, 3.2, 0), .3, OAK)
m.plate([(.5, 2.1), (-1, 2.9), (-.5, 3.9), (.2, 4.2), (.9, 3)], .25, color=STEEL)
m.drum(1, .5, (0, .15, 0), SNOW, sides=6, top=.6)
shield(m, .9, (1.2, .6, -.6), (35, -20, 0), RED, CREAM, 7)

# ---- on the walls and along the ways
m = Model("ice_ledge", 91, ground=False, open_back=True)
for i in range(-2, 3):
    deep = 7.6 - abs(i) * 1.5
    m.box((3.4, 1.3, deep), (i * 3, -.65, -deep / 2), SNOW, edges=False, bev=.4)
    m.box((3, 1.4, deep * .8), (i * 3, -1.9, -deep * .4), [ICE, DEEP][i % 2], top=(1, 1.2), edges=False, bev=.3)
    drops(m, [(i * 3 + i % 2 - .5, -1.2, -deep * .93)], 3.6, 1)
m = Model("ice_basket", 93, ground=False)           # shield and fur on a rope, fish dry on it
pole(m, (0, 0, 0), (0, -2.6, 0), .25, CREAM)
m.box((5, .5, .5), (0, -2.6, 0), OAK, edges=False)
for s in (-1, 1):
    pole(m, (0, -.9, 0), (s * 2.2, -2.5, 0), .2, CREAM)
for k in range(4):
    x = -1.8 + k * 1.2
    m.gem((.8, 2.1 + k % 2 * .5, .6), (x, -4 - k % 2 * .2, 0), ["ec7a3c", TEAL, STEEL, "ec7a3c"][k], sides=5)
    m.spike((x, -4.9 - k % 2 * .4, 0), (x, -6 - k % 2 * .4, 0), .25, .9, GOLD, belly=.9)
m.box((4, .45, .9), (0, -2.25, 0), SNOW, edges=False)
m = Model("ice_post", 95)                           # the lantern hangs at (0, 8.1, -2)
snow(m, 1.9, .9, sides=7)
m.box((1, 8.6, 1), (0, 4.6, 0), OAK, bev=.25)
for y, c in ((2.6, RED), (6.9, TEAL)):
    m.box((1.35, .7, 1.35), (0, y, 0), c, edges=False, bev=.15)
horn(m, OAK, [(0, 8, .8, .8), (0, 8.9, -.8, .8), (0, 8.7, -2.2, .7), (0, 9.7, -3.2, .6)], DARKOAK)
m.spike((0, 8.6, .3), (0, 10.8, .9), .9, color=DARKOAK, belly=.1)
m.box((1.5, .6, 1.6), (0, 9.2, .1), SNOW, edges=False)
drops(m, [(0, 8.3, -1.1), (.1, 8.4, -2.7)], 1.3, .4)
m = Model("ice_lantern", 97, ground=False)          # frame around a light of 1 x 1.5 x 1 at y = -1.8
pole(m, (0, 0, 0), (0, -.8, 0), .2, IRON)
m.drum(1.15, .7, (0, -.8, 0), IRON, sides=6, top=.4)
m.drum(.8, .35, (0, -.45, 0), SNOW, sides=6, top=.5)
m.drum(1, .35, (0, -2.75, 0), IRON, sides=6)
for i in range(3):
    horn(m, BONE, [polar(i * 120 + 30, .9, -2.6) + (.25,), polar(i * 120 + 30, 1.25, -1.8) + (.25,), polar(i * 120 + 30, .9, -.9) + (.22,)])
m.spike((0, -2.8, 0), (0, -3.9, 0), .6, color=PALE)
