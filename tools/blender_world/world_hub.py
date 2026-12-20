# Hub island art + cloud sea. Hub-local UE cm (hub centre = 0,0), plaza top Z = 20, inner lawn Z = 24.
# The graybox parts stay as hidden collision, so the art matches their sizes.
import math, random
from mathutils import Vector
from world_kit import *
from world_kit import _tag, _fix_normals

R_HUB = 3000.0
R_LAWN = 1650.0
KIOSK = (1732.0, 1000.0)
ALTAR = (-1732.0, 1000.0)
STATUE = (0.0, -2050.0)


def hub_island():
    out = []
    # Plaza: tile rings, alternating tones per sector.
    rings = [(R_LAWN, 2000.0), (2000.0, 2400.0), (2400.0, 2750.0), (2750.0, R_HUB)]
    for ri, (r0, r1) in enumerate(rings):
        n = 24 + ri * 8
        for i in range(n):
            a0, a1 = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
            pts = []
            for k in range(4):
                a = a0 + (a1 - a0) * k / 3
                pts.append((r1 * math.cos(a), r1 * math.sin(a)))
            for k in range(4):
                a = a1 - (a1 - a0) * k / 3
                pts.append((r0 * math.cos(a), r0 * math.sin(a)))
            col = "stone_tile" if (i + ri) % 2 else "stone_tile2"
            if ri == 3:
                col = "rock_light" if i % 2 else "stone_tile2"
            out += prism(list(reversed(pts)), -10, 20, col, "rock_light")
    # Gold inlay ring + lawn.
    out += torus((0, 0, 20), R_LAWN + 30, 6, "gold", seg=96, mseg=4)
    out += prism(circle(R_LAWN, 72), -10, 24, "grass_b", "grass_dark")
    for k in range(6):
        a = math.radians(30 + k * 60)
        r = 1250
        out += prism([(math.cos(a) * r + 160 * math.cos(t), math.sin(a) * r + 160 * math.sin(t)) for t in [2 * math.pi * j / 14 for j in range(14)]],
                     24, 26, "grass_a", "grass_a")
    # Lip, dirt and rocky underside.
    out += prism(circle(R_HUB + 30, 72), -50, -8, "grass_dark", "grass_dark")
    out += prism(circle(R_HUB + 5, 72), -190, -50, "dirt", "dirt")
    outline = circle(R_HUB - 20, 64)
    rs = [(-190, 1.0), (-420, 0.9), (-700, 0.76), (-1000, 0.6), (-1300, 0.43), (-1600, 0.28), (-1900, 0.14)]
    out += rock_loft(outline, rs, ["rock_warm", "rock", "rock_dark", "dirt_dark"], seed=77, jitter=0.1, tip=-2300)
    rnd = random.Random(9)
    for k in range(12):
        a = rnd.uniform(0, 6.28)
        rr = rnd.uniform(0.35, 0.7) * R_HUB
        r = rnd.uniform(200, 330)
        spur = rock_loft(circle(r, 9), [(0, 1.0), (-r * 0.8, 0.7), (-r * 1.6, 0.35)], ["rock", "rock_dark", "dirt_dark"], seed=100 + k, jitter=0.18, tip=-r * 2.6)
        for o in spur:
            o.location = Vector(o.location) + Vector(V(math.cos(a) * rr, math.sin(a) * rr, -400 - rnd.uniform(0, 300)))
        out += spur
    return out


def cabbage(c, r):
    x, y, z = c
    out = ball((x, y, z), (r * 0.82, r * 0.82, r * 0.78), "cabbage", seg=18, rings=12)
    rnd = random.Random(3)
    for k in range(10):
        a = math.radians(k * 36 + rnd.uniform(-8, 8))
        tilt = 25 + (k % 3) * 12
        out += ball((x + math.cos(a) * r * 0.55, y + math.sin(a) * r * 0.55, z - r * 0.15 + (k % 2) * r * 0.2),
                    (r * 0.55, r * 0.16, r * 0.62), "cabbage_dark" if k % 2 else "cabbage",
                    rot=(0, tilt, math.degrees(a) + 90), seg=12, rings=8)
    for k in range(5):
        a = math.radians(k * 72 + 20)
        out += limb((x, y, z - r * 0.2), (x + math.cos(a) * r * 0.75, y + math.sin(a) * r * 0.75, z + r * 0.5), r * 0.035, "flower_white", r1=r * 0.01, seg=5, ends=False)
    return out


