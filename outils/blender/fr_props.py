"""Décor de Fight Royal : fond de l'arène et tours (Blender 5.x, mode ligne de commande).

Rend :
  - <sortie>/arena/background.png : l'arène vue de dessus, 1620 x 780 pixels (1080 x 520 dans le jeu, x1,5)
  - <sortie>/towers/<type>_<equipe>.png : tours de princesse et du roi, en bleu et en rouge
  - <sortie>/towers/ruins.png : les ruines d'une tour détruite
  - <sortie>/buildings/<id>.png et <sortie>/cards/<id>.png : bâtiments (Phare Sombre, Nid de ronces)
  - <sortie>/cards/<id>.png : illustrations des sorts (Éclair en Chaîne, Vague Temporelle, Pluie de braises)

Les coordonnées du fond suivent celles du jeu (pixels) : voir game_to_world.
Commande :
  blender.exe -b -P outils/blender/fr_props.py -- --what arena|towers|buildings|spells|all --out jeu/art
"""
import bpy
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fr_char as fc  # noqa: E402

# Géométrie du jeu (pixels) : doit rester identique à jeu/scripts/main.gd
ARENA_W, ARENA_H = 1080.0, 520.0
ARENA_CENTER = (640.0, 300.0)
RIVER_X, RIVER_HALF = 640.0, 30.0
BRIDGES_Y = (170.0, 410.0)
TOWER_POS = {"king": (150.0, 290.0), "princess": [(260.0, 170.0), (260.0, 410.0)]}
BG_SCALE = 1.5  # pixels de l'image par pixel de jeu

GRASS = (0.38, 0.74, 0.3)
GRASS_DARK = (0.34, 0.68, 0.27)
WATER = (0.28, 0.62, 0.92)
WOOD = (0.62, 0.42, 0.22)
WOOD_DARK = (0.4, 0.26, 0.12)
STONE = (0.84, 0.76, 0.58)
BLUE = (0.2, 0.45, 0.95)
RED = (0.92, 0.25, 0.25)


def game_to_world(gx, gy, z=0.0):
    """Pixels du jeu (y vers le bas) -> unités Blender (1 unité = 100 pixels, y vers le haut)."""
    return ((gx - ARENA_CENTER[0]) / 100.0, -(gy - ARENA_CENTER[1]) / 100.0, z)


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    opts = {"what": "all", "out": "art"}
    for i, a in enumerate(argv):
        if a == "--what":
            opts["what"] = argv[i + 1]
        elif a == "--out":
            opts["out"] = argv[i + 1]
    return opts


# ---------------------------------------------------------------- fond de l'arène

def box_px(rig, cx, cy, w, h, z, color, thick=0.02, outline=False, rough=0.9):
    """Boîte posée sur le sol, définie en pixels de jeu (centre, largeur, hauteur)."""
    loc = game_to_world(cx, cy, z + thick / 2.0)
    return rig.cube(loc, (w / 200.0, h / 200.0, thick / 2.0), color, bevel=0.0, outline=outline, rough=rough)


def tree(rig, gx, gy, rnd):
    x, y, _ = game_to_world(gx, gy)
    s = rnd.uniform(0.85, 1.1)
    rig.cylinder((x, y, 0.1), 0.05 * s, 0.2, (0.45, 0.3, 0.16))
    rig.sphere((x, y, 0.3 * s), 0.19 * s, (0.2, 0.52, 0.2))
    rig.sphere((x - 0.035, y + 0.03, 0.4 * s), 0.12 * s, (0.3, 0.64, 0.28))


def build_arena(rig):
    rnd = random.Random(7)
    # herbe : bandes de tonte
    box_px(rig, 640, 300, ARENA_W, ARENA_H, 0.0, GRASS, thick=0.02)
    stripe = ARENA_W / 16.0
    for i in range(0, 16, 2):
        box_px(rig, 100 + stripe * (i + 0.5), 300, stripe, ARENA_H, 0.02, GRASS_DARK, thick=0.004)
    # chemins de pierre
    for by in BRIDGES_Y:
        box_px(rig, 640, by, ARENA_W - 240.0, 48.0, 0.03, STONE, thick=0.02, outline=True, rough=0.95)
    for kx in (150.0, 1130.0):
        x, y, _ = game_to_world(kx, 290.0)
        rig.cylinder((x, y, 0.04), 0.5, 0.02, STONE, outline=False, rough=0.95)
    # pavés décoratifs
    for _ in range(46):
        by = rnd.choice(BRIDGES_Y)
        gx = rnd.uniform(240.0, 1040.0)
        if abs(gx - RIVER_X) < 60.0:
            continue
        x, y, _ = game_to_world(gx, by + rnd.uniform(-16.0, 16.0))
        rig.sphere((x, y, 0.045), (rnd.uniform(0.04, 0.07), rnd.uniform(0.03, 0.05), 0.01), (0.7, 0.63, 0.47), outline=False)
    # rivière
    box_px(rig, RIVER_X, 300, RIVER_HALF * 2.0, ARENA_H, 0.045, WATER, thick=0.02, outline=True, rough=0.25)
    for _ in range(26):
        gy = rnd.uniform(60.0, 540.0)
        gx = RIVER_X + rnd.uniform(-14.0, 14.0)
        x, y, _ = game_to_world(gx, gy)
        rig.sphere((x, y, 0.07), (rnd.uniform(0.07, 0.12), 0.012, 0.004), (0.85, 0.95, 1.0), outline=False, rough=0.2)
    # ponts en planches
    for by in BRIDGES_Y:
        bw = RIVER_HALF * 2.0 + 16.0
        box_px(rig, RIVER_X, by, bw, 60.0, 0.06, WOOD, thick=0.05, outline=True)
        for k in range(8):
            gx = RIVER_X - bw / 2.0 + (k + 0.5) * bw / 8.0
            box_px(rig, gx, by, 2.0, 58.0, 0.11, WOOD_DARK, thick=0.006)
        for s in (-1, 1):
            box_px(rig, RIVER_X, by + 30.0 * s, bw + 6.0, 5.0, 0.11, WOOD_DARK, thick=0.07, outline=True)
            for ex in (-1, 1):
                px, py, _ = game_to_world(RIVER_X + ex * (bw / 2.0), by + 30.0 * s)
                rig.cylinder((px, py, 0.2), 0.04, 0.14, WOOD_DARK)
    # arbres sur les bords
    for gx in range(125, 1180, 62):
        if abs(gx - RIVER_X) < 55.0:
            continue
        tree(rig, gx, 58.0, rnd)
        tree(rig, gx, 543.0, rnd)
    # fleurs
    for _ in range(70):
        gx, gy = rnd.uniform(110.0, 1170.0), rnd.uniform(80.0, 520.0)
        if abs(gx - RIVER_X) < 50.0 or any(abs(gy - by) < 40.0 for by in BRIDGES_Y):
            continue
        x, y, _ = game_to_world(gx, gy)
        c = rnd.choice([(1.0, 1.0, 0.9), (1.0, 0.85, 0.3), (1.0, 0.6, 0.75)])
        rig.sphere((x, y, 0.035), 0.025, c, outline=False)


def render_arena(out):
    sc, cam = fc.setup_scene(256)
    fc.OUTLINE_WORLD_THICKNESS = 0.012
    fc.SELF_LIGHT = 0.03  # le sol reçoit sa lumière du soleil : moins d'auto-éclairage que les personnages
    for name, energy, rot in (("key", 2.0, (28, 8, -25)), ("fill", 0.35, None), ("rim", 0.0, None)):
        light = bpy.data.objects[name]
        light.data.energy = energy
        if rot:
            light.rotation_euler = tuple(math.radians(a) for a in rot)
    sc.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.3
    sc.render.resolution_x = int(ARENA_W * BG_SCALE)
    sc.render.resolution_y = int(ARENA_H * BG_SCALE)
    sc.render.film_transparent = False
    sc.world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.38, 0.74, 0.3, 1.0)
    cam.location = (0.0, 0.0, 10.0)
    cam.rotation_euler = (0.0, 0.0, 0.0)
    cam.data.ortho_scale = ARENA_W / 100.0
    cam.data.clip_end = 40.0
    rig = fc.Rig()
    build_arena(rig)
    fc.render(os.path.join(out, "arena", "background.png"))


