"""The ground of every planet: square slabs of stones with real joints, 48 x 48, that fit together in
every order and turned by quarters. The stones stand in y = -0.42 .. 0, so paths and water, which lie
a little above 0, cover them. Every world has

    <world>_ground1..3   the usual slabs
    <world>_groundx      a slab with a large picture, only where nothing stands on it
    <world>_groundr      16 x 16, for the edge along the cliffs

Stones are the cells around points. The points along the border are the same for all slabs, that is
why the joints meet.
"""
import math, random
from kit import MODELS, Model, Solid, V, polar

SIZE, SMALL = 48, 16
DEEP = -0.42                        # foot of the stones
DECAL = 0.035                       # flat pictures lie this high above the stones
R = 15.0                            # of the large pictures


def cut(poly, n, d):
    """The part of a convex outline where n * p <= d."""
    out = []
    for i, a in enumerate(poly):
        b = poly[(i + 1) % len(poly)]
        sa, sb = a[0] * n[0] + a[1] * n[1] - d, b[0] * n[0] + b[1] * n[1] - d
        if sa <= 0:
            out.append(a)
        if (sa < 0 < sb) or (sb < 0 < sa):
            k = sa / (sa - sb)
            out.append((a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k))
    return out


def tidy(poly, least):
    """Without corners that are closer together than `least`."""
    out = []
    for p in poly:
        if not out or math.dist(p, out[-1]) > least:
            out.append(p)
    while len(out) > 1 and math.dist(out[0], out[-1]) <= least:
        out.pop()
    return out


def size_of(poly):
    return sum(poly[i - 1][0] * poly[i][1] - poly[i][0] * poly[i - 1][1] for i in range(len(poly))) / 2


def middle(poly):
    return sum(p[0] for p in poly) / len(poly), sum(p[1] for p in poly) / len(poly)


def inset(poly, by):
    """A convex outline with all sides moved inwards."""
    if size_of(poly) < 0:
        poly = poly[::-1]
    out = poly
    for i, a in enumerate(poly):
        b = poly[(i + 1) % len(poly)]
        long = math.dist(a, b)
        if long < 1e-6:
            continue
        n = ((b[1] - a[1]) / long, -(b[0] - a[0]) / long)
        out = cut(out, n, n[0] * a[0] + n[1] * a[1] - by)
    return tidy(out, 0.05)


def circle(r, at=(0, 0), sides=8, turn=0.0, flat=1.0):
    return [(at[0] + math.cos(i / sides * math.tau + turn) * r, at[1] + math.sin(i / sides * math.tau + turn) * r * flat)
            for i in range(sides)]


def spot(angle, far, at=(0, 0)):
    x, _, z = polar(angle, far)
    return at[0] + x, at[1] + z


