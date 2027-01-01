"""The stages of the fusion shows: for every planet a round floor and the one large thing in which the DNA
melts together, in pieces that move on their own (src/client/Show/Places). y = 0 is the floor."""
from kit import *


def floor(name, seed, tops, side, trim, glow=None, detail=None, radius=50):
    """Round stage out of crooked slabs in three rings; the middle is lower where the machine stands."""
    m = Model("show_floor_" + name, seed, jitter=0.1, ao=0.5)
    r = m.rng
    m.drum(radius * 0.97, 2.4, (0, -1.7, 0), side, sides=18, top=0.97, bev=0.5)
    for inner, outer, count, lift in ((0, 15, 6, 0), (15.3, 31, 12, -0.12), (31.3, radius, 20, -0.3)):
        for i in range(count):
            a = i / count * math.tau + r.uniform(-.03, .03)
            b = (i + 1) / count * math.tau - 0.02
            grow = r.uniform(0.97, 1.02)
            y = lift + r.uniform(-.16, .1)
            pts = [(inner, a), (inner, b), (outer * grow, b), (outer * grow, (a + b) / 2), (outer * grow, a)] if inner else \
                [(0, a), (outer * grow, b), (outer * grow, (a + b) / 2), (outer * grow, a)]
            low = [(math.cos(w) * d, y - 1, math.sin(w) * d) for d, w in pts]
            cx, cz = sum(p[0] for p in low) / len(low), sum(p[2] for p in low) / len(low)
            near = lambda k, h: [(cx + (p[0] - cx) * k, h, cz + (p[2] - cz) * k) for p in low]
            m.loft([near(1, y - 1), near(1, y - .25), near(0.965, y)], r.choice(tops))
    for i in range(22):
        w = i / 22 * 360 + r.uniform(-5, 5)
        m.rock((r.uniform(4, 8), r.uniform(1.5, 4.5), r.uniform(3, 6)), polar(w, radius + r.uniform(-1, 2), -2.4), trim[i % len(trim)], (0, -w, 0), edges=False)
    if glow:
        for i in range(7):
            w = i / 7 * 360 + r.uniform(-15, 15)
            pts = [polar(w + r.uniform(-7, 7), d, 0.02) for d in (17, 23, 29, 36, 42)]
            m.crack(pts, 1.1, glow)
    if detail:
        detail(m, r)
    return m


floor("horror", 3, ["6c9440", "5b7f3a", "7a9c48", "5c5042"], "40382f", ["59675f", "84928a", "4b5a58"])
floor("magma", 5, ["5a3f4c", "4a3542", "6b4a52"], "ff8a1e*", ["3c2b38", "57404a"], "ff9a2a*")
floor("electro", 7, ["39477c", "2f3a68", "46558e"], "2af0ff*", ["56669c", "28325a"], "37f2ff*")
floor("ice", 9, ["cfeaff", "b4dcf8", "e4f5ff"], "7fbce8", ["9ed0f2", "e9f7ff"], "8ff4ff*")
floor("desert", 11, ["e8bc74", "dcab62", "f0ca86"], "b98345", ["c99352", "e3b56e"])
floor("jungle", 13, ["5da03c", "4c8a35", "70b346", "7c6242"], "5a4630", ["7a806c", "626a58"])
floor("olympus", 15, ["f4efe2", "e6dfce", "fbf7ec"], "e2b64a", ["f6f8ff", "dfe8fb"])
floor("medieval", 17, ["8d929e", "7c818e", "9ea3ae"], "5b606c", ["6c717d", "5d8a3e"])
floor("shadow", 19, ["46306e", "3a285c", "543a82"], "b04cff*", ["2c1f48", "4a3474"], "c86cff*")
floor("dino", 21, ["8a7a4c", "6f8f40", "9a8856", "7f9c48"], "5c4c34", ["7d6c52", "95826a"])


# ---------------------------------------------------------------- horror: the kettle and the pumpkin king

IRON, IRON_L, IRON_D = "4a5064", "6b748c", "343848"
m = Model("show_kettle", 31)
for i in range(9):
    w = i * 40
    m.rock((5, 3, 3.4), polar(w, 10.4), ["7c857e", "59675f", "95a096"][i % 3], (0, -w, 0))
for i in range(6):
    w = i * 60 + 20
    m.beam(polar(w, 9.6, .6), polar(w + 160, 5.4, 2.4), 1.5, color=["6a5148", "8c6e5c"][i % 2])
    m.spike(polar(w + 30, 7, 0.6), polar(w + 40, 6, 5), 2.4, color=["ff8a2a*", "ffc23c*"][i % 2])
def bowl(y, r): return [(math.cos(-i / 14 * math.tau) * r, y, math.sin(-i / 14 * math.tau) * r) for i in range(14)]
m.loft([bowl(2.4, 4), bowl(3.6, 7.6), bowl(6.6, 9.8), bowl(9.6, 9.4), bowl(11.4, 8)], IRON)
m.ring(8.6, 2, 1.6, (0, 11.8, 0), IRON_L, sides=14, edges=True)
m.loft([bowl(12.0, 7.6), bowl(12.2, 7.4)], "8cf23c*")
for i in range(7):
    a = polar(i * 51 + 9, 2 + i % 3 * 2, 12.1)
    m.gem((2.2 - i % 2 * .8,) * 3, a, "c8ff70*", sides=6)
