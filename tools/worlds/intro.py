"""The story that newcomers see: the laboratory of Professor Mutano in pieces that can fly apart, and the
professor himself (src/client/Show/Story). y = 0 is the floor, fronts look to -z."""
from kit import *

STEEL, STEEL_L, STEEL_D = "5b6f9c", "8ea4d0", "384668"
GOLD, INK = "f2b93e", "232a44"

# ---------------------------------------------------------------- the room

m = Model("intro_floor", 3, jitter=.06, ao=.4)
m.box((62, 2, 52), (0, -1.5, 0), STEEL_D, bev=.5)
for ix in range(8):
    for iz in range(7):
        x, z = (ix - 3.5) * 7.5, (iz - 3) * 7.1
        c = ["7284b4", "5d6f9f", "68799f"][(ix * 2 + iz) % 3]
        m.box((7.2, .7, 6.8), (x, -.35, z), c, bev=.22)
m = Model("intro_ring", 4, jitter=.06, ao=.4)            # do not step closer to the tank
for i in range(20):
    w = i * 18
    m.box((3.1, .2, 1.1), polar(w, 10.6, .08), GOLD if i % 2 else INK, (0, -w + 90, 0), bev=.06, edges=False)

def wall(name, seed):
    """A piece of the wall, 12 wide and 24 high, with an empty field in the middle."""
    w = Model(name, seed, jitter=.05)
    w.box((12, 24, 1.6), (0, 12, .4), STEEL, bev=.3)
    for s in (-1, 1):
        w.box((1.3, 24, 2.4), (s * 5.5, 12, 0), STEEL_D, bev=.25)
        for y in (3, 9, 15, 21):
            w.gem((.7, .7, .7), (s * 5.5, y, -1.25), GOLD)
    w.box((9, 5, .7), (0, 3.4, -.6), STEEL_L, bev=.25)
    w.box((9, 3, .8), (0, 20.6, -.6), STEEL_L, bev=.25)
    return w


def claw_marks(w, x, y, z, long, tilt):
    for i in range(3):
        with w.push((x + i * .75, y - i * .25, z), (0, 0, tilt)):
            w.plate([(-.16, -long / 2), (0, -long / 2 - .5), (.1, -long / 2), (.16, long / 2), (0, long / 2 + .7), (-.1, long / 2)], .14, color=INK)


m = wall("intro_wall", 5)
m.box((9, 9, .6), (0, 12.2, -.5), "6478ae", bev=.25)
m.box((7.4, .5, .5), (0, 17.6, -.8), "52e8ff*", bev=.1, edges=False)
for i in range(5):
    m.box((1, .5, .5), (i * 1.6 - 3.2, 3.4, -1.1), STEEL_D, bev=.1, edges=False)
claw_marks(m, -1, 11.6, -.84, 4.4, 24)

m = wall("intro_wall_pipes", 6)                          # fat pipes with a valve
for x, c, r in ((-3, "c8603a", .8), (-.9, "4f9a7c", .6), (.8, "d8a23a", .45)):
    m.drum(r, 21, (x, 11, -1.3), c, sides=8, bev=0)
    for y in (5, 11.5, 18):
        m.drum(r * 1.35, .7, (x, y, -1.3), mix(c, "202848", .35), sides=8, bev=.08)
m.ring(1.05, .3, .3, (-3, 9, -2.5), "e8384a", (90, 0, 0), sides=8)
m.box((2, .22, .22), (-3, 9, -2.5), "e8384a", bev=.04, edges=False)
m.box((.3, .3, 1), (-3, 9, -2.1), STEEL_D, bev=.05, edges=False)
m.drum(1.0, .5, (3.2, 14, -.9), "f0f4ff", (90, 0, 0), sides=10, bev=.08)        # gauge
m.box((.16, .8, .12), (3.35, 14.2, -1.2), "ff3c50*", (0, 0, -40), bev=.03, edges=False)
m.drum(1.0, .5, (3.2, 11, -.9), "f0f4ff", (90, 0, 0), sides=10, bev=.08)
m.box((.16, .8, .12), (3.1, 11.2, -1.2), "ff3c50*", (0, 0, 30), bev=.03, edges=False)

