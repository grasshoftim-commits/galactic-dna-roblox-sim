"""The shadow planet: obsidian that has burst and floats, violet and magenta energy in the gaps."""
from kit import *

OBS, OBS_M, OBS_L, LILAC, PALE = "3b3560", "584a86", "7a67b0", "a48fd2", "d6caf0"
INK, IRON, IRON_L = "221b3a", "666089", "9a93bb"
PLUM, WINE, TEAL_D, IVORY, GOLD = "8c44ae", "b84a88", "2f8790", "ebe2f7", "d8a84e"
SKIN, SKIN_L = "6c38a0", "9c5cc8"
VIO, MAG, TEAL, AMB = "ae86ff*", "ff82d8*", "8cf0e2*", "ffcf78*"
ROCKS = [OBS_M, OBS, OBS_L, "6a4a80"]


# ---------------------------------------------------------------- helpers

def slab(m, size, at, color, rot=(0, 0, 0), top=1.0, tone=None):
    """Plain block of 12 triangles."""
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


def shard(m, a, b, wide, color, sides=5, roll=0, cut=.3, foot=.7, deep=None):
    """Splinter of obsidian: widest in the middle, its end is cut off on a slant."""
    a, b = V(a), V(b)
    d = b - a
    long, deep = d.length, deep or wide * .75

    def ring(y, k, slant=0):
        out = []
        for i in range(sides):
            w = -i / sides * math.tau
            x, z = math.cos(w) * wide / 2 * k, math.sin(w) * deep / 2 * k
            out.append((x, y + slant * x / wide * long, z))
        return out

    with m.push(a, along(d, roll)):
        m.loft([ring(0, foot), ring(long * .35, 1), ring(long * (1 - cut * .5), .62, cut * 1.5), [(wide * .3, long, 0)]], color)


def sign(m, at, s, kind, glow, rot=(0, 0, 0), deep=.3):
    """Rune, about s wide and s high."""
    with m.push(at, rot):
        if kind % 3 == 0:
            slab(m, (s * .17, s, deep), (-s * .15, 0, 0), glow)
            slab(m, (s * .16, s * .55, deep * .9), (s * .1, s * .2, 0), glow, (0, 0, 48))
        elif kind % 3 == 1:
            m.plate([(0, -s * .46), (s * .3, 0), (0, s * .46), (-s * .3, 0)], deep, (0, 0, 0), glow)
        else:
            for k in (-1, 1):
                slab(m, (s * .17, s * .8, deep * (1 if k > 0 else .9)), (k * s * .18, 0, 0), glow, (0, 0, k * 28))


def torus(m, outer, inner, high, color, at=(0, 0, 0), rot=(0, 0, 0), sides=6, long=1.0):
    """Ring out of one piece around the y axis; long stretches it along z."""
    v, f = [], []
    for i in range(sides):
        w = -i / sides * math.tau
        for r, y in ((inner, -high / 2), (outer, -high / 2), (outer, high / 2), (inner, high / 2)):
            v.append((math.cos(w) * r, y, math.sin(w) * (r + (long - 1) * outer)))
    for i in range(sides):
        a, b = i * 4, (i + 1) % sides * 4
        for k in range(4):
            j = (k + 1) % 4
            f.append((a + k, a + j, b + j, b + k))
    with m.push(at, rot):
        m.solid(v, f, color)


def hull(m, rows, color, sides=8, flat=.5):
    """Body along z through rows of (z, y, half width, half height)."""
    def ring(z, y, w, h):
        return [(math.sin(i / sides * math.tau + math.pi / sides) * w, y + math.cos(i / sides * math.tau + math.pi / sides) * h, z) for i in range(sides)]
    m.loft([ring(*r) for r in rows], color)


def watcher(m, at, r, glow=AMB, rot=(0, 0, 0), ball=PALE, lid=OBS_L, mood=14):
    """Eye with a slit and lids of stone, r is its radius; looks along -z."""
    with m.push(at, rot):
        m.drum(r, r * .5, (0, 0, 0), ball, (-90, 0, 0), sides=8, top=.72, bev=0)
        m.drum(r * .52, r * .2, (0, 0, -r * .3), glow, (-90, 0, 0), sides=6, top=.8, bev=0)
        m.plate([(0, -r * .44), (r * .13, 0), (0, r * .44), (-r * .13, 0)], r * .2, (0, 0, -r * .4), INK)
        for s in (-1, 1):
            m.plate([(-r * 1.15, 0), (r * 1.15, 0), (r * .6, s * r * .75), (-r * .6, s * r * .75)], r * .9, (0, s * r * .42, -r * .12), lid, (0, 0, mood * s), bev=r * .12)


# ---------------------------------------------------------------- walls and ground

def powers(m, r):
    """What the walls hide: an eye, a mirror of energy, runes on plates that float."""
    n = int(m.name[-1])
    if n == 1:
        watcher(m, (1, 15, -5), 4.6)
        for k in (-1, 0, 1):
            m.spike((1 + k * 3, 18.6, -5.4), (1 + k * 4.4, 22.5 - abs(k), -7.4), 1.3, color=INK, sides=3)
    elif n == 2:                                    # cleft full of crystals
        m.plate([(-1, -9), (1.6, -3), (2.2, 5), (.4, 10), (-2.2, 3), (-2.4, -4)], 1, (0, 14, -5), MAG)
        for k, (x, y, a) in enumerate(((-3.6, 5, -24), (3.4, 7, 20), (-3.4, 15, -40), (3.6, 17, 36), (.4, 3, 5))):
            shard(m, (x * .7, y, -4), (x + math.sin(math.radians(a)) * 4, y + 6.4, -7.4), 2.8, (PLUM, OBS_L, OBS)[k % 3], roll=k * 40)
    else:                                           # plates with runes have come out of the wall
        for k, (x, y) in enumerate(((-7, 20), (0, 14), (7, 8))):
            with m.push((x, y, -6), (r.uniform(-8, 8), 0, r.uniform(-14, 14))):
                brick(m, (5.4, 7, 1.6), (0, 0, 0), (LILAC, OBS_L)[k % 2], bev=.4, wild=.04)
                sign(m, (0, 0, -.95), 4, k, VIO)
    for k in range(3):                              # splinters
        x, y = r.uniform(-11, 11), (4, 11, 24)[k]
        shard(m, (x, y, -3), (x + r.uniform(-3, 3), y + 3.5, -7.2), 2.6, r.choice([OBS, OBS_L, PLUM]), roll=k * 50)


for i in range(3):
    cliff("shadow_cliff%d" % (i + 1), 41 + i * 7, ROCKS, OBS_L, [OBS, PLUM], powers, chunk=(5, 8), high=(9, 15), wild=.03)
step("shadow_step", 6, [OBS_L, OBS_M, LILAC], "6f5c9c", VIO, stones=12, wild=.02)
patch("shadow_patch1", 25, 8, size=(2.6, 5))
patch("shadow_patch2", 29, 9, size=(1.8, 5.2))

m = Model("shadow_ledge", 81, ground=False, open_back=True)     # broken slab, its pieces float
for x, w, d, c in ((-5, 4.8, 6, OBS_L), (.2, 5, 7.3, LILAC), (5.2, 4.4, 5.4, OBS_L)):
    m.plate([(-w / 2, 0), (w / 2, 0), (w * .32, -2.2), (-w * .2, -3.4)], d, (x, -.04, -d / 2), c, bev=.5)
slab(m, (13, .5, .5), (0, -1.1, -4.6), VIO)
m = Model("shadow_basket", 83, ground=False)        # crystal in a cage of thorns
slab(m, (.26, 2.6, .26), (0, -1.2, 0), IRON, (0, 30, 0))
m.gem((1.5, 2.3, 1.5), (0, -4, 0), MAG, sides=5, flat=.3)
for i in range(3):
    p = [(*polar(i * 120, .3, -2.4), .6), (*polar(i * 120, 1.6, -3.5), .5), (*polar(i * 120, .9, -5.7), 0)]
    m.chain(OBS, p, edges=False)
m = Model("shadow_post", 85)                        # the lantern hangs at (0, 8.1, -2)
m.drum(1.3, 1, (0, .4, 0), OBS_L, sides=6, top=.8, bev=.15)
shard(m, (0, .6, 0), (0, 6, .6), 1.5, OBS_M, sides=4)
shard(m, (0, 5.9, .8), (.1, 10.6, -.4), 1.1, OBS, sides=4, cut=.2)
m.chain(OBS_L, [(0, 8.9, .2, .6), (0, 9.3, -1.6, .5), (0, 8.4, -3, 0)], edges=False)
slab(m, (.12, 1, .12), (0, 8.6, -2), IRON)
slab(m, (1.2, .25, 1.2), (0, 5.9, .6), VIO, (8, 20, 0))
m = Model("shadow_lantern", 87, ground=False)       # a light of 1 x 1.5 x 1 at y = -1.8 in the middle
slab(m, (.14, .7, .14), (0, -.3, 0), IRON)
m.drum(1.1, .9, (0, -.55, 0), OBS, sides=3, top=.12, bev=0)
m.drum(1.1, 1, (0, -3.1, 0), OBS, (180, 0, 0), sides=3, top=.05, bev=0)
for i in range(3):
    slab(m, (.2, 1.9, .2), polar(i * 120 + 90, .85, -1.8), IRON_L)

# ---------------------------------------------------------------- claws of the rim

m = Model("shadow_claw", 7)                         # 70 high, its tip bends over the plateau (+z)
m.chain(OBS, [(0, -6, 0, 20), (-1.5, 26, -2, 17), (1, 52, 0, 14)], OBS_M, edges=False)
m.spike((.8, 49, 0), (0, 74, 6), 16, color=OBS_L, belly=.3, foot=.9)
m.spike((0, 72, 3), (-1, 116, 24), 11, color=OBS, belly=.15)
for s in (-1, 1):
    m.spike((s * 6, 30 + s * 9, 2), (s * 17, 48 + s * 12, 8), 7, color=OBS_L, sides=3)
slab(m, (13, 1.6, 13), (.6, 70, 4), MAG, (16, 20, 0))
m = Model("shadow_fang", 8)                         # 34 wide, 70 high: a splinter that has split
shard(m, (-3, -4, 0), (-5, 70, 0), 25, OBS_M, deep=24, foot=1)
shard(m, (9, -4, 3), (16, 46, 4), 16, OBS, deep=17, foot=1, roll=90)
shard(m, (-10, -4, 5), (-19, 30, 10), 13, OBS_L, foot=1, roll=200)
shard(m, (2, -4, 9), (5, 24, 16), 10, LILAC, foot=1)

# ---------------------------------------------------------------- small things

m = Model("shadow_splinter", 70)                    # little crystals, without light
for a, h, w, c in ((0, 2.6, .9, PLUM), (130, 1.6, .7, OBS_L), (250, 1.9, .7, LILAC)):
    m.spike(polar(a, .4, -.1), polar(a + 15, .9, h), w, color=c, sides=5, belly=.55)