class Slab(Model):
    def __init__(s, name, seed, base, size=SIZE, gap=0.5, bevel=0.42, jitter=0.07):
        super().__init__(name, seed, jitter=jitter, ao=0.9, reach=1.2)
        s.size, s.gap, s.bevel = size, gap, bevel
        h = size / 2 + 0.25             # a little under the next slab, or light shines through
        s.flat([(-h, -h), (h, -h), (h, h), (-h, h)], base, DEEP + 0.06, tone=1)
        s.cells = []

    def flat(s, poly, color, y=DECAL, tone=None):
        """Picture without thickness, only its upper side."""
        if size_of(poly) > 0:           # seen from above
            poly = poly[::-1]
        tone = 1 + s.rng.uniform(-s.jitter, s.jitter) if tone is None else tone
        so = Solid([V((x, y, z)) for x, z in poly], [tuple(range(len(poly)))], color, tone)
        n = so.planes[0][0]
        if n.y < 0:
            so.f = [tuple(reversed(so.f[0]))]
            so.planes = [(-n, -so.planes[0][1])]
        so.convex, so.flat = False, True
        s.solids.append(so)

    def line(s, points, wide, color, y=DECAL, end=1.0):
        """Strip along points; end: width at the end."""
        for i in range(len(points) - 1):
            a, b = points[i], points[i + 1]
            long = math.dist(a, b)
            if long < 0.01:
                continue
            ux, uz = (b[0] - a[0]) / long, (b[1] - a[1]) / long
            k0 = wide / 2 * (1 + (end - 1) * i / (len(points) - 1))
            k1 = wide / 2 * (1 + (end - 1) * (i + 1) / (len(points) - 1))
            a, b = (a[0] - ux * k0 * .4, a[1] - uz * k0 * .4), (b[0] + ux * k1 * .4, b[1] + uz * k1 * .4)
            s.flat([(a[0] - uz * k0, a[1] + ux * k0), (b[0] - uz * k1, b[1] + ux * k1),
                    (b[0] + uz * k1, b[1] - ux * k1), (a[0] + uz * k0, a[1] - ux * k0)], color, y, 1)

    def stone(s, poly, color, gap=None, bevel=None, tone=None, y=0.0):
        """Bevelled stone that fills an outline up to the joint."""
        bevel = s.bevel if bevel is None else bevel
        foot = inset(tidy(poly, 0.5), (s.gap if gap is None else gap) / 2)
        if len(foot) < 3 or abs(size_of(foot)) < 0.5:
            return
        mx, mz = middle(foot)
        near = min(abs((b[0] - a[0]) * (a[1] - mz) - (a[0] - mx) * (b[1] - a[1])) / max(math.dist(a, b), 1e-6)
                   for a, b in zip(foot, foot[1:] + foot[:1]))
        k = 1 - min(bevel / max(near, 0.01), 0.6)
        top = [(mx + (x - mx) * k, mz + (z - mz) * k) for x, z in foot]
        s.loft([[(x, DEEP, z) for x, z in foot], [(x, y, z) for x, z in top]], color, tone)

    # ---- patterns
    def points(s, cell=8.0, loose=0.3, hole=0.0):
        """Points for the stones; the ones along the border are always the same."""
        h, n = s.size / 2, round(s.size / cell)
        step = s.size / n
        edge = random.Random(77)
        shift = [(0, 0)] + [(edge.uniform(-.24, .24) * step, edge.uniform(-.2, .28) * step) for _ in range(n - 2)]
        fixed = []
        for side in range(4):
            for i in range(n - 1):
                x, z = -h + (i + .5) * step + shift[i][0], -h + step / 2 + shift[i][1]
                for _ in range(side):
                    x, z = -z, x
                fixed.append((x, z))
        free = []
        for i in range(1, n - 1):
            for k in range(1, n - 1):
                p = (-h + (i + .5 + s.rng.uniform(-loose, loose) * 1.3) * step, -h + (k + .5 + s.rng.uniform(-loose, loose) * 1.3) * step)
                if math.hypot(*p) > hole:
                    free.append(p)
        # the stones on the other side of the border
        around = []
        for dx in (-1, 0, 1):
            for dz in (-1, 0, 1):
                if dx or dz:
                    around += [(x + dx * s.size, z + dz * s.size) for x, z in fixed]
        around = [p for p in around if max(abs(p[0]), abs(p[1])) < h + step * 1.6]
        return fixed + free, around

    def voronoi(s, cell=8.0, loose=0.3, hole=0.0):
        """Outlines of crooked stones; `hole`: room for a round picture in the middle."""
        own, around = s.points(cell, loose, hole and hole + cell * 0.3)
        every, s.cells = own + around, []
        for p in own:
            poly = [(p[0] - 20, p[1] - 20), (p[0] + 20, p[1] - 20), (p[0] + 20, p[1] + 20), (p[0] - 20, p[1] + 20)]
            for q in every:
                if q is not p:
                    n = (q[0] - p[0], q[1] - p[1])
                    poly = cut(poly, n, (n[0] * (p[0] + q[0]) + n[1] * (p[1] + q[1])) / 2)
            if hole:
                far = math.hypot(*p)
                poly = cut(poly, (-p[0] / far, -p[1] / far), -hole)
            if len(poly) > 2:
                s.cells.append(poly)
        return s.cells

    def panels(s, unit=4.0, most=3, hole=0.0):
        """Outlines of rectangular plates of different sizes."""
        n, h = round(s.size / unit), s.size / 2
        used, s.cells = set(), []
        for i in range(n):
            for k in range(n):
                x, z = -h + (i + .5) * unit, -h + (k + .5) * unit
                if hole and max(abs(x), abs(z)) < hole:
                    used.add((i, k))
        for i in range(n):
            for k in range(n):
                if (i, k) in used:
                    continue
                best = None
                for _ in range(6):
                    a, b = s.rng.randint(1, most), s.rng.randint(1, most)
                    room = [(i + x, k + z) for x in range(a) for z in range(b)]
                    if i + a <= n and k + b <= n and not used.intersection(room) and (not best or a * b > best[0]):
                        best = (a * b, a, b, room)
                _, a, b, room = best or (1, 1, 1, [(i, k)])
                used.update(room)
                x, z = -h + i * unit, -h + k * unit
                s.cells.append([(x, z), (x + a * unit, z), (x + a * unit, z + b * unit), (x, z + b * unit)])
        return s.cells

    def pave(s, colors, **more):
        """Stones in all outlines. colors: [(share, colour), ...]"""
        names, shares = [c for _, c in colors], [k for k, _ in colors]
        for poly in s.cells:
            s.stone(poly, s.rng.choices(names, shares)[0], **more)

    def veins(s, color, count, steps=6, wide=0.55, y=DEEP + 0.1):
        """Light that runs through the joints."""
        graph = {}
        for poly in s.cells:
            for a, b in zip(poly, poly[1:] + poly[:1]):
                if math.dist(a, b) < 0.3 or max(map(abs, a + b)) > s.size / 2 - 2.5:
                    continue
                ka, kb = (round(a[0], 1), round(a[1], 1)), (round(b[0], 1), round(b[1], 1))
                graph.setdefault(ka, set()).add(kb)
                graph.setdefault(kb, set()).add(ka)
        seen = set()
        for _ in range(count):
            at = s.rng.choice(sorted(graph))
            for _ in range(steps):
                ways = [q for q in sorted(graph[at]) if (at, q) not in seen]
                if not ways:
                    break
                to = s.rng.choice(ways)
                seen.update({(at, to), (to, at)})
                s.line([at, to], wide, color, y)
                at = to

    def wedge(s, r0, r1, a0, a1, color, **more):
        """Stone of a ring, angles in degrees."""
        n = max(1, round((a1 - a0) / 32))
        outer = [spot(a0 + (a1 - a0) * i / n, r1) for i in range(n + 1)]
        inner = [spot(a1 - (a1 - a0) * i / n, r0) for i in range(n + 1)] if r0 > 0.1 else [(0, 0)]
        if n > 1 and r0 > 0.1:          # must stay convex
            inner = [inner[0], inner[-1]]
        s.stone(outer + inner, color, **more)

    def rings(s, rows):
        """rows: (inner radius, outer radius, stones, colours, turn)"""
        for r0, r1, n, colors, turn in rows:
            for i in range(n):
                s.wedge(r0, r1, turn + i * 360 / n, turn + (i + 1) * 360 / n, colors[i % len(colors)], tone=s.rng.uniform(.95, 1.05))

    def free(s, far=17.0):
        return s.rng.uniform(-far, far), s.rng.uniform(-far, far)


def crooked(s, at, angle, long, wide, color, steps=4, bend=40, y=DECAL, end=0.35):
    points = [at]
    for _ in range(steps):
        angle += s.rng.uniform(-bend, bend)
        points.append(spot(angle, long / steps, points[-1]))
    s.line(points, wide, color, y, end)
    return points


