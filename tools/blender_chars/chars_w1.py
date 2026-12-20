# World 1 characters. Each builder makes parts with bt_kit helpers (facing -Y, feet at Z=0).
# Keys only (neutral); display names live in data/brainrots.json.
from bt_kit import *
from bt_kit import _mesh_from_bm, _finish


def SEC01():
    # Mascot: big brown hare sitting upright, very tall dark-tipped ears, white belly, holding a cabbage.
    # body / belly
    ball((0, 0.02, 0.36), (0.27, 0.24, 0.33), "hare")
    ball((0, -0.11, 0.33), (0.2, 0.15, 0.25), "cream")
    # haunches + big feet
    mirror_x(ball, (0.2, 0.02, 0.15), (0.14, 0.2, 0.15), "hare")
    mirror_x(ball, (0.15, -0.16, 0.035), (0.075, 0.17, 0.045), "cream")
    # head
    ball((0, -0.03, 0.78), (0.21, 0.19, 0.19), "hare")
    ball((0, -0.17, 0.72), (0.11, 0.08, 0.075), "cream")             # muzzle
    ball((0, -0.245, 0.75), (0.032, 0.022, 0.024), "pink")           # nose
    mirror_x(ball, (0.1, -0.18, 0.7), (0.035, 0.012, 0.02), "blush", rot=(0, 0, 20))
    # teeth
    box((0.012, -0.235, 0.67), (0.01, 0.006, 0.016), "eye_white", bevel=0.003)
    box((-0.012, -0.235, 0.67), (0.01, 0.006, 0.016), "eye_white", bevel=0.003)
    # eyes
    mirror_x(eye, (0.085, -0.135, 0.845), 0.07, (0.12, -1, 0.02), pupil=0.6)
    # ears (tall, slightly splayed) with dark tips and pink inner
    for s in (1, -1):
        limb((0.07 * s, 0.0, 0.92), (0.15 * s, 0.03, 1.38), 0.055, "hare", r1=0.045)
        ball((0.155 * s, 0.032, 1.42), (0.046, 0.04, 0.07), "hare_dark")
        ball((0.11 * s, -0.025, 1.14), (0.028, 0.012, 0.17), "pink", rot=(0, -10 * s, 0))
    # arms holding the cabbage in front of the belly
    for s in (1, -1):
        limb((0.19 * s, -0.05, 0.52), (0.12 * s, -0.24, 0.43), 0.062, "hare", r1=0.055)
    # cabbage: bright core + cupped outer leaves with darker tips
    CB = Vector((0, -0.3, 0.41))
    ball(CB, 0.085, "lime")
    for i in range(7):
        a = math.radians(i * 360 / 7)
        d = Vector((math.cos(a), math.sin(a) * 0.7, 0.0))
        ball(CB + d * 0.07 + Vector((0, 0, -0.005)), (0.08, 0.035, 0.095), "cabbage" if i % 2 else "green",
             rot=(0, 0, math.degrees(a) + 90))
    ball(CB + Vector((0, -0.05, 0.05)), (0.055, 0.03, 0.045), "lime", rot=(-35, 0, 0))
    # paws on the cabbage
    mirror_x(ball, (0.12, -0.3, 0.44), 0.05, "cream")
    # tail
    ball((0, 0.27, 0.18), 0.08, "white")


def face(z, y, eye_r=0.07, spread=0.085, mouth=True, look=(0, -1, 0), mouth_color="dark_red", mouth_w=0.05):
    """Standard big-eyed face on a surface facing -Y at height z, surface at y."""
    mirror_x(eye, (spread, y, z), eye_r, (look[0] + 0.08, look[1], look[2]))
    if mouth:
        ball((0, y + 0.01, z - eye_r * 1.6), (mouth_w, 0.02, mouth_w * 0.45), mouth_color)


def shoes(x, y, color, size=(0.07, 0.11, 0.045)):
    mirror_x(ball, (x, y - 0.02, size[2]), size, color)


def C01():
    # Little terracotta flower-pot with a big daisy head.
    cyl((0, 0, 0.27), 0.17, 0.3, "rust", r2=0.21)
    torus((0, 0, 0.43), 0.205, 0.035, "rust")
    cyl((0, 0, 0.44), 0.19, 0.02, "dark_brown")
    mirror_x(limb, (0.08, 0, 0.13), (0.1, -0.02, 0.04), 0.04, "dark_green")
    shoes(0.1, -0.02, "dark_green", (0.06, 0.09, 0.035))
    mirror_x(limb, (0.17, -0.02, 0.3), (0.3, -0.06, 0.4), 0.032, "green")
    mirror_x(ball, (0.31, -0.06, 0.41), (0.06, 0.025, 0.035), "green", rot=(0, 30, 0))
    limb((0, 0, 0.44), (0, 0, 0.6), 0.04, "green")
    for i in range(12):
        a = math.radians(i * 30)
        ball((math.cos(a) * 0.2, 0.01, 0.78 + math.sin(a) * 0.2), (0.075, 0.03, 0.04), "white", rot=(0, -i * 30, 0))
    ball((0, -0.01, 0.78), (0.15, 0.08, 0.15), "yellow")
    face(0.8, -0.075, eye_r=0.05, spread=0.06, mouth_w=0.035)
    mirror_x(ball, (0.1, -0.07, 0.74), (0.025, 0.01, 0.015), "blush")


