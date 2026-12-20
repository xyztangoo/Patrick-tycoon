# BRAINROT TYCOON - character kit for Blender 5.x.
# Characters are built from smooth primitives, UV-mapped onto one shared colour palette
# texture (8x8 cells), joined into a single mesh with ONE material (M_Body) and exported as FBX.
# Units: 1 Blender metre = 100 UE cm. Characters are authored ~1.0 m tall, feet at Z=0,
# facing -Y (Blender front view). Verse scales them per rarity.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

ROOT = r"D:\AI\Ai projekty\brainrot tycoon"
OUT_DIR = os.path.join(ROOT, "assets", "characters", "fbx")
PALETTE_PNG = os.path.join(ROOT, "assets", "characters", "T_BR_Palette.png")
GRID = 8          # 8x8 colours
CELL = 32         # px per cell -> 256 px texture

# Fixed, append-only palette (index = cell). Names are used by the character scripts.
PALETTE = [
    ("white", (0.96, 0.96, 0.94)), ("black", (0.04, 0.04, 0.05)), ("eye_white", (1.0, 1.0, 1.0)), ("pupil", (0.02, 0.02, 0.03)),
    ("grey", (0.55, 0.56, 0.6)), ("dark_grey", (0.22, 0.23, 0.26)), ("silver", (0.78, 0.8, 0.84)), ("charcoal", (0.12, 0.12, 0.14)),
    ("skin", (0.98, 0.78, 0.62)), ("skin_dark", (0.66, 0.44, 0.3)), ("pink", (1.0, 0.62, 0.72)), ("hot_pink", (1.0, 0.3, 0.6)),
    ("red", (0.9, 0.12, 0.12)), ("dark_red", (0.55, 0.06, 0.08)), ("orange", (1.0, 0.5, 0.08)), ("peach", (1.0, 0.72, 0.5)),
    ("yellow", (1.0, 0.86, 0.15)), ("gold", (1.0, 0.72, 0.12)), ("cream", (1.0, 0.94, 0.78)), ("banana", (1.0, 0.92, 0.35)),
    ("lime", (0.6, 0.92, 0.2)), ("green", (0.18, 0.72, 0.25)), ("dark_green", (0.08, 0.4, 0.14)), ("cabbage", (0.55, 0.85, 0.4)),
    ("mint", (0.6, 1.0, 0.82)), ("teal", (0.1, 0.65, 0.62)), ("sky", (0.45, 0.78, 1.0)), ("blue", (0.15, 0.42, 0.95)),
    ("navy", (0.06, 0.12, 0.38)), ("purple", (0.55, 0.25, 0.9)), ("lavender", (0.78, 0.66, 1.0)), ("magenta", (0.85, 0.15, 0.75)),
    ("brown", (0.45, 0.27, 0.14)), ("dark_brown", (0.25, 0.14, 0.07)), ("wood", (0.72, 0.5, 0.28)), ("tan", (0.84, 0.68, 0.46)),
    ("coffee", (0.36, 0.2, 0.1)), ("foam", (0.96, 0.88, 0.74)), ("hare", (0.62, 0.44, 0.28)), ("hare_dark", (0.3, 0.2, 0.13)),
    ("croc", (0.32, 0.55, 0.22)), ("croc_belly", (0.82, 0.86, 0.55)), ("shark", (0.42, 0.6, 0.78)), ("shark_belly", (0.92, 0.95, 1.0)),
    ("cactus", (0.3, 0.62, 0.3)), ("elephant", (0.6, 0.62, 0.66)), ("frog", (0.4, 0.75, 0.25)), ("tire", (0.1, 0.1, 0.11)),
    ("sand", (0.95, 0.82, 0.55)), ("ice", (0.75, 0.92, 1.0)), ("snow", (0.97, 0.99, 1.0)), ("coconut", (0.42, 0.28, 0.16)),
    ("watermelon", (0.95, 0.3, 0.38)), ("melon_rind", (0.2, 0.55, 0.2)), ("pizza", (0.98, 0.78, 0.35)), ("pepperoni", (0.75, 0.15, 0.1)),
    ("cyan", (0.2, 0.9, 1.0)), ("coral", (1.0, 0.45, 0.4)), ("olive", (0.45, 0.5, 0.15)), ("rust", (0.66, 0.3, 0.12)),
    ("chocolate", (0.32, 0.17, 0.09)), ("blush", (1.0, 0.5, 0.55)), ("steel", (0.5, 0.55, 0.62)), ("night", (0.1, 0.08, 0.2)),
]
PAL_INDEX = {n: i for i, (n, _) in enumerate(PALETTE)}


