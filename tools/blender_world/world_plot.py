# Plot island art (one mesh per world theme), pedestals and the rarity glow ring.
# Plot-local UE cm: floor X -1500..1500, Y -1700..1700, floor top Z = 20 (graybox stays as hidden collision).
import math, random
from mathutils import Vector
from world_kit import *
from world_kit import _tag, _fix_normals

FLOOR = 20.0
HX, HY = 1500.0, 1700.0
CONV_X, CONV_Y0, CONV_Y1, BELT_TOP = 1000.0, -1200.0, 1300.0, 50.0
SLOTS_XY = [(x, y) for x in (50.0, -300.0, 400.0, -650.0) for y in (-1320.0, -990.0, -660.0, -330.0, 0.0, 330.0, 660.0, 990.0, 1320.0)]

THEMES = {
    1: dict(lawn=("grass_a", "grass_b"), lip="grass_dark", dirt="dirt", rock=("rock_warm", "rock", "rock_dark", "dirt_dark"),
            path="pebble", fence="white_paint", post="wood_light", tuft="grass_dark"),
    2: dict(lawn=("sand", "sand_dark"), lip="sand_wet", dirt="clay", rock=("rock_warm", "clay", "rock", "dirt"),
            path="shell_pink", fence="wood_light", post="wood", tuft="leaf"),
    3: dict(lawn=("snow", "snow_shade"), lip="ice", dirt="frost_rock", rock=("frost_rock", "rock", "ice_dark", "rock_dark"),
            path="ice", fence="wood", post="wood_dark", tuft="pine_snow"),
}


def island(t, seed):
    out = []
    # Lawn in wide mowed stripes (along Y), top exactly at the walkable floor height.
    n = 10
    w = 2 * HX / n
    for i in range(n):
        x0 = -HX + i * w
        out += prism([(x0, -HY), (x0 + w, -HY), (x0 + w, HY), (x0, HY)], FLOOR - 30, FLOOR, t["lawn"][i % 2], t["lip"])
    # Soft overhanging lip and the dirt band.
    out += box((0, 0, FLOOR - 40), (HX + 25, HY + 25, 22), t["lip"], bevel=14)
    out += box((0, 0, FLOOR - 120), (HX + 5, HY + 5, 70), t["dirt"], bevel=30)
    # Rocky underside.
    outline = densify(rounded_rect(HX - 20, HY - 20, 420, 4), 190.0)
    rings = [(-180, 1.0), (-330, 0.93), (-500, 0.84), (-680, 0.72), (-870, 0.58), (-1060, 0.44), (-1250, 0.3), (-1420, 0.16)]
    out += rock_loft(outline, rings, list(t["rock"]), seed=seed, jitter=0.11, tip=-1700)
    # Hanging rock spurs under the rim.
    rnd = random.Random(seed + 5)
    for k in range(9):
        a = rnd.uniform(0, 6.28)
        x, y = math.cos(a) * HX * 0.62, math.sin(a) * HY * 0.62
        r = rnd.uniform(160, 260)
        spur = rock_loft(circle(r, 9), [(0, 1.0), (-r * 0.8, 0.7), (-r * 1.6, 0.35)], list(t["rock"])[1:], seed=seed + k, jitter=0.18, tip=-r * 2.6)
        for o in spur:
            o.location = Vector(o.location) + Vector(V(x, y, -300 - rnd.uniform(0, 250)))
        out += spur
    # Small floating rocks around.
    for k, (x, y, z, r) in enumerate(((-600, 2350, -450, 170), (-900, -2200, -700, 130), (1900, -500, -900, 210), (1800, 1300, -300, 110))):
        out += floating_rock((x, y, z), r, list(t["rock"]), seed=seed + k, top=t["lawn"][0])
    return out


