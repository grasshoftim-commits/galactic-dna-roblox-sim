"""The magma planet: dark basalt with glowing seams, forges of the fire giants, obsidian."""
from kit import *

BAS, DARK, DEEP, LIGHT, RUST = "684c4e", "463238", "2c2028", "8e6c68", "8a4a34"
LAVA, HOT, EMBER = "ff8a34*", "ffcc58*", "ff501e*"
IRON, STEEL, BRASS, WOOD, GLASS, ASH = "4a4e62", "787e96", "dc9a3c", "7c4a30", "261a34", "584850"
ROCKS = [BAS, DARK, LIGHT, RUST]


def seams(m, r):
    """Lava that shines out of the joints and runs down the wall."""
    for _ in range(1 if m.name != "magma_cliff2" else 0):
        x, y = r.uniform(-9, 9), r.uniform(20, 25)
        pts = [(x, y, -5.1)]
        while y > 9:
            x += r.uniform(-2.4, 2.4)
            y -= r.uniform(3, 5)
            pts.append((x, y, -5.0))
        m.crack(pts, 1.3, LAVA, (0, 0, -1), 1.6)
    for _ in range(2):
        x, y = r.uniform(-12, 12), r.uniform(3, 20)
        m.spike((x, y, -2), (x + r.uniform(-3, 3), y + r.uniform(1, 4), -r.uniform(8, 11)), 2.6, color=DEEP, tip=HOT)


for i in range(3):
    cliff("magma_cliff%d" % (i + 1), 11 + i * 7, ROCKS, DARK, [DEEP, LAVA, DARK, RUST], seams)
step("magma_step", 4, [BAS, DARK, LIGHT, BAS], BAS, LAVA)
patch("magma_patch1", 5)
patch("magma_patch2", 9)

# ---- stones
m = Model("magma_boulder", 3)                       # about 6 wide
m.rock((5.6, 4.6, 5), (0, -.4, 0), BAS, (0, 12, 0))
m.rock((3.2, 2.8, 3), (2.7, -.3, -1.6), LIGHT, (0, 40, 6))
m.rock((2.4, 1.7, 2.2), (-2.6, -.2, -1.8), DARK, (0, 20, 0))
m.crack([(-1.9, 1, -2.35), (-.8, 2.2, -2.2), (-.4, 3.4, -2.05), (.8, 4.0, -1.9)], .5, LAVA, (0, .2, -1), .25)

m = Model("magma_pillars", 8)                       # columns of basalt, radius 4, up to 8 high
for i, h in enumerate((7.8, 4.6, 6.2, 3.2, 5.4, 2.4, 3.8)):
    x, _, z = polar(i * 60, 2.5) if i else (0, 0, 0)
    m.drum(1.5, h, (x, h / 2 - .1, z), [BAS, DARK, LIGHT, ASH][i % 4], sides=6, bev=.28)
    if i % 2 == 0:
        m.drum(.85, .3, (x, h - .02, z), HOT if i else LAVA, sides=6, bev=.1)

m = Model("magma_splinter", 6)                      # landmark, 26 high
for i, (w, d, h, l) in enumerate(((0, 0, 26, 2), (70, 3.4, 14, 20), (190, 3.2, 11, 24), (300, 3.4, 8, 30))):
    x, _, z = polar(w, d)
    tx, ty, tz = polar(w, d + h * math.sin(math.radians(l)), h * math.cos(math.radians(l)))
    m.spike((x, -1, z), (tx, ty, tz), h * .25 + 1, h * .2 + 1, [BAS, DARK, LIGHT, DARK][i], belly=.22, sides=6, tip=LAVA if i < 2 else None)
for a in (0, 120, 240):
    m.crack([polar(a + 20, 3.5, 2), polar(a - 4, 3.3, 7), polar(a + 14, 2.6, 11), polar(a, 1.9, 16)], .55, LAVA, polar(a, 1), .3)
for i in range(5):
    m.rock((3.4, 2, 3), polar(i * 72 + 30, 5, -.3), ROCKS[i % 3], (0, i * 40, 0))

m = Model("magma_vent", 12)                         # small volcano, mouth at 4.6
for i in range(4):
    m.ring(3.5 - i * .68, 1.9, 1.45, (0, .55 + i * 1.12, 0), [DARK, BAS, LIGHT, DARK][i], (0, i * 20, 0), sides=7, edges=False)