# ---------------------------------------------------------------- tours

def build_tower(rig, kind, team_color):
    stone = (0.82, 0.78, 0.7)
    stone_dark = (0.66, 0.62, 0.56)
    gold = (1.0, 0.82, 0.2)
    if kind == "princess":
        rig.cylinder((0, 0, 0.12), 0.46, 0.24, stone_dark, rough=0.9)
        rig.cylinder((0, 0, 0.55), 0.34, 0.9, stone, rough=0.9)
        rig.cylinder((0, 0, 1.03), 0.41, 0.1, stone_dark, rough=0.9)
        for k in range(8):
            a = k * math.pi / 4.0
            rig.cube((0.37 * math.cos(a), 0.37 * math.sin(a), 1.18), (0.07, 0.07, 0.08), stone, rot=(0, 0, a), bevel=0.01, rough=0.9)
        rig.cylinder((0, 0, 1.08), 0.3, 0.06, team_color, rough=0.6)
        rig.cone((0, 0, 1.38), 0.26, 0.5, team_color, rough=0.5)
        rig.sphere((0, 0, 1.66), 0.05, gold, rough=0.4)
        rig.cube((0.33, 0, 0.45), (0.025, 0.09, 0.14), (0.35, 0.22, 0.12), bevel=0.01)
        rig.cube((0.34, 0, 0.7), (0.02, 0.05, 0.08), (0.15, 0.12, 0.2), bevel=0.01)
    else:
        rig.cube((0, 0, 0.14), (0.62, 0.62, 0.14), stone_dark, bevel=0.03, rough=0.9)
        rig.cube((0, 0, 0.62), (0.5, 0.5, 0.5), stone, bevel=0.04, rough=0.9)
        rig.cube((0, 0, 1.17), (0.56, 0.56, 0.07), stone_dark, bevel=0.02, rough=0.9)
        for sx in (-1, 1):
            for sy in (-1, 1):
                rig.cylinder((0.5 * sx, 0.5 * sy, 0.7), 0.17, 1.2, stone, rough=0.9)
                rig.cone((0.5 * sx, 0.5 * sy, 1.58), 0.22, 0.4, team_color, rough=0.5)
        rig.cube((0, 0, 1.3), (0.42, 0.42, 0.08), team_color, bevel=0.02, rough=0.6)
        rig.cube((0.505, 0, 0.35), (0.03, 0.16, 0.24), (0.35, 0.22, 0.12), bevel=0.01)
        # couronne dorée
        rig.cylinder((0, 0, 1.46), 0.2, 0.1, gold, rough=0.35)
        for k in range(5):
            a = k * 2.0 * math.pi / 5.0
            rig.cone((0.17 * math.cos(a), 0.17 * math.sin(a), 1.6), 0.05, 0.16, gold, rough=0.35)


def build_ruins(rig):
    stone = (0.62, 0.58, 0.52)
    dark = (0.42, 0.4, 0.36)
    rnd = random.Random(3)
    rig.cylinder((0, 0, 0.06), 0.5, 0.12, dark, rough=0.95)
    for _ in range(9):
        a = rnd.uniform(0, 2 * math.pi)
        r = rnd.uniform(0.05, 0.38)
        rig.cube((r * math.cos(a), r * math.sin(a), 0.16), (rnd.uniform(0.07, 0.15), rnd.uniform(0.07, 0.13), rnd.uniform(0.05, 0.12)), stone if rnd.random() > 0.4 else dark, rot=(0, 0, a), bevel=0.02, rough=0.95)
    rig.sphere((0.12, -0.1, 0.22), (0.08, 0.06, 0.04), (0.25, 0.22, 0.2), outline=False)


def render_sprite(out_path, builder, size=192, framing=3.0, target_z=0.75, rotation_deg=0.0):
    sc, cam = fc.setup_scene(size)
    fc.OUTLINE_WORLD_THICKNESS = 0.03
    fc.SELF_LIGHT = 0.3
    rig = fc.Rig()
    builder(rig)
    rig.root.rotation_euler = (0, 0, math.radians(rotation_deg))
    fc.aim_camera(cam, 52.0, framing, target_z)
    fc.render(out_path)


TOWER_PIXELS = 288  # assez pour un affichage en 1080p sans agrandissement


def render_towers(out):
    for team, color in (("blue", BLUE), ("red", RED)):
        for kind, framing, tz in (("princess", 2.6, 0.78), ("king", 3.0, 0.8)):
            render_sprite(os.path.join(out, "towers", "%s_%s.png" % (kind, team)), lambda r, k=kind, c=color: build_tower(r, k, c), size=TOWER_PIXELS, framing=framing, target_z=tz)
    render_sprite(os.path.join(out, "towers", "ruins.png"), build_ruins, size=TOWER_PIXELS, framing=2.4, target_z=0.2)


# ---------------------------------------------------------------- bâtiments et sorts

def build_phare(rig):
    """Phare Sombre : tour de pierre violette surmontée d'une lanterne qui attire les troupes."""
    stone = (0.5, 0.42, 0.62)
    dark = (0.34, 0.28, 0.45)
    glow = (0.7, 0.4, 1.0)
    rig.cylinder((0, 0, 0.1), 0.5, 0.2, dark, rough=0.95)
    for k in range(7):
        a = k * 2.0 * math.pi / 7.0
        rig.sphere((0.5 * math.cos(a), 0.5 * math.sin(a), 0.12), (0.14, 0.12, 0.1), stone, rough=0.95)
    rig.cone((0, 0, 0.7), 0.36, 1.0, stone, radius2=0.22, rough=0.9)
    for z in (0.35, 0.65, 0.95):
        rig.cylinder((0, 0, z), 0.3 - 0.05 * (z - 0.35), 0.05, dark, rough=0.9)
    rig.cylinder((0, 0, 1.28), 0.3, 0.07, dark, rough=0.9)
    for k in range(6):
        a = k * math.pi / 3.0
        rig.cylinder((0.2 * math.cos(a), 0.2 * math.sin(a), 1.45), 0.018, 0.3, dark)
    rig.sphere((0, 0, 1.45), 0.19, glow, emit=1.3, rough=0.3)
    rig.cone((0, 0, 1.78), 0.28, 0.3, dark, rough=0.8)
    rig.sphere((0, 0, 1.97), 0.05, glow, emit=1.0, outline=False)
    rig.cube((0.33, 0, 0.3), (0.03, 0.09, 0.14), (0.15, 0.1, 0.2), bevel=0.01)


def build_nest(rig):
    """Nid de ronces : monticule de terre couvert de lianes épineuses et de fleurs."""
    rnd = random.Random(11)
    soil = (0.42, 0.3, 0.17)
    vine = (0.25, 0.5, 0.2)
    rig.sphere((0, 0, 0.1), (0.55, 0.55, 0.22), soil, rough=0.95)
    for k in range(9):
        a = k * 2.0 * math.pi / 9.0 + rnd.uniform(-0.2, 0.2)
        r = rnd.uniform(0.25, 0.45)
        h = rnd.uniform(0.25, 0.5)
        x, y = r * math.cos(a), r * math.sin(a)
        rig.cylinder((x, y, 0.2 + h / 2.0), 0.045, h, vine, rot=(rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4), 0), rough=0.8)
        rig.sphere((x, y, 0.22 + h), 0.07, vine, rough=0.8)
        for t in range(3):
            ta = rnd.uniform(0, 2 * math.pi)
            rig.cone((x + 0.06 * math.cos(ta), y + 0.06 * math.sin(ta), 0.2 + h * (0.3 + 0.25 * t)), 0.025, 0.13, (0.95, 0.9, 0.7), rot=(0, math.radians(90), ta), outline=False)
    rig.sphere((0, 0, 0.25), (0.28, 0.28, 0.14), (0.3, 0.55, 0.22), rough=0.9)
    for (x, y) in ((0.12, 0.08), (-0.15, 0.1), (0.02, -0.18)):
        rig.sphere((x, y, 0.42), 0.07, (0.95, 0.3, 0.4), rough=0.5)
        rig.sphere((x, y, 0.45), 0.03, (1.0, 0.9, 0.3), emit=1.0, outline=False)


