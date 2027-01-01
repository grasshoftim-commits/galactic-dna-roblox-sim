"""The planet of the Greek gods: marble and gold on a plateau of clouds, heroes, beasts and lightning."""
from kit import *

WHITE, MARBLE, SHADE, STONE = "fffaf2", "ece4de", "c6c8e6", "9ea4d0"
GOLD, BRONZE, ROYAL, DEEP, INK = "ffc64c", "cc8c34", "4a6ade", "2e3f94", "2c2a4a"
SKY, AMBER = "a4e0ff*", "ffe296*"
ROSE, CREAM, WATER = "f8ccd8", "ffecca", "78c4f6"
OLIVE, LEAF, MOSS, BARK = "7ea656", "a8cc78", "5c8a50", "8c6a50"
CLAY, WOOD, PLANK, DARKWOOD, BERRY = "d0704a", "b87c48", "9c6238", "6a4430", "a05cc8"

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


_spike = Model.spike


def _light_spike(s, *args, **more):
    """The foot of a leaf or a thorn is always inside something: it is left out."""
    _spike(s, *args, **more)
    if not more.get("tip"):
        so = s.solids[-1]
        so.f = so.f[:-1]


def _light_gem(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), sides=6, flat=.5):
    """Cut ball with one edge around its middle."""
    def ring(y, k):
        return [(math.cos(-i / sides * math.tau) * size[0] / 2 * k, y * size[1] / 2, math.sin(-i / sides * math.tau) * size[2] / 2 * k) for i in range(sides)]
    with s.push(at, rot):
        s.loft([ring(-1, flat), ring(-.05, 1.04), ring(1, flat)], color)


Model.gem = _light_gem
Model.box, Model.spike = _light_box, _light_spike   # only in this planet
_Model = Model


def Model(name, seed, **more):
    """White marble must stay bright: short and soft shade."""
    more.setdefault("reach", 7)
    more.setdefault("ao", .62)
    return _Model(name, seed, **more)


def tube(m, radius, high, at, color, sides=8, top=1.0, rot=(0, 0, 0)):
    """Drum whose ends are hidden: they are left out."""
    m.drum(radius, high, at, color, rot, sides=sides, top=top, bev=0)
    m.solids[-1].f = m.solids[-1].f[:-2]


# ---- what the builders of this planet use again and again
def block(m, size, at, color, rot=(0, 0, 0), **more):
    m.box(size, at, color, rot, edges=False, **more)


def brick(m, size, at, color, rot=(0, 0, 0), tone=None):
    """Plain block for small and flat things, 12 triangles."""
    x, y, z = (k / 2 for k in size)
    with m.push(at, rot):
        m.loft([[(x, -y, -z), (x, -y, z), (-x, -y, z), (-x, -y, -z)], [(x, y, -z), (x, y, z), (-x, y, z), (-x, y, -z)]], color, tone)


def stick(m, a, b, wide, color, high=None, ends=False):
    """Plain bar from a to b."""
    a, b = V(a), V(b)
    with m.push((a + b) / 2, along(b - a)):
        brick(m, (wide, (b - a).length, high or wide), (0, 0, 0), color)
        if not ends:
            m.solids[-1].f = m.solids[-1].f[:-2]


def pillar(m, at, high, r=2.4, sides=8, rings=True, sq=True):
    """Column with a golden ring under its head."""
    x, y, z = at
    if sq:
        brick(m, (r * 2.9, 1.4, r * 2.9), (x, y + .7, z), SHADE)
    tube(m, r, high - 2.4 - (1.2 if sq else 0), (x, y + (high - 2.4 + (1.2 if sq else 0)) / 2, z), WHITE, sides, .86)
    if rings:
        m.drum(r * 1.16, .9, (x, y + high - 3.6, z), GOLD, sides=sides, bev=0)
    tube(m, r * .88, 1.5, (x, y + high - 2.3, z), MARBLE, sides, 1.45)
    brick(m, (r * 2.9, 1.6, r * 2.9), (x, y + high - .8, z), MARBLE)


def gable(m, at, wide, high, deep, color, rim=None, face=None):
    """Roof with its ridge along z; `at` is the middle of its foot."""
    with m.push(at):
        w, d = wide / 2, deep / 2
        m.solid([(-w, 0, -d), (w, 0, -d), (0, high, -d), (-w, 0, d), (w, 0, d), (0, high, d)],
                [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], color)
        if face:
            m.plate([(-w * .74, high * .12), (w * .74, high * .12), (0, high * .8)], deep * .02 + .8, (0, 0, -d), face)
        if rim:
            t = high * .13 + .3
            for s in (-1, 1):
                stick(m, (s * (w + t), t * .2, -d), (0, high + t * .5, -d), t, rim, t * 1.6, True)


def bolt(m, at, s, color=AMBER, rot=(0, 0, 0), deep=.3):
    """Lightning, s high, flat along z."""
    with m.push(at, rot, s):
        m.plate([(.08, .5), (-.22, -.04), (-.02, -.04), (-.1, -.5), (.24, .1), (.04, .1), (.26, .5)], deep, (0, 0, 0), color)


def key(m, at, count, s, color, deep=.5):
    """Greek key pattern: hooks in a row along x."""
    for k in range(count):
        x = at[0] + (k - (count - 1) / 2) * s * 1.25
        brick(m, (s * .2, s, deep), (x - s * .4, at[1], at[2]), color)
        brick(m, (s * .9, s * .2, deep * .98), (x + s * .08, at[1] + s * .4, at[2]), color)
        brick(m, (s * .2, s * .55, deep * .96), (x + s * .4, at[1] + s * .13, at[2]), color)
        brick(m, (s * .44, s * .18, deep * .94), (x + s * .18, at[1] - s * .08, at[2]), color)
        brick(m, (s * 1.06, s * .18, deep * .92), (x + s * .38, at[1] - s * .41, at[2]), color)


def laurel(m, at, r, color=GOLD, rot=(0, 0, 0), leaves=8, size=1):
    """Wreath, open on top, facing -z."""
    with m.push(at, rot):
        for k in range(leaves):
            a = math.radians(24 + k * 312 / (leaves - 1))
            t = 1 if a < math.pi else -1
            up = V((-t * math.cos(a), t * math.sin(a), 0))
            at = V((math.sin(a) * r, math.cos(a) * r, 0)) - up * r * .35
            m.spike(at, at + up * r * .95 + V((math.sin(a), math.cos(a), 0)) * r * .2, r * .4 * size, r * .22 * size, color, belly=.45, foot=.4, sides=3)


def cloud(m, puffs, colors=(WHITE, MARBLE, SHADE)):
    """Chunky cloud: (x, y, z, size) of every block."""
    for k, (x, y, z, s) in enumerate(puffs):
        m.box((s * 1.25, s * .8, s), (x, y, z), colors[k % len(colors)], (0, k * 37 % 50 - 25, (k % 3 - 1) * 4), bev=s * .2, edges=k % 2 == 0)


def head(m, skin, hair, eyes=SKY):
    """Head of a hero, its chin is the origin, 4 high."""
    block(m, (3.6, 3.9, 3.6), (0, 1.9, 0), skin, bev=.5)
    brick(m, (.8, 1.4, .7), (0, 1.8, -2), skin)
    for s in (-1, 1):
        brick(m, (1, .55, .3), (s * .95, 2.3, -1.85), eyes)
    if hair:
        block(m, (4.2, 1.5, 4.2), (0, 3.9, .1), hair, bev=.5)
        block(m, (4.1, 3.4, 1.5), (0, 2.3, 1.6), hair, bev=.4)


# ---- walls of clouds and marble. They are only half as high as they are drawn
def relief(m, r):
    which = m.name[-1]
    if which == "1":                                # a lion spits gold light between two pilasters
        for s in (-1, 1):
            block(m, (3.4, 25, 2.4), (s * 7.5, 12, -4.8), WHITE, bev=.4)
            brick(m, (4.4, 3, 3.4), (s * 7.5, 25.4, -4.8), GOLD)
            brick(m, (4.4, 2.4, 3.2), (s * 7.5, .8, -4.8), SHADE)
        with m.push((0, 15, -4.6)):
            m.m = m.m @ Matrix.Diagonal((1, 1.7, 1, 1))
            m.drum(5.6, 2.4, (0, 0, 0), BRONZE, (90, 0, 0), sides=9, bev=.5)
            m.drum(4.4, 2.4, (0, 0, -1), "e0962c", (90, 20, 0), sides=7, bev=.4)
            block(m, (5.4, 5, 2.6), (0, .2, -2), GOLD, top=.9, bev=.6)
            block(m, (3.4, 2.4, 2), (0, -1.2, -3.6), CREAM, bev=.5)
            brick(m, (1.6, .8, .6), (0, .1, -4.5), INK)
            brick(m, (1.8, .9, .6), (0, -1.8, -4.5), "a04a3c")
            for s in (-1, 1):
                brick(m, (1.1, .9, .5), (s * 1.5, 1, -3.2), INK)
                block(m, (1.8, 1.5, 1.2), (s * 2.5, 2.7, -2), BRONZE, (0, 0, s * -20), bev=.3)
        brick(m, (1.6, 11, 1), (0, 5.4, -7), SKY)
    elif which == "2":                              # golden key pattern
        block(m, (27, 9, 1.6), (0, 14, -4.8), DEEP, bev=.4)
        for y in (9.4, 18.6):
            block(m, (27.6, 2, 2.6), (0, y, -4.9), WHITE, bev=.4)
        with m.push((0, 14, -5.8)):
            m.m = m.m @ Matrix.Diagonal((1, 1.5, 1, 1))
            key(m, (0, 0, 0), 4, 5, GOLD)
    else:                                           # niche with a bolt of Zeus
        block(m, (11, 20, 2), (0, 11, -4.6), WHITE, top=(.9, 1), bev=.5)
        block(m, (7.6, 16, 1.6), (0, 10.6, -5.2), ROYAL, top=(.86, 1), bev=.4)
        with m.push((0, 10.6, -6.2)):
            m.m = m.m @ Matrix.Diagonal((1, 1.7, 1, 1))
            bolt(m, (0, 0, 0), 7.6, AMBER, deep=.15)
        for s in (-1, 1):
            m.spike((s * 1, 21.4, -5.6), (s * 7.4, 27, -5.6), 2.6, 1.2, GOLD, belly=.3)
    for k in range(5):                              # ivy
        x, long = -12 + k * 6 + r.uniform(-1.5, 1.5), r.uniform(4, 10)
        m.spike((x, 29.4, -5), (x + r.uniform(-.5, .5), 29.4 - long, -5.5), r.uniform(1.6, 2.6), .7, (OLIVE, LEAF, MOSS)[k % 3], belly=.2)


for i in range(3):
    cliff("olympus_cliff%d" % (i + 1), 41 + i * 6, [SHADE, MARBLE, "b4b8de", WHITE, CREAM], (LEAF, WHITE, LEAF)[i], None, relief, chunk=(7, 11), high=(5.5, 9), wild=.02)
step("olympus_step", 24, ["d8d8f0", "f0ecf4", "c6c8e8", "f4e4ea"], "e2e2f4", None, stones=12)
patch("olympus_patch1", 25, count=7)
patch("olympus_patch2", 29, count=7)

