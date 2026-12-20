# BRAINROT TYCOON - world art kit for Blender 5.x (stage 11).
# Reuses the character primitives (bt_kit) but with a separate 8x8 WORLD palette texture
# (T_BT_WorldPalette) and extra material slots for animated / emissive surfaces.
# All positions in this file are given in UE centimetres, plot/hub-local (X forward, Y right, Z up);
# helpers convert to Blender (UE = (Bx, -By, Bz) * 100, verified with an axis test import).
import bpy, bmesh, math, os, random
from mathutils import Vector
import bt_kit as K

ROOT = K.ROOT
OUT_DIR = os.path.join(ROOT, "assets", "world", "fbx")
WORLD_PNG = os.path.join(ROOT, "assets", "world", "T_BT_WorldPalette.png")

# Fixed, append-only world palette (index = cell, 8 per row).
WPALETTE = [
    ("grass_a", (0.27, 0.60, 0.18)), ("grass_b", (0.34, 0.68, 0.22)), ("grass_c", (0.22, 0.52, 0.15)), ("grass_dark", (0.13, 0.38, 0.12)),
    ("leaf", (0.18, 0.52, 0.15)), ("leaf_light", (0.36, 0.66, 0.2)), ("leaf_dark", (0.09, 0.32, 0.11)), ("pine", (0.10, 0.36, 0.22)),
    ("dirt", (0.52, 0.34, 0.20)), ("dirt_dark", (0.36, 0.22, 0.13)), ("clay", (0.70, 0.45, 0.28)), ("rock", (0.56, 0.55, 0.58)),
    ("rock_light", (0.6, 0.59, 0.6)), ("rock_dark", (0.38, 0.37, 0.42)), ("rock_warm", (0.60, 0.52, 0.46)), ("pebble", (0.66, 0.63, 0.58)),
    ("wood", (0.74, 0.50, 0.28)), ("wood_light", (0.86, 0.66, 0.42)), ("wood_dark", (0.46, 0.28, 0.15)), ("plank", (0.80, 0.58, 0.34)),
    ("bark", (0.40, 0.26, 0.16)), ("rope", (0.86, 0.76, 0.52)), ("white_paint", (0.88, 0.86, 0.82)), ("red_paint", (0.88, 0.20, 0.18)),
    ("stone_tile", (0.72, 0.69, 0.64)), ("stone_tile2", (0.6, 0.57, 0.53)), ("marble", (0.86, 0.84, 0.8)), ("gold", (1.0, 0.76, 0.18)),
    ("gold_dark", (0.80, 0.52, 0.10)), ("metal", (0.62, 0.66, 0.72)), ("metal_dark", (0.30, 0.32, 0.38)), ("black", (0.06, 0.06, 0.08)),
    ("sand", (0.9, 0.75, 0.47)), ("sand_dark", (0.8, 0.63, 0.37)), ("sand_wet", (0.80, 0.66, 0.44)), ("palm_trunk", (0.62, 0.46, 0.28)),
    ("shell_pink", (1.0, 0.78, 0.76)), ("water", (0.30, 0.70, 0.95)), ("water_light", (0.60, 0.88, 1.0)), ("coral", (1.0, 0.50, 0.42)),
    ("snow", (0.86, 0.9, 0.96)), ("snow_shade", (0.7, 0.78, 0.9)), ("ice", (0.70, 0.88, 1.0)), ("ice_dark", (0.48, 0.70, 0.92)),
    ("frost_rock", (0.62, 0.66, 0.74)), ("pine_snow", (0.16, 0.40, 0.30)), ("hare", (0.62, 0.44, 0.28)), ("cream", (1.0, 0.94, 0.78)),
    ("flower_red", (0.95, 0.22, 0.25)), ("flower_yellow", (1.0, 0.85, 0.20)), ("flower_pink", (1.0, 0.55, 0.75)), ("flower_blue", (0.35, 0.55, 1.0)),
    ("flower_white", (1.0, 1.0, 1.0)), ("flower_purple", (0.65, 0.40, 0.95)), ("flower_orange", (1.0, 0.55, 0.15)), ("cabbage", (0.55, 0.85, 0.40)),
    ("cabbage_dark", (0.30, 0.62, 0.28)), ("cloud", (1.0, 1.0, 1.0)), ("cloud_shade", (0.86, 0.90, 0.97)), ("belt_dark", (0.18, 0.19, 0.23)),
    ("rubber", (0.12, 0.12, 0.14)), ("sky_blue", (0.45, 0.75, 1.0)), ("purple", (0.55, 0.30, 0.90)), ("pink", (1.0, 0.60, 0.78)),
]
WINDEX = {n: i for i, (n, _) in enumerate(WPALETTE)}

