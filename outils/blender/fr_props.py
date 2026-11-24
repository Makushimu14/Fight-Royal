"""Décor de Fight Royal : fond de l'arène et tours (Blender 5.x, mode ligne de commande).

Rend :
  - <sortie>/arena/background.png : l'arène vue de dessus, 1620 x 780 pixels (1080 x 520 dans le jeu, x1,5)
  - <sortie>/towers/<type>_<equipe>.png : tours de princesse et du roi, en bleu et en rouge
  - <sortie>/towers/ruins.png : les ruines d'une tour détruite

Les coordonnées du fond suivent celles du jeu (pixels) : voir game_to_world.
Commande :
  blender.exe -b -P outils/blender/fr_props.py -- --what arena|towers|all --out jeu/art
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


def render_towers(out):
    for team, color in (("blue", BLUE), ("red", RED)):
        for kind, framing, tz in (("princess", 2.6, 0.78), ("king", 3.0, 0.8)):
            render_sprite(os.path.join(out, "towers", "%s_%s.png" % (kind, team)), lambda r, k=kind, c=color: build_tower(r, k, c), framing=framing, target_z=tz)
    render_sprite(os.path.join(out, "towers", "ruins.png"), build_ruins, framing=2.4, target_z=0.2)


def main():
    opts = parse_args()
    if opts["what"] in ("all", "arena"):
        render_arena(opts["out"])
    if opts["what"] in ("all", "towers"):
        render_towers(opts["out"])
    print("FR_PROPS_OK", opts["what"])


if __name__ == "__main__":
    main()
