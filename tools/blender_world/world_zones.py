# Stage 11A: buyable island expansions (plot-local UE cm, same frame as the plot island).
#   Garden Island  (zone 1): annex on the -Y side, +10% income.
#   Second Floor   (zone 2): wooden deck over the front pedestal rows, stairs on the -Y side, 12 pedestals.
#   VIP Island     (zone 3): annex on the +Y side, 3 golden pedestals (x2 income, Mythic/Secret only).
# Closed fence gates (SM_BT_ZoneGate) fill the fence gaps until an annex is bought.
import math, random
from mathutils import Vector
from world_kit import *
from world_kit import _tag, _fix_normals

FLOOR = 20.0
GAP_X0, GAP_X1 = 560.0, 760.0          # fence gap / bridge on both sides
ANNEX_C = (900.0, 2300.0)              # +Y annex centre (VIP); garden is mirrored to -Y
ANNEX_HX, ANNEX_HY = 500.0, 450.0
DECK_X0, DECK_X1, DECK_Y0, DECK_Y1 = -800.0, -150.0, -1650.0, 1450.0
DECK_TOP = 400.0
STAIR_X0, STAIR_Y0, STAIR_Y1 = -1400.0, -1660.0, -1460.0
VIP_SLOTS = [(1050.0, 2050.0), (1050.0, 2300.0), (1050.0, 2550.0)]
DECK_SLOTS = [(x, y) for x in (-650.0, -300.0) for y in (-825.0, -495.0, -165.0, 165.0, 495.0, 825.0)]


def annex_island(sy, top, lip, dirt, rocks, seed):
    """Small floating island at (ANNEX_C.x, sy*ANNEX_C.y) + bridge to the plot fence gap."""
    cx, cy = ANNEX_C[0], ANNEX_C[1] * sy
    out = []
    outline = [(cx + x, cy + y) for x, y in rounded_rect(ANNEX_HX, ANNEX_HY, 160, 4)]
    out += prism(outline, FLOOR - 30, FLOOR, top, lip)
    out += prism([(cx + x, cy + y) for x, y in rounded_rect(ANNEX_HX + 20, ANNEX_HY + 20, 170, 4)], FLOOR - 60, FLOOR - 25, lip, lip)
    out += prism([(cx + x, cy + y) for x, y in rounded_rect(ANNEX_HX + 4, ANNEX_HY + 4, 160, 4)], FLOOR - 150, FLOOR - 60, dirt, dirt)
    base = densify(rounded_rect(ANNEX_HX - 10, ANNEX_HY - 10, 160, 4), 150.0)
    rock = rock_loft(base, [(-150, 1.0), (-320, 0.82), (-520, 0.58), (-720, 0.32), (-880, 0.12)], list(rocks), seed=seed, jitter=0.13, tip=-1050)
    for o in rock:
        o.location = Vector(o.location) + Vector(V(cx, cy, 0))
    out += rock
    # Plank bridge from the plot edge (|Y| 1690) to the annex edge (|Y| 1850).
    y0, y1 = 1680.0 * sy, (ANNEX_C[1] - ANNEX_HY + 10) * sy
    n = 5
    for i in range(n):
        y = y0 + (y1 - y0) * (i + 0.5) / n
        out += box(((GAP_X0 + GAP_X1) / 2, y, FLOOR - 6), (100, 17, 7), "plank" if i % 2 else "wood_light", bevel=2)
    for x in (GAP_X0 + 5, GAP_X1 - 5):
        out += box((x, (y0 + y1) / 2, FLOOR - 16), (10, abs(y1 - y0) / 2 + 10, 10), "wood_dark", bevel=2)
        for y in (y0, y1):
            out += cyl((x, y, FLOOR + 45), 8, 110, "wood_dark", seg=8)
        out += limb((x, y0, FLOOR + 95), (x, y1, FLOOR + 95), 4, "rope", seg=6, ends=False)
    return out, (cx, cy)


