"""Workshop for the things that stand on the planets: bevelled blocks, spikes, crystals and rings,
in the style of the creatures. Runs inside Blender, see build.sh.

Coordinates are studs as in Roblox: x right, y up, the front looks along -z, the ground is y = 0.
Colours are "rrggbb"; with * behind it the colour shines (neon).
"""
import math, random, sys, os
import numpy as np
from mathutils import Matrix, Vector, Euler
from mathutils.bvhtree import BVHTree

MODELS = []
V = Vector
RAYS = 26


class Solid:
    __slots__ = ("v", "f", "color", "tone", "convex", "planes", "flat")

    def __init__(s, v, f, color, tone):
        s.v, s.f, s.color, s.tone = v, f, color, tone
        mid = sum(v, V()) / len(v)
        s.planes = []
        # all sides look outwards
        volume = 0
        for p in f:
            for i in range(1, len(p) - 1):
                volume += (v[p[0]] - mid).dot((v[p[i]] - mid).cross(v[p[i + 1]] - mid))
        if volume < 0:
            s.f = [tuple(reversed(p)) for p in f]
        for p in s.f:
            n = normal([v[i] for i in p])
            s.planes.append((n, n.dot(v[p[0]])))
        size = max((a - mid).length for a in v)
        s.flat = False                  # a picture on the ground, throws no shade
        s.convex = all(n.dot(a) - d < size * 0.02 for n, d in s.planes for a in v)

    def inside(s, at):
        return s.convex and all(n.dot(at) - d < -0.004 for n, d in s.planes)


def normal(pts):
    n = V()
    for i in range(len(pts)):
        n += pts[i].cross(pts[(i + 1) % len(pts)])
    return n.normalized() if n.length > 1e-12 else V((0, 1, 0))


