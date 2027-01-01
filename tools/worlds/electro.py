"""The electric planet: circuit boards, coils, cables and capacitors, robots, a neon city far away."""
from kit import *

STEEL, IRON, DARK, NIGHT, CHROME, WHITE = "8294d2", "5a69ac", "3c4682", "262d58", "c4d0ee", "eef2ff"
COPPER, BRASS, RED, YELLOW, PURPLE = "e48c50", "f0c45c", "e04a5c", "ffcc40", "8258d4"
BOARD, GREEN = "1c7c74", "14585c"
ARC, VIOLET, PINK, LIME, AMBER = "90e8ff*", "c8a4ff*", "ff9ee4*", "b8ffa0*", "ffdc8c*"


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
        super().drum(radius, high, at, color, rot, bev=0 if bev is None and (radius < 2 or high < .9) else bev, **how)

    def gem(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), sides=8, flat=.55, **how):
        if max(size) > 3.2:
            return super().gem(size, at, color, rot, sides, flat, **how)
        with s.push(at, rot):
            s.loft([[(math.cos(-i / sides * math.tau) * size[0] / 2 * k, y * size[1] / 2, math.sin(-i / sides * math.tau) * size[2] / 2 * k)
                     for i in range(sides)] for y, k in ((-1, flat), (0, 1), (1, flat))], color)


def tube(m, color, points, sides=5):
    """Cable or bent pipe in one piece: [(x, y, z, thickness), ...]; thin at the end: a tip."""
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
            k = p[3] * (.56 if sides > 4 else .68)
            rings.append([at[i] + q @ V((math.cos(-(j + .5) / sides * math.tau) * k, 0, math.sin(-(j + .5) / sides * math.tau) * k)) for j in range(sides)])
    m.loft(rings, color)


def pole(m, a, b, wide, color, sides=4):
    tube(m, color, [tuple(a) + (wide,), tuple(b) + (wide * .95,)], sides)


def bolt(m, at, size, color, rot=(0, 0, 0), deep=.25):
    """Sign of lightning, looks along -z; two flat pieces."""
    with m.push(at, rot, size):
        m.plate([(.25, 1), (-.55, -.12), (.12, -.12), (.5, 1)], deep, color=color)
        m.plate([(-.12, .14), (.55, .14), (-.35, -1)], deep * .9, color=color)


def chip(m, size, at, rot=(0, 0, 0), legs=3, mark=None):
    """Microchip on gold legs; size: wide, high, deep."""
    w, h, d = size
    with m.push(at, rot):
        m.box((w, h, d), (0, h * .5 + h * .2, 0), NIGHT, edges=False, bev=h * .2)
        for i in range(legs):
            z = (i - (legs - 1) / 2) * d / legs
            m.box((w * 1.3, h * .3, d / legs * .45), (0, h * .28, z), BRASS, edges=False)
        if mark:
            m.box((w * .4, .12, d * .4), (0, h * 1.22, 0), mark, edges=False)


def can(m, r, h, at, color, band=CHROME, glow=None, rot=(0, 0, 0), sides=8, cross=True):
    """Capacitor: coloured sleeve, bright cap with a cross."""
    with m.push(at, rot):
        m.drum(r, h * .86, (0, h * .43, 0), color, sides=sides, bev=0)
        m.drum(r * .94, h * .14, (0, h * .93, 0), band, sides=sides, bev=r * .2)
        if cross:
            m.box((r * 1.1, .2, r * .22), (0, h + .02, 0), IRON, (0, 25, 0), edges=False)
            m.box((r * .22, .22, r * 1.1), (0, h + .02, 0), IRON, (0, 25, 0), edges=False)
        if glow:
            m.drum(r * 1.05, h * .09, (0, h * .62, 0), glow, sides=sides)


def nut(m, r, h, at, color=BRASS, rot=(0, 0, 0)):
    m.drum(r, h, at, color, rot, sides=6, bev=0)


# ---- the walls are machines: plates, boards, fans and racks
def works(m, r):
    n = m.name[-1]
    if n == "1":                                    # circuit board as high as a house
        m.box((15, 19, 2.2), (-3, 12, -5), BOARD, (2, 0, 0), edges=False, bev=.5)
        with m.push((-3, 12, -6.3), (-88, 0, 0)):    # from here y looks out of the board
            chip(m, (5.6, 1, 5.6), (-1, 0, 1), legs=4, mark=ARC)
            chip(m, (2.4, .7, 3.6), (4.6, 0, -5), legs=3)
            for i in range(3):
                can(m, .95, 3.2 + i % 2, (-5.2 + i * 2.5, -.2, -6.6), [PURPLE, COPPER, RED][i], sides=7, cross=False)
            for x, z, w, d in ((4.6, 2, .5, 8), (-5.6, 1, .5, 9), (1.6, 6, 7, .5), (-3, 7.6, 6, .5)):
                m.box((w, .3, d), (x, .05, z), BRASS, edges=False)
        for x in (-9.4, 3.4):
            for y in (3.8, 20.2):
                nut(m, .7, .8, (x, y, -6.2 + (y - 12) * .035), CHROME, (-90, 0, 0))
        tube(m, NIGHT, [(6, 27, -4, 1.3), (8.4, 22, -6.4, 1.3), (9.6, 12, -5.6, 1.3), (7, 4, -5.4, 1.3), (4, 3.4, -5.2, 1.3)])
    elif n == "2":                                  # a large fan behind bars
        with m.push((1, 15, -4.6), (-90, 0, 0)):
            m.ring(7.4, 1.8, 3.4, (0, .6, 0), STEEL, sides=10, color2=IRON, bev=.4)
            m.drum(6.8, .6, (0, 0, 0), NIGHT, sides=10)
            for i in range(5):
                m.box((2.6, .5, 5.4), polar(i * 72, 3.6, 1), CHROME, (0, -i * 72, 24), edges=False)
            m.drum(1.6, 1.8, (0, 1.4, 0), COPPER, sides=8)
            m.drum(.9, .3, (0, 2.4, 0), ARC, sides=6)
            for k in (-1, 1):
                m.box((15, .4, .5), (0, 2.2, k * 3.4), BRASS, edges=False)
        tube(m, COPPER, [(-10.6, -1, -4, 2.2), (-10.6, 14, -4.6, 2.2), (-9, 19, -4.6, 2.2), (-9, 30, -4, 2.2)], 6)
        for y in (6, 24):
            nut(m, 1.9, 1.4, (-10.6 if y < 9 else -9, y, -4.5), BRASS)
        m.box((6, 3.4, 1), (9.6, 4.4, -5), YELLOW, edges=False, bev=.25)
        bolt(m, (9.6, 4.4, -5.7), 1.3, NIGHT)
    else:                                           # rack of computers, one of them has a face
        m.box((16, 24, 2.4), (2, 11.6, -4.6), NIGHT, edges=False, bev=.5)
        for i in range(5):
            y = 2.6 + i * 4.5
            if i == 3:
                continue
            m.box((14, 3.6, 1.6), (2, y, -5.8), [STEEL, IRON][i % 2], edges=False, bev=.3)
            for k in range(3):
                m.box((.9, .9, .4), (6.9 - k * 1.5, y, -6.7), [LIME, LIME, PINK][(i + k) % 3], edges=False)
            m.box((5, .5, .4), (-1.6, y + .5, -6.7), DARK, edges=False)
            m.box((5, .5, .4), (-1.6, y - .5, -6.7), DARK, edges=False)
        m.box((14, 4, 1.8), (2, 16.1, -5.8), DARK, edges=False, bev=.4)
        for s in (-1, 1):
            m.box((1.4, 2, .4), (2 + s * 2.6, 16.5, -6.8), LIME, edges=False)
        m.box((3, .5, .4), (2, 14.9, -6.8), LIME, edges=False)
        for x, c in ((-8, COPPER), (-10, PURPLE), (-12, NIGHT)):
            tube(m, c, [(x, 29, -5, 1.1), (x - .6, 20, -6.4, 1.1), (x + .8, 10, -6, 1.1), (x, -1, -5, 1.1)], 4)