m = wall("intro_wall_screens", 7)                        # three screens
m.box((8.6, 5, .9), (0, 14.4, -.8), INK, bev=.25)
m.box((7.6, 4, .2), (0, 14.4, -1.25), "12403a*", bev=.05, edges=False)
for i in range(13):                                       # heartbeat of the thing in the tank
    h = (.25, .25, .25, .9, 2.6, 1.3, .25, .25, .25, .8, 2.9, 1.1, .25)[i]
    m.box((.34, h, .12), (i * .55 - 3.3, 14.1 + h * .22, -1.4), "4dff8a*", bev=.03, edges=False)
for s, c in ((-1, "3a1028*"), (1, "10284a*")):
    m.box((4, 3.4, .9), (s * 2.2, 9.3, -.8), INK, bev=.2)
    m.box((3.2, 2.6, .2), (s * 2.2, 9.3, -1.25), c, bev=.05, edges=False)
for i in range(6):                                        # a strand of DNA
    k = math.sin(i * 1.05) * .9
    m.box((abs(k) * 2 + .1, .14, .1), (-2.2, 8.25 + i * .42, -1.38), "ff5ab8*", bev=.02, edges=False)
    for s in (-1, 1):
        m.box((.28, .28, .14), (-2.2 + s * k, 8.25 + i * .42, -1.4), "ff9ad8*", bev=.03, edges=False)
for i, n in enumerate((2.3, 1.5, 2, .9)):
    m.box((n, .26, .12), (1 + n / 2, 10.1 - i * .55, -1.38), "52c8ff*", bev=.03, edges=False)
m.box((7.4, .5, .5), (0, 17.9, -.8), "ffb43c*", bev=.1, edges=False)

m = wall("intro_wall_sign", 8)                           # danger
tri = lambda r: [(0, r), (r * .95, -r * .68), (-r * .95, -r * .68)]
m.plate(tri(4.3), .5, (0, 12, -.7), INK, bev=.15)
m.plate(tri(3.55), .3, (0, 12, -1.0), "ffc83c", bev=.08)
m.plate([(-.5, 1.7), (.5, 1.7), (.26, -.7), (-.26, -.7)], .2, (0, 12, -1.2), INK)
m.gem((.85, .85, .3), (0, 10.7, -1.2), INK, sides=6)
for i in range(6):
    m.box((1.1, .8, .3), (i * 1.45 - 3.6, 18, -.75), GOLD if i % 2 else INK, (0, 0, 24), bev=.05, edges=False)
claw_marks(m, 1.0, 12.6, -1.24, 6, -28)
for i in range(4):
    m.box((.8, .5, .5), (i * 1.6 - 2.4, 3.4, -1.1), "ff5a6e*" if i == 2 else STEEL_D, bev=.1, edges=False)

m = Model("intro_roof", 7, jitter=.05)
m.box((12, 1.4, 17), (0, .7, 0), STEEL_D, bev=.3)
for x in (-4, 0, 4):
    m.box((1.2, 1, 17), (x, -.2, 0), STEEL, bev=.2)
m.box((6.6, .5, 2), (0, -.8, 0), "fff4c8*", bev=.1, edges=False)

# ---------------------------------------------------------------- the great tank

m = Model("intro_tank", 9, jitter=.04)
m.drum(8.4, 1.4, (0, .7, 0), STEEL_D, sides=14, top=.95, bev=.25)
m.drum(7.2, 1.6, (0, 2.1, 0), STEEL_L, sides=14, top=.95, bev=.25)
m.ring(7, .6, .5, (0, 3, 0), "63ff7a*", sides=14)
for i in range(7):
    w = i * 360 / 7
    with m.push(polar(w, 7.9, 0), (0, -w + 90, 0)):
        m.box((2, 3, 1.6), (0, 1.6, 0), GOLD if i % 2 else STEEL, bev=.25)
        m.box((.8, .8, .4), (0, 2, -.9), "ff5a6e*" if i % 2 else "52e8ff*", bev=.1, edges=False)