m.ring(9.9, 0.9, 1, (0, 7.4, 0), IRON_D, sides=14)
for s in (-1, 1):
    with m.push((s * 10.6, 8.2, 0), (0, s * 90, 0)):       # skulls hold the rings
        m.box((3.4, 3.2, 2.6), (0, 0, 0), "efe4c2", top=1.12)
        m.box((2.3, 1.2, 2.2), (0, -2, -.1), "c4b48e")
        for k in (-1, 1):
            m.box((.9, 1, .5), (k * .8, .1, -1.25), "262030", bev=.1)
        m.ring(2.3, .6, .6, (0, -3.6, -.9), IRON_L, (90, 0, 0), sides=10)
with m.push((0, 7, -9.8)):                                 # face of the kettle
    for k in (-1, 1):
        m.plate([(k * 1, .6), (k * 4, 2), (k * 3.6, -.2)], 1, color="a8ff4a*")
    m.plate([(-3.6, -1.6), (-2, -1), (-1, -1.9), (0, -1), (1, -1.9), (2, -1), (3.6, -1.6), (1.6, -3.2), (-1.6, -3.2)], 1, color="a8ff4a*")

PUMP, PUMP_D, PUMP_L = "f5842c", "d4661f", "ffa648"
def segments(m, low, high, wide, hole):
    """Ribs of a pumpkin between two heights (-1..1); hole(angle) leaves some out."""
    n = 14
    for i in range(n):
        w = i / n * 360
        if hole(w):
            continue
        rings = []
        for k in range(5):
            y = low + (high - low) * k / 4
            out = math.sqrt(max(1 - abs(y) ** 2.6, 0.02))
            c = polar(w, out * wide * .8)
            with_ = []
            for j in range(6):
                a = j / 6 * math.tau
                d = out * wide * .27 * (1 if j % 3 else .92)
                with_.append((c[0] + math.cos(a) * d, y * wide * .78, c[2] - math.sin(a) * d))
            rings.append(with_)
        m.loft(rings, [PUMP, PUMP_D, PUMP_L][(i * 2) % 3 if i % 4 else 0])

KING = 22
m = Model("show_king_top", 33, ground=False)
segments(m, -0.02, 0.97, KING, lambda w: False)
m.drum(KING * .72, 2, (0, 1, 0), "6e2c14", sides=12)
m.chain("5d7c34", [(0, 16, 0, 6), (1, 20, 1, 4.6), (4, 24, 2, 3.6), (9, 25.5, 1, 2.8), (12, 23.5, 0, 2.4)], "4a652b")
for i in range(5):
    w = i * 72 + 15
    m.spike(polar(w, 2, 17.5), polar(w, 11, 15.6 - i % 2 * 2), 4.6, 1, "6f9440", belly=.4)
for s in (-1, 1):
    with m.push((s * 8.2, 8.4, -19.6), (-14, -s * 24, -s * 9)):
        m.plate([(-4.6, -3), (4.6, -3.4), (s * -3.4, 3.8)], 3.6, color="ffd54a*")
        m.plate([(-1.3, -2.8), (1.3, -2.9), (s * -.6, 1)], 4.6, color="5a1c10")
    m.box((11, 2.6, 4), (s * 8.4, 13, -18), PUMP_D, (0, -s * 20, s * 24))     # angry brows
m.plate([(-1.7, 3.4), (1.7, 3.4), (0, 6.4)], 3, (0, .2, -21.6), "ffd54a*")
for i in range(7):
    x = (i - 3) * 4.6
    z = -math.sqrt(max(KING ** 2 * .96 - x * x, 1))
    m.spike((x, 1.5, z + 1.6), (x, -4.2 - i % 2 * 1.6, z + 1), 3.6, 2.2, "fff0c0", sides=4, belly=.1)
m = Model("show_king_jaw", 34, ground=False)
segments(m, -0.97, -0.08, KING, lambda w: False)
m.drum(KING * .74, 1.4, (0, -1.6, 0), "ff9a30*", sides=12)
for i in range(6):
    x = (i - 2.5) * 5
    z = -math.sqrt(KING ** 2 * .9 - x * x)
    m.spike((x, -3, z + 1.2), (x, 2.6 + i % 2, z + 1.2), 3.4, 2.2, "ffe7ae", sides=4, belly=.1)

m = Model("show_jack", 35)
for i in range(8):
    w = i * 45 + 22
    m.gem((2.6, 4.4, 2.6), polar(w, 1.7, 2.1), [PUMP, PUMP_L][i % 2], sides=6)
m.beam((0, 3.8, 0), (.6, 5.6, .2), .9, color="5d7c34", end=.7)
for s in (-1, 1):
    m.plate([(s * .5, 2.5), (s * 1.9, 2.5), (s * 1.3, 3.7)], .8, (0, 0, -2.8), "ffc63a*")