# Material slots (slot name in UE = Blender material name). Parts carry obj["slot"].
SLOTS = ["M_World", "M_Belt", "M_Portal", "M_GlowA", "M_GlowB", "M_GlowC", "M_Water"]


def use_world_palette():
    """bt_kit primitives look colours up in K.PAL_INDEX: point it at the world palette."""
    K.PAL_INDEX = WINDEX


def write_world_palette():
    size = K.GRID * K.CELL
    img = bpy.data.images.get("T_BT_WorldPalette") or bpy.data.images.new("T_BT_WorldPalette", size, size, alpha=False)
    px = [0.0] * (size * size * 4)
    for i, (_, col) in enumerate(WPALETTE):
        cx, cy = i % K.GRID, i // K.GRID
        for y in range(cy * K.CELL, (cy + 1) * K.CELL):
            row = size - 1 - y
            for x in range(cx * K.CELL, (cx + 1) * K.CELL):
                o = (row * size + x) * 4
                px[o:o + 4] = [col[0], col[1], col[2], 1.0]
    img.pixels[:] = px
    os.makedirs(os.path.dirname(WORLD_PNG), exist_ok=True)
    img.filepath_raw = WORLD_PNG
    img.file_format = "PNG"
    img.save()
    return img


def slot_material(name):
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name)
        mat.use_nodes = True
        nt = mat.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        if name == "M_World":
            tex = nt.nodes.new("ShaderNodeTexImage")
            tex.image = write_world_palette()
            tex.interpolation = "Closest"
            nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
            bsdf.inputs["Roughness"].default_value = 0.6
        else:
            preview = {"M_Belt": (0.2, 0.2, 0.25, 1), "M_Portal": (0.7, 0.3, 1.0, 1), "M_GlowA": (0.3, 0.7, 1.0, 1),
                       "M_GlowB": (1.0, 0.85, 0.4, 1), "M_GlowC": (0.8, 0.4, 1.0, 1), "M_Water": (0.35, 0.75, 1.0, 1)}[name]
            bsdf.inputs["Base Color"].default_value = preview
            if name.startswith("M_Glow") or name == "M_Portal":
                bsdf.inputs["Emission Color"].default_value = preview
                bsdf.inputs["Emission Strength"].default_value = 2.0
    return mat


# ---------------- coordinate helpers (UE cm -> Blender m) ----------------

def V(x, y, z):
    return (x / 100.0, -y / 100.0, z / 100.0)


def R(rot):
    """UE-style (roll, pitch, yaw) degrees -> Blender euler degrees for the mirrored Y axis."""
    return (-rot[0], rot[1], -rot[2])


def _tag(objs, slot):
    if not isinstance(objs, list):
        objs = [objs]
    for o in objs:
        o["slot"] = slot
    return objs


def box(c, half, color, rot=(0, 0, 0), bevel=0.0, slot="M_World"):
    return _tag(K.box(V(*c), (half[0] / 100, half[1] / 100, half[2] / 100), color, rot=R(rot), bevel=bevel / 100), slot)


def ball(c, size, color, rot=(0, 0, 0), seg=14, rings=8, slot="M_World", smooth=True):
    if isinstance(size, (int, float)):
        size = (size, size, size)
    return _tag(K.ball(V(*c), (size[0] / 100, size[1] / 100, size[2] / 100), color, rot=R(rot), seg=seg, rings=rings, smooth=smooth), slot)