WORLDS = {}


def world(f):
    WORLDS[f.__name__] = f
    return f


# The game shows dark colours brighter than they are written here.
TONES = {"lobby": .7, "electro": .72, "horror": .64, "jungle": .78, "medieval": .84, "shadow": .68, "desert": .94}


def build(name):
    WORLDS[name]()
    for model in MODELS:
        for so in model.solids:
            if not so.color.endswith("*"):
                so.tone *= TONES.get(name, 1)


def usual(name, seed, base, colors, decor, cell=8.0, loose=0.3, gap=0.5, **more):
    """The three usual slabs and the one for the edge."""
    for i in (1, 2, 3):
        s = Slab("%s_ground%d" % (name, i), seed + i, base, gap=gap, **more)
        s.voronoi(cell, loose)
        s.pave(colors[i - 1] if isinstance(colors[0], list) else colors)
        decor(s, i)
    s = Slab(name + "_groundr", seed + 9, base, size=SMALL, gap=gap, **more)
    s.voronoi(8)
    s.pave(colors[0] if isinstance(colors[0], list) else colors)


@world
def magma():
    basalt = [(5, "4e3a3c"), (4, "5a4341"), (3, "40313a"), (2, "664a42"), (1, "7e3e2c")]

    def decor(s, i):
        s.veins("ff7a1e*", 3 + i, 5)
        for _ in range(3):
            at = s.free()
            crooked(s, at, s.rng.uniform(0, 360), 6, .5, "ff9a30*", bend=50)
        for _ in range(4):
            s.flat(circle(s.rng.uniform(.6, 1.3), s.free(), 6, s.rng.random()), "453438")

    usual("magma", 11, "3a2226", basalt, decor)
    s = Slab("magma_groundx", 15, "3a2226")
    s.voronoi(8, hole=R)
    s.pave(basalt)
    s.flat(circle(R - .6, sides=20), "ff6a18*", DEEP + .1, 1)
    s.rings([(10.5, R, 14, ["40313a", "4e3a3c"], 0), (5.6, 10.5, 9, ["664a42", "5a4341", "7e3e2c"], 12)])
    s.stone(circle(5.5, sides=9), "35292f")
    for k, color in ((1.0, "ff6a18*"), (.6, "ffc24a*")):
        s.flat([(x * k, (z - 1) * k + 1) for x, z in ((-2.6, 1), (-1.9, -1), (-1.2, 0), (0, -4), (1.3, -.6), (2, -1.6), (2.7, 1), (1.6, 3), (-1.5, 3))],
               color, DECAL + (.03 if k < 1 else 0), 1)


@world
def electro():
    plates = [(5, "3f4a86"), (4, "34407a"), (3, "4c5a9c"), (2, "5a4a9e"), (1, "2f6f9e")]
    lights = ["3fd0ff*", "a070ff*", "ff62d0*"]

    def trace(s, color):
        """A conductor: straight and oblique pieces with a pad at both ends."""
        x, z = (round(s.rng.uniform(-18, 18)) for _ in range(2))
        points, way = [(x, z)], s.rng.randrange(4) * 90
        for k in range(3):
            p = spot(way + (45 if k == 1 else 0), s.rng.choice((4, 5, 7)), points[-1])
            if max(abs(p[0]), abs(p[1])) > 22:
                break
            points.append(p)
        if len(points) < 2:
            return
        s.line(points, .5, color)
        for p in (points[0], points[-1]):
            s.flat(circle(1.05, p, 8), "d9b45a", DECAL + .02, 1)
            s.flat(circle(.5, p, 6), color, DECAL + .04, 1)

    def chip(s, at, half, color):
        x, z = at
        s.flat([(x - half, z - half), (x + half, z - half), (x + half, z + half), (x - half, z + half)], "1e2448", DECAL + .05, 1)
        for side in range(4):
            for k in (-.5, 0, .5):
                a, b = (k * half * 1.3, -half), (k * half * 1.3, -half - 1.1)
                for _ in range(side):
                    a, b = (-a[1], a[0]), (-b[1], b[0])
                s.line([(x + a[0], z + a[1]), (x + b[0], z + b[1])], .55, "d9b45a", DECAL + .03)
        s.flat(circle(half * .5, at, 4, math.pi / 4), color, DECAL + .07, 1)

    for i in (1, 2, 3):
        s = Slab("electro_ground%d" % i, 20 + i, "141a3c", gap=.4, bevel=.3)
        s.panels(4, 3)
        s.pave(plates)
        for k in range(5):
            trace(s, lights[(k + i) % 3] if k % 2 else lights[0])
        chip(s, s.free(14), 2.2, lights[i - 1])
    s = Slab("electro_groundr", 29, "141a3c", size=SMALL, gap=.4, bevel=.3)
    s.panels(4, 2)
    s.pave(plates)
    s = Slab("electro_groundx", 27, "141a3c", gap=.4, bevel=.3)
    s.panels(4, 3, hole=16)
    s.pave(plates)
    s.flat([(-15.6, -15.6), (15.6, -15.6), (15.6, 15.6), (-15.6, 15.6)], "2aa8ff*", DEEP + .1, 1)
    for side in range(4):                       # contacts around a giant processor
        for k in range(6):
            p = [(-15 + k * 5, -16), (-10 + k * 5, -16), (-10 + k * 5, -11), (-15 + k * 5, -11)]
            if k == 5:
                continue
            for _ in range(side):
                p = [(-z, x) for x, z in p]
            s.stone(p, "d9b45a" if k % 2 else "4c5a9c", bevel=.3)
    for x in (-5.5, 5.5):
        for z in (-5.5, 5.5):
            s.stone([(x - 5.5, z - 5.5), (x + 5.5, z - 5.5), (x + 5.5, z + 5.5), (x - 5.5, z + 5.5)], "2a3264", bevel=.5)
    s.flat([(1.5, -8), (-4.6, 1), (-.8, 1)], "ffe24a*", DECAL + .02, 1)
    s.flat([(1.5, -8), (-.8, 1), (.8, -1.2)], "ffe24a*", DECAL + .02, 1)
    s.flat([(-1.5, 8), (4.6, -1.2), (.8, -1.2)], "ffe24a*", DECAL + .02, 1)
    s.flat([(-1.5, 8), (.8, -1.2), (-.8, 1)], "ffe24a*", DECAL + .02, 1)


