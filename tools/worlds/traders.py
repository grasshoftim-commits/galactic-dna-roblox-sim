"""The two people of the lobby: the gun trader and the buyer. Broad shoulders, V-shaped back, a long
face with a square jaw, high cheekbones and a cleft chin. Every figure comes in pieces that the game
moves (body with the legs, head, arml, armr), all with y = 0 at the sole and looking along -z.
The joints are in src/client/Controllers/PlazaFx.luau."""
from kit import Model, mix


def sides():
    return (-1, 1)


def legs(m, cloth, boot, trim):
    for s in sides():
        with m.push((s * .62, 0, 0), (0, -s * 7, 0)):
            m.box((1.02, .34, 1.72), (0, .17, -.2), mix(boot, "000000", .35), bev=.08)
            m.box((.94, .5, 1.5), (0, .55, -.16), boot, bev=.12, edges=False)
            m.box((.92, .75, 1.0), (0, 1.1, .05), boot, bev=.1, edges=False)
            m.box((.98, .16, 1.06), (0, 1.5, .05), trim, bev=.05, edges=False)
            m.box((.86, .9, .96), (0, 1.95, .04), cloth, bev=.14, top=1.16)
            m.box((.6, .42, .16), (0, 2.16, -.5), mix(cloth, "000000", .25), bev=.06, edges=False)   # knee
        m.box((1.08, 1.05, 1.16), (s * .6, 2.72, 0), cloth, bev=.18, top=1.02)


def torso(m, shirt, skin, belt, buckle):
    low = mix(shirt, "000000", .22)
    m.box((2.22, .36, 1.26), (0, 3.28, 0), belt, bev=.08, edges=False)
    m.box((.56, .44, .16), (0, 3.28, -.66), buckle, bev=.05, edges=False)
    m.box((1.96, 1.1, 1.08), (0, 3.95, 0), low, bev=.16, top=(1.22, 1.08))
    for row in range(3):                                                # six-pack
        for s in sides():
            m.box((.46, .31, .18), (s * .25, 3.68 + row * .35, -.56 - row * .015), shirt, bev=.08, edges=False)
    m.box((2.5, 1.35, 1.3), (0, 5.0, .06), shirt, bev=.2, top=(1.3, 1.02))
    for s in sides():
        m.box((.5, 1.5, .95), (s * 1.16, 4.78, .2), low, (0, 0, -s * 17), bev=.18)      # lats
        m.box((1.3, .88, .44), (s * .71, 5.22, -.62), shirt, (4, s * 9, s * 4), bev=.19)    # chest
        m.box((1.15, .42, .95), (s * .78, 5.82, .1), skin, (0, 0, -s * 21), bev=.16)   # neck muscle
    m.box((1.24, .85, 1.1), (0, 6.02, .06), skin, bev=.18, top=.94)
    for s in sides():
        m.beam((s * .42, 6.25, -.48), (s * .12, 5.72, -.66), .17, color=mix(skin, "ffe0c0", .12), bev=.05)


def arm(m, s, skin, cuff, glove=None):
    m.gem((1.42, 1.34, 1.42), (s * 2.02, 5.5, .04), cuff or skin, sides=8, flat=.6)       # shoulder
    m.box((1.0, 1.15, 1.1), (s * 2.2, 4.72, 0), skin, (0, 0, s * 7), bev=.2)
    m.box((.78, .78, .42), (s * 2.16, 4.74, -.5), mix(skin, "ffe0c0", .15), (0, 0, s * 7), bev=.17)  # biceps
    m.box((.78, 1.25, .88), (s * 2.3, 3.72, -.12), skin, (10, 0, s * 2), bev=.18, top=1.24)
    m.box((.76, .24, .84), (s * 2.31, 3.16, -.2), glove or mix(skin, "000000", .3), bev=.07, edges=False)
    fist = glove or skin
    m.box((.74, .66, .86), (s * 2.32, 2.76, -.24), fist, bev=.17)
    for i in range(3):
        m.box((.16, .46, .24), (s * 2.0, 2.72, -.5 + i * .25), mix(fist, "000000", .12), bev=.06, edges=False)
    m.box((.24, .5, .26), (s * 2.02, 2.9, -.62), fist, (20, 0, 0), bev=.08, edges=False)