m.plate([(-2, 1.7), (-1, 1.3), (-.5, 1.8), (.4, 1.2), (1, 1.7), (2, 1.5), (1.2, .5), (-1.2, .5)], .8, (0, 0, -2.85), "ffc63a*")

m = Model("show_ghost", 36, ground=False, ao=.5)
def sheet_ring(y, r, wave=0):
    return [(math.cos(-i / 10 * math.tau) * (r + (i % 2) * wave), y - (i % 2) * wave * 1.6, math.sin(-i / 10 * math.tau) * (r + (i % 2) * wave)) for i in range(10)]
m.loft([sheet_ring(-4, 2.6, .9), sheet_ring(-1, 2.3), sheet_ring(1.6, 2.2), sheet_ring(3.2, 1.4), [(0, 3.9, 0)]], "f0f4ff")
for s in (-1, 1):
    m.gem((1, 1.5, .8), (s * .9, 1.5, -2.0), "2a2440", sides=6)
    m.chain("f0f4ff", [(s * 2, .4, -.4, 1.5), (s * 3.4, .9, -1.4, 1.2), (s * 4.2, 2, -2, .8)])
m.gem((1.1, 1.7, .8), (0, -.6, -2.2), "2a2440", sides=6)

# ---------------------------------------------------------------- magma: the crater

ROCK, ROCK_D, ROCK_L, LAVA, SUN = "5e4250", "43303c", "7a5864", "ff7a1a*", "ffc23a*"
m = Model("show_crater", 41)
r = m.rng
for level, (radius, y, n) in enumerate(((16, 0, 12), (13, 4, 11), (10.8, 7.6, 10))):
    for i in range(n):
        w = (i + level * .5) / n * 360
        m.rock((radius * .62, 6.4, 6.5), polar(w, radius, y - .4), [ROCK, ROCK_D, ROCK_L][(i + level) % 3], (r.uniform(-4, 4) - 10, -w, 0), top=.74, wild=.05)
for i in range(9):
    w = i * 40 + 12
    m.spike(polar(w, 10.2, 11), polar(w, 11.5, 16 + i % 3 * 1.6), 3, 2.4, ROCK_D, tip="ff9a2a*")
m.drum(10, 2, (0, 11, 0), LAVA, sides=12)
for i in range(6):
    m.gem((3, 1.6, 3), polar(i * 60 + 10, 5 + i % 2 * 2, 12.1), SUN, sides=6)
for w in (-38, 24, 78, 150, -110):                         # lava runs down
    with m.push((0, 0, 0), (0, -w, 0)):
        m.beam((0, 12.2, -9), (0, 9.4, -14.6), 3, 1.2, LAVA)
        m.beam((0, 9.6, -14.2), (.6, 4.2, -17.8), 3.6, 1.2, LAVA)
        m.beam((.6, 4.6, -17.4), (0, .3, -21), 4.4, 1.2, LAVA)
        m.box((8, .6, 6), (0, .2, -22), LAVA, top=.8)

m = Model("show_bomb", 42, ground=False)
m.gem((4, 3.6, 3.8), (0, 0, 0), ROCK_D, sides=7)
for i in range(4):
    w = i * 90
    m.crack([polar(w, 1.96, .8), polar(w + 20, 2.1, 0), polar(w + 5, 1.9, -.8)], .5, SUN, up=polar(w, 1), high=.3)

# ---------------------------------------------------------------- electro: the reactor

NAVY, NAVY_D, NAVY_L, COPPER, CYAN, YELLOW = "4b5b96", "303b6c", "7486c4", "e08a44", "35f0ff*", "ffe14a*"
m = Model("show_reactor", 51)
m.drum(13, 2, (0, 1, 0), NAVY_D, sides=12)
m.drum(10, 2.2, (0, 2.8, 0), NAVY, sides=12)
m.ring(11.4, .8, .6, (0, 2.3, 0), CYAN, sides=24, gap=.3)
for i in range(6):
    w = i * 60 + 30
    with m.push((0, 0, 0), (0, -w, 0)):
        m.box((3.6, 5, 4), (0, 3, -11), NAVY_L, top=.8)
        m.beam((0, 5, -10.4), (0, 9.4, -7.6), 2, color=NAVY, end=.7)
        m.spike((0, 9, -7.8), (0, 12, -5.6), 1.5, color=COPPER, belly=.1)
        m.box((1.6, .7, 4.2), (0, 5.2, -11), YELLOW)
        m.box((2, 2, .5), (0, 2.8, -13), CYAN, bev=.2)