@world
def ice():
    floes = [(6, "e6f1fc"), (4, "c4def6"), (3, "a4ccf2"), (2, "d6d4fa"), (1, "84bcec")]

    def decor(s, i):
        for _ in range(4):                      # cracks in the ice
            at, w = s.free(), s.rng.uniform(0, 360)
            for k in range(3):
                crooked(s, at, w + k * 120, s.rng.uniform(3, 5.5), .32, "5aa4e4", 3, 30)
        for _ in range(3):                      # blown snow
            s.flat(circle(s.rng.uniform(1.6, 3), s.free(), 8, s.rng.random(), .6), "fbfdff", tone=1)
        at = s.free(15)
        for k in range(3):                      # a small star of frost
            a = k * 60 + i * 11
            s.line([spot(a, 2.2, at), spot(a + 180, 2.2, at)], .4, "ffffff", DECAL + .02 + k * .008)
        s.veins("7ce4ff*", 1, 4, .5)

    usual("ice", 31, "4f92d4", floes, decor, cell=9.6, loose=.34, gap=.6)
    s = Slab("ice_groundx", 35, "4f92d4", gap=.6)
    s.voronoi(9.6, hole=R)
    s.pave(floes)
    s.flat(circle(R - .5, sides=18), "3c84d0", DEEP + .1, 1)
    for k in range(6):                          # snow crystal
        a = k * 60
        s.stone([(0, 0), spot(a - 30, 3.6), spot(a, 4.4), spot(a + 30, 3.6)], "f4faff", gap=.3, tone=1)
        s.stone([spot(a - 19, 5), spot(a + 19, 5), spot(a + 7.5, 14.4), spot(a - 7.5, 14.4)], "f4faff", tone=1)
        for side in (-1, 1):
            p = [spot(a + side * 20, 7), spot(a + side * 10, 10), spot(a + side * 15, 13.8), spot(a + side * 27, 12.4)]
            s.stone(p, "c4def6", tone=1)
        s.stone([spot(a + 30, 4.6), spot(a + 37, 7.2), spot(a + 30, 9.6), spot(a + 23, 7.2)], "84d8ff", gap=.3, tone=1)


@world
def desert():
    sand = [(5, "ecc684"), (4, "e2b670"), (3, "f4d79c"), (2, "d49e5c"), (1, "cf8658")]

    def decor(s, i):
        for _ in range(3):                      # waves the wind has left behind
            x, z = s.free(15)
            a = s.rng.uniform(-25, 25)
            for k in range(4):
                mid = spot(a + 180, k * 1.7, (x, z))
                wide = 4 - abs(k - 1.5) * .9
                s.line([spot(a - 90, wide, mid), spot(a + 20, .6, spot(a - 90, wide * .35, mid)),
                        spot(a + 160, .5, spot(a + 90, wide * .35, mid)), spot(a + 90, wide, mid)], .55, "fbe6b6", DECAL, .5)
        for _ in range(3):                      # lost pieces of a mosaic
            s.flat(circle(s.rng.uniform(.7, 1.2), s.free(), 4, s.rng.random() * 3), s.rng.choice(["2fb8b0", "3a78c8", "e8a82c"]), DECAL + .02, 1)
        for _ in range(3):
            crooked(s, s.free(), s.rng.uniform(0, 360), 6, .4, "a8703e", 4, 45)

    usual("desert", 41, "b07c44", sand, decor, loose=.34, gap=.45)
    s = Slab("desert_groundx", 45, "b07c44", gap=.45)
    s.voronoi(8, hole=R)
    s.pave(sand)
    s.rings([(12.2, R, 18, ["2fb8b0", "f4d79c", "3a78c8"], 0)])
    for k in range(12):                         # the sun
        a = k * 30
        s.stone([spot(a - 13, 6.4), spot(a + 13, 6.4), spot(a, 12)], "f2b02e" if k % 2 else "e2803a", gap=.3)
        s.stone([spot(a + 1.5, 12), spot(a + 28.5, 12), spot(a + 15, 7)], "c86e44", gap=.3)
    s.stone(circle(6.2, sides=12), "f8c43c")
    for side in (-1, 1):                        # with the eye of a pharaoh
        s.flat([(side * 3.9, 0), (0, -2), (0, 2)], "fff6e0", DECAL, 1)
    s.flat(circle(1.45, sides=8), "2a5a9c", DECAL + .03, 1)
    s.flat(circle(.65, sides=6), "1c2030", DECAL + .05, 1)
    s.line([(-4.4, -2.5), (0, -3.6), (4.4, -2.5)], .7, "2a5a9c", DECAL + .02)