# ---- golden way: 14 wide, 19 long
m = Model("olympus_slab", 7)
for k, (x, z, w, d) in enumerate(((-2.9, -4.6, 5.2, 8.8), (2.8, -6, 5.4, 6), (2.8, 3.3, 5.4, 12), (-2.9, 4.8, 5.2, 9))):
    block(m, (w, .5, d), (x, -.06, z), (WHITE, CREAM, MARBLE, SHADE)[k], bev=.12)
for s in (-1, 1):
    brick(m, (1.2, .5, 19), (s * 6.6, .03, 0), GOLD)

m = Model("olympus_pool", 9, jitter=.03)            # banks of cloud around an opening, radius 20
for k in range(11):
    a = k * 360 / 11
    w = m.rng.uniform(7, 11)
    block(m, (w, m.rng.uniform(2, 3.8), 4.6), polar(a, 20.4, .8), (WHITE, ROSE, MARBLE)[k % 3], (0, -a, 0), bev=1, top=.84)

# ---- columns
m = Model("olympus_column", 11, reach=6, ao=.6)     # 28 high
pillar(m, (0, 0, 0), 28, 2.4, 10)
m.drum(2.75, 1, (0, 2, 0), GOLD, sides=10, bev=0)
for k in range(5):
    a = k * 72
    m.spike(polar(a, 2.2, 3 + k * 4), polar(a + 40, 3.2, 5.4 + k * 4), 1.5, .6, (OLIVE, LEAF)[k % 2], roll=a)
m = Model("olympus_stump", 12, reach=6, ao=.6)      # 14 high
brick(m, (7, 1.4, 7), (0, .7, 0), SHADE)
m.drum(2.75, 1, (0, 1.9, 0), GOLD, sides=8, bev=0)
m.drum(2.4, 6.4, (0, 4.6, 0), WHITE, sides=8, bev=0)
m.drum(2.3, 4, (.4, 9.6, .1), MARBLE, (0, 20, 4), sides=8, bev=0)
m.rock((3, 2.8, 2.8), (.2, 11.2, 0), WHITE, (16, 30, 12), edges=False, top=.6)
m.rock((3, 2, 2.6), (4.2, -.2, -2.6), MARBLE, (0, 30, 0), edges=False)
for k in range(3):
    m.spike(polar(k * 120, 2.3, 7 - k), polar(k * 120 + 30, 3, 2 - k * .4), 1.6, .6, (OLIVE, LEAF)[k % 2], roll=k * 120)

# ---- heroes on pedestals, 30 high: the pedestal is 6 high, the figure 23 units
def pedestal(m):
    block(m, (11.5, 3, 11.5), (0, 1.5, 0), SHADE, bev=.4)
    block(m, (9.5, 3.2, 9.5), (0, 4.4, 0), MARBLE, bev=.35)
    brick(m, (12, .8, 12), (0, 3.1, 0), GOLD)
    brick(m, (5.6, 1.3, .5), (0, 4.6, -4.9), SKY)


def hero(m, dress=False, hair=SHADE, cloth=ROYAL):
    if dress:
        block(m, (7.2, 9.6, 5.8), (0, 4.8, 0), MARBLE, top=(.72, .72), bev=.5)
        for k in (-1, 0, 1):
            brick(m, (1, 8.6, .7), (k * 2, 4.4, -2.5), WHITE, (-5, 0, k * -4))
    else:
        for s in (-1, 1):
            z = s * .8
            block(m, (2.4, 6.8, 2.7), (s * 1.75, 3.6, z), WHITE, bev=.35)
            brick(m, (2.8, 2.6, 3), (s * 1.75, 2.5, z), GOLD)
            brick(m, (2.7, .9, 3.6), (s * 1.75, .5, z - .5), BRONZE)
        for k in range(5):                          # skirt of straps
            brick(m, (1.5, 3.6, 4.4), ((k - 2) * 1.32, 7.7, 0), (cloth, CREAM)[k % 2], (0, 0, (k - 2) * 4))
    block(m, (6, 1, 4.5), (0, 9.8, 0), GOLD, bev=.2)
    block(m, (5.6, 6.2, 3.8), (0, 13, 0), WHITE, top=(1.25, 1.05), bev=.7)
    for s in (-1, 1):
        brick(m, (2.8, 2.2, .7), (s * 1.6, 14, -2.1), MARBLE)
    with m.push((0, 16.2, 0)):
        head(m, WHITE, hair)


def arm(m, *points):
    for a, b in zip(points, points[1:]):
        m.beam(a, b, 1.9, color=WHITE, edges=False, bev=.3)


m = Model("olympus_hero0", 21)                      # warrior with helmet, spear and shield
pedestal(m)
with m.push((0, 6, 0), scale=1.0435):
    hero(m, hair=None)
    block(m, (4.4, 2.2, 4.5), (0, 19.9, .1), GOLD, top=.8, bev=.6)
    brick(m, (.8, 2.4, .5), (0, 18.3, -2.2), GOLD)
    for s in (-1, 1):
        brick(m, (.9, 3, 2.6), (s * 2, 17.8, -.9), GOLD)
    for k in range(4):
        brick(m, (1, 2.6, 1.7), (0, 22 - abs(k - 1) * .5 - (k == 3) * .8, -1.9 + k * 1.5), ROYAL, (-24 + k * 16, 0, 0))
    arm(m, (3.9, 14.6, 0), (5, 10.4, -1.8))
    stick(m, (5, .2, -2), (5, 21, -2), .6, BRONZE)
    m.spike((5, 20.6, -2), (5, 25, -2), 1.7, .7, SKY, belly=.3)
    arm(m, (-3.9, 14.6, 0), (-4.6, 11, -2.6))
    m.drum(4.2, .9, (-4.4, 10.6, -3.4), GOLD, (90, 0, 0), sides=10, bev=.25)
    m.drum(3.1, .9, (-4.4, 10.6, -3.7), ROYAL, (90, 0, 0), sides=10, bev=.1)
    bolt(m, (-4.4, 10.6, -4.3), 4.4, GOLD, deep=.1)
    block(m, (5.6, 12, .8), (0, 9.6, 2.9), ROYAL, (-7, 0, 0), top=.9, bev=.2)
m = Model("olympus_hero1", 22)                      # goddess with a laurel wreath
pedestal(m)
with m.push((0, 6, 0), scale=1.0435):
    hero(m, True, GOLD)
    block(m, (2.6, 6, 1.6), (0, 15.4, 2.3), GOLD, bev=.4)
    m.gem((2, 2, 2), (0, 20.4, 2), GOLD, sides=6)
    brick(m, (7.4, 1.2, 4.6), (0, 13, 0), ROYAL, (0, 0, 38))
    arm(m, (3.9, 14.8, 0), (6.4, 19.8, -.6))
    arm(m, (-3.9, 14.8, 0), (-4.8, 10.6, -2.4))
    laurel(m, (6.6, 23.2, -.6), 2.2, GOLD, leaves=8, size=1)
    m.drum(1.1, 2.2, (-4.9, 11, -3.4), CLAY, sides=6, top=1.3, bev=0)
    for s in (-1, 1):                               # small wings
        for k in range(3):
            m.spike((s * 1.4, 14.6, 2.2), (s * (8 - k * 1.3), 17.4 - k * 3, 4), 2.2, .7, (WHITE, CREAM, SHADE)[k], belly=.5)
m = Model("olympus_hero2", 23)                      # athlete with his disc
pedestal(m)
with m.push((0, 6, 0), scale=1.0435):
    hero(m, False, BRONZE, CLAY)
    arm(m, (3.6, 15, 0), (7.4, 17.6, 2))
    m.drum(2.8, .9, (8, 18.8, 1.4), GOLD, (90, 0, 0), sides=9, bev=.25)
    m.drum(1.3, 1.1, (8, 18.8, 1.2), AMBER, (90, 0, 0), sides=7, bev=.1)
    arm(m, (-3.6, 15, 0), (-6.6, 12, -3))
    brick(m, (1.5, 8.6, 4.5), (0, 13, 0), CLAY, (0, 0, 42))
    laurel(m, (0, 20, 0), 2.5, LEAF, (90, 0, 0), leaves=8, size=1)
m = Model("olympus_hero3", 24)                      # messenger with winged shoes
pedestal(m)
with m.push((0, 6, 0), scale=1.0435):
    hero(m, False, None, BERRY)
    block(m, (5, 1, 5), (0, 20, 0), GOLD, bev=.25)
    m.gem((3.8, 2, 3.8), (0, 20.9, 0), GOLD, sides=8)
    for s in (-1, 1):
        for k in range(2):
            m.spike((s * 2, 20.6 - k * .7, 0), (s * (5.4 - k), 23.4 - k * 1.8, 1.4), 1.5, .5, (WHITE, CREAM)[k], belly=.5)
            m.spike((s * 3, 1.6 + k * .8, s * .8), (s * (5.2 - k * .8), 3.6 + k, s * .8 + 1.6), 1.1, .4, WHITE, belly=.5)
        m.spike((5.4, 20.4, -1.4), (5.4 + s * 3.4, 23, -1.4), 1.5, .5, WHITE, belly=.5)
    arm(m, (3.8, 14.8, 0), (5.4, 13.6, -1.4))
    stick(m, (5.4, 8.4, -1.4), (5.4, 21.6, -1.4), .6, GOLD)
    for k in range(4):                              # two snakes
        t = 1 if k % 2 else -1
        stick(m, (5.4 - t, 15 + k * 1.5, -1.8), (5.4 + t, 16.5 + k * 1.5, -1.8), .55, BRONZE)
    m.gem((1.7, 1.9, 1.7), (5.4, 22.4, -1.4), SKY, sides=5)
    arm(m, (-3.8, 14.8, 0), (-6.4, 17.8, -1.6))

# ---- round temple: radius 17, 36 high
m = Model("olympus_tholos", 31, reach=8, ao=.8)
for i in range(3):
    m.drum(17 - i * 1.6, 1.12, (0, .55 + i * 1.1, 0), (SHADE, WHITE, MARBLE)[i], sides=14, bev=0)
for i in range(6):
    x, _, z = polar(180 - math.degrees((i + 1) / 6 * math.tau + .39), 11.4)
    tube(m, 1.35, 18.8, (x, 12.6, z), WHITE, 6, .88)
    m.drum(1.7, .9, (x, 4, z), GOLD, sides=6, bev=0)
    tube(m, 1.28, 2, (x, 22.8, z), GOLD, 6, 1.5)
m.drum(14, 2.2, (0, 24.5, 0), MARBLE, sides=12, bev=0)
m.drum(14.3, .8, (0, 24.5, 0), ROYAL, sides=12, bev=0)
for i in range(3):
    m.drum((12.9, 11.8, 8.8)[i], (2.6, 2.8, 2.6)[i], (0, (26.6, 29.2, 31.8)[i], 0), (GOLD, BRONZE, GOLD)[i], sides=12, top=(.93, .76, .3)[i], bev=0)
for k in range(6):
    m.spike(polar(k * 60, 13.4, 25.6), polar(k * 60, 14.6, 29.6), 2.2, 1.4, GOLD, belly=.3)
m.spike((0, 32.8, 0), (0, 38.4, 0), 2.6, color=AMBER, belly=.3)
m.drum(2.3, 3.2, (0, 4.8, 0), MARBLE, sides=8, top=.86)
m.drum(2, .8, (0, 6.5, 0), GOLD, sides=8, top=1.3, bev=0)

