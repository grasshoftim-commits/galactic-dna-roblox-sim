"""The jungle planet: a sunken Maya city of carved stone, jade and gold, swallowed by blocky trees,
strangling roots, carnivorous plants and glowing mushrooms."""
from wild import *

STONE, DARK, PALE, CLAY = "8f9a86", "57655f", "bcbd9e", "b5623f"
JADE, GOLD, HOLE = "2fae96", "e4aa3c", "20262a"
DEEP, GREEN, LEAF, LIME, TEAL, MOSS = "1c6240", "2a8a4a", "4cb043", "a6d848", "1f8c7c", "6f9c3c"
BARK, BARK2, WOOD = "7d5239", "543830", "a87748"
PINK, RED, ORANGE, VIOLET, CREAM = "f0609c", "d2344e", "f58c36", "8350cc", "f2e6c6"
GLOW, CYAN = "c0f080*", "84e8ec*"
STEEL = "7c8794"


def glyph(m, size, color, inner, core, shape=0):
    """Carved sign on the plane z = 0, `size` wide."""
    m.box((size, size, .9), (0, 0, 0), color, edges=False, bev=.14 * size ** .5)
    if shape == 0:
        m.box((size * .7, size * .7, .5), (0, 0, -.45), inner, edges=False, bev=.1)
        m.box((size * .34, size * .34, .6), (0, 0, -.7), core, (0, 0, 45), edges=None)
    else:
        for k in (-1, 0, 1):
            m.box((size * .74, size * .15, .5), (0, k * size * .25, -.45), inner if k else core, edges=None)


def mask(m, w, stone, pale, eye, ears=True, hat=True):
    """Face of a Maya god, `w` wide and as high, on the plane z = 0, looks along -z. All blocks."""
    k = w / 10
    b = lambda size, at, color, rot=(0, 0, 0), **more: m.box([q * k for q in size], [q * k for q in at], color, rot, **dict(dict(edges=False, bev=.24 * k), **more))
    flat = dict(edges=None)
    b((8, 7.2, 2), (0, 0, -.4), stone)
    for s in (-1, 1):
        b((2.7, 2.3, .8), (s * 2.1, 1.2, -1.3), HOLE, **flat)
        b((1.5, 1.2, .8), (s * 1.9, 1.1, -1.6), eye, **flat)
        b((3.6, 1.1, 2), (s * 2.1, 2.9, -1.3), pale, (0, 0, -s * 12))
        b((2, 1.6, 1.3), (s * 2.9, -1.3, -1.4), pale, **flat)
        if ears:
            b((1.8, 4.4, 1.5), (s * 4.9, .2, -.3), stone)
            b((1.9, 1.9, 1), (s * 5, -1, -1.2), JADE, (0, 0, 45), **flat)
    b((1.8, 3.8, 1.8), (0, .5, -1.9), pale, top=(.6, .7))
    b((5.2, 1.8, .8), (0, -2.6, -1.3), HOLE, **flat)
    for x in (-1.6, 0, 1.6):
        b((1.1, 1.1 + (x == 0) * .4, .7), (x, -2.2, -1.7), CREAM, **flat)
    b((5.6, 1, 2), (0, -3.9, -1.1), pale)
    if hat:
        b((9.4, 1.7, 2.8), (0, 4.5, -.5), GOLD)
        b((2, 2, 1), (0, 4.6, -2), JADE, (0, 0, 45), **flat)


# ---- the walls: masonry of a city, with roots, signs and faces
def overgrown(m, r):
    i = int(m.name[-1])
    if i == 1:
        with m.push((r.uniform(-4, 4), 15, -4.6)):
            mask(m, 9.4, STONE, PALE, HOLE, hat=False)
        for x in (-10, 10.5):
            vine(m, (x, 28, -5.4), 15, MOSS, PINK, 1.1, 1)
    elif i == 2:
        # Roots come over the edge and hold the wall.
        for k, x in enumerate((-9, -2.5, 5, 10)):
            y = [3, 9, 1, 12][k]
            m.chain([BARK, BARK2][k % 2], [(x, 30, -6, 2.6), (x + 2, 21, -5.6, 2.2), (x - 1.4, 13, -5, 1.7), (x + 1 + k, y, -4.4, 0)], edges=False)
        for x, y, w in ((-5.6, 9, 4), (-3.4, 6.4, 3), (7.6, 17, 3.6)):
            m.box((w, 1.1, 3.2), (x, y, -5), ORANGE, top=.7, edges=False)
            m.box((w * .8, .4, 2.6), (x, y - .7, -4.9), CREAM, edges=False)
    else:
        for k, (x, y) in enumerate(((-8, 19), (1.4, 10), (9, 17.5))):
            with m.push((x, y, -4.9), (0, 0, r.uniform(-9, 9))):
                glyph(m, 4.8, PALE, CLAY, JADE, k % 2)
        vine(m, (-2.4, 28, -5.2), 12, MOSS, ORANGE, 1.1, 1)
        vine(m, (5.4, 28, -5.2), 9, GREEN, None, .9, 1)


for i in range(3):
    cliff("jungle_cliff%d" % (i + 1), 13 + i * 9, [STONE, DARK, "76867a", PALE, MOSS], LEAF, [GREEN, LIME, MOSS, TEAL],
          overgrown, chunk=(6.5, 10), high=(5, 9), wild=.03)
step("jungle_step", 6, [STONE, MOSS, DARK, LEAF], LEAF, None, stones=15, wild=.04)
patch("jungle_patch1", 15, count=9)
patch("jungle_patch2", 19, count=9)

# ---- trees. Giant ones are 60 high, the trunk is 4 thick below and 3 above
m = Model("jungle_kapok", 3)                        # umbrella of flat layers on roots like walls
m.drum(4.3, 32, (0, 16, 0), BARK, sides=7, top=.8, bev=0)
m.drum(3.4, 30, (0, 45, 0), WOOD, sides=7, top=.75, bev=0)
for k in range(5):
    root(m, k * 72 + 20, 15 + k % 2 * 6, 10.5 + k % 2, 1.8, BARK2 if k % 2 else BARK, 2.6)
for k, (a, d, y, r) in enumerate(((30, 18, 52, 15), (150, 19, 56, 16), (265, 17, 48, 14))):
    x, _, z = polar(a, d)
    m.beam((0, y - 15, 0), (x * .9, y - 1, z * .9), 2.4, color=BARK, edges=False, end=.7)
    pad(m, (x, y, z), r, 7, GREEN, LEAF, LIME, 5, a)
    vine(m, (x * 1.2, y - 2, z * 1.2), 11 + k * 3, MOSS, PINK, 1.1, 1)
pad(m, (0, 63, 0), 19, 9, DEEP, GREEN, LEAF, 6, 10, LEAF)
m.box((12, 3, 11), (-3, 72, 2), LIME, (0, 20, 0), edges=False, bev=.8, top=.7)
m.box((4.6, 9, 1.6), (0, 13, -4), MOSS, edges=False, bev=.4)

m = Model("jungle_fig", 5)                          # strangler: a cage of roots around an old trunk
m.drum(3.2, 52, (0, 26, 0), BARK2, sides=6, top=.8, bev=0)
for k in range(6):
    a = k * 60
    m.chain([WOOD, BARK][k % 2], [(*polar(a, 6.4, -.5), 2.4), (*polar(a + 24, 3.9, 11 + k % 3 * 3), 2), (*polar(a - 14 + k * 6, 3.3, 28), 1.8), (*polar(a + 30, 2.6, 46), 1.6)], edges=None)
for y, a in ((24, 20),):
    m.ring(4.2, 1.3, 1.4, (0, y, 0), BARK, (6, a, 8), sides=6, edges=None)
for k, (a, d, y, r) in enumerate(((85, 16, 53, 14), (205, 18, 50, 15), (325, 17, 56, 15))):
    x, _, z = polar(a, d)
    m.beam((0, y - 13, 0), (x * .9, y - 1, z * .9), 2.2, color=BARK, edges=False, end=.7)
    pad(m, (x, y, z), r, 9, DEEP, TEAL, LEAF, 4, a + 20, GREEN)
    x, _, z = polar(a + 12, d + 5)
    m.beam((x, 0, z), (x, y, z), 1, color=WOOD, edges=None)
pad(m, (0, 62, 0), 18, 11, DEEP, TEAL, GREEN, 6, 0)
m.box((11, 4, 10), (3, 73, 0), LEAF, (0, 15, 0), edges=False, bev=.9, top=.7)
for k in range(4):
    m.box((2.2, 2.2, 2.2), polar(k * 90 + 30, 19 - k, 55 - k * 2), VIOLET, (40, 0, 40), edges=None)

m = Model("jungle_palm", 7)                         # rings of bark, leaves like sails, coconuts
for k in range(5):
    m.drum(3.5 - k * .3, 12, (0, 5.8 + k * 11.6, 0), [BARK, WOOD][k % 2], (0, k * 15, 0), sides=6, top=.84, bev=0)