m = Model("shadow_curl", 71)                        # grass that rolls up
for i in range(4):
    a = i * 93
    p, q = V(polar(a, .9, 1.5)), V(polar(a, 1.7, 1.9))
    m.spike(polar(a, .2, -.1), p, .42, color=(SKIN, OBS_L, SKIN_L, PLUM)[i], sides=3, belly=.2, foot=1)
    m.spike(p - V((0, .25, 0)), q - V((0, .9, 0)), .34, color=(SKIN_L, LILAC, SKIN, SKIN_L)[i], sides=3, belly=.1, foot=1)
m = Model("shadow_pebbles", 72)                     # one of them has lost its weight
m.rock((1.9, 1, 1.5), (0, -.1, 0), OBS_L, (0, 20, 0), edges=False)
m.rock((1.1, .7, 1), (1.4, -.1, .5), OBS_M, (0, 60, 0), edges=False)
m.gem((.9, .8, .8), (.1, 1.8, 0), LILAC, (20, 0, 30), sides=5)
m = Model("shadow_bloom", 73)                       # flower of crystal
m.spike((0, -.1, 0), (.2, 2.6, 0), .4, color=OBS_L, sides=3, foot=1)
for i in range(5):
    m.spike((.15, 2.2, 0), V(polar(i * 72, 1.3, 3.1)) + V((.15, 0, 0)), .8, .25, (PLUM, WINE)[i % 2], roll=-i * 72, belly=.55, sides=4)
m.gem((.7, .9, .7), (.15, 2.9, 0), MAG, sides=5)
m.spike((0, 0, 0), (1.3, .9, .6), .5, .2, SKIN, belly=.5)
m = Model("shadow_peeper", 74)                      # stone that looks back, 4 wide
m.rock((4, 2.9, 3.2), (0, -.2, 0), OBS_M, (0, 8, 0), edges=False, wild=.05, bev=.5)
brick(m, (3.7, .9, 3), (.1, 2.75, .1), OBS_L, (5, 8, 5), bev=.25)
for s in (-1, 1):
    m.plate([(-.6, -.25), (.6, -.25), (.45, .35), (-.45, .2)][::s], .5, (s * .8 - .1, 2, -1.62), AMB, (0, 0, -s * 12))
    slab(m, (.2, .55, .3), (s * .8 - .1, 2, -1.8), INK)
    m.spike((s * 1.1, 2.9, .3), (s * 1.8, 4.3, .6), .8, color=LILAC, sides=3)
m = Model("shadow_thorns", 75)                      # three claws that bend over each other
for i in range(3):
    a, hh = i * 120 + 10, (7.6, 5.4, 4.2)[i]
    m.chain((OBS, OBS_M, PLUM)[i], [(*polar(a, 1, -.3), 1.5), (*polar(a + 10, 2, hh * .42), 1.1), (*polar(a + 20, .6, hh), 0)], OBS_L, edges=False)
    m.spike(polar(a + 8, 1.7, hh * .3), polar(a - 10, 3.3, hh * .5), .6, color=LILAC, sides=3, belly=.1)
m = Model("shadow_runestone", 76)                   # 4.2 wide, 6 high, broken in two
with m.push((0, 0, 0), (8, 0, 7)):
    m.plate([(-2.2, -.6), (2.2, -.6), (2.1, 2.6), (-2.1, 3.3)], 1.6, (0, 0, 0), OBS_L, bev=.3)
    with m.push((.3, 0, -.1), (0, 0, -6)):
        m.plate([(-2.1, 4), (2, 3.3), (1.5, 6), (.2, 6.7), (-1.7, 5.8)], 1.6, (0, 0, 0), LILAC, bev=.3)
        sign(m, (0, 4.9, -.92), 1.9, 1, VIO)
    sign(m, (0, 1.5, -.92), 2.3, 2, VIO)
m.rock((3, .9, 2.4), (1.6, -.1, -1), OBS, (0, 30, 0), edges=False)
m = Model("shadow_glowshard", 77)                   # crystal that grows out of a dark stone, 5 high
m.rock((4, 1.7, 3), (0, -.3, 0), OBS, edges=False, bev=.4)
shard(m, (.2, .6, 0), (1.4, 5.2, .6), 1.6, VIO)
shard(m, (-.7, .6, -.4), (-2, 3.4, -.8), 1.3, PLUM)
shard(m, (.4, .6, -.8), (1, 2.6, -2), 1.1, OBS_L)
m = Model("shadow_drift", 78, ground=False)         # rock in the air, 13 x 10 x 10
m.gem((13, 6, 10), (0, 1.6, 0), OBS_L, (0, 20, 6), sides=6, flat=.7)
m.spike((.3, -.5, 0), (-.8, -7, .6), 9.5, 7.6, OBS, (.05), sides=6, foot=1)
slab(m, (8.6, .7, 6.8), (.1, -1.2, 0), MAG, (0, 20, 6))
m.gem((3, 2.4, 2.6), (6.6, -4, 1), LILAC, (30, 0, 20), sides=5)
m = Model("shadow_link", 79, ground=False)          # link of a chain: 1 wide, .4 thick, 1 long
torus(m, .5, .27, .4, IRON, sides=6, long=1.14)

# ---------------------------------------------------------------- things along the way

m = Model("shadow_obelisk", 11, reach=9)            # 40 high; cut in slices that do not touch
m.drum(6, 2, (0, .9, 0), OBS_L, (0, 15, 0), sides=6, top=.86, bev=.4)
m.drum(4.6, 1.8, (0, 2.8, 0), OBS_M, sides=6, top=.9, bev=.3)
with m.push((0, 3, 0), (2.3, 0, 2.9)):
    for i, (y, h, w) in enumerate(((0, 9, 6.4), (10, 8.6, 5.6), (19.6, 8.2, 4.8))):
        with m.push((i % 2 * .5, y, 0), (0, (i - 1) * 8, 0)):
            brick(m, (w, h, w), (0, h / 2, 0), (OBS, OBS_M, OBS)[i], bev=.6, top=.9)
            slab(m, (w * .6, 1.6, w * .6), (0, h + .5, 0), VIO)
            slab(m, (w * 1.1, .9, w * 1.1), (0, .9, 0), OBS_L)
            sign(m, (0, h * .55, 0), 3.8, i, VIO, deep=w * .99 + .1)
    m.spike((.4, 30.4, 0), (1, 39, 0), 5.4, color=OBS_L, foot=.7, belly=.25)
    for i in range(4):                              # splinters circle around the tip
        m.spike(polar(i * 90, 4.6, 28 + i), polar(i * 90 + 20, 5, 31.6 + i), 1.3, color=LILAC, sides=3)

m = Model("shadow_tree", 12, reach=9)               # 36 high: a dead tree whose leaves are splinters
h = 36
pts = [V(p) * h for p in ((0, -.03, 0), (.05, .16, .02), (-.05, .34, -.03), (.03, .54, 0))]
for i in range(1, 4):
    a, b = pts[i - 1], pts[i]
    m.beam(a, b + (b - a) * .08, h * (.165 - i * .022), color=(OBS_M, OBS, OBS_M)[i - 1], end=.84, edges=False, bev=.5)
way = lambda a: V((-math.sin(a), 0, -math.cos(a)))
for i in range(1, 4):
    w = way(i * 2.1 + .4)
    m.spike(w * 1 + V((0, 3.4, 0)), w * 7 + V((0, -.6, 0)), 2.6, color=OBS, sides=4)
for i in range(1, 5):
    w = way(i * 1.7)
    a = (V((.03, .54, 0)).lerp(V((-.05, .34, -.03)), i % 3 * .42)) * h
    b = a + (w * (.2 + i % 3 * .05) + V((0, .08, 0))) * h
    c = b + (w * .05 + V((0, .2 + i % 2 * .09, 0))) * h
    stick(m, a, b, 2, OBS_L if i % 2 else OBS, .7)
    m.spike(b - (c - b) * .08, c, 1.7, color=OBS_M, sides=3, belly=.1, foot=1)
    for k in range(3):                              # they hover around the twig
        at = b.lerp(c, .3 + k * .42) + way(i * 1.7 + k * 2.2) * 2.4
        m.spike(at, at + V((0, 2.8, 0)) + w * 1.2, 1.5, .5, (MAG, PLUM, SKIN_L)[k], roll=i * 50 + k * 90, sides=4, belly=.5, foot=.1)
watcher(m, (-.6, 10, -3), 1.9, AMB, (0, 0, 12), lid=OBS_L)

m = Model("shadow_eye", 13, reach=12)               # 30 high; the eye is 10 in radius at y = 15.6
for a, l, w, c in ((-38, 32, 13, OBS), (36, 29, 14, OBS_M), (-80, 17, 9, OBS_L), (84, 20, 9, OBS)):
    p, q = V(polar(a, 10, -2)), V(polar(a, 14, l))
    p.z, q.z = abs(p.z) * .5 + 1, abs(q.z) * .3 + 2
    shard(m, p, q, w, c, roll=a + 40, foot=1)
m.gem((19, 19, 15), (0, 15.6, 1.4), PALE, (90, 0, 0), sides=8, flat=.6)
m.drum(6.4, 1.6, (0, 15.6, -8.4), AMB, (-90, 0, 0), sides=8, top=.86, bev=0)
m.drum(4.4, 1.2, (0, 15.6, -9.4), GOLD, (-90, 0, 0), sides=8, top=.9, bev=0)
m.plate([(0, -5.2), (1.5, 0), (0, 5.2), (-1.5, 0)], 1.6, (0, 15.6, -9.8), INK, bev=.3)
for s in (-1, 1):
    for i in (-1, 0, 1):                            # lids of stone
        with m.push((i * 6.6, 15.6 + s * (9 - abs(i) * 2.4), -5.6), (s * -18, 0, 0)), m.push((0, 0, 0), (0, 0, -s * i * 30)):
            brick(m, (8, 4.6, 9), (0, 0, 0), OBS_L if i == 0 else OBS_M, bev=.9, wild=.04)
            if s > 0:
                m.spike((0, 1, -3), (i * 2, 8.4 - abs(i), -5), 2.6, color=OBS, belly=.1)
            else:
                m.spike((0, -1, -3), (i, -4.6, -4.6), 1.8, color=LILAC, belly=.1, sides=3)
for s in (-1, 1):                                   # tears of stone hang in the air
    m.spike((s * 5, 6, -8), (s * 5, 2 + s, -8), 1.5, color=VIO, belly=.7, sides=4)
m.rock((9, 3, 6), (0, -.4, -5), OBS_L, edges=False, wild=.06)

m = Model("shadow_hand", 14, reach=10)              # 40 high: a hand in pieces holds an orb
for i, (y, w, x) in enumerate(((-2, 11, 0), (5.2, 9.6, .5), (10.4, 10.4, 0))):
    brick(m, (w, (6.6, 4.4, 2.6)[i], w * .86), (x, y + (3.3, 2.2, 1.3)[i], 2.4 - i * .5), (OBS, OBS_M, IRON)[i], (0, i * 7, 0), bev=.9)