# ---- half round ruin: radius 18, 32 high, open to the front
m = Model("olympus_ruin", 33, reach=8, ao=.8)
m.drum(18, .8, (0, .2, 0), SHADE, sides=14, bev=0)
m.drum(16, .8, (0, .5, 0), MARBLE, sides=14, bev=0)
tops = []
for i, share in enumerate((.34, 1, 1, .62, 1, 1)):
    a = (i - 2.5) * .66
    x, z = math.sin(a) * 14, math.cos(a) * 14
    if share == 1:
        pillar(m, (x, .9, z), 32, 1.75, 7)
    else:
        brick(m, (5, 1.4, 5), (x, 1.6, z), SHADE)
        m.drum(1.7, 32 * share - 2, (x, 16 * share + 1, z), WHITE, sides=7, bev=0)
        m.rock((2.6, 2.4, 2.4), (x, 32 * share - .6, z), MARBLE, (12, 20, 14), edges=False, top=.6)
    tops.append((x, 32.9, z))
for a, b in ((1, 2), (4, 5)):
    p, q = V(tops[a]), V(tops[b])
    with m.push((p + q) / 2, (0, -math.degrees(math.atan2(q.z - p.z, q.x - p.x)), 0)):
        block(m, ((q - p).length + 4, 2.8, 3.4), (0, 1.3, 0), MARBLE, bev=.3)
        block(m, ((q - p).length + 5.4, 1.2, 4.4), (0, 3.2, 0), GOLD, bev=.2)
for k in range(6):
    x, _, z = polar(150 + k * 14, 14.6)
    m.spike((x, 31 - k % 2 * 14, z), (x * .96, 22 - k % 2 * 12, z * .96), 2, .8, (OLIVE, LEAF, MOSS)[k % 3], belly=.2)
m.drum(1.7, 8, (-5, 2, -4), WHITE, Matrix.Rotation(.5, 4, "Y") @ Matrix.Rotation(math.pi / 2, 4, "Z"), sides=7, bev=0)
m.drum(1.7, 5, (6, 2, -7), MARBLE, Matrix.Rotation(2.2, 4, "Y") @ Matrix.Rotation(math.pi / 2, 4, "Z"), sides=7, bev=0)
block(m, (8, 2.4, 3.4), (1, 1.6, 3), MARBLE, (14, 29, 6), bev=.3)
bolt(m, (1, 1.05, -2), 7, SKY, (90, 0, 30), .05)

# ---- the wooden horse: 46 high, 27 long
m = Model("olympus_horse", 35)
for k in range(3):
    block(m, (5.1, 2, 27), ((k - 1) * 5, 4.6 + k % 2 * .12, 0), (PLANK, WOOD)[k % 2], bev=.2)
for s in (-1, 1):
    for z in (-9, 9):
        m.drum(3.5, 1.9, (s * 8.1, 3.3, z), WOOD, (0, 0, 90), sides=10, bev=.25)
        m.drum(1.4, 2.6, (s * 8.1, 3.3, z), GOLD, (0, 0, 90), sides=6, bev=0)
        brick(m, (2.1, 6.4, .9), (s * 8.1, 3.3, z), DARKWOOD, (45, 0, 0))
    for z in (-7.4, 7.4):
        block(m, (3.6, 13, 4), (s * 4.4, 11.4, z), WOOD, top=(1.1, 1.3), bev=.4)
        brick(m, (4.2, 2, 4.8), (s * 4.4, 7, z), GOLD)
for i in range(3):                                  # barrel of planks
    m.box((12.4 - abs(i - 1) * -.8 - (i == 2) * 2.4, 3.8, 23 - (i != 1) * 1.6), (0, 18.4 + i * 3.7, 0), (PLANK, WOOD, PLANK)[i], bev=.7, edges=i != 1)
for z in (-8, 0, 8):
    block(m, (14, 11.8, 1.3), (0, 22, z), DARKWOOD, bev=.4)
    for s in (-1, 1):
        brick(m, (.5, .9, .9), (s * 7, 25, z), GOLD)
        brick(m, (.5, .9, .9), (s * 7, 19, z), GOLD)
for s in (-1, 1):                                   # hatch with light
    brick(m, (.5, 5.4, 5), (s * 6.8, 21.6, 4), AMBER)
    brick(m, (.9, .8, 6.6), (s * 6.9, 24.7, 4), GOLD)
    brick(m, (.9, .8, 6.6), (s * 6.9, 18.5, 4), GOLD)
m.box((7, 17, 8), (0, 31, -11), WOOD, (-25.8, 0, 0), edges=False, bev=.9, top=(.86, .8))
block(m, (8, 2, 9), (0, 27.6, -9.6), GOLD, (-25.8, 0, 0), bev=.3)
m.box((6.4, 6.6, 7), (0, 40.4, -15.4), WOOD, (-18, 0, 0), bev=.9)
m.box((5.2, 5, 6.6), (0, 38.4, -20.6), PLANK, (-18, 0, 0), edges=False, bev=.7)
block(m, (5.8, 1.6, 1.8), (0, 37, -23.6), GOLD, (-18, 0, 0), bev=.3)
for i in range(5):
    block(m, (2, 4.8, 4), (0, 44 - i * 4.3, -12.2 + i * 1.9), (DARKWOOD, CLAY)[i % 2], (23, 0, 0), bev=.3)
for s in (-1, 1):
    m.spike((s * 2.2, 42.6, -13.6), (s * 2.7, 47.6, -13.2), 1.9, color=DARKWOOD, belly=.2)
    brick(m, (.5, 1.7, 1.9), (s * 3.2, 41.2, -17), SKY)
    stick(m, (s * 3, 38, -22), (s * 3.9, 31, -10), .5, GOLD)
m.chain(DARKWOOD, [(0, 25, 11.6, 2.6), (0, 21, 14.6, 3), (0, 15, 15.4, 2.2), (0, 10, 17.6, 0)], CLAY, edges=False)
for k in range(4):                                  # ladder to the hatch
    brick(m, (.5, .5, 2.6), (9.1 - k * .6, 3 + k * 4.4, 4), DARKWOOD)
for z in (2.7, 5.3):
    stick(m, (9.8, .2, z), (7, 19, z), .5, WOOD)

# ---- floating rock with a temple: radius 24, its top is at 3.2
m = Model("olympus_island", 37, ground=False, reach=10)
for i, (r, y, h) in enumerate(((21, -5.6, 9), (15, -15, 11), (8.6, -26, 12))):
    m.drum(r, h, (0, y, 0), ("a8aee0", STONE, "848cc4")[i], (180, i * 25, 0), sides=7, top=.72, bev=0)
m.spike((0, -30, 0), (1, -41, 0), 11, color="848cc4", belly=.05)
for k in range(5):
    a = k * 72 + 20
    m.spike(polar(a, 17, -1), polar(a, 13, -17 - k % 2 * 6), 9, 7, (STONE, "a8aee0")[k % 2], belly=.1)
m.drum(24, 3.4, (0, .6, 0), MARBLE, sides=14, bev=0)
m.drum(24.5, .9, (0, .9, 0), GOLD, sides=14, bev=0)
m.drum(23.2, 1.2, (0, 2.6, 0), LEAF, sides=14, bev=0)
with m.push((0, 3.2, 3.8)):
    for i in range(2):
        block(m, (29 - i * 2.4, 1.9, 25 - i * 2.4), (0, 1 + i * 1.9, 0), (SHADE, WHITE)[i], bev=.25)
    for k in range(4):
        x = (k / 3 - .5) * 20.6
        tube(m, 1.55, 13, (x, 10.3, -9), WHITE, 6, .88)
        brick(m, (4, 1.2, 4), (x, 16.2, -9), GOLD)
        brick(m, (3.8, 1, 3.8), (x, 4.2, -9), GOLD)
    for s in (-1, 1):
        tube(m, 1.55, 13, (s * 10.3, 10.3, 0), WHITE, 6, .88)
    block(m, (18, 13, 14), (0, 10.3, 3), SHADE, bev=.3)
    brick(m, (6.6, 11, 1), (0, 9, -4), GOLD)
    brick(m, (4.8, 10, 1), (0, 8.6, -4.3), AMBER)
    block(m, (25.6, 2.4, 22.6), (0, 18, 0), MARBLE, bev=.3)
    brick(m, (26.2, .8, 23.2), (0, 18.4, 0), ROYAL)
    gable(m, (0, 19.2, 0), 27.4, 6.4, 24, WHITE, GOLD, ROYAL)
    m.drum(1.4, .8, (0, 21.3, -12.8), AMBER, (90, 0, 0), sides=7, bev=0)
for x, z, h in ((-17, -7, 1), (17.4, -2, .8)):      # cypresses
    m.drum(.7, 3, (x, 4, z), BARK, sides=5, bev=0)
    m.spike((x, 4.6, z), (x, 4.6 + 14 * h, z), 5 * h, color=MOSS, belly=.25, sides=6)
for k in range(3):
    block(m, (3.4, 2.2, 3), polar(20 + k * 30, 19, 4), (OLIVE, MOSS)[k % 2], (0, k * 30, 0), bev=.6, top=.7)

# ---- lyre: 38 high
m = Model("olympus_harp", 39)
m.drum(8.8, 1.6, (0, .8, 0), SHADE, sides=12, bev=0)
m.drum(7.2, 1.5, (0, 2.3, 0), WHITE, sides=12, bev=0)
m.box((13.4, 8, 4.4), (0, 7.4, 0), GOLD, bev=1.4, top=(.8, .9))
m.plate([(-4.4, -2.4), (4.4, -2.4), (5, 1), (3, 2.8), (-3, 2.8), (-5, 1)], .8, (0, 7.4, -2.2), ROYAL)
m.drum(1.7, .8, (0, 7.4, -2.7), AMBER, (90, 0, 0), sides=8, bev=0)
for s in (-1, 1):
    m.chain(GOLD, [(s * 5.3, 8.6, 0, 3.4), (s * 11, 15, 0, 3), (s * 10.2, 22.4, 0, 2.6), (s * 6.6, 29, 0, 2.3), (s * 9.2, 35.4, 0, 2)], BRONZE, edges=False)
    m.drum(2.5, 2.8, (s * 9.4, 36, 0), BRONZE, (90, 0, 0), sides=8, bev=0)
    m.drum(1.2, 3.4, (s * 9.4, 36, 0), GOLD, (90, 0, 0), sides=6, bev=0)
    for k in range(3):
        m.spike((s * (9.4 - k * .6), 20 + k * 3, -1), (s * (13 - k * .6), 23.4 + k * 3, -1.6), 1.8, .7, (LEAF, OLIVE)[k % 2], belly=.4)
block(m, (18.4, 1.9, 2.6), (0, 29.7, 0), GOLD, bev=.4)
for k in range(-3, 4):
    stick(m, (k, 9.6, -.9), (k * 1.37, 29.6, -.9), .34, SKY if k % 2 else AMBER)
    brick(m, (.8, 1.2, 1), (k * 1.37, 30.8, -.6), ROYAL)

# ---- Atlas: 44 high, disc of radius 11
m = Model("olympus_atlas", 41)
m.drum(11, 2.4, (0, 1.2, 0), SHADE, sides=12, bev=0)
m.drum(11.3, .7, (0, 1.6, 0), GOLD, sides=12, bev=0)
for k in range(4):
    m.rock((4, 2.4, 3.4), polar(k * 90 + 45, 8, 2), STONE, (0, k * 50, 0), edges=False)