def cyl(c, radius, depth, color, rot=(0, 0, 0), seg=20, r2=None, cap=True, slot="M_World", smooth=True):
    return _tag(K.cyl(V(*c), radius / 100, depth / 100, color, rot=R(rot), seg=seg, r2=None if r2 is None else r2 / 100, cap=cap, smooth=smooth), slot)


def torus(c, major, minor, color, rot=(0, 0, 0), seg=28, mseg=10, slot="M_World"):
    return _tag(K.torus(V(*c), major / 100, minor / 100, color, rot=R(rot), seg=seg, mseg=mseg), slot)


def limb(p0, p1, r0, color, r1=None, seg=10, ends=True, slot="M_World"):
    return _tag(K.limb(V(*p0), V(*p1), r0 / 100, color, r1=None if r1 is None else r1 / 100, seg=seg, ends=ends), slot)


def set_face_colors(obj, color_of_face):
    """Recolour faces: color_of_face(poly) -> palette name (or None to keep)."""
    me = obj.data
    uvl = me.uv_layers.active.data
    for p in me.polygons:
        name = color_of_face(p)
        if name is None:
            continue
        u, v = K.cell_uv(name)
        for li in p.loop_indices:
            uvl[li].uv = (u, v)


def planar_uv(obj, axis_u, axis_v, u0, u_len, v0, v_len):
    """Real 0..1 UVs for animated slots: axis_* in 'x'/'y'/'z' of UE space, lengths in cm."""
    me = obj.data
    uvl = me.uv_layers.active.data
    mw = obj.matrix_world
    for p in me.polygons:
        for li in p.loop_indices:
            co = mw @ me.vertices[me.loops[li].vertex_index].co
            ue = {"x": co.x * 100, "y": -co.y * 100, "z": co.z * 100}
            uvl[li].uv = ((ue[axis_u] - u0) / u_len, (ue[axis_v] - v0) / v_len)