def ring(y, front, zf, side, zs, back, zb):
    """Cross-section of a face: half widths and depths of its front, its widest place and its back."""
    return [(front, y, zf), (side, y, zs), (back, y, zb), (-back, y, zb), (-side, y, zs), (-front, y, zf)]


def head(m, skin, hair, stubble, iris, smirk=1):
    """Long and square: the corners of the jaw are wider than the skull and the chin sticks out."""
    shade, light = mix(skin, "3a1c10", .3), mix(skin, "ffe8cc", .22)
    beard = mix(skin, hair, .42) if stubble else skin
    groove = mix(beard, "2a120a", .45)
    # jaw in one piece: square chin, straight edge up to the corner below the ear
    m.loft([ring(6.04, .4, -1.0, .5, -.76, .46, -.1), ring(6.16, .47, -1.1, .66, -.66, .66, .3),
            ring(6.62, .47, -1.04, .97, -.02, .84, .66), ring(6.88, .45, -.9, .96, -.04, .84, .7),
            ring(7.02, .44, -.84, .84, -.2, .8, .7)], beard)
    # hollow cheeks up to the cheekbones, then the skull
    m.loft([ring(6.98, .43, -.82, .82, -.22, .78, .7), ring(7.34, .46, -.8, .9, -.3, .8, .8)], mix(skin, shade, .35))
    m.loft([ring(7.3, .5, -.84, .98, -.36, .8, .8), ring(7.52, .52, -.8, .96, -.34, .82, .86),
            ring(7.64, .5, -.68, .84, -.34, .82, .88)], light)
    m.loft([ring(7.6, .52, -.66, .82, -.36, .8, .9), ring(8.5, .56, -.74, .83, -.36, .8, .95),
            ring(8.72, .46, -.56, .7, -.3, .66, .8)], skin)
    m.box((.07, .3, .1), (0, 6.3, -1.07), groove, bev=.01, edges=False)           # cleft chin
    m.box((1.34, .26, .3), (0, 7.99, -.72), skin, bev=.1, edges=False)               # ridge of the brows
    for s in sides():
        m.box((.15, .44, .34), (s * .9, 7.62, .14), light, (0, s * 12, 0), bev=.06, edges=False)   # ear
        m.box((.14, .8, .3), (s * .82, 7.62, -.16), hair, bev=.04, edges=False)      # sideburn
        m.box((.42, .15, .1), (s * .36, 7.72, -.68), "f4f4f0", bev=.03, edges=False)  # narrow eye
        m.box((.17, .155, .08), (s * .33, 7.72, -.72), iris, bev=.02, edges=False)
        m.box((.08, .09, .05), (s * .33, 7.72, -.755), "101014", bev=.01, edges=False)
        m.box((.5, .08, .16), (s * .37, 7.82, -.71), shade, (0, 0, s * 5), bev=.02, edges=False)
        m.box((.6, .17, .2), (s * .41, 7.94, -.82), hair, (0, -s * 9, s * 11), bev=.05, edges=False)
    m.loft([ring(7.2, .13, -1.06, .21, -.9, .18, -.7), ring(7.34, .12, -1.1, .19, -.9, .17, -.7),
            ring(7.95, .08, -.84, .12, -.76, .12, -.6)], light)                      # straight nose
    lip = mix(skin, "7a2c24", .5)
    m.box((.66, .06, .1), (0, 6.92, -.87), "4a1c18", (0, 0, smirk * 4), bev=.02, edges=False)
    m.box((.17, .06, .1), (smirk * .385, 6.97, -.84), "4a1c18", (0, 0, smirk * 36), bev=.02, edges=False)
    m.box((.46, .11, .12), (0, 6.82, -.91), lip, bev=.04, edges=False)


def slick(m, hair):
    """Swept back, short at the sides."""
    light, short = mix(hair, "ffffff", .1), mix(hair, "000000", .15)
    for s in sides():
        m.box((.14, .74, 1.2), (s * .83, 8.22, .32), short, bev=.05, edges=False)
    m.box((1.62, 1.3, .2), (0, 8.0, .94), short, bev=.07, edges=False)
    for i in range(4):
        x = (i - 1.5) * .44
        c = light if i % 2 else hair
        m.solid([(x - .24, 8.5, -.78), (x + .24, 8.5, -.78), (x + .24, 9.02, -.72), (x - .24, 9.02, -.72),
                 (x * .95 - .23, 8.3, 1.06), (x * .95 + .23, 8.3, 1.06), (x * .95 + .23, 8.82, 1.0), (x * .95 - .23, 8.82, 1.0),
                 (x + .2, 9.2 - abs(x) * .16, -.2), (x - .2, 9.2 - abs(x) * .16, -.2)],
                [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (0, 3, 9, 7, 4), (1, 5, 6, 8, 2), (3, 2, 8, 9), (9, 8, 6, 7)], c)