with m.push((0, 2.2, 0), scale=1.1):
    block(m, (4, 4, 9), (3.6, 2, 2), MARBLE, bev=.7)
    block(m, (4.4, 7.4, 4.2), (3.6, 5, -1.4), WHITE, (18, 0, 0), bev=.6)
    block(m, (3.9, 8.8, 3.9), (-3.8, 4.4, -4.6), MARBLE, bev=.6)
    block(m, (4.4, 4.2, 8.8), (-3.8, 8.4, -1.6), WHITE, bev=.7)
    brick(m, (4.4, 2.4, 4.4), (-3.8, 3, -4.6), GOLD)
    block(m, (10, 4.4, 6.8), (0, 9.6, .6), ROYAL, bev=.6)
    for k in range(3):
        brick(m, (1.6, 5, .7), ((k - 1) * 2.6, 8, -3.2), (CREAM, GOLD)[k % 2], (-6, 0, (k - 1) * 6))
    block(m, (10, 1.3, 6.8), (0, 11.8, .5), GOLD, bev=.25)
    m.box((9, 8.6, 5.8), (0, 16, -.6), WHITE, (-12, 0, 0), bev=1, top=(1.25, 1))
    for s in (-1, 1):
        block(m, (4.4, 3, 1), (s * 2.5, 18, -3.9), MARBLE, (-12, 0, 0), bev=.35)
        for k in range(2):
            brick(m, (2, 1.5, .6), (s * 1.2, 15 - k * 1.8, -3.7 + k * .4), MARBLE, (-12, 0, 0))
        m.beam((s * 5.4, 18.6, 0), (s * 10.4, 21, 0), 3.5, color=WHITE, edges=False)
        m.beam((s * 10, 20, 0), (s * 8.4, 26.8, 0), 3.1, color=MARBLE, edges=False)
        brick(m, (3.8, 1.8, 3.8), (s * 9.3, 23, 0), GOLD, (0, 0, s * 14))
    with m.push((0, 18.6, -4), (-18, 0, 0), 1.25):
        head(m, WHITE, SHADE)
        block(m, (3.2, 2.8, 1.6), (0, -.2, -1.7), SHADE, top=1.1, bev=.4)
    for k in range(3):                              # the globe: night blue, bound with gold
        m.drum((7.4, 9.5, 7.4)[k], (5.6, 7.6, 5.6)[k], (0, (24.6, 31, 37.4)[k], 1), (DEEP, "3c56b8", ROYAL)[k], (180 if k == 0 else 0, 0, 0), sides=10, top=(.5, 1, .5)[k], bev=(0, 0, 0)[k])
    m.ring(9.7, .8, 1.5, (0, 31, 1), GOLD, (20, 0, 12), sides=10, bev=0)
    m.ring(9.9, .8, 1.1, (0, 31, 1), BRONZE, (80, 0, 30), sides=10, bev=0)
    for k in range(6):
        a, y = k * 60 + 10, 27 + k % 4 * 2.6
        m.gem((1.5, 1.7, .8), tuple(p + q for p, q in zip(polar(a, 9.5 if abs(y - 31) < 4 else 8.4, y), (0, 0, 1))), AMBER if k % 3 == 0 else SKY, (0, -a, 0), sides=4)


# ---- two vases: the big one is 26 high, the other has spilled its gold
def amphora(m, high, body, band, sides=8):
    with m.push(scale=high):
        m.drum(.14, .07, (0, .035, 0), band, sides=sides, bev=0)
        m.drum(.1, .25, (0, .19, 0), body, sides=sides, top=2.9, bev=0)
        m.drum(.3, .12, (0, .37, 0), CREAM, sides=sides, top=1.03, bev=0)
        m.drum(.31, .05, (0, .455, 0), GOLD, sides=sides, bev=0)
        m.drum(.305, .2, (0, .58, 0), body, sides=sides, top=.42, bev=0)
        m.drum(.095, .18, (0, .77, 0), band, sides=sides, bev=0)
        m.drum(.11, .07, (0, .885, 0), GOLD, sides=sides, top=1.5, bev=0)
        for s in (-1, 1):
            stick(m, (s * .09, .85, 0), (s * .27, .8, 0), .045, band)
            stick(m, (s * .26, .82, 0), (s * .24, .56, 0), .045, band)


m = Model("olympus_amphora", 43)
with m.push((2.5, 0, 2)):
    amphora(m, 26, CLAY, INK, 10)
    for k in range(4):                              # a dance of little black figures
        a = k * 72 - 72
        with m.push(polar(a, 7.9, 9.4), (0, -a, 0)):
            block(m, (1, 1.7, .5), (0, 0, 0), INK, bev=.2)
            brick(m, (.7, .7, .5), (0, 1.2, 0), INK)
with m.push((5, 4.84, -5.5), Matrix.Rotation(.3, 4, "Y") @ Matrix.Rotation(1.5, 4, "Z")):
    amphora(m, 16, ROYAL, INK)
for k in range(7):
    x, z = -9.5 - k % 3 * 2.2, -8.4 + k * 1.3
    m.drum(1.4, .45, (x, .3 + k % 2 * .35, z), GOLD if k % 3 else AMBER, (k % 2 * 16, k * 40, 0), sides=7, bev=0)

# ---- fountain of Poseidon: radius 17, 32 high. The falling water is a part of the server
m = Model("olympus_fountain", 45, reach=9)
m.ring(16, 2.2, 2.9, (0, 1.4, 0), MARBLE, sides=14, color2=WHITE, bev=0)
m.drum(16.9, .8, (0, 1.5, 0), GOLD, sides=14, bev=0)
m.drum(15.2, 2.46, (0, 1.23, 0), WATER, sides=14, bev=0)
m.drum(2.5, 15, (0, 8.5, 0), WHITE, sides=8, top=.8, bev=0)
for w, y in ((9.5, 8.96), (5.4, 16)):
    m.drum(w * .45, 2.2, (0, y - 1.2, 0), SHADE, sides=10, top=2.1, bev=0)
    m.drum(w, 1.2, (0, y + .1, 0), GOLD, sides=10, bev=0)
    m.drum(w * .88, .5, (0, y + .6, 0), SKY if w < 6 else WATER, sides=10, bev=0)
m.beam((0, 15, 0), (0, 27, 0), 1.3, color=GOLD, edges=False)
block(m, (9.4, 1.4, 1.5), (0, 24.8, 0), GOLD, bev=.3)
for k in (-1, 0, 1):
    m.beam((k * 4.1, 24.8, 0), (k * 4.1, 28, 0), 1.1, color=BRONZE, edges=False)
    m.spike((k * 4.1, 27.6, 0), (k * 4.1, 33.6 - abs(k) * 1.4, 0), 2.3, 1.3, GOLD, belly=.2)
for k in range(3):                                  # dolphins
    a = k * 120 + 60
    with m.push(polar(a, 11.6, 2.2), (0, -a, 0)):
        m.chain(ROYAL, [(0, 0, 3, 1.4), (0, 2.8, 1.6, 2.2), (0, 3.6, -1, 2), (0, 2.6, -3, 1.4)], edges=False)
        m.spike((0, 4.2, .6), (0, 6, 1.6), 1, 1.4, DEEP, belly=.1)
        block(m, (.8, .8, 1.6), (0, 2.2, -3.8), CREAM, bev=.2)

m = Model("olympus_tree", 47)                       # old olive tree, 21 high
pts = [(0, -.4, 0), (1.5, 4.2, 0), (-.6, 8.4, .8), (1, 13, 0)]
for k in range(3):
    m.beam(pts[k], pts[k + 1], 2.9 - k * .5, color=(BARK, "a07e60", BARK)[k], end=.85, edges=False)
m.beam((-.2, 8, .6), (-4.6, 13.4, -1), 1.4, color="a07e60", end=.7, edges=False)
for k in range(4):
    m.spike(polar(k * 90 + 20, .8, 1.6), polar(k * 90 + 20, 3, -.2), 1.5, color=BARK, belly=.1)
for k, (x, y, z, s) in enumerate(((0, 16.8, 0, 9.4), (5.6, 13.9, 1.7, 7), (-5.2, 14.7, -1.7, 7.4), (.6, 13.9, -5.6, 6.6), (-.8, 14.2, 5.6, 6.2))):
    m.box((s, s * .68, s), (x, y, z), (OLIVE, LEAF, MOSS, LEAF, OLIVE)[k], (k * 7, k * 50, 9), bev=s * .2, edges=k == 0, top=.85)
for k in range(5):
    m.gem((1, 1.2, 1), polar(k * 72, 5.6 + k % 2 * 2.6, 11.8 + k % 3), (BERRY, GOLD)[k % 2], sides=5)

# ---- chariot of the sun: wheels of radius 5
m = Model("olympus_chariot", 49)
for s in (-1, 1):
    m.ring(4.5, 1.1, 1.2, (s * 7.4, 5, 3), GOLD, (0, 0, 90), sides=10, bev=0)
    for k in range(3):
        brick(m, (.7, 8.4, .8), (s * 7.4, 5, 3), BRONZE, (k * 60, 0, 0))
    m.drum(1.3, 2, (s * 7.5, 5, 3), ROYAL, (0, 0, 90), sides=6, bev=0)
    block(m, (1.1, 6, 10), (s * 5.4, 9.4, 3), WHITE, top=(1, .8), bev=.3)
    brick(m, (1.5, 1, 9), (s * 5.6, 12.6, 3), GOLD)
    brick(m, (1.3, 1.2, 10.4), (s * 5.5, 7, 3), ROYAL)
    for k in range(4):                              # wings
        m.spike((s * 6.4, 9 + k * 1.3, 4), (s * (7.6 + k * .3), 11.6 + k * 2.6, 14 - k * 1.6), 3.6, .9, (WHITE, GOLD)[k % 2], belly=.55, roll=90)
    bolt(m, (s * 6, 9.8, 2.4), 4.4, GOLD, (0, 90, 0), .12)
block(m, (11, 1.3, 10), (0, 6, 3), GOLD, bev=.3)
block(m, (11.4, 7.4, 1.4), (0, 9.6, -2), ROYAL, top=(.86, 1), bev=.4)
block(m, (11, 1.1, 2), (0, 13.3, -2), GOLD, bev=.3)
m.drum(2.4, .8, (0, 9.5, -2.9), AMBER, (90, 0, 0), sides=8, bev=0)
m.beam((0, 5.8, -2), (0, 4.9, -13), 1.2, color=GOLD, edges=False)
block(m, (8.4, 1, 1), (0, 5, -12.8), BRONZE, bev=.2)
for s in (-1, 1):
    m.spike((s * 4, 5, -12.8), (s * 5, 7, -14), 1, color=GOLD)
with m.push((0, 14.6, 3), (90, 0, 0)):              # the sun rides in it
    m.drum(4.6, 2.6, (0, 0, 0), GOLD, sides=12, bev=0)
    m.drum(3.6, 3.2, (0, 0, 0), AMBER, sides=12, bev=0)
    for k in range(10):
        m.spike(polar(k * 36, 4.4), polar(k * 36, 9.4 if k % 2 else 7), 1.8, 1, GOLD, belly=.1)