m.drum(5.6, 2.2, (0, 4.8, 0), COPPER, sides=10, top=.8)
m.drum(3.6, 1.2, (0, 6.2, 0), CYAN, sides=10)
for radius, name, a, b in ((11.5, "show_gyro1", NAVY_L, COPPER), (14.5, "show_gyro2", COPPER, NAVY)):
    m = Model(name, 52, ground=False)
    m.ring(radius, 1.9, 2.2, (0, 0, 0), a, sides=20, color2=b, edges=True)
    m.ring(radius + .2, .7, 2.7, (0, 0, 0), CYAN, sides=20, gap=.45)
    for i in range(4):
        m.gem((4, 4, 4), polar(i * 90, radius), b, sides=6)
        m.gem((2.4, 5, 2.4), polar(i * 90, radius), YELLOW, sides=6)
m = Model("show_tesla", 53)
m.drum(5, 2, (0, 1, 0), NAVY_D, sides=10)
m.drum(3.6, 16, (0, 10, 0), NAVY, sides=10, top=.6)
for i in range(7):
    k = 1 - i * .07
    m.ring(4.3 * k, 1.1, 1.1, (0, 3.4 + i * 2, 0), COPPER, sides=12)
m.drum(1.4, 5, (0, 19, 0), NAVY_L, sides=8)
m.ring(3.6, 2, 2, (0, 21.6, 0), NAVY_L, sides=12, edges=True)
m.gem((5.4, 5, 5.4), (0, 23, 0), CYAN, sides=8)
for i in range(3):
    m.box((1.4, 9, 1.4), polar(i * 120 + 60, 4.2, 5), NAVY_L, (0, 0, 0))

# ---------------------------------------------------------------- ice: the frozen heart

ICE, ICE_L, ICE_D, SNOW, COLD = "9ad4fa", "d4f0ff", "5ea6e0", "f4fbff", "7cf2ff*"
m = Model("show_icethrone", 61)
r = m.rng
for i in range(12):
    w = i * 30
    m.rock((7, 4 + i % 3, 6), polar(w, 10), [ICE_D, ICE, SNOW][i % 3], (0, -w, 0), top=.7)
for i in range(16):
    w = i * 22.5 + 8
    far, high = 13 + i % 3 * 2.4, 7 + i * 5 % 7
    m.crystal(polar(w, 10 + i % 2 * 2), polar(w, far, high), 2.8 + i % 3 * .8, [ICE, ICE_L, ICE_D][i % 3], shoulder=.66)
m.drum(8, 4, (0, 2.4, 0), SNOW, sides=10, top=.8)
for i in range(5):
    m.crystal(polar(i * 72, 3, 3.6), polar(i * 72, 5, 7.6), 1.6, COLD, sides=5)
for k, (wide, seed) in enumerate(((6.4, 62), (7.4, 63), (5.6, 64))):
    m = Model("show_iceblock%d" % (k + 1), seed, ground=False, ao=.6)
    m.crystal((0, -1, 0), (0, wide * .9, 0), wide, [ICE, ICE_L, ICE_D][k], sides=6, shoulder=.5, foot=.66)
    for i in range(3):
        m.spike(polar(i * 120 + k * 30, wide * .2, 0), polar(i * 120 + k * 30, wide * .52, wide * (.6 + i * .1)), wide * .32, color=[ICE_L, SNOW, ICE][i], sides=5)
m = Model("show_icespike", 65)
m.crystal((0, -2, 0), (1, 21, 0), 6, ICE, shoulder=.6)
m.crystal((3.6, -1, 1), (6.6, 12, 1), 4, ICE_L, shoulder=.6)
m.crystal((-3.4, -1, -1), (-6, 14, -1), 4, ICE_D, shoulder=.6)
m.crystal((.6, -1, -3), (1, 8, -5.4), 3, COLD, sides=5)
m.rock((12, 2, 9), (0, -.4, 0), SNOW, edges=False)

# ---------------------------------------------------------------- desert: the gate of the sun

SAND, SAND_D, SAND_L, GOLD, GOLD_L, BLUE, EMBER = "e2b46c", "bd8848", "f4d494", "e6a52a", "ffd35c", "2f74c8", "ffb82e*"
GATE = 15
m = Model("show_sungate", 71)
for i in range(3):
    m.box((40 - i * 7, 2, 15 - i * 3.4), (0, 1 + i * 2, 0), [SAND_D, SAND, SAND_L][i])
for s in (-1, 1):
    m.box((6, 15, 7), (s * 15.4, 11, 0), SAND, top=.82)
    m.box((6.6, 1.6, 7.6), (s * 15.4, 18.6, 0), GOLD)
    m.spike((s * 15.4, 19, 0), (s * 15.4, 27, 0), 4.6, color=GOLD_L, belly=.1)
    for k in range(3):
        m.box((3, 2, .6), (s * 15.4, 8 + k * 3.3, -3.4 + k * .2), [BLUE, GOLD, BLUE][k])
m.ring(GATE, 3.6, 4.4, (0, 21, 0), SAND, (90, 0, 0), sides=20, color2=SAND_L, edges=True)
m.ring(GATE + 2.1, .9, 5, (0, 21, 0), GOLD, (90, 0, 0), sides=20)
for s in (-1, 1):                                           # wings of the falcon on top
    for k in range(5):
        a = math.radians(32 + k * 15)
        b = (s * math.cos(a) * 18, 21 + math.sin(a) * 18, 0)
        m.spike(b, (s * (25 - k * 2.6), 35 + k * 2.8, 0), 4, 1.6, [GOLD, BLUE, GOLD_L][k % 3], belly=.4)
