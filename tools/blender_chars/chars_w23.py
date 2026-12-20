# World 2 (Tropical Beach) and World 3 (Frozen Peaks) characters. Keys only; names in data/brainrots.json.
from bt_kit import *
from bt_kit import _mesh_from_bm, _finish
from chars_w1 import face, shoes


# ---------------- world 2: beach ----------------

def W2R01():
    # Coconut with a straw, sunglasses and flip-flops.
    ball((0, 0, 0.42), (0.26, 0.26, 0.3), "coconut")
    ball((0, 0, 0.66), (0.2, 0.2, 0.09), "cream")
    limb((0.06, 0.0, 0.66), (0.14, 0.05, 0.95), 0.015, "hot_pink", ends=False)
    limb((0.14, 0.05, 0.95), (0.22, 0.05, 0.98), 0.015, "hot_pink", ends=False)
    box((0, -0.235, 0.5), (0.17, 0.02, 0.045), "black", bevel=0.02)
    mirror_x(ball, (0.08, -0.25, 0.5), (0.065, 0.02, 0.05), "night")
    ball((0, -0.25, 0.37), (0.06, 0.02, 0.025), "dark_red")
    mirror_x(limb, (0.1, 0, 0.15), (0.11, -0.01, 0.04), 0.035, "skin")
    mirror_x(box, (0.11, -0.04, 0.01), (0.06, 0.1, 0.01), "lime", bevel=0.008)
    mirror_x(limb, (0.25, -0.02, 0.45), (0.34, -0.08, 0.35), 0.03, "skin")


def W2R02():
    # Penguin surfer holding a surfboard.
    ball((0, 0, 0.42), (0.2, 0.18, 0.32), "night")
    ball((0, -0.08, 0.4), (0.15, 0.12, 0.26), "white")
    ball((0, -0.02, 0.76), (0.16, 0.15, 0.14), "night")
    mirror_x(eye, (0.065, -0.12, 0.8), 0.05, (0.05, -1, 0))
    ball((0, -0.17, 0.74), (0.05, 0.07, 0.025), "orange")
    mirror_x(ball, (0.2, 0, 0.45), (0.04, 0.08, 0.17), "night", rot=(0, -20, 0))
    shoes(0.08, -0.04, "orange", (0.07, 0.1, 0.03))
    box((0.33, 0.05, 0.5), (0.06, 0.012, 0.42), "cyan", rot=(0, 10, 0), bevel=0.04)
    box((0.33, 0.04, 0.5), (0.065, 0.006, 0.03), "hot_pink", rot=(0, 10, 0), bevel=0.003)
    torus((0, 0, 0.66), 0.13, 0.02, "red")


def W2E01():
    # Crab with maracas.
    ball((0, 0, 0.36), (0.3, 0.22, 0.16), "red")
    ball((0, -0.03, 0.3), (0.26, 0.18, 0.1), "coral")
    for s in (1, -1):
        limb((0.08 * s, -0.08, 0.46), (0.1 * s, -0.1, 0.62), 0.02, "red")
        eye((0.1 * s, -0.11, 0.66), 0.05, (0.1 * s, -1, 0.1))
        for i in range(3):
            limb((0.24 * s, 0.03 - i * 0.07, 0.3), (0.36 * s, 0.03 - i * 0.07, 0.05), 0.022, "red")
        limb((0.28 * s, -0.05, 0.4), (0.4 * s, -0.1, 0.56), 0.03, "red")
        limb((0.4 * s, -0.1, 0.56), (0.42 * s, -0.12, 0.74), 0.012, "wood", ends=False)
        ball((0.42 * s, -0.12, 0.8), (0.06, 0.06, 0.08), "yellow" if s > 0 else "green")
    face(0.36, -0.2, eye_r=0.0001, spread=0.0, mouth=True, mouth_w=0.06)