def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def ensure_palette():
    """Write the palette PNG (sRGB values) and return the Blender image."""
    size = GRID * CELL
    img = bpy.data.images.get("T_BR_Palette")
    if img is None:
        img = bpy.data.images.new("T_BR_Palette", size, size, alpha=False)
    px = [0.0] * (size * size * 4)
    for i, (_, col) in enumerate(PALETTE):
        cx, cy = i % GRID, i // GRID
        for y in range(cy * CELL, (cy + 1) * CELL):
            row = (size - 1 - y)  # cell 0 at the top-left of the image
            for x in range(cx * CELL, (cx + 1) * CELL):
                o = (row * size + x) * 4
                px[o:o + 4] = [col[0], col[1], col[2], 1.0]
    img.pixels[:] = px
    os.makedirs(os.path.dirname(PALETTE_PNG), exist_ok=True)
    img.filepath_raw = PALETTE_PNG
    img.file_format = "PNG"
    img.save()
    return img


def cell_uv(name):
    i = PAL_INDEX[name]
    cx, cy = i % GRID, i // GRID
    u = (cx + 0.5) / GRID
    v = 1.0 - (cy + 0.5) / GRID
    return u, v


def body_material():
    mat = bpy.data.materials.get("M_Body")
    if mat is None:
        mat = bpy.data.materials.new("M_Body")
        mat.use_nodes = True
        nt = mat.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = ensure_palette()
        tex.interpolation = "Closest"
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        bsdf.inputs["Roughness"].default_value = 0.55
    return mat


# ---------------- scene helpers ----------------

def clear_scene():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for m in list(bpy.data.meshes):
        if m.users == 0:
            bpy.data.meshes.remove(m)


def _finish(obj, color, smooth=True):
    me = obj.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    u, v = cell_uv(color)
    for loop_uv in me.uv_layers.active.data:
        loop_uv.uv = (u, v)
    for p in me.polygons:
        p.use_smooth = smooth
    obj["bt_part"] = 1
    return obj


def _link(obj):
    bpy.context.scene.collection.objects.link(obj)
    return obj


def _mesh_from_bm(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    return _link(bpy.data.objects.new(name, me))


def ball(loc, size, color, rot=(0, 0, 0), seg=18, rings=11, smooth=True):
    """Ellipsoid. size = radius or (rx, ry, rz)."""
    if isinstance(size, (int, float)):
        size = (size, size, size)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0, calc_uvs=True)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    obj = _mesh_from_bm("ball", bm)
    obj.rotation_euler = [math.radians(a) for a in rot]
    obj.location = loc
    return _finish(obj, color, smooth)


def box(loc, size, color, rot=(0, 0, 0), bevel=0.0, smooth=False):
    """Box with half-extents size=(hx,hy,hz); optional rounded bevel."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0, calc_uvs=True)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.verts) + list(bm.edges), offset=bevel, segments=3, affect="EDGES")
    obj = _mesh_from_bm("box", bm)
    obj.rotation_euler = [math.radians(a) for a in rot]
    obj.location = loc
    return _finish(obj, color, smooth or bevel > 0)


def cyl(loc, radius, depth, color, rot=(0, 0, 0), seg=20, r2=None, cap=True, smooth=True):
    """Cylinder/cone along local Z, centred on loc. r2 = top radius (cone)."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=cap, cap_tris=False, segments=seg,
                          radius1=radius, radius2=radius if r2 is None else r2, depth=depth, calc_uvs=True)
    obj = _mesh_from_bm("cyl", bm)
    obj.rotation_euler = [math.radians(a) for a in rot]
    obj.location = loc
    _finish(obj, color, smooth)
    # flat caps look better without smoothing artefacts: mark cap faces flat
    for p in obj.data.polygons:
        if abs(p.normal.z) > 0.9:
            p.use_smooth = False
    return obj


def torus(loc, major, minor, color, rot=(0, 0, 0), seg=28, mseg=12):
    bm = bmesh.new()
    for i in range(seg):
        a = 2 * math.pi * i / seg
        for j in range(mseg):
            b = 2 * math.pi * j / mseg
            r = major + minor * math.cos(b)
            bm.verts.new((r * math.cos(a), r * math.sin(a), minor * math.sin(b)))
    bm.verts.ensure_lookup_table()
    for i in range(seg):
        for j in range(mseg):
            a = i * mseg + j
            b = ((i + 1) % seg) * mseg + j
            c = ((i + 1) % seg) * mseg + (j + 1) % mseg
            d = i * mseg + (j + 1) % mseg
            bm.faces.new((bm.verts[a], bm.verts[b], bm.verts[c], bm.verts[d]))
    obj = _mesh_from_bm("torus", bm)
    obj.rotation_euler = [math.radians(a) for a in rot]
    obj.location = loc
    return _finish(obj, color)