m.drum(1.5, .5, (0, 4.3, 0), HOT, sides=7)
for a in (10, 130, 250):
    m.crack([polar(a, 1.6, 4.9), polar(a + 6, 2.9, 3.0), polar(a - 4, 4.1, 1.3), polar(a + 8, 5.4, .1)], .9, LAVA, (polar(a, .6, .7)), .45)
for i in range(3):
    m.spike(polar(i * 120 + 70, 3.6), polar(i * 120 + 70, 5.4, 3.2), 1.5, color=DEEP, tip=LAVA)

m = Model("magma_crystal", 5)                       # fire crystals, up to 7 high
for i, (w, h) in enumerate(((0, 7), (40, 4.4), (115, 5), (185, 3.4), (250, 5.4), (315, 3.2))):
    d = .9 if i else 0
    k = .5 if i else .05
    m.crystal(polar(w, d, -.2), polar(w, d + h * k, h * .9), .9 + h * .16, [LAVA, HOT, EMBER][i % 3], sides=5)
for i in range(5):
    m.rock((2, 1.3, 1.7), polar(i * 72 + 20, 2.1, -.2), [DARK, BAS][i % 2], (0, i * 50, 0), edges=False)

m = Model("magma_shore", 15)                        # stones along the lava, 9 long
for i, x in enumerate((-3.4, -.6, 2.6)):
    m.rock((3.1, 1.7 + i % 2 * .8, 2.4), (x, -.3, i % 2 * .5), [DARK, BAS, LIGHT][i], (0, 25 * i - 20, 0), edges=False)
m.crack([(-3, .9, -1.1), (-.6, .55, -1.2), (2.5, .9, -.8)], .35, EMBER, (0, .3, -1), .2)

# ---- bridge: 12 wide, 34 long along z, the deck rises to 4.5 in the middle
m = Model("magma_bridge", 21, ground=False)
deck = lambda z: 4.5 * (1 - (z / 17) ** 2)
for i in range(8):
    a, b = -17 + i * 4.25, -12.75 + i * 4.25
    d = math.degrees(math.atan2(deck(b) - deck(a), 4.25))
    y, z, long = (deck(a) + deck(b)) / 2, (a + b) / 2, math.hypot(4.25, deck(b) - deck(a))
    with m.push((0, y, z), (-d, 0, 0)):
        for k in range(3):
            m.box((3.5, 1.3, long - .12), (-3.4 + 3.4 * k, -.67 + (.02 if (i + k) % 2 else 0), 0), [LIGHT, BAS, ASH][(i * 2 + k) % 3], edges=False, bev=.16)
        for s in (-1, 1):
            tall = 2.3 if i % 2 == 0 else 1.5
            m.box((1.5, tall, long - .1), (s * 5.6, tall / 2 - .7, 0), DARK if i % 2 == 0 else BAS, edges=False, bev=.25)
            if i % 2 == 0:
                m.box((.5, .5, 1.5), (s * 6.25, .5, 0), LAVA, edges=False)
for z in (-5, 5):
    m.box((10, 4.6, 2.4), (0, .9, z), DARK, top=.9)
for s in (-1, 1):
    for z in (-15.6, 15.6):
        m.rock((2.5, 4.4, 2.5), (s * 6.6, -.3, z), BAS, top=.75)
        m.box((2.5, .6, 2.5), (s * 6.6, 4.1, z), IRON)
        m.gem((1.5, 2, 1.5), (s * 6.6, 5.2, z), HOT, sides=5)
        m.spike((s * 7.4, 3.6, z), (s * 8.6, 6.2, z), .8, color=DEEP)
    m.box((1.1, 2.6, 2.6), (s * 6.3, 4.9, 0), BRASS, (45, 0, 0), bev=.2)
    m.box((1.3, 1.5, 1.5), (s * 6.35, 4.9, 0), HOT, (45, 0, 0), bev=.2)

# ---- cliff behind a lava fall: 28 wide, 30 high, the lava falls at the front of z = 0
m = Model("magma_falls", 31, reach=10)
for s in (-1, 1):
    for i, (x, w, h, z) in enumerate(((7.6, 5, 30.6, 0), (11.6, 5, 24, -1), (15, 4.6, 12, -2.2), (9.4, 4, 8, -4))):
        m.rock((w, h, 7), (s * x, -.5, 1.5 + z), [BAS, DARK, LIGHT, DARK][i], (0, s * i * 7, 0), top=.86, wild=.04)
        m.spike((s * x, h - 1.5, 1 + z), (s * (x + 1), h + 5, 1 + z), 2.6, color=DEEP, tip=LAVA if i == 1 else None)