def W2E02():
    # Pineapple drummer: pineapple body, leafy crown, bongo drum.
    ball((0, 0, 0.42), (0.2, 0.2, 0.3), "yellow")
    for i in range(6):
        for j in range(4):
            a = math.radians(i * 60 + j * 30)
            z = 0.22 + j * 0.12
            ball((math.cos(a) * 0.19, math.sin(a) * 0.19, z), 0.02, "gold", seg=6, rings=4)
    for i in range(7):
        a = math.radians(i * 51)
        limb((0, 0, 0.7), (math.cos(a) * 0.12, math.sin(a) * 0.12, 0.98), 0.035, "green" if i % 2 else "dark_green", r1=0.008)
    face(0.5, -0.19, eye_r=0.06, spread=0.08)
    mirror_x(limb, (0.08, 0, 0.15), (0.09, -0.01, 0.04), 0.035, "skin")
    shoes(0.09, -0.02, "teal")
    cyl((0, -0.32, 0.36), 0.1, 0.2, "wood", r2=0.08)
    cyl((0, -0.32, 0.465), 0.1, 0.01, "cream")
    mirror_x(limb, (0.19, -0.05, 0.42), (0.1, -0.3, 0.5), 0.03, "skin")


def W2L01():
    # Dolphin with a cocktail glass and umbrella.
    ball((0, 0, 0.5), (0.17, 0.2, 0.34), "sky", rot=(-10, 0, 0))
    ball((0, -0.08, 0.45), (0.13, 0.14, 0.27), "shark_belly", rot=(-10, 0, 0))
    ball((0, -0.24, 0.74), (0.05, 0.1, 0.04), "sky", rot=(-20, 0, 0))
    box((0, 0.12, 0.72), (0.015, 0.07, 0.09), "sky", rot=(-20, 0, 0), bevel=0.01)
    mirror_x(eye, (0.08, -0.15, 0.74), 0.045, (0.2, -1, 0))
    ball((0, -0.2, 0.62), (0.06, 0.02, 0.02), "dark_red")
    mirror_x(ball, (0.17, -0.02, 0.45), (0.1, 0.04, 0.03), "sky", rot=(0, 40, 10))
    ball((0, 0.15, 0.1), (0.16, 0.06, 0.04), "sky")
    cyl((0.27, -0.1, 0.42), 0.06, 0.09, "ice", r2=0.08)
    cyl((0.27, -0.1, 0.37), 0.01, 0.06, "ice")
    cyl((0.27, -0.1, 0.46), 0.07, 0.02, "hot_pink")
    limb((0.27, -0.1, 0.46), (0.3, -0.12, 0.62), 0.005, "wood", ends=False)
    cyl((0.3, -0.12, 0.64), 0.09, 0.05, "yellow", r2=0.005)


def W2L02():
    # Shark under a beach umbrella, in swim shorts.
    ball((0, 0.0, 0.48), (0.18, 0.2, 0.3), "steel")
    ball((0, -0.08, 0.44), (0.14, 0.14, 0.24), "shark_belly")
    box((0, 0.1, 0.78), (0.015, 0.08, 0.1), "steel", rot=(-25, 0, 0), bevel=0.012)
    mirror_x(eye, (0.08, -0.15, 0.62), 0.045, (0.2, -1, 0))
    ball((0, -0.19, 0.52), (0.09, 0.03, 0.025), "dark_red")
    for i in range(7):
        cyl((-0.06 + i * 0.02, -0.205, 0.54), 0.007, 0.018, "eye_white", r2=0.001, rot=(180, 0, 0), seg=6)
    cyl((0, 0, 0.25), 0.19, 0.12, "orange")
    mirror_x(limb, (0.08, 0, 0.2), (0.09, -0.01, 0.04), 0.035, "steel")
    shoes(0.09, -0.02, "yellow", (0.06, 0.09, 0.02))
    limb((0.22, -0.02, 0.45), (0.3, -0.05, 0.4), 0.03, "steel")
    limb((0.3, -0.05, 0.3), (0.3, -0.05, 1.05), 0.012, "white", ends=False)
    cyl((0.3, -0.05, 1.03), 0.36, 0.14, "red", r2=0.01, seg=16)
    cyl((0.3, -0.05, 1.0), 0.33, 0.02, "white", seg=16)