@world
def jungle():
    moss = [(5, "5da844"), (4, "4a9440"), (3, "74bc4a"), (2, "8a9a74"), (2, "76876a"), (1, "3c8050")]

    def leaf(s, at, angle, long, color, vein):
        side = [(.0, .0), (.3, .3), (.65, .27), (1, 0)]
        for k in (-1, 1):
            p = []
            for far, out in side:
                x, z = spot(angle, far * long, at)
                p.append(spot(angle + 90, k * out * long, (x, z)))
            s.flat(p, color, DECAL + .02, .96 if k > 0 else 1.06)
        s.line([at, spot(angle, long, at)], .28, vein, DECAL + .045, .5)

    def decor(s, i):
        for _ in range(5):                      # fallen leaves
            leaf(s, s.free(), s.rng.uniform(0, 360), s.rng.uniform(3, 5), *s.rng.choice([("a4dc4c", "6cae38"), ("f0b43c", "c8842c"), ("38a05c", "84d870"), ("e87a4c", "b8503a")]))
        for _ in range(2):                      # roots
            crooked(s, s.free(14), s.rng.uniform(0, 360), 13, .8, "8a5c3a", 5, 45, DECAL + .01)
        x, z = s.free()
        for k in range(5):                      # a blossom
            s.flat(circle(.75, spot(k * 72, .95, (x, z)), 6), "ff7ab8", DECAL + .03, 1)
        s.flat(circle(.6, (x, z), 6), "ffe05a", DECAL + .05, 1)

    usual("jungle", 51, "3a7438", moss, decor, loose=.36, gap=.6)
    s = Slab("jungle_groundx", 55, "3a7438", gap=.6)
    s.voronoi(8, hole=R)
    s.pave(moss)
    s.rings([(11.4, R, 16, ["98a684", "7e8e72"], 0), (7.4, 11.4, 10, ["d8a23c", "8a9a74"], 9)])
    for k in range(16):                         # calendar of stone
        s.flat(circle(.8, spot(k * 22.5 + 11.25, 13.2), 4, k * .39), "4a9440" if k % 2 else "3cc4a4", DECAL, 1)
    s.stone(circle(7.2, sides=10), "a4b08c")
    for side in (-1, 1):
        s.flat([(side * 1.1, -2.8), (side * 4, -2.8), (side * 4, -.6), (side * 1.1, -.6)], "3a4a3c", DECAL, 1)
        s.flat(circle(.7, (side * 2.5, -1.7), 6), "3cf0c0*", DECAL + .03, 1)
    s.flat([(-.9, -1), (.9, -1), (1.5, 1), (-1.5, 1)], "7e8e72", DECAL, 1)
    s.flat([(-4, 2), (4, 2), (3.4, 4.2), (-3.4, 4.2)], "3a4a3c", DECAL, 1)
    for k in range(5):
        x = -3 + k * 1.5
        s.flat([(x - .55, 2.1), (x + .55, 2.1), (x + .5, 3.1), (x - .5, 3.1)], "e8ecd0", DECAL + .03, 1)


@world
def horror():
    cobbles = [(5, "4f8478"), (4, "437068"), (3, "5f6a8c"), (2, "6a5488"), (2, "6c9a62"), (1, "385c60")]

    def web(s, at, size):
        arms = [(s.rng.uniform(-8, 8) + k * 51.4, size * s.rng.uniform(.8, 1.1)) for k in range(7)]
        for a, far in arms:
            s.line([at, spot(a, far, at)], .24, "e4e8f4", DECAL + .02, .6)
        for share in (.4, .75):
            p = [spot(a, far * share, at) for a, far in arms]
            s.line(p + p[:1], .2, "e4e8f4", DECAL + .03)

    def bone(s, at, a):
        end = spot(a, 3.4, at)
        s.line([at, end], .6, "ece6d2", DECAL + .01)
        for p, w in ((at, a + 180), (end, a)):
            for k in (-50, 50):
                s.flat(circle(.5, spot(w + k, .45, p), 6), "ece6d2", DECAL + .02, 1)

    def decor(s, i):
        web(s, s.free(16), 4.6)
        bone(s, s.free(), s.rng.uniform(0, 360))
        bone(s, s.free(), s.rng.uniform(0, 360))
        s.veins("8cff4a*", 2, 4, .6)
        for _ in range(2):                      # somebody is watching from the joints
            x, z = s.free()
            for k in (-1, 1):
                s.flat([(x + k * .4, z + .5), (x + k * .6, z - .5), (x + k * 1.7, z - .9), (x + k * 1.4, z + .5)], "ffb02e*", DECAL + .04, 1)

    usual("horror", 61, "22363c", cobbles, decor, loose=.4, gap=.6)
    s = Slab("horror_groundx", 65, "22363c", gap=.6)
    s.voronoi(8, .4, hole=R)
    s.pave(cobbles)
    s.flat(circle(R - 1, sides=18), "1e1428", DEEP + .1, 1)
    for k in range(6):                          # grinning pumpkin
        x0, x1 = -14.4 + k * 4.8, -9.6 + k * 4.8
        high = lambda x: 12.6 * math.sqrt(max(1 - (x / 15.2) ** 2, 0.04))
        s.stone([(x0, -high(x0)), ((x0 + x1) / 2, -high((x0 + x1) / 2) - .7), (x1, -high(x1)),
                 (x1, high(x1)), ((x0 + x1) / 2, high((x0 + x1) / 2) + .7), (x0, high(x0))],
                "f08a2c" if k % 2 else "e0742a", gap=.35, tone=1)
    for k in (-1, 1):
        s.flat([(k * 2.2, -1.2), (k * 8.4, -1.6), (k * 6.6, -6.4)], "ffe04a*", DECAL + .02, 1)
    s.flat([(-1.3, 1.4), (1.3, 1.4), (0, -.9)], "ffe04a*", DECAL + .02, 1)
    for x0, x1, a, b in ((-9.5, -5.5, 2.4, 5.6), (-5.5, 0, 5.2, 7.2), (0, 5.5, 7.2, 5.2), (5.5, 9.5, 5.6, 2.4)):
        top = lambda x: 4.6 - abs(x) * .22
        s.flat([(x0, top(x0)), (x1, top(x1)), (x1, top(x1) + (3.4 if abs(x1) < 9 else .2)), (x0, top(x0) + (3.4 if abs(x0) < 9 else .2))],
               "ffe04a*", DECAL + .02, 1)
    for x in (-4.5, 0, 4.5):
        s.flat([(x - .9, 4.4 - abs(x) * .22), (x + .9, 4.4 - abs(x) * .22), (x + .8, 6.2 - abs(x) * .2), (x - .8, 6.2 - abs(x) * .2)],
               "e0742a", DECAL + .06, 1)