m = Model("intro_cap", 11, jitter=.04)
m.ring(6.9, .6, .5, (0, -.1, 0), "63ff7a*", sides=14)
m.drum(7.4, 1.8, (0, 1, 0), STEEL_L, sides=14, bev=.3)
m.drum(5.4, 1.6, (0, 2.6, 0), STEEL_D, sides=14, top=.7, bev=.3)
for i in range(4):
    a = polar(i * 90 + 45, 5, 1.6)
    b = polar(i * 90 + 45, 9.4, 5)
    m.beam(a, b, 1.3, color=["ff7a3c", "9a5cf0"][i % 2])
    m.beam(b, (b[0], 9, b[2]), 1.3, color=["ff7a3c", "9a5cf0"][i % 2])

m = Model("intro_shard", 13, ground=False, ao=0)
m.solid([(-1.6, -2, 0), (1.3, -1.4, 0), (.5, 2.2, 0), (-1.6, -2, .25), (1.3, -1.4, .25), (.5, 2.2, .25)],
        [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], "a8ffd0*")

# ---------------------------------------------------------------- furniture

m = Model("intro_desk", 15, jitter=.05)
m.box((11, .8, 4.6), (0, 3.9, 0), STEEL_L, bev=.2)
for s in (-1, 1):
    m.box((2.4, 3.6, 3.8), (s * 4, 1.8, 0), STEEL, bev=.25)
    for y in (1, 2.5):
        m.box((1.8, 1, .3), (s * 4, y, -1.95), STEEL_D, bev=.08, edges=False)
for x, c, h in ((-4.2, "ff5ab8*", 1.6), (-2.7, "52e8ff*", 2.2), (2.6, "ffd23c*", 1.5), (4.1, "9a5cff*", 2.1)):
    m.drum(.62, h, (x, 4.3 + h / 2, -.2), c, sides=8, top=.55, bev=.05)
    m.drum(.4, .5, (x, 4.5 + h, -.2), "e8f0ff", sides=8, bev=.05)

m = Model("intro_console", 17, jitter=.05)
m.box((8, 3.4, 4), (0, 1.7, 0), STEEL, bev=.3)
m.box((8.4, .7, 4.4), (0, 3.7, 0), STEEL_D, (14, 0, 0), bev=.2)
for i in range(4):
    for j in range(2):
        m.box((.8, .4, .7), (i * 1.2 - 3.1, 4.05 + j * .28, -.8 + j * 1.1), ["ff5a6e*", "63ff7a*", "ffd23c*", "52e8ff*"][(i + j) % 4], (14, 0, 0), bev=.08, edges=False)
m.box((7, 4.4, .8), (0, 6.6, 2), STEEL_D, bev=.25)
m.box((6, 3.4, .3), (0, 6.6, 1.5), "1d6d58*", bev=.1, edges=False)
for i in range(7):
    m.box((.5, .5 + (i * 5 % 4) * .55, .2), (i * .78 - 2.34, 6 + (i * 5 % 4) * .27, 1.3), "63ff7a*", bev=.05, edges=False)

m = Model("intro_lever", 19, ground=False, jitter=.03)      # turns around y = 0
m.box((.5, 3, .5), (0, 1.5, 0), STEEL_L, bev=.1)
m.gem((1.5, 1.5, 1.5), (0, 3.4, 0), "ff3c50", sides=8)

m = Model("intro_shelf", 21, jitter=.06)
for s in (-1, 1):
    m.box((.8, 14, 3.4), (s * 5, 7, 0), "6a4a3a", bev=.15)
for k, y in enumerate((.6, 5, 9.4, 13.6)):
    m.box((10.4, .7, 3.6), (0, y, 0), "855e48", bev=.15)
    if k < 3:
        x = -4
        while x < 4:
            n = int(m.rng.random() * 6)
            c = ["e84a5f", "3f8fe8", "f2b93e", "57b85a", "8a56d8", "f07f3a"][n]
            if n % 3 == 0:
                m.drum(.75, 2, (x + .3, y + 1.4, -.2), c + "*", sides=8, top=.7, bev=.06)
                x += 1.9
            else:
                h = m.rng.uniform(2.3, 3.3)
                m.box((.75, h, 2.4), (x, y + .35 + h / 2, -.1), c, bev=.1)
                x += .9

m = Model("intro_coil", 23, jitter=.04)
m.drum(2.8, 1.6, (0, .8, 0), STEEL_D, sides=10, bev=.2)
m.drum(1.1, 10, (0, 6, 0), STEEL, sides=8, top=.7, bev=.1)
for i in range(6):
    m.ring(1.9 - i * .12, .5, .5, (0, 2.6 + i * 1.35, 0), "ff9a3c" if i % 2 else GOLD, sides=10)