for k in range(3):
    m.rock((4, 3.4, 3), polar(k * 120, 3.4, -.4), BARK2, (0, -k * 120, 0), edges=False)
m.gem((9, 6, 9), (0, 59, 0), GREEN, sides=7)
for k in range(9):
    a, n = k * 40, k % 3
    far, y = (31, 27, 20)[n], (60, 63, 66)[n]
    frond(m, [polar(a, 1, y - 2), polar(a, far * .36, y + 7 + n * 3), polar(a, far * .72, y + 3 + n * 4), polar(a, far, y - 9 + n * 6)], 8 - n, [LEAF, GREEN, LIME][n], .9, .35)
for k in range(5):
    m.gem((3.6, 3.8, 3.6), polar(k * 72 + 20, 4.4, 55.6), GOLD if k % 2 else BARK2, sides=5)
m.spike((0, 61, 0), (1, 73, 0), 2.6, color=LIME, sides=3)

m = Model("jungle_branch", 9, ground=False)         # the seat of a monkey: 0 high, 11.5 in front
m.chain(BARK, [(0, -3.4, -1, 2.6), (.4, -1.9, -7, 2.3), (0, -1.1, -12, 2), (0, -1, -17.5, 1.5)], BARK2, edges=None)
m.beam((.2, -1.4, -9), (4.6, 1.6, -13.5), 1, color=BARK2, edges=False, end=.6)
m.box((3.6, 1, 4), (0, -.52, -11.5), WOOD, edges=False, bev=.25)
for s in (-1, 1):
    frond(m, [(0, -1, -17), (s * 2.6, 1, -19.4), (s * 4.6, -2, -21.6)], 2.6, [LIME, LEAF][s > 0], .4)
frond(m, [(0, -.8, -17), (0, 1.4, -20), (0, -.6, -24)], 3, LEAF, .5)
m.box((3.4, 1.8, 3), (4.8, 2, -14), GREEN, (0, 30, 0), edges=False, bev=.5)
vine(m, (0, -1.6, -15), 6, MOSS, ORANGE, .6, 1)

m = Model("jungle_slim", 11)                        # 50 high: three slanted roofs of leaves
m.drum(2.1, 50, (0, 25, 0), WOOD, sides=6, top=.62, bev=0)
for k in range(3):
    root(m, k * 120 + 20, 9 + k * 2, 5, 1.2, BARK, 1)
for k, (x, z, y, r) in enumerate(((5, 2, 33, 8), (-4, -3, 42, 9.5), (1, 1, 51, 12))):
    m.beam((0, y - 7, 0), (x, y, z), 1.4, color=BARK, edges=None)
    for a in range(3):
        q = polar(a * 120 + k * 40, 1)
        frond(m, [(x + q[0] * r * .7, y + 1, z + q[2] * r * .7), (x + q[0] * r * 1.1, y + 1, z + q[2] * r * 1.1), (x + q[0] * r * 1.35, y - 4, z + q[2] * r * 1.35)], r * .55, LEAF, .8, .8)
    m.box((r * 2, 3.4, r * 1.8), (x, y, z), [GREEN, DEEP, GREEN][k], (0, k * 40, 0), top=.84, bev=1.1)
    m.box((r * 1.3, 2.6, r * 1.2), (x, y + 2.6, z), [LEAF, TEAL, LIME][k], (0, k * 40 + 30, 0), top=.8, edges=False, bev=.7)

m = Model("jungle_banana", 13)                      # 18 high
for k in range(3):
    m.drum(1.6 - k * .2, 4.3, (0, 2 + k * 3.8, 0), ["94a84e", "7c9444", "a8ba5c"][k], (0, k * 20, 0), sides=6, top=.86, bev=.2)
for k in range(7):
    a, n = k * 51.4, k % 2
    frond(m, [polar(a, .6, 11), polar(a, 5.4 - n, 17.4 + n * 2), polar(a, 11 - n * 2, 11 + n * 3)], 4.6, [LEAF, LIME, GREEN][k % 3], .5)
m.beam((0, 11.5, -.6), (0, 9.6, -3), .6, color=LEAF, edges=False)
for k in range(6):
    a = k * 60
    x, _, z = polar(a, .8)
    m.spike((x, 9.6 - k % 2 * 1.3, z - 2.9), (x * 2.6, 7 - k % 2 * 1.3, z * 2.2 - 2.9), 1, color=GOLD, belly=.5)
m.spike((0, 8, -2.9), (0, 4.4, -2.9), 1.7, color=VIOLET, belly=.5)

m = Model("jungle_crown", 15, ground=False)         # lonely tree top, radius 20
pad(m, (0, 0, 0), 15.5, 10, DEEP, GREEN, LEAF, 6, 0, LEAF)
m.box((12, 5, 11), (9, 5, -7), LEAF, (0, 30, 0), edges=False, bev=1.2, top=.8)
m.box((7, 3, 6), (9.5, 8.4, -7), LIME, (0, 50, 0), edges=False, bev=.8, top=.8)
m.box((9, 4, 8), (-7, 9, -4), TEAL, (0, 30, 0), edges=False, bev=1, top=.75)

m = Model("jungle_giant", 17)                       # far behind the temple, 158 high
m.drum(8, 150, (0, 75, 0), BARK2, sides=6, top=.7, bev=0)
for k in range(3):
    root(m, k * 120 + 60, 46, 24, 5, BARK, 5)
pad(m, (0, 156, 0), 36, 24, DEEP, GREEN, LEAF, 6, 0, TEAL)
pad(m, (24, 120, -12), 22, 16, DEEP, TEAL, None, 3, 20)
pad(m, (-22, 134, -14), 18, 14, GREEN, LEAF, None, 3, 50)

# ---- green things
m = Model("jungle_bush", 21)                        # 10 wide
m.rock((7.4, 4.6, 6.4), (0, -.3, 0), DEEP, (0, 10, 0), edges=False, bev=.9)
m.rock((4.6, 6.4, 4.4), (1.4, -.2, .8), GREEN, (0, 40, 4), edges=False, bev=.9)
m.rock((3.6, 3.8, 3.4), (-2.8, -.2, -1.7), LEAF, (0, 20, 0), edges=False, bev=.7)
m.box((2.4, 1, 2.3), (1.1, 6.4, .8), LIME, (0, 20, 0), edges=False, bev=.3)
for a in (-10, 60, 130, 290):
    frond(m, [polar(a, 2.4, 2), polar(a, 4.6, 3.4), polar(a, 6, 1)], 2.2, LIME if a == 60 else LEAF, .4)

m = Model("jungle_bigleaf", 23)                     # 10 wide, leaves like doors
for k in range(5):
    a, h = k * 72 + 10, 5.6 + k % 3 * 2
    m.beam((0, -.2, 0), polar(a, 2.6, h - .5), .6, color=GREEN, edges=None)
    frond(m, [polar(a, 2, h - .8), polar(a, 5.4, h + 1.2), polar(a, 8.4, h - .4), polar(a, 10, h - 4)], 5, [LIME, LEAF, TEAL][k % 3], .6, .5)
m.box((1.8, 2, 1.8), (0, .9, 0), DEEP, edges=None, top=.5)

m = Model("jungle_fern", 25)                        # 4 wide
for k in range(7):
    a, n = k * 51.4, k % 2
    frond(m, [(0, 0, 0), polar(a, 1, 1.5 + n * .8), polar(a, 2.3 - n * .5, .8 + n)], .85, [LEAF, LIME, GREEN][k % 3], .14)

m = Model("jungle_orchid", 27, ground=False)        # on a trunk, hangs to the front
m.box((2.6, 1.4, 1.6), (0, -.2, .4), MOSS, edges=False)
for s in (-1, 1):
    m.beam((s * .5, 0, 0), (s * 1.3, 2.8, -2.4), .4, color=LEAF, edges=None)
    for k in range(5):
        x, y, _ = [math.sin(k * 1.2566) * 1.5, math.cos(k * 1.2566) * 1.5, 0]
        m.spike((s * 1.3, 2.8, -2.5), (s * 1.3 + x, 2.8 + y, -3), 1, .4, PINK if s > 0 else VIOLET, belly=.55, sides=3)
    m.box((.7, .7, .7), (s * 1.3, 2.8, -2.8), GOLD, (0, 0, 45), edges=None)

m = Model("jungle_deadlog", 29)                     # 12 long along x
for k in range(3):
    m.drum(1.9 - k * .15, 4.2, (-4 + k * 4, 1.4, 0), [BARK2, BARK, BARK2][k], (k * 15, 0, 90), sides=7, bev=0)
m.drum(1.35, 12.5, (0, 1.4, 0), WOOD, (0, 0, 90), sides=6, bev=0)
m.box((6.5, .9, 2.6), (-.6, 3, 0), MOSS, edges=False, bev=.3)
m.beam((2, 2, .4), (3.6, 4.6, 1), .9, color=BARK, edges=False)
for x, h, c in ((-3.4, 2, ORANGE), (-1.6, 1.3, CYAN), (4.4, 1.7, ORANGE)):
    m.box((.6, h, .6), (x, 2.8 + h / 2, -.5), CREAM, edges=False)
    m.box((2, .9, 2), (x, 2.9 + h, -.5), c, top=.55, edges=False)