m.box((27, 4, 7), (0, 31.6, 4.2), DARK, bev=.9)
for x in (-5, 0, 5):
    m.spike((x, 32, 3), (x * 1.2, 37 - abs(x) * .3, 3), 3.4, color=BAS)
m.box((3, 2.6, 4), (-5.6, 30.6, .8), LIGHT)
m.box((3, 2.6, 4), (5.6, 30.6, .8), LIGHT)

# ---- what the fire giants have left
m = Model("magma_smelter", 41)                      # 18 wide, mouth at the front, chimney to 34
m.box((19, 1.9, 16), (0, .7, 1), ASH, bev=.5)
for i in range(4):
    y = 1.6 + i * 2.7
    for k in range(3):
        if k == 1 and i < 3:
            continue
        m.box((4.7, 2.6, 11 - i * .5), ((k - 1) * 4.5, y + 1.3, 2.5), [BAS, DARK, LIGHT][(i + k) % 3], edges=False, bev=.3)
m.box((5, 8, 8), (0, 5.4, 4), DEEP)
m.box((4.4, 5.6, .8), (0, 4.8, -.6), HOT, bev=.3)
m.box((5.2, 1, 1), (0, 2.2, -1.2), LAVA, bev=.2)
for s in (-1, 1):
    m.rock((2.6, 8.6, 3.4), (s * 3.9, 1.4, -2.8), LIGHT, top=.85)
    m.spike((s * 3.9, 9.6, -3), (s * 6.8, 13.6, -4.4), 2, color=BRASS)
    m.gem((1.5, 1.5, 1), (s * 3.9, 7.4, -4.5), HOT, sides=6)
m.box((9.6, 2.6, 3.4), (0, 9.8, -3), IRON, bev=.5)
for k in range(5):
    m.spike((-2.4 + k * 1.2, 8.7, -3.6), (-2.4 + k * 1.2, 6.9, -3.6), .95, color=STEEL)
m.box((12.6, 1.3, 11), (0, 12.8, 2.6), IRON, bev=.35)
m.rock((9.6, 6, 8.4), (0, 13.2, 2.8), DARK, top=.72, wild=.02)
m.ring(3.9, 1, .8, (0, 16.4, 2.8), LAVA, sides=8)
for i in range(4):
    m.box((5.6 - i * .3, 3.6, 5.6 - i * .3), (0, 20.8 + i * 3.5, 3), [BAS, LIGHT, DARK, BAS][i], (0, i * 9, 0), edges=False, bev=.45)
m.box((7.2, 1.7, 7.2), (0, 33, 3), IRON, bev=.4)
m.box((4.4, .8, 4.4), (0, 33.7, 3), LAVA)
m.box((3.4, 1.4, 7), (0, 1.9, -6), DEEP)
m.box((1.8, .6, 7), (0, 2.5, -6.1), LAVA, edges=False)
for i in (-1, 0, 1):
    m.box((4.2, 1.6, 2.6), (i * 4.7, .6, -9.4), IRON, bev=.25)
    m.box((3, .5, 1.5), (i * 4.7, 1.35, -9.4), HOT if i == 0 else LAVA, edges=False)
with m.push((7.4, 6.5, 2.5), (0, 0, 90)):
    m.ring(3, 1, 1, (0, 0, 0), BRASS, sides=8)
    for i in range(4):
        m.box((.6, .7, 6.4), (0, 0, 0), STEEL, (0, i * 45, 0), edges=False)
    for i in range(8):
        m.box((1, 1, 1), polar(i * 45, 3.9), BRASS, (0, -i * 45, 0), edges=False)
m.box((3.6, 3.4, 5), (-8.6, 3.2, 2), WOOD, top=(.5, .9))

m = Model("magma_anvil", 43)                        # 9 wide, 8 high
m.rock((8.4, 2.6, 6.4), (0, -.2, 0), ASH, top=.9)
m.box((6.2, 1.5, 4.6), (0, 3, 0), IRON)
m.box((3.4, 2.2, 3), (0, 4.5, 0), DEEP)
m.box((8, 2.3, 4.5), (.6, 6.5, 0), IRON, bev=.4)
m.spike((-3, 6.8, 0), (-8, 7.3, 0), 3.4, 2, STEEL, belly=.05)
m.box((8.2, .5, 4.7), (.6, 7.5, 0), BRASS, bev=.15)
with m.push((-.6, 8.1, 0), (0, 12, 0)):
    m.box((8.6, .6, 1.7), (0, 0, 0), LAVA, bev=.2)
    m.spike((-4, 0, 0), (-7, 0, 0), 1.7, .6, HOT, belly=.05, roll=90)
    m.box((.9, 1, 4), (4.6, 0, 0), BRASS)
    m.box((3, .8, .9), (6.4, 0, 0), WOOD)
    m.gem((1.2, 1.2, 1.2), (8.2, 0, 0), BRASS, sides=6)