slab(m, (7.6, 14, 6.6), (0, 7, 1.8), VIO)
with m.push((0, 17, 0), (-7, 0, 0)):
    m.plate([(-6.6, -4.6), (6.6, -4.6), (7.8, 4.4), (-7.8, 5)], 6, (0, 0, 0), OBS_L, bev=1)
    sign(m, (0, 0, 3.2), 6, 2, VIO)
for i in range(4):
    x, long = (i - 1.5) * 3.9, 1 - abs(i - 1.4) * .13
    a, b = V((x, 21.9, .4)), V((x * 1.16, 21.6 + 8.4 * long, 1.8))
    c, d = V((x * 1.1, 21.6 + 15 * long, -3)), V((x * .9, 21.6 + 17 * long, -8.6))
    for k, (p, q, w) in enumerate(((a, b, 3.7), (b, c, 3.3), (c, d, 2.8))):
        m.beam(p.lerp(q, .1), p.lerp(q, .9), w, color=(OBS_M, OBS_L)[(i + k) % 2], end=.9, edges=False, bev=.5)
    m.spike(d, d + (d - c).normalized() * 4.4, 2.2, color=INK, belly=.1, foot=1, sides=4)
for p, q, w, c in (((-7.4, 15, 0), (-11.6, 20, -3), 4, OBS_M), ((-11.7, 21, -3.4), (-9.9, 26, -7.6), 3.3, OBS_L)):
    m.beam(p, q, w, color=c, end=.9, edges=False, bev=.5)
m.spike((-9.8, 26.2, -7.8), (-7.4, 29.4, -9.6), 2.4, color=INK, belly=.1, sides=4)
m.gem((9, 10.4, 9), (0, 27.4, -6.4), MAG, (0, 20, 12), sides=6, flat=.35)
with m.push((0, 27.4, -6.4), (28, 0, 14)):
    for i in range(6):
        slab(m, (3, .9, 1), polar(i * 60, 7.4), IVORY, (0, -i * 60, 0))
for i in range(6):
    with m.push((0, 0, 0), (0, i * 60 + 20, 0)):
        m.rock((6.4, 4, 4), (0, -1.6, -9), (OBS, OBS_L, OBS_M)[i % 3], (38, 0, i * 9), edges=False, wild=.07)

m = Model("shadow_ruin", 15, reach=12)              # 30.6 wide, 42 high: wall of a hall
H, bay = 42, 10.2
for i in range(4):
    x, tall = -15.3 + i * bay, H * (.86, 1.08, 1.08, .6)[i]
    brick(m, (4.4, tall * .6, 6.4), (x, tall * .3 - 1, 0), OBS, bev=.7)
    brick(m, (3.6, tall * .38, 5.2), (x + .2, tall * .79, 0), OBS_M, bev=.6)
    brick(m, (5.2, 1.5, 7.2), (x, tall * .6 - .8, 0), OBS_L, bev=.4)
    m.spike((x, tall - 2, 0), (x + (i - 1.5) * .8, tall + 7.4, 0), 5, color=OBS, belly=.2)
for i, top in enumerate((.72, 1, .52)):
    x, sill, glass = -15.3 + (i + .5) * bay, 6.7, 19.3
    brick(m, (bay, sill, 4.4), (x, sill / 2 - .3, 0), OBS_L, bev=.6)
    if top > .6:
        w = bay / 2 - 2
        m.plate([(-w, 0), (w, 0), (w, 12), (0, 20.4), (-w, 12)], .5, (x, sill - .2, .3), (MAG, VIO)[i])
        slab(m, (.7, 20, 1.1), (x, sill + 9.6, .3), OBS)
        for k in (4.6, 10.4):
            slab(m, (w * 2 + .4, .7, 1), (x, sill + k, .3), OBS)
        for s in (-1, 1):
            m.beam((x + s * (w + .6), sill + 11.4, 0), (x - s * .5, sill + 21.6, 0), 2.4, 4.6, LILAC, edges=False, bev=.4)
        rest = H * top - sill - glass - 3
        brick(m, (bay, max(rest, 3), 4), (x, H * top - rest / 2, 0), OBS_M, (0, 0, 2), bev=.5)
for i in range(1, 7):                               # the rest of the wall floats
    brick(m, (4.4 - i * .3, 3 - i * .2, 3), (30.6 * (.2 + i % 3 * .14), H * (.5 + i * .09), i % 2 * 4 - 2), (OBS_L, LILAC)[i % 2], (i * 57, i * 40, 23), bev=.4)
for i in range(1, 4):
    m.rock((6, 3.6, 4), (i * 7 - 15, -.6, -9.4), (OBS, LILAC, OBS_M)[i - 1], (10, i * 57, 12), edges=False)

m = Model("shadow_pit", 16)                         # hole that the island has left, radius 12
m.drum(7.4, .5, (0, .1, 0), MAG, sides=8, bev=0)
m.drum(4.4, .8, (0, .15, 0), INK, sides=7, bev=0)
for i in range(8):
    a = i * 45 + 10
    shard(m, polar(a, 7.4, -1.5), polar(a + 6, 11, (9, 5, 12, 6)[i % 4]), 6, (OBS, OBS_L, OBS_M)[i % 3], roll=a, foot=1, sides=4)
m = Model("shadow_isle", 17, ground=False, reach=14)    # island in the air; its top is at y = 3.6, 24 wide
m.drum(13.6, 4, (0, 1.6, 0), "6f5c9c", (0, 22, 0), sides=8, top=.96, bev=.7)
m.drum(13, 1, (0, -.9, 0), VIO, (0, 22, 0), sides=8, bev=0)
m.drum(12.4, 7, (0, -4.6, 0), OBS_M, (180, 10, 0), sides=7, top=.68, bev=0)
m.spike((0, -7, 0), (1.4, -22, 1), 17, color=OBS, sides=6, belly=.1, foot=1)
for a, l in ((40, 15), (160, 12), (280, 17)):
    m.spike(polar(a, 8, -4), polar(a, 7.6, -l), 6, color=OBS_L, sides=4, belly=.1, foot=1)
with m.push((-3, 3, 2.4), (0, 0, 4)):               # a crooked tower
    brick(m, (9.6, 9, 9.6), (0, 4.5, 0), OBS, bev=.8, top=.9)
    brick(m, (8.6, 7.6, 8.6), (.6, 13, 0), OBS_M, (0, 8, -3), bev=.7)
    slab(m, (10.6, 1.2, 10.6), (.2, 9.2, 0), LILAC, (0, 4, 0))
    m.spike((.7, 16.6, 0), (2.6, 34, 0), 15, color=PLUM, belly=.04, foot=.9, roll=45)
    m.plate([(-1.2, 0), (1.2, 0), (1.2, 4), (0, 6), (-1.2, 4)], .8, (.4, 10.6, -4.5), AMB)
    m.plate([(-1.5, 0), (1.5, 0), (1.5, 4), (0, 6), (-1.5, 4)], .8, (0, .8, -4.9), INK)
for i in range(3):
    m.rock((4, 2.4, 3), polar(i * 110 + 60, 10, 3), (LILAC, OBS_L, OBS_M)[i], (0, i * 50, 0), edges=False)

m = Model("shadow_lamp", 18)                        # 18 high; its light hangs at (5.4, 13.5, 0)
m.drum(2.1, 1.3, (0, .5, 0), OBS_L, sides=6, top=.8, bev=.2)
pts = [V(p) * 18 for p in ((0, .03, 0), (.07, .42, 0), (-.04, .78, 0), (.1, 1, 0), (.3, .94, 0))]
for i in range(4):
    m.beam(pts[i], pts[i + 1] + (pts[i + 1] - pts[i]).normalized() * .3, 1.35 - i * .17, color=(OBS, OBS_M)[i % 2], edges=False, bev=.2)
m.spike(pts[2], pts[2] + V((-2.4, 2.6, 0)), 1, color=OBS_L, sides=3)
m.spike(pts[4], pts[4] + V((1.6, 1.7, 0)), .8, color=OBS_L, sides=3)
slab(m, (.28, 2.2, .28), (5.4, 15.9, 0), IRON)
with m.push((5.4, 13.5, 0), (0, 34, 7)):
    m.gem((1.7, 2.6, 1.7), (0, 0, 0), TEAL, sides=5, flat=.3)
    for s in (-1, 1):
        m.drum(1.9, 1.4, (0, s * 2, 0), OBS, (90 - s * 90, 0, 0), sides=3, top=.08, bev=0)
    for i in range(3):
        slab(m, (.26, 2.9, .26), polar(i * 120 + 90, 1.4), IRON_L)

m = Model("shadow_brazier", 19)                     # 17 high, its fire burns at the top
m.drum(4, 2.2, (0, .9, 0), OBS_L, sides=6, top=.8, bev=.4)
for i in range(3):                                  # three thorns wind up
    a = i * 120
    m.chain((OBS, OBS_M, OBS)[i], [(*polar(a, 2, 1.6), 1.9), (*polar(a + 50, 1.1, 8), 1.6), (*polar(a + 100, 2.6, 13.4), 1.4), (*polar(a + 110, 5.4, 15.6), 1.2), (*polar(a + 110, 5, 20.6), 0)], edges=False)
m.drum(2.4, 2.6, (0, 14.6, 0), IRON, sides=6, top=1.5, bev=.2)
m.drum(3.1, .5, (0, 15.9, 0), MAG, sides=6, bev=0)
m.gem((2, 3, 2), (0, 8.2, 0), MAG, sides=5, flat=.2)
for i in range(3):
    m.gem((1.8, 1.6, 1.8), polar(i * 120 + 60, 1.5, 16.3), INK, sides=5)

# ---------------------------------------------------------------- heart, mirror, crystals, clock

m = Model("shadow_heart", 20, reach=12)             # radius 18, 52 high
m.drum(18, 1.5, (0, .7, 0), OBS_L, (0, 15, 0), sides=12, top=.97, bev=.4)
m.drum(13, 1.2, (0, 1.9, 0), OBS, sides=12, top=.96, bev=.3)
torus(m, 9.4, 8.4, .5, VIO, (0, 2.5, 0), sides=12)
for i in range(4):
    sign(m, polar(i * 90, 6, 2.55), 3.4, i, VIO, (90, 0, 0))
for i in range(4):
    with m.push((0, 0, 0), (0, i * 90 + 45, 0)), m.push((0, 0, -15), (-5.7, 0, 0)):
        tall = 52 * (.62 + (i + 1) % 2 * .1)
        brick(m, (5.4, 3, 5.4), (0, 1.8, 0), OBS_L, bev=.5)
        brick(m, (4.6, tall * .5, 4.6), (0, tall * .26, 0), OBS_M, bev=.6, top=.92)
        brick(m, (4.2, tall * .42, 4.2), (.3, tall * .76, 0), OBS, (0, 9, 0), bev=.6)
        slab(m, (3, 2, 3), (0, tall * .525, 0), MAG)
        m.chain(OBS_L, [(.3, tall * .95, 0, 4.4), (.2, tall + 4, 1.4, 3), (0, tall + 10, 6.4, 0)], edges=False)
        sign(m, (0, tall * .3, -2.4), 3.6, i, MAG)