m = Model("jungle_hedge", 31)                       # 66 long, leans on the cliffs
for k, (x, w, h) in enumerate(((-26, 20, 17), (-8, 20, 21), (10, 19, 15), (27, 19, 20))):
    m.rock((w, h, 9), (x, -.5, 4), [DEEP, TEAL, GREEN, DEEP][k], (3, k * 9 - 12, 0), top=.74, edges=False, bev=1.6)
for k, (x, w, h) in enumerate(((-31, 13, 8), (-17, 15, 10), (1, 14, 7), (18, 16, 11), (32, 10, 7))):
    m.rock((w, h, 8), (x, -.5, -1), [LEAF, GREEN, LEAF, MOSS, GREEN][k], (4, 14 - k * 8, 0), top=.7, edges=False, bev=1.4)
for k in range(8):
    x = -30 + k * 8.6
    frond(m, [(x, 4, -3), (x + 1, 12 - k % 3 * 2, -6), (x + 2 - k % 2 * 4, 4 - k % 3, -10)], 4.4, [LIME, LEAF, TEAL][k % 3], .6)
for x, y, c in ((-20, 11, PINK), (4, 7.6, ORANGE), (20, 11.6, PINK)):
    m.box((2.6, 2.6, 2.6), (x, y, -4), c, (40, 0, 40), edges=None)

m = Model("jungle_liana", 33, ground=False, reach=6) # 120 long along z, hangs 40 deep
hang = lambda z, k=12: -k * (1 - (z / 60) ** 2)
for s in (0, 1):
    pts = [(math.sin(k * 1.9 + s * 3) * 1.1, hang(-60 + k * 15) + math.cos(k * 1.9 + s * 3) * 1.1, -60 + k * 15, 1.5 - s * .4) for k in range(9)]
    m.chain([BARK2, MOSS][s], pts, [BARK, GREEN][s], edges=None)
for k, z in enumerate((-36, -12, 10, 32)):
    vine(m, (0, hang(z), z), 7 + k * 3 % 7, GREEN, [PINK, None, ORANGE][k % 3], .8, 1)

m = Model("jungle_gate", 35, ground=False, reach=8)  # over the way, 152 long along x
hang = lambda x: -12 * (1 - (x / 76) ** 2)
for s in (0, 1):
    pts = [(-76 + k * 15.2, hang(-76 + k * 15.2) + math.sin(k * 2 + s * 3.1) * 1.8, math.cos(k * 2 + s * 3.1) * 1.4, 2.6 - s * .8) for k in range(11)]
    m.chain([BARK, MOSS][s], pts, [BARK2, GREEN][s], edges=None)
for k, x in enumerate((-44, -22, 22, 44)):
    vine(m, (x, hang(x), 0), 7 + k * 5 % 8, GREEN, [PINK, GOLD][k % 2], 1, 1)
with m.push((0, -21, 0)):                           # wooden mask in the middle
    for s in (-1, 1):
        m.beam((s * 3.4, 4, 0), (s * 4.6, 10, 0), .7, color=WOOD, edges=False)
    mask(m, 11, CLAY, GOLD, GLOW, hat=False)
    for k in range(5):
        m.spike((-4 + k * 2, 3.4, .3), (-8 + k * 4, 11 - abs(k - 2) * 1.5, .6), 2, .7, [TEAL, ORANGE, LIME, ORANGE, TEAL][k], belly=.5)
    m.box((5, 3, 1.4), (0, -5, -.3), WOOD, top=(1.5, 1), edges=False)

m = Model("jungle_slab", 37)                        # of the old road, 10 wide
m.box((5.6, .5, 7.4), (-2.3, .05, 0), PALE, (0, 3, 0), edges=False, bev=.14, wild=.03)
m.box((4.4, .44, 4.2), (2.9, .03, -1.6), STONE, (0, -5, 0), edges=False, bev=.14, wild=.03)
m.box((4, .46, 3), (2.8, .03, 2.3), "a4aa90", (0, 4, 0), edges=False, bev=.14, wild=.03)
m.box((2.2, .2, 2.2), (-2.3, .32, 0), JADE, (0, 45, 0), edges=False, bev=.06)
m.box((1.4, .24, 2), (.5, .14, 3), MOSS, (0, 20, 0), edges=False, bev=.08)

# ---- flowers, mushrooms and what bites
m = Model("jungle_flower", 41)                      # 17 high, looks to the front
m.chain(GREEN, [(0, -.3, 0, 1.9), (.5, 5, 1.6, 1.6), (0, 10, 1.6, 1.4), (0, 15.4, -.6, 1.2)], LEAF, edges=False)
for k in range(4):
    a = k * 90 + 45
    frond(m, [polar(a, .6, .4), polar(a, 4, 4 + k % 2 * 2), polar(a, 7.6, 1.4 + k % 2 * 2)], 3.4, [GREEN, LEAF][k % 2], .5)
with m.push((0, 15.6, -.8), (-52, 0, 0)):
    for n, (c, far, lift) in enumerate((("c8327c", 8.2, 1), (PINK, 5.6, 2.6))):
        for k in range(6 - n):
            a = k * 360 / (6 - n) + n * 30
            frond(m, [polar(a, .8, .2 + n * .4), polar(a, far * .6, lift), polar(a, far, lift + .6 - n)], 4.8 - n, c if k % 2 or n else "a82a74", .7, .5)
    m.drum(2, 1.5, (0, 1.2, 0), GOLD, sides=7, top=.8)
    for k in range(5):
        m.spike(polar(k * 72, .9, 1.6), polar(k * 72, 1.7, 4.2), .7, color=GLOW, belly=.8)

m = Model("jungle_shrooms", 43)                     # 18 high, two giants and their children
for (x, z, h, w) in ((0, 5, 16.2, 7.5), (0, -5, 10.1, 4.8)):
    m.drum(h * .13, h * .84, (x, h * .41, z), CREAM, sides=6, top=.72, bev=0)
    m.drum(w * .82, h * .05, (x, h * .8, z), CYAN, sides=8, bev=0)
    m.drum(w, h * .16, (x, h * .9, z), VIOLET, sides=8, top=.82, bev=.7)
    m.drum(w * .72, h * .15, (x, h * 1.03, z), "a070e0", (0, 20, 0), sides=7, top=.7, bev=.6)
    for k in range(4):
        m.box((w * .3, .7, w * .26), (x + polar(k * 90 + 20, w * .72)[0], h * .985, z + polar(k * 90 + 20, w * .72)[2]), CREAM, (0, -k * 90 - 20, 0), edges=None)
for x, z, h in ((4, -1, 4.4), (-3.6, -2, 3.2), (4.6, 7, 3)):
    m.box((h * .24, h, h * .24), (x, h / 2, z), CREAM, edges=None)
    m.box((h * .9, h * .4, h * .9), (x, h, z), VIOLET, top=.5, edges=False)
m.rock((7, 1.6, 12), (0, -.5, 0), MOSS, edges=False)

m = Model("jungle_trap", 45)                        # 19 high, two jaws that look to the front
m.chain(GREEN, [(0, -.3, 0, 2.6), (.6, 4, 2.8, 2.2), (0, 8.4, 3.2, 2), (0, 12.6, 1.2, 2.2)], LEAF, edges=False)
for k in range(6):
    a = k * 60 + 20
    frond(m, [polar(a, .8, .2), polar(a, 4.4, 3.4 - k % 2), polar(a, 8.2, .6)], 3.6, [DEEP, TEAL, GREEN][k % 3], .6)
with m.push((0, 13.3, 1.4)):
    m.gem((6, 5, 5), (0, 0, .4), LEAF, sides=6)
    for s, tilt in ((1, 36.7), (-1, -13.7)):
        with m.push((0, 0, 0), (tilt, 0, 0)):
            m.box((9.4, 1.8, 9.6), (0, s * .8, -4.4), LIME if s > 0 else LEAF, bev=.9, top=.86 if s > 0 else 1)
            m.box((7.6, .7, 8), (0, -s * .25, -4.3), RED, edges=False, bev=.2)
            if s > 0:
                m.box((5, 1.1, 5.4), (0, 2, -4), LEAF, edges=False, bev=.4, top=.7)
                for e in (-1, 1):
                    m.box((2, 2, 2), (e * 2.5, 2.4, -6.6), CREAM, edges=False, bev=.4)
                    m.box((1, 1.2, .6), (e * 2.5, 2.5, -7.6), HOLE, edges=None)
            for k in range(4):
                m.spike((-3.6 + k * 2.4, -s * .2, -8.6), (-3.9 + k * 2.6, -s * 3, -9.4), 1.2, color=CREAM, belly=.1)
            for e in (-1, 1):
                for z in (-6, -3.4):
                    m.spike((e * 4.2, -s * .2, z), (e * 4.8, -s * 2.5, z - .3), 1.1, color=CREAM, belly=.1)
    m.chain(PINK, [(0, .2, -3, 2), (0, -.4, -8, 1.6), (.6, -3.6, -11, 1.3), (1.2, -5, -13.4, 0)], edges=False)
    m.box((1, 1, 1), (0, .9, -5.4), GLOW, (40, 0, 40), edges=None)