def build_bolt(rig):
    """Éclair en Chaîne : un nuage sombre et un éclair en zigzag."""
    cloud = (0.42, 0.4, 0.55)
    for loc, sc in (((-0.3, 0.0, 0.95), 0.3), ((0.0, 0.05, 1.05), 0.36), ((0.3, 0.0, 0.95), 0.28), ((0.0, -0.1, 0.92), 0.3)):
        rig.sphere(loc, sc, cloud, rough=0.9)
    yellow = (1.0, 0.9, 0.25)
    pts = [(0.05, 0.0, 0.85), (-0.12, 0.0, 0.55), (0.1, 0.0, 0.5), (-0.1, 0.0, 0.12)]
    for (a, b) in zip(pts[:-1], pts[1:]):
        mid = ((a[0] + b[0]) / 2.0, 0.0, (a[2] + b[2]) / 2.0)
        length = math.hypot(b[0] - a[0], b[2] - a[2])
        ang = math.atan2(b[0] - a[0], b[2] - a[2])
        rig.cube(mid, (0.07, 0.05, length / 2.0 + 0.03), yellow, rot=(0, ang, 0), emit=1.0, bevel=0.02)
    rig.cone((-0.1, 0.0, 0.06), 0.09, 0.16, yellow, rot=(math.radians(180), 0, 0), emit=1.0)
    for (x, z) in ((0.35, 0.45), (-0.4, 0.3), (0.4, 0.15)):
        rig.sphere((x, 0.0, z), 0.04, yellow, emit=1.0, outline=False)


def build_clock(rig):
    """Vague Temporelle : une horloge dorée entourée d'ondes violettes."""
    gold = (1.0, 0.8, 0.25)
    rig.cylinder((0, 0, 0.7), 0.42, 0.1, gold, rot=(math.radians(90), 0, 0), rough=0.35, metal=0.3)
    rig.cylinder((0, -0.06, 0.7), 0.35, 0.04, (0.98, 0.95, 0.85), rot=(math.radians(90), 0, 0), rough=0.6)
    for k in range(12):
        a = k * math.pi / 6.0
        rig.cube((0.3 * math.sin(a), -0.09, 0.7 + 0.3 * math.cos(a)), (0.012, 0.01, 0.03 if k % 3 else 0.05), (0.2, 0.15, 0.3), rot=(0, -a, 0), outline=False, bevel=0.0)
    rig.cube((0.0, -0.1, 0.8), (0.02, 0.01, 0.12), (0.25, 0.15, 0.4), outline=False, bevel=0.0)
    rig.cube((0.08, -0.1, 0.7), (0.1, 0.01, 0.02), (0.25, 0.15, 0.4), outline=False, bevel=0.0)
    rig.sphere((0, -0.11, 0.7), 0.035, (0.7, 0.35, 0.95), outline=False)
    wave = (0.62, 0.45, 1.0)
    for r, th in ((0.62, 0.035), (0.8, 0.028), (0.98, 0.02)):
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=th, major_segments=48, minor_segments=8, location=(0, 0, 0.7), rotation=(math.radians(90), 0, 0))
        o = bpy.context.active_object
        rig.add(o, wave, emit=0.7, rough=0.3, outline=False)


def build_rain(rig):
    """Pluie de braises : trois boules de feu qui tombent en traînant des flammes."""
    for (x, z, s) in ((-0.38, 0.9, 0.2), (0.0, 0.62, 0.26), (0.4, 0.82, 0.19)):
        rig.sphere((x, 0.0, z), s, (1.0, 0.5, 0.1), emit=0.9, rough=0.4)
        rig.sphere((x + 0.03, -0.02, z - 0.02), s * 0.6, (1.0, 0.85, 0.3), emit=1.0, outline=False)
        for k in range(5):
            a = (k - 2) * 0.35
            rig.cone((x + math.sin(a) * s * 1.4, 0.0, z + s * 1.5 + 0.12 * (k % 2)), s * 0.55, s * 1.8, (1.0, 0.4 + 0.1 * (k % 2), 0.1), rot=(0, a, 0), emit=0.8, rough=0.4)
    for (x, z) in ((-0.15, 0.2), (0.3, 0.12), (-0.45, 0.45), (0.1, 0.35)):
        rig.sphere((x, 0.0, z), 0.05, (1.0, 0.7, 0.2), emit=1.0, outline=False)


def build_totem(rig):
    """Totem Gardien : pilier de bois sculpté, visage protecteur, ailes et gemme bleue."""
    wood = (0.6, 0.42, 0.24)
    dark = (0.4, 0.27, 0.15)
    rig.cylinder((0, 0, 0.1), 0.4, 0.2, (0.5, 0.48, 0.45), rough=0.95)
    rig.cylinder((0, 0, 0.75), 0.24, 1.2, wood, rough=0.85)
    for z, w in ((0.45, 0.3), (0.85, 0.28), (1.2, 0.26)):
        rig.cylinder((0, 0, z), w, 0.07, dark, rough=0.9)
    for sd in (-1, 1):
        rig.cube((0.2, 0.09 * sd, 1.0), (0.03, 0.06, 0.05), (0.15, 0.1, 0.05), outline=False, bevel=0.0)
        rig.sphere((0.22, 0.09 * sd, 1.0), 0.02, (1.0, 0.9, 0.4), emit=1.0, outline=False)
        rig.cube((0.0, 0.42 * sd, 0.85), (0.04, 0.2, 0.3), (0.3, 0.55, 0.85), rot=(math.radians(25 * sd), 0, 0), rough=0.7, bevel=0.02)
    rig.cube((0.22, 0.0, 0.88), (0.03, 0.05, 0.05), dark, outline=False, bevel=0.0)
    rig.cone((0, 0, 1.5), 0.24, 0.35, dark, rough=0.85)
    rig.sphere((0, 0, 1.78), 0.13, (0.35, 0.7, 1.0), emit=1.2, rough=0.25)


def build_fountain(rig):
    """Source de Vie : vasque de pierre, eau verte lumineuse et croix de soin."""
    stone = (0.7, 0.68, 0.62)
    glow = (0.4, 1.0, 0.55)
    rig.cylinder((0, 0, 0.12), 0.55, 0.24, stone, rough=0.9)
    rig.cylinder((0, 0, 0.3), 0.45, 0.06, glow, emit=0.9, rough=0.2, outline=False)
    rig.cylinder((0, 0, 0.55), 0.09, 0.5, stone, rough=0.9)
    rig.sphere((0, 0, 0.85), 0.2, glow, emit=1.1, rough=0.2)
    rig.cube((0, 0, 1.2), (0.05, 0.05, 0.2), (1.0, 1.0, 1.0), emit=1.0, bevel=0.02)
    rig.cube((0, 0, 1.2), (0.2, 0.05, 0.05), (1.0, 1.0, 1.0), emit=1.0, bevel=0.02)
    for k in range(6):
        a = k * math.pi / 3.0
        rig.sphere((0.3 * math.cos(a), 0.3 * math.sin(a), 0.5 + 0.1 * (k % 2)), 0.05, glow, emit=1.0, outline=False)