m.gem((3.8, 3.2, 3.8), (0, 12, 0), "7ad8ff*", sides=10)

m = Model("intro_jars", 24, jitter=.06)                  # specimens; something looks out of each jar
for s in (-1, 1):
    m.box((.7, 14, 3.4), (s * 5, 7, 0), STEEL_D, bev=.15)
for k, y in enumerate((.6, 5, 9.4, 13.6)):
    m.box((10.4, .6, 3.6), (0, y, 0), STEEL, bev=.15)
    if k == 3:
        continue
    for i in range(3):
        x, c = i * 3.1 - 3.1, ["5dff8a*", "ffb04a*", "b06aff*", "4ad0ff*"][(i * 2 + k) % 4]
        m.drum(1.2, 2.7, (x, y + 1.7, 0), c, sides=8, bev=.1)
        m.drum(1.3, .4, (x, y + 3.2, 0), INK, sides=8, bev=.06)
        m.gem((1.3, 1.1, .5), (x, y + 1.6, -1.1), "241c40", sides=6)
        n = (i + k) % 3 + 1                               # one, two or three eyes
        for e in range(n):
            m.box((.26, .3, .12), (x + (e - (n - 1) / 2) * .4, y + 1.75, -1.4), "fff2c0*", bev=.03, edges=False)
        for s in (-1, 1):
            m.spike((x + s * .3, y + 1.1, -1.15), (x + s * .5, y + .55, -1.2), .3, color="241c40")

m = Model("intro_board", 25, jitter=.05)                 # his plan
m.box((10, 6.6, .5), (0, 6.6, 0), "7a5238", bev=.15)
m.box((9.2, 5.8, .2), (0, 6.6, -.28), "1f4a40", bev=.05, edges=False)
for s in (-1, 1):
    m.beam((s * 4, 0, 0), (s * 4, 4, 0), .5, color="7a5238")
CHALK = "e8fff0"
# Whoever looks at a front has +x on the left.
line = lambda a, b: m.beam((-a[0], a[1], -.42), (-b[0], b[1], -.42), .14, .1, color=CHALK, bev=.02, edges=False)
for i in range(6):
    y = 4.5 + i * .8
    k, n = math.sin(i * 1.1) * .8, math.sin((i + 1) * 1.1) * .8
    line((-3.2 - k, y), (-3.2 + k + .1, y))
    if i < 5:
        line((-3.2 - k, y), (-3.2 - n, y + .8))
        line((-3.2 + k, y), (-3.2 + n, y + .8))
line((-1.6, 6.6), (-.7, 6.6)), line((-1.15, 6.15), (-1.15, 7.05))
line((.2, 5.6), (.9, 7.6)), line((.9, 7.6), (1.5, 5.6))      # one claw ...
line((2, 6.3), (2.6, 6.3)), line((2, 6.8), (2.6, 6.8))
skull = [(3, 5.2), (3, 7), (2.9, 8), (3.4, 7.4), (4, 7.4), (4.4, 8), (4.3, 7), (4.3, 5.2), (4, 5.6), (3.65, 5.2), (3.3, 5.6), (3, 5.2)]
for a, b in zip(skull, skull[1:]):
    line(a, b)
for x in (3.4, 3.95):
    m.box((.3, .26, .1), (-x, 6.6, -.42), "ff5a5a*", (0, 0, -20 if x < 3.6 else 20), bev=.02, edges=False)

m = Model("intro_barrel", 26, jitter=.05)
m.drum(1.5, 4, (0, 2, 0), "d8a83a", sides=10, bev=.15)
for y in (.5, 2, 3.5):
    m.drum(1.62, .35, (0, y, 0), "4a4a5c", sides=10, bev=.05)
m.drum(1.2, .2, (0, 4.05, 0), "8dff5a*", sides=10, bev=0)
m.plate(tri(.75), .2, (0, 2.75, -1.52), INK)
m.gem((.4, .4, .2), (0, 2.65, -1.66), "8dff5a*", sides=6)