def W2M01():
    # Octopus with tiki mask and ukulele.
    ball((0, 0.02, 0.62), (0.24, 0.24, 0.26), "magenta")
    for i in range(8):
        a = math.radians(i * 45 + 22)
        p0 = (math.cos(a) * 0.15, math.sin(a) * 0.15, 0.42)
        p1 = (math.cos(a) * 0.32, math.sin(a) * 0.32, 0.05)
        limb(p0, p1, 0.05, "magenta", r1=0.02)
        ball(p1, 0.03, "pink")
    box((0, -0.22, 0.6), (0.14, 0.03, 0.18), "wood", bevel=0.03)
    mirror_x(box, (0.06, -0.25, 0.66), (0.04, 0.01, 0.03), "night", bevel=0.01)
    mirror_x(ball, (0.06, -0.26, 0.66), 0.02, "yellow")
    box((0, -0.255, 0.5), (0.08, 0.01, 0.03), "white", bevel=0.01)
    for i in range(5):
        a = math.radians(-60 + i * 30)
        limb((math.sin(a) * 0.12, 0.0, 0.8 + math.cos(a) * 0.05), (math.sin(a) * 0.2, 0.02, 0.95 + math.cos(a) * 0.08), 0.02, "green", r1=0.005)
    ball((0.28, -0.18, 0.4), (0.09, 0.03, 0.11), "tan")
    limb((0.28, -0.18, 0.48), (0.26, -0.16, 0.72), 0.018, "dark_brown")


def W2M02():
    # Cockatoo shaped like a lava lamp.
    cyl((0, 0, 0.1), 0.17, 0.2, "silver", r2=0.11)
    cyl((0, 0, 0.5), 0.11, 0.6, "lavender", r2=0.15)
    for z, r in ((0.35, 0.07), (0.55, 0.05), (0.68, 0.06)):
        ball((0.02, -0.04, z), r, "hot_pink")
    cyl((0, 0, 0.84), 0.15, 0.08, "silver", r2=0.09)
    ball((0, -0.02, 0.98), (0.12, 0.12, 0.12), "white")
    for i in range(5):
        limb((0, 0.02, 1.05), (-0.06 + i * 0.03, 0.08, 1.26 - abs(i - 2) * 0.03), 0.018, "yellow", r1=0.006)
    ball((0, -0.13, 0.96), (0.035, 0.05, 0.045), "dark_grey", rot=(30, 0, 0))
    mirror_x(eye, (0.055, -0.09, 1.01), 0.035, (0.2, -1, 0))
    mirror_x(ball, (0.14, 0, 0.6), (0.04, 0.07, 0.15), "white", rot=(0, -15, 0))


# ---------------- world 3: snow ----------------

def W3R01():
    # Snowman with carrot nose and scarf.
    ball((0, 0, 0.2), 0.2, "snow")
    ball((0, 0, 0.5), 0.16, "snow")
    ball((0, 0, 0.75), 0.13, "snow")
    torus((0, 0, 0.64), 0.1, 0.03, "red")
    box((0.08, -0.1, 0.55), (0.03, 0.015, 0.08), "red", rot=(0, -10, 0), bevel=0.01)
    cyl((0, -0.16, 0.74), 0.025, 0.1, "orange", rot=(90, 0, 0), r2=0.003)
    mirror_x(eye, (0.05, -0.11, 0.8), 0.035, (0, -1, 0), pupil=0.7)
    for z in (0.48, 0.38):
        ball((0, -0.16, z), 0.018, "black")
    cyl((0, 0, 0.88), 0.12, 0.02, "black")
    cyl((0, 0, 0.95), 0.08, 0.13, "black")
    mirror_x(limb, (0.14, 0, 0.52), (0.3, -0.03, 0.65), 0.012, "dark_brown", ends=False)


def W3R02():
    # Ice-cream gelato scoop creature on a cone.
    cyl((0, 0, 0.25), 0.03, 0.42, "tan", r2=0.16, rot=(0, 0, 0))
    for i in range(6):
        a = math.radians(i * 60)
        limb((math.cos(a) * 0.03, math.sin(a) * 0.03, 0.06), (math.cos(a) * 0.16, math.sin(a) * 0.16, 0.45), 0.006, "wood", ends=False)
    ball((0, 0, 0.6), 0.2, "mint")
    ball((0, 0, 0.82), 0.15, "pink")
    ball((0, 0, 0.98), 0.04, "red")
    for p in ((0.1, 0.7), (-0.12, 0.66), (0.05, 0.88), (-0.06, 0.9)):
        box((p[0], -0.15, p[1]), (0.02, 0.005, 0.006), "chocolate", rot=(0, p[0] * 300, 0))
    face(0.62, -0.19, eye_r=0.05, spread=0.07, mouth_w=0.035)
    mirror_x(limb, (0.18, -0.02, 0.58), (0.28, -0.08, 0.5), 0.025, "mint")