with m.push((0, 29.1, 0)):                          # the heart beats in a shell that has burst
    m.spike((0, 0, 0), (0, 17, 0), 10.4, color=MAG, sides=6, belly=.1, foot=1)
    m.spike((0, 0, 0), (0, -14, 0), 10.4, color=MAG, sides=6, belly=.1, foot=1)
    for i in range(6):
        a = i * 60 + 30
        for s in (-1, 1):
            k = 1.12 + ((i + s) % 3) * .14
            p, q = V(polar(a - 23, 6.4 * k, s * 1.4)), V(polar(a + 23, 6.4 * k, s * 1.4))
            t = V(polar(a, 2.4 * k, s * (15, 12)[s < 0] * k))
            o = V(polar(a, 1.6))
            m.solid([p, q, t, p + o, q + o, t + o * .8], [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], (OBS, OBS_M, PLUM)[(i + s) % 3])

m = Model("shadow_mirror", 21, reach=9)             # 36 high, the glass stays as it is
wide, tall = 15.1, 25.9
brick(m, (22.7, 2, 8.4), (0, .8, 0), OBS, bev=.6)
brick(m, (19, 1.6, 6.4), (0, 2.3, 0), OBS_L, bev=.4)
with m.push((0, 3, 0), (3.4, 0, -2.3)):
    for s in (-1, 1):
        for k in range(3):                          # frame of splinters
            y = k * 8.6
            shard(m, (s * (wide / 2 + .2), y - .6, 0), (s * (wide / 2 + .6 + k % 2 * 1.4), y + 10, 0), 3.5, (OBS_L, OBS, OBS_M)[k], roll=90 - s * 90, foot=.9, deep=3.4)
        m.beam((s * (wide / 2 + .4), tall - .5, 0), (0, tall + 6.9, 0), 2.8, 3, (OBS_L, LILAC)[s > 0], edges=False, bev=.5)
        m.spike((s * 7.6, tall, 0), (s * 12.4, tall + 9, 0), 3, color=OBS, belly=.1)
    m.gem((4.4, 5.6, 3.4), (0, tall + 6.9, -.6), TEAL, sides=6, flat=.2)
    m.plate([(-6.4, 0), (6.4, 0), (0, 5.6)], 1, (0, tall - .2, .4), OBS)
    c = V((1.5, 16, -.15))
    for i in range(6):                              # cracks
        w = i * math.pi / 3 + .3
        slab(m, (.34, 5.4 + i % 3, .22), c + V((math.cos(w) * 3, math.sin(w) * 3.2, 0)), TEAL, (0, 0, math.degrees(w) - 90), .4)
    m.plate([(-1.4, -.8), (.6, -1.5), (1.5, .5), (0, 1.6)], .7, c, INK)
for i in range(5):                                  # shards in the air
    w = 1.5 + i % 2 * .6
    m.plate([(-w, -1.6), (w * .5, -2.4), (w, 1), (-w * .1, 2.4)], .4, ((i - 2) * 5.1, 4.4 + i % 2 * 5, -5.6 - i % 3), (PALE, LILAC)[i % 2], (17, 23 * i - 40, i * 57))

m = Model("shadow_crystals", 22, reach=12)          # radius 13, 48 high
dark = "59308c"
m.crystal((0, -2, 0), (2.6, 48, -2.4), 11, dark, sides=6, shoulder=.74)
m.crystal((5, -2, 2), (10.6, 30, 5), 7.4, PLUM, sides=5, shoulder=.7)
m.crystal((-5, -2, 2), (-12, 24, 5.4), 7, OBS_M, sides=5)
m.crystal((-3, -2, -5), (-5.6, 17, -11), 6, SKIN_L, sides=5)
m.crystal((4, -2, -4), (8, 13, -10), 5, OBS_L, sides=5)
for p, q, w in (((1, 1, -6), (2.4, 12, -8), 2.4), ((-8, 1, -1), (-12, 11, -2.6), 2.2), ((8, 1, 0), (13, 9, -2), 2.2)):
    m.crystal(p, q, w, MAG, sides=4)
for i in range(5):
    m.rock((6, 3, 4), polar(i * 72 + 20, 9, -.7), (OBS, OBS_L)[i % 2], (0, i * 70, 0), edges=False, wild=.06)
slab(m, (4, 3.2, 4), (1.9, 33, -1.8), MAG, (0, 20, 0))

m = Model("shadow_clock", 23, reach=12)             # 52 high: a cursed clock, time has torn it apart
m.drum(10.4, 3, (0, 1, 0), OBS_L, (0, 22.5, 0), sides=8, top=.9, bev=.5)
with m.push((0, 0, 0), (1.7, 0, 4.6)):
    brick(m, (12, 12, 12), (0, 8, 0), OBS, bev=1, top=.94)
    brick(m, (10.6, 9.4, 10.6), (.7, 19.6, 0), OBS_M, (0, 7, 0), bev=.9)
    slab(m, (7, 3, 7), (.3, 14.4, 0), TEAL)
    for s in (-1, 1):
        m.chain(OBS_L, [(s * 8, 1, -5, 2.6), (s * 7, 10, -5.4, 2), (s * 8.4, 17, -6.4, 0)], edges=False)
    m.plate([(-2.6, 0), (2.6, 0), (2.6, 6), (0, 9), (-2.6, 6)], 1.4, (0, 2, -6), LILAC, bev=.3)
    m.plate([(-1.8, 0), (1.8, 0), (1.8, 5.6), (0, 7.8), (-1.8, 5.6)], .5, (0, 2.1, -6.7), INK)
    with m.push((0, 24.9, 0), (0, 0, -2.9)):
        brick(m, (15, 2, 15), (0, 0, 0), LILAC, bev=.5)
        brick(m, (13, 15.6, 13), (0, 8.8, 0), OBS, bev=1)
        for s in (-1, 1):
            with m.push((0, 8.8, s * 6.5), (0, 90 + s * 90, 0)):
                m.drum(6.3, 1.4, (0, 0, -.4), IRON_L, (-90, 0, 0), sides=10, top=.92, bev=0)
                m.drum(5, .5, (0, 0, -1.2), TEAL, (-90, 0, 0), sides=10, bev=0)
                for k in range(4):
                    slab(m, (.7, 1.5, .5), (math.sin(k * math.pi / 2) * 3.9, math.cos(k * math.pi / 2) * 3.9, -1.5), INK, (0, 0, -k * 90))
                slab(m, (.9, 4.6, .4), (.8, 1.7, -1.7), INK, (0, 0, -23), .5)
                slab(m, (1, 3.2, .4), (-1.3, .4, -1.9), INK, (0, 0, 74), .5)
        slab(m, (16, 1.5, 16), (0, 17.2, 0), OBS_L, (0, 3, 0))
        with m.push((0, 17.8, 0), (0, 0, 5)):       # the roof has split and gapes
            m.spike((-2.6, 0, 0), (-5, 14, 0), 12, 15, PLUM, belly=.05, foot=1, roll=45)
            m.spike((3.4, 0, 0), (7.6, 10.6, 0), 10, 14, SKIN, belly=.05, foot=1, roll=45)
for i, (x, y, z, r) in enumerate(((9.6, 9, -8.6, 2.8), (-10, 17, -5, 2.2), (11.4, 24, -3, 1.9), (3, 2.2, -11, 2.3))):
    with m.push((x, y, z), (70, 0, 20 - i * 24)):   # wheels that have got away
        torus(m, r, r * .5, .9, (GOLD, IRON_L)[i % 2], sides=8)
        for k in range(4):
            slab(m, (r * 2.5, .7, r * .42), (0, 0, 0), (GOLD, IRON_L)[i % 2], (0, k * 45, 0)) if k < 2 else None

# ---------------------------------------------------------------- gates

m = Model("shadow_thorngate", 24, reach=14)         # two thorns, 96 apart and 66 high
tips = []
for s in (-1, 1):
    last = V((s * 48, -3, 0))
    for i in range(1, 10):
        share = i / 9
        w = share * math.pi * .44
        x = s * 48 * math.cos(w) * (1 + .16 * math.sin(share * math.pi))
        at = V((x, math.sin(w) * 66 * (1 if s > 0 else .9), math.sin(share * 5) * 2.4))
        wide = 13.6 * (1 - share * .82)
        d = (at - last).normalized()
        if i < 9:
            m.beam(last - d * wide * .1, at - d * wide * .04, wide, wide * .9, (OBS, OBS_M, OBS_L)[i % 3], .8, edges=False, bev=wide * .12, roll=i * 7)
            if i > 1:
                side = V((s, 0, 0)) * math.sin(w) * .2 + V((s * math.cos(w * .8), .55, 0))
                m.spike(last, last + side.normalized() * wide * 1.9, wide * .6, color=(LILAC, OBS_L)[i % 2], sides=3, belly=.1)
            if i % 2 == 0:
                with m.push(last, along(d)):
                    slab(m, (wide * .84, 1.6, wide * .74), (0, -wide * .14, 0), MAG)
        else:
            m.spike(last - d, at + d * 6, wide * 1.5, color=OBS, belly=.05, foot=1)
        last = at
    tips.append(last)
    for a in range(3):
        m.rock((9, 7, 8), (s * 48 + polar(a * 120 + 30, 8)[0], -2, polar(a * 120 + 30, 8)[2]), (OBS, OBS_L, OBS_M)[a], (0, a * 50, 0), edges=False, wild=.06)
with m.push((tips[0] + tips[1]) / 2 - V((0, 10.6, 0))):   # the eye that guards the way
    m.plate([(-9.6, 0), (0, -5.4), (9.6, 0), (0, 5.4)], 3, (0, 0, 0), OBS_L, bev=.9)
    m.plate([(-7, 0), (0, -3.7), (7, 0), (0, 3.7)], 3.6, (0, 0, 0), PALE)
    m.drum(3, 4.4, (0, 0, 0), TEAL, (90, 0, 0), sides=6, bev=0)
    m.plate([(-.8, 0), (0, -2.7), (.8, 0), (0, 2.7)], 5, (0, 0, 0), INK)
    for s in (-1, 1):
        m.spike((s * 6, 2.4, 0), (s * 9.6, 9, 0), 2, color=OBS, sides=3)
        m.spike((s * 4, -3, 0), (s * 5, -10, 0), 1.9, color=LILAC, sides=3)
    m.spike((0, 4, 0), (0, 10.6, 0), 2.4, color=OBS, sides=4)
    m.spike((0, -4, 0), (0, -14, 0), 2.4, color=LILAC, sides=4)