for i in range(3):
    cliff("electro_cliff%d" % (i + 1), (13, 25, 37)[i], [IRON, STEEL, "4a589a", PURPLE], DARK, None, works,
          chunk=(7, 10.5), high=(9, 15), wild=.012)
m = step("electro_step", 7, [IRON, DARK, STEEL], STEEL, ARC, stones=12, wild=0)
for i in range(6):
    nut(m, .8, .3, polar(i * 60 + 15, 12.6, 1.25), BRASS)
patch("electro_patch1", 25, 8)
patch("electro_patch2", 29, 8)

# ---- what lies around
m = Model("electro_board", 3)                       # old circuit board in the ground, 11 x 11
m.box((11, .3, 11), (0, .08, 0), BOARD, edges=False)
m.box((3.4, .5, 3.4), (-1.4, .3, 1), NIGHT, edges=False)
for x, z, w, d in ((2.6, 1, 4.4, .35), (4.6, -1.8, .35, 5.8), (-1.4, -2.6, .35, 3.6), (-4.4, 1, 2.4, .35), (1.6, -4.4, 6, .35), (-1.4, 4, .35, 2.4)):
    m.box((w, .2, d), (x, .2, z), BRASS, edges=False)

m = Model("electro_boulder", 5)                     # pressed scrap, about 6 wide
m.box((5.4, 4.2, 4.8), (0, 1.9, 0), DARK, (0, 12, 4), wild=.05, edges=False, bev=.7)
m.box((3, 2.6, 3), (2.6, 1, -1.5), IRON, (10, 40, 6), wild=.05, edges=False, bev=.4)
m.drum(1.7, .9, (-.9, 2.4, -2.5), COPPER, (-90, 12, 0), sides=8)
m.drum(.7, 1.1, (-.9, 2.4, -2.6), NIGHT, (-90, 12, 0), sides=6)
tube(m, PURPLE, [(1.4, 3.6, -1, .6), (1, 5, -1.8, .6), (-.6, 4.9, -2.4, .6), (-2.4, 3.6, -2.2, .6), (-3, .4, -2.4, .6)], 4)
m.box((2.6, .5, 2), (.2, 4.2, .8), BOARD, (0, 30, 6), edges=False)

m = Model("electro_crystal", 7)                     # charged quartz in a copper clamp, up to 9 high
for i, (w, h) in enumerate(((0, 9), (60, 5), (135, 6.4), (215, 4.2), (290, 5.6))):
    d = 1 if i else 0
    m.crystal(polar(w, d, -.2), polar(w, d + h * (.4 if i else .04), h), 1 + h * .13, [ARC, PURPLE, "8fa8ff", VIOLET, "a88cf4"][i], sides=5)
m.ring(1.9, .8, .9, (0, .9, 0), COPPER, sides=7)
m.drum(2.7, .6, (0, .2, 0), DARK, sides=7)
tube(m, NIGHT, [(1.8, .8, 1, .5), (3.4, .9, 1.6, .5), (4.6, .1, .8, .5)], 4)

m = Model("electro_rod", 9)                         # lightning rod, 13 high
m.drum(1.7, .8, (0, .35, 0), IRON, sides=6)
pole(m, (0, .5, 0), (0, 12, 0), .55, COPPER)
for k in range(3):
    m.drum(1 - k * .12, .5, (0, 3.2 + k * 3.2, 0), WHITE, sides=6, top=.6)
for k in range(3):
    pole(m, (0, 11, 0), polar(k * 120, 1.5, 12.8), .25, BRASS)
m.gem((1.7, 1.7, 1.7), (0, 13, 0), VIOLET, sides=6)

m = Model("electro_generator", 11)                  # three tubes of plasma, 10 wide
m.box((10.4, 1.4, 5.6), (0, .6, 0), DARK, edges=False, bev=.3)
m.box((9.6, 1.4, 4.6), (0, 1.8, 0), STEEL, edges=False, bev=.3)
for k in range(4):
    m.box((1, .7, .3), (-3.6 + k * 2.4, .7, -2.85), YELLOW, (0, 0, 30), edges=False)
for i in (-1, 0, 1):
    m.drum(1.25, .7, (i * 3.1, 2.8, 0), BRASS, sides=6)
    m.drum(.62, 3.8, (i * 3.1, 5, 0), VIOLET if i == 0 else ARC, sides=6)
    for w in (45, 135, 225, 315):
        x, _, z = polar(w, 1)
        m.box((.25, 4, .25), (i * 3.1 + x, 5, z), CHROME, edges=False)
    m.drum(1.3, .9, (i * 3.1, 7.3, 0), IRON, sides=6, top=.7)
tube(m, COPPER, [(-3.1, 7.4, 0, .8), (-2.6, 8.7, 0, .8), (2.6, 8.7, 0, .8), (3.1, 7.4, 0, .8)])
m.box((1.5, 2.4, 1), (4.9, 3.4, -1.6), RED, edges=False, bev=.2)

m = Model("electro_column", 13)                     # stack of insulators around plasma, 25 high
m.drum(5, 1.5, (0, .6, 0), DARK, sides=8)
for i in range(8):
    if i % 2:
        m.box((1.5, .9, .5), polar(i * 45 + 22, 4.66, .8), YELLOW, (0, -i * 45 - 22, 0), edges=False)
m.drum(2.3, 21, (0, 11.4, 0), ARC, sides=6)
for i in range(4):
    r, y = 3.7 - i * .3, 3.6 + i * 5.2
    m.drum(r, 1.9, (0, y - .9, 0), [STEEL, COPPER][i % 2], sides=8, top=1.12, bev=0)
    m.drum(r * 1.12, 1.9, (0, y + .95, 0), [STEEL, COPPER][i % 2], sides=8, top=.8, bev=0)
for s in (-1, 1):
    tube(m, NIGHT, [(s * 4.4, 1, 0, .8), (s * 5, 9, 0, .8), (s * 4.6, 17, 0, .8), (s * 2.6, 21.6, 0, .8)], 4)
m.drum(3.9, 1, (0, 22.3, 0), BRASS, sides=8, top=.8)
for i in range(3):
    m.spike(polar(i * 120, 2.6, 22.4), polar(i * 120, 2.9, 27.5), 1, color=CHROME, belly=.1)
m.gem((3.8, 3.8, 3.8), (0, 25, 0), ARC, sides=6)

m = Model("electro_pylon", 15)                      # mast of the power line, arms along x
for x in (-1, 1):
    for z in (-1, 1):
        pole(m, (x * 2.6, -.2, z * 2.6), (x * .5, 34, z * .5), .7, STEEL)
        m.box((1.6, 1, 1.6), (x * 2.7, .3, z * 2.7), DARK, edges=False, bev=.2)
for i in range(4):
    a, b = 2.6 - i * .43, 2.6 - (i + 1) * .43
    for s in (-1, 1):
        k = s if i % 2 else -s
        pole(m, (-a * k, i * 7, s * a), (b * k, i * 7 + 7, s * b), .35, IRON)
        pole(m, (s * a, i * 7, -a * k), (s * b, i * 7 + 7, b * k), .35, IRON)
