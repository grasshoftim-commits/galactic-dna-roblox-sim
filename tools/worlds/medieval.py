"""The medieval planet: a royal castle and its village. Masonry, timber frames, shingles, banners and
shields; the glow is candle light, and blue where magic is at work."""
from kit import *

STONE, SHADE, PALE, MOSS = "b2aca8", "7c7886", "dcd2c0", "7c9658"
WOOD, DARK, LIGHT, PLASTER = "925e36", "573726", "c08c54", "f8e8c6"
RED, WINE, BLUE, NAVY = "d23a3e", "922636", "3868d0", "263f92"
GOLD, BRASS, IRON, STEEL = "f6be42", "b87e2a", "585f76", "c0ccdc"
LEAF, GREEN, PINE, LIME = "78be4a", "509440", "2e7250", "a4d65a"
STRAW, ROYAL, WHITE, BONE = "f2c860", "6644b8", "fff6e4", "ece0c0"
CLAY, BRICK = "d0643c", "a04630"
WARM, MAGIC, FEY = "ffcb80*", "8ce6ff*", "a4ffc0*"


# Up to which thickness the boxes of a thing are plain; the large things are seen from far away.
THIN = {"medieval_keep": 9, "medieval_castlegate": 5, "medieval_wall": 5, "medieval_tower": 6, "medieval_spire": 5,
        "medieval_dragon": 5, "medieval_stand": 3, "medieval_gatetower": 3.1, "medieval_bridge": 2.45,
        "medieval_sheep": 1.5, "medieval_poppy": 1, "medieval_jetty": 9, "medieval_arch": 5, "medieval_bush": 1, "medieval_shroom": 1}


Plain = Model


class Model(Plain):
    """Looks at every side more closely before the kit leaves it out: a side whose corners and middle
    are covered may still be seen in between. Such a side is cut until the kit decides rightly."""

    def finish(s):
        s.cut_sides()
        super().finish()

    def cut_sides(s):
        rng = random.Random(3)
        solids = s.solids
        boxes = [[(min(v[i] for v in so.v), max(v[i] for v in so.v)) for i in range(3)] for so in solids]
        small = (V([max(b[i][1] for b in boxes) - min(b[i][0] for b in boxes) for i in range(3)]).length * .022) ** 2

        def cut(so, near, f, n, depth):
            pts = [so.v[i] for i in f]
            size = poly_area(pts)
            if size < small or s.ground and n.y < -.3 and max(q.y for q in pts) < .3 or s.open_back and n.z > .5 and min(q.z for q in pts) > -.6:
                return [f]
            mid = sum(pts, V()) / len(pts)
            probes = [mid + n * .012] + [q.lerp(mid, .06) + n * .012 for q in pts]
            hidden = all(any(o.inside(q) for o in near) for q in probes) and (any(all(o.inside(q) for q in probes) for o in near) or len(pts) < 5)
            if not hidden:
                return [f]
            seen = 0
            for _ in range(50):
                i = rng.randrange(1, len(pts) - 1)
                a, b = sorted((rng.random(), rng.random()))
                q = pts[0] * a + pts[i] * (b - a) + pts[i + 1] * (1 - b) + n * .012
                seen += not any(o.inside(q) for o in near)
            if seen < 2 or size * seen / 50 < small or depth == 5:
                return [f]
            k = len(f)
            if k > 4:
                half = k // 2
                parts = [f[:half + 1], f[half:] + f[:1]]
            else:
                if k == 4 and (pts[1] - pts[0]).length < (pts[2] - pts[1]).length:
                    f = f[1:] + f[:1]
                o = len(so.v)
                so.v.append((so.v[f[0]] + so.v[f[1]]) / 2)
                if k == 4:
                    so.v.append((so.v[f[2]] + so.v[f[3]]) / 2)
                    parts = [(f[0], o, o + 1, f[3]), (o, f[1], f[2], o + 1)]
                else:
                    parts = [(f[0], o, f[2]), (o, f[1], f[2])]
            return [g for part in parts for g in cut(so, near, part, n, depth + 1)]

        for index, so in enumerate(solids):
            mine = boxes[index]
            near = [o for o, b in zip(solids, boxes) if o is not so and o.convex
                    and all(b[i][0] <= mine[i][1] + .02 and b[i][1] >= mine[i][0] - .02 for i in range(3))]
            f, planes = [], []
            for side, plane in zip(so.f, so.planes):
                for g in cut(so, near, side, plane[0], 0):
                    f.append(g)
                    planes.append(plane)
            so.f, so.planes = f, planes


# ---------------------------------------------------------------- pieces that many things share
def bar(m, size, at, color, rot=(0, 0, 0), top=1.0, lean=(0, 0), bev=None, tone=None, wild=0.0):
    """Box that is only cut around its upper end, 20 triangles; thin ones (see THIN) are plain, 12."""
    x, y, z = size[0] / 2, size[1] / 2, size[2] / 2
    kx, kz = top if isinstance(top, tuple) else (top, top)
    if bev is None:
        bev = 0 if not wild and min(size) < THIN.get(m.name, 3.8) else max(min(size) * .13, .1)
    e = min(bev, y * 1.2)
    off = [(m.rng.uniform(-wild, wild) * x * 2, m.rng.uniform(-wild, wild) * y, m.rng.uniform(-wild, wild) * z * 2) for _ in range(4)]

    def ring(share, inset):
        wx, wz = max(x * (1 + (kx - 1) * share) - inset, .001), max(z * (1 + (kz - 1) * share) - inset, .001)
        return [(i * wx + lean[0] * share + o[0], -y + 2 * y * share + o[1] * (share > .4), k * wz + lean[1] * share + o[2])
                for (i, k), o in zip(((1, -1), (1, 1), (-1, 1), (-1, -1)), off)]

    with m.push(at, rot):
        m.loft([ring(0, 0), ring(1 - e / (2 * y), 0), ring(1, e * .8)] if e > 0 else [ring(0, 0), ring(1, 0)], color, tone)


def rock(m, size, at, color, rot=(0, 0, 0), top=.78, wild=.07, **more):
    """Crooked stone that gets narrower; `at` is the middle of its foot."""
    with m.push(at, rot):
        bar(m, size, (0, size[1] / 2, 0), color, top=top, wild=wild, **more)


def pole(m, a, b, wide, color, end=1.0, tone=None):
    a, b = V(a), V(b)
    bar(m, (wide, (b - a).length, wide), (a + b) / 2, color, along(b - a), top=end, tone=tone)


def post(m, radius, high, at, color, sides=8, top=1.0, rot=(0, 0, 0), bev=0, tone=None):
    """Column; `at` is the middle of its foot."""
    with m.push(at, rot):
        m.drum(radius, high, (0, high / 2, 0), color, sides=sides, top=top, bev=bev, tone=tone)


def cone(m, radius, high, at, color, sides=8, tone=None):
    with m.push(at):
        m.loft([[(math.cos(-i / sides * math.tau) * radius, 0, math.sin(-i / sides * math.tau) * radius)
                 for i in range(sides)], [(0, high, 0)]], color, tone)


def wheel(m, at, radius, wide, color=WOOD, hub=IRON, sides=7):
    """Its axle lies along x."""
    m.drum(radius, wide, at, color, (0, 0, 90), sides=sides, bev=0)
    with m.push(at):
        bar(m, (wide + .36, radius * .3, radius * 1.7), (0, 0, 0), DARK, (22.5, 0, 0), bev=0)
        bar(m, (wide + .9, radius * .5, radius * .5), (0, 0, 0), hub, (67.5, 0, 0), bev=0)


def shield(m, at, size, color, mark, rot=(0, 0, 0), rim=STEEL, sign=None):
    """Coat of arms, `size` wide, it looks to the front. sign: 0 cross, 1 chevron, 2 diamond."""
    m.shields = getattr(m, "shields", len(m.name)) + 1
    sign = m.shields % 3 if sign is None else sign
    out = [(-.5, .55), (.5, .55), (.5, -.05), (0, -.72), (-.5, -.05)]
    with m.push(at, rot, size):
        m.plate(out, .16, (0, 0, 0), rim)
        m.plate([(x * .8, y * .8) for x, y in out], .12, (0, 0, -.1), color)
        if sign == 0:
            bar(m, (.17, .84, .1), (0, -.04, -.16), mark, bev=0)
            bar(m, (.6, .17, .1), (0, .14, -.18), mark, bev=0)
        elif sign == 1:
            for s in (-1, 1):
                bar(m, (.44, .18, .1), (s * .15, -.02, -.17 - s * .01), mark, (0, 0, -s * 38), bev=0)
        else:
            bar(m, (.36, .36, .1), (0, .02, -.17), mark, (0, 0, 45), bev=0)


def banner(m, at, wide, high, color, edge, mark=GOLD, rot=(0, 0, 0)):
    """Cloth with a point, hangs from `at`."""
    with m.push(at, rot):
        out = lambda k, d: [(-wide / 2 * k, -d), (wide / 2 * k, -d), (wide / 2 * k, -high * .8), (0, -high * (.5 + .5 * k)), (-wide / 2 * k, -high * .8)]
        m.plate(out(1, 0), .5, (0, 0, 0), edge)
        m.plate(out(.72, high * .07), .4, (0, 0, -.28), color)
        bar(m, (wide * 1.25, wide * .1, wide * .1), (0, 0, -.1), BRASS, bev=0)
        w = wide * .36
        bar(m, (w, w, .4), (0, -high * .42, -.5), mark, (0, 0, 45), bev=0)


def horn(m, color, points, color2=None, tip=None):
    """Like kit's chain, out of plain boxes."""
    for i in range(len(points) - 1):
        a, b = points[i], points[i + 1]
        pa, pb = V(a[:3]), V(b[:3])
        d = pb - pa
        c = color2 if color2 and i % 2 else color
        if b[3] < a[3] * .35:
            m.spike(pa - d * .06, pb, a[3] * 1.25, color=tip or c, belly=.1, foot=.9)
        else:
            pole(m, pa - d * .06, pb + d * .04, a[3], c, end=b[3] / a[3])


def hoop(m, radius, wide, high, at, color, color2=None, sides=8, rot=(0, 0, 0)):
    """Ring of plain stones around the y axis."""
    long = 2 * radius * math.tan(math.pi / sides) + wide * .3
    with m.push(at, rot):
        for i in range(sides):
            w = (i + .5) * 360 / sides
            bar(m, (long, high + i % 2 * .1, wide + i % 2 * .1), polar(w, radius), color2 if color2 and i % 2 else color, (0, -w, 0), bev=0)


def teeth(m, wide, count, at, size, color=PALE, rot=(0, 0, 0)):
    """Battlements in a row along x."""
    with m.push(at, rot):
        for i in range(count):
            bar(m, size, ((i - (count - 1) / 2) * wide / count, size[1] / 2, 0), color)


def crown_of(m, radius, count, y, size, color=PALE, first=0):
    for i in range(count):
        w = first + i * 360 / count
        bar(m, size, polar(w, radius, y + size[1] / 2), color, (0, -w, 0))


def roof(m, half, low, high, depth, colors, rows=3, z=0, thick=1.0):
    """Gable roof of overlapping rows of shingles, its ridge runs along z."""
    angle = math.degrees(math.atan2(high - low, half))
    long = math.hypot(high - low, half)
    nx, ny = math.sin(math.radians(angle)), math.cos(math.radians(angle))
    for s in (-1, 1):
        for i in range(rows):
            t, off = (i + .5) / rows, -.1 + i * thick * .36
            bar(m, (long / rows * 1.16, thick, depth - i * .7 - (s > 0) * .24), (s * (half * (1 - t) + nx * off), low + (high - low) * t + ny * off, z),
                colors[i % len(colors)], (0, 0, -s * angle), bev=thick * .3)


def window(m, at, wide, high, rot=(0, 0, 0), frame=DARK, glow=WARM):
    with m.push(at, rot):
        bar(m, (wide, high, .5), (0, 0, -.1), glow)
        bar(m, (wide * .16, high, .4), (0, 0, -.34), frame)
        bar(m, (wide + 1, .7, .9), (0, -high / 2 - .2, -.2), frame)
        bar(m, (wide + 1, .6, .8), (0, high / 2 + .2, -.2), frame)


def slit(m, at, wide, high, rot=(0, 0, 0), glow=WARM):
    """Narrow pointed window in a wall of stone."""
    with m.push(at, rot):
        w, h = wide / 2, high / 2
        m.plate([(-w * 1.9, -h * 1.15), (w * 1.9, -h * 1.15), (w * 1.9, h * .75), (0, h * 1.5), (-w * 1.9, h * .75)], .6, (0, 0, 0), SHADE)
        m.plate([(-w, -h), (w, -h), (w, h * .6), (0, h * 1.15), (-w, h * .6)], .6, (0, 0, -.16), glow)


def skin(m, a, b, c, color, thick=.8, tone=None):
    """Flat triangle between three points."""
    a, b, c = V(a), V(b), V(c)
    n = (b - a).cross(c - a).normalized() * thick / 2
    m.solid([a - n, b - n, c - n, a + n, b + n, c + n], [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], color, tone)


# ---------------------------------------------------------------- the wall around the planet
def rampart(name, seed, decor):
    """Old city wall: large hewn stones, a gallery on corbels and battlements."""
    m = Model(name, seed, ground=False, open_back=True, reach=7)
    r = m.rng
    for row in range(4):
        x = -14.2
        while x < 13:
            w = r.uniform(7.4, 11) * (.6 if x < -14 and row % 2 else 1)
            if 14.2 - x - w < 5:
                w = 14.2 - x
            out = 4.3 - row * .42 + r.uniform(-.25, .35)
            bar(m, (w - .12, 6.5, out + 1), (x + w / 2, 2.7 + row * 6.6, .5 - out / 2), r.choice([STONE, STONE, PALE, SHADE, "a69c94"]), bev=.42, wild=.008)
            x += w
    for i in range(5):
        bar(m, (1.9, 2.8, 4), (-11.2 + i * 5.6, 24.6, -3.4), SHADE, top=(1, 1.5), lean=(0, -.6))
    for i in range(3):
        bar(m, (9.3, 2.3, 7.2), (-9.4 + i * 9.4, 27.1, -2.9), PALE if i % 2 else STONE, bev=.35)
    teeth(m, 28.4, 4, (0, 28.2, -5.3), (4.4, 3.8, 2.3))
    decor(m, r)