m = Model("shadow_portal", 25, reach=10)            # burst ring, 40 x 42, its middle is at y = 21
for i in range(1, 15):
    w = (i - .5) / 14 * math.tau - math.pi / 2
    lost = i in (9, 10)
    k = 1.22 if lost else 1
    with m.push((math.cos(w) * 20 * k, 21 + math.sin(w) * 21 * k, -3 if lost else 0), (0, 0, math.degrees(w) + (28 if lost else 0))):
        brick(m, (6.6 - i % 2, 9.8, 7.4 - i % 3 * .6), (0, 0, 0), (OBS, OBS_L, OBS_M)[i % 3], bev=.9, wild=.03)
        if i % 2 == 0:
            m.plate([(0, -2.2), (1.3, 0), (0, 2.2), (-1.3, 0)], 8, (-.2, 0, 0), MAG)
        elif not lost:
            m.spike((2, 0, 0), (7.6, 1.8, 0), 3.2, color=LILAC if i % 4 == 1 else OBS, belly=.1, sides=4)
for s in (-1, 1):
    brick(m, (10.4, 5.4, 11.6), (s * 20, 1.4, 0), OBS_L, (0, s * 11, 0), bev=1, top=.86)
    for z in (-1, 1):
        shard(m, (s * 22, 0, z * 5), (s * 27, 9 + z, z * 7), 4.4, OBS, foot=1, sides=4)

# ---------------------------------------------------------------- the one that lives below

def tentacle(m, long, thick, pieces, curl, skin=(SKIN, SKIN_L)):
    """Rises, bends to the front and rolls up; same way as in ShadowWonders."""
    last, s = V((0, -thick * .4, 0)), long / pieces
    for i in range(1, pieces + 1):
        share = i / pieces
        bend = -.32 + curl * share ** 2.2
        way = V((math.sin(share * 5) * .16, math.cos(bend), -math.sin(bend))).normalized()
        point = last + way * s * (1.25 - share * .5)
        wide = thick * (1.06 - share * .84)
        high = (point - last).length
        inside = V((0, -math.sin(bend), -math.cos(bend)))
        if i == pieces:
            m.spike(last - way * wide * .2, point + way * wide * .8, wide * 1.1, color=skin[i % 2], belly=.1, foot=1, sides=6)
        else:
            with m.push(last - way * wide * .1, along(way)):
                m.drum(wide * .6, high + wide * .24, (0, high / 2, 0), skin[i % 2], sides=6, top=.86, bev=0)
        mid = (last + point) / 2
        if i > 1 and i < pieces:
            m.push(mid + inside * wide * .5, along(inside))
            m.drum(wide * .32, wide * .24, (0, 0, 0), LILAC, sides=6, top=.8, bev=0)
            if i % 2 == 0:
                m.drum(wide * .17, wide * .1, (0, wide * .14, 0), MAG, sides=5, bev=0)
            m.pop()
        if i < pieces:                              # plates of armour on its back
            m.spike(mid - inside * wide * .36 - way * high * .3, mid - inside * wide * 1.02 + way * high * .62, wide * .8, wide * .36, OBS if i % 2 else OBS_L, belly=.3, roll=0, sides=4)
        last = point


m = Model("shadow_tentacle", 26, reach=10)          # radius 8, 46 high
m.drum(7.4, .5, (0, .1, 0), MAG, sides=8, bev=0)
m.drum(5.9, .9, (0, .15, 0), INK, sides=8, bev=0)
tentacle(m, 62, 7.6, 8, 4)
for i in range(6):
    with m.push((0, 0, 0), (0, i * 60 + 12, 0)):
        brick(m, (6.6, 1.9, 5), (0, 1, -7.4), (LILAC, OBS_M, OBS_L)[i % 3], (40, 0, i * 11 - 24), bev=.45, wild=.05)
m = Model("shadow_arm", 27, reach=40)               # behind the cliffs: 370 long, 48 thick
tentacle(m, 370, 48, 10, 4.2, ("4a2a72", "6a3e92"))

# ---------------------------------------------------------------- riddles

m = Model("shadow_stairs", 28, reach=9)             # radius 10: winds up to a door in the air
m.drum(9.6, 1.3, (0, .55, 0), OBS_L, sides=10, top=.96, bev=.3)
torus(m, 7, 6.1, .5, VIO, (0, 1.2, 0), sides=10)
m.drum(2.9, 7, (0, 4.4, 0), OBS, sides=6, bev=0, top=.9)
m.drum(2.5, 4.6, (.4, 10.6, 0), OBS_M, (0, 20, 5), sides=6, bev=0)
slab(m, (2.6, 1, 2.6), (.1, 8, 0), VIO)
m.spike((.6, 13.6, 0), (1.4, 20, .4), 4.4, color=OBS_L, sides=6, belly=.2)
for i in range(1, 14):
    with m.push((0, 0, 0), (0, -math.degrees(i * .5), 0)), m.push((0, 1 + i / 13 * 21.08, -6.2), (7 if i % 5 == 0 else 0, 0, 9 if i % 5 == 0 else 0)):
        m.plate([(-1.9, .5), (1.9, .5), (1.2, -.8), (-.6, -1.5)], 7, (0, 0, 0), (OBS_M, LILAC, OBS_L)[i % 3], bev=.3)
        if i % 3 == 0:
            slab(m, (3.3, .26, .3), (0, .1, -3.6), VIO)
with m.push((0, 0, 0), (0, -math.degrees(7.1), 0)), m.push((0, 22.44, -5)):
    m.plate([(-5, .7), (5, .7), (3, -1.6), (-1, -4.4)], 5.6, (0, 0, 0), OBS_L, bev=.5)
    for s in (-1, 1):
        brick(m, (1.8, 11.6, 2.2), (s * 3.5, 6.4, 0), OBS, bev=.3)
        m.beam((s * 4.1, 11.6, 0), (-s * .4, 15.4, 0), 1.7, 2.2, OBS_M, edges=False, bev=.25)
        m.spike((s * 3.9, 12.6, 0), (s * 6.8, 17, 0), 1.5, color=LILAC, sides=3)
    m.plate([(-2.8, 0), (2.8, 0), (2.8, 11.6), (0, 14), (-2.8, 11.6)], .5, (0, .7, .3), TEAL)
    m.plate([(-1, 0), (1.3, 0), (1, 6), (0, 7.4), (-.9, 6)], .5, (0, .8, 0), INK)   # somebody stands there
    with m.push((-2.9, .8, -.6), (0, 62, 0)):       # the door is open
        m.plate([(-4.6, 0), (0, 0), (0, 13), (-4.6, 10.8)], .6, (0, 0, 0), WINE, bev=.15)
        slab(m, (.7, .7, 1.1), (-3.8, 5, 0), GOLD)

m = Model("shadow_books", 29, reach=8)              # pile of giant books, an open one floats above
y = 0
for i in range(1, 5):
    w, t = 11.5 - i * 1.2, 2.2 + i % 2 * .7
    c = (WINE, TEAL_D, PLUM, OBS)[i - 1]
    with m.push((i % 2 - .5, y, 0), (0, math.degrees(i * 1.1), 0)):
        for k in (.18, t - .18):
            slab(m, (w, .36, w * .74), (0, k, 0), c)
        slab(m, (w - .6, t - .5, w * .66), (.1, t / 2, 0), IVORY)
        brick(m, (.7, t + .06, w * .75), (-w * .49, t / 2, 0), c, bev=.15)
        for k in (-.2, .2):
            slab(m, (.9, t + .2, .6), (-w * .49, t / 2, w * k), GOLD)
    y += t
with m.push((0, 15.6, 0), (-29, 0, 4)):
    for s in (-1, 1):
        with m.push((s * 3.2, .4, 0), (0, 0, s * 14)):
            slab(m, (6.8, .5, 8.8), (0, -.55, 0), WINE)
            slab(m, (6.2, .8, 8), (-s * .1, 0, 0), IVORY)
            if s < 0:
                watcher(m, (0, .5, -.4), 2, MAG, (90, 0, 0), lid=PLUM, mood=0)
            else:
                for k in range(3):
                    slab(m, ((4.4, 4, 2.4)[k], .2, .5), (0, .42, -2.4 + k * 1.8), PLUM)
        m.plate([(-1.5, -2), (1.4, -1.8), (1.6, 2), (-1.3, 1.8)], .16, (s * 5.6, 4 - s, 2), IVORY, (34, s * 57, s * 46))
    for k in range(3):                              # signs fly out of it
        sign(m, (k * 2 - 2, 3.4 + k * 1.6, 1), 1.6, k, MAG, (20, 0, k * 12))
    m.spike((0, .2, 4), (.3, -1, 7.6), .9, .3, GOLD, belly=.3)
for i in range(2):                                  # candles
    hh = 3 + i * 1.6
    m.drum(.7, hh, (6.4, hh / 2, -3 + i * 2.6), PALE, sides=6, top=.84, bev=.15)
    m.spike((6.4, hh - .1, -3 + i * 2.6), (6.5, hh + 1.3, -3 + i * 2.6), .6, color=MAG, sides=4)

m = Model("shadow_chess", 30, reach=8)              # ivory rook and knight, the dark king has fallen
for x in (-1, 0, 1):
    for z in (-1, 0, 1):
        slab(m, (6.7, .6, 6.7), (x * 7, .2 + x * z * .06, z * 7), LILAC if (x + z) % 2 == 0 else OBS, (0, x * z * 2, 0), .96)


def base(c, d, glow):
    m.drum(3, 1.5, (0, .9, 0), c, sides=8, top=.94, bev=.25)
    m.drum(2.4, .6, (0, 1.8, 0), glow, sides=8, bev=0)
    m.drum(2.5, 1.1, (0, 2.5, 0), d, sides=8, top=.8, bev=0)


with m.push((-7, 0, 0)):
    base(IVORY, PALE, TEAL)
    m.drum(2, 8, (0, 6.8, 0), IVORY, sides=8, top=.8, bev=0)
    m.drum(2, 2, (0, 11.6, 0), PALE, sides=8, top=1.35, bev=0)
    for i in range(4):
        slab(m, (1.9, 2, 1.1), polar(i * 90, 2, 13.4), IVORY, (0, -i * 90, 0))
    m.plate([(-.5, 0), (.5, 0), (.5, 1.6), (0, 2.4), (-.5, 1.6)], .6, (0, 6.6, -1.75), INK)
with m.push((7, 0, -7), (0, 29, 0)):                # horse
    base(IVORY, PALE, TEAL)
    m.chain(IVORY, [(0, 2.8, .6, 4), (0, 7.4, 1.4, 3.4), (0, 11.4, -.4, 3.2)], edges=False)
    m.beam((0, 11.6, .4), (0, 9.2, -5.2), 2.7, 3.4, IVORY, .66, edges=False, bev=.4)
    slab(m, (1.9, .5, 1), (0, 8.5, -5), INK, (24, 0, 0))
    for k in range(5):                              # mane
        m.spike((0, 5.6 + k * 1.7, 2.2 - k * .4), (0, 7.6 + k * 1.8, 4.6 - k * .7), 1.7, .8, WINE, belly=.2, roll=90, sides=4)
    for s in (-1, 1):
        slab(m, (.4, .7, 1), (s * 1.25, 11, -1.8), TEAL, (20, 0, 0))
        m.spike((s * .8, 12.4, .2), (s * 1.1, 14.8, .2), 1.1, color=PALE, sides=3)