def build_ice(rig):
    """Gel Soudain : un amas de cristaux de glace sur un sol givré."""
    ice = (0.6, 0.85, 1.0)
    pale = (0.85, 0.95, 1.0)
    rig.cylinder((0, 0, 0.05), 0.6, 0.1, pale, rough=0.3, outline=False)
    for (x, y, h, r, tilt) in ((0.0, 0.0, 1.1, 0.16, 0.0), (0.28, 0.1, 0.7, 0.12, 0.25), (-0.3, 0.05, 0.8, 0.13, -0.3), (0.05, -0.28, 0.55, 0.1, 0.15), (-0.12, 0.3, 0.5, 0.09, -0.1)):
        rig.cone((x, y, 0.1 + h / 2.0), r, h, ice, rot=(tilt, 0.0, 0.0), rough=0.15, emit=0.35)
    for (x, z) in ((0.45, 0.6), (-0.5, 0.45), (0.1, 1.3)):
        rig.sphere((x, 0.0, z), 0.04, (1, 1, 1), emit=1.0, outline=False)


def build_well(rig):
    """Puits Maudit : margelle de pierre, eau violette lumineuse, arche de bois et seau."""
    stone = (0.55, 0.5, 0.58)
    wood = (0.42, 0.28, 0.16)
    glow = (0.7, 0.3, 0.95)
    rig.cylinder((0, 0, 0.22), 0.5, 0.44, stone, rough=0.95)
    rig.cylinder((0, 0, 0.46), 0.52, 0.06, (0.4, 0.36, 0.45), rough=0.95)
    rig.cylinder((0, 0, 0.44), 0.4, 0.04, glow, emit=1.2, rough=0.2, outline=False)
    for sd in (-1, 1):
        rig.cylinder((0, 0.44 * sd, 0.95), 0.045, 1.0, wood, rough=0.85)
    rig.cube((0, 0, 1.47), (0.06, 0.55, 0.06), wood, rough=0.85)
    rig.cone((0, 0, 1.62), 0.5, 0.25, (0.3, 0.2, 0.4), radius2=0.05, rough=0.85)
    rig.cylinder((0, 0, 1.15), 0.012, 0.6, (0.8, 0.75, 0.6), outline=False)
    rig.cylinder((0, 0, 0.88), 0.1, 0.16, wood, rough=0.85)
    for (x, y) in ((0.2, 0.1), (-0.2, -0.15), (0.05, -0.25)):
        rig.sphere((x, y, 0.6), 0.045, glow, emit=1.0, outline=False)


def build_blast(rig):
    """Coup de Tonnerre : une onde de choc dorée qui jaillit d'un impact."""
    gold = (1.0, 0.85, 0.3)
    core = (1.0, 0.97, 0.7)
    rig.sphere((0, 0, 0.6), 0.28, core, emit=1.4, rough=0.3)
    for k in range(10):
        a = k * 2.0 * math.pi / 10.0
        r = 0.55 if k % 2 == 0 else 0.4
        rig.cone((r * math.cos(a), 0.0, 0.6 + r * math.sin(a)), 0.09, 0.5, gold, rot=(0, math.pi / 2.0 - a + math.pi, 0), emit=0.9, rough=0.4)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.85, minor_radius=0.04, major_segments=48, minor_segments=8, location=(0, 0, 0.6), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object
    rig.add(o, gold, emit=0.8, rough=0.3, outline=False)


def build_toxic(rig):
    """Nuage Toxique : un nuage vert épais, des bulles et des gouttes de poison."""
    green = (0.55, 0.8, 0.3)
    dark = (0.35, 0.6, 0.2)
    for loc, sc, c in (((-0.3, 0.0, 0.7), 0.3, green), ((0.0, 0.05, 0.85), 0.38, green), ((0.32, 0.0, 0.7), 0.3, dark), ((0.0, -0.1, 0.65), 0.32, dark), ((-0.05, 0.0, 0.55), 0.3, green)):
        rig.sphere(loc, sc, c, rough=0.9)
    for (x, z, s2) in ((-0.35, 0.3, 0.07), (0.1, 0.25, 0.05), (0.38, 0.35, 0.06), (-0.1, 0.12, 0.04)):
        rig.sphere((x, 0.0, z), s2, (0.7, 1.0, 0.3), emit=1.0, rough=0.3, outline=False)
    rig.sphere((0.0, -0.18, 0.78), 0.08, (0.95, 0.95, 0.85), rough=0.6)
    rig.sphere((0.0, -0.2, 0.7), 0.05, (0.95, 0.95, 0.85), rough=0.6)


def build_arrow_tower(rig):
    """Tour à Flèches : tourelle de bois sur socle de pierre, plate-forme crénelée et grande arbalète."""
    stone = (0.62, 0.6, 0.56)
    wood = (0.55, 0.37, 0.2)
    dark = (0.36, 0.24, 0.13)
    rig.cylinder((0, 0, 0.14), 0.48, 0.28, stone, rough=0.95)
    for sx in (-1, 1):
        for sy in (-1, 1):
            rig.cylinder((0.24 * sx, 0.24 * sy, 0.7), 0.055, 0.95, wood, rough=0.85)
    for z in (0.55, 0.95):
        rig.cube((0, 0, z), (0.28, 0.28, 0.025), dark, rough=0.9)
    rig.cube((0, 0, 1.22), (0.42, 0.42, 0.07), wood, rough=0.85)
    for k in range(8):
        a = k * math.pi / 4.0
        rig.cube((0.38 * math.cos(a), 0.38 * math.sin(a), 1.37), (0.06, 0.06, 0.09), dark, rough=0.9)
    rig.cylinder((0.08, 0, 1.5), 0.045, 0.6, dark, rot=(0, math.radians(90), 0), rough=0.8)
    rig.cube((0.3, 0, 1.5), (0.03, 0.34, 0.035), wood, rough=0.8, bevel=0.01)
    rig.cylinder((0.3, 0, 1.5), 0.007, 0.7, (0.95, 0.95, 0.9), rot=(math.radians(90), 0, 0), outline=False)
    rig.cone((0.46, 0, 1.5), 0.05, 0.14, (0.8, 0.83, 0.9), rot=(0, math.radians(90), 0), metal=0.3, rough=0.45)


def build_meteor(rig):
    """Météore : un rocher en feu qui fond sur le sol en traînant des flammes."""
    rock = (0.38, 0.25, 0.2)
    rig.sphere((-0.15, 0.0, 0.45), 0.36, rock, rough=0.95)
    for (x, z, s2) in ((-0.3, 0.35, 0.13), (0.02, 0.58, 0.14), (-0.02, 0.28, 0.1)):
        rig.sphere((x, -0.2, z), s2, (0.3, 0.19, 0.15), rough=0.95)
    for (x, z) in ((-0.25, 0.55), (0.0, 0.4), (-0.12, 0.28)):
        rig.sphere((x, -0.31, z), 0.045, (1.0, 0.55, 0.1), emit=1.4, outline=False)
    for k, (x, z, r, h) in enumerate(((0.18, 0.78, 0.2, 0.62), (0.38, 0.66, 0.14, 0.5), (0.06, 0.95, 0.13, 0.48), (0.42, 0.92, 0.1, 0.42))):
        rig.cone((x, 0.03, z), r, h, (1.0, 0.45 + 0.08 * (k % 2), 0.1), rot=(0, math.radians(42), 0), emit=0.9, rough=0.4)
    for (x, z) in ((-0.55, 0.1), (0.25, 0.1), (-0.5, 0.7), (0.62, 0.45)):
        rig.sphere((x, 0.0, z), 0.045, (1.0, 0.75, 0.2), emit=1.0, outline=False)


def build_war_cry(rig):
    """Cri des Anciens : un cor de guerre et ses ondes rouges."""
    bone = (0.92, 0.84, 0.66)
    gold = (1.0, 0.78, 0.25)
    for k in range(9):
        t = k / 8.0
        a = -0.4 + 1.9 * t
        rig.sphere((-0.5 + 0.75 * math.sin(a), 0.0, 0.85 - 0.48 * math.cos(a) + 0.05), 0.06 + 0.13 * t, bone, rough=0.7)
    for (x, z, r) in ((-0.62, 0.45, 0.085), (0.1, 0.55, 0.15)):
        rig.cylinder((x, 0.0, z), r, 0.06, gold, rot=(0, math.radians(60), 0), rough=0.4, metal=0.3)
    wave = (1.0, 0.35, 0.4)
    for r, th in ((0.28, 0.035), (0.46, 0.028), (0.64, 0.02)):
        rig.arc((0.3, 0.0, 0.95), r, th, wave, rot=(math.radians(90), math.radians(-35), 0), emit=0.8, rough=0.3, outline=False)