for s in (-1, 1):                                   # two cans that swallow insects
    with m.push((s * 5, 0, 2 - s * 3), (0, 0, -s * 8)):
        m.drum(1.1, 4.6, (0, 2.3, 0), TEAL, sides=6, top=1.6, bev=0)
        m.drum(2.1, .6, (0, 4.6, 0), RED, sides=6, bev=0)
        m.drum(1.5, .2, (0, 4.95, 0), HOLE, sides=6, bev=0)
        frond(m, [(0, 4.6, 1.5), (0, 7.2, .6), (0, 6.4, -2)], 2.6, LIME, .4, .7)

m = Model("jungle_bamboo", 47)                      # 36 high, radius 9
for i in range(1, 7):
    a, d = i * 2.4, 9 * (.2 + i / 6 * .7)
    x, z, tall = math.sin(a) * d, math.cos(a) * d, 36 * (1, .8, .92, .7, .97, .76)[i - 1]
    c = ["6cb04a", "c8c054", "589c46"][i % 3]
    for k in range(2):
        h = tall / 2
        m.drum(.95 - k * .1, h, (x, h * (k + .5), z), c, sides=5, bev=0)
        for j in (.45, 1):
            m.box((2 - k * .2, .6, 2 - k * .2), (x, h * (k + j) - .3, z), LIME, (0, 45, 0), edges=None)
    for k in range(1 + i % 2):
        b = i * 57 + k * 170
        q = polar(b, 1)
        y = tall * (.97 - k * .25)
        frond(m, [(x, y, z), (x + q[0] * 3.4, y + 1.8, z + q[2] * 3.4), (x + q[0] * 7, y - 1.6, z + q[2] * 7)], 2, [LEAF, GREEN][k], .3)
for k in range(4):
    m.spike(polar(k * 90, 3, -.2), polar(k * 90, 3.4, 4 + k), 1.3, color=LIME)

m = Model("jungle_rocks", 49)                       # radius 11, 15 high, with an old spiral on it
m.rock((13, 15, 11), (0, -.5, 1), DARK, (0, 8, 0), bev=1.4)
m.rock((9, 9.4, 10), (6.4, -.4, 3), STONE, (0, 35, -4), edges=False, bev=1.1)
m.rock((8, 6.6, 9), (-6.6, -.3, -2), STONE, (0, -30, 4), edges=False, bev=1)
m.box((9, 1.6, 8), (0, 14.6, 1), MOSS, (0, 12, 0), edges=False, bev=.5)
m.box((5.6, 1.2, 6), (6.6, 9.2, 3), LEAF, (0, 35, 0), edges=False, bev=.4)
for w, h, x, y in ((5, 1, 0, 9.6), (1, 4.6, 2.2, 7.4), (4.4, 1, .4, 5.2), (1, 2.6, -1.6, 6.3), (2.2, 1, -.6, 7.4)):
    m.box((w, h, .9), (x, y, -4.55 + (y - 5) * .12), PALE, (-4, 0, 0), edges=False, bev=.15)
for k in range(5):
    a = k * 72
    x, _, z = polar(a, 1)
    frond(m, [(0, 15, 1), (x * 3, 18.4, z * 3 + 1), (x * 6, 15, z * 6 + 1)], 2.2, [LIME, LEAF][k % 2], .4)

m = Model("jungle_log", 51, ground=False)           # fallen trunk, 76 long along x, 3.4 thick
for k in range(5):
    m.drum(3.5 - k % 2 * .25, 15.6, (-30.4 + k * 15.2, 0, 0), [BARK, BARK2][k % 2], (k * 20, 0, 90), sides=8, bev=0)
m.drum(2.6, 77, (0, 0, 0), WOOD, (0, 0, 90), sides=8, bev=0)
for k, (x, w) in enumerate(((-22, 16), (-3, 18), (17, 17))):
    m.box((w, 1.1, 5), (x, 3.3, 0), [MOSS, LEAF, MOSS][k], (0, k * 4 - 4, 0), edges=False, bev=.35)
for s in (-1, 1):
    for k in range(5):
        a = k * 72 + 20
        m.spike((s * 37, math.cos(math.radians(a)) * 2.6, math.sin(math.radians(a)) * 2.6), (s * (41 + k % 2 * 2), math.cos(math.radians(a)) * 2.9, math.sin(math.radians(a)) * 2.9), 1.7, color=BARK2)
m.beam((-12, 1, 1), (-16, 9, 5), 1.9, color=BARK, edges=False, end=.6)
for x, y, w in ((7, 1, 4.4), (10, -.8, 3.2), (-26, .4, 3.6)):
    m.box((w, .9, 2.6), (x, y, -4), ORANGE, top=.7, edges=False)
    m.box((w * .7, .3, 1.8), (x, y - .55, -3.9), GLOW, edges=False)
for k, x in enumerate((-14, 20)):
    vine(m, (x, -2.8, -.5), 5.5 + k % 2 * 2.5, GREEN, PINK, .9, 1)

# ---- ponds
m = Model("jungle_pond", 53)                        # radius 26, shallow: lilies and flat stones
for k in range(14):
    if k % 7 == 4:
        continue
    a = k * 25.7
    m.rock((m.rng.uniform(6, 10), m.rng.uniform(.8, 1.9), m.rng.uniform(3.4, 5)), polar(a, 25.4, -.3), [PALE, STONE, MOSS, "a4aa90"][k % 4], (0, -a, 0), edges=False, bev=.35)
for k, (a, d, r) in enumerate(((20, 10, 4), (95, 16, 3.2), (160, 12, 4.4), (235, 17, 3.6), (300, 11, 3))):
    x, _, z = polar(a, d)
    m.drum(r, .36, (x, .36, z), LEAF if k % 2 else LIME, (0, k * 30, 0), sides=7, bev=0)
    if k % 2 == 0:
        for j in range(5):
            q = polar(j * 72, 1)
            m.spike((x, .5, z), (x + q[0] * 1.8, 2, z + q[2] * 1.8), 1.2, .5, PINK if k else CREAM, belly=.5, roll=j * 72, sides=3)
        m.box((.9, .9, .9), (x, 1.1, z), GOLD, edges=None)
for k in range(5):
    x, _, z = polar(80 + k * 8, 22 + k % 3 * 1.5)
    m.spike((x, -.2, z), (x + .6, 7 + k % 3 * 1.6, z), .8, .5, [GREEN, LEAF][k % 2])
    if k % 2:
        m.box((.9, 2.2, .9), (x + .5, 6.4, z), BARK, edges=None)

m = Model("jungle_mire", 55)                        # piranhas, radius 10; open at the front
for k in range(11):
    a = 35 + k * 29
    m.rock((3.8, 2 + k * 7 % 4 * .5, 2.8), polar(a, 11.2, -.4), ["3e4448", DARK, "2f3a38"][k % 3], (0, -a + k * 11, 0), edges=False, bev=.4)
    if k % 2 == 0:
        m.spike(polar(a + 8, 11.6, .6), polar(a + 12, 8.6, 5 - k % 4 * .5), 1.3, color=BARK2, belly=.1)
with m.push(polar(144, 11.6), (0, 36, 0)):          # somebody was hungry
    m.beam((-4, 1, 0), (4, .8, 0), .9, color=CREAM, edges=None)
    for k in range(4):
        x = -2.7 + k * 1.8
        for s in (-1, 1):
            frond(m, [(x, 1, 0), (x, 2.8, s * 2.1), (x + .3, 4.2, s * 1)], .7, "e0d2aa", .6, .8)
    m.box((2.4, 2, 2.2), (-5.4, 1.5, 0), CREAM, (0, 0, 10), edges=False)
    m.box((.7, .8, 2.3), (-5.9, 1.9, 0), HOLE, (0, 0, 10), edges=False)
for a, d in ((60, 5), (210, 6.4), (290, 4)):
    m.drum(1.4, .2, polar(a, d, .62), "8a9434", sides=6, bev=0)

m = Model("jungle_sign", 57)                        # the word stands on a part of its own, y = 4.9
m.box((1, 8, .9), (-2.4, 4, .7), BARK, (0, 0, 3), edges=False)
m.box((1, 7.6, .9), (2.4, 3.8, .7), BARK2, (0, 0, -3), edges=False)
with m.push((0, 6.6, 0), (0, 0, 4)):
    for y, w, c in ((1.95, 8.2, GOLD), (.1, 7.6, "f0bc4c"), (-1.75, 8, GOLD)):
        m.box((w, 1.8, .5), (0, y, 0), c, edges=False, bev=.14, wild=.01)
    m.box((3, 2.4, .5), (-1.6, 1.2, -.35), CREAM, edges=False, bev=.2)
    m.box((.8, .8, .3), (-1.7, 1.6, -.6), RED, edges=False)
    for k in range(4):
        m.spike((-3 + k * .8, .5, -.45), (-3 + k * .8, -.5, -.45), .6, .4, CREAM, belly=.1)
    m.box((3.4, .4, .4), (1.4, 1.2, -.35), CREAM, edges=False)
    for k in range(3):
        m.box((.35, 2.3 - k * .5, .4), (.6 + k * .9, 1.2, -.4), CREAM, edges=None)
    for s in (-1, 1):
        m.spike((3, 1.2, -.35), (4.2, 1.2 + s * 1.2, -.35), .8, .4, CREAM, belly=.5)