def annex_fence(cx, cy, sy, color, post):
    """Low fence around the annex with an opening at the bridge."""
    out = []
    e = 15.0
    x0, x1 = cx - ANNEX_HX + e, cx + ANNEX_HX - e
    yn, yf = cy - sy * (ANNEX_HY - e), cy + sy * (ANNEX_HY - e)   # near (bridge) and far edges

    def run(a, b):
        (ax, ay), (bx, by) = a, b
        L = math.hypot(bx - ax, by - ay)
        k = max(1, int(L // 220))
        for i in range(k + 1):
            f = i / k
            out.extend(box((ax + (bx - ax) * f, ay + (by - ay) * f, FLOOR + 45), (8, 8, 45), post, bevel=3))
        along_x = abs(bx - ax) > abs(by - ay)
        half = (L / 2, 4, 4) if along_x else (4, L / 2, 4)
        for zz in (35, 72):
            out.extend(box(((ax + bx) / 2, (ay + by) / 2, FLOOR + zz), half, color, bevel=2))
    run((x0, yf), (x1, yf))
    run((x0, yn), (x0, yf))
    run((x1, yn), (x1, yf))
    run((x0, yn), (GAP_X0 - 10, yn))
    run((GAP_X1 + 10, yn), (x1, yn))
    return out


def build_garden():
    out, (cx, cy) = annex_island(-1, "grass_b", "grass_dark", "dirt", ("rock_warm", "rock", "rock_dark", "dirt_dark"), seed=31)
    out += annex_fence(cx, cy, -1, "white_paint", "wood_light")
    # Stone path from the bridge into the garden.
    for i in range(3):
        out += cyl((660 + (i % 2) * 30 - 15, -1900 - i * 80, FLOOR + 1.5), 34, 3, "pebble", seg=9, smooth=False)
    # Pond with lily pads.
    pond = cyl((1200, -2500, FLOOR + 0.8), 150, 2, "water", seg=28, slot="M_Water")
    planar_uv(pond[0], "x", "y", 1050, 300, -2650, 300)
    out += pond
    out += torus((1200, -2500, FLOOR + 3), 152, 12, "pebble", seg=28, mseg=6)
    for k, (dx, dy) in enumerate(((-60, 40), (50, -50), (70, 70))):
        out += cyl((1200 + dx, -2500 + dy, FLOOR + 3), 22, 2, "leaf_light", seg=10)
        if k == 1:
            out += ball((1200 + dx, -2500 + dy, FLOOR + 8), 7, "flower_pink", seg=6, rings=4)
    # Cabbage patch (3 rows) - Patryk's garden.
    for r in range(3):
        for c in range(4):
            x, y = 760 + c * 80, -2100 - r * 110
            out += box((x, y, FLOOR + 3), (34, 42, 4), "dirt_dark", bevel=3)
            out += ball((x, y, FLOOR + 24), (22, 22, 19), "cabbage", seg=10, rings=7)
            for a in (0, 120, 240):
                aa = math.radians(a + c * 30)
                out += ball((x + math.cos(aa) * 16, y + math.sin(aa) * 16, FLOOR + 18), (16, 6, 14), "cabbage_dark",
                            rot=(0, 30, a + c * 30 + 90), seg=8, rings=5)
    # Gazebo in the far corner.
    gx, gy = 600.0, -2580.0
    out += cyl((gx, gy, FLOOR + 6), 130, 12, "stone_tile", seg=8, smooth=False)
    for k in range(6):
        a = math.radians(k * 60)
        out += cyl((gx + math.cos(a) * 110, gy + math.sin(a) * 110, FLOOR + 140), 9, 260, "white_paint", seg=8)
    out += cyl((gx, gy, FLOOR + 300), 150, 80, "red_paint", r2=10, seg=6, smooth=False)
    out += ball((gx, gy, FLOOR + 345), 14, "gold", seg=8, rings=5)
    # Trees, flowers, bench.
    out += tree((1300, -2050, FLOOR), h=480, seed=61)
    out += tree((470, -2250, FLOOR), h=420, seed=62)
    out += flower_patch((520, -2050, FLOOR), 70, ["flower_red", "flower_yellow", "flower_purple", "flower_white"], n=10, seed=63)
    out += flower_patch((1150, -1980, FLOOR), 70, ["flower_pink", "flower_blue", "flower_white"], n=8, seed=64)
    out += box((900, -2560, FLOOR + 45), (90, 22, 5), "wood", bevel=3)
    for s in (-1, 1):
        out += box((900 + s * 70, -2560, FLOOR + 22), (5, 18, 22), "metal_dark")
    out += lamp_post((820, -1930, FLOOR), h=260)
    out += lamp_post((1380, -2300, FLOOR), h=260)


def build_vip():
    out, (cx, cy) = annex_island(1, "marble", "gold_dark", "rock_dark", ("rock_dark", "rock", "black", "metal_dark"), seed=41)
    # Checkered marble floor inlay + gold border.
    for i in range(8):
        for j in range(7):
            if (i + j) % 2:
                x = cx - 400 + i * 100 + 50
                y = cy - 350 + j * 100 + 50
                out += box((x, y, FLOOR + 0.6), (50, 50, 0.6), "stone_tile2")
    for x0, y0, x1, y1 in ((cx - 470, cy - 420, cx + 470, cy - 420), (cx - 470, cy + 420, cx + 470, cy + 420),
                           (cx - 470, cy - 420, cx - 470, cy + 420), (cx + 470, cy - 420, cx + 470, cy + 420)):
        out += box(((x0 + x1) / 2, (y0 + y1) / 2, FLOOR + 1.5), (max(abs(x1 - x0) / 2, 6), max(abs(y1 - y0) / 2, 6), 1.5), "gold")
    # Red carpet from the bridge to the pedestals.
    out += box((660, 2000, FLOOR + 1.2), (70, 150, 1.2), "red_paint")
    out += box((850, 2300, FLOOR + 1.2), (260, 70, 1.2), "red_paint", rot=(0, 0, 0))
    out += box((660, 2150, FLOOR + 1.2), (70, 220, 1.2), "red_paint")
    # Velvet rope posts along the carpet.
    for y in (1900, 2050, 2200):
        for x in (570, 750):
            out += cyl((x, y, FLOOR + 45), 7, 90, "gold", seg=10)
            out += ball((x, y, FLOOR + 94), 10, "gold", seg=8, rings=5)
    for x in (570, 750):
        out += limb((x, 1900, FLOOR + 80), (x, 2050, FLOOR + 80), 4, "red_paint", seg=6, ends=False)
        out += limb((x, 2050, FLOOR + 80), (x, 2200, FLOOR + 80), 4, "red_paint", seg=6, ends=False)
    # Gold VIP arch over the entrance.
    ay = cy - ANNEX_HY + 30
    for x in (GAP_X0 - 20, GAP_X1 + 20):
        out += box((x, ay, FLOOR + 170), (18, 18, 170), "gold", bevel=5)
        out += ball((x, ay, FLOOR + 350), 22, "gold", seg=10, rings=6)
    out += box(((GAP_X0 + GAP_X1) / 2, ay, FLOOR + 330), (140, 14, 30), "black", bevel=5)
    lx = (GAP_X0 + GAP_X1) / 2
    # Letters V I P on the plot-facing side (viewer looks along +Y, so viewer-left = +X).
    fy, top, mid, bot = ay - 17, FLOOR + 348, FLOOR + 331, FLOOR + 312
    strokes = [((lx + 82, top), (lx + 66, bot)), ((lx + 66, bot), (lx + 50, top)),       # V
               ((lx + 8, top), (lx + 8, bot)),                                           # I
               ((lx - 38, top), (lx - 38, bot)), ((lx - 38, top), (lx - 58, top)),       # P
               ((lx - 58, top), (lx - 64, (top + mid) / 2)), ((lx - 64, (top + mid) / 2), (lx - 58, mid)),
               ((lx - 58, mid), (lx - 38, mid))]
    for (x0, z0), (x1, z1) in strokes:
        out += limb((x0, fy, z0), (x1, fy, z1), 3.5, "gold", seg=6)
    # Gold railing + spotlights.
    out += annex_fence(cx, cy, 1, "gold", "gold_dark")
    for x, y in ((cx - 420, cy + 370), (cx + 420, cy + 370), (cx + 420, cy - 370), (cx - 420, cy - 370)):
        out += lamp_post((x, y, FLOOR), h=300)
    # Back wall with a big gold trophy behind the pedestals.
    out += box((cx + 400, cy, FLOOR + 110), (20, 300, 110), "black", bevel=8)
    out += box((cx + 385, cy, FLOOR + 225), (8, 310, 6), "gold", bevel=2)
    # Trophy cup standing on the wall.
    tx = cx + 400
    out += cyl((tx, cy, FLOOR + 228), 45, 16, "gold_dark", seg=20)
    out += cyl((tx, cy, FLOOR + 255), 12, 40, "gold", seg=12)
    out += cyl((tx, cy, FLOOR + 310), 26, 75, "gold", r2=62, seg=24)
    out += torus((tx, cy, FLOOR + 347), 62, 5, "gold", seg=24, mseg=5)
    out += cyl((tx, cy, FLOOR + 346), 56, 4, "gold_dark", seg=24)
    out += ball((tx, cy, FLOOR + 368), 16, "gold", seg=10, rings=6)


def build_deck():
    out = []
    t = DECK_TOP
    # Deck floor: planks along X.
    y = DECK_Y0
    k = 0
    while y < DECK_Y1:
        out += box(((DECK_X0 + DECK_X1) / 2, y + 25, t - 6), ((DECK_X1 - DECK_X0) / 2, 24, 6), "plank" if k % 2 else "wood_light", bevel=2)
        y += 50
        k += 1
    out += box(((DECK_X0 + DECK_X1) / 2, (DECK_Y0 + DECK_Y1) / 2, t - 22), ((DECK_X1 - DECK_X0) / 2 + 6, (DECK_Y1 - DECK_Y0) / 2 + 6, 10), "wood_dark")
    # Beams + pillars (clear of the ground pedestal spots).
    for x in (DECK_X0 + 12, DECK_X1 - 12):
        out += box((x, (DECK_Y0 + DECK_Y1) / 2, t - 45), (14, (DECK_Y1 - DECK_Y0) / 2, 18), "wood_dark", bevel=3)
        yy = DECK_Y0 + 20
        while yy <= DECK_Y1 - 10:
            out += box((x, yy, (FLOOR + t - 60) / 2), (18, 18, (t - 60 - FLOOR) / 2), "wood", bevel=4)
            out += box((x, yy, FLOOR + 8), (26, 26, 8), "rock_light", bevel=3)
            yy += 620
        out += box((x, DECK_Y1 - 20, (FLOOR + t - 60) / 2), (18, 18, (t - 60 - FLOOR) / 2), "wood", bevel=4)
    for yy in range(int(DECK_Y0) + 20, int(DECK_Y1), 620):
        out += box(((DECK_X0 + DECK_X1) / 2, yy, t - 45), ((DECK_X1 - DECK_X0) / 2, 12, 16), "wood_dark", bevel=3)

    # Railing (opening where the stairs arrive: X = DECK_X0, Y STAIR_Y0..STAIR_Y1).
    def rail(a, b):
        (ax, ay), (bx, by) = a, b
        L = math.hypot(bx - ax, by - ay)
        n = max(1, int(L // 200))
        for i in range(n + 1):
            f = i / n
            px, py = ax + (bx - ax) * f, ay + (by - ay) * f
            out.extend(box((px, py, t + 50), (7, 7, 50), "wood_dark", bevel=2))
            if i % 2 == 0:
                out.extend(_tag(ball((px, py, t + 108), 9, "white_paint", seg=8, rings=5), "M_GlowB"))
        along_x = abs(bx - ax) > abs(by - ay)
        half = (L / 2, 5, 5) if along_x else (5, L / 2, 5)
        out.extend(box(((ax + bx) / 2, (ay + by) / 2, t + 95), half, "wood", bevel=2))
        out.extend(box(((ax + bx) / 2, (ay + by) / 2, t + 45), (half[0], half[1], 3), "wood", bevel=1))
    e = 8.0
    rail((DECK_X1 - e, DECK_Y0 + e), (DECK_X1 - e, DECK_Y1 - e))
    rail((DECK_X0 + e, DECK_Y1 - e), (DECK_X1 - e, DECK_Y1 - e))
    rail((DECK_X0 + e, DECK_Y0 + e), (DECK_X1 - e, DECK_Y0 + e))
    rail((DECK_X0 + e, STAIR_Y1 + 10), (DECK_X0 + e, DECK_Y1 - e))
    # Stairs: 16 steps from the ground (X -1400) up to the deck edge (X -800) along +X.
    n = 16
    run = (DECK_X0 - STAIR_X0) / n
    rise = (t - FLOOR) / n
    ym = (STAIR_Y0 + STAIR_Y1) / 2
    hw = (STAIR_Y1 - STAIR_Y0) / 2
    for i in range(n):
        x = STAIR_X0 + run * (i + 0.5)
        ztop = FLOOR + rise * (i + 1)
        out += box((x, ym, ztop - 6), (run / 2 + 1, hw, 6), "plank" if i % 2 else "wood_light", bevel=2)
    for s in (-1, 1):
        yy = ym + s * (hw + 8)
        out += limb((STAIR_X0, yy, FLOOR + 5), (DECK_X0, yy, t - 8), 10, "wood_dark", seg=6, ends=False)
        out += limb((STAIR_X0, yy, FLOOR + 95), (DECK_X0, yy, t + 95), 5, "wood", seg=6, ends=False)
        for i in range(0, n + 1, 4):
            f = i / n
            out += box((STAIR_X0 + (DECK_X0 - STAIR_X0) * f, yy, FLOOR + (t - FLOOR) * f + 50), (6, 6, 50), "wood_dark")
    out += box((STAIR_X0 - 40, ym, FLOOR + 1.5), (40, hw, 1.5), "rock_light")


def build_gate():
    """Closed gate for a fence gap (local: centred at 0, gap along X, width 200)."""
    w = (GAP_X1 - GAP_X0) / 2
    for s in (-1, 1):
        box((s * (w - 6), 0, FLOOR + 60), (10, 10, 60), "wood_dark", bevel=3)
        box((s * w / 2, 0, FLOOR + 50), (w / 2 - 10, 4, 40), "wood", bevel=3)
        box((s * w / 2, -1, FLOOR + 50), (w / 2 - 14, 5, 6), "wood_dark", rot=(0, 28 * s, 0))
    box((0, -6, FLOOR + 60), (14, 4, 12), "gold", bevel=3)
    torus((0, -6, FLOOR + 74), 9, 2.5, "metal", rot=(90, 0, 0), seg=12, mseg=5)
    box((0, -7, FLOOR + 125), (55, 3, 18), "red_paint", bevel=4)
    box((0, -10, FLOOR + 125), (40, 1, 4), "white_paint")
    for s in (-1, 1):
        limb((s * 40, -4, FLOOR + 108), (s * 50, -4, FLOOR + 96), 1.5, "metal", seg=4, ends=False)


def build_pedestal_vip():
    cyl((0, 0, 5), 92, 10, "gold_dark", seg=32)
    cyl((0, 0, 30), 80, 40, "black", r2=76, seg=32)
    _tag(torus((0, 0, 30), 79, 3, "flower_white", seg=40, mseg=5), "M_GlowB")
    cyl((0, 0, 55), 88, 10, "gold", seg=32)
    torus((0, 0, 60), 86, 4, "gold", seg=40, mseg=6)
    torus((0, 0, 12), 84, 3.5, "gold", seg=40, mseg=6)