m = Model("intro_lamp", 27, ground=False, jitter=.03)      # hangs from the origin
m.beam((0, 0, 0), (0, -4, 0), .2, color=INK, bev=.03, edges=False)
m.drum(2, 1.1, (0, -4.5, 0), "c8503a", sides=10, top=.35, bev=.08)
m.gem((1.5, 1.1, 1.5), (0, -5.1, 0), "fff0b8*", sides=8)

m = Model("intro_siren", 28, ground=False, jitter=.03)     # sticks out of a wall, turns around y
m.drum(.9, .5, (0, .1, 0), STEEL_D, sides=8, bev=.08)
m.drum(.75, 1.2, (0, .9, 0), "ff2a3a*", sides=8, top=.8, bev=.1)
m.box((.5, .8, .5), (0, .9, -.55), "ffd0c0*", bev=.08, edges=False)

m = Model("intro_cable", 29, jitter=.05)                  # from the origin to (0, 0, -12)
for s, c, o in ((0, "2c3354", 0), (.9, "b0442e", 2), (-.8, "3b2c60", 4)):
    pts = []
    for i in range(8):
        pts.append((s + math.sin(i * 1.15 + o) * .8, .28, -i * 12 / 7, .5))
    m.chain(c, pts, edges=False)
m.box((3.6, .9, 1.2), (0, .45, -6), STEEL_D, bev=.15)
m.box((.5, .3, .3), (.9, .9, -6.5), "63ff7a*", bev=.05, edges=False)

m = Model("intro_brain", 30, jitter=.05)                  # a brain in a jar
m.drum(1.9, .8, (0, .4, 0), STEEL_D, sides=10, bev=.12)
m.drum(1.55, .25, (0, .9, 0), "52e8ff*", sides=10, bev=0)
for s in (-1, 1):
    for z, w in ((-.55, 1.1), (.15, 1.35), (.8, 1.0)):
        m.gem((1.05, w, .95), (s * .5, 2.3, z), "f08aa8" if z else "e07898", (0, s * 14, 0), sides=7)
m.beam((0, .9, .2), (0, 1.9, .2), .45, color="d06a8c", edges=False)
for s in (-1, 1):
    m.beam((s * .9, .9, -.9), (s * .55, 2, -.7), .12, color="ffd23c*", bev=.02, edges=False)
m.drum(1.7, .5, (0, 4.2, 0), STEEL_L, sides=10, bev=.1)
for w in (45, 135, 225, 315):
    m.beam(polar(w, 1.5, .8), polar(w, 1.5, 4.1), .16, color=STEEL_L, bev=.02, edges=False)

m = Model("intro_chunk", 32, ground=False, jitter=.1)
m.box((2.2, 1.7, 1.9), (0, 0, 0), "6a7496", wild=.14, bev=.2)
m.beam((.6, .3, 0), (1.9, 1.1, .3), .2, color="a8603c", bev=.03, edges=False)
m.beam((-.5, .2, .4), (-1.7, .9, .8), .2, color="a8603c", bev=.03, edges=False)

m = Model("intro_girder", 34, ground=False, jitter=.06)
for y in (-.7, .7):
    m.beam((-3.4, y, 0), (.4, y, 0), .35, 1.3, STEEL_L, bev=.06, edges=False, roll=90)
    m.beam((.3, y, 0), (3.2, y + 1.1, 0), .35, 1.3, STEEL_L, bev=.06, edges=False, roll=90)
m.beam((-3.2, 0, 0), (.4, 0, 0), 1.3, .3, STEEL, bev=.04, edges=False)
m.beam((.2, 0, 0), (3, 1.05, 0), 1.3, .3, STEEL, bev=.04, edges=False)

# The hand that slaps against the glass: its palm looks to -z, the fingers point up.
SCALE, SCALE_L, NAIL = "5a1626", "8a2a30", "f6e6c0"
m = Model("intro_claw", 35, ground=False, jitter=.08, reach=2)
m.box((3, 2.8, 1.1), (0, 0, .3), SCALE, bev=.35, top=1.15)
m.box((2, 1.7, .4), (0, -.1, -.35), SCALE_L, bev=.15)
m.beam((0, -1, .6), (0, -5.5, 3), 2.2, 1.9, SCALE, end=1.3, bev=.35)
for x, tilt, l in ((-1.15, 20, 2), (0, 0, 2.5), (1.15, -20, 2)):
    with m.push((x, 1.2, .2), (0, 0, tilt)):
        m.box((.95, l, .95), (0, l / 2, 0), SCALE, bev=.22, top=.85)
        m.box((.65, l * .6, .2), (0, l * .55, -.5), SCALE_L, bev=.06, edges=False)
        m.spike((0, l - .15, 0), (0, l + 1.7, -.55), .85, color=NAIL, belly=.15, foot=.9)