def C02():
    # Pizza slice with pepperoni, tiny arms and legs.
    import bmesh as _bm
    bm = _bm.new()
    pts = [(-0.27, 0, 0.92), (0.27, 0, 0.92), (0, 0, 0.12)]
    vs = [bm.verts.new(p) for p in pts]
    bm.faces.new(vs)
    _bm.ops.solidify(bm, geom=bm.faces[:], thickness=0.1)
    for v in bm.verts:
        v.co.y += 0.05
    o = _mesh_from_bm("slice", bm)
    _finish(o, "pizza", smooth=False)
    limb((-0.28, 0.0, 0.94), (0.28, 0.0, 0.94), 0.06, "tan")           # crust
    for p in ((-0.1, 0.75), (0.1, 0.62), (-0.03, 0.42), (0.12, 0.84), (-0.15, 0.88)):
        cyl((p[0], -0.06, p[1]), 0.045, 0.02, "pepperoni", rot=(90, 0, 0))
    face(0.62, -0.06, eye_r=0.055, spread=0.07, mouth_w=0.04)
    mirror_x(limb, (0.15, 0, 0.55), (0.27, -0.05, 0.42), 0.028, "pizza")
    mirror_x(limb, (0.05, 0, 0.2), (0.08, -0.01, 0.05), 0.03, "pizza")
    shoes(0.08, -0.02, "red", (0.055, 0.085, 0.035))


def C03():
    # Snare drum with drumstick arms, little feet.
    cyl((0, 0, 0.4), 0.24, 0.36, "red")
    for z in (0.23, 0.57):
        torus((0, 0, z), 0.245, 0.022, "gold")
    cyl((0, 0, 0.59), 0.235, 0.01, "white")
    for i in range(8):
        a = math.radians(i * 45 + 22)
        limb((math.cos(a) * 0.245, math.sin(a) * 0.245, 0.24), (math.cos(a + 0.4) * 0.245, math.sin(a + 0.4) * 0.245, 0.56), 0.008, "silver", ends=False)
    face(0.43, -0.24, eye_r=0.065, spread=0.09)
    mirror_x(limb, (0.24, -0.02, 0.4), (0.32, -0.12, 0.62), 0.028, "skin")
    mirror_x(limb, (0.32, -0.12, 0.62), (0.18, -0.1, 0.78), 0.016, "wood")
    mirror_x(ball, (0.18, -0.1, 0.78), 0.025, "cream")
    mirror_x(limb, (0.1, 0, 0.2), (0.11, -0.01, 0.05), 0.035, "skin")
    shoes(0.11, -0.02, "navy")


def C04():
    # Espresso cup lady: cup body on a saucer skirt, head with a hair bun.
    cyl((0, 0, 0.12), 0.25, 0.03, "white", r2=0.27)
    cyl((0, 0, 0.3), 0.16, 0.34, "white", r2=0.2)
    cyl((0, 0, 0.47), 0.185, 0.01, "coffee")
    torus((0.21, 0, 0.32), 0.06, 0.018, "white", rot=(90, 0, 0))
    mirror_x(limb, (0.05, 0, 0.1), (0.06, 0, 0.03), 0.025, "skin")
    shoes(0.07, -0.01, "red", (0.045, 0.07, 0.03))
    ball((0, 0, 0.66), 0.17, "skin")
    ball((0, 0.05, 0.75), (0.17, 0.15, 0.13), "dark_brown")
    ball((0, 0.08, 0.88), 0.09, "dark_brown")
    face(0.66, -0.15, eye_r=0.05, spread=0.065, mouth_color="red", mouth_w=0.03)
    mirror_x(limb, (0.17, 0, 0.4), (0.26, -0.08, 0.3), 0.025, "skin")
    mirror_x(ball, (0.12, -0.12, 0.6), (0.03, 0.01, 0.018), "blush")
    torus((0, 0, 0.5), 0.08, 0.02, "white")                             # collar pearls


def C05():
    # Small round wooden log kid with a little wooden bat.
    cyl((0, 0, 0.36), 0.2, 0.5, "tan")
    cyl((0, 0, 0.615), 0.18, 0.02, "cream")
    torus((0, 0, 0.615), 0.15, 0.008, "wood")
    torus((0, 0, 0.615), 0.09, 0.008, "wood")
    for z in (0.25, 0.45):
        torus((0, 0, z), 0.2, 0.01, "wood")
    face(0.45, -0.2, eye_r=0.065, spread=0.08, mouth_color="dark_brown")
    mirror_x(limb, (0.2, -0.02, 0.38), (0.3, -0.1, 0.3), 0.03, "tan")
    limb((0.3, -0.12, 0.3), (0.38, -0.2, 0.62), 0.03, "wood", r1=0.055)
    mirror_x(limb, (0.08, 0, 0.12), (0.09, -0.01, 0.04), 0.035, "tan")
    shoes(0.09, -0.02, "dark_brown")