m.drum(1.8, 3.6, (1.6, 1.8, -4.6), WOOD, sides=8)
m.ring(1.8, .3, .5, (1.6, 2.8, -4.6), IRON, sides=8)
m.ring(1.8, .3, .5, (1.6, 1, -4.6), IRON, sides=8)
m.beam((1.4, 3, -4.6), (.2, 6.6, -5.3), .4, color=STEEL)

m = Model("magma_hammer", 45)                       # the titan's hammer, stuck in the ground
with m.push((0, 5, 0), (18, 0, 24)):
    m.box((16, 11.6, 11.6), (0, 0, 0), IRON, bev=1.5)
    for s in (-1, 1):
        m.box((4.6, 14, 14), (s * 9.4, 0, 0), DARK, bev=1.4)
        m.box((1, 12.6, 12.6), (s * 6.7, 0, 0), LAVA, bev=.3)
        m.box((3, 1, 1), (s * 3.2, 1.8, -5.8), HOT, (0, 0, s * 40), bev=.2)
        m.box((3, 1, 1), (s * 3.2, -1.8, -5.8), HOT, (0, 0, s * -40), bev=.2)
    m.gem((4, 4, 2.4), (0, 0, -5.8), HOT, sides=6)
    m.box((3.8, 28, 3.8), (0, 19, 0), WOOD, bev=.7)
    for i in range(3):
        m.box((4.8, 1.7, 4.8), (0, 10 + i * 8, 0), BRASS, bev=.4)
    m.box((6.2, 4, 6.2), (0, 34.4, 0), IRON, bev=1)
    m.spike((0, 36, 0), (0, 41, 0), 4, color=LAVA)
for i in range(7):
    a = i * 51
    m.crack([polar(a, 6, 0), polar(a + 8, 10, 0), polar(a - 4, 14 + i % 3 * 2, 0)], 1.8, LAVA if i % 2 else EMBER, high=.2)
    m.rock((5, 3, 3.6), polar(a + 25, 9, -.9), [BAS, DARK, LIGHT][i % 3], (24, -a - 25, 0))

m = Model("magma_geode", 47)                        # split stone, 14 high, open to the front
with m.push((0, 5.6, 0), (0, 0, 6)):
    for i in range(10):
        a = i * 36
        x, y = math.sin(math.radians(a)) * 5.6, math.cos(math.radians(a)) * 5.6
        m.box((4.3, 3.8, 6.4), (x, y, 2), [DARK, BAS, DARK, LIGHT][i % 4], (0, 0, -a), top=1.25, bev=.6, wild=.04)
    m.drum(5.4, 2.6, (0, 0, 2.8), DEEP, (90, 0, 0), sides=10)
    for i in range(10):
        a = math.radians(i * 36 + 18)
        b = (math.sin(a), math.cos(a))
        k = 1.2 + i % 3 * .5
        m.crystal((b[0] * 4.2, b[1] * 4.2, 1.4), (b[0] * (3 - k * .5), b[1] * (3 - k * .5), -1.2 - k), 1.5, [EMBER, HOT, "ff3c8c*"][i % 3], sides=5)
    m.crystal((0, -.3, 2), (.3, .4, -4.4), 2.6, "ff3c8c*", sides=5)
m.rock((6, 3.4, 5), (5.4, -.4, -5), DARK, (0, 30, 0))
m.crystal((5.2, 2.4, -5), (5.6, 5.6, -5.6), 1.5, HOT, sides=5)

m = Model("magma_obsidian", 49)                     # blades of black glass, 25 high
m.drum(9, .8, (0, .2, 0), DARK, sides=9)
for i, (a, d, h) in enumerate(((0, 0, 25), (23, 5.2, 12), (113, 5.2, 15), (203, 5.2, 17), (293, 5.2, 19))):
    x, _, z = polar(a, d)
    m.spike((x, -1, z), polar(a, d * 1.7, h), 5.4 if i == 0 else 4.2, 2.6, GLASS, belly=.25, tip=EMBER if i % 2 else LAVA, roll=a + 20)
    m.spike((x, 0, z), polar(a + 20, d * 1.2 + 1.4, h * .5), 2.6, 1.6, "3a2850", belly=.2)