with m.push((-1.5, -.5, .1), (0, 0, 72)):
    m.box((.9, 1.5, .9), (0, .7, 0), SCALE, bev=.2, top=.85)
    m.spike((0, 1.3, 0), (0, 2.7, -.5), .75, color=NAIL, belly=.15, foot=.9)

# ---------------------------------------------------------------- the professor, 9.2 studs tall
# Every part has its joint at the origin, see src/client/Story/Professor.luau, which puts them together.

SKIN, COAT, COAT_D, HAIR, GLOVE = "f2bd94", "f4f6ff", "c6cee6", "e9edf8", "3fc27a"
TROUSERS, BOOT = "4b4f78", "4a3226"


def part(name, seed):
    return Model("intro_prof_" + name, seed, ground=False, jitter=.03, reach=1.6)


m = part("body", 31)                                       # origin between the hips; neck at (0, 2.6, 0)
m.box((1.7, .7, 1.2), (0, -.1, 0), TROUSERS, bev=.15)
m.loft([[(-1.15, -.2, -.72), (-1.15, -.2, .78), (1.15, -.2, .78), (1.15, -.2, -.72)],
        [(-1.05, .7, -.7), (-1.05, .7, .72), (1.05, .7, .72), (1.05, .7, -.7)],
        [(-1.35, 2.15, -.75), (-1.35, 2.15, .75), (1.35, 2.15, .75), (1.35, 2.15, -.75)],
        [(-1.05, 2.5, -.55), (-1.05, 2.5, .6), (1.05, 2.5, .6), (1.05, 2.5, -.55)]], COAT)
m.box((.8, 2.2, .2), (0, 1.35, -.78), "4cc0a0", bev=.05, edges=False)
m.box((.34, 1.3, .15), (0, 1.5, -.92), "e84a5f", bev=.05, edges=False)
m.box((.42, .34, .2), (0, 2.2, -.9), "c83850", bev=.05, edges=False)
for s in (-1, 1):
    m.box((.45, 1.9, .2), (s * .58, 1.45, -.86), COAT_D, (0, 0, s * 12), bev=.05, edges=False)
    m.box((.6, .5, .18), (s * .85, .35, -.8), COAT_D, bev=.05, edges=False)
for i, c in enumerate(("ff5ab8*", "52e8ff*")):
    m.box((.16, .6, .14), (.72 + i * .26, .75, -.88), c, bev=.04, edges=False)      # test tubes
m.box((2.2, .28, 1.6), (0, .02, .02), INK, bev=.06, edges=False)                  # belt
m.box((.5, .42, .2), (0, .02, -.82), GOLD, bev=.05, edges=False)
m.box((.8, .5, .8), (0, 2.65, 0), SKIN, bev=.1, edges=False)

m = part("flap", 41)                                       # of the coat, hangs down from the belt
m.box((1.2, 1.9, .24), (0, -.9, 0), COAT, bev=.07, top=.82)
m.box((1.16, .22, .28), (0, -1.72, 0), COAT_D, bev=.05, edges=False)

m = part("arm", 42)                                        # shoulder; elbow at (0, -1.45, 0)
m.box((.85, 1.75, .95), (0, -.68, 0), COAT, bev=.18, top=1.12)
m = part("fore", 43)                                       # elbow; wrist at (0, -1.3, 0)
m.box((.82, 1.35, .9), (0, -.55, 0), COAT, bev=.16, top=.95)
m.box((1.0, .4, 1.08), (0, -1.15, 0), COAT_D, bev=.1)
m.box((.3, .2, .2), (0, -.3, .45), COAT_D, bev=.04, edges=False)
m = part("hand", 44)                                       # wrist; the thumb is in front
m.box((.55, .7, .85), (0, -.4, 0), GLOVE, bev=.15)
for z, w in ((-.32, -14), (0, 0), (.32, 14)):
    with m.push((0, -.7, z), (w, 0, 0)):
        m.box((.3, .6, .25), (0, -.26, 0), GLOVE, bev=.07, edges=False)