def mesh_obj(name, verts_ue, faces, color, slot="M_World", smooth=False):
    """Raw mesh from UE-space vertices."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([V(*p) for p in verts_ue], [], faces)
    me.update()
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    K._finish(obj, color, smooth)
    obj["slot"] = slot
    return [obj]


# ---------------- shapes ----------------

def rounded_rect(hx, hy, r, n=5):
    pts = []
    for cx, cy, a0 in ((hx - r, hy - r, 0), (-(hx - r), hy - r, 90), (-(hx - r), -(hy - r), 180), (hx - r, -(hy - r), 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def densify(pts, step=180.0):
    """Insert points along each edge so the outline has roughly one vertex per 'step' cm."""
    out = []
    for i, (x0, y0) in enumerate(pts):
        x1, y1 = pts[(i + 1) % len(pts)]
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) // step))
        for j in range(n):
            f = j / n
            out.append((x0 + (x1 - x0) * f, y0 + (y1 - y0) * f))
    return out


def circle(r, n=48):
    return [(r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def prism(outline, z0, z1, top, side, bottom=None, slot="M_World"):
    """Vertical prism from a CCW outline (UE xy). Faces: top, side, bottom colours."""
    n = len(outline)
    verts = [(x, y, z0) for x, y in outline] + [(x, y, z1) for x, y in outline]
    # UE->Blender mirrors Y, so reverse winding to keep normals outward.
    faces = [tuple(range(n))]                       # bottom (seen from below after mirror)
    faces.append(tuple(n + i for i in reversed(range(n))))  # top
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, n + i, n + j, j))
    objs = mesh_obj("prism", verts, faces, side, slot)
    o = objs[0]
    o.data.update()
    set_face_colors(o, lambda p: top if p.index == 1 else ((bottom or side) if p.index == 0 else side))
    _fix_normals(o)
    return objs


def _fix_normals(o):
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    bm.free()
    for p in o.data.polygons:
        p.use_smooth = False


def rock_loft(outline, rings, colors, seed=1, jitter=0.08, tip=None):
    """Organic rocky underside: outline scaled per ring (z, scale), random radial jitter, closed tip."""
    rnd = random.Random(seed)
    n = len(outline)
    verts, faces = [], []
    for ri, (z, s) in enumerate(rings):
        for i, (x, y) in enumerate(outline):
            j = 1.0 + (rnd.uniform(-jitter, jitter) if ri > 0 else 0.0)
            verts.append((x * s * j, y * s * j, z + (rnd.uniform(-25, 25) if ri > 0 else 0.0)))
    for ri in range(len(rings) - 1):
        for i in range(n):
            a, b = ri * n + i, ri * n + (i + 1) % n
            faces.append((a, b, b + n, a + n))
    tz = tip if tip is not None else rings[-1][0] - 150
    verts.append((0.0, 0.0, tz))
    t = len(verts) - 1
    last = (len(rings) - 1) * n
    for i in range(n):
        faces.append((last + i, last + (i + 1) % n, t))
    objs = mesh_obj("rock", verts, faces, colors[0])
    o = objs[0]
    band = {}
    for p in o.data.polygons:
        ring = min(p.vertices) // n
        band[p.index] = colors[min(ring, len(colors) - 1)] if (p.index * 7 + ring) % 5 else colors[(ring + 1) % len(colors)]
    set_face_colors(o, lambda p: band[p.index])
    _fix_normals(o)
    return objs


def floating_rock(c, r, colors, seed, top=None):
    out = rock_loft(circle(r, 10), [(0, 1.0), (-r * 0.5, 0.85), (-r * 1.0, 0.55), (-r * 1.5, 0.25)], colors, seed=seed, jitter=0.15)
    for o in out:
        o.location = Vector(o.location) + Vector(V(*c))
    if top:
        out += prism(circle(r * 1.03, 10), -2, 18, top, top)
        for o in out[-1:]:
            o.location = Vector(o.location) + Vector(V(*c))
    return out


# ---------------- props ----------------

def bush(c, r, color="leaf", dark="leaf_dark", flowers=None, seed=0):
    rnd = random.Random(seed)
    x, y, z = c
    out = ball((x, y, z + r * 0.55), (r, r, r * 0.8), color, seg=10, rings=7)
    for k in range(3):
        a = rnd.uniform(0, 6.28)
        out += ball((x + math.cos(a) * r * 0.6, y + math.sin(a) * r * 0.6, z + r * 0.45), r * 0.62, dark if k == 0 else color, seg=9, rings=6)
    if flowers:
        for k in range(5):
            a = rnd.uniform(0, 6.28)
            out += ball((x + math.cos(a) * r * 0.75, y + math.sin(a) * r * 0.75, z + r * rnd.uniform(0.6, 1.1)), r * 0.13, flowers, seg=6, rings=4)
    return out


def tree(c, h=520, crown="leaf", crown2="leaf_light", trunk="bark", seed=0):
    rnd = random.Random(seed)
    x, y, z = c
    out = limb((x, y, z), (x, y, z + h * 0.6), 28, trunk, r1=18, seg=8, ends=False)
    out += cyl((x, y, z + 10), 42, 20, trunk, r2=28, seg=8)
    for k in range(5):
        a = rnd.uniform(0, 6.28)
        rr = rnd.uniform(0.55, 0.75) * h * 0.35
        out += ball((x + math.cos(a) * h * 0.14, y + math.sin(a) * h * 0.14, z + h * rnd.uniform(0.62, 0.85)), rr, crown if k % 2 else crown2, seg=10, rings=7)
    out += ball((x, y, z + h * 0.9), h * 0.22, crown2, seg=10, rings=7)
    return out


def pine(c, h=560, snowy=False, seed=0):
    x, y, z = c
    out = cyl((x, y, z + h * 0.08), 22, h * 0.16, "bark", seg=8)
    for k in range(4):
        zz = z + h * (0.16 + k * 0.2)
        r = h * (0.32 - k * 0.065)
        out += cyl((x, y, zz + h * 0.12), r, h * 0.26, "pine_snow" if snowy else "pine", r2=r * 0.15, seg=10, smooth=False)
        if snowy:
            out += cyl((x, y, zz + h * 0.2), r * 0.55, h * 0.1, "snow", r2=r * 0.12, seg=10, smooth=False)
    return out


def palm(c, h=620, lean=8.0, seed=0):
    rnd = random.Random(seed)
    x, y, z = c
    out = []
    px, py, pz = x, y, z
    segs = 6
    for i in range(segs):
        nx = px + math.sin(math.radians(lean)) * h / segs
        nz = pz + h / segs
        out += limb((px, py, pz), (nx, py, nz), 24 - i * 1.5, "palm_trunk" if i % 2 else "wood", r1=22 - i * 1.5, seg=8, ends=False)
        px, pz = nx, nz
    top = (px, py, pz)
    for k in range(7):
        a = math.radians(k * 360 / 7 + rnd.uniform(-10, 10))
        tip = (px + math.cos(a) * 260, py + math.sin(a) * 260, pz - 90)
        mid = (px + math.cos(a) * 140, py + math.sin(a) * 140, pz + 30)
        out += limb(top, mid, 14, "leaf", r1=26, seg=6, ends=False)
        out += limb(mid, tip, 26, "leaf_light" if k % 2 else "leaf", r1=4, seg=6, ends=False)
    for k in range(3):
        a = math.radians(k * 120)
        out += ball((px + math.cos(a) * 22, py + math.sin(a) * 22, pz - 20), 16, "palm_trunk", seg=8, rings=6)
    return out


def flower_patch(c, r, colors, n=7, seed=0):
    rnd = random.Random(seed)
    x, y, z = c
    out = []
    for k in range(n):
        a = rnd.uniform(0, 6.28)
        d = rnd.uniform(0, r)
        fx, fy = x + math.cos(a) * d, y + math.sin(a) * d
        out += limb((fx, fy, z), (fx, fy, z + 28), 2.2, "leaf_dark", seg=4, ends=False)
        out += ball((fx, fy, z + 30), (9, 9, 5), colors[k % len(colors)], seg=6, rings=4)
        out += ball((fx, fy, z + 33), 3.5, "flower_yellow", seg=5, rings=3)
    return out


def grass_tuft(c, color="grass_dark", seed=0):
    rnd = random.Random(seed)
    x, y, z = c
    out = []
    for k in range(4):
        a = rnd.uniform(0, 6.28)
        out += cyl((x + math.cos(a) * 8, y + math.sin(a) * 8, z + 14), 5, 30, color, r2=0.5, seg=4, smooth=False,
                   rot=(rnd.uniform(-20, 20), rnd.uniform(-20, 20), 0))
    return out


def lamp_post(c, h=380, glow="M_GlowB"):
    x, y, z = c
    out = cyl((x, y, z + 15), 30, 30, "metal_dark", r2=22, seg=10)
    out += cyl((x, y, z + h * 0.5), 9, h, "metal_dark", seg=8)
    out += cyl((x, y, z + h + 8), 26, 16, "metal_dark", seg=8)
    out += _tag(K.ball(V(x, y, z + h + 45), (0.3, 0.3, 0.34), "white_paint", seg=12, rings=8), glow)
    out += cyl((x, y, z + h + 85), 30, 14, "metal_dark", r2=8, seg=8)
    return out


def finalize(key, origin_bottom=False):
    """Join every tagged part into SM_BT_<key>, keep authored coordinates, assign slot materials."""
    parts = [o for o in bpy.context.scene.objects if o.get("bt_part")]
    for o in parts:
        o.data.materials.clear()
        o.data.materials.append(slot_material(o.get("slot", "M_World")))
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = obj.data.name = "SM_BT_" + key
    if origin_bottom:
        minz = min(v.co.z for v in obj.data.vertices)
        for v in obj.data.vertices:
            v.co.z -= minz
    for k in ("bt_part", "slot"):
        if k in obj:
            del obj[k]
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