for y in (27, 33):
    m.box((15, .9, 1), (0, y, 0), STEEL, edges=False, bev=.2)
    for s in (-1, 1):
        pole(m, (s * 5.6, y, 0), (s * .8, y + 2.6, 0), .35, IRON)
        for k in range(2):
            m.drum(.75, .7, (s * 6.8, y - .9 - k * .9, 0), WHITE, sides=6, top=.5)
m.box((2.6, 2.6, .3), (0, 8, -2.5), YELLOW, (0, 0, 45), edges=False)
bolt(m, (0, 8, -2.75), 1, NIGHT)
m.gem((1.7, 1.7, 1.7), (0, 35.4, 0), ARC, sides=6)


# ---- coils: radius 9, the tip 40 above the ground
def coil(name, seed, glow):
    m = Model(name, seed)
    m.drum(9, 1.6, (0, .75, 0), DARK, sides=10)
    for i in range(5):
        m.box((2.6, .8, .5), polar(i * 72 + 18, 8.5, .9), YELLOW, (0, -i * 72 - 18, 0), edges=False)
    m.drum(6.5, 1.6, (0, 2.3, 0), STEEL, sides=10)
    for i in range(3):
        m.drum(5.9 - i * .7, .95, (0, 3.7 + i * 1.15, 0), COPPER, (0, i * 15, 0), sides=10, bev=0)
    for i in range(4):
        m.drum(.95, 2.2, polar(i * 90 + 45, 7.3, 2.6), WHITE, sides=6, top=.5)
    m.drum(2.1, 32, (0, 20, 0), DARK, sides=8, bev=0)
    for i in range(4):
        m.drum(2.9, 5, (0, 9.8 + i * 7, 0), COPPER if i % 2 == 0 else "c4703c", (0, i * 20, 0), sides=7, bev=.45)
        m.drum(2.6, 1, (0, 13.3 + i * 7, 0), glow if i % 2 else BRASS, sides=7)
    m.ring(5.4, 3, 2.7, (0, 37.6, 0), CHROME, sides=8, bev=.85, color2=STEEL)
    m.drum(4.4, 1.2, (0, 37.6, 0), IRON, sides=8, bev=0)
    for i in range(4):
        m.spike(polar(i * 90, 2, 38), polar(i * 90, 2.6, 42.5), 1, color=BRASS, belly=.1)
    m.gem((3.7, 3.7, 3.7), (0, 40, 0), glow, sides=6)


coil("electro_coil1", 17, ARC)
coil("electro_coil2", 17, VIOLET)

m = Model("electro_tower", 19)                      # mast on eight legs with a dome, 96 high, radius 21
m.drum(21, 2.4, (0, 1.2, 0), DARK, sides=14)
for i in range(8):
    m.box((4, .9, .5), polar(i * 45 + 22.5, 20.5, 1.3), [YELLOW, ARC][i % 2], (0, -i * 45 - 22.5, 0), edges=False)
m.drum(16.8, 2, (0, 3.2, 0), STEEL, sides=12)
reach = lambda y: 21 * .72 * (1 - y / 96) ** 1.6 + 4.2
for i in range(8):
    tube(m, IRON if i % 2 else STEEL, [polar(i * 45, reach(y), y) + (1.9 - y * .008,) for y in (3, 20, 38, 56, 74)], 4)
    nut(m, 2, 1.6, polar(i * 45, reach(4), 4.8), BRASS)
for y in (22, 40, 58):
    m.ring(reach(y) + .3, .8, 1.3, (0, y, 0), BRASS if y != 40 else ARC, (0, 22.5, 0), sides=8)
m.drum(2.4, 70, (0, 38, 0), DARK, sides=8, bev=0)
for i in range(5):
    m.drum(3.9, 9, (0, 12 + i * 13, 0), COPPER, (0, i * 15, 0), sides=7, bev=.6)
    m.drum(3.3, 1.8, (0, 18.4 + i * 13, 0), ARC if i % 2 else BRASS, sides=7)
m.drum(18, 4, (0, 72.4, 0), DARK, sides=12, top=1.25, bev=0)                  # dome
m.drum(23, 3.6, (0, 76, 0), STEEL, sides=12, bev=.7)
m.drum(21, 6.4, (0, 79.4, 0), DARK, sides=12, top=.8, bev=.5)
m.drum(16.4, 5, (0, 84.6, 0), PURPLE, sides=12, top=.66, bev=.6)
for i in range(12):
    m.box((3, 1.6, .5), polar(i * 30 + 15, 22.3, 75.6), ARC if i % 3 else AMBER, (0, -i * 30 - 15, 0), edges=False)
for i in range(6):
    tube(m, BRASS, [polar(i * 60, 20.6, 78, ) + (1.3,), polar(i * 60, 17.8, 82.8) + (1.3,), polar(i * 60, 11.4, 87.4) + (1.2,), polar(i * 60, 3, 92) + (.9,)], 4)
m.drum(5, 3.4, (0, 88.6, 0), STEEL, sides=8, top=.5)
m.gem((7.4, 7.4, 7.4), (0, 96, 0), ARC, sides=8)
for i in range(4):
    m.spike(polar(i * 90 + 30, 2.8, 89.6), polar(i * 90 + 30, 5.2, 98), 1.5, color=CHROME, belly=.15)

# ---- the giant: a robot with a coil for a body. Steps of radius 42, 35.3, 28.6 and 21.8 up to 18, his
# ring is at 182 (radius 34, 17 thick), the ball on top at 214. Rings of light fly around him, so
# nothing between 30 and 150 may be wider than 21, except for his arms.
m = Model("electro_giant", 21, reach=26)
for i, (r, y, h, c) in enumerate(((42, 0, 4, DARK), (35.3, 4, 4, IRON), (28.6, 8, 5, DARK), (21.8, 13, 5, STEEL))):
    m.drum(r, h, (0, y + h / 2, 0), c, (0, 0, 0), sides=16, bev=.7 if i % 2 == 0 else 0)
for i in range(16):
    if i % 2 == 0:
        m.box((7, 1.5, .6), polar(i * 22.5 + 11.25, 41.1, 2), YELLOW, (0, -i * 22.5 - 11.25, 0), edges=False)
    else:
        m.box((5, 1, .6), polar(i * 22.5 + 11.25, 28, 11.4), ARC, (0, -i * 22.5 - 11.25, 0), edges=False)
for i in range(8):                                  # insulators and capacitors
    for k in range(2):
        m.drum(2.8 - k * .7, 2.8, polar(i * 45, 38.6, 5.3 + k * 2.7), WHITE, sides=6, top=.7, bev=0)
    can(m, 2.6, 10, polar(i * 45 + 22.5, 31.9, 8), [PURPLE, COPPER][i % 2], BRASS, ARC, sides=6, cross=False)
for i in range(4):
    m.drum(20 - i * 2.2, 2.6, (0, 19.4 + i * 3, 0), COPPER, (0, i * 11, 0), sides=12, bev=.7)
m.drum(8, 76, (0, 58, 0), DARK, sides=8, bev=0)
for i in range(5):
    m.drum(11, 9.6, (0, 37 + i * 13, 0), COPPER if i % 2 else "c4703c", (0, i * 20, 0), sides=9, bev=1.4)
    m.drum(9.8, 2.4, (0, 43.4 + i * 13, 0), ARC if i % 2 == 0 else BRASS, sides=9, bev=0)