def fountain():
    out = []
    z = 20.0
    out += cyl((0, 0, z + 30), 350, 60, "marble", seg=48)
    out += torus((0, 0, z + 62), 345, 14, "stone_tile", seg=48, mseg=8)
    out += torus((0, 0, z + 2), 355, 10, "rock_light", seg=48, mseg=6)
    water = cyl((0, 0, z + 64), 330, 4, "water", seg=48, slot="M_Water")
    planar_uv(water[0], "x", "y", -330, 660, -330, 660)
    out += water
    # Column with gold rings, then the giant cabbage.
    out += cyl((0, 0, z + 80), 110, 40, "marble", seg=28)
    out += cyl((0, 0, z + 250), 70, 340, "marble", r2=60, seg=24)
    for zz in (120, 260, 380):
        out += torus((0, 0, z + zz), 74 - zz * 0.03, 8, "gold", seg=28, mseg=6)
    out += cyl((0, 0, z + 410), 120, 20, "gold", r2=100, seg=28)
    out += cabbage((0, 0, 560), 150)
    # Upper bowl under the cabbage with a thin water curtain falling into the basin.
    out += cyl((0, 0, z + 300), 205, 26, "marble", r2=240, seg=36)
    out += torus((0, 0, z + 313), 238, 8, "gold", seg=40, mseg=6)
    top = cyl((0, 0, z + 314), 228, 3, "water", seg=36, slot="M_Water")
    planar_uv(top[0], "x", "y", -228, 456, -228, 456)
    out += top
    for k in range(12):
        ang = math.radians(k * 30 + 15)
        p0 = (math.cos(ang) * 238, math.sin(ang) * 238, z + 300)
        p1 = (math.cos(ang) * 262, math.sin(ang) * 262, z + 200)
        p2 = (math.cos(ang) * 276, math.sin(ang) * 276, z + 66)
        out += limb(p0, p1, 9, "water_light", r1=7, seg=8, ends=False, slot="M_Water")
        out += limb(p1, p2, 7, "water_light", r1=12, seg=8, ends=False, slot="M_Water")
        out += ball(p2, (20, 20, 6), "water_light", seg=8, rings=4, slot="M_Water")
    return out


def kiosk():
    x, y = KIOSK
    out = []
    out += cyl((x, y, 45), 215, 50, "rock_light", seg=36)
    out += cyl((x, y, 72), 200, 6, "gold", seg=36)
    out += cyl((x, y, 280), 150, 410, "red_paint", seg=32)
    for zz in (140, 300, 430):
        out += cyl((x, y, zz), 153, 24, "white_paint", seg=32)
    # Window panel facing the hub centre (glowing Dex screen).
    d = Vector((-x, -y, 0)).normalized()
    yaw = math.degrees(math.atan2(d.y, d.x))
    out += _tag(box((x + d.x * 150, y + d.y * 150, 240), (6, 80, 70), "sky_blue", rot=(0, 0, yaw), bevel=4), "M_GlowA")
    out += box((x + d.x * 152, y + d.y * 152, 240), (4, 92, 82), "gold", rot=(0, 0, yaw), bevel=4)
    out += box((x + d.x * 175, y + d.y * 175, 150), (30, 110, 10), "wood", rot=(0, 0, yaw), bevel=4)
    out += cyl((x, y, 505), 195, 70, "gold", r2=150, seg=32)
    out += cyl((x, y, 545), 150, 10, "gold_dark", seg=32)
    return out


def altar():
    x, y = ALTAR
    out = []
    out += cyl((x, y, 45), 215, 50, "rock_dark", seg=8, smooth=False)
    out += cyl((x, y, 85), 175, 30, "rock", seg=8, smooth=False)
    out += cyl((x, y, 230), 120, 260, "marble", r2=100, seg=8, smooth=False)
    for zz in (150, 260):
        out += _tag(cyl((x, y, zz), 118 - zz * 0.06, 10, "purple", seg=8, smooth=False), "M_GlowC")
    out += cyl((x, y, 370), 140, 20, "gold", seg=8, smooth=False)
    # Floating crystal (octahedron) + orbit stones.
    cz = 470.0
    verts = [(x, y, cz + 120), (x, y, cz - 90)] + [(x + 70 * math.cos(math.radians(a)), y + 70 * math.sin(math.radians(a)), cz) for a in (0, 90, 180, 270)]
    faces = [(0, 2 + i, 2 + (i + 1) % 4) for i in range(4)] + [(1, 2 + (i + 1) % 4, 2 + i) for i in range(4)]
    cr = mesh_obj("crystal", verts, faces, "purple", slot="M_GlowC")
    _fix_normals(cr[0])
    out += cr
    for k in range(4):
        a = math.radians(k * 90 + 45)
        out += ball((x + math.cos(a) * 160, y + math.sin(a) * 160, cz - 40 + (k % 2) * 60), 22, "rock_dark", seg=6, rings=4, smooth=False)
    return out


def statue_plinth():
    x, y = STATUE
    out = cyl((x, y, 30), 190, 60, "rock_light", seg=32)
    out += cyl((x, y, 95), 150, 70, "marble", seg=32)
    out += torus((x, y, 130), 150, 6, "gold", seg=40, mseg=6)
    out += box((x, y - 150, 95), (90, 4, 26), "gold", bevel=3)
    return out


def bench(c, yaw):
    x, y, z = c
    out = box((x, y, z + 45), (24, 110, 5), "wood", rot=(0, 0, yaw), bevel=3)
    d = Vector((math.cos(math.radians(yaw)), math.sin(math.radians(yaw)), 0))
    out += box((x + d.x * 24, y + d.y * 24, z + 75), (4, 110, 22), "wood", rot=(0, 0, yaw), bevel=3)
    side = Vector((-d.y, d.x, 0))
    for s in (-1, 1):
        out += box((x + side.x * 90 * s, y + side.y * 90 * s, z + 22), (20, 5, 22), "metal_dark", rot=(0, 0, yaw))
    return out