m.gem((7, 7, 3), (0, 40, 0), EMBER, sides=10)
m.ring(4.4, 1.1, 2, (0, 40, 0), GOLD_L, (90, 0, 0), sides=12)
m = Model("show_sunring", 72, ground=False)
m.ring(11.9, 2, 3.2, (0, 0, 0), GOLD, (90, 0, 0), sides=18, color2=GOLD_L, edges=True)
for i in range(18):
    w = math.radians(i * 20)
    with m.push((math.sin(w) * 11.9, math.cos(w) * 11.9, -1.8), (0, 0, -i * 20)):
        if i % 3 == 0:
            m.box((1.6, 1.2, .5), (0, 0, 0), BLUE, bev=.1)
        elif i % 3 == 1:
            m.box((.5, 1.5, .5), (0, 0, 0), SAND_D, bev=.1)
        else:
            m.gem((1.2, 1.2, .6), (0, 0, 0), BLUE, sides=6)
for i in range(3):
    w = math.radians(i * 120)
    m.spike((math.sin(w) * 11, math.cos(w) * 11, 0), (math.sin(w) * 6.6, math.cos(w) * 6.6, 0), 3.2, 1.6, GOLD_L, belly=.15)
m = Model("show_scarab", 73, ground=False)                  # a lock of the gate
m.gem((4, 5, 2.4), (0, 0, 0), BLUE, sides=8)
m.box((3, 1.6, 2.2), (0, 2.6, 0), GOLD, top=.7)
m.gem((1.8, 2.2, 3), (0, -.2, -.3), EMBER, sides=6)
for s in (-1, 1):
    for k in range(3):
        m.spike((s * 1.6, 1.4 - k * 1.4, 0), (s * 4, 2.6 - k * 2, 0), 1, .7, GOLD_L, belly=.2)

# ---------------------------------------------------------------- jungle: the flower that swallows

STEM, STEM_D, LEAF, LEAF_L, PINK, PINK_L, PINK_D, POLLEN = "5c8a34", "3f6a2b", "58a83a", "8ed450", "f0427c", "ff86ac", "b3245f", "ffe65a*"
m = Model("show_flower", 81)
for i in range(7):
    w = i * 51.4
    a, b, c, d = polar(w, 5, 2), polar(w + 6, 11, 4.6), polar(w + 12, 17, 2), polar(w + 15, 21, -.6)
    m.chain([STEM, STEM_D][i % 2], [(*a, 3.6), (*b, 3), (*c, 2.4), (*d, 1.6)])
for i in range(8):
    w = i * 45 + 20
    for s in (-1, 1):
        m.spike(polar(w, 8, 3.4), polar(w + s * 5, 19, 7 + i % 2 * 2), 5, 1, [LEAF, LEAF_L][(i + (s > 0)) % 2], belly=.45)
m.drum(8, 5, (0, 3, 0), STEM_D, sides=10, top=.86)
m.drum(7.4, 1.4, (0, 5.8, 0), PINK_D, sides=10)
for i in range(11):
    w = i * 32.7
    m.beam(polar(w, 3.4, 6), polar(w, 4.6, 9.6), .5, color=LEAF_L)
    m.gem((1.5, 1.5, 1.5), polar(w, 4.7, 10.2), POLLEN, sides=6)
def petal(name, seed, long, wide, a, b, c):
    """Lies along -z from its hinge at the origin and is hollow on its upper side."""
    m = Model(name, seed, ground=False, ao=.6)
    shape = ((0, .34, 0), (.25, .8, -.06), (.55, 1, -.02), (.8, .74, .12), (1, .12, .3))
    for (z, w, y), (z2, w2, y2) in zip(shape, shape[1:]):
        for s in (-1, 1):
            p = lambda x, y_, z_: (x * wide / 2, y_ * long, -z_ * long)
            t = .05
            up = [p(0, y, z), p(s * w, y + w * .16, z), p(s * w2, y2 + w2 * .16, z2 + .01), p(0, y2, z2 + .01)]
            low = [(q[0], q[1] - t * long, q[2]) for q in up]
            m.loft([low, up] if s > 0 else [low, up], a if s > 0 else b)
    m.chain(c, [(0, .2, 0, 1.3), (0, -.04 * long, -.3 * long, 1.4), (0, .05 * long, -.66 * long, 1.1), (0, .27 * long, -.96 * long, .5)])
    for i in range(4):                                     # teeth along the edge
        for s in (-1, 1):
            z = .3 + i * .17
            w = 1 - abs(z - .55) * .9
            m.spike((s * w * wide * .46, (w * .15 + (z - .55) * .2) * long, -z * long), (s * w * wide * .52, (w * .15 + .17) * long, -(z + .03) * long), 1.1, .8, "fff6d8", belly=.1, sides=4)
