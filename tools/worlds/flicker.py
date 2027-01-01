"""Surfaces that lie in the same plane flicker in the game. settle() lifts the smaller one a little;
call it at the end of the file of a world."""
from kit import *
import kit


def clip(poly, other):
    """Size of the area that two flat convex outlines share."""
    for i in range(len(other)):
        a, b = other[i], other[(i + 1) % len(other)]
        side = [(b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0]) for p in poly]
        out = []
        for k in range(len(poly)):
            p, q, u, v = poly[k], poly[(k + 1) % len(poly)], side[k], side[(k + 1) % len(poly)]
            if u >= 0:
                out.append(p)
            if (u >= 0) != (v >= 0):
                t = u / (u - v)
                out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
        poly = out
        if len(poly) < 3:
            return 0
    return abs(area(poly))


def settle(rounds=8):
    for m in kit.MODELS:
        points = [p for so in m.solids for p in so.v]
        size = max(max(p[i] for p in points) - min(p[i] for p in points) for i in range(3))
        lift, near = min(max(size * .003, .012), .12), size * .0008 + .004
        for _ in range(rounds):
            faces = [(n, d, so, f) for so in m.solids for f, (n, d) in zip(so.f, so.planes)]
            moved = set()
            for i, (n, d, so, f) in enumerate(faces):
                x = n.orthogonal().normalized()
                y = n.cross(x)
                flat = None
                for n2, d2, so2, f2 in faces[i + 1:]:
                    if so2 is so or n.dot(n2) < .9995 or abs(n.dot(so2.v[f2[0]]) - d) > near:
                        continue
                    if so.color == so2.color and so.color.endswith("*"):
                        continue
                    flat = flat or [(x.dot(so.v[k]), y.dot(so.v[k])) for k in f]
                    flat2 = [(x.dot(so2.v[k]), y.dot(so2.v[k])) for k in f2]
                    if area(flat) < 0:
                        flat.reverse()
                    if area(flat2) < 0:
                        flat2.reverse()
                    if clip(flat, flat2) < size * size * .00001:
                        continue
                    small, face, up = (so, f, n) if abs(area(flat)) < abs(area(flat2)) else (so2, f2, n2)
                    if (id(small), face) not in moved:
                        moved.add((id(small), face))
                        for k in face:
                            small.v[k] = small.v[k] + up * lift
            if not moved:
                break
            m.solids = [Solid(so.v, so.f, so.color, so.tone) for so in m.solids]