def ivy(m, x, y, long, z, r):
    for k in range(2):
        m.spike((x + k * 1.3 - .7, y, z), (x + k * 1.3 - .7 + r.uniform(-.6, .6), y - long * r.uniform(.5, 1), z + .5), 2, .8, [GREEN, LEAF, MOSS][k], belly=.2)


def rockface(name, seed, colors, decor):
    """Bare rock with grass on top."""
    m = Model(name, seed, ground=False, open_back=True, reach=7)
    r = m.rng
    for column in range(3):
        y, k = -.5, 0
        while y < 27:
            h = min(r.uniform(7, 10.5), 29 - y)
            out = r.uniform(2, 4.6) * (1.15 - .3 * y / 30)
            bar(m, (9.9, h + .4, out + 1.5), (-9.4 + column * 9.4 + r.uniform(-.3, .3), y + h / 2, .75 - out / 2), colors[(column * 2 + k) % len(colors)],
                (r.uniform(-3, 3), r.uniform(-5, 5), r.uniform(-2, 2)), wild=.04, bev=.7)
            y, k = y + h, k + 1
    for i in range(4):
        deep = r.uniform(5.4, 7.2)
        bar(m, (7.4, r.uniform(1.8, 2.6), deep), (-10.6 + i * 7.1, 29.4, 1 - deep / 2), [GREEN, LEAF][i % 2], (r.uniform(-2, 2), r.uniform(-3, 3), 0), bev=.5)
        if i != 2:
            ivy(m, -11 + i * 7.1, 29, r.uniform(6, 11), 1 - deep, r)
    decor(m, r)


def knights_wall(m, r):
    banner(m, (-5.6, 23, -4.6), 6, 15, RED, WINE)
    with m.push((6.2, 14, -4.6)):
        for s in (-1, 1):
            bar(m, (.9, 12, .5), (0, 0, s * .1), STEEL, (0, 0, s * 42))
            bar(m, (3.4, .8, .8), (s * 2.9, -3.2, 0), BRASS, (0, 0, s * 42))
        shield(m, (0, 0, -.5), 6.4, BLUE, GOLD)
    ivy(m, 11.6, 26, 12, -6.3, r)
    rock(m, (5, 3.4, 4), (-11, -.5, -4.4), MOSS, (0, 20, 0))


def bastion(m, r):
    post(m, 6.6, 27, (1, -.5, -.6), STONE, 8, .93)
    post(m, 7.2, 4, (1, -.5, -.6), SHADE, 8, .96)
    post(m, 7.5, 2.6, (1, 26.6, -.6), PALE, 8)
    post(m, 5.8, 5, (1, 29, -.6), STONE, 8)
    cone(m, 8, 12, (1, 33.4, -.6), BLUE)
    slit(m, (1, 31, -6.1), 1.6, 2.6)
    banner(m, (1, 25, -7), 5.6, 14, BLUE, NAVY)
    shield(m, (-9.6, 15, -4.2), 5, RED, GOLD)
    shield(m, (11.4, 15, -4.2), 5, GOLD, WINE)
    ivy(m, -12, 26, 10, -6.3, r)


def quarry(m, r):
    """Bare rock with a wooden lookout on it."""
    for s in (-1, 1):
        pole(m, (s * 4.6 + 2, 8, -1), (s * 4.6 + 2, 15.4, -6), 1, DARK)
        bar(m, (.9, 8, .9), (s * 5 + 2, 19, -6), DARK)
    bar(m, (12, 1, 7), (2, 15.4, -3.8), WOOD)
    bar(m, (11.4, 1, .7), (2, 18.4, -6.3), LIGHT)
    for i, c in enumerate((RED, GOLD, BLUE)):
        shield(m, (-1.5 + i * 3.5, 17.6, -6.9), 3, c, WHITE if i != 1 else WINE)
    for s in (-1, 1):
        bar(m, (13, .8, 4.6), (2, 23.6, -3.8 + s * 1.9), CLAY if s < 0 else BRICK, (-s * 32, 0, 0))
    for i in range(3):
        rock(m, (4, 3, 3.6), (-10 + i * 9, -.5, -4.6), [MOSS, SHADE, "9a8a74"][i], (0, i * 40, 0))


rampart("medieval_cliff1", 11, knights_wall)
rockface("medieval_cliff2", 23, ["a49684", "8a7e74", "bcaa90", "98907e", "7c8a5c"], quarry)
rampart("medieval_cliff3", 37, bastion)
step("medieval_step", 4, [GREEN, "8c8a80", LEAF, "a49c90"], "74b04e", None, stones=12)
patch("medieval_patch1", 5, count=9)
patch("medieval_patch2", 9, count=8)

# ---- on the walls and along the ways
m = Model("medieval_ledge", 81, ground=False, open_back=True)     # balcony of timber
for i in range(-2, 3):
    bar(m, (3, .8, 7 - abs(i) * .5), (i * 3.05, -.45, -3.5 + abs(i) * .25), [WOOD, LIGHT][i % 2])
for s in (-1, 1):
    pole(m, (s * 5.4, -6, .4), (s * 5.4, -1, -5.4), .9, DARK)
    bar(m, (.8, 3, .8), (s * 6.9, .8, -6), DARK)
bar(m, (14.6, .8, .8), (0, -1.1, -5.7), DARK)
pole(m, (0, -1, -6), (0, -3.7, -6), .35, IRON)
shield(m, (0, -.3, -7.1), 2.6, RED, GOLD)
m = Model("medieval_basket", 83, ground=False)                    # basket full of flowers
bar(m, (.24, 3.8, .24), (0, -1.9, 0), IRON)
m.drum(1.0, 1.4, (0, -4.7, 0), LIGHT, sides=7, top=1.5, bev=0)
for i in range(5):
    w = i * 72
    bar(m, (1.1, .9, 1.1), polar(w, .85, -3.5), [RED, GOLD, WHITE, RED, "e88ac0"][i], (20, w, 15))
    m.spike(polar(w + 36, 1.3, -3.9), polar(w + 36, 1.9, -5.6 - i % 2), .8, .4, [LEAF, GREEN][i % 2], belly=.3)
m = Model("medieval_post", 85)                                    # the lantern hangs at (0, 8.1, -2)
rock(m, (2.5, 1.2, 2.5), (0, -.1, 0), STONE)
bar(m, (.95, 8.6, .95), (0, 5, 0), WOOD)
bar(m, (1.35, .5, 1.35), (0, 2, 0), IRON)
bar(m, (.6, .6, 3.3), (0, 8.4, -1.1), DARK)
pole(m, (0, 6.4, -.3), (0, 8.3, -1.7), .4, DARK)
m.spike((0, 9.2, 0), (0, 10.6, 0), 1.3, color=GOLD)
shield(m, (0, 5.2, -.65), 1.6, BLUE, GOLD)
m = Model("medieval_lantern", 87, ground=False)                   # around a light of 1 x 1.5 x 1 at y = -1.8
bar(m, (.2, .6, .2), (0, -.3, 0), IRON)
m.drum(1.25, .7, (0, -.75, 0), DARK, sides=6, top=.3, bev=0)
m.drum(1.1, .35, (0, -2.75, 0), DARK, sides=6, bev=0)
for i in range(3):
    bar(m, (.2, 1.7, .2), polar(i * 120 + 30, .9, -1.8), BRASS, (0, -i * 120 - 30, 0))

# ---------------------------------------------------------------- small things without collision
m = Model("medieval_poppy", 71)
for i, (x, z, h, c) in enumerate(((0, 0, 2.3, RED), (1.1, .6, 1.6, WHITE), (-.9, .8, 1.8, "ff9cc0"))):
    pole(m, (x * .6, -.1, z * .6), (x, h, z), .18, GREEN)
    m.drum(.3, .32, (x, h, z), c, sides=5, top=1.9, bev=0)
    bar(m, (.4, .2, .4), (x, h + .2, z), GOLD)
m = Model("medieval_tuft", 73)
for i in range(7):
    a = i * 51.4
    m.spike((0, -.1, 0), polar(a, .5 + i % 3 * .3, 1.3 + i % 2 * .7), .5, .26, [LEAF, GREEN, LIME][i % 3], roll=a)
m = Model("medieval_bush", 74)
for i, (x, z, s, c) in enumerate(((0, 0, 2.6, GREEN), (1.3, -.6, 1.9, LEAF), (-1.3, .3, 1.7, LEAF))):
    bar(m, (s, s * .8, s), (x, s * .36, z), c, (0, i * 35, 0), top=.7)
for i in range(4):
    bar(m, (.5, .4, .5), polar(i * 90 + 30, 1.05 - i % 2 * .5, 1.8 - i % 2 * .1), ["ff9cc0", WHITE][i % 2], (0, i * 30, 20))
m = Model("medieval_pebbles", 75)
for i in range(4):
    rock(m, (1.5 - i * .2, .9, 1.3), polar(i * 100, 1.1, -.12), [STONE, SHADE, PALE, MOSS][i], (0, i * 33, 0))
m = Model("medieval_shroom", 76)
for x, z, h, w in ((0, 0, 2.2, 2.4), (1.4, .7, 1.2, 1.5)):
    bar(m, (w * .3, h, w * .3), (x, h / 2, z), BONE, top=.8)
    m.drum(w * .55, w * .4, (x, h, z), RED, sides=6, top=.5, bev=0)
    for k in range(2):
        bar(m, (w * .18, w * .18, w * .18), (x + w * (.24 - k * .5), h + w * .1, z - w * .3), WHITE, (35, 0, 0))
m = Model("medieval_relic", 77)                                   # a shield somebody has lost, with arrows in it
with m.push((0, .9, 0), (62, 0, 14)):
    shield(m, (0, 0, 0), 2.6, BLUE, GOLD)
    for x, y in ((.5, .6), (-.5, .1)):
        pole(m, (x, y, -.3), (x + .5, y + .5, -2.6), .14, LIGHT)
        bar(m, (.5, .5, .5), (x + .44, y + .44, -2.3), RED, (0, 0, 45))

# ---------------------------------------------------------------- village
def house(name, seed, tiles, cloth, dormer):
    """28 high, 23 x 26 wide, the door is at the front; the chimney stands at (5, 5)."""
    m = Model(name, seed, ao=.65)
    bar(m, (18.4, 3.2, 21.4), (0, 1.5, 0), STONE)
    for s in (-1, 1):
        rock(m, (3, 3.9, 3), (s * 8.3, -.2, -9.8), SHADE if s < 0 else PALE)
    bar(m, (17, 7, 20), (0, 5.6, 0), PLASTER)
    bar(m, (20.4, 1, 23.4), (0, 8.5, 0), DARK)
    bar(m, (19, 7.2, 22), (0, 12.3, 0), PLASTER)
    for s in (-1, 1):                                             # timber frame
        for z in (-1, 1):
            bar(m, (1.2, 7.4, 1.2), (s * 9.5, 12.3, z * 11), WOOD)
        bar(m, (1, 7.4, .8), (s * 1.9, 12.3, -11.1), WOOD)
        pole(m, (s * 2.4, 9.2, -11), (s * 4.3, 15.8, -11), .8, WOOD)
        pole(m, (s * 9.6, 9, -10), (s * 9.6, 15.6, 2), 1, WOOD)
        window(m, (s * 6.4, 12.4, -11.1), 2.8, 3.6)
        for k in (-1, 1):
            bar(m, (1.1, 3.8, .4), (s * 6.4 + k * 2.1, 12.4, -11.3), cloth, (0, k * 16, 0))
        bar(m, (4.2, 1.1, 1.3), (s * 6.4, 9.9, -11.9), LIGHT)
        bar(m, (3.8, .8, 1), (s * 6.4, 10.7, -11.9), [RED, GOLD][s > 0])
    bar(m, (20.4, 1, 23.4), (0, 16.1, 0), DARK)
    m.plate([(-9.6, 16), (9.6, 16), (0, 27)], 21.6, (0, 0, 0), PLASTER)
    for s in (-1, 1):
        pole(m, (s * 4.8, 16.4, -11), (0, 21.8, -11), .8, WOOD)
    bar(m, (1, 11, .9), (0, 21.4, -11.1), WOOD)
    m.drum(1.5, .8, (0, 21.6, -11.2), WARM, (90, 0, 0), sides=6, bev=0)
    roof(m, 12, 15, 27.9, 26, tiles, 2, thick=1.4)
    bar(m, (1.7, 1.6, 27.4), (0, 28.1, 0), DARK)
    for z in (-1, 1):
        m.spike((0, 28, z * 13), (0, 31.6, z * 15), 1.5, color=DARK)
    bar(m, (3.4, 14, 3.4), (5, 24.6, 5), STONE)
    bar(m, (4.5, 1.3, 4.5), (5, 31.8, 5), SHADE)
    if dormer:
        bar(m, (4, 4.4, 5), (-7.4, 21, -2), PLASTER, (0, 90, 0))
        window(m, (-10.1, 21, -2), 2, 2.6, (0, 90, 0))
        with m.push((-7.6, 0, -2), (0, 90, 0)):
            roof(m, 3.6, 22.4, 26, 7, tiles, 1)
    bar(m, (6.6, 8.4, .8), (0, 4.6, -10.2), SHADE)
    bar(m, (4.8, 7.4, .9), (0, 4.3, -10.6), LIGHT)
    for y in (2.4, 6):
        bar(m, (4.9, .6, .3), (0, y, -11.1), IRON)
    bar(m, (6, .8, 3), (0, .3, -12), PALE)
    bar(m, (1.8, 1.8, 8.4), (-10, .9, 0), GREEN)
    for z in (-2, 2):
        bar(m, (1.5, .9, 2), (-10, 2, z), RED if z < 0 else GOLD, (0, 30, 10))
    post(m, 1.6, 4, (10.8, 0, -5), WOOD, 7)


house("medieval_house1", 31, [CLAY, BRICK], NAVY, False)
house("medieval_house2", 32, ["4a76b4", "385a94"], WINE, True)

m = Model("medieval_forge", 33)                                   # yard in front of a house
for s in (-1, 1):
    bar(m, (1.3, 9.6, 1.3), (s * 9.6, 4.8, -3), DARK)
    pole(m, (s * 9.6, 6.4, -3), (s * 6.6, 9.4, -3), .8, WOOD)
for i in range(4):
    bar(m, (5.9, .9, 9), (-8.7 + i * 5.8, 10.2 + i % 2 * .2, 0), [CLAY, BRICK][i % 2], (-13, 0, 0))
rock(m, (6, 4.4, 5), (-6, -.1, .2), SHADE, top=.85)
bar(m, (4.4, .7, 3.4), (-6, 4.3, .2), WARM)
for k in range(3):
    bar(m, (1.5, 1.2, 1.4), (-7.4 + k * 1.5, 4.7, k % 2 - .4), DARK, (0, k * 40, 0), top=.7)