# ---- clouds: 20 wide, 10 high, 11 deep, their middle is the origin
m = Model("olympus_cloud1", 51, ground=False)
cloud(m, ((0, .6, 0, 9.4), (-5.4, -1.4, -.6, 7), (5.6, -1, .4, 7.4), (2, -1.8, -3.4, 5.6), (-8.4, -2.8, .6, 4.6), (9, -2.8, -.6, 4.4), (-2, 2.6, 1.6, 5.6)))
m = Model("olympus_cloud2", 53, ground=False)
cloud(m, ((-1.6, .8, 0, 9), (4.4, -.8, -.6, 7.8), (-6.4, -1.4, .6, 6.6), (-1, -2, -3.6, 5.4), (8.8, -2.6, .4, 4.6), (2.4, 2.8, 1.4, 5.2)), (ROSE, WHITE, CREAM))
m = Model("olympus_storm", 55, ground=False)        # 120 wide, with two bolts
cloud(m, ((0, 4, 0, 50), (-32, -3, 4, 40), (34, -2, -2, 42), (10, -8, -16, 32), (-54, -8, 0, 26), (56, -9, 2, 24), (-14, 14, 6, 30)), ("7478b4", "5c60a0", "8c90c8"))
bolt(m, (14, -44, -14), 62, SKY, (0, 0, 8), .07)
bolt(m, (-30, -34, -8), 38, SKY, (0, 14, -14), .09)

# ---- a bowl of fire on a column: 17 high
m = Model("olympus_brazier", 57)
pillar(m, (0, 0, 0), 14, 1.75, 8, False)
m.drum(2.3, 2, (0, 14.6, 0), BRONZE, sides=9, top=1.6, bev=0)
m.drum(3.9, 1, (0, 16, 0), GOLD, sides=9, bev=.2)
m.drum(3, .4, (0, 16.5, 0), AMBER, sides=9, bev=0)
for k in range(3):
    a = k * 120
    m.chain(GOLD, [polar(a, 2, 12.6) + (1,), polar(a, 4.6, 14.4) + (.9,), polar(a, 4.8, 18.6) + (0,)], edges=False)
laurel(m, (0, 8, -1.8), 1.5, GOLD, leaves=8, size=1)

# ---- theatre: radius 17.6, seats at the back (+z), the stage in front
m = Model("olympus_theatre", 59, reach=7)
m.drum(17.6, .7, (0, .06, 0), SHADE, sides=14, bev=0)
m.drum(7.4, .8, (0, .3, 0), WHITE, sides=12, bev=0)
m.drum(4, .3, (0, .74, 0), ROYAL, sides=10, bev=0)
bolt(m, (0, .95, 0), 5.4, AMBER, (90, 0, 0), .04)
for t in range(3):
    r, h = 9.4 + t * 3.2, 2 + t * 1.9
    for i in range(-2, 3):
        a = i * .62
        x, z = math.sin(a) * r, math.cos(a) * r
        block(m, (r * .66, h, 3.4), (x, h / 2 + .2, z), ((MARBLE, WHITE) if t != 1 else (WHITE, MARBLE))[i % 2], (0, math.degrees(a), 0), bev=.25)
        if t != 1 and i in (-1, 1) or t == 1 and i == 0:
            brick(m, (r * .4, .3, 2), (x, h + .3, z), (ROYAL, CLAY)[(t + i) % 2], (0, math.degrees(a), 0))
for i in (-1, 0, 1):
    pillar(m, (i * 8, .4, -10.5 - (1 - abs(i)) * 3), 14, 1.3, 7, True)
block(m, (20.6, 1.7, 2.8), (0, 15.2, -12), GOLD, bev=.3)
gable(m, (0, 16, -12), 21, 4, 3, WHITE, None, ROYAL)
for s in (-1, 1):                                   # the laughing and the crying mask
    with m.push((s * 4, 8, -11.6), (0, 180, 0)):
        m.plate([(-2.5, 2.4), (2.5, 2.4), (2.7, -.4), (1.2, -3), (-1.2, -3), (-2.7, -.4)], 1, (0, 0, 0), GOLD if s < 0 else WHITE, bev=.25)
        for x in (-1, 1):
            brick(m, (1.3, .8, .4), (x * 1.15, .9, -.55), INK, (0, 0, x * s * 20))
            brick(m, (1.3, .6, .4), (x * .7, -1.2 - s * .1, -.55), INK, (0, 0, x * -s * 28))
        brick(m, (4.6, .8, 1.2), (0, 2.6, 0), LEAF)
    block(m, (2.6, 13, .7), (s * 8, 7.6, -9.2 - .2), (CLAY, ROYAL)[s > 0], bev=.2)

# ---- oracle: radius 7, bowl at 10.6
m = Model("olympus_oracle", 61)
m.drum(7, 1.2, (0, .5, 0), SHADE, sides=10, bev=0)
m.drum(5.4, 1.2, (0, 1.5, 0), WHITE, sides=10, bev=0)
m.crack([(-3.4, 2.1, 2), (-.8, 2.1, .6), (.6, 2.1, -.8), (3, 2.1, -2.2)], 1.5, "d8a0ff*", high=.12)
for i in range(3):
    a = 180 - math.degrees(i * 2.1)
    m.chain(GOLD, [polar(a + 180, 2.2, 9.4) + (1,), polar(a + 180, 3.9, 6) + (.9,), polar(a + 180, 3.4, 3) + (.8,), polar(a + 180, 4.4, 1.9) + (1,)], BRONZE, edges=False)
m.drum(2.2, 2, (0, 9.4, 0), BRONZE, sides=9, top=1.5, bev=0)
m.drum(3.5, .7, (0, 10.4, 0), GOLD, sides=9, bev=0)
m.drum(2.7, .3, (0, 10.7, 0), "d8a0ff*", sides=9, bev=0)
for k in range(3):                                  # snakes look over the rim
    a = k * 120 + 60
    m.chain(MOSS, [polar(a, 3.2, 8.6) + (.9,), polar(a + 14, 4.6, 10.4) + (.9,), polar(a, 4.2, 12.6) + (.8,), polar(a, 5.8, 12.8) + (1.1,)], OLIVE, edges=False)
    with m.push(polar(a, 5.3, 13.3), (0, -a, 0)):
        brick(m, (1.3, .4, .4), (0, 0, 0), AMBER)

# ---- owl of Athena, its feet are the origin, 11 high
m = Model("olympus_owl", 63)
m.box((5.4, 6.4, 4.8), (0, 3.4, 0), GOLD, bev=1.1, top=.9)
for k in range(3):
    for j in range(3 - k % 2):
        m.spike(((j - (2 - k % 2) / 2) * 1.2, 5.2 - k * 1.3, -2.3), ((j - (2 - k % 2) / 2) * 1.2, 3.6 - k * 1.3, -2.8), 1.1, .5, (CREAM, WHITE)[k % 2], belly=.3)
m.box((6.2, 4.2, 5), (0, 8, -.2), GOLD, bev=.9)
for s in (-1, 1):
    m.drum(1.7, .8, (s * 1.45, 8.2, -2.7), CREAM, (90, 0, 0), sides=8, bev=.15)
    m.drum(1.05, .8, (s * 1.45, 8.2, -3.0), SKY, (90, 0, 0), sides=6, bev=0)
    brick(m, (.7, .9, .4), (s * 1.3, 8.2, -3.4), INK)
    m.spike((s * 2, 9.4, -.6), (s * 3.9, 12.6, -.4), 1.7, 1.1, BRONZE, belly=.2)
    block(m, (1.3, 5.8, 4.4), (s * 3, 3.8, .5), ROYAL, (-8, 0, s * 4), bev=.4, top=(1, .8))
    m.spike((s * 3, 2.4, 1.6), (s * 2.6, -1.4, 3), 1.5, 2.2, DEEP, belly=.1)
    for k in (-1, 0, 1):
        m.spike((s * 1.3 + k * .5, .5, -2.2), (s * 1.3 + k * .6, -.4, -3.2), .6, color=BRONZE, belly=.2)
m.spike((0, 7.8, -2.8), (0, 6, -3.6), 1.3, color=CLAY, belly=.1)

# ---- sundial: radius 11
m = Model("olympus_sundial", 65)
m.drum(11, .8, (0, .2, 0), SHADE, sides=14, bev=0)
m.drum(9.9, .8, (0, .6, 0), WHITE, sides=14, bev=0)
m.drum(5, .3, (0, 1.05, 0), ROYAL, sides=10, bev=0)
for k in range(8):
    m.spike(polar(k * 45, 1, 1.15), polar(k * 45, 5.6 if k % 2 else 6.8, 1.2), 1.7, .3, GOLD, roll=90 - k * 45 if 0 else 0, belly=.2)
for i in range(12):
    big = i % 3 == 0
    brick(m, (1.4 if big else .8, .35, 2.8 if big else 1.8), polar(-i * 30, 8.1, 1.05), AMBER if big else DEEP, (0, i * 30, 0))
m.solid([(x, y, z) for x in (-.5, .5) for y, z in ((.8, -4), (.8, 4), (8.8, 4))], [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], GOLD)
m.solid([(x, y, z) for x in (-.7, .7) for y, z in ((1.9, -1), (1.9, 3), (5.9, 3))], [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], BRONZE)
m.gem((2.2, 2.6, 2.2), (0, 9.6, 4), GOLD, sides=6)

m = Model("olympus_altar", 67)                      # 13 wide, top at 6.7
block(m, (13, 1.3, 9), (0, .6, 0), SHADE, bev=.25)
block(m, (9, 4.6, 5), (0, 3.4, 0), MARBLE, bev=.3)
block(m, (10.6, 1.1, 6.2), (0, 6.2, 0), WHITE, bev=.25)
for s in (-1, 1):
    m.chain(GOLD, [(s * 4.6, 6.8, -2.6, .9), (s * 5.9, 7.6, -3, .8), (s * 5.8, 9, -3, 0)], edges=False)
    laurel(m, (s * 3, 3.6, -2.7), 1.1, GOLD, leaves=8, size=1)
block(m, (3.2, 5, 6.6), (0, 4.5, 0), ROYAL, bev=.1)
m.spike((0, 2.2, -3.2), (0, .9, -3.3), 3.2, .4, GOLD, belly=.05)
for k, c in enumerate((BERRY, GOLD, OLIVE, "e8565c")):
    m.gem((1.7, 1.6, 1.7), (k * 1.7 - 4, 7.5, k % 2 * 1.5 - .7), c, (0, k * 30, 10), sides=6)
m.drum(.5, 1.2, (4, 7.4, .6), GOLD, sides=6, bev=0)
m.drum(.7, 1.4, (4, 8.6, .6), GOLD, sides=7, top=1.5, bev=0)
m.drum(.85, .2, (4, 9.25, .6), AMBER, sides=7, bev=0)

# ---- gates
m = Model("olympus_gatepost", 69, reach=12)         # 58 high, beside the way; fire on top at 53.7
block(m, (12.6, 3, 12.6), (0, 1.5, 0), SHADE, bev=.5)
m.box((9.6, 40, 9.6), (0, 22.9, 0), WHITE, top=.9, bev=.8)
for y, w in ((4.4, 10.8), (21.5, 10.4), (41, 10)):
    block(m, (w, 1.6, w), (0, y, 0), GOLD, bev=.3)
for f in (0, 180):
    with m.push((0, 0, 0), (0, f, 0)):
        block(m, (5.4, 13.4, .8), (0, 13, -4.6), ROYAL, bev=.25)
        bolt(m, (0, 13, -5.2), 11, AMBER, deep=.06)
        m.drum(3.2, 1, (0, 31, -4.5), GOLD, (90, 0, 0), sides=10, bev=0)
        m.drum(2.2, 1, (0, 31, -4.9), ROYAL, (90, 0, 0), sides=10, bev=0)
        for s in (-1, 1):
            for k in range(3):
                m.spike((s * 2.4, 31.6 - k * 1.4, -4.8), (s * (9 - k * 1.5), 36 - k * 3, -5), 2.2, .8, (WHITE, GOLD, CREAM)[k], belly=.5)