petal("show_petal1", 82, 19, 13, PINK, PINK_L, PINK_D)
petal("show_petal2", 83, 15, 9, "ff9a3c", "ffbf58", PINK_D)
m = Model("show_vine", 84)
m.chain(STEM, [(0, -3, 0, 4), (1, 5, 0, 3.6), (3.4, 12, 1, 3.1), (4, 19, 2, 2.6), (1.6, 25, 1, 2.1), (-3, 27.6, 0, 1.6), (-6, 25.4, -1, 1.1), (-5, 22.6, -1, .5)], STEM_D)
for i, (x, y) in enumerate(((1, 5), (3.4, 12), (4, 19), (1.6, 25))):
    for s in (-1, 1):
        m.spike((x, y, .5), (x + s * 6, y + 3, .5 - i % 2), 3, .9, [LEAF, LEAF_L][(i + (s > 0)) % 2], belly=.45)
m.gem((4, 5, 4), (-5, 20.6, -1), POLLEN, sides=8)

# ---------------------------------------------------------------- olympus: hands of marble

MARBLE, MARBLE_L, MARBLE_D, GILT = "efe9da", "fffaf0", "cfc6b4", "e8b43c"
def hand(name, s):
    """Open hand that holds something from below; its wrist comes out of the clouds."""
    m = Model(name, 91, ground=False, jitter=.04)
    X = lambda p: (p[0] * s, p[1], p[2])
    m.box((11, 16, 9), X((13.5, -9, 2)), MARBLE, (0, 0, s * 26), top=(.86, .8))
    m.box((12.4, 3, 10.4), X((17, -13, 2)), GILT, (0, 0, s * 26))
    m.box((13.2, 1.2, 11), X((15.4, -10, 2)), "4fc8ff*", (0, 0, s * 26))
    m.box((15, 5.4, 15), X((6.6, 0, 0)), MARBLE_L, (0, 0, s * 12), wild=.02)
    m.box((8, 3.4, 11), X((6, 2.4, 0)), MARBLE_D, (0, 0, s * 12))
    for i in range(4):                                     # fingers bend around the front
        z = -7.4 + i * 4.6
        a, b, c, d = (1.5, .6, z), (-3.4, 2.4, z * 1.1), (-5.4, 7, z * 1.1), (-4.2, 11 - abs(i - 1.5), z)
        m.beam(X(a), X(b), 4, 3.8, MARBLE)
        m.beam(X(b), X(c), 3.7, 3.5, MARBLE_L, end=.94)
        m.beam(X(c), X(d), 3.4, 3.2, MARBLE, end=.74)
        for p in (b, c):
            m.gem((4.2, 4.2, 4.2), X(p), MARBLE_D, sides=7)
    a, b, c = (10, 2.4, -6.4), (9, 7.6, -9.6), (5.4, 12, -9.4)
    m.beam(X(a), X(b), 4.6, 4.2, MARBLE_L)
    m.gem((4.6, 4.6, 4.6), X(b), MARBLE_D, sides=7)
    m.beam(X(b), X(c), 4, 3.6, MARBLE, end=.72)
hand("show_hand1", 1)
hand("show_hand2", -1)
m = Model("show_zeusbolt", 93, ground=False)
zig = [(-2, 46), (7, 46), (2.6, 30), (8, 30), (1, 13), (5, 13), (-1, -4), (-1.6, 9), (-5, 9), (-1, 26), (-6, 26)]
m.plate(zig, 3.4, color=GILT, bev=.9)
m.plate([(x * .62 + .4, y * .86 + 2.6) for x, y in zig], 4.4, color="fff0a0*")

# ---------------------------------------------------------------- medieval: the dragon

SCALE, SCALE_D, SCALE_L, BELLY, HORN, HORN_D = "b8323a", "852234", "dc5a48", "f0b25c", "f0e4c4", "c0a87c"
m = Model("show_dragonhead", 101, ground=False)
m.box((17, 11, 17), (0, 4, 8), SCALE, top=(.8, .86))
m.box((13, 7.4, 20), (0, 2.6, -9), SCALE, top=(.72, .9))
m.box((11, 6, 8), (0, 1.8, -20), SCALE_L, top=(.74, .8))
m.box((6, 2, 26), (0, 7.4, -8), SCALE_D, (-5, 0, 0))
for s in (-1, 1):
    m.gem((3.6, 3, 3.6), (s * 3, 4.9, -22), SCALE_D, sides=7)
    m.gem((1.5, 1.4, 1), (s * 3.2, 5, -23.9), "ff9a30*", sides=6)
    with m.push((s * 7.2, 6.6, -3), (0, -s * 20, s * 8)):
        m.box((3, 4.6, 7.4), (0, 0, 0), SCALE_D)
        m.gem((1.6, 3, 4.6), (s * 1.3, 0, -.6), "ffe03c*", sides=8)
        m.box((.9, 2.9, 1), (s * 2.1, 0, -.9), "2a0f14", bev=.2)
        m.box((4, 2.2, 9.4), (s * .4, 2.7, -.4), SCALE_L, (8, 0, s * 12))
    m.chain(HORN, [(s * 6, 9, 11, 5), (s * 10, 15, 18, 4), (s * 14, 19, 27, 2.8), (s * 15, 26, 35, .6)], HORN_D)
    m.chain(HORN_D, [(s * 8.4, 3, 14, 3.4), (s * 14, 3, 20, 2.4), (s * 18, 6, 26, .5)])
    for k in range(5):
        m.spike((s * 5.6, .4, -22 + k * 4.4), (s * 5.4, -4.8 + k % 2 * 1.4, -22 + k * 4.4), 2, 1.8, "fff6dc", belly=.1)
    for k in range(3):
        m.spike((s * 8, 2 - k * 2, 12), (s * 15, 1 - k * 4, 20), 5, 1.2, [SCALE_L, SCALE_D][k % 2], belly=.3)