def R01():
    # Elephant head on a green cactus body, sandals, holding a pocket clock.
    cyl((0, 0, 0.36), 0.15, 0.5, "cactus")
    ball((0, 0, 0.61), (0.15, 0.15, 0.06), "cactus")
    for i in range(8):
        a = math.radians(i * 45)
        limb((math.cos(a) * 0.148, math.sin(a) * 0.148, 0.14), (math.cos(a) * 0.148, math.sin(a) * 0.148, 0.6), 0.018, "dark_green", ends=False)
    for z in (0.25, 0.4, 0.52):
        for a in (30, 150, 270):
            r = math.radians(a + z * 100)
            cyl((math.cos(r) * 0.16, math.sin(r) * 0.16, z), 0.004, 0.06, "cream", rot=(90, 0, a + z * 100 - 90), r2=0.0005, seg=6)
    mirror_x(limb, (0.15, 0, 0.42), (0.27, -0.02, 0.5), 0.04, "cactus")
    mirror_x(limb, (0.27, -0.02, 0.5), (0.28, -0.02, 0.62), 0.04, "cactus")
    # head
    ball((0, -0.02, 0.8), (0.19, 0.17, 0.17), "elephant")
    mirror_x(ball, (0.2, 0.02, 0.82), (0.03, 0.15, 0.14), "elephant", rot=(0, 0, 25))
    mirror_x(ball, (0.19, 0.0, 0.82), (0.025, 0.11, 0.1), "pink", rot=(0, 0, 25))
    limb((0, -0.15, 0.74), (0, -0.24, 0.6), 0.055, "elephant", r1=0.04)
    limb((0, -0.24, 0.6), (0, -0.22, 0.5), 0.04, "elephant", r1=0.035)
    mirror_x(cyl, (0.07, -0.15, 0.7), 0.012, 0.09, "cream", rot=(60, 0, 0), r2=0.004, seg=8)
    mirror_x(eye, (0.085, -0.135, 0.86), 0.05, (0.08, -1, 0))
    # legs + sandals
    mirror_x(limb, (0.07, 0, 0.12), (0.08, -0.01, 0.03), 0.04, "skin")
    mirror_x(box, (0.08, -0.04, 0.012), (0.055, 0.1, 0.012), "brown", bevel=0.01)
    # clock in the right hand
    cyl((0.3, -0.06, 0.66), 0.07, 0.025, "gold", rot=(90, 0, 0))
    cyl((0.3, -0.075, 0.66), 0.058, 0.005, "white", rot=(90, 0, 0))
    box((0.3, -0.08, 0.68), (0.004, 0.002, 0.03), "black")


def R02():
    # Frog head on a black tyre body with human legs.
    torus((0, 0, 0.42), 0.17, 0.09, "tire", rot=(90, 0, 0), seg=26, mseg=12)
    cyl((0, 0, 0.42), 0.12, 0.12, "silver", rot=(90, 0, 0))
    for i in range(10):
        a = math.radians(i * 36)
        box((math.cos(a) * 0.26, 0, 0.42 + math.sin(a) * 0.26), (0.02, 0.07, 0.02), "charcoal", rot=(0, -i * 36, 0))
    mirror_x(limb, (0.08, 0, 0.27), (0.1, 0, 0.04), 0.045, "skin")
    shoes(0.1, -0.02, "white")
    ball((0, -0.01, 0.76), (0.2, 0.17, 0.13), "frog")
    ball((0, -0.03, 0.72), (0.18, 0.15, 0.08), "croc_belly")
    mirror_x(ball, (0.1, -0.03, 0.86), 0.07, "frog")
    mirror_x(eye, (0.1, -0.06, 0.88), 0.06, (0.05, -1, 0.1))
    limb((-0.12, -0.155, 0.72), (0.12, -0.155, 0.72), 0.012, "dark_red", ends=True)
    mirror_x(limb, (0.18, 0, 0.5), (0.27, -0.05, 0.38), 0.03, "frog")


def R03():
    # Shrimp body with a cat face.
    for i in range(6):
        t = i / 5.0
        ball((0, 0.08 - 0.05 * math.sin(t * 3), 0.15 + t * 0.45), (0.17 - t * 0.04, 0.15 - t * 0.03, 0.08), "coral")
        torus((0, 0.08 - 0.05 * math.sin(t * 3), 0.15 + t * 0.45 - 0.04), 0.14 - t * 0.035, 0.012, "orange")
    ball((0, 0.18, 0.08), (0.12, 0.05, 0.06), "orange", rot=(30, 0, 0))   # tail fan
    mirror_x(ball, (0.08, 0.24, 0.05), (0.07, 0.04, 0.05), "orange", rot=(30, 0, 30))
    for z in (0.22, 0.32, 0.42):
        mirror_x(limb, (0.1, -0.05, z), (0.18, -0.12, z - 0.07), 0.012, "orange", ends=False)
    # cat head
    ball((0, -0.02, 0.78), (0.18, 0.16, 0.15), "peach")
    mirror_x(cyl, (0.11, 0, 0.91), 0.06, 0.1, "peach", r2=0.005, rot=(0, 15, 0), seg=10)
    mirror_x(cyl, (0.11, -0.01, 0.9), 0.035, 0.06, "pink", r2=0.003, rot=(0, 15, 0), seg=10)
    mirror_x(eye, (0.075, -0.13, 0.81), 0.055, (0.05, -1, 0), pupil=0.5)
    ball((0, -0.17, 0.75), (0.022, 0.015, 0.016), "hot_pink")
    for s in (1, -1):
        for dz in (-0.01, 0.015):
            limb((0.05 * s, -0.16, 0.74 + dz), (0.2 * s, -0.17, 0.75 + dz * 2), 0.003, "white", ends=False, seg=5)
    # antennae
    mirror_x(limb, (0.04, -0.1, 0.9), (0.15, -0.25, 1.1), 0.006, "orange", ends=False, seg=6)