def build_ballista(rig):
    """Baliste : grand arc de bois sur un affût à roues."""
    wood, dark, iron = (0.6, 0.42, 0.22), (0.38, 0.25, 0.13), (0.7, 0.73, 0.8)
    for sd in (-1, 1):
        rig.cylinder((-0.1, 0.36 * sd, 0.24), 0.24, 0.09, dark, rot=(math.radians(90), 0, 0), rough=0.9)
        rig.cylinder((-0.1, 0.42 * sd, 0.24), 0.06, 0.04, iron, rot=(math.radians(90), 0, 0), metal=0.4)
    rig.cube((0.0, 0, 0.44), (0.5, 0.16, 0.09), wood, rough=0.85)
    rig.cube((-0.25, 0, 0.62), (0.07, 0.09, 0.14), dark, rough=0.85)
    rig.cylinder((0.15, 0, 0.72), 0.045, 0.95, dark, rot=(0, math.radians(90), 0))
    for sd in (-1, 1):
        rig.cube((0.36, 0.3 * sd, 0.72), (0.045, 0.3, 0.045), wood, rot=(0, 0, math.radians(24 * sd)), rough=0.8)
        rig.cylinder((0.14, 0.29 * sd, 0.72), 0.008, 0.66, (0.95, 0.95, 0.9), rot=(math.radians(90), 0, math.radians(-58 * sd)), outline=False)
    rig.cone((0.72, 0, 0.72), 0.075, 0.22, iron, rot=(0, math.radians(90), 0), metal=0.4)


def build_coil(rig):
    """Bobine d'Orage : colonne de cuivre cerclée d'anneaux, sphère électrique."""
    stone, copper, spark = (0.45, 0.47, 0.55), (0.85, 0.5, 0.2), (0.55, 0.9, 1.0)
    rig.cylinder((0, 0, 0.14), 0.46, 0.28, stone, rough=0.9)
    rig.cylinder((0, 0, 0.75), 0.11, 1.0, copper, rough=0.4, metal=0.5)
    for k in range(5):
        rig.arc((0, 0, 0.42 + 0.19 * k), 0.26 - 0.022 * k, 0.04, copper, half=False, rough=0.35, metal=0.5)
    rig.sphere((0, 0, 1.46), 0.2, spark, emit=1.3, rough=0.2)
    for k in range(6):
        a = k * math.pi / 3.0
        rig.cube((0.27 * math.cos(a), 0.27 * math.sin(a), 1.46 + 0.1 * (k % 2)), (0.09, 0.012, 0.012), (0.9, 0.98, 1.0), rot=(0, math.radians(20 * (k % 3 - 1)), a), emit=1.2, outline=False)


def build_barracks(rig):
    """Caserne : maison de pierre au toit rouge avec porte et bannière."""
    wall, roof, wood = (0.75, 0.68, 0.55), (0.75, 0.22, 0.18), (0.42, 0.27, 0.14)
    rig.cube((0, 0, 0.42), (0.48, 0.42, 0.42), wall, rough=0.95)
    for sd in (-1, 1):
        rig.cube((0, 0.24 * sd, 1.02), (0.56, 0.34, 0.05), roof, rot=(math.radians(-36 * sd), 0, 0), rough=0.8)
    rig.cube((0, 0, 1.2), (0.57, 0.04, 0.04), wood)
    rig.cube((0.49, 0, 0.28), (0.03, 0.15, 0.28), wood, rough=0.9)
    for sd in (-1, 1):
        rig.cube((0.49, 0.28 * sd, 0.52), (0.025, 0.07, 0.09), (0.25, 0.4, 0.65), rough=0.4)
    rig.cylinder((-0.3, -0.2, 1.5), 0.022, 0.6, wood)
    rig.cube((-0.17, -0.2, 1.68), (0.13, 0.015, 0.1), (0.95, 0.75, 0.2), rough=0.8)


def build_frost_tower(rig):
    """Tour de Givre : fût de glace couronné de cristaux."""
    ice, pale, deep = (0.58, 0.82, 1.0), (0.85, 0.95, 1.0), (0.3, 0.5, 0.8)
    rig.cylinder((0, 0, 0.13), 0.48, 0.26, deep, rough=0.6)
    rig.cone((0, 0, 0.72), 0.32, 0.95, ice, radius2=0.2, rough=0.2, emit=0.15)
    rig.cylinder((0, 0, 1.24), 0.3, 0.09, pale, rough=0.2)
    rig.cone((0, 0, 1.62), 0.17, 0.66, pale, rough=0.1, emit=0.8)
    for k in range(6):
        a = k * math.pi / 3.0
        rig.cone((0.27 * math.cos(a), 0.27 * math.sin(a), 1.43), 0.075, 0.34, ice, rot=(math.radians(-24) * math.sin(a), math.radians(24) * math.cos(a), 0), rough=0.15, emit=0.5)
        rig.cone((0.42 * math.cos(a + 0.5), 0.42 * math.sin(a + 0.5), 0.36), 0.08, 0.28, ice, rough=0.2, emit=0.2)


def build_soul_altar(rig):
    """Autel des Âmes : table de pierre sombre, braises spectrales et âmes qui montent."""
    stone, dark, soul = (0.36, 0.3, 0.45), (0.22, 0.17, 0.3), (0.5, 1.0, 0.85)
    rig.cylinder((0, 0, 0.12), 0.54, 0.24, dark, rough=0.95)
    rig.cylinder((0, 0, 0.4), 0.2, 0.36, stone, rough=0.95)
    rig.cylinder((0, 0, 0.64), 0.4, 0.14, stone, rough=0.9)
    rig.cylinder((0, 0, 0.73), 0.3, 0.04, soul, emit=1.2, outline=False)
    for k in range(4):
        a = k * math.pi / 2.0 + 0.78
        rig.cone((0.46 * math.cos(a), 0.46 * math.sin(a), 0.62), 0.07, 0.72, dark, rough=0.9)
        rig.sphere((0.46 * math.cos(a), 0.46 * math.sin(a), 1.04), 0.065, soul, emit=1.3, outline=False)
    for (x, y, z, r) in ((0.0, 0.0, 1.08, 0.16), (0.12, -0.08, 1.4, 0.1), (-0.1, 0.06, 1.65, 0.07)):
        rig.sphere((x, y, z), r, soul, emit=1.1, rough=0.2)
        rig.cone((x, y, z - r * 1.5), r * 0.6, r * 1.6, soul, rot=(math.radians(180), 0, 0), emit=0.8, outline=False)


def build_world_tree(rig):
    """Arbre-Monde : tronc noueux, ramure verte et fruits lumineux."""
    bark, leaf, light = (0.45, 0.28, 0.15), (0.28, 0.6, 0.26), (0.55, 0.82, 0.32)
    rig.cone((0, 0, 0.5), 0.3, 1.0, bark, radius2=0.15, rough=0.95)
    for k in range(5):
        a = k * 2.0 * math.pi / 5.0
        rig.cone((0.3 * math.cos(a), 0.3 * math.sin(a), 0.1), 0.13, 0.5, bark, rot=(math.radians(76) * -math.sin(a), math.radians(76) * math.cos(a), 0), rough=0.95)
    for (x, y, z, r, c) in ((0, 0, 1.38, 0.46, leaf), (0.36, 0.1, 1.15, 0.3, light), (-0.34, -0.08, 1.18, 0.32, leaf), (0.05, -0.32, 1.12, 0.28, light), (-0.05, 0.34, 1.2, 0.28, leaf), (0.1, 0, 1.74, 0.3, light)):
        rig.sphere((x, y, z), r, c, rough=0.95)
    for (x, y, z) in ((0.4, -0.18, 1.42), (-0.28, -0.34, 1.32), (0.1, -0.44, 1.56), (-0.45, -0.1, 1.5), (0.24, -0.3, 1.82)):
        rig.sphere((x, y, z), 0.065, (1.0, 0.9, 0.35), emit=1.3, outline=False)