# ---- what is left of the city
m = Model("jungle_ruin", 61)                        # gate 20 high, 22 wide; a fig tree eats it
m.box((22, 1.5, 14), (0, .65, 0), DARK, bev=.4)
m.box((8.4, .5, 4), (0, 1.5, -4.6), PALE, edges=False, bev=.15)
for s in (-1, 1):
    for k in range(4):
        h = 4.6
        m.box((4.5 - k % 2 * .5, h + .1, 4.5 - k % 2 * .5), (s * 7, 1.4 + h * (k + .5), 1), [STONE, PALE, DARK, STONE][k if s > 0 else 3 - k], (0, s * k * 2, 0), edges=False, bev=.35)
    with m.push((s * 7, 8.3, -1.3)):
        glyph(m, 3.2, STONE, CLAY, GLOW, 0)
with m.push((.4, 20.6, 1), (0, 0, -3)):
    m.box((21.4, 3.8, 5.2), (0, 0, 0), PALE, bev=.7)
    with m.push((0, 1, -2.6)):
        mask(m, 7, STONE, PALE, GLOW, hat=False)
    for s in (-1, 1):
        m.box((3.4, 1.4, .6), (s * 6.6, 0, -2.7), CLAY, edges=False)
        m.spike((s * 10, 1, 0), (s * 14, 6, 0), 3, color=STONE)
    m.box((9, 1.2, 5.6), (-5, 2.4, 0), MOSS, edges=False, bev=.35)
for k, (x, z, e) in enumerate(((-9.4, -1.6, 2), (-6, -2.2, -1), (-4.4, 0, 0), (-9.8, 3, 1))):
    m.chain([WOOD, BARK][k % 2], [(-6.6, 23.6, .6, 1.6), (x, 18, z, 1.4), (x + e, 9, z - .4, 1.1), (x - e, .8, z - 1.4, 0)], edges=None)
m.beam((-6.6, 22, 1), (-7.4, 29, 1.6), 2, color=BARK, edges=False)
pad(m, (-7.4, 30.5, 1.6), 6.2, 5, GREEN, LEAF, LIME, 4, 15)
vine(m, (5, 19, -2), 8, GREEN, PINK, .8, 2)
m.box((4.6, 4, 4), (9, 2.6, -6), STONE, (12, 40, 23), edges=False, bev=.5)
m.rock((6, 8, 2.8), (-9.6, 1, 5), DARK, (0, 17, 0), edges=False)

m = Model("jungle_totem", 63)                       # 26 high: toad, monkey, and a bird on top
m.box((9, 1.7, 9), (0, .8, 0), DARK, bev=.5)
m.box((7.4, .6, 7.4), (0, 1.8, 0), GOLD, edges=False, bev=.15)
m.box((6.4, 9.6, 6.2), (0, 6.7, .2), STONE, bev=.8)
with m.push((0, 6.8, -2.6)):
    mask(m, 7.4, STONE, PALE, GLOW, hat=False)
m.box((8, 1.3, 7.6), (0, 11.9, 0), PALE, edges=False, bev=.35)
m.box((5.8, 8.6, 5.6), (0, 16.6, .2), CLAY, bev=.8)
with m.push((0, 17, -2.4)):
    b = lambda size, at, color, rot=(0, 0, 0): m.box(size, at, color, rot, edges=False)
    for s in (-1, 1):
        m.drum(1.35, .9, (s * 1.45, 1.4, -.5), CREAM, (90, 0, 0), sides=7, bev=0)
        b((1, 1, .7), (s * 1.3, 1.4, -1.1), HOLE)
        b((2, 3.4, 1.2), (s * 3.5, .8, 2.4), GOLD)
    b((4.4, 2.6, 1.6), (0, -1.9, -.7), "d9946a")
    b((3.2, .7, .5), (0, -2.2, -1.5), HOLE)
m.box((7.4, 1.2, 7), (0, 21.3, 0), JADE, edges=False, bev=.3)
m.box((4, 4.4, 4.6), (0, 24, 0), TEAL, bev=.7)
m.spike((0, 24.4, -2), (0, 22.8, -6), 2.4, color=GOLD, belly=.1)
for s in (-1, 1):
    m.box((.6, 1.1, 1.1), (s * 2, 24.9, -1.2), CREAM, edges=False)
    for k in range(3):
        m.spike((s * 1.6, 23.6 - k * .8, .8), (s * (10 - k * 1.8), 28 - k * 3, 1.6 + k * .4), 2.6, .9, [TEAL, LIME, ORANGE][k], belly=.6)
for k in (-1, 0, 1):
    m.spike((k, 25.8, .4), (k * 2.4, 30 - abs(k), 1.4), 1.3, color=[ORANGE, LIME, ORANGE][k + 1])
vine(m, (3.3, 11.6, -3.6), 7, MOSS, None, .6, 2)

# ---- the temple. Front of the lowest step at z = 0; every one lies 20 higher and 13 further back
m = Model("jungle_temple", 71, reach=18)
STEPS = 6
for i in range(STEPS):
    wide, deep, y, z = 236 - i * 28, 200 - i * 24, i * 20, i * 13
    body = [DARK, "7d8a78", "a06a4c"][i % 3]
    m.box((wide - 4, 21, deep - 4), (0, y + 9.4, z + deep / 2), body, edges=False, bev=.5)
    m.box((wide + 2, 3.4, deep + 2), (0, y + 15.9, z + deep / 2), CLAY, edges=False, bev=.5)
    m.box((wide + 5, 2.8, deep + 5), (0, y + 18.7, z + deep / 2), PALE, edges=False, bev=.7)
    length = wide / 2 - 41
    n = max(1, round(length / 20))
    for s in (-1, 1):
        faced = i in (0, 2) and n > 2
        for k in range(n):
            w = length / n
            x = s * (41 + w * (k + .5))
            if faced and k == n // 2:
                with m.push((x, y + 7.6, z - .6)):
                    mask(m, 15, JADE, PALE, GLOW, hat=False)
                continue
            m.box((w * .9, 12.6, 4), (x, y + 7.8, z + 1.6), [STONE, PALE, MOSS, "c08a5c"][(k * 2 + i) % 4], edges=False, bev=.8, wild=.01)
            if (k + i) % 2 == 0:
                m.box((5, 5, 1), (x, y + 8, z - .5), CLAY, (0, 0, 45), edges=False, bev=.3)
                m.box((2.4, 2.4, 1), (x, y + 8, z - 1), JADE, (0, 0, 45), edges=None)
        for k in range(2 if i < 4 else 1):
            x = s * (wide / 2 - 8 - k * length * .55)
            long = 9 + (k * 5 + i * 3) % 8
            m.spike((x, y + 20, z - 3), (x + s, y + 18 - long, z - 3.4), 9, 1.4, [LEAF, MOSS, GREEN][(k + i) % 3], belly=.2, foot=.9)
        if i % 2 == 0:                              # towers on the corners
            x = s * (wide / 2 - 5)
            m.box((12, 15, 12), (x, y + 27, z + 5), STONE, edges=False, bev=.8)
            m.box((5, 8, 1), (x, y + 26, z - 1.2), HOLE, edges=None)
            m.box((16, 3, 16), (x, y + 34.5, z + 5), PALE, edges=False, bev=.7)
            m.box((11, 4, 11), (x, y + 37.5, z + 5), CLAY, edges=False, bev=.7)
            m.spike((x, y + 39, z + 5), (x, y + 49, z + 5), 9, color=GOLD, belly=.05, foot=1, roll=45)
        else:
            m.rock((14, 7, 10), (s * (wide / 2 - 10), y + 19.5, z + 6), LEAF, (0, 12 * s, 0), edges=False, bev=1.6)
for i in range(15):                                 # stairs; water runs down in their middle
    m.box((66, 9.4, 9), (0, i * 8 + 3.3, -4.5 + i * 72 / 14), PALE if i % 2 else STONE, edges=None)