class Model:
    """One thing. `seed` decides everything crooked. `open_back` leaves out what looks along +z and
    lies behind z = 0 (cliffs, they lean on a wall)."""

    def __init__(s, name, seed=1, ground=True, open_back=False, jitter=0.07, ao=1.0, reach=None):
        s.name, s.ground, s.open_back = name, ground, open_back
        s.rng = random.Random(seed)
        s.solids, s.stack, s.m = [], [], Matrix.Identity(4)
        s.jitter, s.ao, s.reach = jitter, ao, reach
        MODELS.append(s)

    # ---- frames: everything until pop() is placed around `at`, turned by degrees around x, y, z
    def push(s, at=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
        s.stack.append(s.m.copy())
        s.m = s.m @ Matrix.Translation(V(at)) @ turn(rot) @ Matrix.Scale(scale, 4)
        return s

    def pop(s):
        s.m = s.stack.pop()

    def __enter__(s):
        return s

    def __exit__(s, *_):
        s.pop()

    def solid(s, verts, faces, color, tone=None):
        """Any closed shape; tone: brightness, by chance when left out."""
        if tone is None:
            tone = 1 + s.rng.uniform(-s.jitter, s.jitter)
        s.solids.append(Solid([s.m @ V(p) for p in verts], [tuple(f) for f in faces], color, tone))

    def loft(s, rings, color, tone=None):
        """Closed shape through rings with the same number of corners; a ring of one corner is a tip."""
        v, f, o = [], [], []
        for r in rings:
            o.append(len(v))
            v += [V(p) for p in r]
        for i in range(len(rings) - 1):
            a, b = rings[i], rings[i + 1]
            n = max(len(a), len(b))
            for k in range(n):
                j = (k + 1) % n
                if len(b) == 1:
                    f.append((o[i] + k, o[i] + j, o[i + 1]))
                elif len(a) == 1:
                    f.append((o[i], o[i + 1] + j, o[i + 1] + k))
                else:
                    f.append((o[i] + k, o[i] + j, o[i + 1] + j, o[i + 1] + k))
        if len(rings[0]) > 2:
            f.append(tuple(o[0] + k for k in reversed(range(len(rings[0])))))
        if len(rings[-1]) > 2:
            f.append(tuple(o[-1] + k for k in range(len(rings[-1]))))
        s.solid(v, f, color, tone)

    # ---- shapes
    def box(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), bev=None, top=1.0, tone=None,
            wild=0.0, lean=(0, 0), edges=True):
        """Bevelled block, `at` is its middle. top: size of the upper end (number or (x, z)).
        wild: how far the corners are off (share of the size), for rocks. lean: shift of the upper
        end. edges=False: bevel only around the top and the bottom (28 triangles instead of 44)."""
        hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
        tx, tz = (top, top) if not isinstance(top, tuple) else top
        least = min(hx, hy, hz)
        b = min(bev if bev is not None else max(least * 0.24, 0.06), least * 0.7)
        corner = [(s.rng.uniform(-wild, wild) * hx * 2, s.rng.uniform(-wild, wild) * hz * 2) for _ in range(4)]
        lift = [s.rng.uniform(-wild, wild) * hy for _ in range(4)]

        def ring(y, share, inset, cut):
            kx, kz = 1 + (tx - 1) * share, 1 + (tz - 1) * share
            x, z = max(hx * kx - inset, 0.001), max(hz * kz - inset, 0.001)
            c = min(cut, x * 0.8, z * 0.8)
            ox, oz = lean[0] * share, lean[1] * share
            out = []
            for i, (sx, sz) in enumerate(((1, -1), (1, 1), (-1, 1), (-1, -1))):
                wx, wz = corner[i]
                wy = lift[i] * (1 if share > 0.5 else 0)
                if edges:
                    two = ((x - c, z), (x, z - c)) if (sx * sz) < 0 else ((x, z - c), (x - c, z))
                    for px, pz in two:
                        out.append((sx * px + ox + wx, y + wy, sz * pz + oz + wz))
                else:
                    out.append((sx * x + ox + wx, y + wy, sz * z + oz + wz))
            return out

        if bev == 0 and not edges:
            with s.push(at, rot):
                s.loft([ring(-hy, 0, 0, 0), ring(hy, 1, 0, 0)], color, tone)
            return
        e = min(b, hy * 0.6)
        part = e / (2 * hy)
        with s.push(at, rot):
            s.loft([ring(-hy, 0, b * 0.8, b * 0.6), ring(-hy + e, part, 0, b),
                    ring(hy - e, 1 - part, 0, b), ring(hy, 1, b * 0.8, b * 0.6)], color, tone)

    def rock(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), top=0.78, wild=0.07, **more):
        """Crooked block that gets narrower; `at` is the middle of its FOOT."""
        with s.push(at, rot):
            s.box(size, (0, size[1] / 2, 0), color, top=top, wild=wild, **more)

    def beam(s, a, b, wide, high=None, color="808080", end=1.0, bev=None, tone=None, roll=0, edges=True):
        """Block from a to b; end: size of the far end."""
        a, b = V(a), V(b)
        d = b - a
        with s.push(a + d / 2, along(d, roll)):
            s.box((wide, d.length, high or wide), (0, 0, 0), color, bev=bev, top=end, tone=tone, edges=edges)

    def spike(s, a, b, wide, high=None, color="808080", belly=0.3, tip=None, sides=4, foot=0.72, tone=None, roll=0):
        """Spike, crystal, tooth, leaf: from a to the tip b, widest at `belly`. tip: other colour."""
        a, b = V(a), V(b)
        d = b - a
        long, high = d.length, high or wide

        def ring(y, k):
            return [(math.cos(w) * wide / 2 * k, y, math.sin(w) * high / 2 * k)
                    for w in [(-i) / sides * math.tau for i in range(sides)]]

        with s.push(a, along(d, roll)):
            if tip:
                cut = 0.66
                k = 1 - (cut - belly) / (1 - belly)
                s.loft([ring(0, foot), ring(long * belly, 1), ring(long * cut, k)], color, tone)
                s.loft([ring(long * cut, k), [(0, long, 0)]], tip, tone)
            else:
                s.loft([ring(0, foot), ring(long * belly, 1), [(0, long, 0)]], color, tone)

    def crystal(s, a, b, wide, color, sides=6, shoulder=0.72, foot=0.8, tone=None):
        """Column with a cut point."""
        a, b = V(a), V(b)
        d = b - a

        def ring(y, k):
            return [(math.cos(-i / sides * math.tau) * wide / 2 * k, y, math.sin(-i / sides * math.tau) * wide / 2 * k)
                    for i in range(sides)]

        with s.push(a, along(d)):
            s.loft([ring(0, foot), ring(d.length * shoulder, 1), [(wide * 0.06, d.length, 0)]], color, tone)

    def drum(s, radius, high, at=(0, 0, 0), color="808080", rot=(0, 0, 0), sides=10, top=1.0, bev=None, tone=None):
        """Cut cylinder, upright; `at` is its middle. top: radius of the upper end, as a share."""
        b = min(bev if bev is not None else radius * 0.14, high * 0.35)

        def ring(y, r):
            return [(math.cos(-i / sides * math.tau) * r, y, math.sin(-i / sides * math.tau) * r) for i in range(sides)]

        h = high / 2
        with s.push(at, rot):
            rings = [ring(-h, radius), ring(h - b, radius * top), ring(h, radius * top - b * 0.8)]
            if b < 0.02:
                rings = [ring(-h, radius), ring(h, radius * top)]
            s.loft(rings, color, tone)

    def gem(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), sides=8, flat=0.55, tone=None):
        """Cut ball."""
        def ring(y, k):
            return [(math.cos(-i / sides * math.tau) * size[0] / 2 * k, y * size[1] / 2,
                     math.sin(-i / sides * math.tau) * size[2] / 2 * k) for i in range(sides)]
        with s.push(at, rot):
            s.loft([ring(-1, flat), ring(-0.45, 1), ring(0.45, 1), ring(1, flat)], color, tone)

    def plate(s, outline, depth, at=(0, 0, 0), color="808080", rot=(0, 0, 0), bev=0.0, tone=None):
        """Flat piece: outline [(x, y), ...] facing -z and +z, `depth` thick around `at`. With bev
        the front edge is cut."""
        if area(outline) > 0:
            outline = list(reversed(outline))
        h = depth / 2
        back = [(x, y, h) for x, y in outline]
        rings = [back, [(x, y, -h + bev) for x, y in outline]]
        if bev > 0:
            cx = sum(p[0] for p in outline) / len(outline)
            cy = sum(p[1] for p in outline) / len(outline)
            far = max(math.hypot(x - cx, y - cy) for x, y in outline)
            k = 1 - bev / far
            rings.append([(cx + (x - cx) * k, cy + (y - cy) * k, -h) for x, y in outline])
        with s.push(at, rot):
            s.loft(rings, color, tone)

    def ring(s, radius, wide, high, at=(0, 0, 0), color="808080", rot=(0, 0, 0), sides=12, start=0, end=360,
             gap=0.0, color2=None, bev=None, edges=False):
        """Flat ring of blocks around the y axis, from `start` to `end` degrees; radius: middle of it.
        color2: every other block."""
        step = (end - start) / sides
        length = 2 * radius * math.tan(math.radians(abs(step)) / 2) + wide * 0.05
        with s.push(at, rot):
            for i in range(sides):
                w = math.radians(start + (i + 0.5) * step)
                s.box((wide, high, length * (1 - gap)), (math.sin(w) * radius, 0, -math.cos(w) * radius),
                      color2 if color2 and i % 2 else color, (0, -math.degrees(w) + 90, 0), bev=bev, edges=edges)

    def chain(s, color, points, color2=None, tip=None, edges=True):
        """Bent horn, tentacle, root or branch: [(x, y, z, thickness), ...]; the last one is the end."""
        for i in range(len(points) - 1):
            a, b = points[i], points[i + 1]
            last = i == len(points) - 2
            c = color2 if color2 and i % 2 else color
            pa, pb = V(a[:3]), V(b[:3])
            d = pb - pa
            if last and b[3] < a[3] * 0.35:
                s.spike(pa - d * 0.06, pb, a[3] * 1.25, color=tip or c, belly=0.1, foot=0.9)
            else:
                s.beam(pa - d * 0.06, pb + d * 0.04, a[3], color=c, end=b[3] / a[3], edges=edges)

    def crack(s, points, wide, color, up=(0, 1, 0), high=0.12):
        """Glowing seam along points on a surface that looks along `up`."""
        up = V(up)
        for i in range(len(points) - 1):
            a, b = V(points[i]), V(points[i + 1])
            d = (b - a)
            side = d.cross(up).normalized()
            k = wide / 2 * (1 - 0.5 * i / max(len(points) - 1, 1))
            a, b = a - d.normalized() * k * 0.5, b + d.normalized() * k * 0.5
            lo, hi = up * -high, up * high
            s.solid([a - side * k + lo, a + side * k + lo, b + side * k * 0.8 + lo, b - side * k * 0.8 + lo,
                     a - side * k * 0.8 + hi, a + side * k * 0.8 + hi, b + side * k * 0.6 + hi, b - side * k * 0.6 + hi],
                    [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], color, 1)

    # ---- finishing
    def finish(s):
        """Leaves out what nobody can see and bakes the shade of every corner."""
        verts, polys = [], []
        for so in s.solids:
            o = len(verts)
            verts += so.v
            polys += [tuple(o + i for i in f) for f in so.f]
        low = V([min(v[i] for v in verts) for i in range(3)])
        high = V([max(v[i] for v in verts) for i in range(3)])
        extent = (high - low).length
        reach = s.reach or min(extent * 0.3, 14)
        shady, sides = [], []
        for so in s.solids:
            if not so.flat:
                sides += [tuple(len(shady) + i for i in f) for f in so.f]
                shady += so.v
        tree = BVHTree.FromPolygons(shady, sides)
        boxes = [(V([min(v[i] for v in so.v) for i in range(3)]), V([max(v[i] for v in so.v) for i in range(3)])) for so in s.solids]
        rng = random.Random(5)
        sky = []
        for i in range(RAYS):
            y = 1 - (i + 0.5) / RAYS
            r, w = math.sqrt(1 - y * y), i * 2.39996
            sky.append(V((math.cos(w) * r, y, math.sin(w) * r)))
        s.faces = []
        shades = {}
        for index, so in enumerate(s.solids):
            glows = so.color.endswith("*")
            lo, hi = boxes[index]
            near = [s.solids[k] for k, (a, b) in enumerate(boxes) if k != index and s.solids[k].convex
                    and all(a[i] <= hi[i] + 0.02 and b[i] >= lo[i] - 0.02 for i in range(3))]
            for f, (n, _) in zip(so.f, so.planes):
                pts = [so.v[i] for i in f]
                mid = sum(pts, V()) / len(pts)
                if s.ground and n.y < -0.3 and max(p.y for p in pts) < 0.3:
                    continue
                if s.open_back and n.z > 0.5 and min(p.z for p in pts) > -0.6:
                    continue
                if poly_area(pts) < 1e-5:
                    continue
                probes = [mid + n * 0.012] + [p.lerp(mid, 0.06) + n * 0.012 for p in pts]
                if not so.flat and all(any(o.inside(p) for o in near) for p in probes) and (
                    any(all(o.inside(p) for p in probes) for o in near) or len(pts) < 5):
                    continue
                if glows:
                    s.faces.append((pts, [30] * len(pts), so.color, n))
                    continue
                own = []
                side = n.orthogonal().normalized()
                other = n.cross(side)
                for p in pts:
                    at = p.lerp(mid, 0.12) + n * 0.03
                    key = (round(at.x, 2), round(at.y, 2), round(at.z, 2), round(n.x, 1), round(n.y, 1), round(n.z, 1))
                    light = shades.get(key)
                    if light is None:
                        blocked = total = 0.0
                        for r in sky:
                            d = side * r.x + n * r.y + other * r.z
                            total += r.y
                            hit = tree.ray_cast(at, d, reach)
                            if hit[0] is not None:
                                blocked += r.y * (1 - hit[3] / reach) ** 0.7
                            elif s.ground and d.y < 0 and at.y / -d.y < reach:
                                blocked += r.y * 0.35 * (1 - at.y / -d.y / reach)
                        light = 1 - blocked / total * 0.85 * s.ao
                        shades[key] = light
                    # Lit from above, a little darker towards the ground.
                    share = (p.y - low.y) / max(high.y - low.y, 0.01)
                    value = light * so.tone * (0.9 + 0.13 * n.y) * (0.9 + 0.12 * share)
                    own.append(max(0, min(30, round((value - 0.3) / 0.025))))
                s.faces.append((pts, own, so.color, n))
        s.low = V([min(p[i] for f in s.faces for p in f[0]) for i in range(3)])
        s.high = V([max(p[i] for f in s.faces for p in f[0]) for i in range(3)])
        s.triangles = sum(len(f[0]) - 2 for f in s.faces)

    def pack(s):
        """low high!colours!corners!faces, read by client/Scenery/Models.luau"""
        step = [(s.high[i] - s.low[i]) / 1799 or 1 for i in range(3)]
        groups = {}
        for pts, own, color, _ in s.faces:
            quads, tris = groups.setdefault(color, ([], []))
            at = [tuple(round((p[i] - s.low[i]) / step[i]) for i in range(3)) for p in pts]
            n = len(pts)
            i = 1
            while i + 2 < n:
                quads.append([(at[k], own[k]) for k in (0, i, i + 1, i + 2)])
                i += 2
            if i + 1 < n:
                tris.append([(at[k], own[k]) for k in (0, i, i + 1)])
        known, corners, text, colours = {}, [], [], []
        for color, (quads, tris) in groups.items():
            colours.append("%s %d %d" % (color, len(quads), len(tris)))
            for face in quads + tris:
                for at, shade in face:
                    text.append(digit(shade))
                    if at in known:
                        back = len(known) - known[at]
                        if back < 90:
                            text.append(digit(back))
                        else:
                            assert back < 8100, s.name + " is too large"
                            text.append(digit(90) + digit(back // 90) + digit(back % 90))
                    else:
                        known[at] = len(known)
                        corners.append(at)
                        text.append(digit(0))
        out = []
        for x, y, z in corners:
            value, chars = (x * 1800 + y) * 1800 + z, []
            for _ in range(5):
                chars.append(digit(value % 90))
                value //= 90
            out.append("".join(reversed(chars)))
        numbers = " ".join("%.3f" % k for k in (*s.low, *s.high, s.triangles))
        return "!".join((numbers, ",".join(colours), "".join(out), "".join(text)))


def digit(value):
    code = value + 35
    return chr(code + 1 if code >= 92 else code)


def area(p):
    return sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p))) / 2