for i in range(4):
    m.crack([polar(i * 90 + 60, 1, .6), polar(i * 90 + 75, 5, .6), polar(i * 90 + 60, 8.6, .6)], .9, LAVA, high=.12)

m = Model("magma_cart", 51)                         # mine cart on rails, 15 long
for i in range(-2, 3):
    m.box((6.2, .5, 1.3), (0, .2, i * 3), WOOD, edges=False)
for s in (-1, 1):
    m.box((.6, .7, 15), (s * 2.2, .7, 0), STEEL, edges=False)
    for z in (-2, 2):
        m.drum(1.2, .8, (s * 2.3, 1.7, z), DEEP, (0, 0, 90), sides=8)
        m.drum(.45, 1.1, (s * 2.3, 1.7, z), BRASS, (0, 0, 90), sides=6)
    m.box((.8, 3.2, 7), (s * 2.3, 3.7, 0), IRON, (0, 0, -s * 8), bev=.2)
    m.box((5, 3.2, .8), (0, 3.7, s * 3.5), DARK, bev=.2)
    for z in (-2, 2):
        m.box((.6, 3.5, .8), (s * 2.75, 3.7, z), BRASS, (0, 0, -s * 8), edges=False)
m.box((4.4, 1, 6.6), (0, 2.6, 0), DEEP)
for i in range(8):
    m.gem((2, 1.9, 2), (i % 2 * 2 - 1, 5 + i % 3 * .35, i * .8 - 2.8), [DEEP, LAVA, DARK, HOT][i % 4], (i * 20, i * 30, 0), sides=6)

# ---- the titan: climbs over the rim, 140 high, carries a ball of magma
m = Model("magma_titan", 61, ground=False, reach=26)
m.rock((60, 40, 42), (0, -12, 6), DARK, top=.8, bev=5)
m.box((46, 7, 32), (0, 41, 4), LAVA, bev=2)
m.box((52, 17, 35), (0, 52, 3), BAS, (0, 3, 0), bev=4)
m.box((46, 6, 32), (0, 62, 2), EMBER, bev=2)
m.box((72, 30, 40), (0, 78, 0), BAS, (-4, 0, 0), top=1.06, bev=6)
for s in (-1, 1):
    m.box((30, 23, 11), (s * 17, 83, -20), LIGHT, (-7, s * 8, 0), bev=3.5)
    for k in range(2):
        m.box((11, 7, 8), (s * 8.6, 57 - k * 8.5, -15 + k), LIGHT if k else ASH, bev=2)
    m.box((34, 26, 36), (s * 46, 91, 0), DARK, (0, 0, -s * 9), bev=5.5)
    m.box((31, 3, 38), (s * 45, 83, 0), LAVA, (0, 0, -s * 9), bev=.8)
    for k in (-1, 0, 1):
        m.spike((s * 46 + k * 10, 100, k * 7), (s * 54 + k * 15, 125 - abs(k) * 8, k * 9), 12, color=DEEP, tip=LAVA if k == 0 else None)
    m.crack([(s * 6, 71, -24), (s * 16, 67, -22.5), (s * 30, 66, -19)], 3.4, LAVA, (0, 0, -1), 2)
m.drum(11, 6, (0, 78, -24), IRON, (90, 0, 0), sides=10)
m.drum(8, 8, (0, 78, -24.6), LAVA, (90, 0, 0), sides=10)
m.gem((9, 9, 7), (0, 78, -28), HOT, sides=6)
m.box((22, 13, 19), (0, 98, -2), DARK, bev=3)
m.box((29, 25, 26), (0, 113, -6), BAS, bev=5)
m.box((33, 7, 12), (0, 120, -16), LIGHT, (12, 0, 0), bev=2)
m.box((25, 9, 13), (0, 101.5, -16), LIGHT, bev=2.5)
m.box((17, 4, 4), (0, 107.4, -18), HOT, bev=.8)
for s in (-1, 1):
    m.box((8, 4.4, 3), (s * 7, 114.6, -18.6), HOT, (0, 0, -s * 14), bev=.8)
    for k in range(2):
        m.spike((s * (3.4 + k * 4.6), 105, -20.5), (s * (3.4 + k * 4.6), 110.6, -21), 3.2, color="e8d8b8")
    m.chain(LIGHT, [(s * 13, 121, -4, 9), (s * 24, 126, -6, 7.5), (s * 30, 137, -11, 5.5), (s * 26, 151, -16, 0)], DARK, HOT)