for s in (-1, 1):                                   # two feathered snakes are the railing
    m.beam((s * 36, 1, -9), (s * 36, 121, 63), 7, 8, DARK, edges=False, bev=.9)
    for k in range(5):
        m.box((7.8, 5, 9), (s * 36, 15 + k * 23, -1 + k * 13.8), JADE if k % 2 else STONE, (-59, 0, 0), edges=None)
    m.box((12, 9, 16), (s * 36, 9.5, -18), STONE, bev=1.8, top=.8)
    m.box((11, 3, 14), (s * 36, 2.2, -18), DARK, edges=False, bev=.8)
    m.box((9, 2, 11), (s * 36, 4.2, -18), RED, edges=False, bev=.4)
    for e in (-1, 1):
        m.box((3, 3.4, 3.4), (s * 36 + e * 5.1, 11, -19), GLOW, edges=None)
        m.spike((s * 36 + e * 4, 6, -24.6), (s * 36 + e * 4, 1.4, -25.4), 2, color=CREAM, belly=.1)
        m.spike((s * 36 + e * 3, 13, -12), (s * 36 + e * 9, 23, -7), 5, 1.6, [JADE, ORANGE][e > 0], belly=.5)
    m.spike((s * 36, 13, -11), (s * 36, 27, -6), 5, 1.8, LIME, belly=.5)

m = Model("jungle_idol", 73, ground=False, reach=16)  # king of the monkeys; water runs out of his mouth
FACE = -26
m.box((84, 76, 52), (0, 40, 0), STONE, bev=9)
m.box((92, 20, 40), (0, 6, 4), DARK, bev=4)
for s in (-1, 1):
    m.box((33, 36, 7), (s * 17, 47, FACE - 1), PALE, (0, 0, s * 5), bev=3)
    m.drum(11.4, 3, (s * 17, 48, FACE - 4.4), HOLE, (90, 0, 0), sides=8, bev=0)
    m.drum(7.4, 3, (s * 16, 47.4, FACE - 6), GLOW, (90, 0, 0), sides=8, bev=0)
    m.box((4.6, 8.6, 2), (s * 15, 47.4, FACE - 8), HOLE, edges=False, bev=.6)
    m.box((38, 9, 13), (s * 18, 62, FACE - 5), DARK, (0, 0, -s * 11), bev=2.4)
    m.drum(19, 12, (s * 50, 43, 2), STONE, (0, 0, 90), sides=8, bev=0)
    m.drum(12.6, 14, (s * 50.4, 43, 2), CLAY, (0, 0, 90), sides=8, bev=0)
    m.box((14, 30, 14), (s * 55, 42, -12), DARK, bev=2.4, top=.8)   # ear from the front
    m.box((8, 18, 3), (s * 55, 43, -19.4), CLAY, edges=False, bev=.8)
    m.drum(6, 5, (s * 53, 22, -17), JADE, (90, 0, 0), sides=7, bev=0)      # earring
    m.box((4, 4, 4), (s * 53, 22, -19), GOLD, (0, 0, 45), edges=None)
    m.spike((s * 53, 17, -17), (s * 54, 3, -17), 6, 3, GOLD, belly=.4)
    m.box((10, 26, 22), (s * 29, 17, FACE - 8), STONE, bev=2.6)
    m.spike((s * 18, 23, FACE - 21), (s * 18.6, 8.6, FACE - 22), 8, 6.4, CREAM, belly=.1)
    m.spike((s * 9.6, 22, FACE - 22.6), (s * 9.6, 16, FACE - 23), 5, 4, CREAM, belly=.1)
    m.box((6, 4, 2), (s * 7, 33, FACE - 24.6), HOLE, edges=False, bev=.6)
    # He holds on to the edge of his temple.
    m.box((26, 34, 30), (s * 62, 2, -2), DARK, (0, 0, -s * 8), bev=4)
    m.beam((s * 64, 8, -8), (s * 56, 6, -38), 17, color=STONE, bev=3)
    m.box((20, 20, 6), (s * 58.6, 6.6, -28), GOLD, (0, s * 15, 0), edges=False, bev=2)
    for k in range(4):
        m.beam((s * (46 + k * 6), 5, -44), (s * (45 + k * 6.4), -9 - k % 2 * 2, -50), 5.4, color=[PALE, STONE][k % 2], edges=False, end=.8, bev=1)
m.box((60, 17, 26), (0, 30, FACE - 12), PALE, bev=4)
m.box((16, 9, 7), (0, 41, FACE - 12), DARK, bev=1.6)
m.box((48, 15, 4), (0, 15, FACE - 2), HOLE, edges=False)
m.box((60, 8, 25), (0, 3.6, FACE - 12), PALE, bev=2)
# Crown: jade on gold, behind it three rows of feathers.
m.box((90, 11, 58), (0, 75, 0), GOLD, bev=2.4)
for k in range(-3, 4):
    m.box((8, 8, 4), (k * 12.4, 75, FACE - 4), JADE if k % 2 else CLAY, (0, 0, 45), edges=False, bev=1)
m.box((27, 21, 8), (0, 83, FACE - 3), PALE, bev=2)
m.box((14, 14, 5), (0, 83, FACE - 6.6), GOLD, (0, 0, 45), bev=1.2)
m.gem((11, 11, 7), (0, 83, FACE - 9), CYAN, sides=6)
for row, (count, long, wide, z, c) in enumerate(((11, 66, 13, 6, [TEAL, GREEN]), (8, 48, 11, -4, [ORANGE, RED]), (6, 32, 9, -13, [LIME, JADE]))):
    for k in range(count):
        a = (k - (count - 1) / 2) * 124 / count
        x, _, y = polar(a, 1)
        m.spike((x * 30, 72 + -y * 6, z), (x * (34 + long), 76 + -y * (6 + long) , z + 7), wide, 2.6, c[k % 2], belly=.66, tip=GOLD if row == 0 and k % 2 else None, sides=3 if row else 4)
m.box((34, 5, 34), (-24, 82, 8), LEAF, (0, 10, 0), edges=False, bev=1.6)
for x, long, c in ((-40, 34, PINK), (39, 44, PINK)):
    vine(m, (x, 70, FACE - 4), long, MOSS, c, 3.4, 2)

m = Model("jungle_flank", 75, reach=14)             # small temple, 62 wide and 68 high
for i in range(4):
    w, y = 62 - i * 14, i * 17
    m.box((w, 15.4, w), (0, y + 7.6, 0), [STONE, "8d7862"][i % 2], edges=False, bev=.8)
    m.box((w + 4, 2.8, w + 4), (0, y + 15.8, 0), PALE, edges=False, bev=.6)
    for s in (-1, 1):
        m.box((w * .24, 10, 2), (s * w * .34, y + 7.4, -w / 2), [DARK, CLAY][i % 2], edges=None)
        m.spike((s * w * .3, y + 17, -w / 2 - 2.4), (s * w * .3 + 2, y + 5, -w / 2 - 2.6), 8, 1.4, [LEAF, MOSS][i % 2], belly=.2, foot=.9)
for i in range(8):
    m.box((14, 8.6, 6), (0, i * 7.9 + 2, -34.6 + i * 3.3), PALE if i % 2 else STONE, edges=False, bev=.5)
with m.push((0, 59, -11)):
    mask(m, 13, STONE, PALE, CYAN)

m = Model("jungle_torch", 77)                       # 15 high: a claw of stone holds the bowl
m.box((5.4, 1.6, 5.4), (0, .7, 0), DARK, edges=False, bev=.4)
m.box((3, 12, 3), (0, 7, 0), STONE, edges=False, bev=.4, top=.8)
m.box((3.6, 1, 3.6), (0, 5, 0), GOLD, edges=None)
m.box((3.4, 1, 3.4), (0, 10.6, 0), JADE, edges=None)
m.drum(2.3, 2, (0, 14.2, 0), DARK, sides=6, top=1.45)
for k in range(4):
    a = k * 90
    m.spike(polar(a, 2.6, 13.4), polar(a, 4.2, 17.4), 1.3, color=GOLD, sides=3)
m.drum(2.5, .5, (0, 15.2, 0), "ffb060*", sides=6)

# ---- three places to run to
m = Model("jungle_facegate", 81)                    # the god swallows the way: mouth 13 wide, 15 high
m.box((14, .5, 30), (0, .05, -1), PALE, edges=False, bev=.15)      # tongue
m.box((9.6, .5, 27), (0, .3, -2), CLAY, edges=False, bev=.15)
for k in range(4):
    m.box((3, .3, 3), (0, .6, -11.6 + k * 7), JADE, (0, 45, 0), edges=None)