@world
def olympus():
    marble = [(6, "f2eef6"), (4, "e2def0"), (2, "f4e2dc"), (2, "d2dcf4")]

    def slab(name, seed, size=SIZE, hole=0.0):
        """Octagons with small squares between them."""
        s = Slab(name, seed, "f4cc64", size=size, gap=.4, bevel=.3, jitter=.03)
        h, u = size / 2, 6 if size == SIZE else 4     # u: half a stone
        c = u * .575
        for i in range(int(h / u)):
            for k in range(int(h / u)):
                x, z = -h + u + i * u * 2, -h + u + k * u * 2
                if math.hypot(x, z) + 1 > hole + 2.5 or not hole:
                    p = [(x - u + c, z - u), (x + u - c, z - u), (x + u, z - u + c), (x + u, z + u - c),
                         (x + u - c, z + u), (x - u + c, z + u), (x - u, z + u - c), (x - u, z - u + c)]
                    if hole:
                        far = math.hypot(x, z)
                        p = cut(p, (-x / far, -z / far), -hole)
                    s.cells.append(p)
                x, z = x + u, z + u             # the squares, also on the border
                if max(x, z) < h - 1 and (not hole or math.hypot(x, z) > hole + 1.4):
                    s.stone([(x - c, z), (x, z - c), (x + c, z), (x, z + c)], "8fb4f0" if (i + k) % 2 else "e8b8d4")
        s.pave(marble)
        return s

    def border(s):                              # half squares along the border
        h, c = s.size / 2, 3.45
        for side in range(4):
            for i in range(1, 4):
                p = [(-h + i * 12 - c, -h), (-h + i * 12, -h + c), (-h + i * 12 + c, -h)]
                for _ in range(side):
                    p = [(-z, x) for x, z in p]
                s.stone(p, "a8b8ec", gap=.2)
            p = [(-h, -h), (-h + c, -h), (-h, -h + c)]
            for _ in range(side):
                p = [(-z, x) for x, z in p]
            s.stone(p, "e8b8d4", gap=.2)

    for i in (1, 2, 3):
        s = slab("olympus_ground%d" % i, 70 + i)
        border(s)
        for _ in range(4):                      # golden inlays in the middle of the stones
            x, z = (s.rng.randrange(-2, 2) * 12 + 6 for _ in range(2))
            if i == 1:
                for k in range(4):
                    s.flat([(x, z), spot(k * 90 - 22, 1, (x, z)), spot(k * 90, 2.6, (x, z)), spot(k * 90 + 22, 1, (x, z))], "f0c04a", DECAL, 1)
            elif i == 2:                        # a sprig of laurel
                s.line([(x - 2.2, z), (x + 2.2, z)], .25, "d8a43a", DECAL)
                for k in range(3):
                    for side in (-1, 1):
                        a = (x - 1.6 + k * 1.3, z)
                        s.flat([a, (a[0] + .3, z + side * .9), (a[0] + 1.3, z + side * 1.2), (a[0] + .9, z + side * .3)], "7cc06a", DECAL + .01, 1)
            else:                               # a little sun
                s.flat(circle(1.9, (x, z), 8), "f0c04a", DECAL, 1)
                s.flat(circle(1.1, (x, z), 8), "fff2c0", DECAL + .02, 1)
        for _ in range(3):
            crooked(s, s.free(), s.rng.uniform(0, 360), 6, .22, "b4b0d4", 4, 35)
    s = slab("olympus_groundr", 79, SMALL)
    s = slab("olympus_groundx", 75, hole=R)
    border(s)
    s.rings([(12, R, 20, ["6c9cec", "f2eef6"], 0)])
    for k in range(8):                          # star of the gods
        a = k * 45
        long = 11.6 if k % 2 == 0 else 9.4
        for side, color in ((-1, "f4c84e"), (1, "dc9f34")):
            s.stone([spot(a, 3.4), spot(a + side * 20, 5.4), spot(a, long)], color, gap=.12, bevel=.2, tone=1)
        s.stone([spot(a + 22.5, 6), spot(a + 9, 11.8), spot(a + 36, 11.8)], "d2dcf4", gap=.5)
    s.stone(circle(3.6, sides=12), "fff2c0")
    s.flat([(1, -2.6), (-1.5, .4), (-.2, .4), (-1, 2.6), (1.5, -.5), (.2, -.5)][:3] + [(.2, -.5)], "5a8ae4", DECAL, 1)
    s.flat([(-1, 2.6), (1.5, -.5), (.2, -.5), (-.2, .4)], "5a8ae4", DECAL, 1)