def poly_area(pts):
    n = V()
    for i in range(1, len(pts) - 1):
        n += (pts[i] - pts[0]).cross(pts[i + 1] - pts[0])
    return n.length / 2


def turn(rot):
    if isinstance(rot, Matrix):
        return rot
    return Euler([math.radians(a) for a in rot], "XYZ").to_matrix().to_4x4()


def along(d, roll=0):
    """Turns the y axis into the direction d."""
    d = V(d).normalized()
    q = V((0, 1, 0)).rotation_difference(d)
    return q.to_matrix().to_4x4() @ Matrix.Rotation(math.radians(roll), 4, "Y")


def polar(angle, radius, y=0.0):
    """Point on a circle; 0 degrees is the front (-z), 90 is the right (+x)."""
    w = math.radians(angle)
    return (math.sin(w) * radius, y, -math.cos(w) * radius)


def mix(a, b, share):
    """Colour between two colours."""
    a, b = a.strip("*"), b.strip("*")
    return "".join("%02x" % round(int(a[i:i + 2], 16) * (1 - share) + int(b[i:i + 2], 16) * share) for i in (0, 2, 4))


# ---------------------------------------------------------------- what every planet has

def cliff(name, seed, rocks, lip, drape=None, decor=None, chunk=(4.2, 7.4), high=(4.2, 9.5), wild=0.05):
    """Piece of the wall around a planet, 28 wide and 30 high (it is stretched to its wall). It leans
    on z = 0 and comes forward to -z. rocks: colours, the first ones are the usual ones. lip: colour
    of the edge on top. drape: colours of what hangs over it. decor(model, rng) adds the theme;
    its stones come forward by 2 to 5 studs."""
    m = Model(name, seed, ground=False, open_back=True, reach=7)
    r = m.rng
    x = -14.0
    while x < 13:
        w = min(r.uniform(*chunk), 14 - x)
        if 14 - x - w < 2.5:
            w = 14 - x
        y = -0.5
        while y < 28:
            h = min(r.uniform(*high), 29.5 - y)
            if 29.5 - y - h < 2.5:
                h = 29.5 - y
            out = r.uniform(1.8, 4.6) * (1.15 - 0.3 * y / 30)
            color = rocks[min(int(r.random() ** 1.6 * len(rocks)), len(rocks) - 1)]
            m.box((w + 0.5, h + 0.3, out + 1.5), (x + w / 2, y + h / 2, 0.75 - out / 2), color,
                  (r.uniform(-3, 3), r.uniform(-4, 4), r.uniform(-2.5, 2.5)), wild=wild, edges=False, bev=0.55)
            y += h
        x += w
    x = -14.0
    while x < 13.5:
        w = min(r.uniform(4, 8), 14 - x)
        deep = r.uniform(5, 7.4)
        m.box((w + 0.3, r.uniform(1.5, 2.6), deep), (x + w / 2, 29.6, 1 - deep / 2), lip, (r.uniform(-2, 2), r.uniform(-3, 3), 0), edges=False, bev=0.45)
        if drape:
            for _ in range(2):
                long = r.uniform(2, 7.5)
                px = x + r.uniform(0.12, 0.88) * w
                m.spike((px, 29.4, 1.2 - deep), (px + r.uniform(-.4, .4), 29.4 - long, 1.0 - deep), r.uniform(1, 2.1), 0.7, r.choice(drape), belly=0.15)
        x += w
    if decor:
        decor(m, r)
    return m