with m.push((1, 2.6, 6), (0, 23, 0)), m.push((0, 0, 0), (0, 0, 85.4)):   # the king lies on his side
    with m.push((0, -8, 0)):
        base(OBS_M, OBS, MAG)
    m.drum(2, 9, (0, -1.4, 0), OBS, sides=8, top=.76, bev=0)
    m.drum(2.5, 1.1, (0, 3.4, 0), OBS_L, sides=8, bev=.2)
    m.drum(1.7, 2.8, (0, 5.2, 0), OBS_M, sides=8, top=1.35, bev=0)
    for i in range(5):
        m.spike(polar(i * 72, 1.9, 6.3), polar(i * 72, 2.6, 8.6), 1.1, color=GOLD, sides=3)
    slab(m, (.8, 3.8, .8), (0, 8.4, 0), MAG)
    slab(m, (2.6, .8, .7), (0, 8.9, 0), MAG)
m.plate([(-2.6, 0), (0, -.8), (2.4, .2), (.4, 1)], .3, (1, .62, 1.4), INK, (90, 0, 0))   # cracked tile

m = Model("shadow_mask", 31, reach=7)               # 17 high: mask of an old theatre, split in two
with m.push((0, 7.4, 0), (-13.8, 0, -9)):
    for s in (-1, 1):
        c, d, glow = (IVORY, PALE, MAG) if s < 0 else (OBS, OBS_M, TEAL)
        with m.push((s * .5, 0 if s < 0 else .9, 0), (0, s * 14, -s * 2)):
            m.plate([(0, -8), (s * 3.2, -6.4), (s * 5.6, -1), (s * 5.4, 6), (0, 7.4)], 2.6, (0, 0, 0), c, bev=.7)
            eye = [(s * 1.2, 2.2), (s * 4.4, 1.4 if s < 0 else 2.8), (s * 4.2, 3.6), (s * 2.2, 4.2)]
            m.plate(eye, .6, (0, 0, -1.3), glow)
            with m.push((s * 2.9, 5.2, -1.6), (0, 0, s * (14 if s < 0 else -24))):
                brick(m, (4.2, .9, .9), (0, 0, 0), WINE if s < 0 else PLUM, bev=.2)
            lip = [(0, -4.6), (s * 2.6, -3.6), (s * 3.8, -1.6), (s * 2.2, -2.4)] if s < 0 else [(0, -2.8), (s * 2.2, -3.4), (s * 3.6, -5), (s * 1.8, -4.4)]
            m.plate(lip, .6, (0, 0, -1.3), glow)
            m.plate([(s * .1, -1), (s * 1.5, -1), (s * .5, 3), (s * .1, 3)], 2, (0, 0, -1.3), d)
            m.plate([(s * 4.2, -.6), (s * 5, -2), (s * 3.6, -2.6)], .3, (0, 0, -1.35), WINE if s < 0 else LILAC)
            for i in range(3):                      # feathers
                a = math.radians(6 + i * 17)
                p = V((s * (1 + i * 1.9), 6.4, .7))
                m.spike(p, p + V((s * math.sin(a), math.cos(a), .1)) * (7.4 - i), 2, .5, (WINE, GOLD, PLUM)[i], belly=.62, foot=.4, sides=4)
    m.gem((2.2, 2.8, 1.6), (0, 8, -1.4), MAG, sides=6, flat=.2)
for i in range(4):
    m.rock((5, 3.2, 4), ((i - 1.5) * 4, -.5, (i % 2 * 2 - 1) * 1.8), (OBS_L, OBS_M)[i % 2], (16, i * 57, 9), edges=False)

m = Model("shadow_cage", 32, reach=7)               # 20 high, the caught light hangs at (-3, 12.8, 0)
m.rock((5.6, 1.8, 5.4), (0, -.3, 0), OBS_L, edges=False)
m.chain(OBS, [(1.4, 1, 0, 1.9), (2.1, 9, .3, 1.5), (1.4, 17, 0, 1.3), (-.6, 20.2, 0, 1), (-3.4, 18.6, 0, .7)], OBS_M, edges=False)
m.spike((1.8, 15, 0), (4.6, 20, 0), 1.1, color=OBS_L, sides=3)
slab(m, (.4, 3.2, .4), (-3, 17.3, 0), IRON)
with m.push((-3, 12.8, 0), (3.4, 23, 5.7)):
    m.spike((0, 2.6, 0), (0, 6, 0), 6, color=OBS, sides=6, belly=.05, foot=1)
    m.drum(2.9, .8, (0, -3.2, 0), IRON, sides=6, top=.9, bev=0)
    m.spike((0, -3.5, 0), (0, -5.4, 0), 2.6, color=OBS, sides=6, belly=.05, foot=1)
    for i in range(6):
        slab(m, (.36, 6, .36), polar(i * 60, 2.5, -.2), IRON_L)
    m.gem((2.6, 3, 2.6), (0, .1, 0), TEAL, sides=6, flat=.5)
    m.spike((0, -1.2, 0), (.5, -2.9, .5), 1.8, color=TEAL, sides=5, belly=.1, foot=1)
    for s in (-1, 1):
        slab(m, (.42, .8, .4), (s * .5, .3, -1.15), INK)
    m.gem((.5, .5, .4), (0, -.5, -1.15), INK, sides=5)

# ---------------------------------------------------------------- new: three riddles to run to

m = Model("shadow_cube", 33, reach=10)              # a riddle as large as a house floats on its corner
m.drum(11.6, 1.3, (0, .5, 0), OBS_L, sides=6, top=.95, bev=.3)
m.drum(8.6, 1, (0, 1.4, 0), OBS, (0, 30, 0), sides=6, top=.95, bev=.25)
torus(m, 6.2, 5.3, .5, VIO, (0, 1.9, 0), sides=6)
for i in range(3):
    a = i * 120 + 30
    m.chain(OBS_M, [(*polar(a, 9.6, .6), 3), (*polar(a, 11, 6.4), 2.3), (*polar(a, 8.4, 12), 0)], edges=False)