for i in range(4):                                  # buttresses
    w = i * 90 + 45
    tube(m, STEEL, [polar(w, 38.6, 9) + (7,), polar(w, 24, 42) + (5.4,), polar(w, 15, 74) + (4.4,), polar(w, 12, 100) + (4,)], 4)
    nut(m, 4.2, 4, polar(w, 24, 42), BRASS)
m.box((26, 8, 22), (0, 101, 0), IRON, bev=2)                                   # body
m.box((35, 30, 26), (0, 119, 0), STEEL, bev=4.5, top=1.06)
m.box((30, 11, 5), (0, 128, -13), IRON, (-8, 0, 0), bev=2)
m.drum(8.4, 3, (0, 115, -13.6), NIGHT, (-90, 0, 0), sides=10, bev=.8)
m.ring(8.2, 1.8, 2.4, (0, 115, -14.4), BRASS, (-90, 0, 0), sides=10)
bolt(m, (0, 115, -16), 6, ARC, deep=.3)
for s in (-1, 1):
    for k in range(2):
        m.box((4.4, 1.6, .8), (s * 12.6, 109 + k * 4, -13.3), NIGHT, edges=False)
m.drum(7, 8, (0, 138, 0), DARK, sides=8, bev=0)
m.box((32, 24, 26), (0, 152, -1), STEEL, bev=4)                                # head
m.box((27, 11, 3), (0, 155, -14), NIGHT, bev=1.2)
m.box((24, 8, 9), (0, 143, -11), IRON, bev=2, top=(1.1, 1))
for k in range(5):
    m.box((2.6, 4, .8), (-7.6 + k * 3.8, 143, -15.9), BRASS if k % 2 else CHROME, edges=False)
for s in (-1, 1):
    m.box((8.4, 6.4, 1.6), (s * 7, 155, -15.7), ARC, (0, 0, s * 8), edges=False, bev=.7)
    m.box((11, 2.6, 3), (s * 7.2, 160.4, -15.4), IRON, (0, 0, s * 13), edges=False, bev=.6)
    m.drum(5, 5, (s * 18, 152, -1), COPPER, (0, 0, -s * 90), sides=8, top=.7, bev=1)
    m.drum(2.4, 2, (s * 21, 152, -1), ARC, (0, 0, -s * 90), sides=6)
    m.gem((18, 18, 18), (s * 25, 126, 0), IRON, sides=8)                       # shoulders
    m.ring(9, 3, 3, (s * 25, 126, 0), BRASS, (0, 0, s * 70), sides=8)
m.beam((27, 123, 0), (47, 103, -5), 11, color=COPPER, bev=2, edges=False)        # the arm on the right hangs
m.gem((15, 15, 15), (48, 101, -5), STEEL, sides=8)
m.beam((49, 98, -6), (53, 72, -20), 14, color=IRON, end=1.15, bev=2.5)
m.drum(8, 3, (53.3, 70, -21), BRASS, (-28, 0, 9), sides=8)
for k in range(3):
    a = k * 120
    x, _, z = polar(a, 5.6)
    tube(m, CHROME, [(53.6 + x, 69, -21.6 + z, 4.4), (54.4 + x * 1.5, 61, -25 + z * 1.5, 4), (55 + x * .8, 53, -28 + z * .8, .6)], 4)
m.beam((-27, 127, 0), (-50, 130, -6), 11, color=COPPER, bev=2, edges=False)      # the other one holds a bolt of lightning
m.gem((15, 15, 15), (-52, 130, -6), STEEL, sides=8)
m.beam((-52, 133, -6), (-54, 160, -11), 14, color=IRON, end=1.15, bev=2.5)
m.box((13, 11, 12), (-54.4, 166, -12), CHROME, (0, 0, 4), bev=2.5)
for k in range(3):
    m.box((3.4, 9, 4), (-58.6 + k * 4.2, 167, -18.6), STEEL, (6, 0, 4), edges=False, bev=.9)
with m.push((-55, 167, -15), (0, 16, -14)):
    for a, b, w in (((7, 44), (-3, 16), 9), ((6, 20), (-6, -12), 9), ((3, -8), (-2, -44), 7)):
        m.spike((a[0], a[1], 0), (b[0], b[1], 0), w, 3.4, AMBER, belly=.3, foot=.8, roll=8)
m.drum(20, 5, (0, 164.6, 0), IRON, sides=12, top=1.1, bev=0)                    # hat
m.ring(20, 8, 8, (0, 168, 0), CHROME, sides=10, color2=STEEL, bev=2)
m.drum(31, 7, (0, 182, 0), DARK, sides=14, bev=0)
m.drum(16, 12, (0, 174, 0), IRON, sides=10, bev=0)
m.ring(34, 17, 17, (0, 182, 0), CHROME, sides=12, color2=STEEL, bev=5)
for i in range(12):
    m.box((11, 2.4, .8), polar(i * 30 + 15, 42.6, 182), ARC, (0, -i * 30 - 15, 0), edges=False)
for i in range(3):
    m.drum(15 - i * 4, 5, (0, 189.5 + i * 5, 0), [IRON, COPPER, STEEL][i], sides=10, top=.85, bev=0)
for i in range(6):
    tube(m, BRASS, [polar(i * 60, 13, 190) + (2.4,), polar(i * 60, 17.6, 206) + (2.2,), polar(i * 60, 16.4, 219) + (2,), polar(i * 60, 11, 231) + (.3,)], 4)
m.gem((24, 24, 24), (0, 214, 0), ARC, sides=10)
m.drum(3.6, 6, (0, 201, 0), CHROME, sides=6)


# ---- neon city behind the walls, 40 wide, 170 high, the front looks to the plateau
def house(name, seed, glow, body, second):
    m = Model(name, seed, ground=False, reach=30)
    windows = lambda x, y, w, h, z: m.box((w, h, 1), (x, y, z), glow, edges=False)
    if name.endswith("1"):                          # steps with lines of light and a sign
        m.box((40, 96, 40), (0, 38, 0), body, edges=False, bev=2)
        m.box((30, 52, 30), (-3, 110, 0), second, edges=False, bev=2)
        m.box((18, 30, 20), (-4, 148, 0), body, edges=False, bev=2)
        for k in range(5):
            windows(-9, 12 + k * 15, 14, 4, -20.3)
            m.box((1, 3, 26), (20.2, 16 + k * 15, 0), AMBER, edges=False)
        m.box((16, 46, 3), (10, 56, -21), NIGHT, edges=False, bev=.8)
        bolt(m, (10, 56, -23), 15, AMBER, deep=.1)
        for s in (-1, 1):
            windows(-3 + s * 8, 112, 3, 38, -15.3)
        pole(m, (-4, 160, 0), (-4, 192, 0), 2.4, STEEL)
        m.gem((6, 6, 6), (-4, 192, 0), RED, sides=6)
        m.box((10, 10, 10), (13, 90, 6), COPPER, edges=False, bev=1.4)
    else:                                           # round tower with rings
        m.drum(20, 110, (0, 45, 0), body, sides=8, top=.86, bev=0)
        m.drum(15, 44, (0, 122, 0), second, sides=8, top=.8, bev=2)
        m.drum(21, 7, (0, 99, 0), IRON, sides=8, top=1.1, bev=1)
        m.drum(21.4, 2, (0, 99.5, 0), glow, sides=8, bev=0)
        m.drum(17, 5, (0, 146, 0), IRON, sides=8, top=.7, bev=1)
        m.crystal((0, 146, 0), (0, 186, 0), 12, second, sides=6, shoulder=.3)
        m.gem((6, 6, 6), (0, 187, 0), glow, sides=6)
        for k in range(4):
            for w in (0, 45, -45):
                m.box((9, 3, 1), polar(w + 22.5, 18.4 - k * .55, 10 + k * 20), AMBER if (k + w) % 2 else glow, (0, -w - 22.5, 0), edges=False)
        for s in (-1, 1):
            tube(m, COPPER, [(s * 21, -12, 4, 5), (s * 23, 50, 4, 5), (s * 18, 92, 4, 5)], 5)
            m.box((3, 30, 1), (s * 5, 122, -13.6), glow, edges=False)