def fence(t):
    out = []
    z = FLOOR

    def run(x0, y0, x1, y1):
        L = math.hypot(x1 - x0, y1 - y0)
        n = max(1, int(L // 300))
        for i in range(n + 1):
            f = i / n
            px, py = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
            out.extend(box((px, py, z + 50), (9, 9, 50), t["post"], bevel=3))
            out.extend(ball((px, py, z + 103), 11, t["post"], seg=8, rings=5))
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        along_x = abs(x1 - x0) > abs(y1 - y0)
        half = (L / 2, 4, 5) if along_x else (4, L / 2, 5)
        out.extend(box((cx, cy, z + 35), half, t["fence"], bevel=2))
        out.extend(box((cx, cy, z + 75), half, t["fence"], bevel=2))
        pk = int(L // 45)
        for i in range(pk):
            f = (i + 0.5) / pk
            px, py = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
            out.extend(box((px, py, z + 42), (5, 3, 42) if along_x else (3, 5, 42), t["fence"]))
    e = 15.0
    run(HX - e, -HY + e, HX - e, HY - e)            # back
    # Side fences with a gap (X 560..760) for the annex bridges of stage 11A.
    for sy in (-1, 1):
        run(-HX + e, sy * (HY - e), 560 - 12, sy * (HY - e))
        run(760 + 12, sy * (HY - e), HX - e, sy * (HY - e))
        for gx in (560 - 12, 760 + 12):
            out.extend(box((gx, sy * (HY - e), z + 60), (13, 13, 60), t["post"], bevel=3))
            out.extend(ball((gx, sy * (HY - e), z + 128), 15, "gold", seg=10, rings=6))
    run(-HX + e, -HY + e, -HX + e, -330)            # front, left of gate
    run(-HX + e, 330, -HX + e, HY - e)              # front, right of gate
    return out


def gate_and_bridge(t, world):
    out = []
    gx = -HX + 15
    for s in (-1, 1):
        out += box((gx, s * 330, FLOOR + 30), (42, 42, 30), "rock_light", bevel=8)
        out += box((gx, s * 330, FLOOR + 230), (30, 30, 200), t["post"], bevel=6)
        out += box((gx, s * 330, FLOOR + 425), (40, 40, 12), "gold", bevel=4)
        out += ball((gx, s * 330, FLOOR + 455), 24, "gold", seg=12, rings=8)
    out += box((gx, 0, FLOOR + 400), (34, 370, 24), t["post"], bevel=8)
    # Name board behind the billboard text (billboard sits at X -1530, Z 300).
    out += box((gx + 10, 0, FLOOR + 285), (8, 250, 62), "wood_light", bevel=6)
    out += box((gx + 4, 0, FLOOR + 285), (4, 262, 70), "wood_dark", bevel=3)
    for s in (-1, 1):
        out += limb((gx, s * 200, FLOOR + 388), (gx, s * 200, FLOOR + 348), 3, "rope", ends=False)
    # Plank bridge towards the hub (X -1840..-1500), rope rails.
    bx0, bx1 = -1860.0, -1480.0
    k = 0
    x = bx0
    while x < bx1:
        out += box((x + 20, 0, FLOOR - 6), (19, 300, 7), "plank" if k % 2 else "wood_light", bevel=2)
        x += 40
        k += 1
    for s in (-1, 1):
        out += box((-1670, s * 300, FLOOR - 16), (195, 14, 10), "wood_dark", bevel=2)
        for px in (bx0 + 10, -1670, bx1 - 10):
            out += cyl((px, s * 290, FLOOR + 50), 9, 120, "wood_dark", seg=8)
        out += limb((bx0 + 10, s * 290, FLOOR + 100), (bx1 - 10, s * 290, FLOOR + 100), 4, "rope", seg=6, ends=False)
    # Stepping-stone path from the gate to the piggy pad and to the upgrade pad.
    rnd = random.Random(world)
    for i in range(6):
        x = -1420 + i * 46
        out += cyl((x, rnd.uniform(-60, 60), FLOOR + 1.5), rnd.uniform(26, 34), 3, t["path"], seg=9, smooth=False)
    for i in range(5):
        f = (i + 1) / 6
        out += cyl((-1390 + (-1100 + 1390) * f, 330 + (1000 - 330) * f, FLOOR + 1.5), 26, 3, t["path"], seg=9, smooth=False)
    return out


def conveyor():
    out = []
    cy = (CONV_Y0 + CONV_Y1) / 2
    hl = (CONV_Y1 - CONV_Y0) / 2
    # Belt surface (scrolling material, UV u along Y).
    belt = box((CONV_X, cy, BELT_TOP - 3), (112, hl, 3), "belt_dark", slot="M_Belt")
    planar_uv(belt[0], "y", "x", CONV_Y0, 200.0, CONV_X - 112, 224.0)
    out += belt
    out += box((CONV_X, cy, (FLOOR + BELT_TOP) / 2), (116, hl, (BELT_TOP - FLOOR) / 2 - 3), "metal_dark")
    for s in (-1, 1):
        out += box((CONV_X + s * 135, cy, FLOOR + 30), (16, hl + 10, 30), "metal", bevel=8)
        out += box((CONV_X + s * 135, cy, FLOOR + 62), (18, hl + 12, 4), "gold", bevel=2)
        y = CONV_Y0 + 100
        while y < CONV_Y1:
            out += box((CONV_X + s * 152, y, FLOOR + 22), (3, 30, 12), "metal_dark", bevel=2)
            y += 250
    for y in (CONV_Y0, CONV_Y1):
        out += cyl((CONV_X, y, BELT_TOP - 18), 20, 236, "metal", rot=(0, 90, 0), seg=14)
    # Booth: gold frame on the belt, wooden counter + two warm lamps.
    for s in (-1, 1):
        out += box((CONV_X, s * 160, BELT_TOP + 2), (135, 9, 3), "gold", bevel=2)
    out += box((CONV_X - 240, 0, FLOOR + 18), (32, 180, 18), "wood", bevel=6)
    out += box((CONV_X - 240, 0, FLOOR + 38), (38, 190, 4), "wood_light", bevel=2)
    for s in (-1, 1):
        out += lamp_post((CONV_X - 240, s * 215, FLOOR + 40), h=170)
    # Drop chute at the end.
    out += box((CONV_X, CONV_Y1 + 60, FLOOR + 1), (126, 76, 1.5), "black")
    for s in (-1, 1):
        out += box((CONV_X + s * 136, CONV_Y1 + 60, FLOOR + 8), (12, 90, 8), "metal", bevel=3)
        out += box((CONV_X, CONV_Y1 + 60 + s * 84, FLOOR + 8), (148, 10, 8), "metal", bevel=3)
    for i in range(4):
        out += box((CONV_X - 90 + i * 60, CONV_Y1 + 150, FLOOR + 2), (14, 8, 2), "flower_yellow", rot=(0, 0, 45))
    return out


def portal():
    out = []
    py = CONV_Y0 + 25
    cx = CONV_X
    base = FLOOR
    # Stone horseshoe arch: two pillars + semicircle of blocks.
    for s in (-1, 1):
        out += box((cx + s * 185, py, base + 20), (48, 48, 20), "rock_dark", bevel=6)
        for k in range(4):
            out += box((cx + s * 185, py, base + 55 + k * 45), (34, 36, 21), "rock_light" if k % 2 else "rock", bevel=6)
    R0, top = 185.0, base + 235
    for k in range(9):
        a = math.radians(180 * k / 8)
        out += box((cx + math.cos(a) * R0, py, top + math.sin(a) * R0), (36, 38, 24), "rock" if k % 2 else "rock_light",
                   rot=(0, -math.degrees(a) + 90, 0), bevel=6)
    out += box((cx, py, top + R0 + 6), (30, 42, 32), "gold", bevel=6)
    for s in (-1, 1):
        out += _tag(ball((cx + s * 185, py - 40, base + 160), 14, "purple", seg=10, rings=6), "M_GlowC")
    out += _tag(ball((cx, py - 44, top + R0 + 6), 18, "purple", seg=10, rings=6), "M_GlowC")
    # Swirl disc filling the arch (UV 0..1 over X/Z).
    w = 150.0
    verts, faces = [], []
    pts = [(cx - w, base + 30), (cx + w, base + 30)]
    for k in range(17):
        a = math.radians(180 * k / 16)
        pts.append((cx + math.cos(a) * w, top + math.sin(a) * w))
    pts.append((cx - w, base + 30))
    cxz = (cx, top - 20)
    verts.append((cxz[0], py, cxz[1]))
    for x, z in pts[1:]:
        verts.append((x, py, z))
    for i in range(1, len(verts) - 1):
        faces.append((0, i, i + 1))
    disc = mesh_obj("portal", verts, faces, "purple", slot="M_Portal")
    planar_uv(disc[0], "x", "z", cx - w, 2 * w, base + 30, (top + w) - (base + 30))
    _fix_normals(disc[0])
    out += disc
    # Back face too (double-sided look): duplicate shifted.
    disc2 = mesh_obj("portal2", [(x, py + 4, z) for (x, _, z) in verts], [tuple(reversed(f)) for f in faces], "purple", slot="M_Portal")
    planar_uv(disc2[0], "x", "z", cx - w, 2 * w, base + 30, (top + w) - (base + 30))
    out += disc2
    # Steps in front.
    out += box((cx, py - 70, FLOOR + 6), (210, 40, 6), "rock_light", bevel=4)
    return out


def pads():
    out = []
    # Upgrade pad (-1100, 1150) d260, blue glow ring.
    out += cyl((-1100, 1150, FLOOR + 3), 132, 6, "stone_tile", seg=32)
    out += _tag(torus((-1100, 1150, FLOOR + 6), 118, 6, "sky_blue", seg=32, mseg=6), "M_GlowA")
    out += cyl((-1100, 1150, FLOOR + 7), 80, 2, "stone_tile2", seg=24)
    # Piggy pad (-1150, 0) d240, gold rim, coin symbol, piggy bank statue beside it.
    out += cyl((-1150, 0, FLOOR + 3), 122, 6, "stone_tile", seg=32)
    out += torus((-1150, 0, FLOOR + 6), 112, 7, "gold", seg=32, mseg=6)
    out += cyl((-1150, 0, FLOOR + 7), 50, 3, "gold", seg=20)
    out += cyl((-1150, 0, FLOOR + 9), 34, 2, "gold_dark", seg=20)
    px, py = -1150.0, -300.0
    out += ball((px, py, FLOOR + 75), (70, 60, 58), "pink", seg=16, rings=10)
    out += ball((px - 62, py, FLOOR + 82), (20, 24, 20), "pink", seg=10, rings=6)
    out += cyl((px - 80, py, FLOOR + 82), 14, 8, "flower_pink", rot=(0, 90, 0), seg=10)
    for s in (-1, 1):
        out += ball((px - 84, py + s * 6, FLOOR + 84), 3.5, "black", seg=6, rings=4)
        out += ball((px - 45, py + s * 30, FLOOR + 112), 8, "black", seg=8, rings=5)
        out += ball((px - 30, py + s * 32, FLOOR + 128), (10, 6, 14), "flower_pink", seg=8, rings=5)
        for dx in (-35, 35):
            out += cyl((px + dx, py + s * 32, FLOOR + 14), 14, 28, "flower_pink", seg=10)
    out += box((px + 5, py, FLOOR + 134), (16, 3, 3), "black")
    out += ball((px + 70, py, FLOOR + 90), 8, "flower_pink", seg=8, rings=5)
    return out


def decor(world, t):
    out = []
    rnd = random.Random(10 + world)
    def free(x, y, r):
        # keep clear: deck stairs (front -Y side) and the annex bridge gaps
        if x < -440 and y < -1360:
            return False
        if abs(x - 660) < 200 and abs(y) > 1350:
            return False
        for sx, sy in SLOTS_XY:
            if abs(x - sx) < 85 + r + 20 and abs(y - sy) < 85 + r + 20:
                return False
        return True
    # Side strips (|Y| 1430..1660) and back strip (X 1180..1460), avoid the conveyor ends.
    spots = []
    for s in (-1, 1):
        for x in range(-1300, 1301, 260):
            spots.append((x + rnd.uniform(-60, 60), s * rnd.uniform(1520, 1600)))
    for y in range(-1450, 1451, 300):
        spots.append((rnd.uniform(1250, 1400), y))
    for i, (x, y) in enumerate(spots):
        if not free(x, y, 60):
            continue
        k = (i * 7 + world) % 6
        if world == 1:
            if k in (0, 3):
                out += tree((x, y, FLOOR), h=rnd.uniform(430, 560), seed=i)
            elif k in (1, 4):
                out += bush((x, y, FLOOR), rnd.uniform(55, 75), "leaf", "leaf_dark", flowers=["flower_red", "flower_pink", "flower_yellow"][i % 3], seed=i)
            else:
                out += flower_patch((x, y, FLOOR), 70, ["flower_red", "flower_white", "flower_purple", "flower_blue"], seed=i)
        elif world == 2:
            if k in (0, 3):
                out += palm((x, y, FLOOR), h=rnd.uniform(520, 680), lean=rnd.uniform(4, 12), seed=i)
            elif k in (1, 4):
                out += bush((x, y, FLOOR), rnd.uniform(45, 60), "leaf_light", "leaf", flowers="flower_orange", seed=i)
            else:
                for j in range(3):
                    a = rnd.uniform(0, 6.28)
                    out += ball((x + math.cos(a) * 50, y + math.sin(a) * 50, FLOOR + 6), (16, 12, 8), ["shell_pink", "coral", "cream"][j], seg=8, rings=5)
        else:
            if k in (0, 2, 3):
                out += pine((x, y, FLOOR), h=rnd.uniform(480, 640), snowy=True, seed=i)
            elif k == 1:
                out += ball((x, y, FLOOR + 30), (70, 60, 45), "snow_shade", seg=10, rings=6)
                out += ball((x + 30, y - 20, FLOOR + 20), (45, 40, 30), "snow", seg=10, rings=6)
            else:
                out += cyl((x, y, FLOOR + 50), 30, 100, "ice", r2=6, seg=6, smooth=False)
                out += cyl((x + 40, y + 25, FLOOR + 35), 22, 70, "ice_dark", r2=4, seg=6, smooth=False)
    # Grass tufts / shells / snow lumps sprinkled in the open front area.
    for i in range(26):
        x, y = rnd.uniform(-1450, -760), rnd.uniform(-1600, 1600)
        if abs(y) < 160 or y < -1380 or (abs(x + 1100) < 170 and abs(y - 1150) < 170) or (abs(x + 1150) < 160 and abs(y) < 420):
            continue
        if world == 1:
            out += grass_tuft((x, y, FLOOR), t["tuft"], seed=i)
        elif world == 2:
            out += ball((x, y, FLOOR + 2), (14, 10, 5), "shell_pink" if i % 2 else "cream", seg=6, rings=4)
        else:
            out += ball((x, y, FLOOR + 3), (26, 22, 10), "snow_shade", seg=8, rings=4)
    return out


def build_plot(world):
    t = THEMES[world]
    island(t, seed=world * 11)
    fence(t)
    gate_and_bridge(t, world)
    conveyor()
    portal()
    pads()
    decor(world, t)


def build_pedestal():
    z = 0.0
    cyl((0, 0, z + 5), 88, 10, "stone_tile2", seg=32)
    cyl((0, 0, z + 30), 78, 40, "marble", r2=74, seg=32)
    cyl((0, 0, z + 55), 86, 10, "marble", seg=32)
    torus((0, 0, z + 60), 84, 3.5, "gold", seg=40, mseg=6)
    torus((0, 0, z + 12), 80, 3, "gold_dark", seg=40, mseg=6)


def build_pedestal_locked():
    cyl((0, 0, 1.5), 66, 3, "stone_tile2", seg=28)
    torus((0, 0, 3), 60, 3, "rock_light", seg=28, mseg=5)
    box((0, 0, 4.5), (28, 7, 1.5), "gold")
    box((0, 0, 4.5), (7, 28, 1.5), "gold")


def build_rarity_ring():
    _tag(torus((0, 0, 2), 72, 4.5, "flower_white", seg=40, mseg=6), "M_GlowA")
    for k in range(8):
        a = math.radians(k * 45)
        _tag(ball((math.cos(a) * 72, math.sin(a) * 72, 4), 7, "flower_white", seg=8, rings=5), "M_GlowA")