with m.push((0, -.3, -.42), (-55, 0, 0)):
    m.box((.3, .55, .26), (0, -.25, 0), GLOVE, bev=.07, edges=False)
m = part("fist", 45)
m.box((.72, .8, .85), (0, -.45, 0), GLOVE, bev=.18)
for z in (-.27, 0, .27):
    m.box((.2, .42, .22), (-.38, -.62, z), mix(GLOVE, "1c6a44", .25), bev=.06, edges=False)
    m.box((.2, .42, .22), (.38, -.62, z), mix(GLOVE, "1c6a44", .25), bev=.06, edges=False)
m.box((.34, .5, .28), (0, -.5, -.5), GLOVE, bev=.07, edges=False)

m = part("thigh", 46)                                      # hip; knee at (0, -1.35, 0)
m.box((.88, 1.6, .95), (0, -.65, 0), TROUSERS, bev=.16, top=1.1)
m = part("shin", 47)                                       # knee; ankle at (0, -1.35, 0)
m.box((.74, 1.3, .82), (0, -.55, 0), TROUSERS, bev=.14)
m.box((.86, .35, .95), (0, -1.05, 0), "5c6090", bev=.08, edges=False)
m = part("boot", 49)                                       # ankle; the sole is at -.3
m.box((.95, .55, 1.65), (0, -.01, -.32), BOOT, bev=.14)
m.box((1.0, .16, 1.72), (0, -.23, -.32), "2c1c16", bev=.03, edges=False)

m = part("head", 37)                                       # neck; without a face
m.box((1.9, 2.1, 1.7), (0, 1.2, 0), SKIN, bev=.25, top=1.12)
m.box((1.2, .35, .3), (0, .26, -.78), mix(SKIN, "d88a68", .3), bev=.08, edges=False)   # chin
m.box((.5, .8, .7), (0, 1.15, -1.05), mix(SKIN, "e8805a", .35), bev=.14)          # nose
m.box((2.35, .25, 1.95), (0, 1.8, 0), INK, bev=.06, edges=False)                     # strap
m.box((.3, .22, .3), (0, 1.85, -1.1), GOLD, bev=.04, edges=False)
for s in (-1, 1):
    m.drum(.6, .5, (s * .55, 1.8, -1.05), GOLD, (90, 0, 0), sides=12, bev=.08)
    m.drum(.46, .2, (s * .55, 1.8, -1.3), "c4f4ec*", (90, 0, 0), sides=12, bev=.02)
    m.box((.3, .6, .5), (s * 1.13, 1.2, 0), SKIN, bev=.08, edges=False)
m.box((1.5, .9, .9), (0, 1.9, .95), HAIR, bev=.2)
for x, y, z in ((-.5, 3.1, .9), (.1, 3.5, .7), (.55, 3.0, 1.0), (0, 1.6, 2.3)):
    m.spike((x * .6, 2.1, .6), (x, y, z), .8, color=HAIR)

for s, name in ((-1, "hairl"), (1, "hairr")):              # root at the side of the head (.8, 1.7, .1)
    m = part(name, 48 + s)
    for a, y, l in ((4, -.2, 1.6), (34, .35, 2.0), (64, .75, 1.9)):
        w = math.radians(a)
        for z in (-.35, .5):
            m.spike((0, y, z), (s * math.cos(w) * l, y + math.sin(w) * l, z * 1.9), 1.0, color=HAIR)

# The face: everything lies on the skin and looks to -z.
m = part("brow", 51)
m.box((.55, .32, .34), (-.28, .02, 0), HAIR, (0, 0, 8), bev=.08)
m.box((.55, .32, .34), (.28, .02, 0), HAIR, (0, 0, -8), bev=.08)
for name, r in (("pupil", .2), ("dot", .1)):
    m = part(name, 52)
    m.drum(r, .08, (0, 0, 0), "17131f", (90, 0, 0), sides=10, bev=0)
    m.box((r * .6, r * .6, .06), (r * .35, r * .4, -.05), "ffffff*", bev=.01, edges=False)