def limb(p0, p1, r0, color, r1=None, seg=12, ends=True):
    """Tapered tube from p0 to p1 with rounded ends (arms, legs, tails)."""
    p0, p1 = Vector(p0), Vector(p1)
    r1 = r0 if r1 is None else r1
    d = p1 - p0
    o = cyl((0, 0, 0), r0, d.length, color, seg=seg, r2=r1, cap=False)
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    o.location = (p0 + p1) / 2
    parts = [o]
    if ends:
        parts.append(ball(p0, r0, color, seg=seg, rings=8))
        parts.append(ball(p1, r1, color, seg=seg, rings=8))
    return parts


def eye(loc, r, look=(0, -1, 0), pupil=0.55, color_white="eye_white", color_pupil="pupil", shine=True):
    """Big glossy cartoon eye: white ball, pupil on the surface toward 'look', highlight dot."""
    loc, look = Vector(loc), Vector(look).normalized()
    parts = [ball(loc, r, color_white, seg=16, rings=10)]
    pr = r * pupil
    parts.append(ball(loc + look * (r - pr * 0.35), (pr, pr, pr), color_pupil, seg=12, rings=8))
    if shine:
        hl = loc + look * (r * 0.98) + Vector((r * 0.25, 0, r * 0.3))
        parts.append(ball(hl, r * 0.16, "eye_white", seg=8, rings=5))
    return parts


def mirror_x(fn, *args, **kw):
    """Call a part builder for +x and the mirrored -x location (first arg must be loc or p0)."""
    out = []
    for s in (1, -1):
        a = list(args)
        a[0] = (a[0][0] * s, a[0][1], a[0][2])
        if fn is limb:
            a[1] = (a[1][0] * s, a[1][1], a[1][2])
        if fn is eye and len(a) > 2:
            a[2] = (a[2][0] * s, a[2][1], a[2][2])
        if "rot" in kw and fn is not eye:
            kw = dict(kw, rot=(kw["rot"][0], -kw["rot"][1] if s < 0 else kw["rot"][1], -kw["rot"][2] if s < 0 else kw["rot"][2]))
        r = fn(*a, **kw)
        out += r if isinstance(r, list) else [r]
    return out


# ---------------- build / export ----------------

def finalize(key, target_height=1.0):
    """Join all parts into SM_BR_<key>, origin bottom-centre, scale to target height, one material."""
    parts = [o for o in bpy.context.scene.objects if o.get("bt_part")]
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = obj.data.name = "SM_BR_" + key
    # bottom-centre origin + normalised height
    vs = [v.co for v in obj.data.vertices]
    minz, maxz = min(v.z for v in vs), max(v.z for v in vs)
    cx = (min(v.x for v in vs) + max(v.x for v in vs)) / 2
    cy = (min(v.y for v in vs) + max(v.y for v in vs)) / 2
    s = target_height / (maxz - minz)
    for v in obj.data.vertices:
        v.co = Vector(((v.co.x - cx) * s, (v.co.y - cy) * s, (v.co.z - minz) * s))
    obj.location = (0, 0, 0)
    obj.data.materials.clear()
    obj.data.materials.append(body_material())
    del obj["bt_part"]
    tris = sum(len(p.vertices) - 2 for p in obj.data.polygons)
    return obj, tris


def export_fbx(obj):
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, obj.name + ".fbx")
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, object_types={"MESH"},
                             apply_unit_scale=True, apply_scale_options="FBX_SCALE_UNITS",
                             axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE",
                             use_mesh_modifiers=True, path_mode="COPY", embed_textures=False,
                             bake_space_transform=False)
    return path


def preview_setup(dist=2.0, height=0.55, yaw=-28):
    """Material preview close-up from the front 3/4 (character faces -Y)."""
    from mathutils import Euler
    bpy.ops.object.select_all(action="DESELECT")
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            sp = area.spaces[0]
            sp.shading.type = "MATERIAL"
            sp.overlay.show_floor = True
            sp.overlay.show_axis_x = sp.overlay.show_axis_y = False
            r3 = sp.region_3d
            r3.view_perspective = "PERSP"
            r3.view_location = (0, 0, height)
            r3.view_distance = dist
            r3.view_rotation = Euler((math.radians(80), 0, math.radians(yaw)), "XYZ").to_quaternion()


def lineup(builders, keys, spacing=0.75, export=False):
    """Build several characters next to each other (for review); optionally export each FBX."""
    clear_scene()
    report = []
    n = len(keys)
    for i, key in enumerate(keys):
        builders[key]()
        obj, tris = finalize(key, 1.0)
        if export:
            export_fbx(obj)
        obj.location.x = (i - (n - 1) / 2) * spacing
        report.append((key, tris))
    return report