for k in range(5):
    m.spike((-10 + k * 5, 124, -4), (-13 + k * 6.5, 136 + (k % 2) * 5, 4), 6, color=LAVA if k % 2 else HOT)
m.beam((54, 88, -2), (74, 72, -18), 22, color=BAS, bev=4)
m.beam((74, 74, -14), (56, 70, -52), 20, color=DARK, bev=4)
m.box((23, 5, 23), (66, 72, -33), LAVA, (80, 20, 0), bev=1)
m.box((30, 14, 20), (52, 70, -58), LIGHT, (0, -23, 0), bev=3.5)
for k in range(4):
    m.box((6.6, 20, 9), (42 + k * 7.4, 62, -68 + k * 3), [BAS, DARK][k % 2], (-10, -23, 0), bev=1.8)
m.beam((-54, 88, -2), (-77, 104, -10), 22, color=BAS, bev=4)
m.beam((-75, 98, -10), (-66, 134, -16), 19, color=DARK, end=1.1, bev=4)
m.box((23, 4, 23), (-71, 117, -13), LAVA, (0, 0, -14), bev=1)
m.box((29, 9, 27), (-65, 140, -16), LIGHT, bev=3)
for k in range(4):
    a = k * 90 + 35
    x, _, z = polar(a, 15)
    m.chain(BAS, [(-65 + x, 141, -16 + z, 8), (-65 + x * 1.35, 153, -16 + z * 1.35, 7), (-65 + x * 1.05, 163, -16 + z * 1.05, 0)], DARK)
m.gem((35, 36, 35), (-65, 161, -16), LAVA, sides=10, flat=.5)
for k in range(9):
    a, e = k * 97, -50 + k * 15
    x, _, z = polar(a, 16.6 * math.cos(math.radians(e)))
    m.box((13, 10, 5), (-65 + x, 161 + 17 * math.sin(math.radians(e)), -16 + z), [DARK, DEEP, BAS][k % 3], Matrix.Rotation(math.radians(-a), 4, "Y") @ Matrix.Rotation(math.radians(e), 4, "X"), bev=1.6)

m = Model("magma_dragonskull", 63)                  # as large as a house, its jaws are open
BONE, OLD, MARROW = "ead8b4", "c8ac84", "8c6c54"
m.box((17, 10, 15), (0, 12.5, 7), BONE, (-6, 0, 0), bev=2.6, top=.86)
m.box((12, 6.6, 15), (0, 11, -6.5), BONE, (8, 0, 0), bev=1.8, top=.8)
m.box((9.4, 4.4, 5), (0, 9.4, -13.6), OLD, (10, 0, 0), bev=1.2, top=.8)
m.box((11, 2.4, 17), (0, 1.1, -5), OLD, (-7, 0, 0), bev=.8)
m.box((6, 1, 14), (0, 3.2, -4.4), LAVA, (-7, 0, 0), bev=.3)
for s in (-1, 1):
    m.box((3, 7.6, 5), (s * 7, 5, 6), OLD, (14, 0, 0), bev=.9)
    m.box((5.4, 4, 3.4), (s * 6.3, 13.6, -.9), DEEP, (0, s * -24, s * 14), bev=.6)
    m.box((3.6, 2.4, 3), (s * 6.4, 13.4, -1.5), HOT, (0, s * -24, s * 14), bev=.5)
    m.box((7.6, 2, 5), (s * 6, 16.4, -.6), BONE, (6, s * -20, -s * 16), bev=.6)
    m.box((1.5, 1.6, 1.4), (s * 2.3, 11.4, -15.4), DEEP, bev=.3)
    m.chain(MARROW, [(s * 7, 16, 9, 4.4), (s * 11, 19.6, 14, 3.8), (s * 13.6, 21, 20, 2.8), (s * 13, 26.5, 24, 0)], DARK, LAVA)
    m.spike((s * 8.2, 11, 9), (s * 13.5, 11.6, 15), 3, color=MARROW)
    for k in range(5):
        z = -14.6 + k * 3.1
        m.spike((s * (3.6 + k * .42), 8.6 - k * .15, z), (s * (3.9 + k * .42), 4.6 + k * .5, z - .6), 1.7 - k * .14, color="f8ecd0", belly=.1)
        m.spike((s * (4 + k * .25), 1.4 + k * .3, z + 1.2), (s * (4.2 + k * .25), 4.6 + k * .2, z + .9), 1.4 - k * .12, color="f8ecd0", belly=.1)