def R04():
    # Crocodile with a watermelon body.
    ball((0, 0.02, 0.38), (0.22, 0.24, 0.28), "melon_rind")
    for i in range(8):
        a = math.radians(i * 45)
        ball((math.cos(a) * 0.17, 0.02 + math.sin(a) * 0.19, 0.38), (0.035, 0.035, 0.27), "dark_green", rot=(0, 0, i * 45))
    ball((0, -0.17, 0.4), (0.16, 0.08, 0.2), "watermelon")
    for p in ((-0.06, 0.45), (0.05, 0.36), (0.0, 0.52), (0.07, 0.48), (-0.05, 0.33)):
        ball((p[0], -0.245, p[1]), (0.012, 0.006, 0.02), "black")
    # croc head on top
    ball((0, -0.02, 0.72), (0.15, 0.17, 0.1), "croc")
    ball((0, -0.2, 0.68), (0.11, 0.17, 0.06), "croc")
    ball((0, -0.2, 0.655), (0.1, 0.16, 0.03), "croc_belly")
    for i in range(6):
        mirror_x(cyl, (0.085, -0.1 - i * 0.045, 0.665), 0.01, 0.025, "eye_white", r2=0.001, rot=(180, 0, 0), seg=6)
    mirror_x(ball, (0.08, -0.04, 0.8), 0.055, "croc")
    mirror_x(eye, (0.08, -0.07, 0.82), 0.045, (0.03, -1, 0.1))
    mirror_x(ball, (0.03, -0.35, 0.72), 0.012, "dark_green")
    mirror_x(limb, (0.09, 0, 0.14), (0.11, -0.02, 0.04), 0.045, "croc")
    shoes(0.11, -0.03, "croc", (0.06, 0.1, 0.035))
    mirror_x(limb, (0.21, -0.02, 0.42), (0.3, -0.08, 0.32), 0.035, "croc")
    limb((0, 0.22, 0.25), (0, 0.42, 0.06), 0.06, "croc", r1=0.02)


def R05():
    # Golden bell with a face, clapper legs.
    cyl((0, 0, 0.46), 0.26, 0.5, "gold", r2=0.14, seg=24)
    ball((0, 0, 0.73), (0.15, 0.15, 0.08), "gold")
    torus((0, 0, 0.22), 0.26, 0.035, "gold")
    torus((0, 0, 0.82), 0.04, 0.015, "gold", rot=(90, 0, 0))
    face(0.5, -0.215, eye_r=0.065, spread=0.085)
    mirror_x(ball, (0.15, -0.2, 0.42), (0.03, 0.01, 0.02), "blush")
    mirror_x(limb, (0.06, 0, 0.2), (0.08, -0.01, 0.06), 0.035, "dark_grey")
    mirror_x(ball, (0.08, -0.03, 0.045), (0.06, 0.09, 0.045), "dark_grey")
    mirror_x(limb, (0.2, -0.02, 0.45), (0.32, -0.06, 0.55), 0.03, "gold")
    mirror_x(ball, (0.33, -0.06, 0.56), 0.04, "white")


def R06():
    # Goose head and neck on a small jet body with wings.
    limb((0, 0.2, 0.32), (0, -0.2, 0.32), 0.12, "grey", r1=0.1)
    cyl((0, 0.3, 0.32), 0.1, 0.12, "dark_grey", rot=(90, 0, 0))
    cyl((0, 0.36, 0.32), 0.08, 0.02, "orange", rot=(90, 0, 0))
    mirror_x(box, (0.28, 0.02, 0.32), (0.22, 0.09, 0.015), "steel", rot=(0, 5, -15), bevel=0.01)
    box((0, 0.25, 0.48), (0.012, 0.08, 0.12), "steel", rot=(-20, 0, 0), bevel=0.01)
    mirror_x(box, (0.1, 0.26, 0.36), (0.09, 0.05, 0.01), "steel", bevel=0.008)
    ball((0, -0.12, 0.42), (0.07, 0.1, 0.05), "sky")                   # canopy
    mirror_x(limb, (0.05, 0, 0.2), (0.07, -0.01, 0.04), 0.03, "orange")
    shoes(0.07, -0.03, "orange", (0.06, 0.09, 0.025))
    # goose neck + head
    limb((0, -0.2, 0.4), (0, -0.25, 0.78), 0.06, "white", r1=0.05)
    ball((0, -0.25, 0.84), (0.09, 0.11, 0.09), "white")
    ball((0, -0.37, 0.82), (0.045, 0.08, 0.03), "orange")
    mirror_x(eye, (0.06, -0.32, 0.87), 0.035, (0.3, -1, 0.1))