block(m, (14, 3, 14), (0, 44.4, 0), MARBLE, top=1.1, bev=.4)
gable(m, (0, 45.9, 0), 15.4, 5, 15.4, ROYAL, GOLD)
m.drum(4, 3.2, (0, 51.8, 0), BRONZE, sides=10, top=1.4, bev=0)
m.drum(5.8, 1, (0, 53, 0), GOLD, sides=10, bev=0)
m = Model("olympus_gate", 71, reach=10)             # span 50, 38 high, gable with a sun
for s in (-1, 1):
    with m.push((s * 25, 0, 0)):
        block(m, (10.4, 3, 10.4), (0, 1.5, 0), SHADE, bev=.4)
        m.box((7.6, 25.4, 7.6), (0, 15.4, 0), WHITE, top=.9, bev=.6)
        for y in (4, 26.6):
            block(m, (8.6, 1.3, 8.6), (0, y, 0), GOLD, bev=.25)
        for f in (0, 180):
            with m.push((0, 0, 0), (0, f, 0)):
                bolt(m, (0, 15, -3.9), 11, (SKY, AMBER)[s > 0], deep=.06)
        for k in range(3):                          # wing of the door
            x, z = -s * (3.7 - 4.7 * k / 2), -8.8 * k / 2
            stick(m, (x, .6, z - .4), (x, 20 - k % 2 * 2, z - .4), .9, GOLD)
            m.spike((x, 19.6 - k % 2 * 2, z - .4), (x, 23 - k % 2 * 2, z - .4), 1.5, color=BRONZE, belly=.2)
        for y in (3.6, 16):
            stick(m, (-s * 3.7, y, -.4), (s, y, -9.2), .8, BRONZE)
block(m, (64, 3.6, 9.4), (0, 29.8, 0), MARBLE, bev=.5)
brick(m, (64.8, 1.2, 10.2), (0, 29.8, 0), ROYAL)
gable(m, (0, 31.6, 0), 67, 6.6, 10, WHITE)
for f in (0, 180):
    with m.push((0, 31.6, 0), (0, f, 0)):
        for s in (-1, 1):
            stick(m, (s * 34, .4, -5), (0, 7.2, -5), 1.5, GOLD, None, True)
            for k in range(3):
                m.spike((s * 2.6, 3 - k * .7, -5.4), (s * (15 - k * 3.4), 3.4 - k * 1.1, -5.6), 1.9, .7, (GOLD, ROYAL, GOLD)[k], belly=.4)
        m.drum(2.3, 1, (0, 3, -5.2), AMBER, (90, 0, 0), sides=8, bev=.2)
for x, y in ((-33, 31.6), (0, 38), (33, 31.6)):
    m.spike((x, y, 0), (x, y + 6, 0), 3, color=GOLD, belly=.25)

# ---- row of columns on the rim: 65 wide, 41 high, stands on a golden ledge at y = 0
for ruin in (False, True):
    m = Model("olympus_arcade%d" % (ruin + 1), 73 + ruin, ground=False, open_back=False, reach=8, ao=.7)
    brick(m, (66, 1.6, 13.4), (0, 0, 0), GOLD)
    brick(m, (66.4, .8, 13.8), (0, -.9, 0), SHADE)
    for k in (-1, 0, 1):
        x = k * 21.7
        if ruin and k == -1:
            m.drum(2.4, 15, (x, 8.2, 0), WHITE, sides=7, bev=0)
            m.rock((3.6, 3.4, 3.4), (x, 15, 0), MARBLE, (10, 30, 12), edges=False, top=.6)
            m.drum(2.2, 8, (x + 9, 2.8, -3), MARBLE, (0, 24, 90), sides=7, bev=.2)
        else:
            pillar(m, (x, .6, 0), 34, 2.5, 8)
            if k >= 0 or not ruin:
                m.spike((x + 2, 30, -2.6), (x + 1, 17, -2.8), 2.6, .8, (OLIVE, MOSS)[k % 2], belly=.15)
    long, mid = (43, 11) if ruin else (65, 0)
    block(m, (long, 4, 7), (mid, 36.4, 0), WHITE, bev=.5)
    brick(m, (long + .5, 1.3, 7.6), (mid, 36.4, 0), ROYAL)
    block(m, (long + 1.6, 1.4, 9), (mid, 39, 0), GOLD, bev=.3)
    for k in ((-1, 1) if not ruin else (1,)):       # banners
        x = k * 10.9
        block(m, (9, 17, .6), (x, 25.6, 0), (ROYAL, CREAM)[k > 0 and not ruin], bev=.1)
        m.spike((x, 17.4, 0), (x, 12.8, 0), 9, .6, GOLD, belly=.02, foot=.96)
        if k > 0 and not ruin:
            laurel(m, (x, 26, -.6), 3, GOLD, leaves=8, size=1)
        else:
            bolt(m, (x, 26, -.5), 10, GOLD, deep=.06)
        brick(m, (11, .9, .9), (x, 34, 0), BRONZE)

# ---- horse with wings: about 20 long, gallops
m = Model("olympus_pegasus", 77, ground=False)
m.box((5.2, 5.8, 12.4), (0, 9, 0), WHITE, bev=1.1, top=.92)
m.box((3.7, 9.4, 4.8), (0, 13.6, -6.6), WHITE, (-34, 0, 0), edges=False, bev=.7, top=(.84, .8))
m.box((3.2, 3.8, 5), (0, 18.2, -9.6), WHITE, (-22, 0, 0), bev=.6)
m.box((2.6, 2.8, 4), (0, 17, -12.8), MARBLE, (-22, 0, 0), edges=False, bev=.5)
for k in range(4):
    block(m, (1.5, 3.8, 2.8), (0, 20 - k * 2.7, -6.8 + k * 1.5), (GOLD, BRONZE)[k % 2], (28, 0, 0), bev=.3)
m.chain(GOLD, [(0, 10.6, 5.6, 2), (0, 12, 9.4, 2.4), (0, 10, 13, 2), (0, 6.6, 15, 0)], BRONZE, edges=False)
block(m, (5.8, 1.4, 4.4), (0, 9.4, -3.4), ROYAL, bev=.3)
m.gem((1.6, 1.6, 1), (0, 10.4, -6.4), SKY, sides=6)
for s in (-1, 1):
    brick(m, (.4, .9, .9), (s * 1.6, 18.8, -10.4), SKY)
    m.spike((s * 1, 19.6, -8.4), (s * 1.3, 22.4, -8), 1.1, color=MARBLE, belly=.2)
    z = -s * 1.4
    m.chain(WHITE, [(s * 1.7, 7.4, -4.8, 2.2), (s * 1.7, 5.6, -8.6 + z, 1.9), (s * 1.7, 2.6, -8 + z, 1.6)], MARBLE, edges=False)
    brick(m, (1.9, 1.1, 2.1), (s * 1.7, 2, -8 + z), GOLD)
    m.chain(WHITE, [(s * 1.7, 7.8, 4.6, 2.6), (s * 1.7, 5.2, 7 + z, 2), (s * 1.7, 2.6, 9.6 + z, 1.6)], MARBLE, edges=False)
    brick(m, (1.9, 1.1, 2.1), (s * 1.7, 2.2, 10.2 + z), GOLD)
    m.beam((s * 2.2, 11, -2), (s * 9, 17.6, -3), 2.3, 1.4, WHITE, end=.7, edges=False)
    for k in range(6):
        t = k / 5
        a = V((s * (2.6 + 6.4 * t), 11.2 + 6.2 * t, -1.6 - t))
        m.spike(a, a + V((s * (4.4 + 7 * t), 1.6 + 5.4 * t, 8.4 - 4.6 * t)), 2.8, .7, (WHITE, CREAM, GOLD)[k % 3], belly=.5, foot=.8, roll=s * 20)

# ---- new: the head of the gorgon, 26 high
m = Model("olympus_medusa", 79)
SKIN, SCALE = "8fce9e", "4f9c78"
for k in range(6):
    m.rock((6.4, 3.4, 5), polar(k * 60 + 10, 9, -.7), (STONE, SHADE, MARBLE)[k % 3], (0, k * 45, 0), edges=False)
m.box((8, 5, 7), (0, 2.6, 1), SCALE, edges=False, bev=.9)
block(m, (10.4, 1.8, 9), (0, 4.6, 1), GOLD, bev=.4)
m.box((13, 12.6, 10.6), (0, 11, 0), SKIN, bev=2, top=(1.1, 1))
m.box((7.6, 3.6, 5), (0, 6, -3.8), SKIN, bev=1, top=1.2)
block(m, (8.6, 2.6, 1.6), (0, 8.2, -5.3), INK, bev=.4)
for s in (-1, 1):
    m.spike((s * 2.8, 9.3, -5.9), (s * 3, 5.9, -6.5), 1.5, color=WHITE, belly=.1)
    block(m, (4, 2.5, 1.4), (s * 3.2, 12.6, -5.3), INK, (0, 0, s * 12), bev=.4)
    block(m, (3, 1.6, 1.4), (s * 3.2, 12.6, -5.8), AMBER, (0, 0, s * 12), bev=.4)
    brick(m, (.6, 1.6, 1.5), (s * 3.1, 12.6, -6), INK)
    block(m, (5, 1.6, 2), (s * 3.4, 14.8, -5.2), SCALE, (0, 0, s * 20), bev=.4)
    block(m, (2.4, 1.4, .6), (s * 5, 9.6, -5.2), ROSE, bev=.2)
    m.gem((1.8, 2.8, 1.8), (s * 7.2, 7, -1), GOLD, sides=5)
m.box((2, 3.4, 2), (0, 10.8, -5.8), SKIN, edges=False, bev=.4, top=.6)
block(m, (2, .7, 3), (0, 7, -6.6), "e8565c", (-16, 0, 0), bev=.2)
block(m, (14.6, 2, 11.8), (0, 16.4, .2), GOLD, bev=.5)
SNAKES = ((-3, 18, -3, -6, 24, -7, -3, 26, -11), (3, 18, -3, 5, 25, -6, 2.6, 28, -9.6), (0, 18, 0, -1, 27, -1, -3, 31, -5), (-6, 16, -1, -12, 21, -3, -13, 18, -8.4),
          (6, 16, -1, 12.6, 20, -2, 14.6, 23.6, -7), (-6.6, 12, 1, -12.6, 12, 0, -14.4, 8.6, -4.6), (6.6, 12, 1, 12.4, 10.6, 0, 14.4, 13.4, -5), (4, 17, 4, 9.6, 24.6, 3, 12, 29, -1))
for k, (a, b, c, d, e, f, g, h, i) in enumerate(SNAKES):
    one, two = ((SCALE, OLIVE), (MOSS, SCALE), (OLIVE, MOSS))[k % 3]
    m.chain(one, [(a, b, c, 2.9), (d, e, f, 2.5), (g, h, i, 2.1)], two, edges=False)
    with m.push((g, h, i), (-8, (d - g) * 5, 0)):
        block(m, (2.9, 1.9, 3.6), (0, .4, -1.4), one, bev=.4, top=.8)
        for s in (-1, 1):
            brick(m, (.5, .6, .7), (s * 1.3, .9, -2.2), AMBER)
        if k < 5:
            m.spike((0, -.1, -3), (0, -.5, -5.4), .7, .2, "e8565c")