house("electro_city1", 23, ARC, DARK, IRON)
house("electro_city2", 24, PINK, "3c3470", "56489c")

m = Model("electro_pipe", 25, ground=False, open_back=False)   # along the wall, 78 long; +z looks to the plateau
m.drum(1.6, 78, (0, 0, 4), COPPER, (0, 0, 90), sides=6, bev=0)
m.drum(1, 78, (0, -2.6, 4.6), PURPLE, (0, 0, 90), sides=5, bev=0)
for x in (-26, 0, 26):
    m.drum(2.5, 2.2, (x, 0, 4), BRASS, (0, 0, 90), sides=6, bev=0)
    m.box((2.2, 7, 2.6), (x, -2.4, 2.6), IRON, edges=False, bev=.4)
m.drum(2.2, 4, (39, 0, 4), ARC, (0, 0, 90), sides=6)
with m.push((13, 0, 4)):
    m.ring(2.7, .8, .8, (0, 0, 2.8), RED, (90, 0, 0), sides=6)
    m.box((.7, .7, 3), (0, 0, 1.6), CHROME, edges=False)
m.drum(2, .8, (-13, 2.4, 4), WHITE, (90, 0, 0), sides=8)
m.box((.3, 1.5, .3), (-13, 2.9, 4.6), RED, (0, 0, 30), edges=False)

# ---- what a giant had in his pockets
m = Model("electro_globe", 31)                      # the glass (radius 23.5 around y = 37) is made by the server
for i, (r, y, h, c) in enumerate(((22, 0, 2.4, DARK), (18.5, 2.4, 2.4, IRON), (14, 4.8, 3, DARK))):
    m.drum(r, h, (0, y + h / 2, 0), c, sides=14, bev=.5)
for i in range(7):
    m.box((5, .8, .5), polar(i * 360 / 7, 21.5, 1.3), PINK if i % 2 else YELLOW, (0, -i * 360 / 7, 0), edges=False)
m.drum(6, 8, (0, 11, 0), DARK, sides=8, bev=0)
for i in range(3):
    m.drum(6.9, 1.4, (0, 9.3 + i * 2.3, 0), BRASS if i == 1 else COPPER, sides=10, bev=.4)
for i in range(6):
    w = i * 60
    tube(m, [STEEL, IRON][i % 2], [polar(w, 11, 7.6) + (3.4,), polar(w, 20, 17.4) + (3,), polar(w, 24.8, 30) + (2.2,)], 4)
    m.spike(polar(w, 24.4, 29), polar(w, 23.9, 36), 2.6, color=BRASS, belly=.15)
    nut(m, 1.7, 1.6, polar(w, 20.4, 17.6), BRASS)
pole(m, (0, 14, 0), (0, 32, 0), 2, CHROME, 6)
m.drum(3.4, 1.6, (0, 30.6, 0), COPPER, sides=8)
m.gem((10, 10, 10), (0, 37, 0), PINK, sides=8)
for i in range(9):                                  # bolts from the core to the glass
    way = Matrix.Translation(V((0, 37, 0))) @ Matrix.Rotation(i * 2.4, 4, "Y") @ Matrix.Rotation((i % 3 - 1) * .75 + .12, 4, "X")
    pts = [(0, 37, 0, 1.6)]
    for k in (1, 2, 3):
        bend = 0 if k == 3 else 3.4 - k * .4
        p = way @ V((math.sin(i * 1.9 + k * 2) * bend, bend * .6, -k * 7.5))
        pts.append((p.x, p.y, p.z, 1.3 - k * .25))
    tube(m, ARC if i % 3 == 0 else PINK, pts, 4)
m.drum(5.4, 2, (0, 60.2, 0), BRASS, sides=8, top=.7)
m.spike((0, 60.6, 0), (0, 70, 0), 3.4, color=STEEL, belly=.1, sides=6)
m.ring(3.4, .7, .7, (0, 64, 0), BRASS, sides=8)

m = Model("electro_battery", 33)                    # two cells stand, one has fallen over
for k, (at, rots, tall, c, full) in enumerate((((-3.6, 0, 1.6), ((0, 0, 0),), 15, RED, 3), ((4, 0, 2.6), ((0, 23, 0),), 12, COPPER, 2),
                                               ((-3.6, 2.6, -5), ((0, 17, 0), (0, 0, -90)), 11, PURPLE, 1))):
    m.push(at, rots[0])
    if len(rots) > 1:
        m.push((0, 0, 0), rots[1])
    m.drum(2.85, tall * .66, (0, tall * .33, 0), NIGHT, sides=10, bev=0)
    m.drum(2.9, tall * .28, (0, tall * .8, 0), c, sides=10, bev=.3)
    m.drum(2.2, .5, (0, tall * .95, 0), CHROME, sides=8)
    nut(m, 1.1, 1.2, (0, tall * .99, 0), BRASS)
    m.box((3.6, tall * .58, .5), (0, tall * .33, -2.65), IRON, edges=False)
    for b in range(4):
        m.box((2.6, tall * .1, .4), (0, tall * (.12 + b * .14), -2.95), (LIME if b < full else DARK), edges=False)
    if k < 2:
        for size in ((1.9, .55, .4), (.55, 1.9, .45)):
            m.box(size, (0, tall * .8, -2.85), WHITE, edges=False)
    for _ in rots:
        m.pop()
tube(m, YELLOW, [(-3.6, 15.4, 1.6, .7), (-2, 17.6, 1.4, .7), (1.6, 15.8, 2, .7), (4, 12.4, 2.6, .7)], 4)
m.box((9, .5, 2.4), (-2, .15, -5), IRON, (0, 17, 0), edges=False)

m = Model("electro_magnet", 35)                     # horseshoe, scrap flies between its ends
m.box((15, 1.4, 8), (0, .7, 0), DARK, edges=False, bev=.35)
for x in (-6, -2, 2, 6):
    m.box((1.3, 1, .4), (x, .8, -4), YELLOW, (0, 0, 28), edges=False)
for i in range(6):
    a, b = math.pi * (1 + i / 6), math.pi * (1 + (i + 1) / 6)
    p, q = V((math.cos(a) * 5.4, 8 + math.sin(a) * 5.4, 0)), V((math.cos(b) * 5.4, 8 + math.sin(b) * 5.4, 0))
    m.beam(p - (q - p) * .12, q + (q - p) * .12, 3.9, color=RED if i % 2 else "c83a50", bev=.7, edges=False)
for s in (-1, 1):
    m.box((3.9, 4.6, 3.9), (s * 5.4, 10.2, 0), RED, bev=.7)
    m.box((4.3, .9, 4.3), (s * 5.4, 12.7, 0), BRASS, edges=False, bev=.2)
    m.box((4, 3.2, 4), (s * 5.4, 14.7, 0), CHROME, bev=.7)
    m.box((2.2, .5, .4), (s * 5.4, 10.4, -2), WHITE, edges=False)
    for k in range(2):
        tube(m, ARC, [(s * 5.4, 16, k - .5, .5), (s * 4.6, 18 + k * 2, k - .5, .5), (s * 1.6, 19.2 + k * 2.4, k - .5, .5), (0, 19.4 + k * 2.4, k - .5, .45)], 4)