def step(name, seed, rim, top, accent=None, stones=17, wild=0.03):
    """One layer of a hill: radius 20 (it is scaled), 1.2 high, flat on top at y = 1.2."""
    m = Model(name, seed, jitter=0.1, ao=0.15)
    r = m.rng
    for i in range(stones):
        w = (i + r.uniform(-.12, .12)) / stones * 360
        wide = 2 * 20 * math.tan(math.pi / stones) * r.uniform(1.0, 1.12)
        deep = r.uniform(4.5, 7)
        m.box((wide, 1.5 + r.uniform(0, .12), deep), polar(w, 20.25 - deep / 2, .5), r.choice(rim), (0, -w, 0), wild=wild, edges=False, bev=.32)
        if accent and i % 4 == 0:
            m.box((wide * .5, .28, .5), polar(w + 180 / stones, 20.15, .45), accent, (0, -w - 180 / stones, 0), edges=False, bev=.08)
    m.drum(17, 1.19, (0, .6, 0), top, sides=14, bev=0)
    return m


def patch(name, seed, count=11, far=5.0, size=(2.4, 4.6), high=.42):
    """Loose plates on the ground. Painted in the colour of the ground, so here they are white."""
    m = Model(name, seed, jitter=0)
    r = m.rng
    for i in range(count):
        w, d = i * 137.5, far * math.sqrt((i + .3) / count)
        m.box((r.uniform(*size), high, r.uniform(*size) * .85), polar(w, d, high / 2 - .12 + r.uniform(-.06, .06)), "ffffff",
              (r.uniform(-1.5, 1.5), r.uniform(0, 90), r.uniform(-1.5, 1.5)), wild=.06, edges=False, bev=.14, tone=r.uniform(.78, 1.02))
    return m