with m.push((-9.6, 0, -11), (0, -30, 6), .42):      # somebody has looked into her eyes
    block(m, (8, 1.4, 7), (0, .5, 0), STONE, bev=.3)
    for s in (-1, 1):
        block(m, (2.6, 7.4, 2.9), (s * 1.8, 4.6, s * .8), STONE, bev=.3)
    block(m, (6, 8.6, 4.2), (0, 11.6, 0), "aeb2d6", top=1.15, bev=.5)
    block(m, (4, 4.2, 4), (0, 18, 0), STONE, bev=.5)
    m.beam((3.6, 14.6, 0), (4.4, 19.6, -3.6), 2, color=STONE, edges=False)
    m.beam((-3.6, 14.6, 0), (-4.4, 18.6, -3.8), 2, color=STONE, edges=False)

# ---- new: labyrinth of the bull, 44 x 44, walls 6 high. The same walls stand in OlympusWonders
WALLS = ((-12.25, -21, 17.5, 2.4), (12.25, -21, 17.5, 2.4), (0, 21, 44.4, 2.4), (-21, 0, 2.4, 39.6), (21, 0, 2.4, 39.6),
         (0, -13.5, 29.4, 2.4), (-13.5, 0, 2.4, 24.6), (13.5, 0, 2.4, 24.6), (-8.75, 13.5, 11.9, 2.4), (8.75, 13.5, 11.9, 2.4),
         (-6, 0, 2.4, 14.4), (6, 0, 2.4, 14.4), (0, 6, 9.6, 2.4), (17.25, 0, 5.1, 2.4), (-9.75, 0, 5.1, 2.4))
m = Model("olympus_labyrinth", 81, reach=5, ao=.7)
for k, (x, z, w, d) in enumerate(WALLS):
    brick(m, (w, 5, d), (x, 2.5, z), (MARBLE, WHITE, SHADE)[k % 3])
    block(m, (w - .1, 1.8, d + .7) if w > d else (w + .7, 1.8, d - .1), (x, 5.8 + k % 2 * .08, z), (OLIVE, LEAF, MOSS)[k % 3], bev=.5)
for s in (-1, 1):
    block(m, (3.8, 8, 3.8), (s * 4.6, 4, -21), WHITE, bev=.4)                 # entrance
    brick(m, (4.4, 1, 4.4), (s * 4.6, 8, -21), GOLD)
    m.chain(BRONZE, [(s * 4.6, 8.4, -21, 1.9), (s * 7, 11, -21.4, 1.6), (s * 6, 14, -22.4, 0)], edges=False)
    for t in (-1, 1):
        block(m, (4, 7.6, 4), (s * 21, 3.8, t * 21), SHADE, bev=.4)
        m.gem((3.4, 3.4, 3.4), (s * 21, 9, t * 21), (LEAF, OLIVE)[t > 0], sides=7)
with m.push((0, 0, 2)):                             # the bull in the middle
    block(m, (4.8, 6, 3.8), (0, 3, 0), ROYAL, top=.9, bev=.4)
    brick(m, (5.2, .8, 4.2), (0, 6, 0), GOLD)
    m.box((8, 5, 4.6), (0, 8.8, 0), GOLD, bev=1.1, top=.84)
    m.box((4.8, 5, 4.6), (0, 13, -1), BRONZE, bev=.9)
    m.box((3.4, 2.8, 2.8), (0, 11.8, -3.6), GOLD, bev=.5)
    m.ring(1, .35, .35, (0, 10.8, -5), WHITE, (90, 0, 0), sides=6, bev=0)
    for s in (-1, 1):
        brick(m, (1, .8, .4), (s * 1.4, 13.9, -3.4), AMBER, (0, 0, s * 16))
        m.chain(WHITE, [(s * 2, 14.6, -1, 1.9), (s * 5.4, 15.6, -1.2, 1.7), (s * 6.8, 19, -2, 0)], CREAM, GOLD, edges=False)
        m.spike((s * 2.2, 13.4, -.6), (s * 4.6, 12.6, -.2), 1.4, .7, BRONZE)
bolt(m, (0, .14, -3.4), 4, AMBER, (90, 0, 0), .03)

# ---- the mountain. Crags: 42 wide, front at z = -12
for name, tall, rows, seed in (("crag1", 50, 2, 83), ("crag2", 120, 3, 84)):
    m = Model("olympus_" + name, seed, ground=False, open_back=True, reach=14)
    r = m.rng
    x = -21
    for c, w in enumerate((13, 16, 13)):
        top = tall - (0, 0, 0)[c]
        y, k = -8, 0
        while k < rows:
            h = (top + 8) / rows
            out = (c == 1) * 3 + (rows - k) * 2 + r.uniform(0, 2)
            block(m, (w + 1.4, h + 1, 20 + out), (x + w / 2, y + h / 2, -2 - out / 2), (STONE, "b4b8de", SHADE, "a8aed8")[(c + k * 2) % 4], (r.uniform(-2, 2), r.uniform(-7, 7), 0), wild=.02, bev=1.6, top=.95)
            y += h
            k += 1
        block(m, (w + 2, 5, 26), (x + w / 2, tall + .6 + c % 2, -1.6 - c % 2 * 2), (WHITE, LEAF, WHITE)[c], (0, r.uniform(-5, 5), 0), bev=1.2)
        x += w
    m.rock((15, tall * .55, 13), (r.choice((-8, 8)), -6, -15), SHADE, (0, 28, 0), edges=False, bev=1.6, top=.8)
    m.rock((10, tall * .3, 9), (3, -6, -20), MARBLE, (0, -20, 0), edges=False, bev=1.4, top=.76)
    bolt(m, (9.4 if r.random() < 2 else 0, tall * .66, -17.4), tall * .4, AMBER, (-3, 0, 4), .05)

m = Model("olympus_summit", 85, ground=False, open_back=True, reach=20)       # 204 wide, top at 167
for row in range(3):
    count = (6, 7, 6)[row]
    for k in range(count):
        w = 204 / count
        x = (k - (count - 1) / 2) * w
        out = (80, 69, 60)[row] + m.rng.uniform(0, 9) - abs(x) * .1
        block(m, (w + 3, (62, 58, 52)[row], out), (x, (26, 82, 135)[row], -out / 2), (STONE, "b4b8de", SHADE, "a8aed8")[(k * 3 + row) % 4], (0, m.rng.uniform(-6, 6), 0), wild=.02, top=.95, bev=3)
for k in range(7):
    block(m, (31, 7 + k % 2 * 2, 82), ((k - 3) * 29, 163 + k % 2 * .4, -40), (WHITE, MARBLE)[k % 2], bev=2.4)
for x, w in ((-64, 7), (66, 8.4)):                                            # falls of light
    brick(m, (w, 84, 3), (x, 120, -72), SKY)
    block(m, (w + 12, 10, 14), (x, 76, -76), WHITE, (0, 9, 0), bev=3)
bolt(m, (0, 112, -79.5), 84, AMBER, (0, 0, 4), .03)

m = Model("olympus_peak", 87, ground=False, reach=30)                         # 100 wide, 200 high
m.spike((0, -4, 0), (0, 200, 0), 96, 92, STONE, belly=.02, sides=6, foot=1)
for k, (a, h) in enumerate(((20, 124), (140, 104), (255, 142))):
    x, _, z = polar(a, 27)
    m.spike((x, -4, z), (x * .84, h, z * .84), 60, 54, ("b4b8de", SHADE, "a8aed8")[k], belly=.02, sides=5, foot=1)
    m.spike((x * .88, h * .74, z * .88), (x * .83, h + 5, z * .83), 20, 18, WHITE, belly=.06, sides=5, foot=.9)
m.spike((0, 138, 0), (0, 206, 0), 37, 35, WHITE, belly=.06, sides=6, foot=.86)
for k in range(5):                                                            # the snow ends in points
    m.spike(polar(k * 72 + 30, 11, 148), polar(k * 72 + 30, 21, 112), 15, 6, WHITE, belly=.1, sides=4, roll=k * 72 + 30)

# ---- terrace of Zeus: 100 wide, floor at 66, front at z = 0, stairs from z = -50
m = Model("olympus_terrace", 89, ground=False, open_back=False, reach=12)
RISE, RUN = 66, 50
for s in (-1, 1):
    block(m, (34, 68, 66), (s * 31, 30, 33), STONE, bev=1)
    for i in range(3):
        x = s * (22 + i * 13)
        pillar(m, (x, 0, -2), 62, 3.2, 6)
        if i < 2:
            block(m, (7.6, 40, 1.4), (x + s * 6.5, 32, -.4), ROYAL, bev=.3)
            bolt(m, (x + s * 6.5, 32, -1.6), 30, AMBER, deep=.03)
    block(m, (35, 4, 6), (s * 33, 1.6, -3), SHADE, bev=.5)
    for i in range(4):                              # sides of the stairs
        a, b = i / 4, (i + 1) / 4
        m.beam((s * 17, 1 + RISE * a, -RUN * (1 - a)), (s * 17, 1 + RISE * b, -RUN * (1 - b)), 5.2, color=(WHITE, MARBLE)[i % 2], edges=False, bev=.5)
    m.beam((s * 17, 4.6, -RUN), (s * 17, 4.6 + RISE, 0), 1.2, color=AMBER, edges=False, bev=.1)
    m.box((8, 8, 8), (s * 17.6, 4, -RUN - 1), WHITE, bev=.6)
    brick(m, (9, 1.2, 9), (s * 17.6, 8, -RUN - 1), GOLD)
    with m.push((s * 17.6, 8.6, -RUN - 1)):         # lions
        block(m, (4, 4.6, 6), (0, 2.3, 1), GOLD, bev=.7)
        block(m, (5.4, 5.6, 3), (0, 5.6, -1.4), BRONZE, bev=.8)
        block(m, (3.4, 3.6, 3), (0, 5.6, -2.8), GOLD, bev=.5)
        brick(m, (1.8, 1.4, 1.2), (0, 4.8, -4.6), CREAM)
        for t in (-1, 1):
            brick(m, (1.4, 1.2, 3), (t * 1.4, .6, -3), GOLD)
            brick(m, (.6, .6, .3), (t * .9, 6.4, -4.4), INK)
m.solid([(s * 15.6, y, z) for s in (1, -1) for y, z in ((-4, -RUN), (-4, 0), (RISE - 4, 0))], [(0, 1, 2), (3, 5, 4), (0, 2, 5, 3), (1, 4, 5, 2), (0, 3, 4, 1)], SHADE)
for i in range(13):
    k = (i + .5) / 13
    brick(m, (29.2, 6, RUN / 13 + .1), (0, RISE * k - 2.6, -RUN * (1 - k)), (WHITE, CREAM)[i % 2])
block(m, (101, 3.4, 73), (0, 63.4, 33), GOLD, bev=.5)
block(m, (100, 3, 72), (0, 64.6, 33), MARBLE, bev=.5)