def E01():
    # Tree-trunk monkey: trunk body, big monkey face, leafy crown, huge feet.
    cyl((0, 0, 0.42), 0.17, 0.56, "brown", r2=0.15)
    for i in range(6):
        a = math.radians(i * 60 + 10)
        limb((math.cos(a) * 0.165, math.sin(a) * 0.165, 0.16), (math.cos(a) * 0.15, math.sin(a) * 0.15, 0.66), 0.015, "dark_brown", ends=False)
    ball((0, -0.12, 0.55), (0.13, 0.06, 0.12), "tan")
    mirror_x(eye, (0.055, -0.17, 0.6), 0.05, (0.05, -1, 0))
    ball((0, -0.18, 0.5), (0.06, 0.03, 0.035), "dark_brown")
    mirror_x(ball, (0.17, -0.02, 0.6), (0.04, 0.03, 0.05), "tan")
    for i in range(7):
        a = math.radians(i * 51)
        ball((math.cos(a) * 0.13, math.sin(a) * 0.12, 0.78 + (i % 2) * 0.05), 0.12, "green" if i % 2 else "dark_green")
    ball((0, 0, 0.9), 0.13, "lime")
    mirror_x(limb, (0.15, 0, 0.45), (0.33, -0.04, 0.6), 0.03, "brown", r1=0.02)
    mirror_x(ball, (0.34, -0.04, 0.62), (0.05, 0.03, 0.03), "green", rot=(0, 30, 0))
    mirror_x(limb, (0.07, 0, 0.15), (0.09, -0.02, 0.05), 0.04, "brown")
    mirror_x(ball, (0.11, -0.1, 0.04), (0.09, 0.17, 0.04), "skin")
    for t in (-0.05, 0, 0.05):
        mirror_x(ball, (0.11 + t, -0.26, 0.04), 0.025, "skin")


def E02():
    # Chimp inside a half-peeled banana.
    ball((0, 0, 0.45), (0.17, 0.15, 0.34), "banana")
    for i in range(4):
        a = math.radians(i * 90 + 45)
        ball((math.cos(a) * 0.15, math.sin(a) * 0.13, 0.22), (0.07, 0.04, 0.22), "yellow", rot=(math.sin(a) * 20, -math.cos(a) * 20, i * 90 + 45))
    cyl((0, 0, 0.08), 0.06, 0.08, "brown", r2=0.04)
    ball((0, 0, 0.82), 0.04, "brown")
    ball((0, -0.08, 0.6), (0.14, 0.1, 0.15), "brown")
    ball((0, -0.15, 0.56), (0.1, 0.06, 0.09), "tan")
    mirror_x(ball, (0.14, -0.06, 0.63), (0.05, 0.03, 0.05), "tan")
    mirror_x(eye, (0.05, -0.17, 0.64), 0.045, (0.05, -1, 0))
    ball((0, -0.21, 0.53), (0.05, 0.02, 0.02), "dark_red")
    mirror_x(limb, (0.13, -0.08, 0.45), (0.25, -0.12, 0.35), 0.035, "brown")
    mirror_x(limb, (0.06, 0, 0.12), (0.09, -0.02, 0.04), 0.035, "brown")
    shoes(0.09, -0.03, "dark_brown")


def E03():
    # Coffee cup ninja: cup head-body, black headband, two little katanas on the back.
    cyl((0, 0, 0.5), 0.2, 0.46, "white", r2=0.23)
    cyl((0, 0, 0.735), 0.215, 0.01, "coffee")
    ball((0, 0, 0.76), (0.15, 0.15, 0.06), "foam")
    torus((0.25, 0, 0.52), 0.08, 0.022, "white", rot=(90, 0, 0))
    cyl((0, 0, 0.62), 0.215, 0.08, "black", r2=0.225)
    limb((0.1, 0.21, 0.62), (0.18, 0.35, 0.5), 0.015, "black", ends=False)
    limb((0.1, 0.21, 0.62), (0.22, 0.32, 0.58), 0.015, "black", ends=False)
    box((0, -0.2, 0.48), (0.16, 0.012, 0.05), "black", bevel=0.01)
    mirror_x(eye, (0.075, -0.205, 0.48), 0.04, (0, -1, 0), pupil=0.6, shine=True)
    mirror_x(box, (0.075, -0.235, 0.53), (0.045, 0.006, 0.008), "black", rot=(0, -12, 0))
    for s in (1, -1):
        limb((0.12 * s, 0.2, 0.3), (-0.12 * s, 0.22, 0.85), 0.012, "silver", ends=False)
        box((-0.03 * s, 0.21, 0.43 + 0.0), (0.03, 0.01, 0.01), "gold", rot=(0, 25 * s, 0))
    mirror_x(limb, (0.2, -0.02, 0.45), (0.3, -0.1, 0.32), 0.03, "skin")
    mirror_x(limb, (0.08, 0, 0.27), (0.1, -0.02, 0.05), 0.035, "black")
    shoes(0.1, -0.03, "black")