rock(m, (6, 2.6, 2.6), (-6, 7, 1.6), STONE, top=.6, wild=.02)
post(m, 1.7, 2.3, (3, 0, 0), WOOD, 7)
bar(m, (3.2, 1, 2), (3, 2.8, 0), IRON)
bar(m, (5, 1.3, 2.6), (3, 3.9, 0), IRON)
m.spike((.8, 4.1, 0), (-1.8, 4.3, 0), 2, 1.1, STEEL, belly=.05)
with m.push((3.4, 4.8, 0), (0, 18, 0)):                           # the blade that becomes a legend
    bar(m, (.9, .3, 5), (0, 0, -.6), MAGIC)
    bar(m, (2.6, .5, .5), (0, 0, 2), GOLD)
    bar(m, (.5, .5, 1.8), (0, 0, 3), DARK)
post(m, 1.5, 2.8, (8, 0, 1.4), LIGHT, 7)
for k in range(2):
    pole(m, (7.5 + k * .6, 1, 1.4), (7 + k * 1.2, 7, 1.8 - k * .4), .35, [STEEL, WOOD, STEEL][k])

m = Model("medieval_mill", 35, ao=.6)                                    # 56 high, the sails turn at (0, 40.3, -11)
post(m, 12.2, 5, (0, -.2, 0), SHADE, 8, .96)
for i in range(4):
    post(m, 11.3 - i * 1.15, 9.5, (0, 4.6 + i * 9.5, 0), PLASTER if i % 2 == 0 else "ecd6aa", 8, .9, tone=1)
    if i:
        post(m, 11.2 - i * 1.15, 1.1, (0, 13.4 + i * 9.5, 0), DARK, 8)
post(m, 14, 1.1, (0, 13, 0), WOOD, 8)
for i in range(8):
    w = i * 45 + 22.5
    bar(m, (9.6, .6, .6), polar(w, 12.6, 16.6), LIGHT, (0, -w, 0))
    if i % 2:
        pole(m, polar(w + 22.5, 13.4, 13.6), polar(w + 22.5, 13.5, 17.2), 1, DARK)
post(m, 9.4, 1.4, (0, 42, 0), DARK, 8)
post(m, 9.2, 8, (0, 43, 0), CLAY, 8, .68)
post(m, 6.9, 6, (0, 50.4, 0), BRICK, 8, .45)
m.spike((0, 55.6, 0), (0, 61, 0), 2.4, color=GOLD)
bar(m, (4.6, 5, 9), (0, 40.3, -5.4), WOOD)
bar(m, (6.4, 9, 2), (0, 4.6, -11), SHADE)
bar(m, (4.6, 7.6, 2), (0, 4, -11.5), LIGHT)
for y in (2, 5.8):
    bar(m, (4.7, .6, .3), (0, y, -12.6), IRON)
window(m, (0, 23.5, -8.7), 3, 4)
window(m, (0, 33, -7.6), 2.4, 3)
for i, (x, z) in enumerate(((7.4, -11), (9.6, -9.4))):
    rock(m, (2.6, 3, 2.2), (x, -.1, z), [BONE, LIGHT, BONE][i], (0, i * 40, 0), top=.6)

m = Model("medieval_well", 36)                                    # 13 high
post(m, 4.9, 1.2, (0, -.1, 0), SHADE, 8)
hoop(m, 3.9, 1.5, 3, (0, 2.5, 0), STONE, PALE)
m.drum(3.3, .4, (0, 3.3, 0), "3c9ce0", sides=8, bev=0)
for s in (-1, 1):
    bar(m, (1, 13.4, 1), (s * 3.9, 6.6, 0), DARK)
with m.push((0, 0, 0), (0, 90, 0)):
    roof(m, 4.6, 12.2, 17.6, 11, [CLAY, BRICK], 2)
bar(m, (11.6, 1, 1), (0, 17.9, 0), DARK)
m.drum(.7, 7, (0, 9.1, 0), LIGHT, (0, 0, 90), sides=6, bev=0)
bar(m, (.7, 3, .7), (4.9, 8.2, 0), IRON)
bar(m, (.25, 3, .25), (0, 7.4, 0), BONE)
m.drum(1, 1.8, (0, 5.4, 0), WOOD, sides=7, top=1.25, bev=0)

m = Model("medieval_stall", 37)                                   # stall of the market, 16 high
for s in (-1, 1):
    bar(m, (1, 10.4, 1), (s * 6.4, 5.2, -4), DARK)
    bar(m, (1, 13, 1), (s * 6.4, 6.5, 4), DARK)
for i in range(-2, 3):
    c = RED if i % 2 == 0 else WHITE
    bar(m, (3.1, .6, 12.6), (i * 3.1, 11.9, 0), c, (-17, 0, 0))
    m.plate([(-1.5, 0), (1.5, 0), (1.5, -1.6), (0, -2.6), (-1.5, -1.6)], .4, (i * 3.1, 10.3, -6.3), c)
bar(m, (13.4, 2.6, 4.2), (0, 1.3, -3), WOOD)
bar(m, (14.2, .8, 5), (0, 3, -3), LIGHT)
for i in range(4):
    x, c = i * 3.3 - 4.95, [RED, GOLD, LIME, "e8883c"][i]
    bar(m, (2.8, .9, 2.8), (x, 3.7, -3), DARK)
    for k in range(2):
        bar(m, (1.5, 1.3, 1.5), (x + k * 1.2 - .6, 4.5, -3.4 + k * .8), c, (20, k * 40, 10))
m.drum(1.3, 1.2, (4, 7, 3.6), "f0a04c", (90, 0, 0), sides=7, bev=0)
for i in range(2):
    m.spike((-5 + i * 1.5, 9.6, 3), (-5 + i * 1.5, 6.4, 3), 1, color=[WINE, CLAY, WINE][i])
post(m, 1.5, 3, (8.6, 0, -1), WOOD, 7, 1.1)

m = Model("medieval_pavilion", 38)                                # tent of a knight, 24 high, radius 8
for i in range(8):
    w = i * 45
    c, d = (BLUE, NAVY) if i % 2 == 0 else (WHITE, "e4d8c8")
    bar(m, (6.7, 12, 1.4), polar(w, 7.3, 6), c if i else DARK, (0, -w, 0), bev=0)
    a, b = polar(w - 22.5, 9.6, 11.6), polar(w + 22.5, 9.6, 11.6)
    m.solid([a, b, (0, 24.4, 0), polar(w, 7, 11)], [(0, 1, 2), (0, 3, 1), (1, 3, 2), (2, 3, 0)], c)
    m.plate([(-3.6, 0), (3.6, 0), (0, -3)], .5, polar(w, 9, 12), d, (0, -w, 0))
for s in (-1, 1):
    bar(m, (2.4, 11, 1), (s * 2.9, 5.6, -8.1), GOLD, (0, s * 14, s * 7))
m.gem((2, 2, 2), (0, 24.6, 0), GOLD, sides=6)
shield(m, (0, 13.6, -9.7), 3.2, RED, GOLD, (18, 0, 0))

m = Model("medieval_hay", 39)
post(m, 4.9, 4.4, (0, -.1, 0), STRAW, 8, .92)
post(m, 4.9, 2.4, (0, 4, 0), "dca842", 8, .66)
post(m, 3.5, 2, (0, 6, 0), STRAW, 7, .3)
pole(m, (4.4, 0, -3), (2.4, 9, -1.4), .45, WOOD)
for k in (-1, 0, 1):
    m.spike((2.4 + k * .7, 8.6, -1.4), (2 + k * .8, 11, -1), .4, color=IRON)

m = Model("medieval_cart", 40)
bar(m, (7, 1, 11.4), (0, 3.4, 0), WOOD)
for s in (-1, 1):
    bar(m, (.7, 2.2, 11.4), (s * 3.6, 4.9, 0), LIGHT, (0, 0, -s * 10))
    wheel(m, (s * 4.3, 2.7, 1.6), 2.7, .9)
    pole(m, (s * 2.4, 3.2, -5), (s * 2, 1.4, -12.6), .6, DARK)
rock(m, (6.2, 3.4, 9.6), (0, 3.8, .2), STRAW, top=.66)
m.drum(1.1, 3, (.6, 7.4, 1), WOOD, (0, 20, 90), sides=7, bev=0)
bar(m, (1.8, 1.5, 1.8), (-1, 7.3, -2), CLAY, (0, 20, 0))

m = Model("medieval_barrels", 41)
for i in range(3):
    x, _, z = polar(-i * 120, 2.3)
    post(m, 1.9, 4.2, (x, 0, z), [WOOD, LIGHT, WOOD][i], 8)
    post(m, 2.05, .8, (x, 1.7, z), IRON, 8)
m.drum(1.5, 3.4, (0, 5.8, 0), WOOD, (90, 30, 0), sides=8, bev=0)
bar(m, (.5, .5, .7), (0, 6, -1.9), BRASS, (0, 30, 0))

m = Model("medieval_sign", 42)
rock(m, (2.2, 1.1, 2), (0, -.1, 0), STONE)
bar(m, (.9, 9.6, .9), (0, 4.8, 0), DARK)
m.plate([(-1.2, -.9), (4.2, -.9), (5.6, 0), (4.2, .9), (-1.2, .9)], .6, (0, 7.6, -.6), LIGHT, (0, 0, 4))
m.plate([(1.2, .9), (-3.6, .9), (-5, 0), (-3.6, -.9), (1.2, -.9)], .6, (0, 5.3, -.6), WOOD, (0, 0, 5))
bar(m, (3.4, .3, .2), (1.6, 7.7, -1), DARK, (0, 0, 4))
bar(m, (3, .3, .2), (-1.6, 5.2, -1), BONE, (0, 0, 5))
m.spike((0, 9.4, 0), (0, 11, 0), 1.3, color=GOLD)

m = Model("medieval_boulder", 43)                                 # about 6 wide
m.rock((5.8, 4.4, 5), (0, -.4, 0), "a49684", (0, 12, 0))
rock(m, (3, 2.6, 3), (2.6, -.3, -1.5), SHADE, (0, 40, 6))
bar(m, (4.2, .7, 3.6), (-.1, 3.9, .1), GREEN, (0, 14, 3), top=.8)

m = Model("medieval_torch", 44, ground=False)                     # bowl of fire, the foot of the bowl is y = 0
m.drum(.9, 1.3, (0, .65, 0), IRON, sides=6, top=1.6, bev=0)
for i in range(3):
    m.spike(polar(i * 120, 1.2, .6), polar(i * 120, 2, 2.4), .6, color=BRASS)
m.spike((0, 1.1, 0), (0, 4.2, 0), 1.7, color=WARM)
m.spike((.3, 1.1, -.2), (.9, 3, -.5), 1, color="ffa05c*")
m.spike((0, .2, 0), (0, -1.3, 0), 1, color=IRON)

m = Model("medieval_sheep", 45)                                   # front = head
bar(m, (3.8, 3, 5.2), (0, 3.1, 0), WHITE)
bar(m, (3, 1, 4), (0, 4.8, .2), PLASTER)
for s in (-1, 1):
    for z in (-1.5, 1.6):
        bar(m, (.8, 1.9, .8), (s * 1.1, .9, z), "4a3e44")
    bar(m, (1.3, .5, .8), (s * 1.3, 4.6, -3), "4a3e44", (0, 0, s * -16))
    bar(m, (.45, .5, .2), (s * .55, 4.3, -4.2), WHITE)
bar(m, (1.8, 2, 2), (0, 3.9, -3.2), "4a3e44", (12, 0, 0))
bar(m, (1.9, .9, 1.4), (0, 5.1, -2.9), WHITE)
bar(m, (1, 1, .8), (0, 3.6, 2.9), WHITE)

# ---------------------------------------------------------------- towers and trees
m = Model("medieval_watch", 46)                                   # the archers stand at y = 44
for i, s in enumerate((-1, 1)):
    for z in (-1, 1):
        pole(m, (s * 5.4, 0, z * 5.4), (s * 7, 56.8, z * 7), 1.5, DARK)
bar(m, (13, 2.6, 13), (0, 1.2, 0), SHADE)
bar(m, (9.4, 14.4, 9.4), (0, 9.4, 0), WOOD)
for y in (6.6, 11.6):
    bar(m, (10, .9, 10), (0, y, 0), LIGHT)
bar(m, (11.8, 1.1, 11.8), (0, 17, 0), DARK)
bar(m, (3.8, 6.4, .8), (0, 5.4, -4.9), DARK)
window(m, (0, 14.2, -4.9), 2, 2.4)
for i in range(4):
    with m.push((0, 0, 0), (0, i * 90, 0)):
        pole(m, (-5.8, 18, -6), (6.2, 41.6, -6.6), .9, WOOD)
        if i % 2 == 0:
            pole(m, (5.8, 18, -5.8), (-6.2, 41.6, -6.4), .9, WOOD)
        bar(m, (15.6, 2.7 + i % 2 * .16, .9), (0, 45.5, -7.5), WOOD if i % 2 else LIGHT)
        bar(m, (1.2, 1.2, 3), (0, 42.6, -7), DARK)
        # A quarter of the roof, in two steps.
        for k, (lo, hi, a, b) in enumerate(((56.2, 62.4, 9.9, 5.2), (61.6, 70, 6, .1))):
            m.solid([(-a, lo, -a), (a, lo, -a), (b, hi, -b), (-b, hi, -b), (0, lo, 0), (0, hi - .4, 0)],
                    [(0, 1, 2, 3), (1, 4, 5, 2), (4, 0, 3, 5), (0, 4, 1), (3, 2, 5)], [[RED, WINE], [WHITE, GOLD]][i % 2][k if i % 2 == 0 else 0], 1 - k * .05)
bar(m, (16, 1.4, 16), (0, 43.3, 0), WOOD)
m.gem((1.8, 2, 1.8), (0, 70.4, 0), GOLD, sides=6)
shield(m, (0, 45.2, -8.3), 4.4, BLUE, GOLD)
banner(m, (0, 42, -8.7), 5.4, 12, BLUE, NAVY)
for s in (-1, 1):
    pole(m, (3 + s * 1.2, 0, 8.6), (3 + s * 1.2, 44, 7.6), .5, LIGHT)
for k in range(6):
    bar(m, (2.6, .5, .5), (3, 4 + k * 7, 8.5 - k * .16), DARK)