def build_boulder(rig):
    """Boule de Roc : un rocher qui file, avec ses traits de vitesse."""
    rock, dark = (0.58, 0.52, 0.45), (0.4, 0.36, 0.31)
    rig.sphere((-0.1, 0, 0.62), 0.42, rock, rough=0.95)
    for (x, z, r) in ((-0.3, 0.8, 0.13), (0.1, 0.5, 0.15), (-0.18, 0.38, 0.1)):
        rig.sphere((x, -0.24, z), r, dark, rough=0.95)
    for (z, w) in ((0.86, 0.3), (0.62, 0.42), (0.38, 0.26)):
        rig.cube((0.5 + w / 3, 0, z), (w, 0.02, 0.03), (0.85, 0.8, 0.7), emit=0.4, bevel=0.02)


def build_volley(rig):
    """Volée de Flèches : une nuée de flèches qui plongent."""
    wood, steel, feather = (0.6, 0.42, 0.22), (0.78, 0.82, 0.9), (0.9, 0.3, 0.25)
    for (x, z) in ((-0.45, 0.95), (-0.18, 0.7), (0.1, 1.05), (0.34, 0.72), (-0.34, 0.42), (0.16, 0.38), (0.46, 1.08)):
        tilt = math.radians(32)
        dx, dz = math.sin(tilt), math.cos(tilt)
        rig.cylinder((x, 0, z), 0.018, 0.5, wood, rot=(0, tilt, 0))
        rig.cone((x - dx * 0.3, 0, z - dz * 0.3), 0.055, 0.14, steel, rot=(0, tilt + math.pi, 0), metal=0.4)
        for sd in (-1, 1):
            rig.cube((x + dx * 0.23 + sd * dz * 0.035, 0, z + dz * 0.23 - sd * dx * 0.035), (0.025, 0.008, 0.085), feather, rot=(0, tilt, 0), bevel=0.0)


def build_swamp(rig):
    """Marais Gluant : flaque épaisse, bulles et roseaux."""
    mud, slime = (0.3, 0.36, 0.16), (0.55, 0.72, 0.25)
    rig.cylinder((0, 0, 0.08), 0.72, 0.16, mud, rough=0.4)
    for (x, y, r) in ((0.0, 0.0, 0.4), (0.32, -0.2, 0.2), (-0.35, 0.1, 0.24)):
        rig.sphere((x, y, 0.15), (r, r, r * 0.28), slime, rough=0.2)
    for (x, z, r) in ((0.1, 0.42, 0.11), (-0.28, 0.34, 0.075), (0.36, 0.3, 0.06), (-0.02, 0.66, 0.05)):
        rig.sphere((x, -0.15, z), r, slime, rough=0.1, emit=0.25)
    for x in (-0.55, -0.45, 0.52):
        rig.cylinder((x, 0.2, 0.5), 0.018, 0.75, (0.45, 0.55, 0.2))
        rig.sphere((x, 0.2, 0.9), (0.04, 0.04, 0.13), (0.4, 0.24, 0.12))


def build_tornado(rig):
    """Tornade : colonne d'anneaux qui s'élargit vers le haut."""
    air, pale = (0.62, 0.76, 0.9), (0.88, 0.94, 1.0)
    for k in range(9):
        r = 0.09 + 0.065 * k
        rig.arc((0.07 * math.sin(k * 1.4), 0, 0.12 + 0.17 * k), r, 0.055, air if k % 2 else pale, half=False, rough=0.5, emit=0.25)
    for (x, z) in ((-0.62, 0.6), (0.56, 0.45), (0.68, 1.1), (-0.5, 1.28)):
        rig.sphere((x, 0, z), 0.05, (0.5, 0.4, 0.28), rough=0.9)


def build_aegis(rig):
    """Égide : grand écu d'argent à croix dorée, halo bleu."""
    silver, gold, glow = (0.82, 0.87, 0.95), (1.0, 0.8, 0.25), (0.55, 0.82, 1.0)
    rig.sphere((0, 0, 0.82), (0.46, 0.09, 0.5), silver, rough=0.3, metal=0.4)
    rig.cone((0, 0, 0.28), 0.3, 0.42, silver, rot=(math.radians(180), 0, 0), rough=0.3, metal=0.4)
    rig.cube((0, -0.1, 0.78), (0.055, 0.02, 0.36), gold, rough=0.35, metal=0.3)
    rig.cube((0, -0.1, 0.9), (0.27, 0.02, 0.055), gold, rough=0.35, metal=0.3)
    rig.sphere((0, -0.13, 0.9), 0.085, glow, emit=1.2, outline=False)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.74, minor_radius=0.025, major_segments=48, minor_segments=8, location=(0, 0.05, 0.72), rotation=(math.radians(90), 0, 0))
    rig.add(bpy.context.active_object, glow, emit=0.9, rough=0.3, outline=False)


def build_rat_swarm(rig):
    """Invasion de Rats : une bouche d'égout d'où surgissent des rats."""
    iron, fur, pink = (0.3, 0.32, 0.38), (0.52, 0.42, 0.35), (0.92, 0.6, 0.62)
    rig.cylinder((0, 0, 0.08), 0.66, 0.16, iron, rough=0.6, metal=0.4)
    rig.cylinder((0, 0, 0.18), 0.46, 0.05, (0.08, 0.07, 0.1), rough=1.0, outline=False)
    for (x, y, z, s2) in ((0.0, -0.1, 0.52, 1.0), (-0.38, -0.3, 0.3, 0.75), (0.42, -0.24, 0.32, 0.7), (0.14, 0.26, 0.8, 0.6)):
        rig.sphere((x, y, z), (0.2 * s2, 0.19 * s2, 0.2 * s2), fur, rough=0.9)
        rig.sphere((x, y - 0.17 * s2, z - 0.05 * s2), (0.09 * s2, 0.12 * s2, 0.07 * s2), fur, rough=0.9)
        rig.sphere((x, y - 0.29 * s2, z - 0.05 * s2), 0.03 * s2, pink, outline=False)
        for sd in (-1, 1):
            rig.sphere((x + 0.14 * s2 * sd, y - 0.04, z + 0.17 * s2), (0.08 * s2, 0.03, 0.08 * s2), pink, rough=0.7)
            rig.sphere((x + 0.07 * s2 * sd, y - 0.2 * s2, z + 0.04 * s2), 0.028 * s2, (1.0, 0.3, 0.2), emit=1.0, outline=False)


def build_winter(rig):
    """Hiver Éternel : un grand flocon à six branches."""
    ice, pale = (0.55, 0.8, 1.0), (0.9, 0.97, 1.0)
    center = (0, 0, 0.75)
    for k in range(6):
        a = k * math.pi / 3.0
        dx, dz = math.sin(a), math.cos(a)
        rig.cube((0.32 * dx, 0, 0.75 + 0.32 * dz), (0.04, 0.035, 0.34), ice, rot=(0, a, 0), emit=0.5, bevel=0.02)
        rig.sphere((0.66 * dx, 0, 0.75 + 0.66 * dz), 0.075, pale, emit=0.9, rough=0.2)
        for sd in (-1, 1):
            b = a + sd * 0.75
            rig.cube((0.42 * dx + 0.11 * math.sin(b), 0, 0.75 + 0.42 * dz + 0.11 * math.cos(b)), (0.028, 0.028, 0.13), ice, rot=(0, b, 0), emit=0.5, bevel=0.015)
    rig.sphere(center, 0.17, pale, emit=1.1, rough=0.2)