def E04():
    # Fridge-bodied camel: fridge box, camel neck+head, humps on top, boots.
    box((0, 0, 0.42), (0.17, 0.15, 0.26), "white", bevel=0.03)
    box((0, -0.152, 0.5), (0.16, 0.004, 0.003), "grey")
    box((0.12, -0.165, 0.42), (0.012, 0.015, 0.08), "silver", bevel=0.005)
    ball((0.0, 0.05, 0.72), (0.09, 0.08, 0.08), "tan")
    ball((0.0, -0.06, 0.72), (0.08, 0.07, 0.07), "tan")
    limb((0, -0.1, 0.62), (0, -0.2, 0.86), 0.05, "tan", r1=0.045)
    ball((0, -0.25, 0.9), (0.08, 0.13, 0.08), "tan")
    ball((0, -0.36, 0.88), (0.05, 0.04, 0.045), "peach")
    mirror_x(eye, (0.055, -0.27, 0.94), 0.035, (0.2, -1, 0.1))
    mirror_x(ball, (0.07, -0.18, 0.98), (0.02, 0.01, 0.04), "tan", rot=(0, 30, 0))
    mirror_x(limb, (0.11, 0.05, 0.17), (0.12, 0.04, 0.04), 0.04, "tan")
    mirror_x(limb, (0.11, -0.08, 0.17), (0.12, -0.09, 0.04), 0.04, "tan")
    mirror_x(ball, (0.12, 0.03, 0.03), (0.05, 0.08, 0.03), "brown")
    mirror_x(ball, (0.12, -0.1, 0.03), (0.05, 0.08, 0.03), "brown")
    for p in ((-0.08, 0.6), (0.05, 0.33)):
        box((p[0], -0.153, p[1]), (0.03, 0.003, 0.03), "red", bevel=0.01)


def E05():
    # Cartoon bomb with fuse spark, face and little boots.
    ball((0, 0, 0.42), 0.3, "night")
    cyl((0, 0, 0.74), 0.07, 0.07, "steel")
    limb((0, 0, 0.78), (0.06, -0.02, 0.88), 0.012, "tan", ends=False)
    limb((0.06, -0.02, 0.88), (0.12, -0.03, 0.92), 0.012, "tan", ends=False)
    ball((0.13, -0.03, 0.93), 0.04, "yellow")
    for i in range(5):
        a = math.radians(i * 72)
        limb((0.13, -0.03, 0.93), (0.13 + math.cos(a) * 0.07, -0.03, 0.93 + math.sin(a) * 0.07), 0.008, "orange", r1=0.002, ends=False)
    ball((-0.1, -0.2, 0.6), (0.06, 0.03, 0.04), "steel", rot=(0, 30, 0))
    face(0.45, -0.28, eye_r=0.07, spread=0.1, mouth_color="dark_red")
    mirror_x(box, (0.1, -0.285, 0.55), (0.05, 0.008, 0.01), "black", rot=(0, -15, 0))
    mirror_x(limb, (0.25, -0.05, 0.4), (0.36, -0.1, 0.32), 0.03, "night")
    mirror_x(ball, (0.37, -0.1, 0.31), 0.04, "white")
    mirror_x(limb, (0.1, 0, 0.15), (0.12, -0.01, 0.05), 0.035, "night")
    shoes(0.12, -0.03, "red")


def E06():
    # Croissant captain: curved croissant body, captain hat, little moustache.
    for i in range(7):
        t = (i - 3) / 3.0
        r = 0.16 - abs(t) * 0.07
        ball((t * 0.28, 0.0, 0.42 + abs(t) ** 2 * -0.1), (r * 0.8, r, r), "gold" if i % 2 == 0 else "orange")
    face(0.47, -0.15, eye_r=0.055, spread=0.07, mouth=False)
    mirror_x(ball, (0.04, -0.16, 0.4), (0.05, 0.015, 0.018), "dark_brown", rot=(0, -15, 0))
    cyl((0, 0, 0.6), 0.15, 0.06, "white")
    cyl((0, 0, 0.66), 0.17, 0.07, "navy", r2=0.19)
    cyl((0, -0.06, 0.6), 0.13, 0.015, "black", rot=(-20, 0, 0))
    ball((0, -0.17, 0.665), (0.035, 0.01, 0.025), "gold")
    mirror_x(limb, (0.08, 0, 0.3), (0.1, -0.01, 0.05), 0.035, "navy")
    shoes(0.1, -0.03, "black")
    limb((0.33, -0.02, 0.38), (0.42, -0.08, 0.5), 0.03, "white")
    limb((-0.33, -0.02, 0.38), (-0.38, -0.1, 0.3), 0.03, "white")