for s in (-1, 1):
    m.box((10, 16, 15), (s * 11.5, 7.8, 0), STONE, bev=1.4)
    m.box((8.6, 9, 4), (s * 12, 9, -8), PALE, (0, 0, s * 4), bev=1.4)   # cheek
    m.box((3.2, 15, 11), (s * 6.9, 7.4, -1), DARK, edges=False, bev=.5)
    m.spike((s * 5, 15.6, -7.6), (s * 5, 8.4, -8), 3.4, 2.6, CREAM, belly=.1)
    m.spike((s * 1.7, 15.6, -8), (s * 1.7, 11.6, -8.2), 2.8, 2.2, CREAM, belly=.1)
    m.spike((s * 5.4, -.2, -8.6), (s * 5.2, 5, -8.8), 2.6, 2.2, CREAM, belly=.1)
    m.box((10, 7.6, 2), (s * 8, 23.4, -7.6), HOLE, edges=None)
    m.drum(2.9, 1.6, (s * 7.4, 23.2, -8.4), GLOW, (90, 0, 0), sides=8, bev=0)
    m.box((1.6, 3.6, .8), (s * 7, 23.2, -9.3), HOLE, edges=None)
    m.box((13.6, 4, 6), (s * 8, 28.8, -8), DARK, (0, 0, -s * 13), bev=1.2)
    m.box((6, 15, 9), (s * 18.6, 20, 0), STONE, bev=1.2)                # ear and its plug
    m.drum(3.6, 2.6, (s * 18.6, 16, -5), JADE, (90, 0, 0), sides=7, bev=0)
    m.box((2.6, 2.6, 2), (s * 18.6, 16, -6), GOLD, (0, 0, 45), edges=None)
    for k in range(3):                                                  # feathers
        m.spike((s * (8 + k * 4), 33, 2), (s * (15 + k * 8), 50 - k * 7, 5), 6, 1.6, [TEAL, ORANGE, LIME][k], belly=.6, sides=4)
m.box((33, 17, 15), (0, 24, 0), STONE, bev=1.8)
m.box((16, 3, 4), (0, 16.6, -7.6), PALE, bev=.8)                        # lip
m.box((6.4, 9, 6), (0, 21, -8.6), PALE, top=(.6, .7), bev=1)
m.box((35, 4.4, 17), (0, 33.6, 0), GOLD, bev=1)
for k in (-2, -1, 1, 2):
    m.box((3.4, 3.4, 1.4), (k * 6, 33.6, -8.8), JADE if k % 2 else CLAY, (0, 0, 45), edges=None)
m.box((11, 11, 5), (0, 37, -6.4), PALE, bev=1.2)
m.gem((5.6, 5.6, 4), (0, 37.4, -9), CYAN, sides=6)
m.spike((0, 40, 1), (0, 56, 5), 8, 2, RED, belly=.6)
for k, pts in enumerate(([(13, 35, -5, 2.6), (15.6, 27, -9, 2.4), (13, 14, -10.4, 2), (17, 0, -12, 0)],       # roots over one side of the face
                         [(15, 35, 0, 2.4), (20, 24, -5.6, 2), (18, 10, -8, 1.8), (21, 0, -8, 0)],
                         [(11, 35, 4, 2.2), (17.4, 20, 8.6, 2), (16, 8, 9, 1.8), (20, 0, 11, 0)])):
    m.chain([BARK, WOOD, BARK2][k], pts, edges=None)
m.beam((13, 34, 1), (15, 44, 3), 3, color=BARK, edges=False)
pad(m, (15, 46, 3), 9, 6, GREEN, LEAF, LIME, 5, 10)
m.box((15, 2, 13), (-9, 36.4, 2), MOSS, (0, 6, 0), edges=False, bev=.6)
for x, long in ((-16, 13), (-3.6, 8)):
    vine(m, (x, 32, -9.4), long, MOSS, PINK, .9, 2)

m = Model("jungle_serpent", 83)                     # feathered snake of stone that dives through the ground
def body(pts, thick, edges=True):
    """Scales in two colours, a pale belly stripe and feathers along the back."""
    for i in range(len(pts) - 1):
        a, b = V(pts[i]), V(pts[i + 1])
        m.beam(a - (b - a) * .1, b + (b - a) * .1, thick * (1.06 if i % 2 else .94), color=[JADE, STONE][i % 2], bev=thick * .2, edges=edges)
def curve(a, b, high, n):
    a, b = V(a), V(b)
    return [a.lerp(b, k / n) + V((0, high * math.sin(k / n * math.pi), 0)) for k in range(n + 1)]
neck = [V(p) for p in ((0, -1, 7), (-.8, 7, 9), (-.4, 14, 7.4), (0, 20, 2.4), (0, 22.6, -3))]
body(neck, 6.4)
left, right = curve((-4, -1.4, 8), (-17, -1.4, 3), 13, 5), curve((6, -1.4, 10), (17.4, -1.4, 4), 9, 4)
body(left, 5.4)
body(right, 4.4, False)
for pts, size in ((left, 1), (right, .8)):
    for i in range(1, len(pts) - 1):
        m.spike(pts[i] + V((0, 1.6, 0)), pts[i] + V((0, 6.6 * size + 1, 1.5)), 3 * size, 1, [ORANGE, TEAL, LIME][i % 3], belly=.5)
tail = [(13, -1, -7), (15, 5, -9), (14.6, 9.4, -11)]
body([V(p) for p in tail], 3, False)
for k in range(3):
    m.gem((3.4 - k * .6, 2, 3.4 - k * .6), (14.4 - k * .3, 11 + k * 1.8, -11.6 - k * .3), GOLD, (15, 0, 8), sides=5)
with m.push((0, 23.4, -6.6), (-10, 0, 0)):
    m.box((9.6, 5.4, 11), (0, 2, -1), JADE, bev=1.4, top=.84)
    m.box((7.4, 3.8, 6), (0, 1.5, -8), STONE, bev=1, top=.84)
    m.box((8, 2, 12), (0, -4.2, -4), STONE, (-16, 0, 0), bev=.6)
    m.box((6, .9, 10), (0, -2.9, -3.6), RED, (-16, 0, 0), edges=False, bev=.25)
    m.box((8, 3.4, 4), (0, -1.6, 3), DARK, edges=False, bev=.6)
    m.chain(PINK, [(0, -2.6, -6, 1.2), (0, -3.6, -12, 1), (0, -2.6, -15, .9)], edges=False)
    for s in (-1, 1):
        m.spike((0, -2.6, -14.8), (s * 2.4, -4, -18.4), 1, color=PINK)
        m.box((1.4, 2.6, 3), (s * 4.5, 2.6, -2.6), HOLE, edges=None)
        m.box((1.6, 1.8, 1.8), (s * 4.7, 2.6, -2.9), GLOW, edges=None)
        m.box((3, 1.3, 6), (s * 4, 4.9, -3), GOLD, (10, 0, -s * 14), edges=False, bev=.35)
        m.spike((s * 2.8, 0, -10), (s * 2.9, -4.6, -10.6), 1.6, color=CREAM, belly=.1)
        m.spike((s * 3.3, 0, -6.4), (s * 3.4, -2.6, -6.6), 1.2, color=CREAM, belly=.1)
        m.box((.9, .9, .6), (s * 1.8, 3.2, -11), HOLE, edges=None)
        for k in range(4):                          # collar of feathers
            a = 18 + k * 34
            x, _, y = polar(a * s, 1)
            m.spike((x * 3, 1 - y * 2, 3.4), (x * 13, 2 - y * 13, 7.6), 4, 1.1, [LIME, ORANGE, TEAL, RED][k], belly=.62)
    m.spike((0, 4, 3), (0, 15, 7), 4.4, 1.2, GOLD, belly=.6)
for x, z in ((0, 7), (-4, 8), (-17, 3), (6, 10), (17.4, 4), (13, -7)):
    for k in range(1 + (x < 1)):
        m.rock((4, 2.2, 3), (x + (k * 2 - 1) * 2.6, -.4, z - 2.4 + k * 3), [PALE, DARK, MOSS][int(x + k) % 3], (0, x * 20 + k * 60, 0), edges=False)

m = Model("jungle_plane", 85)                       # of a lost explorer; the jungle has grown into it
SKIN, TRIM = "e0523c", "f0e2c0"
with m.push((0, 5.6, 0), (-14, 0, 9)):
    m.box((6.4, 6.4, 15), (0, 0, -2), SKIN, bev=1.3)
    m.box((6.9, 1.5, 15.4), (0, -.3, -2), TRIM, edges=False, bev=.4)
    with m.push((0, .3, 5), (90, 0, 0)):
        m.box((5.8, 15, 5.8), (0, 7, 0), SKIN, top=(.42, .5), bev=1)
    m.box((5, 3.4, 5.4), (0, 4, -2.6), TRIM, top=.8, edges=False, bev=.5)
    m.box((4.2, 2, 1), (0, 4.2, -5.2), CYAN, (-14, 0, 0), edges=False, bev=.2)
    for s in (-1, 1):
        m.box((.8, 2, 3.6), (s * 2.3, 4.1, -2.6), CYAN, edges=False, bev=.2)
        m.box((7.6, .7, 3.8), (s * 4.4, 1.4, 18), TRIM, edges=False, bev=.2, top=.94)
    m.plate([(0, 0), (4.6, 0), (4.4, 6.6), (2.2, 7)], .8, (0, .8, 16), SKIN, (0, -90, 0), bev=.2)
    m.drum(3, 3, (0, 0, -10.6), STEEL, (90, 0, 0), sides=8, bev=.5)
    for k in range(4):
        m.box((1.3, 1.3, 2), (math.sin(k * 1.571 + .8) * 2.8, math.cos(k * 1.571 + .8) * 2.8, -10.7), HOLE, (0, 0, -k * 90 - 45), edges=None)
    m.spike((0, 0, -12), (0, 0, -15.4), 2, color=GOLD, belly=.1)
    for a, bend in ((70, 2), (190, -1), (310, 3.4)):
        x, _, y = polar(a, 1)
        m.chain(BARK2, [(0, 0, -13, 1), (x * 3.4, -y * 3.4, -13, 1.3), (x * 6.4, -y * 6.4, -13 + bend, 0)], edges=False)
    # The right wing still hangs on, the left one is a stump.
    m.box((17, 1.1, 6.6), (11, 2, -3), SKIN, (0, 4, 3), bev=.35, top=.96)
    m.box((3, 1.3, 7), (15, 2.2, -2.7), TRIM, (0, 4, 3), edges=False, bev=.3)
    m.box((4.4, 1.1, 6.4), (-5, 2, -3), SKIN, edges=False, bev=.3)
    for k in range(3):
        m.spike((-7, 2, -5.4 + k * 2.3), (-10 - k % 2, 2.4, -5.4 + k * 2), 1.2, .8, STEEL, belly=.1)
    m.beam((4, -2, -3), (10, 1.6, -3), .6, color=STEEL, edges=False)