m = Model("medieval_pine", 47)                                    # 40 high
post(m, 1.4, 11, (0, -.2, 0), DARK, 6, .9)
for i, (y, r, h) in enumerate(((7, 9, 11.5), (14.6, 7.6, 10.5), (22, 5.9, 9.5), (29, 4.1, 11.4))):
    with m.push((0, 0, 0), (i * 2 - 3, i * 25, 2 - i)):
        post(m, r, h, (0, y, 0), ["245c46", PINE, "35805a", "459464"][i], 7, .22 if i < 3 else .03)

m = Model("medieval_oak", 48)                                     # 46 high, with a swing and a house of owls
m.box((6.4, 26, 6.4), (0, 12.6, 0), WOOD, top=.78)
for i in range(4):
    w = -(i * 90 + 23)
    m.spike(polar(w, 1.6, 4.6), polar(w, 10, -.6), 3.6, color=DARK if i % 2 else WOOD, belly=.1, foot=.95)
    m.spike(polar(w, 1, 19), polar(w, 11, 32), 3.4, color=WOOD, belly=.1, foot=.95)
    y = 32 + i % 2 * 3.6
    bar(m, (16, 11, 15), polar(w, 9.4, y), [GREEN, LEAF][i % 2], (4, i * 57, 5), bev=2, top=.82)
    if i < 3:
        bar(m, (8, 4.4, 7.6), polar(w + 30, 11.4, y + 6.6), [LEAF, LIME][i % 2], (6, i * 40, -6), top=.75, bev=1)
m.box((18, 13, 18), (0, 41, 0), LEAF, (0, 20, 0), bev=2.4, top=.72)
bar(m, (9, 4, 9), (1, 48, 1), LIME, (0, 45, 4), top=.7, bev=1)
for s in (-1, 1):
    pole(m, (10 + s * 1.6, 28, -5), (10 + s * 1.6, 3.4, -5), .25, BONE)
bar(m, (4.4, .5, 1.8), (10, 3.3, -5), LIGHT)
m.drum(1.7, .8, (0, 14, -3), DARK, (90, 0, 0), sides=7, bev=0)
for s in (-1, 1):
    bar(m, (.7, .8, .3), (s * .7, 14.2, -3.5), WARM)
for w in (-60, 15, 100):
    bar(m, (1.7, 1.7, 1.7), polar(w, 14.5, 27.6), RED, (0, w, 0), top=.7)

# ---------------------------------------------------------------- what the knights have built
m = Model("medieval_statue", 49)                                  # 40 high, stands in a fountain
hoop(m, 12.9, 1.9, 2.1, (0, .85, 0), STONE, PALE, 8)
m.drum(12.9, .3, (0, 1.45, 0), "44a8ec", sides=8, bev=0)
bar(m, (11.4, 3, 11.4), (0, 1.8, 0), SHADE)
m.box((10.4, 7, 10.4), (0, 6.2, 0), PALE, bev=.7)
bar(m, (12.8, 1.6, 12.8), (0, 10.3, 0), STONE)
for i in range(4):
    w = i * 90
    with m.push((0, 0, 0), (0, w, 0)):
        if i == 0:
            shield(m, (0, 6.4, -5.5), 4.6, RED, GOLD)
        else:
            bar(m, (2.6, 2.4, 1.8), (0, 4.6, -5.8), BRASS)
            bar(m, (.8, 4, .8), (0, 2.8, -7), "a4dcf8")
with m.push((0, 11, 0), scale=1.208):
    for s in (-1, 1):
        bar(m, (3.5, 3, 5), (s * 2.5, 1.5, -.6), IRON)
        bar(m, (3, 4.4, 3.4), (s * 2.5, 4.7, 0), STEEL)
        bar(m, (2, 1.6, 1), (s * 2.5, 5.4, -1.9), BRASS)
        bar(m, (5, 3.6, 5.4), (s * 5.7, 14.3, 0), STEEL, (0, 0, -s * 14), bev=.8)
        m.spike((s * 7, 15.6, 0), (s * 9.4, 18, 0), 1.6, color=GOLD)
    bar(m, (9, 8, 5.2), (0, 11, 0), STEEL, bev=.9, top=(1.1, 1))
    bar(m, (4.6, 11, 5.8), (0, 8.4, 0), BLUE)
    shield(m, (0, 11.6, -3), 3.4, GOLD, WINE, rim=BRASS)
    bar(m, (9.4, 1.3, 5.9), (0, 7.3, 0), DARK)
    m.plate([(-4.4, 0), (4.4, 0), (6.6, -15.4), (-6.6, -15.4)], .9, (0, 15.6, 3.2), RED, (-7, 0, 0))
    m.box((5.6, 6, 5.6), (0, 18.2, 0), STEEL, bev=1)
    bar(m, (4.6, .8, .6), (0, 18.9, -2.8), MAGIC)
    m.spike((0, 16.6, -2.6), (0, 18.2, -4.4), 3, 2, IRON, belly=.1)
    bar(m, (1, 3, 6.4), (0, 21.4, .3), GOLD)
    for k in range(3):
        m.spike((0, 22.4, -1.6 + k * 1.8), (0, 26 - k * .8, .8 + k * 3), 2, 1.8, RED, belly=.4)
    bar(m, (3, 6, 3), (-6.2, 10.6, -.6), IRON)
    shield(m, (-6.2, 9, -3.4), 7, RED, GOLD)
    pole(m, (6.2, 13, 0), (6.2, 13, -7.4), 3, IRON)
    bar(m, (2.6, 2.6, 2.8), (6.2, 13, -7.4), STEEL)
    bar(m, (1.4, 5, 1.4), (6.2, 12.6, -7.4), DARK)
    bar(m, (6.4, 1.3, 1.8), (6.2, 15.8, -7.4), GOLD)
    m.spike((6.2, 16, -7.4), (6.2, 31, -7.4), 2.3, .9, MAGIC, belly=.5, foot=.9)

m = Model("medieval_catapult", 50)                                # 24 high
for s in (-1, 1):
    bar(m, (1.9, 2.5, 24.4), (s * 5, 4, 0), WOOD, bev=.4)
    pole(m, (s * 5, 4, 7.6), (s * 5, 15.4, -1), 1.8, DARK)
    pole(m, (s * 5, 4, -9.6), (s * 5, 15.4, -1), 1.8, DARK)
    bar(m, (2.6, 3, 3), (s * 5, 15, -1), IRON, bev=0)
    for z in (-8, 8):
        wheel(m, (s * 7.1, 3.6, z), 3.6, 1.6)
shield(m, (0, 5.2, -10.7), 4.4, RED, GOLD)
for z in (-9.4, 9.4):
    bar(m, (11, 1.8, 1.8), (0, 4.6, z), DARK)
m.drum(1, 13.4, (0, 15, -1), IRON, (0, 0, 90), sides=6, bev=0)
m.drum(1.5, 8.4, (0, 5.4, -5), BONE, (0, 0, 90), sides=6, bev=0)
pole(m, (0, 5, -5), (0, 23, 7.3), 2, WOOD)
with m.push((0, 23, 7.3), along((0, 19, 13))):
    bar(m, (6.4, 5.4, 1.6), (0, 1, .7), DARK)
    for s in (-1, 1):
        bar(m, (1, 5.1, 2.4), (s * 3, 1, -.6), LIGHT)
    m.gem((5, 5, 5), (0, 1, -2.4), SHADE, (20, 30, 0), sides=7)
    bar(m, (5.1, .9, 3), (0, 1, -2.4), WARM, (20, 30, 20))
for k in range(2):
    m.gem((2.8, 2.6, 2.8), (-1.5 + k * 2.8, 1.1, 12.4 + k), [SHADE, STONE][k], sides=6)

m = Model("medieval_siege", 51)                                   # rolling tower, 50 high
for i in range(3):
    w, y = 18.6 - i * 2.4, 3 + i * 15.6
    bar(m, (w, 15.4, w), (0, y + 7.8, 0), [WOOD, LIGHT, WOOD][i], bev=0)
    bar(m, (w + 1.6, 1.4, w + 1.6), (0, y + 15.4, 0), IRON)
    for s in (-1, 1):
        bar(m, (1.8, 15, 1.8), (s * w / 2, y + 7.6, -w / 2), DARK)
        if i == s % 3 // 2:
            shield(m, (s * (w / 2 - 4.6), y + 9, -w / 2 - .3), 5.6, [RED, BLUE][i], GOLD)
        pole(m, (s * (w / 2 + .1), y + 1.4, -w / 2 + 2), (s * (w / 2 + .1), y + 14, w / 2 - 2), 1, DARK)
    if i:
        bar(m, (3.4, 5, .8), (0, y + 8, -w / 2 - .1), DARK)
for i in range(4):
    with m.push((0, 49.8, 0), (0, i * 90, 0)):
        for s in (-1, 1):
            bar(m, (4.6, 4, 1.4), (s * 4, 2, -6.8), LIGHT)
with m.push((0, 42.3, -13), (28.6, 0, 0)):                        # bridge with hooks
    bar(m, (10, 1, 14), (0, 0, 0), WOOD)
    for z in (-4, 2):
        bar(m, (10.6, .5, 1), (0, .6, z), IRON)
for s in (-1, 1):
    pole(m, (s * 5, 49, -7), (s * 5, 46, -18), .4, IRON)
    for z in (-6, 6):
        wheel(m, (s * 10.2, 4, z), 4, 1.8)
m.drum(1.9, 9, (0, 7.4, -12), WOOD, (90, 0, 0), sides=7, bev=0)   # the ram, with the head of a goat
bar(m, (4.6, 4.2, 5), (0, 7.4, -17.4), IRON, bev=.8, top=.85)
for s in (-1, 1):
    horn(m, BRASS, [(s * 2, 9, -17, 1.5), (s * 4.6, 10.4, -15.4, 1.3), (s * 5.4, 8, -16.4, 0)])
    bar(m, (.9, .7, .4), (s * 1.3, 8.2, -20), WARM)

m = Model("medieval_sword", 52)                                   # 42 high, nobody could pull it out so far
rock(m, (17, 7.8, 15), (0, -.4, 0), SHADE, (0, 23, 0), top=.72)
rock(m, (12, 5.4, 10.6), (.6, 6.6, 0), STONE, (0, 57, 0), top=.66)
for i in range(3):
    rock(m, (4.6, 3.4, 4), polar(i * 110 - 50, 9, -.4), [MOSS, STONE, "a49684"][i], (0, i * 37, 0))
bar(m, (7, .9, 5.6), (-2.6, 7.6, -2), GREEN, (0, 30, 4), top=.8)
with m.push((0, 0, 0), (0, 0, 5.73)):
    for s in (-1, 1):                                             # two sides of a cut blade
        m.solid([(0, 9, -1), (s * 2.9, 9, 0), (0, 9, 1), (0, 35, -1), (s * 2.5, 35, 0), (0, 35, 1)],
                [(0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5), (0, 2, 1), (3, 4, 5)], STEEL if s < 0 else "e6eef8", 1)
    for k in range(4):                                            # runes
        bar(m, (.7, 2.8, 2.5), (0, 14.4 + k * 5, 0), MAGIC)
        bar(m, (1.9, .6, 2.1), ((k % 2 - .5) * .9, 14.8 + k * 5, 0), MAGIC, (0, 0, 35 if k % 2 else -35))
    bar(m, (9, 2.4, 3), (0, 35.4, 0), GOLD)
    for s in (-1, 1):
        horn(m, GOLD, [(s * 4, 35.4, 0, 2.2), (s * 7, 36, 0, 2), (s * 8.6, 38.6, 0, 0)], BRASS)
    m.gem((3.4, 3.4, 4), (0, 35.4, 0), RED, sides=6)
    for k in range(3):
        bar(m, (2.3, 2.6, 2.3), (0, 37.8 + k * 2.4, 0), DARK if k % 2 == 0 else WINE, top=.8, bev=0)
    m.gem((4, 4, 4), (0, 46, 0), GOLD, sides=6)
for k in range(2):
    w = 130 + k * 90
    m.crack([polar(w, 2.4, 11.9), polar(w + 8, 4.8, 9), polar(w - 5, 6.6, 6.4)], .7, MAGIC, polar(w, .7, .7), .5)

m = Model("medieval_skeleton", 53)                                # what is left of a dragon
bar(m, (8.4, 6, 8), (0, 5.4, -11), BONE, (-5, 0, 0), bev=1.2)
bar(m, (6.2, 3.4, 9), (0, 4.9, -18), BONE, (6, 0, 0), bev=.9, top=.84)
bar(m, (5.6, 1.5, 11), (0, .9, -16), "cdbb92", bev=0)
for s in (-1, 1):
    bar(m, (2.2, 2, 2), (s * 3.2, 6, -14.6), "4a3a40", (0, s * -20, 0))
    bar(m, (1, 1, 1.4), (s * 3.3, 6, -15), FEY, (0, s * -20, 0))
    horn(m, "b09a70", [(s * 2.8, 8, -9, 2), (s * 5, 11.6, -5, 1.6), (s * 6.4, 16, -3.4, 0)])
    for k in range(2):
        m.spike((s * 2.5, 3.8, -21 + k * 4), (s * 2.6, .8, -21.4 + k * 4), 1.5, color=WHITE, belly=.1)
for i in range(6):
    y, z = [5, 13.6, 12.2, 10.6, 9, 7.2][i], [-7, -2, 3, 8, 13, 18][i]
    bar(m, (2.2, 2, 3.6), (0, y, z), BONE, (-30 if i == 0 else 16, 0, 0))
    m.spike((0, y + .7, z), (0, y + 4.4 - i * .4, z + 1.8), 1.2, 2.2, "cdbb92", belly=.1)
    if 0 < i < 5:
        for s in (-1, 1):
            k = 8.6 - i
            pole(m, (s * .6, y, z), (s * k, y * .62, z), 1.3, BONE)
            m.spike((s * k, y * .66, z), (s * (k - 2.6), -.4, z + 1), 1.4, color=BONE, belly=.1, foot=.95)
horn(m, BONE, [(0, 7, 19, 1.8), (1.4, 3, 23, 1.5), (5, 1, 27, 1.1), (9, .6, 28, 0)], "cdbb92")
for s in (-1, 1):                                                 # wings
    knee = (s * 14, 20.6, 2)
    pole(m, (s * 1, 13, 0), knee, 1.5, BONE, end=.8)
    for k in range(3):
        m.spike(knee, (s * (18 - k * 4), 0 + k, 5 + k * 6), 1.2, color=["cdbb92", BONE][k % 2], belly=.05, foot=.9)
    skin(m, knee, (s * 17.2, 5, 4.5), (s * 14, 5, 10), WINE, .3)