def L01():
    # Ballerina with a cappuccino-cup head, pink tutu, on tiptoe.
    mirror_x(limb, (0.05, 0, 0.42), (0.04, 0, 0.06), 0.03, "skin", r1=0.022)
    mirror_x(cyl, (0.04, -0.005, 0.03), 0.025, 0.06, "pink", r2=0.01)
    for i in range(14):
        a = math.radians(i * 360 / 14)
        ball((math.cos(a) * 0.14, math.sin(a) * 0.14, 0.44), (0.12, 0.05, 0.035), "hot_pink" if i % 2 else "pink", rot=(0, 10, i * 360 / 14))
    ball((0, 0, 0.53), (0.1, 0.08, 0.13), "pink")
    limb((0, 0, 0.6), (0, 0, 0.68), 0.04, "skin")
    mirror_x(limb, (0.09, 0, 0.6), (0.2, -0.02, 0.8), 0.022, "skin")
    limb((0.2, -0.02, 0.8), (0.04, -0.02, 0.95), 0.02, "skin")
    limb((-0.2, -0.02, 0.8), (-0.04, -0.02, 0.95), 0.02, "skin")
    cyl((0, 0, 0.8), 0.13, 0.22, "white", r2=0.16)
    cyl((0, 0, 0.91), 0.15, 0.01, "coffee")
    ball((0, 0, 0.92), (0.13, 0.13, 0.04), "foam")
    torus((0.17, 0, 0.8), 0.055, 0.016, "white", rot=(90, 0, 0))
    mirror_x(eye, (0.055, -0.135, 0.81), 0.045, (0.05, -1, 0))
    ball((0, -0.155, 0.74), (0.03, 0.01, 0.012), "red")
    mirror_x(ball, (0.1, -0.12, 0.76), (0.025, 0.01, 0.015), "blush")
    torus((0, 0, 0.7), 0.13, 0.012, "pink")


def L02():
    # Crocodile-headed bomber plane: fuselage, wings, propellers, croc head at the nose.
    limb((0, 0.3, 0.42), (0, -0.15, 0.42), 0.13, "olive", r1=0.14)
    mirror_x(box, (0.32, 0.0, 0.42), (0.26, 0.11, 0.02), "olive", rot=(0, 4, 0), bevel=0.015)
    box((0, 0.33, 0.6), (0.015, 0.08, 0.14), "olive", rot=(-15, 0, 0), bevel=0.01)
    mirror_x(box, (0.12, 0.34, 0.45), (0.11, 0.06, 0.012), "olive", bevel=0.01)
    for s in (1, -1):
        cyl((0.32 * s, -0.08, 0.4), 0.05, 0.12, "dark_grey", rot=(90, 0, 0))
        cyl((0.32 * s, -0.15, 0.4), 0.018, 0.03, "grey", rot=(90, 0, 0))
        box((0.32 * s, -0.16, 0.4), (0.13, 0.006, 0.015), "charcoal", rot=(0, 30 * s, 0))
    mirror_x(cyl, (0.07, 0.05, 0.26), 0.035, 0.14, "dark_grey", rot=(90, 0, 0), r2=0.02)
    ball((0, 0.1, 0.56), (0.07, 0.09, 0.05), "sky")
    # croc head
    ball((0, -0.24, 0.45), (0.14, 0.12, 0.11), "croc")
    ball((0, -0.42, 0.42), (0.1, 0.16, 0.055), "croc")
    ball((0, -0.42, 0.395), (0.09, 0.15, 0.025), "croc_belly")
    for i in range(6):
        mirror_x(cyl, (0.078, -0.33 - i * 0.04, 0.405), 0.01, 0.025, "eye_white", r2=0.001, rot=(180, 0, 0), seg=6)
    mirror_x(ball, (0.07, -0.27, 0.54), 0.05, "croc")
    mirror_x(eye, (0.07, -0.3, 0.56), 0.04, (0.05, -1, 0.1))
    # landing legs
    mirror_x(limb, (0.08, 0.0, 0.3), (0.1, -0.02, 0.05), 0.03, "croc")
    shoes(0.1, -0.04, "croc", (0.055, 0.1, 0.03))


def L03():
    # Cow head on a Saturn planet with a tilted ring and legs.
    ball((0, 0, 0.45), 0.24, "orange")
    for z, col in ((0.38, "peach"), (0.5, "cream"), (0.58, "rust")):
        torus((0, 0, z), math.sqrt(max(0.0001, 0.24 ** 2 - (z - 0.45) ** 2)), 0.012, col)
    torus((0, 0, 0.45), 0.38, 0.03, "tan", rot=(14, 8, 0), seg=36, mseg=8)
    torus((0, 0, 0.45), 0.33, 0.02, "cream", rot=(14, 8, 0), seg=36, mseg=8)
    ball((0, -0.06, 0.78), (0.15, 0.13, 0.13), "white")
    ball((0.06, -0.12, 0.85), (0.06, 0.04, 0.05), "black")
    ball((0, -0.18, 0.72), (0.1, 0.06, 0.06), "pink")
    mirror_x(ball, (0.04, -0.235, 0.72), 0.012, "dark_red")
    mirror_x(eye, (0.06, -0.15, 0.82), 0.04, (0.05, -1, 0))
    mirror_x(cyl, (0.12, 0, 0.9), 0.02, 0.1, "cream", r2=0.008, rot=(0, 40, 0))
    mirror_x(ball, (0.16, -0.02, 0.8), (0.06, 0.02, 0.03), "white", rot=(0, -20, 0))
    mirror_x(limb, (0.08, 0, 0.24), (0.1, -0.01, 0.05), 0.035, "white")
    shoes(0.1, -0.02, "black", (0.05, 0.07, 0.035))