LID = mix(SKIN, "d88a68", .25)
half = [(math.cos(math.radians(a)) * .5, math.sin(math.radians(a)) * .5) for a in range(0, 181, 20)]
m = part("lid", 53)                                        # the upper half of an eye
m.plate(half, .12, color=LID)
m.box((1.02, .1, .18), (0, 0, -.02), "a86a50", bev=.02, edges=False)
m = part("shut", 54)
m.drum(.5, .12, (0, 0, 0), LID, (90, 0, 0), sides=12, bev=0)
m.box((.96, .1, .18), (0, -.12, -.02), "8a5040", bev=.02, edges=False)

DARK, LIP, TOOTH, TONGUE = "4a141c", "c8785c", "ffffff", "e8607a"


def mouth(name, outline, grow=.1):
    k = part(name, 56)
    cx = sum(p[0] for p in outline) / len(outline)
    cy = sum(p[1] for p in outline) / len(outline)
    k.plate([(x + (grow if x > cx else -grow), y + (grow if y > cy else -grow)) for x, y in outline], .12, color=LIP)
    k.plate(outline, .12, (0, 0, -.05), DARK)
    return k


m = mouth("grin", [(-.72, .3), (-.3, .1), (.3, .1), (.72, .3), (.5, -.2), (.2, -.36), (-.2, -.36), (-.5, -.2)], .07)
for i in range(5):
    x = (i - 2) * .24
    m.box((.21, .22, .1), (x, .01 + abs(i - 2) ** 1.5 * .035, -.13), TOOTH, bev=.03, edges=False)
for i in range(3):
    m.box((.21, .14, .1), ((i - 1) * .24, -.26 + abs(i - 1) * .03, -.13), TOOTH, bev=.03, edges=False)
m = mouth("talk", [(-.42, .22), (.42, .22), (.46, 0), (.28, -.34), (-.28, -.34), (-.46, 0)])
m.box((.7, .16, .1), (0, .14, -.13), TOOTH, bev=.03, edges=False)
m.box((.4, .16, .1), (0, -.24, -.13), TONGUE, bev=.04, edges=False)
m = mouth("oh", [(-.14, .28), (.14, .28), (.26, .1), (.26, -.14), (.14, -.3), (-.14, -.3), (-.26, -.14), (-.26, .1)])
m = mouth("scream", [(-.4, .5), (.4, .5), (.58, .25), (.62, -.3), (.42, -.55), (-.42, -.55), (-.62, -.3), (-.58, .25)])
for i in range(4):
    m.box((.2, .2, .1), ((i - 1.5) * .23, .38, -.13), TOOTH, bev=.03, edges=False)
m.box((.66, .26, .12), (0, -.38, -.13), TONGUE, bev=.07, edges=False)
m.gem((.16, .26, .1), (0, .18, -.13), TONGUE, sides=6)
m = mouth("clench", [(-.5, .2), (0, .26), (.5, .2), (.64, -.18), (.3, -.12), (0, -.2), (-.3, -.12), (-.64, -.18)], .07)
for i in range(5):
    m.box((.19, .16, .1), ((i - 2) * .21, .12, -.13), TOOTH, bev=.03, edges=False)
    m.box((.19, .14, .1), ((i - 2) * .21, -.06, -.13), TOOTH, bev=.03, edges=False)
m = part("hm", 57)                                         # puzzled
for a, b in (((-.4, -.05), (-.12, .07)), ((-.12, .07), (.15, -.04)), ((.15, -.04), (.42, .08))):
    m.beam((a[0], a[1], -.05), (b[0], b[1], -.05), .13, .14, DARK, bev=.02, edges=False)

for name, c in (("flaska", "ff5ab8*"), ("flaskb", "52e8ff*")):  # the hand holds the neck at the origin
    m = Model("intro_" + name, 58, ground=False, jitter=.03, reach=1)
    m.drum(.85, 1.1, (0, -1.05, 0), c, sides=8, top=.5, bev=.05)
    m.drum(.3, .9, (0, -.1, 0), "e8f4ff", sides=8, bev=.03)
    m.drum(.42, .18, (0, .4, 0), "ffffff", sides=8, bev=.03)