# ---- the great temple on the summit: 172 wide, 84 deep, 104 high
m = Model("olympus_temple", 91, ground=False, open_back=True, reach=20)
with m.push((0, 0, 0)):
    for i in range(3):
        block(m, (196 - i * 8, 5.4, 110 - i * 8 - 13), (0, 2.6 + i * 5.2, -6), (SHADE, WHITE, MARBLE)[i], bev=.9)
    for i in range(8):
        x = (i / 7 - .5) * 156.5
        tube(m, 5.3, 46, (x, 42.6, -33.7), WHITE, 8, .88)
        block(m, (14.6, 4, 14.6), (x, 17.6, -33.7), GOLD, bev=.8)
        tube(m, 4.8, 4.4, (x, 65.6, -33.7), GOLD, 8, 1.4)
        m.spike((x, 82, -46), (x, 88, -47), 5, 2, GOLD, belly=.2)
    for s in (-1, 1):
        for z in (-7, 28):
            tube(m, 5.3, 56, (s * 77.7, 42, z), WHITE, 7, .9)
    block(m, (128, 54, 52), (0, 42.6, 10), SHADE, bev=1)
    for s in (-1, 1):
        for k in range(2):
            block(m, (12, 30, 2), (s * (30 + k * 20), 38, -16.4), ROYAL, bev=.5)
            bolt(m, (s * (30 + k * 20), 38, -18), 24, GOLD, deep=.05)
    block(m, (45, 48, 3), (0, 39.6, -16.6), GOLD, bev=1)
    block(m, (34, 42, 3), (0, 36.6, -18), AMBER, top=(.94, 1), bev=.6)
    block(m, (174, 9, 84), (0, 72, 0), MARBLE, bev=1)
    brick(m, (176, 3.4, 86), (0, 76, 0), ROYAL)
    gable(m, (0, 78.6, 0), 188, 26, 90, WHITE, GOLD, ROYAL)
    m.drum(9, 3, (0, 88, -46.6), GOLD, (90, 0, 0), sides=12, bev=.8)
    m.drum(6.6, 3, (0, 88, -47.6), AMBER, (90, 0, 0), sides=12, bev=.6)
    for s in (-1, 1):
        for k in range(3):
            m.spike((s * 9, 88 - k * 2.4, -46.6), (s * (48 - k * 11), 86.4 - k * 2.6, -46.8), 6, 2, (WHITE, GOLD, WHITE)[k], belly=.3)
        m.spike((s * 92, 79, -44), (s * 97, 99, -44), 8, color=GOLD, belly=.25)
        m.spike((s * 4, 105, -44), (s * 22, 124, -44), 7, 4, GOLD, belly=.4)
    m.spike((0, 104, -44), (0, 130, -44), 9, color=GOLD, belly=.25)

m = Model("olympus_farpeak", 93, ground=False, reach=30)                      # 110 wide, 100 high
m.spike((0, -4, 0), (0, 100, 0), 112, 100, "c4c6ea", belly=.02, sides=5, foot=1)
m.spike((40, -4, 8), (36, 66, 6), 62, 56, "d4cce8", belly=.02, sides=5, foot=1)
m.spike((-38, -4, 12), (-36, 48, 8), 54, 50, "b8bce6", belly=.02, sides=5, foot=1)
m.spike((0, 72, 0), (0, 104, 0), 33, 30, WHITE, belly=.06, sides=5, foot=.86)
m.spike((36.6, 44, 6), (35.8, 69, 6), 23, 21, WHITE, belly=.06, sides=5, foot=.86)

# ---- loose things
m = Model("olympus_urn", 95)                        # 6 high, with flowers
block(m, (2.6, 1.1, 2.6), (0, .5, 0), GOLD, bev=.2)
m.drum(1, 3, (0, 2.4, 0), WHITE, sides=7, top=2, bev=0)
m.drum(2.2, .6, (0, 4.1, 0), ROYAL, sides=7, bev=0)
block(m, (3.4, 1.6, 3.4), (0, 5, 0), OLIVE, (0, 20, 0), bev=.5)
for k in range(4):
    m.gem((1.2, 1, 1.2), polar(k * 90, 1, 5.8 + k % 2 * .5), (BERRY, ROSE)[k % 2], sides=5)
m = Model("olympus_drum", 97)                       # piece of a column, radius 1.6, 6 long, lies along x
m.drum(1.6, 6, (0, 1.3, 0), WHITE, (0, 0, 90), sides=8, bev=.2)
m.drum(1.85, .9, (1.4, 1.3, 0), GOLD, (0, 0, 90), sides=8, bev=0)
m.rock((2, 1.3, 1.8), (-3.9, -.2, -.9), MARBLE, (0, 30, 0), edges=False)
for k in range(3):
    m.spike((-1.6 + k * .9, 2.2, -1.5), (-2 + k * 1.2, .3, -2.1), 1, .5, (OLIVE, LEAF)[k % 2])
m = Model("olympus_coins", 99)
for k in range(4):
    m.drum(1.4, .45, ((k % 3 - 1) * 1.7, .22 + k // 3 * .5, (k % 2) * 1.6 - .8), GOLD, (k % 2 * 10, k * 30, k // 3 * 12), sides=8, bev=0)
bolt(m, (0, .55, -.8), 1.6, BRONZE, (90, 0, 0), .2)
m.gem((1.1, 1.3, 1.1), (2.4, .5, -1.4), SKY, (20, 0, 20), sides=5)
m = Model("olympus_laurel", 101)                    # bush with golden berries
for k in range(3):
    s = 1 - k * .18
    block(m, (3.2 * s, 2.6 * s, 3.2 * s), (k * 2 - 2, 1, k % 2 * 1.6), (OLIVE, LEAF, MOSS)[k], (8, k * 50, 6), bev=.6, top=.8)
for k in range(5):
    m.gem((.6, .7, .6), (k * .9 - 2.2, 2.1 + k % 2 * .3, k % 3 * .6 - .8), GOLD, sides=4)
m = Model("olympus_shard", 103)                     # piece of a frieze, 5 wide
with m.push((0, .7, 0), (9, 0, 6)):
    block(m, (5, 1.6, 3.4), (0, 0, 0), MARBLE, bev=.2)
    brick(m, (5.1, .5, 3.5), (0, -.1, 0), ROYAL)
    bolt(m, (0, .85, 0), 2.8, GOLD, (90, 0, 90), .06)
m.rock((1.6, 1.1, 1.4), (3, -.2, -1.4), WHITE, (0, 30, 0), edges=False)

# ---- small things that grow
m = Model("olympus_tuft", 105)
for i in range(6):
    a = i * 60 + 10
    m.spike((0, -.1, 0), polar(a, .6 + i % 3 * .3, 1.2 + i % 2 * .8), .5, .26, (OLIVE, LEAF, "c8dc98")[i % 3], roll=a)
m = Model("olympus_bloom", 107)                     # blue star flowers
for x, z, h, c in ((0, 0, 2.2, "8c9cf8"), (1, .5, 1.5, WHITE), (-.8, .7, 1.2, ROSE)):
    brick(m, (.16, h, .16), (x, h / 2, z), OLIVE)
    for k in range(4):
        m.spike((x, h - .1, z), tuple(p + q for p, q in zip((x, h, z), polar(k * 90 + 45, .6, .45))), .5, .24, c, roll=k * 90 + 45)
m.gem((.4, .4, .4), (0, 2.3, 0), GOLD, sides=4)
m = Model("olympus_puff", 109)                      # puff of cloud
block(m, (2.6, 1.5, 2), (0, .6, 0), WHITE, bev=.45)
block(m, (1.7, 1.1, 1.6), (1.4, .4, -.5), ROSE, (0, 20, 0), bev=.35)
block(m, (1.6, 1, 1.4), (-1.4, .4, .3), SHADE, (0, -20, 0), bev=.3)
m = Model("olympus_pebbles", 111)
for i in range(3):
    m.rock((1.5 - i * .25, .8, 1.3), polar(i * 120, .9, -.12), (MARBLE, SHADE, CREAM)[i], (0, i * 33, 0), edges=False, top=.86)
m = Model("olympus_helmet", 113)                    # lost helmet of a hero
block(m, (2, 1.7, 2.2), (0, .9, 0), GOLD, bev=.5)
for s in (-1, 1):
    brick(m, (.3, 1.2, 1), (s * .9, .4, -.9), BRONZE)
brick(m, (.3, 1, .3), (0, .8, -1.2), BRONZE)
for k in range(3):
    brick(m, (.45, 1, .9), (0, 2 - k % 2 * .1, -.8 + k * .8), ("e8565c", CLAY)[k % 2], (-14 + k * 14, 0, 0))

# ---- on the walls and along the ways
m = Model("olympus_ledge", 115, ground=False, open_back=True)
for i in range(-2, 3):
    deep = 7.4 - abs(i) * 1.3
    block(m, (3.3, 1.2, deep), (i * 3, -.6, -deep / 2), (WHITE, MARBLE)[i % 2], bev=.3)
    m.spike((i * 3, -1.1, -deep + .3), (i * 3 + .3, -4.4 + abs(i) * .7, -deep), 1.8, .6, (OLIVE, LEAF)[i % 2], belly=.15)
for s in (-1, 1):
    block(m, (1.8, 3.6, 4.4), (s * 4, -2.9, -2.2), GOLD, top=(1, 1.3), bev=.3)
m = Model("olympus_basket", 117, ground=False)      # amphora with ivy on golden chains
for s in (-1, 1):
    stick(m, (0, 0, 0), (s * 1.3, -3.6, 0), .2, GOLD)
m.drum(1.3, .5, (0, -4, 0), GOLD, sides=7, bev=0)
block(m, (1.9, 1, 1.9), (0, -3.5, 0), OLIVE, (0, 30, 0), bev=.35)
m.gem((.8, .7, .8), (.4, -3, -.5), BERRY, sides=5)
m.drum(.5, 2, (0, -5.1, 0), WHITE, sides=7, top=2.2, bev=0)
m.spike((0, -6, 0), (0, -7, 0), .9, color=GOLD, belly=.1)
for k in range(6):
    a = k * 60
    m.spike(polar(a, 1, -3.5), polar(a, 2 + k % 2 * .4, -5 - k % 3 * .9), .9, .35, (OLIVE, LEAF, BERRY)[k % 3], belly=.3, roll=a)
m = Model("olympus_post", 119)                      # the lantern hangs at (0, 8.1, -2)
brick(m, (2.6, .9, 2.6), (0, .45, 0), SHADE)
m.drum(.7, 7, (0, 4.3, 0), WHITE, sides=7, top=.86, bev=0)
m.drum(.95, .6, (0, 1.4, 0), GOLD, sides=7, bev=0)
m.drum(.7, .8, (0, 8.1, 0), GOLD, sides=7, top=1.5, bev=0)
brick(m, (2, .5, 2), (0, 8.7, 0), MARBLE)
m.chain(GOLD, [(0, 8.9, 0, .6), (0, 9.5, -1.2, .5), (0, 8.4, -2.2, .4)], edges=False)
for s in (-1, 1):
    m.spike((s * .4, 9, .3), (s * 2, 10.8, .5), .9, .4, WHITE, belly=.5)
m = Model("olympus_lantern", 121, ground=False)     # frame around a light of 1 x 1.5 x 1 at y = -1.8
brick(m, (.18, .6, .18), (0, -.3, 0), GOLD)
gable(m, (0, -1, 0), 2.3, .6, 2, WHITE)
brick(m, (2.1, .2, 1.9), (0, -1.05, 0), GOLD)
brick(m, (1.9, .35, 1.9), (0, -2.75, 0), MARBLE)
for s in (-1, 1):
    for t in (-1, 1):
        brick(m, (.24, 1.5, .24), (s * .75, -1.85, t * .75), WHITE)
m.spike((0, -2.8, 0), (0, -3.6, 0), .7, color=GOLD)