def quiff(m, hair):
    """High in front, parted at the side."""
    light, short = mix(hair, "ffffff", .18), mix(hair, "000000", .22)
    for s in sides():
        m.box((.14, .66, 1.2), (s * .83, 8.24, .32), short, bev=.05, edges=False)
    m.box((1.62, 1.3, .2), (0, 8.0, .94), short, bev=.07, edges=False)
    for i in range(4):
        x, up = (i - 1.5) * .44, .12 * i
        c = light if i % 2 else hair
        m.solid([(x - .24, 8.5, -.76), (x + .24, 8.5, -.76), (x + .24, 9.08 + up, -1.0), (x - .24, 9.02 + up, -1.0),
                 (x * .95 - .23, 8.3, 1.06), (x * .95 + .23, 8.3, 1.06), (x * .95 + .23, 8.8, 1.0), (x * .95 - .23, 8.8, 1.0),
                 (x + .22, 9.32 + up, -.5), (x - .22, 9.26 + up, -.5)],
                [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (0, 3, 9, 7, 4), (1, 5, 6, 8, 2), (3, 2, 8, 9), (9, 8, 6, 7)], c)


def gun_trader(part):
    skin, hair, black = "dc9a6c", "2c1c16", "2b2f3c"
    m = part("body")
    legs(m, "5c6442", "33302e", "e0813c")
    for s in sides():
        m.box((.3, .62, .7), (s * 1.18, 2.66, 0), "4a5136", bev=.08)
    torso(m, black, skin, "4a3222", "f2b93e")
    # cartridge belt across the chest
    a, b = (-1.25, 5.95, -.62), (1.02, 3.62, -.78)
    m.beam(a, b, .44, .14, "5a3c28", bev=.05)
    for i in range(8):
        k = (i + .6) / 8.2
        at = [a[j] + (b[j] - a[j]) * k for j in range(3)]
        at[2] -= .13 + .1 * (1 - abs(k - .4))
        m.beam((at[0] - .17, at[1] - .17, at[2]), (at[0] + .17, at[1] + .17, at[2]), .16, color="f2b93e", bev=.04, edges=False)
    for s, name in ((-1, "arml"), (1, "armr")):
        arm(part(name), s, skin, None, "3a3634")
    m = part("head")
    head(m, skin, hair, True, "3f7fc0")
    slick(m, hair)


def buyer(part):
    skin, hair, suit = "eab48a", "d9a441", "7a45cc"
    m = part("body")
    legs(m, "2e2a4a", "4a2c20", "f2b93e")
    torso(m, suit, skin, "2a2440", "f2b93e")
    for s in sides():                                                   # open collar and gold chain
        m.box((.42, .8, .16), (s * .5, 5.82, -.62), "9a68e6", (0, 0, s * 32), bev=.06)
        for i in range(3):
            m.box((.2, .2, .14), (s * (.5 - i * .17), 5.62 - i * .17, -.84 - i * .02), "f2b93e", (0, 0, 45), bev=.05, edges=False)
    m.drum(.26, .14, (0, 5.0, -.92), "f2b93e", (90, 0, 0), sides=8)
    for s, name in ((-1, "arml"), (1, "armr")):
        m = part(name)
        arm(m, s, skin, suit)
        m.box((1.0, .42, 1.1), (s * 2.16, 4.98, 0), "9a68e6", (0, 0, s * 7), bev=.1)  # rolled sleeve
    m.drum(.3, .14, (2.72, 3.16, -.2), "f2b93e", (0, 0, 90), sides=8)    # watch
    m = part("head")
    head(m, skin, hair, False, "3c9a5c", -1)
    quiff(m, hair)


def add():
    for seed, name, draw in ((120, "trader", gun_trader), (130, "buyer", buyer)):
        draw(lambda piece: Model("lobby_%s_%s" % (name, piece), seed, ground=False, jitter=.03, reach=1.6))