m.box((.5, 1.9, .45), (-5.4, 10.4, -2), WHITE, edges=False)
nut(m, 1.5, .8, (1.7, 16, -.4), BRASS, (40, 30, 20))
m.box((3.2, .8, 1), (-1.5, 14, .6), CHROME, (20, 17, 40), edges=False)
pole(m, (.2, 10.6, .4), (1, 12.4, -.2), .8, COPPER, 6)
m.ring(1.5, .7, .7, (-.6, 17.4, 0), STEEL, (60, 20, 0), sides=6)
m.box((3, 3, 3), (0, 3, 0), IRON, bev=.5)

m = Model("electro_bulb", 37)                       # fell from the sky; the glass is made by the server
with m.push((0, -.6, 0), (9.2, 0, 0)):
    with m.push((0, 0, 0), (0, 0, 17.2)):
        for i in range(4):
            m.drum(3.4 if i % 2 == 0 else 2.9, 1.4, (0, .8 + i * 1.3, 0), CHROME if i % 2 == 0 else BRASS, (0, i * 15, 3), sides=8, bev=0)
        m.drum(3.9, 1.7, (0, 6.3, 0), DARK, sides=8, bev=.3)
        for s in (-1, 1):
            pole(m, (s * 1.6, 7, 0), (s * 3, 13, 0), .5, CHROME)
        pole(m, (0, 7, 0), (0, 11, 0), .9, WHITE)
        tube(m, AMBER, [(-3, 13, 0, .9), (-1.8, 15.6, 0, .9), (-.6, 13, 0, .9), (.6, 15.6, 0, .9), (1.8, 13, 0, .9), (3, 13, 0, .9)], 4)
        m.gem((1.6, 1.6, 1.6), (0, 21.8, 0), BRASS, sides=6)
        for i in range(4):                          # clamps that hold the glass
            tube(m, BRASS, [polar(i * 90, 3.8, 6.6) + (.9,), polar(i * 90, 6.4, 9) + (.8,), polar(i * 90, 7.3, 12.6) + (.1,)], 4)
for i in range(6):
    x, _, z = polar(i * 60 + 20, 5.6)
    m.rock((3.6, 2.4, 2.6), (x, -.4, z), [DARK, IRON][i % 2], (18, -i * 60 - 20, 0), edges=False)
m.crack([polar(40, 5, .1), polar(50, 7, .1), polar(38, 9, .1)], .6, AMBER, high=.15)

m = Model("electro_plug", 39)                       # the socket looks to +x, the plug comes from there
m.box((3, 11, 11), (-5.4, 5.5, 0), WHITE, bev=.8)
m.box((.8, 8.4, 8.4), (-4, 5.5, 0), IRON, edges=False)
m.box((1, 9.8, .9), (-3.9, 5.5, 4.8), ARC, edges=False, bev=.15)
m.box((1, 9.8, .9), (-3.9, 5.5, -4.8), ARC, edges=False, bev=.15)
for s in (-1, 1):
    m.box((.5, 1.8, 1.8), (-3.5, 5.5, s * 1.5), NIGHT, edges=False)
    m.box((3.8, 1, 1.1), (0, 5.5, s * 1.5), BRASS, edges=False, bev=.15)
    m.box((.3, .6, .6), (-3.7, 5.5 + s * 3.2, 0), BRASS, (45, 0, 0), edges=False)
with m.push((3.6, 5.5, 0), (0, 0, -90)):            # y looks to +x
    m.drum(3.7, 1.4, (0, -1.6, 0), YELLOW, sides=8, bev=.3)
    m.drum(3.5, 3.2, (0, .6, 0), PURPLE, sides=8, top=.8, bev=.4)
    for k in range(3):
        m.drum(2.3 - k * .35, .7, (0, 2.7 + k * .95, 0), DARK, sides=7, bev=0)
m.box((3, 3.4, 3.4), (3.6, 1.5, 0), IRON, bev=.5)
tube(m, NIGHT, [(7, 5.5, 0, 1.5), (9.4, 3.6, .8, 1.4), (10, .8, 4, 1.4), (6, .7, 7, 1.4), (1, .7, 6, 1.4), (-3, .7, 9, 1.4), (-9, .7, 9, 1.4)], 5)
for x, z in ((8.2, 5.6), (-1.2, 7.6)):
    m.box((1.9, 1.9, 1.9), (x, .7, z), PURPLE, (0, 40, 0), edges=False, bev=.3)
m.box((3, .6, 12), (-5.6, 11.2, 0), DARK, edges=False)
bolt(m, (-5.4, 5.5, -5.7), 2.2, RED)

m = Model("electro_switch", 41)                     # switchboard, 13 wide, 18 high
m.box((13, 1, 6), (0, .5, 0), DARK, edges=False, bev=.25)
m.box((11, 13, 3), (0, 7.5, .4), IRON, bev=.8)
m.box((12.4, 1.2, 4.2), (0, 14.4, .2), BRASS, edges=False, bev=.3)
m.box((5.8, 4.2, .6), (-2.3, 11.2, -1.2), NIGHT, edges=False)
tube(m, LIME, [(-4.7, 10.5, -1.6, .35), (-3.7, 12.3, -1.6, .35), (-2.5, 10.2, -1.6, .35), (-1.4, 11.9, -1.6, .35), (-.2, 11, -1.6, .35)], 4)
for i in range(2):
    m.drum(1.15, .5, (2.2 + i * 2.5, 11.2, -1.3), WHITE, (-90, 0, 0), sides=8)
    m.box((.25, .95, .2), (2.2 + i * 2.5 - .2, 11.5, -1.65), RED, (0, 0, 30 - i * 70), edges=False)