@world
def medieval():
    turf = [(6, "76b84a"), (4, "68a844"), (3, "88c856"), (2, "5a9840"), (1.6, "b4a88e"), (1, "9c9484")]

    def decor(s, i):
        for _ in range(7):                      # flowers in the meadow
            x, z = s.free(20)
            color = s.rng.choice(["ffffff", "ffd84a", "ff8a9c", "9cb4ff"])
            a = s.rng.uniform(0, 90)
            for k in range(4):
                s.flat(circle(.5, spot(a + k * 90, .62, (x, z)), 5), color, DECAL + .02, 1)
            s.flat(circle(.42, (x, z), 5), "ffb42e" if color != "ffd84a" else "e87a2c", DECAL + .045, 1)
        for _ in range(8):                      # blades of grass
            at = s.free(20)
            for k in (-24, 0, 24):
                s.flat([spot(k - 90, .28, at), spot(k, 2, at), spot(k + 90, .28, at)], "a8dc64", DECAL + .01, 1 - abs(k) / 300)

    usual("medieval", 81, "4c8238", turf, decor, loose=.38, gap=.5)
    s = Slab("medieval_groundx", 85, "4c8238")
    s.voronoi(8, .38, hole=R)
    s.pave(turf)
    s.rings([(12, R, 18, ["b4a88e", "9c9484", "c4baa2"], 0)])
    for k in range(4):                          # coat of arms in four colours
        for a in (0, 45):
            s.wedge(3.6, 11.8, k * 90 + a, k * 90 + a + 45, "c8443c" if k % 2 else "3f6cc0", tone=1)
        s.stone([spot(k * 90 - 10, 3.9), spot(k * 90, 2.6), spot(k * 90 + 10, 3.9), spot(k * 90, 12.6)], "f0c44a", gap=.1, bevel=.25, tone=1, y=.05)
        x, z = spot(k * 90 + 45, 8)             # lilies and crosses
        if k % 2:
            s.line([(x, z - 1.9), (x, z + 1.9)], .8, "f6eed8", DECAL + .01)
            s.line([(x - 1.9, z), (x + 1.9, z)], .8, "f6eed8", DECAL + .02)
        else:
            s.flat([(x, z - 2.2), (x - .8, z - .4), (x, z + 1.8), (x + .8, z - .4)], "f0c44a", DECAL + .01, 1)
            for side in (-1, 1):
                s.flat([(x + side * .4, z + .8), (x + side * 1.9, z - 1.1), (x + side * 1.8, z + .5)], "f0c44a", DECAL + .02, 1)
    s.stone(circle(3.4, sides=8), "e4d8b8")
    s.flat([(-1.7, -1.3), (-.8, 0), (0, -1.7), (0, 1.3), (-1.5, 1.3)][0:1] + [(-.8, .1), (.8, .1), (1.7, -1.3), (1.4, 1.3), (-1.4, 1.3)], "e0a02c", DECAL, 1)
    s.flat([(-.8, .2), (0, -1.8), (.8, .2)], "e0a02c", DECAL, 1)


@world
def shadow():
    shards = [(5, "6c5a98"), (4, "5a4a86"), (3, "7e6cae"), (2, "4a3c70"), (1.5, "8a5cb4"), (1, "4f6a94")]

    def decor(s, i):
        s.veins("b44aff*", 2 + i, 5, .55)
        for _ in range(3):                      # runes
            at, a = s.free(), s.rng.uniform(0, 360)
            top, foot = spot(a, 1.9, at), spot(a + 180, 1.9, at)
            s.line([foot, top], .4, "d28cff*", DECAL + .01)
            for k in range(s.rng.randint(1, 2)):
                start = spot(a, 1.6 - k * 1.5, at)
                s.line([start, spot(a + s.rng.choice((-125, 125)), 1.7, start)], .36, "d28cff*", DECAL + .03)
        for _ in range(3):                      # splinters of crystal
            at, a = s.free(), s.rng.uniform(0, 360)
            far = s.rng.uniform(1.6, 2.8)
            s.flat([spot(a, far, at), spot(a + 90, .6, at), spot(a + 180, far * .5, at)], "b894f0", DECAL + .01, 1.1)
            s.flat([spot(a, far, at), spot(a - 90, .6, at), spot(a + 180, far * .5, at)], "8c68cc", DECAL + .01, 1)

    usual("shadow", 91, "241a3c", shards, decor, loose=.42, gap=.5)
    s = Slab("shadow_groundx", 95, "241a3c")
    s.voronoi(8, .42, hole=R)
    s.pave(shards)
    s.flat(circle(R - .5, sides=20), "8c34e4*", DEEP + .1, 1)
    s.rings([(12, R, 15, ["4a3c70", "5a4a86"], 0)])
    for k in range(8):                          # black sun
        s.stone([spot(k * 45 - 20, 7), spot(k * 45 + 20, 7), spot(k * 45 + 5, 11.8)], "3a2c5c", gap=.3)
    s.stone([(-6.6, 0), (-3.6, -3.2), (0, -4.6), (3.6, -3.2), (6.6, 0), (3.6, 3.2), (0, 4.6), (-3.6, 3.2)], "7e6cae")
    s.flat(circle(2.9, sides=10), "e0a0ff*", DECAL, 1)
    s.flat([(0, -2.7), (-.8, 0), (0, 2.7), (.8, 0)], "1c1230", DECAL + .03, 1)


@world
def dino():
    mud = [(5, "d4ae6c"), (4, "c69a5a"), (3, "e2c284"), (2, "b47c4c"), (2, "94a850"), (1.4, "7c9444")]

    def track(s, at, a, size):
        """Print of a foot with three toes."""
        dark = "8a5c38"
        s.flat(circle(size * .42, at, 7, math.radians(a), .9), dark, DECAL + .01, 1)
        for k in (-36, 0, 36):
            foot = spot(a + k, size * .3, at)
            s.flat([spot(a + k - 90, size * .2, foot), spot(a + k, size * (.95 if k else 1.15), foot), spot(a + k + 90, size * .2, foot)], dark, DECAL + .02, 1)

    def decor(s, i):
        a = s.rng.uniform(0, 360)
        at = spot(a + 180, 14)
        for k in range(4):                      # somebody walked here
            track(s, spot(a + (90 if k % 2 else -90), 2.3, spot(a, k * 8, at)), a, 2.5)
        for _ in range(4):                      # dry cracks
            crooked(s, s.free(), s.rng.uniform(0, 360), 6.5, .38, "8a5c38", 4, 50)
        for _ in range(2):                      # fern
            at, w = s.free(), s.rng.uniform(0, 360)
            s.line([at, spot(w, 4.6, at)], .3, "5c8434", DECAL + .03, .5)
            for k in range(4):
                p = spot(w, .5 + k, at)
                for side in (-60, 60):
                    s.flat([p, spot(w + side * .6, 1.1 - k * .12, p), spot(w + side, 2 - k * .33, p)], "88b83e", DECAL + .02, 1)

    usual("dino", 101, "7c5232", mud, decor, loose=.4, gap=.6)
    s = Slab("dino_groundx", 105, "7c5232", gap=.6)
    s.voronoi(8, .4, hole=R)
    s.pave(mud)
    s.flat(circle(R - .4, sides=18), "6a4428", DEEP + .1, 1)
    turns, per = 2.25, 12                       # fossil of a giant snail
    n = int(turns * per)
    far = lambda k: 3 * (14.2 / 3) ** (k / n)
    for k in range(n):
        a0, a1 = k * 360 / per, (k + 1) * 360 / per
        inner = lambda i: far(i - per) if i >= per else 0.4
        p = [spot(a0, inner(k)), spot(a0, far(k)), spot(a1, far(k + 1)), spot(a1, inner(k + 1))]
        s.stone(p, "f2e2bc" if k % 2 else "dcc092", gap=.3, bevel=.35)