bar(m, (4, .9, .9), (3, 9, 5.6), STEEL, (0, 0, 60))               # the lance that did it
pole(m, (4, 10.6, 5.6), (9, 19, 5.6), .7, WOOD)

m = Model("medieval_crypt", 54)                                   # 20 high
bar(m, (17.4, 2, 19.4), (0, 1, 0), SHADE)
bar(m, (9, 1, 3), (0, .5, -11), STONE)
m.box((13, 12, 15), (0, 7.6, 1), STONE, bev=.5)
bar(m, (15, 1.6, 18.4), (0, 13.2, -.4), PALE)
m.plate([(-7.6, 13.8), (7.6, 13.8), (0, 19.6)], 16, (0, 0, -.2), STONE)
roof(m, 9, 13.4, 20, 18.6, ["6a6678", "585468"], 2, -.4)
for s in (-1, 1):
    post(m, 1.3, 10.4, (s * 5.6, 2, -8), PALE, 7, .88)
    bar(m, (3.3, 1.2, 3.3), (s * 5.6, 2.5, -8), SHADE)
    bar(m, (3, 1.2, 3), (s * 5.6, 12, -8), SHADE)
    with m.push((s * 7, 14, -8.8), (0, 0, 0)):                    # gargoyles
        m.box((2.6, 2.4, 3.4), (0, 1.1, 0), SHADE, bev=.4)
        m.spike((s * .8, 2, .6), (s * 3.2, 5, 2), 1.6, .6, SHADE)
        bar(m, (1.7, .4, .3), (0, 1.5, -1.75), FEY)
m.plate([(-2.8, 0), (2.8, 0), (2.8, 6.6), (0, 9.4), (-2.8, 6.6)], .8, (0, 2, -6.8), "3a3444")
bar(m, (.7, 7, .4), (0, 5.8, -7.3), FEY)
for y in (4, 7):
    bar(m, (5, .6, .5), (0, y, -7.4), IRON)
bar(m, (1, 5, 1), (0, 22.6, -8.6), PALE)
bar(m, (3.4, 1, .8), (0, 23.2, -8.6), PALE)
bar(m, (3, 2.6, .7), (0, 16.4, -8.5), BONE, top=.8)               # skull
for s in (-1, 1):
    bar(m, (.8, .8, .3), (s * .75, 16.5, -8.95), DARK)
    m.spike((s * 7, 12.6, -2 + s), (s * 7.2, 4, -1 + s), 2.6, .8, [GREEN, MOSS][s > 0], belly=.15)