for k in range(5):
    m.spike((0, 9 - k * .3, -2 + k * 5), (0, 15 - k * .4, 3 + k * 5.4), 3.4, 2, SCALE_L, belly=.15)
m = Model("show_dragonjaw", 102, ground=False)
m.box((12, 3.6, 30), (0, -2, -9), SCALE_D, top=(1.05, 1))
m.box((9, 1.4, 27), (0, 0, -8.6), "7c1a2c")
m.box((5, 1.6, 20), (0, 1, -9), "ff7a86", (3, 0, 0), top=.8)
m.box((9, 2.2, 24), (0, -4, -7), BELLY, top=1.1)
for s in (-1, 1):
    for k in range(5):
        m.spike((s * 5, -.6, -22 + k * 4.4), (s * 5, 4 - k % 2 * 1.3, -22 + k * 4.4), 1.9, 1.7, "fff6dc", belly=.1)
m.spike((0, -3, -21), (0, -9, -25), 3, color=HORN)
m = Model("show_dragonneck", 103)
pts = [(0, -4, 16, 20), (0, 9, 17, 18), (0, 21, 14, 16.4), (0, 31, 6, 15)]
m.chain(SCALE, pts, SCALE_D)
for i in range(6):
    t = i / 5
    m.box((11 - t * 2, 4.4, 4), (0, 1 + t * 27, 8 - t * 6 + math.sin(t * 3) * 1.4), BELLY, (-12 + t * 50, 0, 0))
    m.spike((0, 4 + t * 27, 25 - t * 10), (0, 10 + t * 27, 31 - t * 8), 4.6, 2.4, SCALE_L, belly=.15)
m = Model("show_altar", 104)
STONE, STONE_D, STONE_L = "8d929e", "686d7a", "aeb3bd"
for i in range(3):
    m.drum(13 - i * 2.8, 2, (0, 1 + i * 2, 0), [STONE_D, STONE, STONE_L][i], sides=10, bev=.4)
for i in range(8):
    w = i * 45 + 22
    m.rock((3.4, 8.6 + i % 2 * 2, 2.6), polar(w, 11.4), [STONE, STONE_L][i % 2], (-6, -w, 0), top=.7)
    with m.push(polar(w, 12.3, 5.6), (-6, -w, 0)):
        m.box((.6, 3, .5), (0, 0, -.4), "ff9a3a*", bev=.1)
        m.box((1.8, .6, .5), (0, .7, -.45), "ff9a3a*", (0, 0, 24), bev=.1)
m.drum(5.6, 1, (0, 6.2, 0), "ffae4a*", sides=10)
for i in range(4):
    w = i * 90 + 45
    with m.push(polar(w, 7, 5.6), (14, -w, 0)):            # swords in the stone
        m.box((1.1, 7, .4), (0, 3, 0), "d4dbe8", bev=.15)
        m.box((3.6, .8, .9), (0, 6.6, 0), GILT)
        m.box((.8, 2.4, .8), (0, 8, 0), "6b3b2a")
        m.gem((1.4, 1.4, 1.4), (0, 9.5, 0), GILT, sides=6)

# ---------------------------------------------------------------- shadow: the eye

SKIN, SKIN_D, SKIN_L, VOID, VIOLET, WHITE_ = "5a3c90", "3c2766", "7d58bc", "150c28", "c060ff*", "efe2ff"
EYE = 19
def lid(name, s):
    """Half a shell around the eye, its hinge runs along x through the middle."""
    m = Model(name, 111, ground=False)
    for row in range(4):
        up = row * 24 + 12
        n = 9 - row * 2
        for i in range(n):
            side = ((i + .5) / n - .5) * 172
            w, h = math.radians(side), math.radians(up)
            d = V((math.sin(w) * math.cos(h), math.sin(h) * s, -math.cos(w) * math.cos(h)))
            wide = 2 * EYE * math.cos(h) * math.radians(172 / n) * .56
            with m.push(d * (EYE + .6), along(d)):
                m.box((wide + 1.2, 3.4, EYE * .47), (0, 0, 0), [SKIN, SKIN_D, SKIN_L][(i + row) % 3], wild=.03, edges=False)
    for i in range(9):                                     # lashes like claws
        w = math.radians(((i + .5) / 9 - .5) * 150)
        a = V((math.sin(w), .05 * s, -math.cos(w))) * (EYE + 1.5)
        b = a * 1.26 + V((0, s * (5.5 + (4 - abs(i - 4)) * .7), 0))
        m.spike(a, b, 2.6, 2, WHITE_, tip="d48cff*", belly=.15)
