"""What the jungle and the dinosaur planet have in common: thrifty blocks, bent leaves, layered
crowns, roots and vines."""
from kit import *

_box = Model.box


def _thrifty(s, size, at=(0, 0, 0), color="808080", rot=(0, 0, 0), bev=None, top=1.0, tone=None, wild=0.0, lean=(0, 0), edges=True):
    """As in kit, but edges=False cuts only the upper edge (20 triangles), edges=None none (12)."""
    if edges:
        return _box(s, size, at, color, rot, bev, top, tone, wild, lean, edges)
    hx, hy, hz = (q / 2 for q in size)
    tx, tz = top if isinstance(top, tuple) else (top, top)
    b = min(bev if bev is not None else max(min(hx, hy, hz) * .24, .06), min(hx, hy, hz) * .7)
    off = [(s.rng.uniform(-wild, wild) * size[0], s.rng.uniform(-wild, wild) * size[2], s.rng.uniform(-wild, wild) * hy) for _ in range(4)]

    def ring(y, share, inset):
        x, z = max(hx * (1 + (tx - 1) * share) - inset, .001), max(hz * (1 + (tz - 1) * share) - inset, .001)
        return [(sx * x + lean[0] * share + off[i][0], y + off[i][2] * (share > .5), sz * z + lean[1] * share + off[i][1])
                for i, (sx, sz) in enumerate(((1, -1), (1, 1), (-1, 1), (-1, -1)))]

    rings = [ring(-hy, 0, 0), ring(hy, 1, 0)]
    if edges is not None:
        e = min(b, hy * .6)
        rings = [ring(-hy, 0, 0), ring(hy - e, 1 - e / size[1], 0), ring(hy, 1, b * .8)]
    with s.push(at, rot):
        s.loft(rings, color, tone)


Model.box = _thrifty


def frond(m, pts, wide, color, thick=.5, foot=.3):
    """Leaf that bends through the points, folded along its middle; the last point is the tip."""
    p = [V(q) for q in pts]
    rings = []
    for i, q in enumerate(p[:-1]):
        d = (p[i + 1] - (p[i - 1] if i else q)).normalized()
        side = d.cross(V((0, 1, 0)))
        side = side.normalized() if side.length > .05 else V((1, 0, 0))
        k = wide / 2 * (foot if i == 0 else 1 - .25 * (i - 1))
        n = side.cross(d) * thick / 2
        rings.append([q - side * k, q + n * 1.4, q + side * k, q - n * .6])
    m.loft(rings + [[p[-1]]], color)


def pad(m, at, r, h, low, mid, top, hang=6, turned=0, leaf=None):
    """Layer of a crown: three blocks of leaves, and single leaves that hang over the edge."""
    x, y, z = at
    for k in range(hang):
        a = turned + (k + .5) * 360 / hang
        q = lambda d, e: (polar(a, d)[0] + x, y + e, polar(a, d)[2] + z)
        frond(m, [q(r * .8, h * .1), q(r * 1.12, h * .12), q(r * 1.3, -h * .75)], r * .5, (leaf or mid) if k % 2 else low, r * .07, .8)
    m.box((r * 2, h * .62, r * 1.84), (x, y, z), low, (0, turned, 0), bev=min(r * .45, h * .3), top=.9)
    m.box((r * 1.5, h * .5, r * 1.42), (x + r * .08, y + h * .46, z), mid, (0, turned + 24, 0), edges=False, bev=h * .16, top=.86)
    if top:
        m.box((r * .86, h * .36, r * .8), (x + r * .12, y + h * .84, z - r * .05), top, (0, turned + 50, 0), edges=False, bev=h * .12, top=.8)


def root(m, angle, high, far, wide, color, near=2.0):
    """Root like a wall: steep at the trunk, flat at its end."""
    with m.push((0, 0, 0), (0, 90 - angle, 0)):
        k = far - near
        m.plate([(near, -.2), (near, high), (near + k * .45, high * .3), (near + k * .45, -.2)], wide, color=color)
        m.plate([(near + k * .3, -.2), (near + k * .3, high * .36), (far, .5), (far + .3, -.2)], wide * .8, color=color)


def vine(m, at, long, color, bloom=None, wide=.7, leaves=2, tints=("4cb043", "a6d848")):
    """Hangs down and carries pairs of leaves."""
    x, y, z = at
    m.box((wide, long, wide), (x, y - long / 2, z), color, edges=None, top=1.1)
    for k in range(leaves):
        h = y - long * (k + .7) / leaves
        for s in (-1, 1):
            frond(m, [(x, h + .5, z), (x + s * wide * 1.9, h + .7, z - .3), (x + s * wide * 3.2, h - wide * 1.6, z - .5)], wide * 1.7, tints[(k + (s > 0)) % 2], .3)
    if bloom:
        m.box((wide * 2.4, wide * 2.4, wide * 2.4), (x, y - long, z), bloom, (40, 0, 40), edges=None)