def L04():
    # Beaver bandit wrapped in a burrito, with a bandit mask and hat.
    ball((0, 0, 0.36), (0.18, 0.16, 0.3), "tan")
    for z in (0.18, 0.32, 0.46):
        torus((0, 0, z), 0.165 - abs(z - 0.32) * 0.2, 0.015, "wood")
    ball((0, -0.12, 0.6), (0.1, 0.06, 0.05), "green")
    ball((0, -0.12, 0.56), (0.08, 0.05, 0.04), "red")
    ball((0, -0.02, 0.76), (0.15, 0.14, 0.13), "brown")
    ball((0, -0.13, 0.71), (0.08, 0.05, 0.05), "tan")
    box((0.018, -0.17, 0.66), (0.014, 0.006, 0.024), "eye_white", bevel=0.004)
    box((-0.018, -0.17, 0.66), (0.014, 0.006, 0.024), "eye_white", bevel=0.004)
    ball((0, -0.18, 0.73), (0.025, 0.015, 0.018), "black")
    box((0, -0.12, 0.8), (0.14, 0.03, 0.035), "black", bevel=0.015)
    mirror_x(eye, (0.055, -0.14, 0.8), 0.038, (0.05, -1, 0))
    mirror_x(ball, (0.12, 0.0, 0.86), 0.035, "dark_brown")
    cyl((0, 0, 0.88), 0.25, 0.02, "dark_brown")
    cyl((0, 0, 0.93), 0.11, 0.1, "dark_brown", r2=0.09)
    torus((0, 0, 0.9), 0.105, 0.012, "red")
    box((0, 0.2, 0.15), (0.11, 0.09, 0.02), "dark_brown", rot=(-30, 0, 0), bevel=0.02)
    mirror_x(limb, (0.08, 0, 0.12), (0.09, -0.02, 0.04), 0.035, "brown")
    shoes(0.09, -0.03, "dark_brown")


def M01():
    # Shark standing on three legs in blue sneakers.
    ball((0, 0.02, 0.55), (0.15, 0.36, 0.17), "shark", rot=(-20, 0, 0))
    ball((0, -0.06, 0.5), (0.12, 0.3, 0.1), "shark_belly", rot=(-20, 0, 0))
    box((0, 0.1, 0.78), (0.015, 0.08, 0.1), "shark", rot=(-25, 0, 0), bevel=0.012)
    ball((0, 0.4, 0.78), (0.02, 0.07, 0.12), "shark", rot=(-30, 0, 0))
    mirror_x(ball, (0.15, -0.05, 0.47), (0.12, 0.05, 0.02), "shark", rot=(0, 30, 20))
    ball((0, -0.3, 0.42), (0.09, 0.05, 0.02), "dark_red", rot=(-20, 0, 0))
    for i in range(7):
        x = -0.07 + i * 0.023
        cyl((x, -0.31, 0.45), 0.008, 0.02, "eye_white", r2=0.001, rot=(160, 0, 0), seg=6)
    mirror_x(eye, (0.09, -0.24, 0.6), 0.045, (0.3, -1, 0.05))
    for x, y in ((0.1, -0.05), (-0.1, -0.05), (0.0, 0.15)):
        limb((x, y, 0.42), (x * 1.1, y, 0.06), 0.03, "skin")
        ball((x * 1.1, y - 0.03, 0.04), (0.06, 0.1, 0.045), "blue")
        box((x * 1.1, y - 0.03, 0.008), (0.058, 0.095, 0.008), "white", bevel=0.006)
        ball((x * 1.1, y - 0.09, 0.05), (0.03, 0.03, 0.02), "white")


def M02():
    # Tall wooden log man with a baseball bat and wide eyes.
    cyl((0, 0, 0.47), 0.17, 0.66, "wood")
    cyl((0, 0, 0.805), 0.16, 0.01, "tan")
    for r in (0.12, 0.07, 0.03):
        torus((0, 0, 0.81), r, 0.006, "brown")
    for i in range(10):
        a = math.radians(i * 36 + 5)
        limb((math.cos(a) * 0.168, math.sin(a) * 0.168, 0.18), (math.cos(a) * 0.168, math.sin(a) * 0.168, 0.78), 0.007, "brown", ends=False)
    mirror_x(eye, (0.07, -0.16, 0.6), 0.065, (0.0, -1, 0.0), pupil=0.4)
    ball((0, -0.17, 0.47), (0.06, 0.012, 0.025), "dark_brown")
    mirror_x(box, (0.07, -0.172, 0.69), (0.05, 0.008, 0.01), "dark_brown", rot=(0, -12, 0))
    mirror_x(limb, (0.17, -0.02, 0.5), (0.26, -0.08, 0.36), 0.03, "wood")
    limb((0.26, -0.1, 0.35), (0.3, -0.25, 0.8), 0.025, "tan", r1=0.05)
    mirror_x(limb, (0.08, 0, 0.15), (0.09, -0.01, 0.04), 0.035, "wood")
    shoes(0.09, -0.03, "dark_brown")


BUILDERS = {"SEC01": SEC01, "C01": C01, "C02": C02, "C03": C03, "C04": C04, "C05": C05,
            "R01": R01, "R02": R02, "R03": R03, "R04": R04, "R05": R05, "R06": R06,
            "E01": E01, "E02": E02, "E03": E03, "E04": E04, "E05": E05, "E06": E06,
            "L01": L01, "L02": L02, "L03": L03, "L04": L04, "M01": M01, "M02": M02}