for i in range(6):
    m.box((.95, .95, .5), (-4.3 + i % 3 * 1.6, 8 - i // 3 * 1.6, -1.25), [LIME, YELLOW, RED][i % 3], edges=False)
for k in range(3):
    m.box((4.6, .4, .3), (-2.7, 4.6 - k * .9, -1.2), DARK, edges=False)
m.box((2.2, 7, .8), (3, 5.8, -1.2), YELLOW, edges=False, bev=.15)
m.box((1, 6, .9), (3, 5.8, -1.3), NIGHT, edges=False)
pole(m, (3, 5, -1.4), (3, 8.4, -4.6), .9, CHROME)
m.gem((2.2, 2.2, 2.2), (3, 8.8, -5), RED, sides=7)
for s in (-1, 1):
    for k in range(2):
        m.drum(.95, .9, (s * 4, 15.5 + k * .9, .4), WHITE, sides=6, top=.6)
    m.gem((1.6, 1.6, 1.6), (s * 4, 17.9, .4), LIME, sides=6)
    tube(m, [COPPER, PURPLE][s > 0], [(s * 4.6, 13, 1.6, .9), (s * 6.6, 9, 1.8, .9), (s * 6.4, .4, 2, .9)], 4)

# ---- new: the robot that has run out of power, 27 high; it sits, its legs reach to z = -13
m = Model("electro_robot", 43)
SHELL, SHADE = "f0a848", "c87c38"
m.box((13, 5, 9), (0, 3, 2.6), DARK, bev=1.2)
m.box((15, 12, 10), (0, 11, 3), SHELL, (-4, 0, 0), bev=2, top=1.08)
m.box((9.4, 7.4, 1.4), (0, 11.4, -2.2), NIGHT, (-4, 0, 0), edges=False, bev=.3)  # open chest
chip(m, (3, .6, 3), (-2, 11.6, -2.9), (-86, 0, 0), 3, ARC)
can(m, .8, 2, (2, 9.4, -2.7), PURPLE, rot=(-90, 0, 0), sides=6)
can(m, .8, 2, (3.4, 11.6, -2.7), RED, rot=(-90, 0, 0), sides=6)
m.box((8.8, 7, .8), (8.8, 10.4, -5.4), SHADE, (0, 64, 0), edges=False)            # its door
m.drum(3, 2, (0, 18, 2.4), DARK, sides=8, bev=0)
with m.push((0, 18.6, 2), (10, 9, -7)):
    m.box((13, 9, 10), (0, 4.6, 0), SHELL, bev=1.8)
    m.box((10.6, 5, 1.6), (0, 5.2, -4.8), NIGHT, edges=False, bev=.5)
    m.gem((3.2, 3.2, 1.2), (-2.6, 5.3, -5.8), ARC, sides=8)
    m.box((3, .7, .6), (2.6, 5.3, -5.7), STEEL, (0, 0, 45), edges=False)           # the other eye is broken
    m.box((3, .7, .6), (2.6, 5.3, -5.75), STEEL, (0, 0, -45), edges=False)
    m.box((5, .8, .6), (0, 1.6, -5), SHADE, edges=False)
    for s in (-1, 1):
        m.drum(2, 1.8, (s * 7, 4.6, 0), STEEL, (0, 0, -s * 90), sides=8, top=.7)
    tube(m, CHROME, [(3, 9, 0, .6), (3.4, 11.6, .4, .6), (5.4, 13, .4, .5)], 4)
    m.gem((1.5, 1.5, 1.5), (5.6, 13.2, .4), RED, sides=6)
for s in (-1, 1):
    m.gem((5.6, 5.6, 5.6), (s * 9.4, 14, 3), STEEL, sides=7)
    m.beam((s * 4.4, 3, -1), (s * 5.2, 3.2, -8.4), 4.4, color=SHELL if s < 0 else SHADE, bev=.9, edges=False)
    m.drum(2.5, 4.6, (s * 5.2, 3.2, -8.4), DARK, (0, 0, 90), sides=8, bev=0)
    m.box((5.4, 7, 4), (s * 5.6, 3.4, -12), SHELL, (0, -s * 9, 0), bev=.9)
    m.box((3.4, 1, .5), (s * 5.9, 4.8, -14.1), YELLOW, (0, -s * 9, 0), edges=False)
tube(m, DARK, [(-10, 13, 3, 2.6), (-12.6, 8, .6, 2.6), (-12.4, 3.4, -3, 2.6)], 6)
m.box((5, 2.2, 5.4), (-12.4, 1.1, -5), STEEL, (0, 14, 0), edges=False, bev=.5)    # open hand
for k in range(3):
    m.box((1.2, 1.1, 3), (-14 + k * 1.7, 1, -8.6), CHROME, (0, 14, 0), edges=False, bev=.25)
tube(m, DARK, [(10, 13, 3, 2.6), (12.6, 9, 3.4, 2.6), (11.6, 4, 1, 2.6)], 6)
m.gem((4.4, 4.4, 4.4), (11.4, 2.2, .2), STEEL, sides=7)
tube(m, RED, [(3, 7, -2.4, .7), (3.6, 5.6, -5, .7), (1, 1, -6, .7), (-1, .4, -10, .7), (1, .4, -13, .7)], 4)
m.box((1.8, 1.2, 2.2), (1.3, .5, -14), YELLOW, (0, 20, 0), edges=False, bev=.2)

# ---- new: a computer as a playground, 28 x 28; the capacitors are steps that lead up
m = Model("electro_mainboard", 45)
m.box((28, 1.5, 28), (0, .5, 0), BOARD, edges=False, bev=.3)
for s in (-1, 1):
    for z in (-1, 1):
        nut(m, 1.1, .6, (s * 12.4, 1.4, z * 12.4), BRASS)
for x, z, w, d in ((0, -10, 18, .6), (-11, 0, .6, 14), (8, -6.6, .6, 6.4), (-8, 7.4, .6, 7), (5, 11.4, 9, .6), (-4, -8, .6, 4), (11.4, 4, .6, 9)):
    m.box((w, .3, d), (x, 1.3, z), BRASS, edges=False)
for i in range(6):
    m.box((1, .7, 15.6), (-5.5 + i * 2.2, 1.5, 0), BRASS, edges=False)
    m.box((15.6, .7, 1), (0, 1.5, -5.5 + i * 2.2), BRASS, edges=False)
m.box((13, 2.6, 13), (0, 2.9, 0), NIGHT, edges=False, bev=.4)
m.box((9.6, .8, 9.6), (0, 4.4, 0), CHROME, edges=False)
bolt(m, (0, 4.86, 0), 3.8, ARC, (90, 0, 0), .2)
for i, (x, z, r, h) in enumerate(((-10.4, -9.6, 2.5, 4.4), (-10.6, -3, 2.5, 7.6), (-10.4, 4, 2.6, 10.8), (-9.4, 10.4, 2.7, 14), (-2.6, 11, 2.7, 17.2))):
    can(m, r, h - 1, (x, 1, z), [PURPLE, COPPER, PURPLE, RED, PURPLE][i], CHROME, LIME if i % 2 else None, sides=9)
m.box((3.4, 9, 13), (10.4, 5.4, 4), GREEN, edges=False, bev=.3)                   # memory
for k in range(3):
    for s in (-1, 1):
        m.box((.6, 5, 3), (10.4 + s * 1.8, 6, k * 4), NIGHT, edges=False)
m.box((3.6, 1, 13.4), (10.4, 1.9, 4), WHITE, edges=False)
m.ring(2.4, 1.9, 2.2, (8.4, 2.3, -9.6), COPPER, sides=8, color2=BRASS, bev=.4)
for k in range(3):
    m.box((1, 1.6, 1.6), (-1 + k * 2.4, 2, -12.4), [RED, YELLOW, RED][k], edges=False, bev=.2)
m.gem((2.4, 2.4, 2.4), (-2.6, 20.6, 11), ARC, sides=6)                           # the prize floats above the last one

# ---- new: dish that listens to the stars, 30 high
m = Model("electro_dish", 47)
m.drum(9, 2.4, (0, 1.1, 0), DARK, sides=8, bev=.5)
for i in range(4):
    m.box((3.6, 1, .5), polar(i * 90 + 22.5, 8.3, 1.4), YELLOW, (0, -i * 90 - 22.5, 0), edges=False)
    tube(m, STEEL, [polar(i * 90 + 45, 6.6, 2) + (1.7,), polar(i * 90 + 45, 3.4, 10) + (1.5,), polar(i * 90 + 45, 2.2, 15) + (1.5,)], 4)
m.drum(2.2, 14, (0, 9, 0), IRON, sides=6, bev=0)
m.drum(3.4, 2.4, (0, 15.4, 0), BRASS, sides=8)
m.box((5, 5, 5), (0, 18, 1), STEEL, bev=1)
with m.push((0, 20, 0), (-58, 0, 0)):                # y looks where the dish looks: to the front and up
    m.drum(3.6, 3, (0, -1.4, 0), IRON, sides=8, bev=0)
    m.drum(5.9, 1.6, (0, 1, 0), WHITE, sides=12, bev=0)
    for i in range(12):
        x, _, z = polar(i * 30, 9)
        with m.push((x, 2, z), (0, -i * 30, 0)):
            m.box((4.4, .9, 7), (0, 0 if i % 2 else .12, 0), WHITE if i % 2 else CHROME, (24, 0, 0), edges=False, bev=.15, lean=(0, 0), top=(1.04, 1))
            m.solid([(a, b, c) for b in (-1.1, -.5) for a, c in ((-2, 3.6), (2, 3.6), (3.4, -3.4), (-3.4, -3.4))], [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], IRON)
        if i % 3 == 0:
            m.box((3.6, 1, .8), polar(i * 30, 12, 3.6), VIOLET, (0, -i * 30, 0), edges=False, bev=.15)
    for i in range(3):
        pole(m, polar(i * 120 + 60, 7.6, 1.4), (0, 10.6, 0), .5, BRASS)
    m.drum(1.4, 2, (0, 10.4, 0), COPPER, sides=6)
    m.gem((2.6, 2.6, 2.6), (0, 12.4, 0), VIOLET, sides=6)
m.box((4.4, 3.4, 2), (5.4, 4, -4.6), IRON, (-18, -30, 0), edges=False, bev=.3)
m.box((3.4, 2, .4), (5.9, 4.5, -5.5), LIME, (-18, -30, 0), edges=False)
tube(m, PURPLE, [(2, 15, 2, .9), (4.8, 10, 3.4, .9), (7.6, 2.6, 4, .9), (10.4, .4, 3, .9)], 4)

# ---- small things
m = Model("electro_wires", 51)                      # grows like grass: cut cables with bare ends
for i in range(5):
    w, h = i * 72, 1.5 + i % 3 * .6
    a, b = polar(w, .25, -.1), polar(w, .8, h)
    pole(m, a, b, .3, ["3c6cd8", RED, "3cb0c8", PURPLE, YELLOW][i])
    m.spike(b, polar(w, 1.1, h + .6), .24, color=COPPER, belly=.1, sides=3)
m = Model("electro_chip", 53)
chip(m, (1.7, .7, 2.3), (0, 0, 0), (0, 0, 7), 3)
m = Model("electro_nuts", 55)
nut(m, .9, .6, (0, .3, 0), BRASS)
m.drum(.45, .1, (0, .62, 0), NIGHT, sides=6)
nut(m, .6, .5, (1.3, .2, .6), CHROME, (0, 20, 0))
pole(m, (-1.5, .25, .5), (-.5, .35, -1), .4, STEEL, 5)
nut(m, .5, .4, (-1.6, .3, .7), STEEL, (60, -30, 0))
m = Model("electro_shroom", 57)                     # lamp that grows like a mushroom
for x, z, h, w in ((0, 0, 2.4, 2.2), (1.2, .6, 1.4, 1.4)):
    tube(m, CHROME, [(x * .7, -.1, z, .4), (x, h, z, .35)], 4)
    m.drum(w / 2, w * .4, (x, h + w * .1, z), PURPLE, sides=6, top=.5)
    m.drum(w * .36, .2, (x, h - w * .14, z), PINK, sides=5)
m = Model("electro_quartz", 59)
for i, (w, d, h) in enumerate(((0, .2, 2.5), (100, .9, 1.6), (220, .8, 1.9))):
    m.crystal(polar(w, d * .6, -.1), polar(w, d * 1.7, h), .8, ["7c94f8", "a070f0", "60c4e8"][i], sides=5)
m = Model("electro_bot", 61)                        # little one that has lost its wheel
m.box((1.7, 1.5, 1.5), (0, 1.1, 0), STEEL, (0, 0, 9), edges=False, bev=.25)
m.box((1.3, .7, .2), (0, 1.3, -.8), LIME, (0, 0, 9), edges=False)
m.drum(.5, .4, (-.9, .45, 0), NIGHT, (0, 0, 90), sides=7)
m.drum(.5, .4, (1.7, .2, -.7), NIGHT, sides=7)
pole(m, (.2, 1.8, 0), (-.1, 2.8, 0), .16, BRASS)
m.gem((.5, .5, .5), (-.1, 2.9, 0), RED, sides=5)

# ---- on the walls and along the ways
m = Model("electro_ledge", 71, ground=False, open_back=True)   # scaffold
for i in range(-2, 3):
    deep = 7.4 - abs(i) * .7
    m.box((3.1, .9, deep), (i * 3.05, -.45, -deep / 2), [STEEL, IRON][i % 2], edges=False, bev=.15)
m.box((15.4, .8, .8), (0, -1.1, -5.4), BRASS, edges=False)
for s in (-1, 1):
    pole(m, (s * 5.6, -5, -.4), (s * 5.6, -1, -5.2), .8, COPPER)
    nut(m, .9, .7, (s * 5.6, -4.6, -.9), BRASS, (-45, 0, 0))
for k in (-1, 0, 1):
    m.box((1.4, .5, .3), (k * 3, -.45, -7.5 + abs(k) * .7), ARC, edges=False)
m = Model("electro_basket", 73, ground=False)       # old screen on a cable
tube(m, NIGHT, [(0, 0, 0, .4), (.3, -1.6, 0, .4), (0, -3, 0, .4)], 4)
m.box((4.2, 3.3, 2), (0, -4.6, .2), STEEL, edges=False, bev=.35)
m.box((3.4, 2.5, .4), (0, -4.6, -.9), NIGHT, edges=False)
for s in (-1, 1):
    m.box((.55, .8, .3), (s * .8, -4.3, -1.15), LIME, edges=False)
    pole(m, (s * .4, -3.1, 0), (s * 1.6, -1.5, 0), .2, CHROME)
m.box((1.3, .28, .3), (0, -5.25, -1.15), LIME, edges=False)
tube(m, RED, [(1.2, -6, .3, .3), (1.6, -7.2, .3, .3), (1, -8.4, .3, .05)], 4)
m = Model("electro_post", 75)                       # the lantern hangs at (0, 8.1, -2)
m.drum(1.5, 1, (0, .4, 0), DARK, sides=6)
pole(m, (0, .6, 0), (0, 8.8, 0), 1.1, STEEL, 6)
for y in (3, 4, 5):
    m.drum(1.05, .6, (0, y, 0), COPPER, sides=6, top=.8)
tube(m, IRON, [(0, 8, 0, .9), (0, 9.3, -.6, .8), (0, 9.1, -2, .7), (0, 8.2, -2, .6)], 4)
m.drum(.9, .8, (0, 9.2, .2), WHITE, sides=6, top=.5)
m.spike((0, 9.4, .2), (0, 11.4, .2), .6, color=BRASS, belly=.1)
tube(m, PURPLE, [(.5, 1, .5, .35), (1.3, 4.4, .6, .35), (.3, 8, .3, .35)], 4)
m = Model("electro_lantern", 77, ground=False)      # frame around a light of 1 x 1.5 x 1 at y = -1.8
pole(m, (0, 0, 0), (0, -.8, 0), .2, CHROME)
m.drum(1.05, .6, (0, -.8, 0), COPPER, sides=6, top=.5)
m.drum(.95, .5, (0, -2.85, 0), DARK, sides=6, top=1.1)
for i in range(4):
    x, _, z = polar(i * 90 + 45, .95)
    m.box((.2, 1.7, .2), (x, -1.8, z), BRASS, edges=False)
m.ring(1, .2, .25, (0, -1.8, 0), BRASS, sides=6)
m.spike((0, -3, 0), (0, -3.8, 0), .5, color=CHROME, sides=5)