with m.push((-13, 2.4, 6), (8, 35, 24)):            # the other wing
    m.box((14, 1.1, 6.6), (0, 0, 0), SKIN, bev=.35)
    m.box((3, 1.3, 7), (-3.6, 0, 0), TRIM, edges=False, bev=.3)
m.rock((9, 2.4, 6), (0, -.6, -12), BARK2, edges=False)                    # earth it has pushed up
m.rock((5, 3, 4), (4.6, -.5, -12), DARK, (0, 30, 0), edges=False)
m.rock((5, 2.2, 4), (-5, -.4, -11), MOSS, (0, -20, 0), edges=False)
for k, pts in enumerate(([(5, -.3, 3, 1.6), (4, 6, 2.6, 1.4), (0, 10.4, 3, 1.2), (-4.6, 6, 4.4, 1), (-6, 0, 5, 0)],
                         [(4.4, -.3, 11, 1.4), (3, 9, 10.4, 1.2), (-.6, 11.6, 10, 1.1), (-4, 6, 11, .9), (-5, 0, 12, 0)])):
    m.chain([GREEN, MOSS][k], pts, LEAF, edges=None)
for x, y, z in ((1, 10.6, 3), (-3.6, 8, 4), (2.4, 10.4, 10.4)):
    for a in (40, 160, 280):
        q = polar(a, 1)
        frond(m, [(x, y, z), (x + q[0] * 2, y + 1.6, z + q[2] * 2), (x + q[0] * 4, y, z + q[2] * 4)], 1.8, LIME if a == 40 else LEAF, .3)
for x, z, s, a in ((9, -11, 3.6, 20), (12.6, -9, 2.8, 50), (10.4, -14.4, 2.4, 70)):   # his boxes
    with m.push((x, s / 2 - .1, z), (0, a, 0)):
        m.box((s, s, s), (0, 0, 0), WOOD, edges=False, bev=.15)
        m.box((s + .3, .6, s + .3), (0, s * .3, 0), BARK2, edges=False, bev=.1)
m.gem((2, 2, 2), (9, 4.2, -11), GOLD, sides=5)

# ---- small things
m = Model("jungle_bloom", 91)                       # rafflesia, 4 wide
for k in range(5):
    a = k * 72
    frond(m, [polar(a, .5, .5), polar(a, 1.5, 1), polar(a, 2.5, .3)], 1.9, [RED, "b82a48"][k % 2], .4, .6)
    m.box((.4, .2, .4), polar(a, 1.5, 1.25), CREAM, (0, -a, 0), edges=None)
m.drum(.8, .9, (0, .7, 0), ORANGE, sides=6, top=1.15, bev=0)
m.box((.8, .2, .8), (0, 1.15, 0), HOLE, edges=None)
m = Model("jungle_shroom", 93)                      # glowing ones, 3 high
for x, z, h, w, c in ((0, 0, 2.6, 2.2, "4a9ca8"), (1.3, .6, 1.6, 1.5, VIOLET), (-1, .8, 1.1, 1.2, "4a9ca8")):
    m.box((w * .24, h, w * .24), (x, h / 2, z), CREAM, top=.8, edges=False)
    m.box((w * .8, .16, w * .8), (x, h - w * .2, z), CYAN, edges=None)
    m.box((w, w * .4, w), (x, h + w * .08, z), c, top=.45, edges=False, bev=.14)
m = Model("jungle_pebbles", 95)
for i in range(3):
    m.rock((1.7 - i * .3, .9, 1.4 - i * .2), polar(i * 120, .9, -.12), [STONE, DARK, PALE][i], (0, i * 33, 0), edges=False)
m.box((1, .3, .9), (0, .82, -.85), MOSS, edges=False, bev=.1)
m = Model("jungle_idolhead", 97)                    # little stone heads, sunk into the ground
with m.push((0, .9, 0), (-8, 0, 9)):
    m.box((2, 2.6, 1.8), (0, 0, 0), STONE, edges=False, bev=.3)
    m.box((2.3, .6, 2), (0, 1.3, 0), MOSS, edges=False, bev=.15)
    for s in (-1, 1):
        m.box((.5, .45, .2), (s * .48, .4, -.9), HOLE, edges=None)
    m.box((.45, .9, .5), (0, .2, -.95), PALE, edges=False, bev=.1, top=.7)
    m.box((1.1, .3, .2), (0, -.55, -.9), HOLE, edges=None)

# ---- on the walls and along the ways
m = Model("jungle_ledge", 101, ground=False, open_back=True)
for i in range(-2, 3):
    deep = 7.5 - abs(i) * 1.5
    m.box((3.3, 1.4, deep), (i * 3, -.7, -deep / 2), [STONE, PALE][i % 2], edges=False, bev=.25)
    m.box((3.2, .5, 1), (i * 3, .05, -deep + .2), [MOSS, LEAF][i % 2], edges=False, bev=.15)
    m.spike((i * 3, -.4, -deep), (i * 3 + .5, -3.4 - i % 2 * 1.6, -deep - .1), 1.7, .5, [LEAF, LIME, GREEN][i % 3], belly=.2)
for s in (-1, 0, 1):
    m.box((1.6, 3.4, 3), (s * 4, -2.8, -1.5), DARK, (18, 0, 0), edges=None)
m = Model("jungle_basket", 103, ground=False)       # hanging pot with a flower
m.box((.25, 4.2, .25), (0, -2, 0), MOSS, edges=None)
m.drum(.8, 1.4, (0, -4.9, 0), CLAY, sides=7, top=1.5, bev=0)
m.drum(1.35, .4, (0, -4.25, 0), GOLD, sides=7, bev=0)
for k in range(5):
    frond(m, [polar(k * 72, .2, -4.2), polar(k * 72, 1.4, -3.4), polar(k * 72, 2.2, -5.4 - k % 2)], .9, [LEAF, LIME][k % 2], .2)
m.box((.9, .9, .9), (.3, -3.3, 0), PINK, (40, 0, 40), edges=None)
m.box((.8, .8, .8), (-.5, -3.6, -.3), PINK, (20, 0, 50), edges=None)
m = Model("jungle_post", 105)                       # a tiki; the lantern hangs at (0, 8.1, -2)
m.box((2.4, .9, 2.4), (0, .3, 0), DARK, edges=False, bev=.25)
m.box((1.5, 4, 1.5), (0, 2.6, 0), BARK, edges=False, bev=.25)
m.box((1.9, 2.8, 1.8), (0, 5.4, 0), CLAY, edges=False, bev=.3)
for s in (-1, 1):
    m.box((.5, .5, .2), (s * .45, 5.9, -.9), CREAM, edges=False, bev=.05)
m.box((1.2, .6, .2), (0, 4.9, -.9), HOLE, edges=False, bev=.05)
m.box((1, 2, 1), (0, 7.5, 0), BARK, edges=False, bev=.15)
m.beam((0, 8.3, .6), (0, 8.5, -2.5), .55, color=BARK2, edges=False)
for k in range(3):
    m.spike((0, 8, .2), ((k - 1) * 1.5, 10.6 - (k != 1) * .7, .6), .9, .4, [TEAL, ORANGE, TEAL][k], belly=.6)
m = Model("jungle_lantern", 107, ground=False)      # frame around a light of 1 x 1.5 x 1 at y = -1.8
m.box((.2, .6, .2), (0, -.3, 0), MOSS, edges=False)
m.box((1.9, .5, 1.9), (0, -.8, 0), LEAF, top=.5, edges=False)
m.box((1.7, .35, 1.7), (0, -2.75, 0), WOOD, edges=False)
for i in range(4):
    x, _, z = polar(i * 90 + 45, .95)
    m.box((.26, 1.7, .26), (x, -1.8, z), BARK, edges=False)
    frond(m, [polar(i * 90, .6, -.7), polar(i * 90, 1.3, -.8), polar(i * 90, 1.7, -1.7)], .9, LIME, .15)