m = Model("medieval_ruin", 55)                                    # round tower that has fallen down, 34 high
for i in range(9):
    high = 34 * (.25 + .75 * abs(math.cos(i / 9 * math.pi * .96)))
    w = -i * 40
    with m.push(polar(w, 10.6), (0, -w, 0)):
        bar(m, (8.3, high * .5, 3.8), (0, high * .25, 0), [SHADE, STONE, STONE][i % 3], bev=0)
        bar(m, (7.9, high * .5, 3.4), (.1, high * .75, 0), [STONE, PALE, STONE][i % 3], (0, 0, 2 - i % 3 * 2), bev=.5, wild=.03)
        if i % 2:
            bar(m, (3.6, 3.4, 3), (-2.2 + i % 3 * 1.4, high + .8, 0), PALE, (0, 0, i % 3 * 5 - 5), bev=0)
        if i % 2 == 0:
            m.spike((3, high * .9, -2), (.4, high * .2, -2.2), 4.4, .9, [GREEN, LEAF][i // 2 % 2], belly=.2)
for k, (w, y) in enumerate(((-30, 8), (52, 6), (28, 24))):
    bar(m, (4, 2.2, 1.4), polar(w, 12.3, y), [PALE, "a69c94"][k % 2], (0, -w, 0))
slit(m, polar(0, 12.6, 20), 2.4, 7)
slit(m, polar(40, 12.6, 17), 2, 6, (0, -40, 0))
for i in range(4):
    rock(m, (4.4, 3, 3.4), polar(-150 - i * 20, 7 - i * 2 + i % 2 * 6, -.3), [STONE, PALE, SHADE][i % 3], (18, i * 50, 12))
for i in range(4):
    w = 60 - i * 26
    bar(m, (4.6, 1.2, 3), polar(w, 7.4, 3 + i * 3.2), SHADE, (0, -w, 0))

# ---------------------------------------------------------------- camp life
m = Model("medieval_table", 56)                                   # the round table, for eight
m.drum(12, .8, (0, .15, 0), PALE, sides=10, bev=0)
post(m, 2.6, 4, (0, .4, 0), DARK, 6, .8)
m.drum(7.8, 1.2, (0, 5, 0), WOOD, sides=10, bev=0)
m.drum(6.4, .3, (0, 5.62, 0), LIGHT, sides=10, bev=0)
for i in range(2):
    bar(m, (.8, .26, 12), (0, 5.75 + i * .03, 0), BRASS, (0, i * 90 + 22.5, 0))
m.drum(2.2, .5, (0, 5.95, 0), MAGIC, sides=6, bev=0)
for i in range(8):
    w = i * 45
    with m.push((0, 0, 0), (0, w, 0)):
        king = i == 0
        high, c = 9 if king else 5.6, GOLD if king else RED if i % 2 == 0 else BLUE
        bar(m, (2.9, 2.8, 2.8), (0, 2, -10), DARK, bev=0)
        bar(m, (3.2, high, .8), (0, .4 + high / 2, -11.5), c)
        if king:
            for x in (-1.1, 0, 1.1):
                m.spike((x, high + .2, -11.5), (x * 1.3, high + 3 - abs(x), -11.5), 1.1, color=GOLD)
        else:
            bar(m, (3.5, .7, 1), (0, high + .5, -11.5), GOLD)
        if i % 2:
            bar(m, (.8, 1.3, .8), (0, 6.3, -6), GOLD, top=1.4)

m = Model("medieval_camp", 57)
for i in range(6):
    rock(m, (2.2, 1.8, 1.8), polar(-i * 60, 3.1, -.2), [SHADE, STONE][i % 2], (0, i * 50, 0))
for i in range(3):
    pole(m, polar(i * 60, 2, .6), polar(i * 60 + 180, 2, 1.4), 1, DARK)
    pole(m, polar(-i * 120, 3.9), polar(-i * 120 + 180, .5, 10.6), .5, WOOD)
for i in range(4):
    m.spike(polar(i * 90, .7, .8), polar(i * 90 + 40, .9, 3.2 + i % 2), 1.1, color=WARM if i % 2 else "ffa05c*")
m.drum(1.3, 2, (0, 5.7, 0), IRON, sides=7, top=1.25, bev=0)
m.drum(1.4, .3, (0, 6.7, 0), LIME, sides=7, bev=0)
bar(m, (.2, 3, .2), (0, 8.4, 0), IRON)
for i in range(2):
    w = -(i * 137.5 + 28.6)
    m.drum(1, 6.4, polar(w, 6, .9), WOOD, Matrix.Rotation(math.radians(-w), 4, "Y") @ Matrix.Rotation(math.radians(90), 4, "Z"), sides=7, bev=0)

m = Model("medieval_targets", 58)
for i in (-1, 0, 1):
    with m.push((i * 8, 0, abs(i) * 2), (0, i * -14, 0)):
        for s in (-1, 1):
            pole(m, (s * 2.9, 0, -.6), (s * 1.6, 9.4, 1), .8, DARK)
        with m.push((0, 5, 0), (8, 0, 0)):
            for k, (r, c) in enumerate(((3.7, STRAW), (2.7, WHITE), (1.5, RED))):
                m.drum(r, 1.3 + k * .24, (0, 0, 0), c, (90, 0, 0), sides=8, bev=0)
            pole(m, (i * .9, .5 + i * .6, -1), (i * .9 + .6, .9 + i * .6, -4), .25, LIGHT)
            bar(m, (.9, .9, .9), (i * .9 + .55, .87 + i * .6, -3.7), GOLD, (0, 0, 45))

m = Model("medieval_rack", 59)
for s in (-1, 1):
    bar(m, (1.1, 7.6, 1.1), (s * 6.3, 3.6, 0), DARK)
    bar(m, (1.3, .9, 4), (s * 6.3, .4, 0), DARK)
    m.spike((s * 6.3, 7.3, 0), (s * 6.3, 9, 0), 1.2, color=GOLD)
for y in (2, 6):
    bar(m, (13, .8, .9), (0, y, 0), WOOD)
for i in (-1, 0, 1):
    shield(m, (i * 4, 3.9, -.9), 3.2, [RED, GOLD, BLUE][i + 1], GOLD if i else WINE, (9, 0, 0))
for i, x in enumerate((-2, 2, 5.4)):
    pole(m, (x, 0, 1.2), (x, 10, .4), .4, LIGHT)
    if i == 1:                                                    # axe
        m.plate([(.1, -.6), (1.6, -1.5), (1.9, 0), (1.6, 1.5), (.1, .6)], .4, (x, 9, .5), STEEL)
    else:
        m.spike((x, 9.6, .4), (x, 12.6, .2), 1.1, .5, STEEL, belly=.25)
bar(m, (2.4, 2.4, 2.4), (-4.2, 7.7, 0), STEEL, top=.8)
bar(m, (1.9, .4, .3), (-4.2, 7.8, -1.2), DARK)
m.spike((-4.2, 8.8, .4), (-4.2, 11, 1.6), 1, color=RED)

# ---- the tournament
m = Model("medieval_barrier", 60)                                 # 9 long
for i in range(3):
    bar(m, (3.05, 3.4, 1 + i % 2 * .1), (-3 + i * 3, 3, 0), [RED, WHITE, RED][i], (0, 0, 0))
bar(m, (8.96, .7, 1.5), (0, 4.9, 0), GOLD)
bar(m, (1.4, 6, 1.7), (-4.5, 3, 0), DARK)
m.spike((-4.5, 5.9, 0), (-4.5, 7.6, 0), 1.4, color=GOLD)
m = Model("medieval_quintain", 61)                                # the shield hangs at (3.6, 7, 0)
rock(m, (3.4, 1.4, 3.4), (0, -.1, 0), STONE)
bar(m, (1.2, 10.4, 1.2), (0, 5.2, 0), DARK)
bar(m, (9, 1, 1), (.2, 9.2, 0), LIGHT)
with m.push((3.9, 7, 0), (0, 90, 0)):
    shield(m, (0, 0, 0), 4.2, RED, GOLD)
pole(m, (-3.9, 9, 0), (-3.9, 6.6, 0), .25, BONE)
m.gem((2, 2.8, 2), (-3.9, 5.4, 0), LIGHT, sides=6)
m.spike((0, 10.2, 0), (0, 12, 0), 1.5, color=GOLD)
m = Model("medieval_stand", 62)                                   # of the nobles, 56 wide, looks to the field
r = m.rng
for row in range(3):
    top = 3 + row * 3.2
    for k in range(2):
        bar(m, (28, top, 5), (-14 + k * 28, top / 2, -4 + row * 5), [WOOD, LIGHT][(row + k) % 2], bev=.3)
    if row < 2:
        for i in range(4):
            x = (i - 1.5) * 12 + r.uniform(-1, 1)
            c = [RED, BLUE, GOLD, ROYAL, "e8883c", GREEN, WHITE][(i * 3 + row * 2) % 7]
            z = -3.6 + row * 5
            bar(m, (3.2, 3.8, 2.4), (x, top + 1.9, z), c, top=.75)
            bar(m, (2.2, 2.2, 2.2), (x, top + 4.8, z), "ffd6ac")
            if i % 2 == 0:
                bar(m, (2.5, .9, 2.5), (x, top + 6, z), [DARK, GOLD, "e0a040"][i % 3])
            else:
                m.spike((x, top + 5.6, z), (x, top + 8.4, z + .6), 2.2, color=c)
bar(m, (56, .9, .5), (0, 2.2, -6.6), GOLD)
for i in range(-3, 4):
    c = RED if i % 2 == 0 else WHITE
    bar(m, (8.3, .9, 20.4), (i * 8.2, 19, 1), c, (9.2, 0, 0))
    m.plate([(-4, 0), (4, 0), (4, -2), (0, -4), (-4, -2)], .5, (i * 8.2, 20.4, -9.3 - i % 2 * .1), c)
    if i % 3 == 0:
        bar(m, (1.3, 17.6, 1.3), (i * 8.2, 8.8, 8.7), DARK)
        bar(m, (1.3, 20, 1.3), (i * 8.2, 10, -7.2), DARK)
with m.push((0, 22.6, -8)):                                       # the crown over the middle
    bar(m, (7, 2, 2), (0, 0, 0), GOLD)
    for k in (-1, 0, 1):
        m.spike((k * 2.6, .8, 0), (k * 3.4, 4.4, 0), 2, color=GOLD)

# ---- fields and graves
m = Model("medieval_wheat", 63)                                   # 17 long
for i in range(4):
    x = -6.4 + i * 4.25
    bar(m, (4.4, 2.2, 2.6), (x, 1, 0), ["dca842", STRAW][i % 2], top=(.86, .6))
    m.spike((x - 1, 1.6, .2), (x - 1.5, 4.2, .5), 1, color=STRAW)
    m.spike((x + .9, 1.6, -.3), (x + 1.3, 3.8, -.7), 1, color="f8dc88")
m = Model("medieval_pumpkin", 64)
m.gem((3, 2.2, 3), (0, 1, 0), "f08838", sides=6)
m.gem((1.7, 1.3, 1.7), (1.9, .6, -1), "d8702c", sides=5)
m.spike((0, 2, 0), (.5, 3.2, .2), .6, color=GREEN)
for i in range(3):
    m.spike((0, .1, 0), polar(i * 120 + 50, 3, .7), 1.6, .4, [LEAF, GREEN][i % 2], belly=.6, roll=90)
m = Model("medieval_scarecrow", 65)
bar(m, (.8, 10, .8), (0, 5, 0), DARK)
bar(m, (9.4, 1.9, 1.9), (0, 7.4, 0), BLUE, (0, 0, 4))
bar(m, (3.8, 5, 2.4), (0, 5.9, 0), RED, top=.8)
bar(m, (1.4, 1.4, .3), (.8, 5.2, -1.2), GOLD, (0, 0, 20))
bar(m, (2.8, 2.8, 2.8), (0, 10.1, 0), STRAW, (0, 8, 5))
for s in (-1, 1):
    bar(m, (.6, .7, .3), (s * .7, 10.4, -1.5), DARK, (0, 8, 45))
    for k in range(2):
        m.spike((s * 4.4, 7.6 + s * .3, 0), (s * 6.4, 7 + k * 1.4, k - .5), .8, color=STRAW)
bar(m, (1.7, .3, .3), (0, 9.3, -1.5), DARK)
m.drum(2.8, .5, (0, 11.6, 0), WOOD, (4, 0, 5), sides=7, bev=0)
m.spike((0, 11.7, 0), (.9, 15.4, .8), 2.9, color=WOOD, belly=.1)
bar(m, (1.1, 1.1, 2), (4, 9, 0), "38343e", (0, 30, 0))      # its friend, the crow
m.spike((3.5, 9.1, -.8), (3, 9, -1.8), .5, color=GOLD)
m = Model("medieval_tomb", 66)
bar(m, (5, .8, 2.6), (0, .2, 0), SHADE)
m.plate([(-2, 0), (2, 0), (2, 4.4), (1.1, 5.8), (-1.1, 5.8), (-2, 4.4)], 1.3, (0, .2, 0), STONE, (3, 0, -5))
bar(m, (.5, 2.4, .3), (.2, 3.4, -.8), SHADE, (3, 0, -5))
bar(m, (1.6, .5, .3), (.2, 3.9, -.8), SHADE, (3, 0, -5))
m.spike((-1.6, 5.2, -.5), (-1.4, 1, -.9), 1.7, .5, MOSS, belly=.2)
m = Model("medieval_cross", 67)
rock(m, (3.6, 1.5, 2.8), (0, -.1, 0), SHADE)
bar(m, (1.3, 7, 1.1), (0, 4, 0), PALE, (2, 0, 3))
bar(m, (4.6, 1.3, 1.1), (-.2, 5.4, .1), PALE, (2, 0, 3))
hoop(m, 1.5, .5, .7, (-.2, 5.4, .1), STONE, None, 6, (90, 0, 0))
m = Model("medieval_fence", 68)                                   # 11 long, the post is at its middle
bar(m, (1.1, 5, 1.1), (0, 2.6, 0), IRON)
m.spike((0, 5, 0), (0, 6.8, 0), 1.3, color=IRON)
for y in (1.4, 3.6):
    bar(m, (11, .4, .4), (0, y, 0), IRON)
for x in (-3.7, -1.9, 1.9, 3.7):
    m.spike((x, .2, 0), (x, 5, 0), .55, color=SHADE, belly=.8)
m = Model("medieval_deadtree", 69)
horn(m, "5a4a50", [(0, -.2, 0, 2.4), (1, 6, 0, 2), (.4, 11, .4, 1.6), (3, 15, 1, 1.2), (6.4, 17.6, 1, 0)])
horn(m, "5a4a50", [(.6, 8, .2, 1.3), (-3, 11.4, -.6, 1), (-5.2, 15.6, -1, 0)])
horn(m, "5a4a50", [(2.4, 14, .8, 1), (1.4, 18, 1.4, 0)])
for w in (20, 140, 260):
    m.spike(polar(w, .4, 1.2), polar(w, 3, -.1), 1.3, color="5a4a50", belly=.1)
m.gem((1.6, 2.2, 1.6), (-3, 9.2, -.6), FEY, sides=5)              # a light somebody has left
m = Model("medieval_menhir", 70)                                  # stone with a rune, about 6 high
rock(m, (2.8, 6.4, 1.9), (0, -.3, 0), SHADE, top=.7)
bar(m, (.35, 2.6, .4), (0, 3.4, -.8), MAGIC, (4, 0, 0))
bar(m, (1.1, .35, .4), (.3, 4, -.8), MAGIC, (4, 0, 35))
for n, c, d in ((1, RED, GOLD), (2, BLUE, WHITE)):                # 20 high, the cloth flies to the right
    m = Model("medieval_flag%d" % n, 70 + n)
    bar(m, (.8, 20, .8), (0, 10, 0), DARK)
    m.gem((1.6, 1.8, 1.6), (0, 20.4, 0), GOLD, sides=5)
    for k in range(3):
        bar(m, (4.4, 7 - k * 1.3, .5), (2.4 + k * 4, 15.6 - k * .3, (k % 2 - .5) * .7), [c, d, c][k], (0, 10 if k % 2 else -10, 0))
    m.spike((12, 16, -.3), (16, 15.4, .6), 2.6, .5, c, belly=.1, foot=.9)

# ---------------------------------------------------------------- ways: bridge and first gate
m = Model("medieval_bridge", 78)                                  # 20 wide, 34 long along z, flat
for i in range(7):
    for k in (-1, 1):
        wide = 7.4 if (i % 2 * 2 - 1) == k else 11
        bar(m, (wide, .8, 4.7), (k * (9.2 - wide / 2), -.02 + (k > 0) * .05, -14.4 + i * 4.8), [PALE, STONE, "c8beae"][(i + k) % 3], bev=0)
for s in (-1, 1):
    for i in range(3):
        bar(m, (2.5, 3.8 + i % 2 * .3, 8.6), (s * 10, 1.9, -8.6 + i * 8.6), [STONE, SHADE][i % 2], bev=0)
        bar(m, (3.1, 1, 7.8), (s * 10, 4.4, -8.6 + i * 8.6), PALE, bev=.25)
    shield(m, (s * 11.5, 2.4, 0), 3.4, BLUE, GOLD, (0, -s * 90, 0))
    for z in (-13, 13):
        rock(m, (4.6, 7.6, 4.6), (s * 10, -.1, z), SHADE, top=.86)
        bar(m, (4.8, 1, 4.8), (s * 10, 7.1, z), PALE)

m = Model("medieval_gatetower", 79)                               # 9 wide, 37 high without its roof
bar(m, (11.4, 4.4, 11.4), (0, 2, 0), SHADE, bev=.6)
for i in range(4):
    bar(m, (9 - i * .1, 8.2, 9 - i * .1), (0, 8 + i * 8, 0), [STONE, PALE, STONE, "a69c94"][i], bev=.45)
    s = i % 2 * 2 - 1
    bar(m, (2.2, 3, 2.2), (s * 3.9, 7.6 + i * 8, -3.9), SHADE if i % 2 else PALE)
for i in range(4):
    with m.push((0, 0, 0), (0, i * 90, 0)):
        for s in (-1, 1):
            bar(m, (3, 2.8 + i % 2 * .2, 1.6), (s * 4.4, 38.2, -5), PALE)
bar(m, (11.8, 2.4, 11.8), (0, 35.9, 0), PALE, bev=.4)
bar(m, (8, 4.4, 8), (0, 39, 0), STONE)
post(m, 9, 7, (0, 40.6, 0), BLUE, 4, .6, (0, 45, 0))
post(m, 6, 10, (0, 47, 0), NAVY, 4, .06, (0, 45, 0))
m.gem((1.8, 2, 1.8), (0, 57, 0), GOLD, sides=6)
banner(m, (0, 31, -4.9), 6.2, 17, RED, WINE)
slit(m, (0, 39.3, -4.1), 1.5, 2)
for i in range(3):
    m.spike((-3.6 + i * 1.6, 20 - i * 5, 4.8), (-3.4 + i * 1.6, 1, 5), 3.4, 1, [GREEN, LEAF, MOSS][i], belly=.3)
    if i < 2:
        m.spike((4.8, 17 - i * 4, 3.4 - i * 2), (5, 2, 3 - i * 2), 2.6, .9, [LEAF, GREEN, LEAF][i], belly=.3)

m = Model("medieval_gatebeam", 80, ground=False)                  # 55 long, the board of the gate hangs below
bar(m, (55.4, 3, 3.6), (0, 0, 0), DARK)
for s in (-1, 1):
    pole(m, (s * 27, -11, 0), (s * 20, -1, 0), 2, WOOD)
    bar(m, (1.4, 3.6, 4.4), (s * 21.6, 0, 0), IRON)
    shield(m, (s * 16.4, 2.6, -2.2), 5, [RED, BLUE][s > 0], GOLD)
with m.push((0, 5.4, -2.6)):
    shield(m, (0, 0, 0), 5.6, ROYAL, GOLD, rim=GOLD)
    for k in (-1, 0, 1):
        m.spike((k * 1.7, 3, 0), (k * 2.3, 5.6, 0), 1.5, color=GOLD)

# ---------------------------------------------------------------- the castle
m = Model("medieval_tower", 90, ao=.6)                                   # radius 13, flat at y = 66, archers stand on it
post(m, 15.2, 7, (0, -.2, 0), SHADE, 8, .94)
post(m, 13.3, 31, (0, 5, 0), STONE, 8, .97)
post(m, 13.5, 2.4, (0, 34.6, 0), SHADE, 8)
post(m, 12.9, 26, (0, 36, 0), "bcb4ac", 8)
r = m.rng
for i in range(7):                                                # single stones stand out
    w = r.uniform(-80, 80)
    bar(m, (5.4, 2.8, 2), polar(w, 12.2, 9 + i * 6.4 + (i > 3) * 4), [PALE, SHADE, "a69c94"][i % 3], (0, -w, 0))
for i in range(8):
    bar(m, (2.8, 4, 3.4), polar(i * 45 + 22.5, 12.6, 59.4), SHADE, (0, -i * 45 - 22.5, 0), top=(1, 1.5))
m.drum(15.6, 5, (0, 63.5, 0), PALE, sides=8, bev=0)
crown_of(m, 13.7, 8, 66, (6.4, 4, 2.4), PALE, 22.5)
for w, y in ((-45, 46), (45, 26)):
    slit(m, polar(w, 12.4, y), 2, 6, (0, -w, 0))
banner(m, (0, 58, -14.8), 10, 30, RED, WINE)
shield(m, (0, 20, -13.4), 7, BLUE, GOLD)

m = Model("medieval_spire", 91, ao=.7)                                   # radius 10, 80 high without its roof, 115 with it
post(m, 11.4, 9, (0, -.2, 0), SHADE, 8, .92)
post(m, 10, 36, (0, 8, 0), STONE, 8, .96)
post(m, 10.3, 2, (0, 43, 0), PALE, 8)
post(m, 9.4, 32, (0, 44, 0), "bcb4ac", 8)
post(m, 9.6, 5, (0, 73, 0), SHADE, 8, 1.24)
post(m, 11.9, 3, (0, 78, 0), PALE, 8)
crown_of(m, 10.9, 8, 81, (4, 3.4, 1.8), PALE, 22.5)
post(m, 8.4, 9, (0, 81, 0), STONE, 8)
post(m, 11.4, 2, (0, 88.6, 0), NAVY, 8, .96)
post(m, 10.4, 10, (0, 90, 0), BLUE, 8, .6)
post(m, 6.5, 20, (0, 99.4, 0), NAVY, 8, .05)
m.gem((2.4, 2.8, 2.4), (0, 119.4, 0), GOLD, sides=6)
for w, y in ((0, 60), (-45, 32), (45, 46)):
    slit(m, polar(w, 9.1 if y > 44 else 9.5, y), 1.9, 6, (0, -w, 0))
for w in (0,):
    slit(m, polar(w, 7.9, 84.6), 1.7, 3.4, (0, -w, 0))

m = Model("medieval_wall", 92, ao=.5)                                    # 62 long, 42 high, 12 thick
for i in range(4):                                                # courses
    bar(m, (62, 10.3, 11.4 - i * .1), (0, 5.2 + i * 10.3, .2), [STONE, "bcb4ac"][i % 2], bev=0, tone=1.05)
bar(m, (62, 6, 15), (0, 2.9, 0), SHADE, bev=.8)
r = m.rng
for i in range(8):
    bar(m, (r.uniform(5, 9), 4.4, 1.6), (-26 + i * 7.4, [11, 26, 18, 33][i % 4], -5.5), [PALE, "a69c94", SHADE][i % 3], bev=.35)
bar(m, (62, 2.6, 14), (0, 40.7, -.4), PALE, bev=0)
for i in range(5):
    bar(m, (2.6, 3.2, 2.6), (-27 + i * 13.5, 38, -6), SHADE, top=(1, 1.5))
teeth(m, 62, 7, (0, 42, -6.3), (4.8, 3.8, 2))
for s in (-1, 1):
    banner(m, (s * 15.5, 35, -7), 9, 23, [BLUE, RED][s < 0], [NAVY, WINE][s < 0])
slit(m, (0, 27, -5.9), 2.2, 7)
shield(m, (0, 14, -6.2), 6, GOLD, WINE)

m = Model("medieval_castlegate", 93, ao=.7)                              # 42 wide, the archers stand at y = 56
for s in (-1, 1):
    bar(m, (11, 6, 22), (s * 16, 3, 0), SHADE, bev=.7)
    for i in range(5):
        bar(m, (10.2, 10, 20), (s * 16, 10.4 + i * 10, 0), [STONE, PALE, "a69c94"][(i + (s > 0)) % 3], bev=0)
        if i % 2:
            bar(m, (2.4, 4, 2.4), (s * 11.9, 8.6 + i * 9.4, -9.4), PALE)
    slit(m, (s * 16.6, 27, -10.2), 2.2, 7)
    banner(m, (s * 16.4, 51, -10.5), 7, 18, [BLUE, RED][s < 0], [NAVY, WINE][s < 0])
    pole(m, (s * 10, 31, -10), (s * 10, .6, -33), .7, IRON)        # chains of the drawbridge
    for k in range(2):
        t = (k + .5) / 2
        bar(m, (1.5, 2.4, 1.5), (s * 10, 31 - 30.4 * t, -10 - 23 * t), IRON, (37.5, 0, 0))
    bar(m, (3.4, 3.4, 2.4), (s * 10, 31.4, -10.2), IRON)
bar(m, (22.4, 24, 19.6), (0, 42.8, 0), STONE, bev=.3)
for i in range(7):                                                # arch over the passage
    a = math.radians(i * 30)
    bar(m, (5.6, 4.8, 2.4 + i % 2 * .3), (-math.cos(a) * 11.6, 20 + math.sin(a) * 10.4, -10.2), [PALE, SHADE][i % 2], (0, 0, -i * 30 + 90))
bar(m, (45, 3, 23.4), (0, 54.5, 0), PALE, bev=0)
teeth(m, 45, 5, (0, 56, -10.5), (5, 4, 2.2))
bar(m, (22, 28, 1), (0, 14, 8), "3a3040")
bar(m, (14, 15, .5), (0, 7.5, 7.2), WARM)
for i in range(4):
    pole(m, (-7.5 + i * 5, 30, -7), (-7.5 + i * 5, 15, -7), 1.1, IRON)
    m.spike((-7.5 + i * 5, 15.4, -7), (-7.5 + i * 5, 11.4, -7), 1.7, color=IRON)
for y in (18, 24):
    bar(m, (21.6, 1, 1.3), (0, y, -7), IRON)
shield(m, (0, 42, -11.2), 13, ROYAL, GOLD, rim=GOLD)
for k in (-1, 0, 1):
    m.spike((k * 4, 49, -11), (k * 5, 54 - abs(k), -11.6), 3, 1.6, GOLD)
for i in range(5):
    bar(m, (20.4, .8, 4.6), (0, .16 + i % 2 * .05, -31.6 + i * 4.8), [WOOD, LIGHT][i % 2], bev=0)
for s in (-1, 1):
    bar(m, (1.3, .7, 24.4), (s * 8, .5, -22), IRON, bev=0)

m = Model("medieval_keep", 94, reach=30, ao=.8)                          # on its rock, up to 208 and a roof to 262
for i, w in enumerate((-112, -76, -40, 0, 40, 76, 112)):
    rock(m, (58, 30 + i % 2 * 9, 44), polar(w, 72, -3), ["8c8890", "7a7684", "9c968e"][i % 3], (0, -w, 0), top=.74, wild=.05, bev=3)
    rock(m, (44, 50, 36), polar(w + 16, 48, -2), ["9c968e", "8c8890", "7a7684"][i % 3], (0, -w, 0), top=.8, bev=0)
    if i % 2 == 0:
        bar(m, (28, 3.6, 18), polar(w + 4, 72, 28), [GREEN, LEAF][i % 4 // 2], (0, -w, 3), top=.8, bev=1)
bar(m, (104, 8, 96), (0, 44.6, 2), "9c968e", bev=0)
bar(m, (78, 12, 70), (0, 53, 0), SHADE, bev=1.6)
bar(m, (72, 84, 64), (0, 97, 0), STONE, bev=2)
bar(m, (74.6, 3, 66.6), (0, 88, 0), PALE, bev=0)
for s in (-1, 1):
    for i in range(3):                                            # buttresses
        x = s * (9 + i * 12)
        bar(m, (4.4, 62 - i * 8, 7), (x, 78 - i * 4, -33), PALE if i % 2 else "a69c94", top=(1, .5), lean=(0, 1.6), bev=0)
    for x, y in ((15, 72), (27, 72), (27, 100)):
        slit(m, (s * x, y, -32.3), 4.2, 13)
    banner(m, (s * 27.2, 134, -36.6), 11, 40, [BLUE, RED][s < 0], [NAVY, WINE][s < 0])
    bar(m, (30, 5, 10), (s * 52, 99, -6), PALE, bev=0)           # bridges to the outer towers
    for k in range(2):
        rock(m, (6, 22, 8), (s * (42 + k * 18), 76, -6), STONE, top=(1.7, 1), bev=0)
bar(m, (79, 8, 71), (0, 138, 0), PALE, bev=1)
teeth(m, 79, 7, (0, 142, -34), (5.4, 6, 3.4))
m.plate([(-15, 0), (15, 0), (15, 30), (0, 48), (-15, 30)], 8, (0, 90, -33), PALE)   # gable with the rose
hoop(m, 10.4, 2.6, 3, (0, 112, -37.6), SHADE, None, 8, (90, 0, 0))
m.drum(9.4, 2, (0, 112, -37.3), "ff9cc8*", (90, 0, 0), sides=8, bev=0)
for i in range(4):
    bar(m, (1.3, 20, 1), (0, 112, -38.6), PALE, (0, 0, i * 45))
m.drum(2.6, 1.8, (0, 112, -38.8), GOLD, (90, 0, 0), sides=8, bev=0)
m.plate([(-6, 0), (6, 0), (6, 13), (0, 20), (-6, 13)], 3, (0, 58, -36.4), DARK)
bar(m, (16, 2, 9), (0, 58, -39), PALE)
bar(m, (60, 20, 44), (0, 148, 12), NAVY, top=(.9, .2), bev=1.4)     # roof behind the battlements
post(m, 20.6, 36, (0, 136, 6), STONE, 8, .97)                    # the highest tower
post(m, 21, 3, (0, 171, 6), SHADE, 8)
post(m, 19.6, 26, (0, 172.6, 6), "bcb4ac", 8)
post(m, 20, 8, (0, 196, 6), SHADE, 8, 1.22)
post(m, 24.6, 6, (0, 203.6, 6), PALE, 8)
with m.push((0, 0, 6)):
    crown_of(m, 23, 8, 209.4, (8, 6, 3.4), PALE, 22.5)
    post(m, 17, 12, (0, 209, 0), STONE, 8)
    post(m, 23, 4, (0, 219, 0), GOLD, 8, .96)
    post(m, 21.6, 18, (0, 222, 0), ROYAL, 8, .62)
    post(m, 13.6, 31, (0, 239, 0), "4c3094", 8, .06)
    m.gem((5, 6, 5), (0, 271, 0), GOLD, sides=6)
    for w, y in ((-36, 186), (36, 186), (0, 158), (0, 184), (0, 215.4)):
        slit(m, polar(w, 18.6 if y < 200 else 16.2, y), 4, 11 if y < 200 else 6, (0, -w, 0))

m = Model("medieval_lion", 95)                                    # of gold, at the drawbridge
bar(m, (8.4, 2, 11.4), (0, 1, 0), SHADE)
bar(m, (7.6, 4, 10.6), (0, 3.9, 0), STONE)
bar(m, (9, 1.2, 12), (0, 6.3, 0), PALE)
m.box((5.4, 6, 8), (0, 10.4, 1), GOLD, (28, 0, 0), bev=.9)
for s in (-1, 1):
    bar(m, (1.9, 6.4, 2), (s * 1.8, 9.8, -3.4), GOLD)
    bar(m, (2.3, 1.4, 3), (s * 1.8, 7.5, -4.2), "ffd878")
    m.box((2.4, 3.6, 4.6), (s * 2.8, 8.6, 3), BRASS, bev=.5)
    bar(m, (1, .8, .4), (s * 1.2, 16.1, -6.3), MAGIC)
    bar(m, (1.3, 1.3, .9), (s * 1.9, 17.9, -4.4), GOLD, (0, 0, -s * 20))
for i in range(8):                                                # mane
    a = math.radians(i * 45 + 22.5)
    m.spike((math.sin(a) * 1.6, 15.2 + math.cos(a) * 1.6, -3.2), (math.sin(a) * 5.6, 15 + math.cos(a) * 5.2, -2.6), 4, 3.4, [BRASS, "d8902c"][i % 2], belly=.3)
m.gem((7.6, 8, 4.4), (0, 15.2, -1.4), BRASS, sides=6)
m.box((4.6, 4.4, 3.4), (0, 15.4, -4.6), GOLD, bev=.8)
bar(m, (2.8, 2, 1.8), (0, 14.2, -6.4), "ffd878")
bar(m, (1.3, .8, .6), (0, 15.1, -7.1), DARK)
horn(m, GOLD, [(0, 8, 5, 1.1), (3.4, 9, 6, 1), (4.4, 13, 5, 0)], tip=BRASS)

# ---------------------------------------------------------------- behind the rim
m = Model("medieval_dragon", 96, ground=False, reach=22)          # 90 high, its span is 150
SKIN, NIGHT, BELLY, WING = "cc3444", "8a2244", "ffc068", "ee7c40"
bar(m, (27, 20, 26), (0, 9.4, 14), NIGHT, bev=4)
bar(m, (22, 21, 32), (0, 24, 2), SKIN, (40, 0, 0), bev=4)
for i in range(4):
    bar(m, (16 - abs(i - 1.5) * 2, 7.6, 5), (0, 13.6 + i * 6.3, -14.4 + i * 1.9 + (i == 3)), BELLY if i % 2 else "f0a850", (28, 0, 0), bev=1.2)
m.chain(SKIN, [(0, 33, -6, 15), (0, 48, -17, 12), (0, 61, -15, 10), (0, 72, -20, 9)], NIGHT)
bar(m, (12.4, 10, 14), (0, 76, -27), SKIN, bev=2.2)
bar(m, (8.8, 5.4, 14), (0, 75.4, -40), SKIN, bev=1.4, top=.8)
bar(m, (7.6, 2.6, 16), (0, 67.4, -36.6), NIGHT, (-17, 0, 0), bev=.8)
bar(m, (5, 2, 11), (0, 70, -35.6), "ffae6c*", (-10, 0, 0))
m.spike((0, 78, -46), (0, 82.6, -48), 3, color=BELLY)
for i, (y, z) in enumerate(((80, -19), (71, -12), (60, -7.6), (49, -9), (41, 3), (31, 13), (20, 26))):
    k = 7 + min(i, 6 - i) * 1.6
    m.spike((0, y - 2, z - 1), (0, y + k * .5, z + k * .8), 2, k, [BELLY, WING][i % 2], belly=.15)
for s in (-1, 1):
    bar(m, (1, 2.8, 4.4), (s * 6.1, 78.4, -31), "ffe48c*", (0, 0, s * 8))
    bar(m, (3, 2, 8), (s * 5.6, 81.2, -31.6), NIGHT, (14, 0, -s * 12), bev=.5)
    horn(m, BONE, [(s * 4, 80, -24, 3.6), (s * 8, 87, -17, 3), (s * 9, 93, -8, 2), (s * 7, 99, -4, 0)], "cdbb92")
    for k in range(2):
        m.spike((s * 3.3, 73.4, -45.6 + k * 4.4), (s * 3.5, 69.6, -46 + k * 4.4), 2, color=WHITE, belly=.1)
        if k < 1:
            m.spike((s * 3, 66.8 - k, -43 + k * 3.4), (s * 3.1, 69.8 - k * .6, -43.4 + k * 3.4), 1.4, color=WHITE, belly=.1)
    pole(m, (s * 9, 31, -7), (s * 13.6, 14, -18.4), 7, SKIN, end=.8)          # arms
    pole(m, (s * 13.6, 16.6, -17), (s * 11, 2, -22.4), 5.4, NIGHT)
    bar(m, (11, 14, 17), (s * 14, 9, 8), SKIN, (0, 0, s * 6), bev=3)           # legs
    bar(m, (10, 5, 15), (s * 15, 2.4, -1), NIGHT, bev=0)
    for k in (1,):
        m.spike((s * 11 + (k - 1) * 2.7, 1.6, -23), (s * 11 + (k - 1) * 3.2, .3, -29), 2.4, color=BONE, belly=.1)
        m.spike((s * 15 + (k - 1) * 3, 2, -7.6), (s * 15 + (k - 1) * 3.4, .4, -13), 2.6, color=BONE, belly=.1)
    elbow, shoulder = (s * 30, 74, 10), (s * 9, 34, 4)                        # wings
    pole(m, shoulder, elbow, 5.6, NIGHT, end=.8)
    m.spike(elbow, (s * 34, 87, 6), 4, color=BONE, belly=.1)
    last = (s * 12, 16, 14)
    for k, tip in enumerate(((s * 42, 16, 16), (s * 64, 34, 10), (s * 77, 66, 4))):
        m.spike(elbow, tip, 3.4, color=NIGHT, belly=.05, foot=.9)
        mid = V(last).lerp(V(tip), .5).lerp(V(elbow), .2)
        skin(m, elbow, last, mid, [WING, "d85c40", WING][k])
        skin(m, elbow, mid, tip, ["d85c40", WING, "d85c40"][k])
        last = tip
horn(m, SKIN, [(0, 8, 24, 11), (16, 3, 36, 9), (34, -4, 30, 7), (44, -14, 12, 5), (45, -24, -8, 3.4)], NIGHT)
m.spike((45, -22, -6), (45, -36, -18), 11, 3, BELLY, belly=.45, foot=.2)

m = Model("medieval_crag", 97, reach=30)                          # rock of the dragon, flat at 98, with its gold
for i in range(3):
    for k in (0, 1, 3):
        w = k * 90 - 45 + i * 30
        rock(m, (62 - i * 8, 38, 50 - i * 6), polar(w, 31 - i * 5.6, -6 + i * 32), ["8c8478", "787280", "a09684", "8c8478"][(i + k) % 4], (0, -w, 0), top=.86, wild=.05, bev=3)
m.box((66, 8, 56), (0, 93.6, 4), "a09684", bev=2)
for s in (-1, 1):
    rock(m, (24, 76, 22), (s * 42, -4, -22), ["787280", "8c8478"][s > 0], (0, 28, -s * 6), bev=3)
    bar(m, (20, 4, 18), (s * 38, 71, -21), GREEN, (0, 28, -s * 6), bev=1)
for i in range(5):                                                # hoard
    rock(m, (9, 4 + i % 3 * 2.4, 7), (i * 8 - 20, 96.6, -24 + i % 2 * 3), [GOLD, "ffd878", BRASS][i % 3], (0, i * 40, 0), top=.5)
m.gem((4, 5, 4), (-7, 103, -25), MAGIC, sides=6)
m.gem((3.6, 4.4, 3.6), (11, 102, -25), RED, sides=6)
m.crack([(-14, 92, -25.4), (-18, 78, -30), (-12, 62, -36), (-20, 44, -42)], 3, "54483c", (0, .2, -1), 2)

m = Model("medieval_mountain", 98, reach=30)                      # 100 wide and high, with snow
for x, z, w, h in ((0, 0, 50, 100), (-32, -12, 30, 52), (30, -18, 32, 62)):
    with m.push((x, -4, z), (0, w * 3, 0)):
        for lo, hi, c in ((0, .42, "74828e"), (.4, .74, "8a98a8"), (.71, 1.03, "f0f6fc")):
            k = lambda y: 1.06 - y ** .8
            m.loft([[(math.cos(-i / 7 * math.tau) * w * k(y) * (1.12 if i % 2 else .9) * (1 if y > lo else 1.09), y * h + (i % 3 - 1) * h * .03, math.sin(-i / 7 * math.tau) * w * k(y) * (1.12 if i % 2 else .9) * (1 if y > lo else 1.09)) for i in range(7)]
                    for y in (lo, hi)], c)

# ---------------------------------------------------------------- to explore
m = Model("medieval_wizard", 101)                                 # crooked tower of the wizard, 62 high, radius 11
for k in range(3):
    rock(m, (17, 3.2 + k * .5, 13), polar(k * 120 + 60, 6, -.8), [MOSS, GREEN, MOSS][k], (0, -k * 120 - 60, 0))
for i, (x, y, r0, h, lean, c) in enumerate(((0, 1, 9, 13, 2, STONE), (.5, 13, 8, 12, -4, "a69c94"), (-.3, 24, 7.2, 10, 4, STONE))):
    post(m, r0, h, (x, y, 0), c, 8, .9, (0, i * 9, lean))
    post(m, r0 * .98, 1.5, (x - lean * .2, y + h - 1, 0), SHADE, 8, 1, (0, i * 9, lean))
    for k in range(2):
        w = k * 90 + i * 50 - 80
        bar(m, (4.4, 2.4, 1.6), polar(w, r0 * .9, y + 4 + k * 2.4), [PALE, SHADE][k % 2], (0, -w, lean))
post(m, 8, 2, (-1, 33.4, 0), DARK, 8, 1.34, (0, 0, 3))
post(m, 9.6, 9, (-1, 35.2, 0), PLASTER, 8, .96, (0, 0, 3))
for k in range(0, 8, 2):
    w = k * 45 + 22.5
    pole(m, polar(w, 10, 35.4), polar(w, 9.4, 44.4), 1.2, WOOD)
post(m, 12.8, 2, (-1.4, 43.8, 0), "4c3094", 8, .96, (0, 0, 3))
post(m, 11.6, 7, (-1.5, 45.4, 0), ROYAL, 8, .64, (0, 0, 2))
post(m, 7.6, 8, (-1.8, 52, 0), "4c3094", 8, .6, (0, 0, -9))
post(m, 4.7, 7, (-.6, 59.2, 0), ROYAL, 7, .5, (0, 0, -26))
m.spike((2.4, 65, 0), (9, 67.6, 0), 4.6, color="4c3094", belly=.1)
m.gem((2.6, 2.6, 2.6), (9.6, 67, 0), GOLD, sides=6)
for w, y in ((-20, 50), (30, 48.4), (5, 56)):                      # stars on the roof
    with m.push(polar(w, 10.6 - (y - 48) * .5, y), (0, -w, 0)):
        bar(m, (2.2, 2.2, .6), (-1.4, 0, 0), GOLD, (-28, 0, 30))
window(m, (-5.2, 40, -8.3), 3, 4, (0, -34, 3), glow=MAGIC)
window(m, (3.4, 40, -8.7), 3, 4, (0, 22, 3), glow=MAGIC)
slit(m, (1.4, 19, -7.5), 2.2, 5)
m.plate([(-2.9, 0), (2.9, 0), (2.9, 6.6), (0, 9.6), (-2.9, 6.6)], 1.4, (0, 2.2, -8.6), DARK)
m.plate([(-2, 0), (2, 0), (2, 6), (0, 8.2), (-2, 6)], 1.4, (0, 2.2, -9), LIGHT)
bar(m, (.8, .8, .5), (1.2, 5.6, -9.9), GOLD)
for k in range(3):
    bar(m, (8 - k, 1, 3), (0, .5 + k * .7, -13 + k * 1.4), [PALE, STONE, PALE][k])
m.drum(5.4, 1, (9.6, 26.4, 0), WOOD, sides=8, bev=0)               # balcony with a telescope
pole(m, (6, 18, 0), (11.6, 26, 0), 1.3, DARK)
pole(m, (11, 26.8, 0), (11, 30, 0), .7, IRON)
pole(m, (9.4, 29.2, 1), (15.4, 34, -3), 1.7, BRASS, end=1.5)
for k, (x, y, z) in enumerate(((-13, 20, -5), (-11.6, 32, -8), (13.6, 15, -7))):    # crystals that float around it
    m.crystal((x, y, z), (x + .6, y + 6, z), 2.4, MAGIC, sides=5)
    m.spike((x, y + .8, z), (x - .3, y - 2.6, z), 2, color=ROYAL, belly=.1)
m.drum(2, 2.2, (-7.4, 3.6, -9), IRON, sides=7, top=1.3, bev=0)     # the kettle
m.drum(2.4, .4, (-7.4, 4.7, -9), FEY, sides=7, bev=0)
for k in range(3):
    bar(m, (.9, .9, .9), (-7.9 + k * .7, 5.6 + k * 1.1, -9.2), FEY, (0, k * 30, 20))

m = Model("medieval_helm", 102)                                   # helmet of a giant knight, 22 high, half in the ground
with m.push((0, 0, 0), (-6, 0, 9)):
    for i in range(8):
        w = i * 45
        if i == 0:
            continue
        bar(m, (8.8, 15, 2.6), polar(w, 9.4, 5.6), STEEL if i % 2 else "a4b0c4", (0, -w, 0), bev=0)
    post(m, 11.4, 5, (0, 13, 0), STEEL, 8, .8, (0, 22.5, 0), 0)
    post(m, 9.1, 3.4, (0, 17.9, 0), "a4b0c4", 8, .5, (0, 22.5, 0), 0)
    m.drum(11.6, 1.7, (0, 13, 0), BRASS, (0, 22.5, 0), sides=8, bev=0)
    m.drum(8.4, 11, (0, 6.6, .6), "2c2634", (0, 22.5, 0), sides=8, bev=0)       # dark inside
    for s in (-1, 1):
        bar(m, (3, 1.6, 1), (s * 2.7, 9.8, -9.2), MAGIC, (0, 0, s * 12))      # somebody looks out
        bar(m, (1.8, 15, 3), (s * 5, 5.6, -9.4), GOLD, (0, 0, s * 3))
        m.drum(2.2, 2.4, (s * 11, 12.6, -1), BRASS, (0, 0, 90), sides=8, bev=0)
        horn(m, BONE, [(s * 11, 13, -1, 3.4), (s * 16, 15, -2, 3), (s * 19, 20, -4, 2.2), (s * 18, 26, -7, 0)], "cdbb92")
    for k in range(5):
        bar(m, (8.8, .9, 1.4), (0, 1.4 + k * 1.5, -9.8 - (2 - abs(k - 2)) * .3), ["a4b0c4", STEEL][k % 2])
    bar(m, (10, 2, 2.4), (0, 12.3, -9.8), GOLD)
    m.spike((0, 12.6, -10), (0, 7.4, -12), 2.6, 1.6, GOLD, belly=.15)
    for k in range(5):                                            # its plume
        m.spike((0, 19 - k * .8, -5 + k * 2.8), (0, 28 - k * 1.8 - (k == 0) * 3, k * 5), 3, 4.6, [RED, WINE][k % 2], belly=.45)
    bar(m, (2.2, 3, 14), (0, 18.6, 1.4), BRASS, (11, 0, 0))
    m.crack([(5.6, 19.4, -4.4), (7.6, 16.4, -6.6), (8, 13.6, -7.6)], .9, "4a5064", (.6, .5, -.7), .5)
for i in range(5):
    w = i * 72 + 36
    rock(m, (5.4, 2.8 + i % 2 * 1.4, 4), polar(w, 12, -.6), [GREEN, "a49684", LEAF][i % 3], (0, -w, 0))

m = Model("medieval_mimic", 103)                                  # treasure chest that bites, 18 wide
m.box((18, 8, 12), (0, 4.4, 1), WOOD, bev=.8, top=1.04)
for x in (-7.4, 0, 7.4):
    bar(m, (2, 8.6, 12.9), (x, 4.4, 1), BRASS, top=1.04)
bar(m, (18.8, 1.6, 12.8), (0, 7.8, 1), GOLD)
bar(m, (16, .8, 10), (0, 8.6, 1), "5c1c34")
with m.push((0, 8.4, 7), (36, 0, 0)):                            # lid
    for k, (y, z, a) in enumerate(((2, -12.2, 62), (4.6, -9.4, 25), (5.6, -5.6, 0), (4.4, -1.8, -28))):
        bar(m, (18 - k % 2 * .2, 1.4, 4.8), (0, y, z), [WOOD, LIGHT][k % 2], (-a, 0, 0))
        for x in (-7.4, 7.4):
            bar(m, (2 - k % 2 * .2, 1.9, 5.1), (x, y + .1, z), BRASS, (-a, 0, 0), bev=0)
    bar(m, (16.4, 3.4, 11), (0, 2.4, -6), "5c1c34")
    for s in (-1, 1):
        bar(m, (1.2, 4, 12), (s * 8.7, 2.2, -6.2), DARK, top=(1, .7))
        m.gem((3.8, 3.8, 2.4), (s * 4, 6.6, -12), WHITE, sides=6)               # eyes
        bar(m, (1.5, 2.4, .8), (s * 3.7, 6.5, -13.2), "9cff8c*", (0, 0, s * 8))
        bar(m, (4.6, 1.3, 2.4), (s * 4, 8.25, -12.7), DARK, (0, 0, -s * 18))
    for k in range(7):
        m.spike((-7.2 + k * 2.4, .8, -12.6), (-7.2 + k * 2.4, -3 - k % 2 * 1.2, -13), 2, color=WHITE, belly=.1)
for k in range(5):
    m.spike((-6.6 + k * 3.3, 8, -5), (-6.6 + k * 3.3, 11.2 + k % 2 * 1.2, -5.4), 2, color=WHITE, belly=.1)
horn(m, "e8567c", [(0, 9.4, 0, 5), (0, 9.8, -5.6, 5), (1, 6, -8.4, 4.6), (1.6, 1.4, -10, 4.2), (3, .7, -15, 2.6)], "d84870")
bar(m, (4, 3.6, 1), (-4.6, 4.4, -5.6), IRON, top=.8)
for k in range(4):                                                # gold that lures
    w = k * 75 + 160
    m.drum(1.2, .5, polar(w, 11 + k % 3 * 1.6, .3 + k % 2 * .3), [GOLD, "ffd878"][k % 2], (k % 3 * 14, 0, k % 2 * 20), sides=6, bev=0)
for k in range(3):
    rock(m, (5, 2 + k % 2 * 1.4, 4), (-5 + k * 5, 8.6, 3 - k % 2), [GOLD, "ffd878"][k % 2], (0, k * 40, 0), top=.5)
m.gem((2, 2.4, 2), (-5, 11, 1), RED, sides=6)
m.gem((1.8, 2.4, 1.8), (5.4, 11, 1.4), "58d0f0", sides=6)

# ---- at the river, in the abbey and around the pasture
m = Model("medieval_boat", 104, ground=False)                     # 13 long, its bow is at the front, y = 0 is the water
with m.push((0, 0, 0), (90, 0, 0)):                               # hull: rings from the bow to the stern
    m.loft([[(x * w, z, -y0), (x * k, z, -y1), (-x * k, z, -y1), (-x * w, z, -y0)]
            for x, z, w, k, y0, y1 in ((.4, -6.6, .5, 1, .8, 2.6), (1, -3.4, 1, 2.1, -.5, 1.5), (1, 2.6, 1.2, 2.4, -.5, 1.4), (1, 5.6, .8, 1.8, 0, 2))], WOOD)
for s in (-1, 1):
    pole(m, (s * .4, 2.7, -6.7), (s * 2.1, 1.8, -3.3), .6, LIGHT)
    pole(m, (s * 2.1, 1.8, -3.5), (s * 2.4, 1.7, 2.7), .6, LIGHT)
    pole(m, (s * 2.4, 1.7, 2.5), (s * 1.8, 2.3, 5.7), .6, LIGHT)
m.spike((0, 1.6, -6.2), (0, 5, -7.8), 1.1, color=GOLD)
bar(m, (4.2, .5, 1), (0, 2, 3.4), LIGHT)
pole(m, (0, 1, -.6), (0, 11, -.6), .55, DARK)
bar(m, (6.2, .5, .5), (0, 10, -.8), DARK)
for i in range(3):
    bar(m, (2, 5.8, .3), ((i - 1) * 2, 7, -1.5), [RED, WHITE, RED][i], (-9, 0, 0))
bar(m, (1.7, 1.6, 1.7), (.2, 2.2, 1), STRAW, (0, 25, 0), top=.7)
shield(m, (2.55, 1.4, 0), 2.1, BLUE, GOLD, (0, -90, 0))

m = Model("medieval_jetty", 105, ground=False)                    # 12 long along z, 5 wide, flat at y = 1.2
for i in range(4):
    bar(m, (5.2 - i % 2 * .5, .6, 2.8), (i % 2 * .15, .9 + i % 2 * .04, -4.5 + i * 3), [LIGHT, WOOD][i % 2], (0, i % 2 * 3 - 1, 0))
for s in (-1, 1):
    for z in (-5, 4.6):
        bar(m, (.9, 4.6, .9), (s * 2.5, .3 + (z < 0) * .5, z), DARK, (0, 0, s * 3), top=.8)
bar(m, (1.9, 1.9, 1.9), (-1.2, 2.1, 3.6), WOOD, (0, 20, 0))
m.drum(.9, .5, (1.3, 1.45, -3.6), STRAW, sides=6, bev=0)

m = Model("medieval_arch", 106, ao=.6)                            # of a ruined nave, 18 wide, open 10 wide, 27 high
for s in (-1, 1):
    bar(m, (5.6, 2.4, 5.6), (s * 7, 1.1, 0), SHADE)
    bar(m, (4, 12.4, 4), (s * 7, 8, 0), [STONE, "a69c94"][s > 0])
    bar(m, (5.2, 1.5, 5.2), (s * 7, 14.6, 0), PALE)
    points = [(7, 15), (6, 19.6), (3.4, 23.8), (.2, 26.6)]
    for k in range(3 if s < 0 else 2):
        pole(m, (s * points[k][0], points[k][1], 0), (s * points[k + 1][0], points[k + 1][1], 0), 3.2 - k * .2, [STONE, PALE, STONE][k])
bar(m, (3, 3.4, 3.6), (.3, 26, 0), PALE, (0, 0, 20), top=.7)
slit(m, (-7, 9, -2.1), 1.6, 5.4, glow=MAGIC)
m.spike((7, 15, -2.4), (6.8, 5.6, -2.4), 2.6, .8, GREEN, belly=.3)
m.spike((-5.4, 21.6, -1.8), (-6, 14.6, -2), 2, .7, LEAF, belly=.3)
rock(m, (4, 2.6, 3.2), (2.6, -.2, -3), PALE, (0, 30, 8))
rock(m, (2.6, 1.8, 2.4), (-2.4, -.2, 3.2), STONE, (0, 60, 0))

m = Model("medieval_rail", 107)                                   # wooden fence, 11 long, the post is at its middle
bar(m, (1, 4.6, 1), (0, 2.2, 0), DARK, top=.8)
for y, a in ((1.6, 1.5), (3.3, -1.5)):
    bar(m, (11.2, .7, .5), (0, y, -.55), LIGHT, (0, 0, a))
