"""blender -b --factory-startup --python build.py -- <world> [check|sheet <out.png> [names...]|emit]"""
import importlib, math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True
import bpy
import kit

BUDGET, MOST, LIMIT = 26000, 5000, 180000
LOBBY = 36500                       # six labs, seven towers, the plaza with its two traders and the island
SHOW = 56000                        # of these only the things of one planet are built at a time


def sheet(models, path):
    """Renders all models side by side, as they look in the game."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    columns = math.ceil(math.sqrt(len(models) * 1.5)) if len(models) > 1 else 1
    rows = math.ceil(len(models) / columns)
    mats = {}

    def material(glow):
        if glow in mats:
            return mats[glow]
        m = bpy.data.materials.new("m")
        m.use_nodes = True
        t = m.node_tree
        t.nodes.clear()
        out = t.nodes.new("ShaderNodeOutputMaterial")
        col = t.nodes.new("ShaderNodeVertexColor")
        col.layer_name = "c"
        if glow:
            sh = t.nodes.new("ShaderNodeEmission")
            sh.inputs["Strength"].default_value = 1.6
            t.links.new(col.outputs[0], sh.inputs[0])
        else:
            sh = t.nodes.new("ShaderNodeBsdfDiffuse")
            t.links.new(col.outputs[0], sh.inputs[0])
        t.links.new(sh.outputs[0], out.inputs[0])
        mats[glow] = m
        return m

    lin = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    for i, m in enumerate(models):
        size = m.high - m.low
        scale = 9 / max(size.length * 0.62, 0.1)
        mid = (m.low + m.high) / 2
        cx, cy = (i % columns) * 10, (i // columns) * 10
        for glow in (False, True):
            verts, faces, cols = [], [], []
            for pts, own, color, _ in m.faces:
                if color.endswith("*") != glow:
                    continue
                o = len(verts)
                for p, shade in zip(pts, own):
                    q = (p - mid) * scale
                    a = math.radians(32)
                    x, z = q.x * math.cos(a) - q.z * math.sin(a), q.x * math.sin(a) + q.z * math.cos(a)
                    b = math.radians(24)
                    up, far = q.y * math.cos(b) + z * math.sin(b), z * math.cos(b) - q.y * math.sin(b)
                    verts.append((cx - x, far, up - cy))
                    k = 0.3 + shade * 0.025
                    cols.append([lin(min(1, int(color[j:j + 2], 16) / 255 * k)) for j in (0, 2, 4)] + [1])
                faces.append(tuple(range(o, o + len(pts))))
            if not faces:
                continue
            me = bpy.data.meshes.new(m.name)
            me.from_pydata(verts, [], faces)
            layer = me.color_attributes.new("c", "FLOAT_COLOR", "POINT")
            layer.data.foreach_set("color", [c for q in cols for c in q])
            me.materials.append(material(glow))
            scene.collection.objects.link(bpy.data.objects.new(m.name, me))
        txt = bpy.data.curves.new("t", "FONT")
        txt.body = "%s %d" % (m.name, m.triangles)
        txt.size = 0.62
        txt.align_x = "CENTER"
        ob = bpy.data.objects.new("t", txt)
        ob.location = (cx, -12, -cy - 4.85)
        ob.rotation_euler = (math.pi / 2, 0, 0)
        txt.materials.append(bpy.data.materials.new("w"))
        scene.collection.objects.link(ob)
    sun = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN"))
    sun.data.energy = 2.6
    sun.rotation_euler = (math.radians(48), math.radians(-18), math.radians(-28))
    scene.collection.objects.link(sun)
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.36, 0.42, 0.55, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 1.1
    scene.world = world
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
    cam.data.type = "ORTHO"
    wide, high = columns * 10, rows * 10
    cam.data.ortho_scale = max(wide, high)
    cam.location = ((columns - 1) * 5, -60, -(rows - 1) * 5)
    cam.rotation_euler = (math.pi / 2, 0, 0)
    scene.collection.objects.link(cam)
    scene.camera = cam
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 12
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 2
    scene.render.threads_mode = "FIXED"
    scene.render.threads = 3
    scene.view_settings.view_transform = "Standard"
    k = min(300, 1800 / columns) if len(models) > 1 else 1000
    scene.render.resolution_x, scene.render.resolution_y = int(columns * k), int(rows * k)
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def write(name, lines):
    path = os.path.join(HERE, "..", "..", "src", "shared", "WorldPlates", name)
    with open(path, "w", newline="\n") as out:
        out.write("--!strict\n-- Made by tools/worlds, do not edit.\n-- stylua: ignore\nreturn {\n" + "".join(lines) + "} :: { [string]: string }\n")
    print("wrote", name, sum(map(len, lines)) // 1000, "KB")


def emit(world, models):
    """Writes the finished shapes into src/shared/WorldPlates."""
    folder = os.path.join(HERE, "..", "..", "src", "shared", "WorldPlates")
    os.makedirs(folder, exist_ok=True)
    for old in os.listdir(folder):
        if not old.endswith("_ground.luau") and (old.startswith(world + "_") or old == world + ".luau"):
            os.remove(os.path.join(folder, old))
    files, size = [[]], 0
    for m in models:
        line = '\t%s = "%s",\n' % (m.name, m.pack())
        if size + len(line) > LIMIT and files[-1]:
            files.append([])
            size = 0
        files[-1].append(line)
        size += len(line)
    for i, lines in enumerate(files):
        write("%s_%d.luau" % (world, i + 1), lines)


args = sys.argv[sys.argv.index("--") + 1:]
world, job = args[0], args[1] if len(args) > 1 else "check"
ground = job.startswith("ground")       # ground | groundsheet <out.png>, see ground.py
if ground:
    import ground as slabs
    slabs.build(world)
    BUDGET = 4200
else:
    importlib.import_module(world)
    BUDGET = {"lobby": LOBBY, "show": SHOW}.get(world, BUDGET)
chosen = args[3:] if job.endswith("sheet") else []
models = [m for m in kit.MODELS if not chosen or m.name in chosen]
total = 0
for m in models:
    m.finish()
    total += m.triangles
    size = m.high - m.low
    print("%-26s %5d triangles  size %.1f %.1f %.1f  low %.1f %.1f %.1f%s" % (m.name, m.triangles, *size, *m.low, "  TOO MANY" if m.triangles > MOST else ""))
    assert m.name.startswith(world + "_"), m.name + " must begin with the world"
print("TOTAL %d of %d%s" % (total, BUDGET, "  TOO MANY" if total > BUDGET else ""))
if job.endswith("sheet"):
    if ground:
        models = [slabs.together(models)]
    sheet(models, os.path.abspath(args[2]))
elif job == "ground":
    write("%s_ground.luau" % world, ["\t%s = \"%s\",\n" % (m.name, m.pack()) for m in models])
elif job == "emit":
    emit(world, models)