def W3E01():
    # Polar bear cub sitting in an igloo hood.
    ball((0, 0, 0.32), (0.24, 0.22, 0.3), "snow")
    ball((0, -0.12, 0.28), (0.15, 0.1, 0.18), "cream")
    ball((0, -0.02, 0.7), (0.18, 0.16, 0.16), "snow")
    mirror_x(ball, (0.13, 0.0, 0.84), 0.05, "snow")
    ball((0, -0.15, 0.66), (0.07, 0.05, 0.05), "cream")
    ball((0, -0.2, 0.68), (0.025, 0.015, 0.018), "black")
    mirror_x(eye, (0.07, -0.13, 0.75), 0.04, (0.05, -1, 0))
    for i in range(7):
        a = math.radians(-90 + i * 30)
        box((math.sin(a) * 0.21, math.cos(a) * 0.12 + 0.05, 0.78 + math.cos(a) * 0.05), (0.05, 0.04, 0.03), "ice", rot=(0, 0, -i * 30 + 90), bevel=0.01)
    mirror_x(ball, (0.14, -0.15, 0.06), (0.07, 0.1, 0.05), "snow")
    mirror_x(limb, (0.2, -0.05, 0.4), (0.15, -0.18, 0.3), 0.05, "snow")


def W3E02():
    # Sled with an icicle-popsicle rider.
    box((0, 0, 0.12), (0.2, 0.34, 0.025), "red", bevel=0.015)
    mirror_x(limb, (0.17, 0.3, 0.03), (0.17, -0.3, 0.03), 0.014, "silver", ends=False)
    mirror_x(torus, (0.17, -0.34, 0.08), 0.05, 0.014, "silver", rot=(0, 90, 0), seg=16, mseg=6)
    box((0, 0.05, 0.48), (0.12, 0.08, 0.32), "sky", bevel=0.08)
    box((0, 0.05, 0.62), (0.123, 0.083, 0.15), "ice", bevel=0.07)
    cyl((0, 0.05, 0.12), 0.02, 0.15, "wood")
    face(0.55, -0.03, eye_r=0.045, spread=0.055, mouth_w=0.03)
    mirror_x(limb, (0.11, 0.0, 0.42), (0.17, -0.2, 0.2), 0.025, "sky")
    torus((0, 0.05, 0.72), 0.11, 0.02, "blue")


def W3L01():
    # Yeti with spaghetti hair, holding a fork.
    ball((0, 0, 0.42), (0.24, 0.2, 0.36), "snow")
    ball((0, -0.1, 0.5), (0.15, 0.1, 0.17), "lavender")
    for i in range(14):
        a = math.radians(i * 360 / 14)
        limb((math.cos(a) * 0.12, math.sin(a) * 0.1, 0.84), (math.cos(a) * 0.26, math.sin(a) * 0.22, 0.42 + (i % 3) * 0.06), 0.014, "banana", r1=0.012)
    ball((0, 0, 0.82), (0.15, 0.13, 0.08), "banana")
    ball((0.05, -0.06, 0.88), 0.035, "red")
    mirror_x(eye, (0.06, -0.19, 0.6), 0.045, (0, -1, 0))
    ball((0, -0.2, 0.48), (0.07, 0.02, 0.035), "dark_red")
    mirror_x(cyl, (0.03, -0.205, 0.45), 0.01, 0.03, "eye_white", rot=(180, 0, 0), r2=0.001, seg=6)
    mirror_x(limb, (0.22, -0.02, 0.48), (0.33, -0.08, 0.36), 0.05, "snow")
    limb((0.33, -0.1, 0.36), (0.35, -0.12, 0.72), 0.012, "silver", ends=False)
    for dx in (-0.02, 0, 0.02):
        limb((0.35 + dx, -0.12, 0.72), (0.35 + dx, -0.12, 0.8), 0.005, "silver", ends=False)
    mirror_x(ball, (0.1, -0.08, 0.04), (0.09, 0.14, 0.05), "lavender")