lid("show_lid1", 1)
lid("show_lid2", -1)
m = Model("show_eyeball", 112, ground=False, ao=.4)
ball = lambda a, r_: [(math.cos(-i / 16 * math.tau) * r_ * math.cos(a), math.sin(-i / 16 * math.tau) * r_ * math.cos(a), r_ * math.sin(a)) for i in range(16)]
m.loft([ball(math.radians(a), EYE * .9) for a in (-62, -40, -15, 15, 45, 75)], "e8d8ff", 1)
with m.push((0, 0, -EYE * .79), (-90, 0, 0)):
    m.drum(8.4, 1.6, (0, .4, 0), "6a20c0", sides=14)
    m.drum(7.2, 1.2, (0, 1.1, 0), VIOLET, sides=14)
    for i in range(14):
        w = math.radians(i / 14 * 360)
        m.spike((math.sin(w) * 7, 1.8, math.cos(w) * 7), (math.sin(w) * 3.4, 1.8, math.cos(w) * 3.4), 1.3, .5, "ff9cff*", belly=.1)
for i in range(7):
    w = math.radians(i * 51 + 20)
    p = lambda k, q: V((math.cos(w + q) * k, math.sin(w + q) * k, -math.sqrt(max((EYE * .91) ** 2 - k * k, 0))))
    m.crack([p(15, 0), p(12.6, .1), p(10.4, -.03)], .7, "c43a8a", up=p(13, 0).normalized(), high=.2)
m = Model("show_tentacle", 113)
m.chain(SKIN, [(0, -4, 0, 7), (2, 6, 0, 6.2), (5, 15, 0, 5.2), (5.4, 24, 0, 4.3), (2, 31, 0, 3.5), (-4, 34, 0, 2.7), (-8.6, 31, 0, 2), (-8, 26.6, 0, .5)], SKIN_D)
for i, (x, y, z) in enumerate(((-.4, 1, -3.2), (1.2, 6.5, -3), (3.4, 11.5, -2.8), (5, 16.5, -2.5), (5.2, 21.5, -2.2), (3.8, 27, -1.9), (.4, 32, -1.6), (-4.6, 33.4, -1.3))):
    k = 1 - i * .085
    m.gem((3 * k, 3 * k, 1.5), (x, y, z), "e08cff*", sides=8)

# ---------------------------------------------------------------- dino: the giant egg

SHELL, SHELL_D, SPOT = "f2e6c4", "d9c698", "6fa84c"
def eggring(y):
    k = math.sqrt(max(1 - y * y, 0)) * (1 - .14 * y)
    return [(math.cos(-i / 14 * math.tau) * 8.6 * k, y * 11.4, math.sin(-i / 14 * math.tau) * 8.6 * k) for i in range(14)]
JAG = [1.4, -1.2, .6, -1.8, 1.8, -.8, 1, -1.6, 1.6, -.4, .9, -1.7, 1.5, -1]
mid = [(x, y + JAG[i], z) for i, (x, y, z) in enumerate(eggring(.02))]
def spots(m, list_):
    for w, y, size in list_:
        k = math.sqrt(1 - y * y) * (1 - .14 * y)
        a = V(polar(w, 8.6 * k, y * 11.4))
        n = V((a.x, a.y * .6, a.z)).normalized()
        with m.push(a, along(n)):
            m.drum(size, .8, (0, 0, 0), SPOT, sides=7, top=.8)
m = Model("show_egg1", 121, ground=False, ao=.5)
m.loft([eggring(-.97), eggring(-.75), eggring(-.4), mid], SHELL_D, 1.05)
spots(m, ((-20, -.5, 1.9), (40, -.35, 1.5), (100, -.6, 2), (170, -.4, 1.8), (-80, -.3, 1.6), (-130, -.65, 1.7)))
m = Model("show_egg2", 122, ground=False, ao=.5)
m.loft([mid, eggring(.35), eggring(.65), eggring(.88), eggring(.985)], SHELL, 1.05)
spots(m, ((10, .5, 1.8), (-45, .4, 1.4), (70, .55, 1.6), (130, .4, 1.9), (-120, .5, 1.7), (20, .86, 1.1)))
for k in range(3):                                          # glowing cracks, more and more
    m = Model("show_eggcrack%d" % (k + 1), 123 + k, ground=False)
    for i in range(4):
        w = i * 90 + k * 30 + 5
        pts = []
        for j in range(4):
            y = (.02 + j * .2) * (1 if (i + k) % 2 else -1)
            a = V(polar(w + (j % 2) * 13, 8.75 * math.sqrt(1 - y * y) * (1 - .14 * y), y * 11.4))
            pts.append(a)
        m.crack(pts, 1, "ffd24a*", up=V(polar(w, 1)), high=.25)
