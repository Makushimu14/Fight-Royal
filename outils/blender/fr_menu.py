"""Visuels des menus de Fight Royal (Blender 5.x, mode ligne de commande).

Rend :
  - <sortie>/ui/menu_bg.png : l'arène vue en perspective avec ses tours et quelques personnages, 1920 x 1080
  - <sortie>/ui/logo.png    : le logo « FIGHT ROYAL » en lettres dorées, 900 x 240, fond transparent

Commande :
  blender.exe -b -P outils/blender/fr_menu.py -- --what bg|logo|all --out jeu/art
"""
import bpy
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fr_char as fc  # noqa: E402
import fr_props as fp  # noqa: E402

SPEC_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "specs")
FONT_CANDIDATES = ["C:/Windows/Fonts/impact.ttf", "C:/Windows/Fonts/arialbd.ttf"]


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    opts = {"what": "all", "out": "art"}
    for i, a in enumerate(argv):
        if a == "--what":
            opts["what"] = argv[i + 1]
        elif a == "--out":
            opts["out"] = argv[i + 1]
    return opts


def place_char(spec_id, gx, gy, face_deg, scale=1.0):
    with open(os.path.join(SPEC_DIR, spec_id + ".json"), "r", encoding="utf-8") as f:
        spec = json.load(f)
    rig = fc.Rig()
    if spec.get("build") == "golem":
        fc.build_golem(rig, spec)
    else:
        fc.build_humanoid(rig, spec)
    k = scale * float(spec.get("size", 1.0))
    rig.root.scale = (k, k, k)
    rig.root.location = fp.game_to_world(gx, gy)
    rig.root.rotation_euler = (0, 0, math.radians(face_deg))


def place_tower(kind, team_color, gx, gy, scale=1.0):
    rig = fc.Rig()
    fp.build_tower(rig, kind, team_color)
    rig.root.scale = (scale, scale, scale)
    rig.root.location = fp.game_to_world(gx, gy)


def render_background(out):
    sc, cam = fc.setup_scene(256)
    fc.OUTLINE_WORLD_THICKNESS = 0.014
    fc.SELF_LIGHT = 0.04
    sc.render.resolution_x = 1920
    sc.render.resolution_y = 1080
    sc.render.film_transparent = False
    for name, energy, rot in (("key", 2.2, (48, 10, -30)), ("fill", 0.3, None), ("rim", 0.5, None)):
        light = bpy.data.objects[name]
        light.data.energy = energy
        if rot:
            light.rotation_euler = tuple(math.radians(a) for a in rot)
    world = sc.world.node_tree.nodes["Background"]
    world.inputs["Color"].default_value = (0.45, 0.72, 1.0, 1.0)
    world.inputs["Strength"].default_value = 0.7
    rig = fc.Rig()
    fp.build_arena(rig)
    # grande prairie autour de l'arène
    rig.cube((0.0, 0.0, -0.05), (30.0, 30.0, 0.05), (0.33, 0.66, 0.26), outline=False, bevel=0.0, rough=0.95)
    # vue : vue en perspective depuis le camp du joueur
    for team, color, mirror in ((0, fp.BLUE, False), (1, fp.RED, True)):
        kx = fp.TOWER_POS["king"][0]
        px = fp.TOWER_POS["princess"][0][0]
        place_tower("king", color, 1280.0 - kx if mirror else kx, fp.TOWER_POS["king"][1], 1.15)
        for (tx, ty) in fp.TOWER_POS["princess"]:
            place_tower("princess", color, 1280.0 - tx if mirror else tx, ty, 1.15)
    place_char("soldat", 420, 400, 0, 1.15)
    place_char("archers", 360, 445, 8, 1.15)
    place_char("soldat", 450, 185, 6, 1.15)
    place_char("titan", 850, 405, 180, 1.0)
    place_char("archers", 880, 175, 178, 1.15)
    cam.data.type = "PERSP"
    cam.data.lens = 28.0
    cam.location = (0.0, -9.6, 6.2)
    target = (0.0, -0.1, 0.5)
    direction = (target[0] - cam.location[0], target[1] - cam.location[1], target[2] - cam.location[2])
    from mathutils import Vector
    cam.rotation_euler = Vector(direction).to_track_quat("-Z", "Y").to_euler()
    cam.data.clip_end = 80.0
    fc.render(os.path.join(out, "ui", "menu_bg.png"))


def render_logo(out):
    sc, cam = fc.setup_scene(256)
    fc.OUTLINE_WORLD_THICKNESS = 0.035
    fc.SELF_LIGHT = 0.12
    sc.render.resolution_x = 900
    sc.render.resolution_y = 240
    sc.render.film_transparent = True
    font = None
    for path in FONT_CANDIDATES:
        if os.path.exists(path):
            font = bpy.data.fonts.load(path)
            break

    def make_text(z, color, extrude, bevel, offset=(0.0, 0.0), outline=True):
        curve = bpy.data.curves.new("logo", "FONT")
        curve.body = "FIGHT ROYAL"
        curve.align_x = "CENTER"
        curve.align_y = "CENTER"
        curve.size = 1.0
        curve.space_character = 1.12
        curve.extrude = extrude
        curve.bevel_depth = bevel
        curve.bevel_resolution = 4
        if font is not None:
            curve.font = font
        obj = bpy.data.objects.new("logo", curve)
        sc.collection.objects.link(obj)
        obj.location = (offset[0], offset[1], z)
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.convert(target="MESH")
        obj.data.materials.append(fc.mat(color, rough=0.35, metal=0.2))
        if outline:
            obj.data.materials.append(fc.outline_material())
            sol = obj.modifiers.new("outline", "SOLIDIFY")
            sol.thickness = 0.035
            sol.offset = 1.0
            sol.use_flip_normals = True
            sol.material_offset = 1
        return obj

    make_text(0.0, (0.5, 0.08, 0.06), 0.12, 0.018, offset=(0.05, -0.07))
    make_text(0.1, (0.95, 0.62, 0.05), 0.08, 0.02, outline=False)
    for name, energy in (("key", 2.4), ("fill", 0.4), ("rim", 0.0)):
        bpy.data.objects[name].data.energy = energy
    sc.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.35
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 6.4
    cam.location = (0.0, 0.0, 6.0)
    cam.rotation_euler = (0.0, 0.0, 0.0)
    fc.render(os.path.join(out, "ui", "logo.png"))


def main():
    opts = parse_args()
    if opts["what"] in ("all", "bg"):
        render_background(opts["out"])
    if opts["what"] in ("all", "logo"):
        render_logo(opts["out"])
    print("FR_MENU_OK", opts["what"])


if __name__ == "__main__":
    main()