for k in range(4):
    m.spike((0, 17 - k * .5, 1 + k * 4), (0, 22 - k * .8, 5 + k * 4.6), 2, 3, MARROW, belly=.1, tip=EMBER if k % 2 == 0 else None)
for k in range(5):
    m.rock((4, 2.4, 3.4), polar(k * 72 + 40, 11, -.5), ROCKS[k % 3], (0, k * 50, 0), edges=False)

m = Model("magma_throne", 65)                       # of the king of the fire giants, 30 high
m.box((26, 2, 22), (0, .8, 0), DARK, bev=.6)
m.box((20, 2, 17), (0, 2.6, 1.4), BAS, bev=.6)
m.box((26.4, .5, .6), (0, 1.1, -11), LAVA, edges=False)
m.box((14, 6, 11), (0, 6.4, 2), LIGHT, bev=1)
m.box((11, 1.4, 9), (0, 9.8, 1.2), EMBER, bev=.4)
m.box((15, 20, 4), (0, 17, 8), BAS, bev=1.1, top=(.8, .8))
m.box((9, 13, 1.4), (0, 16.6, 5.9), DEEP, bev=.4, top=.8)
m.gem((5, 6.6, 2.6), (0, 19, 5), HOT, sides=6)
for k in (-2, -1, 0, 1, 2):
    m.spike((k * 2.9, 26, 8), (k * 4, 35 - abs(k) * 2.6, 8.6), 3.4, 2.6, DEEP, tip=LAVA if k % 2 == 0 else HOT)
for s in (-1, 1):
    m.box((3.6, 5, 11), (s * 8.4, 9.2, 1.6), DARK, bev=.8)
    m.box((4.4, 3.6, 4), (s * 8.4, 13, -3), LIGHT, bev=.8)
    m.box((2.6, .9, .5), (s * 8.4, 13.3, -5), HOT, edges=False)
    for k in (-1, 1):
        m.spike((s * 8.4 + k * 1.4, 14.4, -3), (s * 8.4 + k * 2.8, 17.6, -3.6), 1.3, color=BRASS)
    m.rock((4.4, 13, 4.4), (s * 11.6, 1.4, 8), DARK, top=.7)
    m.drum(2.4, 1.6, (s * 11.6, 14.8, 8), IRON, sides=8, top=1.3)
    for k in range(3):
        m.spike((s * 11.6 + k - 1, 15.4, 8), (s * 11.6 + (k - 1) * 1.8, 20 + k % 2 * 2, 8), 1.9, color=[LAVA, HOT, EMBER][k])
    m.chain(STEEL, [(s * 6, 7, -3.8, .9), (s * 8.5, 4.2, -7, .9), (s * 10, 2.2, -9.6, .9)])

m = Model("magma_mountain", 67, reach=40)            # smoking cone on the horizon, 300 wide and 230 high
for i in range(7):
    k = 1 - i / 7.6
    for j in range(9):
        w = j * 40 + i * 17
        m.rock((96 * k + 12, 44, 62), polar(w, 118 * k, i * 31 - 6), [DARK, BAS, DARK, ASH][(i + j) % 4], (-16, -w, m.rng.uniform(-5, 5)), top=.72, wild=.06, edges=False, bev=5)
m.drum(30, 12, (0, 216, 0), LAVA, sides=9, bev=3)
for w in (20, 150, 265):
    m.crack([polar(w, 44, 222), polar(w + 5, 80, 170), polar(w - 5, 116, 112), polar(w + 4, 148, 50)], 15, LAVA, polar(w, .8, .5), 9)

for n in (1, 2):                                    # armour of the great volcano, lies on its slope; -z is uphill
    m = Model("magma_slab%d" % n, 90 + n, ground=False, reach=8)
    r = m.rng
    for row in range(3):
        x = -17 + r.uniform(-2, 2)
        while x < 15:
            w = r.uniform(8, 13)
            m.box((w, r.uniform(7, 11), 12), (x + w / 2, 0, 11 - row * 11), r.choice([DARK, BAS, DARK, ASH, LIGHT]),
                  (r.uniform(4, 12), r.uniform(-6, 6), r.uniform(-4, 4)), wild=.05, edges=False, bev=1.3)
            x += w
    if n == 1:
        m.crack([(-3, 5.6, 14), (2, 5.8, 5), (-2, 6, -4), (3, 6, -12)], 2.2, LAVA, high=1.4)