def build_storm(rig):
    """Tempête d'Éclairs : nuage violet et trois éclairs."""
    cloud, yellow = (0.36, 0.28, 0.55), (1.0, 0.92, 0.35)
    for loc, sc in (((-0.42, 0.0, 1.05), 0.28), ((-0.1, 0.05, 1.2), 0.38), ((0.26, 0.0, 1.12), 0.34), ((0.5, 0.0, 1.0), 0.24), ((0.0, -0.1, 1.0), 0.3)):
        rig.sphere(loc, sc, cloud, rough=0.9)
    for ox, oz in ((-0.38, 0.0), (0.02, -0.08), (0.42, 0.04)):
        pts = [(ox + 0.05, 0.86 + oz), (ox - 0.1, 0.56 + oz), (ox + 0.07, 0.52 + oz), (ox - 0.08, 0.14 + oz)]
        for (a, b) in zip(pts[:-1], pts[1:]):
            length = math.hypot(b[0] - a[0], b[1] - a[1])
            ang = math.atan2(b[0] - a[0], b[1] - a[1])
            rig.cube(((a[0] + b[0]) / 2, -0.12, (a[1] + b[1]) / 2), (0.045, 0.035, length / 2 + 0.025), yellow, rot=(0, ang, 0), emit=1.0, bevel=0.012)


def render_prop(out, pid, builder, sprite, framing=2.6, target_z=0.8, card_framing=None, card_tz=None):
    """Rend un bâtiment (image du plateau + carte) ou un sort (carte seulement)."""
    sc, cam = fc.setup_scene(192)
    fc.OUTLINE_WORLD_THICKNESS = 0.03
    fc.SELF_LIGHT = 0.3
    rig = fc.Rig()
    builder(rig)
    if sprite:
        fc.aim_camera(cam, 52.0, framing, target_z)
        fc.render(os.path.join(out, "buildings", "%s.png" % pid))
    sc.render.resolution_x = 256
    sc.render.resolution_y = 256
    fc.aim_camera(cam, 24.0 if sprite else 12.0, card_framing or framing, card_tz if card_tz is not None else target_z)
    rig.root.rotation_euler = (0, 0, math.radians(-30 if sprite else 0))
    fc.render(os.path.join(out, "cards", "%s.png" % pid))


def render_buildings(out):
    render_prop(out, "phare_sombre", build_phare, True, framing=3.0, target_z=0.95)
    render_prop(out, "nid_ronces", build_nest, True, framing=2.4, target_z=0.35)
    render_prop(out, "totem", build_totem, True, framing=2.8, target_z=0.85)
    render_prop(out, "puits", build_well, True, framing=2.8, target_z=0.85)
    render_prop(out, "tour_fleches", build_arrow_tower, True, framing=2.7, target_z=0.8)
    render_prop(out, "baliste", build_ballista, True, framing=2.4, target_z=0.55)
    render_prop(out, "bobine_orage", build_coil, True, framing=2.8, target_z=0.85)
    render_prop(out, "caserne", build_barracks, True, framing=2.9, target_z=0.85)
    render_prop(out, "tour_givre", build_frost_tower, True, framing=2.9, target_z=0.9)
    render_prop(out, "autel_ames", build_soul_altar, True, framing=2.8, target_z=0.85)
    render_prop(out, "arbre_monde", build_world_tree, True, framing=3.1, target_z=1.0)


def render_spells(out):
    render_prop(out, "eclair_chaine", build_bolt, False, framing=2.4, target_z=0.55)
    render_prop(out, "vague_temporelle", build_clock, False, framing=2.3, target_z=0.7)
    render_prop(out, "pluie_braises", build_rain, False, framing=2.4, target_z=0.55)
    render_prop(out, "source_vie", build_fountain, False, framing=2.4, target_z=0.6)
    render_prop(out, "gel_soudain", build_ice, False, framing=2.3, target_z=0.6)
    render_prop(out, "tonnerre", build_blast, False, framing=2.4, target_z=0.6)
    render_prop(out, "nuage_toxique", build_toxic, False, framing=2.3, target_z=0.65)
    render_prop(out, "meteore", build_meteor, False, framing=2.2, target_z=0.6)
    render_prop(out, "cri_anciens", build_war_cry, False, framing=2.2, target_z=0.75)
    render_prop(out, "boule_roc", build_boulder, False, framing=2.2, target_z=0.62)
    render_prop(out, "volee_fleches", build_volley, False, framing=2.1, target_z=0.72)
    render_prop(out, "marais_gluant", build_swamp, False, framing=2.1, target_z=0.45)
    render_prop(out, "tornade", build_tornado, False, framing=2.3, target_z=0.8)
    render_prop(out, "egide", build_aegis, False, framing=2.2, target_z=0.72)
    render_prop(out, "invasion_rats", build_rat_swarm, False, framing=2.1, target_z=0.45)
    render_prop(out, "hiver_eternel", build_winter, False, framing=2.0, target_z=0.75)
    render_prop(out, "tempete_eclairs", build_storm, False, framing=2.2, target_z=0.75)


# ---------------------------------------------------------------- objets des animations de sorts
# Chaque objet est rendu seul (jeu/art/fx/<nom>.png) ; le jeu l'anime (chute, rotation, apparition).

def fx_arrow(rig):
    """Flèche pointe vers le bas."""
    wood, steel, feather = (0.62, 0.43, 0.22), (0.82, 0.86, 0.94), (0.92, 0.3, 0.24)
    rig.cylinder((0, 0, 0.75), 0.05, 1.05, wood, rough=0.8)
    rig.cone((0, 0, 0.12), 0.15, 0.34, steel, rot=(math.radians(180), 0, 0), metal=0.4, rough=0.4)
    for sd in (-1, 1):
        rig.cube((0.1 * sd, 0, 1.2), (0.07, 0.015, 0.2), feather, rot=(0, math.radians(14 * sd), 0), bevel=0.01)


def fx_fireball(rig):
    """Boule de feu qui tombe, flammes vers le haut."""
    rig.sphere((0, 0, 0.42), 0.34, (1.0, 0.45, 0.08), emit=1.1, rough=0.4)
    rig.sphere((0.03, -0.06, 0.38), 0.22, (1.0, 0.85, 0.3), emit=1.3, outline=False)
    for k, (x, h, r) in enumerate(((0.0, 0.85, 0.22), (-0.2, 0.55, 0.14), (0.21, 0.6, 0.14))):
        rig.cone((x, 0.05, 0.62 + h * 0.4), r, h, (1.0, 0.38 + 0.18 * (k % 2), 0.06), emit=0.9, rough=0.4)


def fx_flame(rig):
    """Flamme au sol."""
    for (x, h, r, c) in ((0.0, 1.15, 0.28, (1.0, 0.42, 0.06)), (-0.3, 0.7, 0.18, (1.0, 0.55, 0.08)), (0.32, 0.8, 0.19, (1.0, 0.5, 0.06))):
        rig.cone((x, 0, h / 2.0 + 0.1), r, h, c, emit=1.0, rough=0.4)
        rig.sphere((x, 0, 0.16), r * 0.95, c, emit=1.0, rough=0.4)
    rig.cone((0.03, -0.2, 0.4), 0.14, 0.55, (1.0, 0.9, 0.35), emit=1.4, outline=False)


def fx_boulder(rig):
    rock, dark = (0.6, 0.53, 0.45), (0.4, 0.36, 0.31)
    rig.sphere((0, 0, 0.7), 0.6, rock, rough=0.95)
    for (x, z, r) in ((-0.3, 0.95, 0.2), (0.28, 0.5, 0.23), (-0.2, 0.36, 0.15), (0.3, 1.0, 0.13)):
        rig.sphere((x, -0.34, z), r, dark, rough=0.95)


def fx_rock_chip(rig):
    rig.cube((0, 0, 0.6), (0.38, 0.3, 0.32), (0.55, 0.48, 0.4), rot=(0.5, 0.6, 0.4), bevel=0.12, rough=0.95)