@world
def lobby():
    plates = [(5, "4c5a9c"), (4, "44508e"), (3, "5c5cb0"), (2, "6a54ac"), (1, "3a86b4")]

    def deck(s, hole=0.0):
        """Plates without corners; a stud shines or glitters where four of them meet."""
        for poly in s.panels(8, 2, hole):
            (x0, z0), (x1, z1), c = poly[0], poly[2], 1.5
            s.cells[s.cells.index(poly)] = [(x0 + c, z0), (x1 - c, z0), (x1, z0 + c), (x1, z1 - c), (x1 - c, z1), (x0 + c, z1), (x0, z1 - c), (x0, z0 + c)]
            for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1)):
                spots.add((x, z))
        s.pave(plates)

    def star(s, at, r, color, points=4, y=DECAL):
        for k in range(points):
            w = k * 360 / points
            s.flat([at, spot(w - 180 / points, r * .34, at), spot(w, r, at), spot(w + 180 / points, r * .34, at)], color, y, 1)

    def constellation(s):
        at, way = s.free(13), s.rng.uniform(0, 360)
        points = [at]
        for _ in range(4):
            way += s.rng.uniform(-70, 70)
            points.append(tuple(max(-20, min(20, v)) for v in spot(way, s.rng.uniform(4, 7), points[-1])))
        s.line(points, .2, "9cc4ff")
        for p in points:
            star(s, p, s.rng.uniform(.8, 1.4), s.rng.choice(("7ce4ff*", "ffe9a0*", "d0a8ff*")), y=DECAL + .02)

    def planet(s, at, r, color, light):
        s.flat(circle(r, at, 12), color, DECAL, 1)
        s.flat(circle(r * .55, (at[0] - r * .25, at[1] - r * .25), 8), light, DECAL + .015, 1)
        s.line([spot(65, r * 1.7, at), spot(245, r * 1.7, at)], r * .26, "ffdc8c", DECAL + .03)

    spots = set()
    for i in (1, 2, 3):
        s = Slab("lobby_ground%d" % i, 110 + i, "262e62", gap=.45)
        deck(s)
        constellation(s)
        if i == 1:
            planet(s, (8, 9), 2.6, "e0569c", "ff8cc4")
        if i == 2:
            planet(s, (-9, 6), 2.1, "3cb48c", "7ceabc")
            constellation(s)
        for p in s.rng.sample([p for p in sorted(spots) if max(map(abs, p)) < 20], 5):
            s.flat(circle(.95, p, 4), s.rng.choice(("46dcff*", "a060ff*", "f2b93e")), DEEP + .12, 1)
    s = Slab("lobby_groundr", 119, "262e62", size=SMALL, gap=.45)
    deck(s)
    s = Slab("lobby_groundx", 115, "262e62", gap=.45)   # galaxy
    s.voronoi(8, hole=R)
    s.pave(plates)
    s.flat(circle(R - .5, sides=22), "6a3cff*", DEEP + .1, 1)
    s.rings([(12.2, R, 16, ["f2b93e", "5c6cb4", "4a5698", "5c6cb4"], 0)])
    s.stone(circle(11.9, sides=18), "262a66")
    for arm in range(4):
        for k in range(9):
            far = 2.2 + k * 1.02
            at = spot(arm * 90 + k * 23, far)
            s.flat(circle(1.5 - k * .1, at, 7), ("ffc8f4*", "ff7ce0*", "a86cff*", "5a8cff*")[min(k // 2, 3)], DECAL + k * .004, 1)
    s.flat(circle(2.7, sides=12), "fff2c0*", DECAL + .05, 1)
    for k in range(7):
        star(s, spot(k * 51 + 20, 8 + k % 3 * 1.3), .8, "ffffff*", y=DECAL + .06)


def together(models):
    """A piece of ground as in the game, to look at: nine slabs in different turns."""
    rng, by = random.Random(4), {m.name[-1]: m for m in models}
    out = Model("together", 1)
    out.faces = []
    for i in range(3):
        for k in range(3):
            m = by["x"] if i == k == 1 else by[rng.choice("123")]
            n = rng.randrange(4) if i != 1 or k != 1 else 0
            for pts, own, color, normal in m.faces:
                moved = []
                for p in pts:
                    x, z = p.x, p.z
                    for _ in range(n):
                        x, z = -z, x
                    moved.append(V((x + (i - 1) * SIZE, p.y, z + (k - 1) * SIZE)))
                out.faces.append((moved, own, color, normal))
    h = SIZE * 1.5
    out.low, out.high, out.triangles = V((-h, DEEP, -h)), V((h, .1, h)), len(out.faces)
    return out