def hub_decor():
    out = []
    for p in ((1200, 0), (-1200, 0), (0, 1200), (0, -1200)):
        out += lamp_post((p[0], p[1], 24), h=380)
    for k in range(6):
        a = math.radians(30 + k * 60)
        out += lamp_post((math.cos(a) * 2850, math.sin(a) * 2850, 20), h=330)
    # Flower beds on the lawn (between lamps), trees + benches at the free plaza spots.
    for k in range(6):
        a = math.radians(30 + k * 60)
        c = (math.cos(a) * 1250, math.sin(a) * 1250, 26)
        out += flower_patch(c, 140, ["flower_red", "flower_yellow", "flower_pink", "flower_white", "flower_purple"], n=14, seed=k)
        out += bush((c[0], c[1], 26), 55, "leaf", "leaf_dark", flowers="flower_pink", seed=k)
    for k, a in enumerate((210, 330)):
        r = math.radians(a)
        cx, cy = math.cos(r) * 2150, math.sin(r) * 2150
        out += tree((cx, cy, 20), h=600, seed=40 + k)
        out += tree((cx + math.cos(r + 1.2) * 380, cy + math.sin(r + 1.2) * 380, 20), h=500, seed=50 + k)
        out += bench((cx - math.cos(r) * 380, cy - math.sin(r) * 380, 20), a)
    return out


def planter(c, seed):
    x, y, z = c
    out = cyl((x, y, z + 40), 95, 80, "clay", r2=110, seg=16)
    out += torus((x, y, z + 80), 108, 9, "rock_light", seg=24, mseg=6)
    out += bush((x, y, z + 70), 85, "leaf", "leaf_dark", flowers=["flower_red", "flower_yellow", "flower_purple", "flower_pink"][seed % 4], seed=seed)
    return out


def hub_paths_hedges():
    out = []
    # Stone paths from each bridge (angles k*60) across the lawn to the fountain.
    for k in range(6):
        a = math.radians(k * 60)
        d = 420.0
        while d < R_LAWN - 40:
            for s in (-1, 1):
                px = math.cos(a) * d - math.sin(a) * s * 75
                py = math.sin(a) * d + math.cos(a) * s * 75
                out += cyl((px, py, 25.5), 62, 3, "pebble" if (int(d) // 140 + s) % 2 else "stone_tile", seg=10, smooth=False)
            d += 140.0
    # Hedge arcs on the lawn edge, gaps at the paths.
    for k in range(6):
        a0, a1 = math.radians(k * 60 + 9), math.radians(k * 60 + 51)
        n = 9
        for i in range(n + 1):
            a = a0 + (a1 - a0) * i / n
            r = R_LAWN - 70
            out += ball((math.cos(a) * r, math.sin(a) * r, 24 + 38), (85, 85, 52), "leaf_dark" if i % 2 else "leaf", seg=10, rings=6)
            if i % 3 == 1:
                out += ball((math.cos(a) * (r - 10), math.sin(a) * (r - 10), 24 + 80), 14, "flower_white", seg=6, rings=4)
    # Planters around the plaza between the bridge lanes.
    for k in range(12):
        a = math.radians(15 + k * 30)
        out += planter((math.cos(a) * 2560, math.sin(a) * 2560, 20), k)
    return out


def build_hub():
    hub_paths_hedges()
    hub_island()
    fountain()
    kiosk()
    altar()
    statue_plinth()
    hub_decor()


def cloud(c, s, seed):
    rnd = random.Random(seed)
    x, y, z = c
    out = []
    for k in range(7):
        dx, dy = rnd.uniform(-1, 1) * s * 1.3, rnd.uniform(-1, 1) * s * 0.7
        r = s * rnd.uniform(0.45, 0.8)
        out += ball((x + dx, y + dy, z + r * 0.25), (r, r * 0.9, r * 0.62), "cloud", seg=10, rings=7)
    out += ball((x, y, z - s * 0.1), (s * 1.7, s * 1.1, s * 0.3), "cloud_shade", seg=12, rings=6)
    return out


def build_clouds():
    rnd = random.Random(2024)
    for i in range(46):
        a = rnd.uniform(0, 6.28)
        r = rnd.uniform(8000, 26000)
        cloud((math.cos(a) * r, math.sin(a) * r, rnd.uniform(-3200, -1200)), rnd.uniform(700, 1500), i)
    for i in range(16):
        a = rnd.uniform(0, 6.28)
        r = rnd.uniform(4000, 9000)
        cloud((math.cos(a) * r, math.sin(a) * r, rnd.uniform(-3800, -2600)), rnd.uniform(500, 900), 100 + i)
    for i in range(12):
        a = rnd.uniform(0, 6.28)
        r = rnd.uniform(15000, 30000)
        cloud((math.cos(a) * r, math.sin(a) * r, rnd.uniform(1500, 4500)), rnd.uniform(900, 1600), 200 + i)