def W3L02():
    # Penguin with a jetpack and goggles.
    ball((0, 0, 0.42), (0.19, 0.17, 0.32), "navy")
    ball((0, -0.08, 0.4), (0.14, 0.11, 0.25), "white")
    ball((0, -0.02, 0.76), (0.15, 0.14, 0.13), "navy")
    box((0, -0.1, 0.82), (0.15, 0.04, 0.04), "orange", bevel=0.02)
    mirror_x(ball, (0.06, -0.14, 0.82), (0.045, 0.02, 0.035), "cyan")
    mirror_x(eye, (0.06, -0.12, 0.82), 0.03, (0, -1, 0))
    ball((0, -0.16, 0.73), (0.045, 0.06, 0.02), "orange")
    mirror_x(cyl, (0.09, 0.2, 0.45), 0.06, 0.32, "silver")
    mirror_x(cyl, (0.09, 0.2, 0.24), 0.05, 0.1, "orange", r2=0.02)
    mirror_x(cyl, (0.09, 0.2, 0.14), 0.04, 0.12, "yellow", r2=0.002, rot=(180, 0, 0))
    mirror_x(ball, (0.19, 0, 0.45), (0.035, 0.07, 0.15), "navy", rot=(0, -20, 0))
    shoes(0.08, -0.04, "orange", (0.07, 0.1, 0.03))


def W3M01():
    # Chocolate mammoth with cream tusks.
    ball((0, 0.05, 0.5), (0.27, 0.3, 0.26), "chocolate")
    for i in range(5):
        ball((-0.15 + i * 0.075, 0.08, 0.74), 0.06, "cream")
    ball((0, -0.2, 0.6), (0.17, 0.14, 0.15), "chocolate")
    mirror_x(ball, (0.19, -0.13, 0.62), (0.03, 0.12, 0.13), "coffee", rot=(0, 0, 20))
    limb((0, -0.32, 0.56), (0, -0.4, 0.38), 0.055, "chocolate", r1=0.04)
    limb((0, -0.4, 0.38), (0, -0.36, 0.28), 0.04, "chocolate", r1=0.035)
    for s in (1, -1):
        limb((0.08 * s, -0.3, 0.52), (0.16 * s, -0.42, 0.42), 0.025, "cream", r1=0.02)
        limb((0.16 * s, -0.42, 0.42), (0.16 * s, -0.46, 0.55), 0.02, "cream", r1=0.008)
    mirror_x(eye, (0.08, -0.29, 0.68), 0.04, (0.05, -1, 0))
    for x, y in ((0.15, -0.12), (-0.15, -0.12), (0.15, 0.2), (-0.15, 0.2)):
        limb((x, y, 0.35), (x, y, 0.05), 0.07, "chocolate")
        cyl((x, y, 0.025), 0.075, 0.05, "coffee")
    ball((0.08, 0.1, 0.8), 0.025, "red")


def W3M02():
    # Aurora spirit: glowing ballerina-like ghost in aurora ribbons.
    ball((0, 0, 0.62), (0.16, 0.15, 0.2), "lavender")
    cyl((0, 0, 0.3), 0.27, 0.42, "teal", r2=0.12, seg=24)
    cyl((0, 0, 0.12), 0.29, 0.06, "mint", r2=0.27, seg=24)
    for i, col in enumerate(("cyan", "mint", "purple", "hot_pink")):
        torus((0, 0, 0.3 + i * 0.16), 0.24 - i * 0.03, 0.018, col, rot=(10 - i * 6, i * 5, 0))
    ball((0, -0.02, 0.88), (0.13, 0.12, 0.12), "lavender")
    mirror_x(eye, (0.05, -0.1, 0.9), 0.04, (0, -1, 0))
    ball((0, -0.125, 0.84), (0.02, 0.01, 0.01), "hot_pink")
    for i in range(5):
        a = math.radians(-60 + i * 30)
        cyl((math.sin(a) * 0.09, 0.0, 1.02 + math.cos(a) * 0.02), 0.02, 0.08, "yellow", r2=0.003, rot=(0, math.degrees(a), 0), seg=6)
    mirror_x(limb, (0.14, 0, 0.66), (0.3, -0.04, 0.82), 0.02, "lavender")


BUILDERS = {k: v for k, v in globals().items() if k.startswith("W2") or k.startswith("W3")}