with m.push((0, 23, 0), (45, 0, 0)), m.push((0, 0, 0), (0, 0, 35.26)):
    m.box((9.4, 9.4, 9.4), (0, 0, 0), MAG, edges=False, bev=.5)
    n = 0
    for x in (-1, 1):
        for yy in (-1, 1):
            for z in (-1, 1):
                out = 4.4 if (x, yy, z) != (1, 1, -1) else 6.8      # one has come off
                n += 1
                with m.push((x * out, yy * out, z * out), (0, 0, 0) if out < 5 else (12, 20, 9)):
                    m.box((7.6, 7.6, 7.6), (0, 0, 0), (OBS, OBS_M, PLUM, OBS_L)[(x + yy * 2 + z * 4 + 7) // 2 % 4], bev=.8)
                    sign(m, (0, 0, z * 3.85), 4.6, n, VIO)
                    sign(m, (x * 3.85, 0, 0), 4.6, n + 1, VIO, (0, 90, 0))
for i in range(6):                                  # its small ones circle around it
    a = i * 60 + 12
    brick(m, (2.2, 2.2, 2.2), polar(a, 14.4, 21 + math.sin(math.radians(a)) * 5), (LILAC, OBS_L)[i % 2], (i * 31, a, 20), bev=.3)

m = Model("shadow_whale", 34, ground=False, reach=10)   # swims through the air with a tower on its back
with m.push((0, 20, 0), (-6, 0, 0)):
    hull(m, [(-18, .6, 3.4, 2.8), (-15.6, .6, 6.8, 5.4), (-8, .8, 8.2, 6.8), (1, 1, 7.2, 6.2), (9, 1.8, 4.6, 4), (16, 3.6, 2.2, 1.9), (20, 5.2, 1.1, .9)], OBS_M)
    hull(m, [(-17.6, -2.4, 3.6, 2.2), (-15, -2.9, 6.5, 3.6), (-8, -3.2, 7.3, 4.2), (0, -2.6, 6, 3.7), (7, -.9, 3.6, 2.4)], PALE)
    for i in range(4):                              # furrows that glow
        slab(m, (.5, .8, 11), ((i - 1.5) * 2.5, -7.2 + abs(i - 1.5) * .45, -7), VIO, (-1, 0, (i - 1.5) * 12))
    for s in (-1, 1):
        m.drum(1.5, .8, (s * 7.5, .9, -12.2), IVORY, (0, 0, -s * 90), sides=6, top=.8, bev=0)
        m.drum(.9, .6, (s * 7.9, .9, -12.5), INK, (0, 0, -s * 90), sides=6, bev=0)
        slab(m, (.5, .5, .5), (s * 8.3, 1.3, -12.8), TEAL)
        slab(m, (1, .9, 3.8), (s * 7.5, 2.9, -12.2), OBS_L, (0, s * 8, -s * 10))
        m.spike((s * 6, -2.4, -6), (s * 19, -6, 1), 5.6, 1.1, OBS, belly=.35, foot=.7, roll=90)
        m.spike((0, 5, 18.6), (s * 9.4, 8, 25), 4.6, 1, OBS, belly=.4, foot=.7, roll=90 - s * 20)
        for k in range(3):                          # stars on its skin
            m.gem((.5, 1, 1), (s * (7.7 - k * .9), 2.6 - k * 1.5, -5 + k * 4.4), TEAL, sides=4)
    for i, (z, h, w) in enumerate(((-9, 3.6, 2.4), (3, 5, 2.8), (7, 3.8, 2.2), (11, 2.6, 1.6))):
        shard(m, (i % 2 * 1.6 - .8, 5.2 - i * .5, z), (i % 2 * 3 - 1.5, 7 + h - i * .5, z + 2), w, (PLUM, LILAC)[i % 2], sides=4)
    with m.push((0, 7, -3.4), (6, 0, 3)):           # someone lives up there
        brick(m, (5, 1.6, 5), (0, .2, 0), OBS_L, bev=.3)
        brick(m, (3.8, 6, 3.8), (0, 3.6, 0), OBS, bev=.35, top=.88)
        m.spike((0, 6.4, 0), (.8, 13, 0), 6.4, color=WINE, belly=.06, foot=.9, roll=45)
        m.plate([(-.7, 0), (.7, 0), (.7, 1.6), (0, 2.4), (-.7, 1.6)], .5, (0, 3, -1.85), VIO)
for i, (x, y, z) in enumerate(((11, 2, -7), (13.4, 6.4, -1), (12.6, 11, 5), (10.4, 16, 10), (8, 20.6, 14))):
    m.drum(2.8, 1.2, (x, y, z), (LILAC, OBS_L)[i % 2], (0, i * 20, 0), sides=6, top=.95, bev=0)
    m.spike((x, y - .5, z), (x + .3, y - 3.8, z), 4, color=OBS, sides=5, belly=.05, foot=1)

m = Model("shadow_hourglass", 35, reach=9)          # 42 high: its sand runs upwards
for s, y in ((1, 0), (-1, 42)):
    with m.push((0, y, 0), (0, 0, 0 if s > 0 else 180)):
        m.drum(9.6, 2.2, (0, 1, 0), OBS, sides=6, top=.94, bev=.5)
        m.drum(7.8, 1.6, (0, 2.9, 0), OBS_L, (0, 30, 0), sides=6, top=.92, bev=.3)
        torus(m, 6.9, 6, .5, VIO, (0, 3.6, 0), sides=6)
for i in range(3):                                  # thorns hold it, each in two pieces
    a = i * 120
    for s, y in ((1, 0), (-1, 42)):
        m.chain((OBS_M, LILAC)[s < 0], [(*polar(a, 8, y + s * 2.4), 2.4), (*polar(a + 12, 9.4, y + s * 11), 2), (*polar(a + 26, 7.2, y + s * 20), 0)], edges=False)
    slab(m, (2.6, 1, 2.6), polar(a + 20, 8.9, 21), VIO, (20, a, 0))
m.drum(5.9, 2.4, (0, 4.8, 0), SKIN_L, sides=8, top=.7, bev=0)
m.spike((0, 5.8, 0), (0, 13, 0), 7.4, color=SKIN, sides=8, belly=.05, foot=1)
m.drum(4.8, 5, (0, 35.6, 0), SKIN_L, (180, 0, 0), sides=8, top=.7, bev=0)
m.spike((0, 33.4, 0), (0, 24, 0), 6.4, color=SKIN, sides=8, belly=.05, foot=1)
m.drum(.5, 15, (0, 19, 0), MAG, sides=5, bev=0)
torus(m, 2.7, 1.4, 1.8, GOLD, (0, 21, 0), sides=8)
for i in range(5):                                  # grains on their way
    m.gem((1, 1.2, 1), polar(i * 75, 1.5 + i % 2 * .8, 13 + i * 3.4 + (3 if i > 1 else 0)), MAG, sides=4)
for s, y in ((1, 42), (-1, 0)):
    m.spike((0, y - s * 1, 0), (0, y + s * 6, 0), 6, color=OBS_L, sides=6, belly=.1, foot=1) if s > 0 else None

# ---------------------------------------------------------------- citadel

def tower(name, seed, H, glow, style):
    """40 wide and H high without its roof. Its parts are the same as in ShadowCitadel."""
    m = Model(name, seed, reach=20)
    low = H * .56
    rest = H - low
    brick(m, (46, 12, 40), (0, 2, 0), OBS_L, bev=3, top=.92)
    brick(m, (40, low + 4, 34.4), (0, low / 2 - 2, 0), OBS, bev=3.4, top=.94)
    for s in (-1, 1):                               # fins
        m.plate([(0, -4), (s * 9, -4), (s * 5, low * .5), (0, low * .84)], 9, (s * 18, 0, 0), OBS_M, bev=1.6)
        m.plate([(-2.6, 0), (2.6, 0), (2.6, low * .2), (0, low * .28), (-2.6, low * .2)], 1.6, (s * 8.4, low * .52, -16.9), glow)
    m.plate([(-5, -4), (5, -4), (3.6, low * .8), (-3.6, low * .8)], 5, (0, 0, -18), OBS_M, bev=1.4)
    slab(m, (28, 8, 24), (0, low + 2, 0), glow)     # light between the two halves
    brick(m, (45, 4, 39), (0, low - 1.6, 0), LILAC, bev=1.2)
    with m.push((1.4, low + 5, 0), (0, 5, -2)):
        brick(m, (31, rest - 5, 31), (0, rest / 2 - 2.5, 0), OBS_M, bev=3, top=.92)
        m.plate([(-3.8, 0), (3.8, 0), (3.8, rest * .3), (0, rest * .42), (-3.8, rest * .3)], 1.8, (0, rest * .3, -15), glow)
        brick(m, (36, 3.4, 36), (0, rest - 6, 0), OBS_L, bev=1)
        top = rest - 4.6
        if style == 1:                              # split roof, like a beak
            m.spike((-7, top, 0), (-15, top + H * .44, 0), 22, 34, OBS, belly=.05, foot=1, roll=45)
            m.spike((8, top, 0), (17, top + H * .32, 0), 18, 32, PLUM, belly=.05, foot=1, roll=45)
        elif style == 2:                            # the tip has come off and floats
            m.drum(23, H * .15, (0, top + H * .075, 0), PLUM, (0, 45, 0), sides=4, top=.55, bev=0)
            m.drum(9, 4, (0, top + H * .155, 0), glow, (0, 45, 0), sides=4, bev=0)
            m.spike((1, top + H * .19, 0), (4, top + H * .44, 0), 20, color=OBS, belly=.1, foot=.8, roll=45)
        else:                                       # needle in a broken crown
            m.spike((0, top, 0), (0, top + H * .43, 0), 30, color=OBS, belly=.06, foot=1, sides=6)
            for i in range(7):
                if i != 2:
                    slab(m, (13, 5, 4), polar(i * 360 / 7, 21, top + H * .17), LILAC if i % 2 else OBS_L, (8, -i * 360 / 7, 0))
        with m.push((-27, rest * .45, -6), (4, 12, -7)):    # a turret that has come off
            m.drum(6.4, 15, (0, 0, 0), OBS, sides=6, bev=0)
            m.drum(7.8, 2.4, (0, 8, 0), LILAC, sides=6, bev=0)
            m.spike((0, 9, 0), (1, 24, 0), 14, color=PLUM, sides=6, belly=.05, foot=1)
            m.spike((0, -7.4, 0), (0, -17, 0), 11, color=OBS_L, sides=6, belly=.05, foot=1)
            slab(m, (3, 6, 2), (0, 0, -5.2), glow)
        for s in (-1, 1):
            m.chain(OBS_L, [(s * 15, top - 3, -8, 6), (s * 21, top + 7, -11, 5), (s * 19, top + 21, -12, 0)], edges=False)


tower("shadow_tower1", 51, 80, MAG, 1)
tower("shadow_tower2", 52, 140, VIO, 2)
tower("shadow_tower3", 53, 200, AMB, 3)

m = Model("shadow_keep", 54, reach=24)              # 150 x 117 x 60, stands behind the gate
brick(m, (150, 62, 60), (0, 27, 0), OBS, bev=4, top=.97)
brick(m, (142, 52, 56), (0, 86, 0), OBS_M, bev=4)
brick(m, (156, 5, 66), (0, 59, 0), OBS_L, bev=1.5)
brick(m, (156, 5, 66), (0, 114, 0), OBS_L, bev=1.5)
for i in range(-4, 5):
    m.spike((i * 17, 114, -29), (i * 18.4, 132 + (i % 2) * 9, -32), 9, color=(OBS_L, LILAC)[i % 2], belly=.3, foot=1)
for s in (-1, 1):
    for k in range(2):
        x = s * (50 + k * 18)
        m.plate([(-4.4, 0), (4.4, 0), (4.4, 24), (0, 33), (-4.4, 24)], 2, (x, 70, -28.4), VIO)
        slab(m, (1.2, 33, 2), (x, 86, -29.2), OBS)
        m.plate([(-5, -4), (5, -4), (3.4, 56), (-3.4, 56)], 9, (x - s * 9, 0, -31), OBS_L, bev=2)
    m.chain(OBS_L, [(s * 74, 20, -26, 15), (s * 84, 60, -36, 12), (s * 82, 104, -46, 9), (s * 70, 138, -52, 0)], OBS, edges=False)

m = Model("shadow_gate", 55, ground=False, reach=16)    # ring of stones, its opening has the radius 58
for i in range(1, 21):
    lost = i in (17, 18)
    with m.push((0, 0, 0), (0, 0, i * 18)), m.push((0, 58 + (26 if lost else 8), -8 if lost else 0), (0, 0, 28 if lost else 0)):
        brick(m, (20.4, 16 + i % 3 * 1.4, 20 + i % 2 * 4), (0, 0, 0), (OBS, OBS_L, OBS_M)[i % 3], bev=2, wild=.02)
        if i % 2 == 0:
            sign(m, (0, 0, -12 + i % 2), 12, i // 2, MAG, deep=5)
        elif not lost:
            slab(m, (3, 12, 17), (10.4, 0, 0), VIO)
            slab(m, (3, 12, 17), (-10.4, 0, 0), VIO)
            slab(m, (11, 3, 27), (0, 4.6, 0), LILAC)
        if (i <= 5 or i >= 15) and not lost and i % 2:
            hh = 34 - min(i, 20 - i) * 2
            m.chain(OBS, [(0, 6, 0, 13), (0, 6 + hh * .5, -3, 9), (0, 8 + hh, -10, 0)], OBS_L, edges=False)
with m.push((0, 75, -11)):                          # the eye of the citadel in the keystone
    watcher(m, (0, 0, 0), 9.5, AMB, lid=LILAC)
m = Model("shadow_steps", 56, reach=8)              # broad steps in front of it, they rise towards -z
for i in range(4):
    w = 96 - i * 11
    with m.push((0, i * 3 + .4, -i * 8), (0, (i % 2 - .5) * 1.7, 0)):
        for k in range(3):
            part = w / 3
            brick(m, (part - .5, 3, 12 - (k == 1) * .6), ((k - 1) * part, 0, 0), (OBS_L, LILAC, OBS_M)[(i + k) % 3], bev=.35)
        slab(m, (w * .7, .6, .6), (0, .3, 6), VIO)

m = Model("shadow_guardian", 57, reach=14)          # 70 high, leans on a sword of light
brick(m, (24, 12, 24), (0, 6, 0), OBS_L, bev=1.8, top=.9)
m.plate([(-6, 12), (6, 12), (11, 34), (9, 44), (-9, 44), (-11, 34)], 13, (0, 0, 0), OBS, bev=2)
for k in range(3):                                  # robe of splinters
    m.spike(((k - 1) * 7, 34, -5), ((k - 1) * 9, 10, -11 + abs(k - 1) * 3), 8, 3, (OBS_M, PLUM, OBS_M)[k], belly=.5, sides=4)
m.gem((8, 9, 3), (0, 35, -7), OBS_L, sides=6, flat=.3)
for x in (-1, 1):
    with m.push((x * 14, 42, 0), (0, 0, -x * 16)):
        brick(m, (13, 8, 16), (0, 0, 0), LILAC, bev=1.8, top=.8)
        m.spike((x * 2, 3, 0), (x * 7, 15, 2), 5, color=OBS, belly=.1)
    m.beam((x * 15, 40, -2), (x * 12.4, 25, -7), 6.4, color=OBS_M, edges=False, bev=1)
    m.beam((x * 12.6, 27, -6), (x * 2.6, 35, -14), 5.4, color=OBS_L, end=.8, edges=False, bev=.8)
    m.chain(LILAC, [(x * 4, 55, 0, 4.4), (x * 10, 60, 0, 3.6), (x * 9, 72, -2, 0)], edges=False)
    m.plate([(-1.8, -.6), (1.8, -.9), (1.7, .5), (-1.6, 1)][::x], 1, (x * 2.7, 51, -8.2), AMB, (0, 0, x * 10))
brick(m, (11, 13, 12), (0, 50, -2), OBS, bev=2.2, top=.86)
m.plate([(-4, 47), (0, 42), (4, 47), (0, 49.6)], 2, (0, 0, -7.6), OBS_L, bev=.5)
m.spike((0, 33, -14), (0, 1, -14), 4.6, 1.8, MAG, belly=.2, foot=.8)
brick(m, (14, 2.8, 3.2), (0, 36, -14), GOLD, bev=.7)
slab(m, (2.4, 8, 2.4), (0, 40, -14), OBS_L)
m.gem((4, 4, 4), (0, 45.4, -14), MAG, sides=5)

m = Model("shadow_moon", 58, ground=False, ao=.6, reach=20)   # radius 62, a third of it has burst off
lat = [(-1, .1), (-.8, .62), (-.35, .95), (.35, .95), (.8, .62), (1, .1)]
n = 10
for i in range(n):
    off = i in (2, 3)
    a = i * 36 + 18
    with m.push((0, 0, 0), (0, -a, 0)), m.push((0, 0, -26) if off else (0, 0, 0), (0, 0, 8 if i == 2 else -6) if off else (0, 0, 0)):
        t = math.tan(math.pi / n) * 1.001
        rows = [[(-62 * k * t, 62 * y, -62 * k), (0, 62 * y, -.5), (62 * k * t, 62 * y, -62 * k)] for y, k in lat]
        if off:
            rows = rows[1:4] if i == 2 else rows[2:5]
        m.loft(rows, PALE, 1 - (i % 3) * .03)
        for x, y, r in ({0: [(10, -12, 7)], 9: [(-8, 13, 6), (9, -14, 4)], 8: [(2, 2, 11)], 1: [(-7, 12, 8)], 7: [(0, -8, 7)]}).get(i, []):
            m.drum(r, 2, (x, y, -59.2), LILAC, (-90, 0, 0), sides=7, top=.84, bev=0)
        pts = {0: [(-19, 21), (-6, 9), (-10, -3), (2, -21)], 9: [(19, 21), (4, 4), (8, -6)], 1: [(-19, -4), (0, 3), (19, -8)]}.get(i, [])
        for k in range(len(pts) - 1):               # cracks that glow
            (x, y), (x2, y2) = pts[k], pts[k + 1]
            slab(m, (3.2 - k * .7, math.hypot(x2 - x, y2 - y) + 2, 1.4 + k * .1), ((x + x2) / 2, (y + y2) / 2, -59), MAG, (0, 0, math.degrees(math.atan2(y2 - y, x2 - x)) - 90))
m.gem((58, 92, 58), (0, 0, 0), MAG, sides=8, flat=.3)
for i in range(6):
    w = math.radians(-36 + i * 17)
    b = (19, 11, 15, 8, 13, 7)[i]
    m.gem((b * 1.4, b, b), (math.cos(w) * (84 + i % 3 * 12), math.sin(w) * 88, -10 + i * 6), (PALE, LILAC)[i % 2], (i * 50, i * 30, 20), sides=5)

# ---------------------------------------------------------------- what came when the planet grew

m = Model("shadow_throne", 91, reach=10)            # radius 13, 46 high: the seat of a king whom nobody has seen
for k, (w, h) in enumerate(((23, 2.4), (18, 2.2), (13.6, 2))):
    brick(m, (w, h, w - 1 - k), (0, (1.2, 3.4, 5.4)[k], k * .8), (OBS, OBS_M, OBS_L)[k], (0, (k - 1) * 3, 0), bev=.45)
slab(m, (8, .5, .5), (0, 3.4, -7.9), VIO, (0, 0, 0))
brick(m, (10, 5, 8.4), (0, 8.6, 1.4), OBS, bev=.6)
brick(m, (7.4, 1.6, 7), (0, 11.5, .4), WINE, bev=.5)
m.plate([(-4.6, 0), (4.6, 0), (6, 15), (3.4, 20), (-3.4, 20), (-6, 15)], 2.4, (0, 10.4, 5), OBS_M, (-5, 0, 0), bev=.5)
m.plate([(-3, 0), (3, 0), (3.8, 11), (0, 15), (-3.8, 11)], .8, (0, 13, 3.6), WINE, (-5, 0, 0))
for k, (x, h, c) in enumerate(((-7.6, 30, OBS_L), (-4.2, 36, OBS), (0, 41, PLUM), (4.2, 37, OBS), (7.6, 28, OBS_L))):
    shard(m, (x * .8, 7, 6.6 + k % 2 * .7), (x * 1.5, h, 9 + k % 2), 4.4, c, sides=4, roll=k * 30)
for s in (-1, 1):
    brick(m, (2.2, 2.2, 8.6), (s * 5.6, 14.4, .6), LILAC, bev=.5)
    brick(m, (1.8, 4, 2), (s * 5.6, 11.6, -2.2), OBS_L, bev=.3)
    m.gem((2.6, 2.8, 2.6), (s * 5.6, 16.6, -2.6), MAG, sides=5)
    m.spike((s * 9, 2, -7), (s * 10.4, 11, -8.6), 2.6, color=OBS_L, sides=4, belly=.4)
watcher(m, (0, 30.6, 5.4), 2.4, AMB, lid=LILAC)
with m.push((0, 22.4, -.6), (9, 0, 7)):             # the crown waits over the seat
    m.ring(2.8, 1.1, 1.2, (0, 0, 0), GOLD, sides=6)
    for i in range(6):
        m.spike(polar(i * 60, 2.9, .4), polar(i * 60, 3.5, 3.6 - i % 2 * 1.2), 1, color=GOLD, sides=3)

m = Model("shadow_orrery", 92, reach=10)            # radius 12, 50 high: shows the sky of a world that is gone
m.drum(11, 2.4, (0, 1.2, 0), OBS, sides=8, top=.92, bev=.4)
m.drum(8, 2, (0, 3.3, 0), OBS_L, (0, 20, 0), sides=8, top=.9, bev=.3)
for i in range(3):
    with m.push((0, 0, 0), (0, i * 120 + 60, 0)):
        m.chain(OBS_M, [(0, 3, -7.4, 3), (0, 10, -5.6, 2.4), (0, 16, -1, 1.4)], edges=False)
        sign(m, (0, 3.3, -7.9), 1.9, i, VIO, deep=.9)
m.drum(1.7, 15, (0, 11, 0), IRON, sides=6, top=.7, bev=0)
with m.push((0, 29, 0), (14, 20, 10)):
    for k, (r, a) in enumerate(((16, 12), (12, -30), (8.6, 48))):
        m.ring(r, 1.3, 1.5, (0, 0, 0), (GOLD, LILAC, GOLD)[k], (a, k * 50, k * 24), sides=(11, 9, 8)[k], start=k * 40, end=k * 40 + (300, 330, 360)[k], bev=0)
        with m.push((0, 0, 0), (a, k * 50, k * 24)):
            at = polar(k * 40 + 60 + k * 70, r)
            m.gem((4.6 - k * .7,) * 3, at, (TEAL_D, PLUM, IVORY)[k], (20, k * 30, 10), sides=6)
            if k == 0:
                torus(m, 3.9, 2.8, .3, PALE, at, (24, 0, 12), sides=8)
    m.gem((8.4, 8.4, 8.4), (0, 0, 0), INK, sides=8)  # its sun has gone out, only the rim still burns
    torus(m, 5.4, 4.1, .8, MAG, (0, 0, 0), (78, 0, 0), sides=10)
    for i in range(5):
        w = i * 72 + 10
        with m.push((0, 0, 0), (78, 0, 0)):
            m.spike(polar(w, 5.2), polar(w + 9, 7.4), 1.2, color=MAG, sides=3)
m.spike((0, 18, 0), (1.6, 27, 1), 2, color=IRON_L, sides=5, belly=.4)

m = Model("shadow_moth", 93, reach=10)              # radius 11, 38 high: a moth drinks light from a crystal
for k, (a, r, h, w) in enumerate(((0, 0, 22, 9), (70, 5, 13, 6), (160, 6, 10, 5), (230, 5.4, 15, 6), (310, 6, 9, 5))):
    shard(m, polar(a, r, -1), polar(a, r * 1.5 + .6, h), w, (OBS_L, OBS, PLUM, OBS_M, LILAC)[k], roll=k * 37)
m.gem((4, 5, 4), (0, 22.4, -3.4), TEAL, sides=5)
with m.push((0, 25, 0), (-38, 0, 0)):
    hull(m, [(-5.4, .4, .9, .9), (-3.4, .8, 2.3, 2.2), (-.6, .6, 2.6, 2.5), (1.4, .2, 1.7, 1.7)], LILAC, sides=6)
    hull(m, [(.8, .1, 1.8, 1.7), (4, -.2, 2.4, 2.2), (9, -1, 1.5, 1.4), (12, -1.6, .2, .2)], PLUM, sides=6)
    for z in (4.2, 7.2):
        torus(m, 2.62 - (z - 4.2) * .14, 1.5, .8, PALE, (0, -.3 - (z - 4) * .15, z), (90, 0, 0), sides=6)
    for s in (-1, 1):
        m.gem((1.7, 1.9, 1.5), (s * 1.5, 1.5, -4.4), AMB, sides=5)
        m.chain(IVORY, [(s * .7, 2, -4.6, .5), (s * 2.4, 4.4, -6.4, .45), (s * 5, 5.2, -6.6, 0)], edges=False)
        for k in range(3):
            stick(m, (s * 1.6, -.9, -3 + k * 1.6), (s * (3.4 + k * .5), -4.4, -3.6 + k * 2), .6, OBS)
        with m.push((s * 1.8, 1.9, -1.4), (0, 0, s * 20)):  # wings: a large one, a small one, each with an eye
            far = [(0, -1.4), (s * 7, -7), (s * 16, -7.6), (s * 17.4, -3), (s * 13, 3.4), (s * 4, 3.4), (0, 1.4)]
            near = [(0, 0), (s * 5, 1), (s * 12, 2.6), (s * 11.6, 8), (s * 7, 12.4), (s * 3.6, 9)]
            m.plate([(x, -z) for x, z in far], .8, (0, .5, 0), SKIN, (-90, 0, 0), bev=.25)
            m.plate([(x, -z) for x, z in near], .7, (0, -.5, .4), WINE, (-90, 0, 0), bev=.2)
            m.plate([(x * .8 + s * 2, -z * .8) for x, z in far[1:5]], .4, (0, 1, .1), SKIN_L, (-90, 0, 0))
            m.drum(2.3, .5, (s * 11.4, 1.35, -3), PALE, sides=7, bev=0)
            m.drum(1.3, .5, (s * 11.4, 1.6, -3), TEAL, sides=6, bev=0)
            m.drum(1.6, .5, (s * 7.6, -.02, 6.8), PALE, sides=6, bev=0)
            m.drum(.9, .5, (s * 7.6, .2, 6.8), INK, sides=5, bev=0)

from flicker import settle
settle()