# ---- small things
m = Model("magma_shroom", 71)
for x, z, h, w in ((0, 0, 2.6, 2.6), (1.4, .7, 1.5, 1.7), (-1.1, .9, 1.1, 1.4)):
    m.box((w * .3, h, w * .3), (x, h / 2, z), "a88478", top=.8, edges=False)
    m.box((w, w * .36, w), (x, h, z), RUST, top=.6, edges=False, bev=.16)
    m.box((w * .36, .2, w * .36), (x, h + w * .18, z), HOT, edges=False)
m = Model("magma_tuft", 73)
for i in range(7):
    a = i * 51.4
    m.spike((0, -.1, 0), polar(a, .5 + i % 3 * .35, 1.3 + i % 2 * .8), .55, .3, [LAVA, "c43c1c", HOT, "e05a24"][i % 4], roll=a)
m = Model("magma_pebbles", 75)
for i in range(4):
    m.rock((1.5 - i * .2, .9, 1.3), polar(i * 100, 1.1, -.12), ROCKS[i], (0, i * 33, 0), edges=False)
m = Model("magma_skull", 77)                        # of a horned beast
m.box((2.6, 1.9, 2.8), (0, 1.3, .6), "e4d2b0", bev=.4)
m.box((1.7, 1.2, 2), (0, .7, -1.4), "cdb894", top=.85)
for s in (-1, 1):
    m.box((.75, .7, .3), (s * .66, 1.35, -.72), LAVA, (0, 0, s * 16))
    m.chain("b89c78", [(s * 1.1, 1.8, .8, .8), (s * 2.3, 2.2, .6, .6), (s * 2.7, 3.5, 0, 0)])

# ---- on the walls and along the ways
m = Model("magma_ledge", 81, ground=False, open_back=True)
for i in range(-2, 3):
    deep = 7.5 - abs(i) * 1.5
    m.box((3.3, 1.4, deep), (i * 3, -.7, -deep / 2), DARK, edges=False, bev=.3)
    m.spike((i * 3, -1, -deep * .4), (i * 3, -4.6 + abs(i), -deep * .3), 3.2, deep * .6, BAS, belly=.05)
    m.box((1.6, .5, .4), (i * 3, -.7, -deep - .05), LAVA, edges=False)
m = Model("magma_basket", 83, ground=False)         # iron bowl of coals on a chain
for k in range(4):
    m.box((.3, .8, .3), (0, -.5 - k * 1, 0), STEEL, (0, k * 45, 0), edges=False)
m.drum(1.0, 1.1, (0, -4.7, 0), IRON, sides=7, top=1.5)
for i in range(4):
    m.gem((1, .9, 1), polar(i * 90, .55, -4), LAVA if i % 2 else DEEP, sides=5)
m.spike((0, -5.1, 0), (0, -6.4, 0), .9, color=STEEL)
m = Model("magma_post", 85)                         # the lantern hangs at (0, 8.1, -2)
m.rock((2.6, 1.3, 2.6), (0, -.1, 0), DARK)
m.box((.95, 8, .95), (0, 4.9, 0), IRON, bev=.2)
for y in (2, 6.7):
    m.box((1.4, .5, 1.4), (0, y, 0), BRASS, edges=False)
m.box((.6, .6, 3.2), (0, 8.4, -1), IRON, edges=False)
m.spike((0, 8.4, .2), (0, 10.6, .2), 1.2, color=DEEP, tip=LAVA)
m.spike((0, 8.4, -2.4), (0, 9.4, -3.6), .7, color=BRASS)
m = Model("magma_lantern", 87, ground=False)        # frame around a light of 1 x 1.5 x 1 at y = -1.8
m.box((.2, .6, .2), (0, -.3, 0), STEEL, edges=False)
m.box((1.9, .6, 1.9), (0, -.8, 0), IRON, top=.45, edges=False)
m.box((1.7, .35, 1.7), (0, -2.75, 0), IRON, edges=False)
for i in range(4):
    x, _, z = polar(i * 90 + 45, .95)
    m.box((.24, 1.7, .24), (x, -1.8, z), BRASS, edges=False)
m.spike((0, -2.8, 0), (0, -3.7, 0), .7, color=BRASS)