def fx_crystal(rig):
    ice, pale = (0.55, 0.82, 1.0), (0.88, 0.96, 1.0)
    for (x, y, h, r, tilt, c) in ((0.0, 0.0, 1.35, 0.22, 0.0, ice), (0.3, 0.08, 0.8, 0.15, 0.38, pale), (-0.32, 0.04, 0.9, 0.16, -0.4, ice), (0.08, -0.2, 0.55, 0.13, 0.15, pale)):
        rig.cone((x, y, h / 2.0 + 0.03), r, h, c, rot=(0, tilt, 0), rough=0.12, emit=0.45)


def fx_storm_cloud(rig):
    cloud, under = (0.38, 0.32, 0.56), (0.28, 0.23, 0.44)
    for loc, sc, c in (((-0.55, 0.0, 0.7), 0.34, cloud), ((-0.15, 0.05, 0.9), 0.46, cloud), ((0.28, 0.0, 0.82), 0.4, cloud), ((0.62, 0.0, 0.66), 0.28, cloud), ((0.0, -0.1, 0.62), 0.36, under), ((-0.34, -0.06, 0.58), 0.28, under), ((0.34, -0.06, 0.58), 0.28, under)):
        rig.sphere(loc, sc, c, rough=0.95)


def fx_toxic_puff(rig):
    green, dark, light = (0.74, 0.92, 0.12), (0.52, 0.28, 0.72), (0.96, 1.0, 0.35)  # contraste net sur l'herbe
    for loc, sc, c in (((-0.34, 0.0, 0.6), 0.36, green), ((0.02, 0.05, 0.82), 0.46, green), ((0.4, 0.0, 0.62), 0.34, dark), ((0.0, -0.14, 0.52), 0.38, dark), ((-0.1, -0.2, 0.84), 0.2, light)):
        rig.sphere(loc, sc, c, rough=0.9, emit=0.15)
    for (x, z, r) in ((-0.5, 1.02, 0.09), (0.46, 1.1, 0.07), (0.2, 1.3, 0.05)):
        rig.sphere((x, 0, z), r, light, emit=0.8)


def fx_clock(rig):
    gold, face, hand = (1.0, 0.8, 0.25), (0.98, 0.95, 0.86), (0.28, 0.17, 0.45)
    rig.cylinder((0, 0, 0.7), 0.66, 0.14, gold, rot=(math.radians(90), 0, 0), rough=0.35, metal=0.3)
    rig.cylinder((0, -0.09, 0.7), 0.55, 0.05, face, rot=(math.radians(90), 0, 0), rough=0.6)
    for k in range(12):
        a = k * math.pi / 6.0
        rig.cube((0.46 * math.sin(a), -0.13, 0.7 + 0.46 * math.cos(a)), (0.022, 0.012, 0.055 if k % 3 == 0 else 0.03), hand, rot=(0, a, 0), outline=False, bevel=0.0)
    rig.sphere((0, -0.14, 0.7), 0.06, (0.7, 0.35, 0.95), outline=False)


def fx_shield(rig):
    silver, gold, glow = (0.84, 0.89, 0.97), (1.0, 0.8, 0.25), (0.55, 0.82, 1.0)
    rig.sphere((0, 0, 0.85), (0.58, 0.11, 0.55), silver, rough=0.3, metal=0.4)
    rig.cone((0, 0, 0.25), 0.4, 0.52, silver, rot=(math.radians(180), 0, 0), rough=0.3, metal=0.4)
    rig.cube((0, -0.13, 0.78), (0.07, 0.025, 0.44), gold, rough=0.35, metal=0.3)
    rig.cube((0, -0.13, 0.94), (0.34, 0.025, 0.07), gold, rough=0.35, metal=0.3)
    rig.sphere((0, -0.17, 0.94), 0.11, glow, emit=1.2, outline=False)


def fx_sewer(rig):
    iron = (0.34, 0.36, 0.43)
    rig.cylinder((0, 0, 0.12), 0.82, 0.24, iron, rough=0.6, metal=0.4)
    rig.cylinder((0, 0, 0.26), 0.58, 0.05, (0.07, 0.06, 0.09), rough=1.0, outline=False)
    for k in range(8):
        a = k * math.pi / 4.0
        rig.sphere((0.7 * math.cos(a), 0.7 * math.sin(a), 0.25), 0.06, (0.6, 0.62, 0.7), metal=0.4)
    for x in (-0.24, 0.0, 0.24):
        rig.cube((x, 0.0, 0.29), (0.035, 0.52, 0.025), iron, metal=0.4, bevel=0.01)


def fx_horn(rig):
    bone, gold = (0.94, 0.86, 0.68), (1.0, 0.78, 0.25)
    for k in range(14):
        t = k / 13.0
        a = -0.4 + 1.9 * t
        rig.sphere((-0.55 + 1.05 * math.sin(a), 0.0, 1.05 - 0.68 * math.cos(a)), 0.08 + 0.2 * t, bone, rough=0.7)
    for (x, z, r) in ((-0.74, 0.46, 0.13), (0.14, 0.62, 0.22)):
        rig.cylinder((x, 0.0, z), r, 0.09, gold, rot=(0, math.radians(60), 0), rough=0.4, metal=0.3)


def fx_cross(rig):
    white = (0.85, 1.0, 0.88)
    rig.cube((0, 0, 0.7), (0.16, 0.1, 0.52), white, emit=0.9, bevel=0.07)
    rig.cube((0, 0, 0.7), (0.52, 0.1, 0.16), white, emit=0.9, bevel=0.07)


def fx_rat(rig):
    """Un rat de profil, tête vers la droite."""
    fc.build_beast(rig, {"kind": "rat", "body": [0.52, 0.42, 0.35], "glow": [1.0, 0.3, 0.2]})
    rig.root.rotation_euler = (0, 0, math.radians(-14))


# nom -> (constructeur, cadrage, hauteur visée)
FX_PROPS = {
    "arrow": (fx_arrow, 1.6, 0.72), "fireball": (fx_fireball, 1.9, 0.8), "flame": (fx_flame, 1.6, 0.65),
    "boulder": (fx_boulder, 1.5, 0.7), "rock_chip": (fx_rock_chip, 1.3, 0.6), "crystal": (fx_crystal, 1.6, 0.68),
    "snowflake": (build_winter, 1.7, 0.75), "storm_cloud": (fx_storm_cloud, 2.0, 0.76), "toxic_puff": (fx_toxic_puff, 1.9, 0.8),
    "clock": (fx_clock, 1.55, 0.7), "fountain": (build_fountain, 2.1, 0.65), "tornado": (build_tornado, 2.1, 0.82),
    "shield": (fx_shield, 1.55, 0.7), "sewer": (fx_sewer, 1.9, 0.25), "horn": (fx_horn, 1.9, 0.72),
    "cross": (fx_cross, 1.3, 0.7), "swamp": (build_swamp, 1.75, 0.4), "meteor": (build_meteor, 1.9, 0.62), "rat": (fx_rat, 1.7, 0.4),
}


def render_fx(out):
    for name, (builder, framing, tz) in FX_PROPS.items():
        sc, cam = fc.setup_scene(160)
        fc.OUTLINE_WORLD_THICKNESS = 0.032
        fc.SELF_LIGHT = 0.3
        rig = fc.Rig()
        builder(rig)
        fc.aim_camera(cam, 16.0, framing, tz)
        fc.render(os.path.join(out, "fx", "%s.png" % name))


def main():
    opts = parse_args()
    if opts["what"] in ("all", "arena"):
        render_arena(opts["out"])
    if opts["what"] in ("all", "towers"):
        render_towers(opts["out"])
    if opts["what"] in ("all", "buildings"):
        render_buildings(opts["out"])
    if opts["what"] in ("all", "spells"):
        render_spells(opts["out"])
    if opts["what"] in ("all", "fx"):
        render_fx(opts["out"])
    print("FR_PROPS_OK", opts["what"])


if __name__ == "__main__":
    main()
