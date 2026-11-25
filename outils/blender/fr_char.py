"""Chaîne de production des personnages de Fight Royal (Blender 5.x, mode ligne de commande).

Construit un petit personnage stylisé à partir d'un fichier de spécification JSON, puis rend :
  - 8 images (une par direction) pour le plateau : <sortie>/units/<id>/dir_0.png ... dir_7.png
  - 1 illustration pour la carte : <sortie>/cards/<id>.png

Direction k = angle d'écran k x 45 degrés dans le repère du jeu (y vers le bas) :
0 droite, 1 bas-droite, 2 bas, 3 bas-gauche, 4 gauche, 5 haut-gauche, 6 haut, 7 haut-droite.

Commande :
  blender.exe -b -P outils/blender/fr_char.py -- --spec outils/blender/specs/soldat.json --out jeu/art
Options : --only dirs|card  --size 160 (images du plateau)  --card-size 256 (illustration de carte)
"""
import bpy
import bmesh
import json
import math
import os
import sys
from mathutils import Matrix, Vector

# ---------------------------------------------------------------- arguments


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    opts = {"spec": None, "out": "art", "only": "all", "size": 160, "card_size": 256}
    i = 0
    while i < len(argv):
        if argv[i] == "--spec":
            opts["spec"] = argv[i + 1]
            i += 2
        elif argv[i] == "--out":
            opts["out"] = argv[i + 1]
            i += 2
        elif argv[i] == "--only":
            opts["only"] = argv[i + 1]
            i += 2
        elif argv[i] == "--size":
            opts["size"] = int(argv[i + 1])
            i += 2
        elif argv[i] == "--card-size":
            opts["card_size"] = int(argv[i + 1])
            i += 2
        else:
            i += 1
    return opts


# ---------------------------------------------------------------- matériaux et formes

_materials = {}


def mat(color, rough=0.6, metal=0.0, emit=0.0):
    key = (tuple(round(c, 3) for c in color), rough, metal, emit)
    if key in _materials:
        return _materials[key]
    m = bpy.data.materials.new("m%d" % len(_materials))
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    # un peu d'auto-éclairage pour garder des couleurs vives et un rendu « dessin animé »
    bsdf.inputs["Emission Color"].default_value = (color[0], color[1], color[2], 1.0)
    bsdf.inputs["Emission Strength"].default_value = emit if emit > 0.0 else SELF_LIGHT
    _materials[key] = m
    return m


SELF_LIGHT = 0.3
OUTLINE_WORLD_THICKNESS = 0.03  # épaisseur du contour, en unités du monde


def outline_material():
    if "outline" in _materials:
        return _materials["outline"]
    m = bpy.data.materials.new("outline")
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.07, 0.05, 0.09, 1.0)
    bsdf.inputs["Roughness"].default_value = 1.0
    bsdf.inputs["Specular IOR Level"].default_value = 0.0
    m.use_backface_culling = True
    _materials["outline"] = m
    return m


class Rig:
    def __init__(self):
        self.root = bpy.data.objects.new("rig", None)
        bpy.context.scene.collection.objects.link(self.root)
        self.limbs = {}  # jambes animables : (côté) -> (cylindre, pied, y de la hanche)
        self.upper = None
        # forme des jambes (hauteur de hanche et de cheville, longueur, avancée du pied au repos, foulée, levée)
        self.leg = {"hip": 0.33, "ankle": 0.07, "length": 0.26, "foot_x": 0.06, "stride": 0.22, "lift": 0.11}
        self.upper_base = 0.0  # rehaussement permanent du haut du corps
        self.arm_parts = {-1: [], 1: []}  # objets de chaque bras (-1 = droit, côté de l'arme), arme comprise
        self.shoulder = {}  # côté -> position de l'épaule (centre de rotation)
        self.pivots = {}
        self.held = None  # objet tenu orientable à part : {"names", "hand"} (marteau des golems)

    def snapshot(self):
        return {o.name for o in self.root.children}

    def tag_arms(self, before):
        """Range dans le bras du bon côté tous les objets créés depuis `before` (d'après leur côté y)."""
        for o in self.root.children:
            if o.name not in before:
                self.arm_parts[-1 if o.location.y < 0.0 else 1].append(o.name)

    def add(self, obj, color, rough=0.6, metal=0.0, emit=0.0, smooth=True, bevel=0.0, outline=True):
        obj.parent = self.root
        obj.data.materials.append(mat(color, rough, metal, emit))
        if smooth:
            for p in obj.data.polygons:
                p.use_smooth = True
        if bevel > 0.0:
            b = obj.modifiers.new("bevel", "BEVEL")
            b.width = bevel
            b.segments = 3
        if outline:
            # coque inversée : on gonfle le maillage et on ne garde que l'arrière des faces, en noir
            obj.data.materials.append(outline_material())
            avg = max(0.05, (abs(obj.scale[0]) + abs(obj.scale[1]) + abs(obj.scale[2])) / 3.0)
            sol = obj.modifiers.new("outline", "SOLIDIFY")
            sol.thickness = OUTLINE_WORLD_THICKNESS / avg
            sol.offset = 1.0
            sol.use_flip_normals = True
            sol.material_offset = 1
        return obj

    def sphere(self, loc, scale, color, **kw):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=14, radius=1.0, location=loc)
        o = bpy.context.active_object
        o.scale = scale if isinstance(scale, (tuple, list)) else (scale, scale, scale)
        return self.add(o, color, **kw)

    def cube(self, loc, half, color, rot=(0, 0, 0), bevel=0.02, **kw):
        bpy.ops.mesh.primitive_cube_add(size=2.0, location=loc)
        o = bpy.context.active_object
        o.scale = half
        o.rotation_euler = rot
        kw.setdefault("smooth", False)
        return self.add(o, color, bevel=bevel, **kw)

    def cylinder(self, loc, radius, depth, color, rot=(0, 0, 0), scale_xy=(1, 1), **kw):
        bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=radius, depth=depth, location=loc)
        o = bpy.context.active_object
        o.rotation_euler = rot
        o.scale = (scale_xy[0], scale_xy[1], 1.0)
        return self.add(o, color, **kw)

    def cone(self, loc, radius, depth, color, rot=(0, 0, 0), radius2=0.0, **kw):
        bpy.ops.mesh.primitive_cone_add(vertices=20, radius1=radius, radius2=radius2, depth=depth, location=loc)
        o = bpy.context.active_object
        o.rotation_euler = rot
        return self.add(o, color, **kw)

    def dome(self, loc, scale, color, cut_z=0.0, open_front=None, **kw):
        """Sphère tronquée : on retire le bas (z < cut_z) et éventuellement un visage ouvert à l'avant (+x)."""
        me = bpy.data.meshes.new("dome")
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=14, radius=1.0)
        kill = []
        for v in bm.verts:
            if v.co.z < cut_z:
                kill.append(v)
            elif open_front is not None and v.co.x > open_front[0] and v.co.z < open_front[1]:
                kill.append(v)
        bmesh.ops.delete(bm, geom=kill, context="VERTS")
        bm.to_mesh(me)
        bm.free()
        o = bpy.data.objects.new("dome", me)
        bpy.context.scene.collection.objects.link(o)
        o.location = loc
        o.scale = scale if isinstance(scale, (tuple, list)) else (scale, scale, scale)
        sol = o.modifiers.new("solid", "SOLIDIFY")
        sol.thickness = 0.04
        return self.add(o, color, **kw)

    def arc(self, loc, major, minor, color, rot=(0, 0, 0), half=True, **kw):
        bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=32, minor_segments=8, location=loc)
        o = bpy.context.active_object
        if half:
            bm = bmesh.new()
            bm.from_mesh(o.data)
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.x < 0.0], context="VERTS")
            bm.to_mesh(o.data)
            bm.free()
        o.rotation_euler = rot
        return self.add(o, color, **kw)


def col(spec, key, default):
    return tuple(spec.get(key, default))


# ---------------------------------------------------------------- personnage

def build_humanoid(rig, spec):
    skin = col(spec, "skin", (1.0, 0.8, 0.66))
    body = col(spec, "body", (0.5, 0.55, 0.7))
    accent = col(spec, "accent", (0.8, 0.2, 0.2))
    pants = col(spec, "pants", (0.3, 0.3, 0.4))
    boots = col(spec, "boots", (0.25, 0.17, 0.12))
    hair = col(spec, "hair", (0.35, 0.22, 0.12))
    metal = col(spec, "metal", (0.72, 0.76, 0.84))
    build = spec.get("build", "normal")
    w = {"normal": 1.0, "heavy": 1.2, "slim": 0.85}.get(build, 1.0)

    # jambes et pieds
    for s in (-1, 1):
        leg = rig.cylinder((0.0, 0.12 * s * w, 0.2), 0.075, 0.26, pants, rough=0.8)
        foot = rig.sphere((0.06, 0.12 * s * w, 0.07), (0.15, 0.11, 0.075), boots, rough=0.7)
        rig.limbs[s] = (leg, foot, 0.12 * s * w, 0.0)
    # corps
    rig.sphere((0, 0, 0.5), (0.25 * w, 0.28 * w, 0.31), body, rough=0.7)
    rig.cylinder((0, 0, 0.36), 0.27 * w, 0.06, accent if spec.get("belt", True) else body, scale_xy=(1.0, 1.05), rough=0.7)
    # bras
    before_arms = rig.snapshot()
    for s in (-1, 1):
        rig.shoulder[s] = (0.0, 0.31 * s * w, 0.57)
        rig.sphere((0.0, 0.31 * s * w, 0.57), (0.1, 0.1, 0.1), body, rough=0.7)
        rig.cylinder((0.07, 0.33 * s * w, 0.47), 0.065, 0.2, body, rot=(math.radians(-14 * s), math.radians(20), 0), rough=0.7)
        rig.sphere((0.12, 0.35 * s * w, 0.38), 0.075, skin, rough=0.6)
    rig.tag_arms(before_arms)
    # tête
    rig.sphere((0.02, 0, 0.93), (0.27, 0.27, 0.27), skin, rough=0.55)
    for s in (-1, 1):
        rig.sphere((0.235, 0.095 * s, 0.96), (0.055, 0.05, 0.065), (1, 1, 1), rough=0.3)
        rig.sphere((0.275, 0.095 * s, 0.96), (0.03, 0.03, 0.04), (0.08, 0.06, 0.1), rough=0.3)
    rig.sphere((0.285, 0, 0.9), (0.04, 0.04, 0.035), tuple(c * 0.85 for c in skin), rough=0.6)
    rig.sphere((0.255, 0, 0.84), (0.03, 0.06, 0.016), (0.5, 0.15, 0.15), rough=0.5)

    head = spec.get("head", "bare")
    if head == "helmet":
        rig.dome((0.02, 0, 0.93), (0.31, 0.31, 0.31), metal, cut_z=-0.15, open_front=(0.28, 0.12), rough=0.5, metal=0.3)
        rig.cube((0.3, 0, 0.99), (0.012, 0.025, 0.1), metal, rough=0.5, metal=0.3)
        if "plume" in spec.get("extras", []):
            rig.cone((-0.02, 0, 1.28), 0.07, 0.3, accent, rot=(0, math.radians(-25), 0), rough=0.7)
    elif head == "hood":
        rig.dome((0.0, 0, 0.94), (0.32, 0.32, 0.31), body, cut_z=-0.1, open_front=(0.3, 0.1), rough=0.8)
        rig.cone((-0.22, 0, 1.13), 0.12, 0.3, body, rot=(0, math.radians(55), 0), rough=0.8)
    elif head == "bare":
        rig.dome((0.0, 0, 0.95), (0.285, 0.285, 0.285), hair, cut_z=0.0, open_front=(0.3, 0.2), rough=0.7)
    elif head == "horns":
        rig.dome((0.02, 0, 0.94), (0.31, 0.31, 0.3), metal, cut_z=-0.05, open_front=(0.28, 0.14), rough=0.5, metal=0.3)
        for sd in (-1, 1):
            rig.cone((0.0, 0.34 * sd, 1.13), 0.085, 0.3, (0.95, 0.9, 0.75), rot=(math.radians(-52 * sd), 0, 0), rough=0.6)
    elif head == "crown":
        rig.dome((0.0, 0, 0.95), (0.285, 0.285, 0.285), hair, cut_z=0.0, open_front=(0.3, 0.2), rough=0.7)
        rig.cylinder((0.02, 0, 1.2), 0.19, 0.08, (1.0, 0.8, 0.22), rough=0.35, metal=0.3)
        for k in range(5):
            a = k * 2.0 * math.pi / 5.0
            rig.cone((0.02 + 0.16 * math.cos(a), 0.16 * math.sin(a), 1.31), 0.05, 0.17, (1.0, 0.8, 0.22), rough=0.35)
        rig.sphere((0.2, 0, 1.2), 0.04, accent, emit=0.8, outline=False)
    elif head == "mask":
        rig.dome((0.0, 0, 0.95), (0.29, 0.29, 0.29), body, cut_z=-0.2, open_front=(0.29, 0.16), rough=0.8)
        rig.cube((0.262, 0, 0.88), (0.03, 0.15, 0.065), accent, rough=0.8, bevel=0.02, outline=False)
        for sd in (-1, 1):
            rig.cone((-0.2, 0.08 * sd, 1.0), 0.06, 0.24, accent, rot=(0, math.radians(100), math.radians(-18 * sd)), rough=0.8)
    elif head == "hat":
        rig.cylinder((0.0, 0, 1.17), 0.4, 0.04, body, rough=0.7)
        rig.cone((0.0, 0, 1.38), 0.22, 0.4, body, rough=0.7)
    elif head == "skull":
        dark_eye = (0.08, 0.06, 0.1)
        for sd in (-1, 1):
            rig.sphere((0.245, 0.095 * sd, 0.96), (0.06, 0.055, 0.085), dark_eye, rough=0.9, outline=False)
        rig.cone((0.285, 0, 0.9), 0.03, 0.06, dark_eye, rot=(0, math.radians(90), 0), outline=False)
        for k in range(-2, 3):
            rig.cube((0.27, 0.035 * k, 0.835), (0.012, 0.015, 0.025), (1.0, 1.0, 0.95), outline=False, bevel=0.0)
        rig.cube((0.26, 0.0, 0.83), (0.01, 0.09, 0.005), dark_eye, outline=False, bevel=0.0)
    elif head == "puppet":
        for sd in (-1, 1):
            rig.sphere((0.262, 0.1 * sd, 0.96), (0.05, 0.05, 0.06), (0.06, 0.05, 0.08), rough=0.3, outline=False)
            rig.sphere((0.292, 0.1 * sd - 0.015, 0.975), 0.012, (1, 1, 1), outline=False)
        rig.cube((0.275, 0.0, 0.85), (0.008, 0.07, 0.008), (0.25, 0.15, 0.1), rot=(0, 0, 0), outline=False, bevel=0.0)
        for sd in (-1, 1):
            rig.cube((0.275, 0.07 * sd, 0.85), (0.008, 0.008, 0.03), (0.25, 0.15, 0.1), outline=False, bevel=0.0)
        rig.dome((0.02, 0, 1.0), (0.2, 0.2, 0.2), accent, cut_z=0.1, rough=0.8)
    elif head == "goblin":
        # grandes oreilles pointues, gros nez, quelques cheveux
        for sd in (-1, 1):
            rig.cone((0.0, 0.3 * sd, 1.0), 0.085, 0.34, skin, rot=(math.radians(-75 * sd), 0, 0), rough=0.6)
            rig.cone((0.0, 0.3 * sd, 1.0), 0.045, 0.3, tuple(c * 0.7 for c in skin), rot=(math.radians(-75 * sd), 0, 0), rough=0.6)
        rig.sphere((0.3, 0, 0.88), (0.07, 0.065, 0.06), tuple(c * 0.85 for c in skin), rough=0.6)
        rig.dome((0.0, 0, 0.97), (0.285, 0.285, 0.285), hair, cut_z=0.35, open_front=(0.3, 0.45), rough=0.7)
    elif head == "flame":
        flame = col(spec, "flame", (1.0, 0.6, 0.1))
        core = (1.0, 0.9, 0.35)
        rig.cone((0.0, 0, 1.28), 0.14, 0.42, flame, emit=1.0, rough=0.4)
        rig.cone((0.0, 0, 1.3), 0.08, 0.3, core, emit=1.6, rough=0.4)
        for sd in (-1, 1):
            rig.cone((-0.04, 0.16 * sd, 1.2), 0.09, 0.3, flame, rot=(math.radians(-28 * sd), 0, 0), emit=2.0, rough=0.4)
        rig.cone((-0.2, 0, 1.17), 0.09, 0.3, flame, rot=(0, math.radians(35), 0), emit=2.0, rough=0.4)

    # accessoires
    extras = spec.get("extras", [])
    if "cape" in extras:
        rig.cube((-0.22, 0, 0.55), (0.04, 0.27, 0.34), accent, rot=(0, math.radians(8), 0), rough=0.8, bevel=0.015)
    if "beard" in extras:
        beard = col(spec, "hair", (0.35, 0.22, 0.12))
        rig.sphere((0.23, 0, 0.78), (0.09, 0.17, 0.13), beard, rough=0.9)
        rig.cone((0.25, 0, 0.66), 0.09, 0.2, beard, rot=(math.radians(180), 0, 0), rough=0.9)
    if "wings" in extras:
        wing = col(spec, "wing", (0.85, 0.93, 1.0))
        for sd in (-1, 1):
            rig.cube((-0.3, 0.38 * sd, 0.88), (0.025, 0.27, 0.14), wing, rot=(math.radians(32 * sd), 0, 0), bevel=0.08, rough=0.5)
            rig.cube((-0.31, 0.32 * sd, 0.6), (0.022, 0.19, 0.09), wing, rot=(math.radians(-16 * sd), 0, 0), bevel=0.06, rough=0.5)
    if "quiver" in extras:
        rig.cylinder((-0.2, -0.1, 0.62), 0.07, 0.4, (0.45, 0.28, 0.14), rot=(0, math.radians(25), math.radians(15)), rough=0.8)
        for k in (-0.03, 0.0, 0.03):
            rig.cylinder((-0.26 - k, -0.1 + k, 0.86), 0.012, 0.18, (0.85, 0.8, 0.7), rot=(0, math.radians(25), 0))
            rig.cone((-0.29 - k, -0.1 + k, 0.96), 0.02, 0.05, accent, rot=(0, math.radians(25), 0))
    if "ribs" in extras:
        for k in range(4):
            rig.cube((0.25 * w, 0.0, 0.43 + 0.07 * k), (0.012, 0.17 * w, 0.012), (0.55, 0.5, 0.42), outline=False, bevel=0.0)
    if "strings" in extras:
        rig.cylinder((0.0, 0.0, 1.62), 0.02, 0.7, (0.5, 0.33, 0.17), rot=(math.radians(90), 0, 0))
        for loc in ((0.0, 0.0, 1.2), (0.0, 0.33 * w, 0.82), (0.0, -0.33 * w, 0.82)):
            top = 1.62
            length = top - loc[2]
            rig.cylinder((0.0, loc[1], loc[2] + length / 2.0), 0.007, length, (0.9, 0.88, 0.8), outline=False)
    if "flask" in extras:
        rig.sphere((0.06, 0.3 * w, 0.34), 0.08, (0.55, 0.95, 0.65), emit=1.5, rough=0.2)
        rig.cylinder((0.06, 0.3 * w, 0.43), 0.025, 0.07, (0.8, 0.8, 0.85))
        rig.sphere((0.06, -0.3 * w, 0.34), 0.07, (0.95, 0.55, 0.75), emit=1.5, rough=0.2)
    if "moss" in extras:
        moss_col = col(spec, "moss", (0.35, 0.58, 0.28))
        for loc, sc in (((-0.05, 0.22, 0.8), (0.14, 0.1, 0.05)), ((0.05, -0.2, 0.82), (0.12, 0.09, 0.05)), ((-0.1, 0.0, 1.2), (0.13, 0.1, 0.05)), ((0.12, 0.1, 0.62), (0.1, 0.08, 0.04))):
            rig.sphere(loc, sc, moss_col, rough=0.9)
    if "scarf" in extras:
        rig.cylinder((0.0, 0, 0.77), 0.2 * w, 0.07, accent, rough=0.8)
        rig.cube((-0.16, 0.0, 0.62), (0.03, 0.07, 0.15), accent, rot=(0, math.radians(15), 0), rough=0.8, bevel=0.01)
    if "shoulder_pads" in extras:
        for s in (-1, 1):
            rig.sphere((0.0, 0.33 * s * w, 0.62), (0.13, 0.12, 0.09), metal, rough=0.5, metal=0.3)

    # arme dans la main droite (côté -y)
    before_weapons = rig.snapshot()
    weapon = spec.get("weapon", "none")
    wcol = col(spec, "weapon_color", (0.82, 0.85, 0.92))
    hand = (0.12, -0.35 * w, 0.38)
    if weapon == "sword":
        rig.cylinder((hand[0], hand[1], hand[2]), 0.025, 0.14, (0.4, 0.25, 0.12), rot=(math.radians(90), 0, 0))
        rig.cube((hand[0] + 0.07, hand[1], hand[2]), (0.012, 0.07, 0.02), (0.85, 0.7, 0.25), metal=0.3, rough=0.5)
        rig.cube((hand[0] + 0.2, hand[1], hand[2] + 0.01), (0.15, 0.012, 0.035), wcol, metal=0.3, rough=0.45)
        rig.cone((hand[0] + 0.37, hand[1], hand[2] + 0.01), 0.032, 0.09, wcol, rot=(0, math.radians(90), 0), metal=0.3, rough=0.45)
    elif weapon == "bow":
        bow_col = (0.55, 0.34, 0.16)
        grip = (0.26, 0.33 * w, 0.55)
        # arc tenu devant, bombé vers l'avant : anneau dans le plan XZ, moitié x >= 0
        rig.arc(grip, 0.34, 0.022, bow_col, rot=(math.radians(90), 0, 0), rough=0.7)
        rig.cylinder((grip[0], grip[1], grip[2]), 0.005, 0.68, (0.96, 0.95, 0.9))
        rig.sphere((grip[0] - 0.02, grip[1] - 0.01, grip[2]), 0.075, skin, rough=0.6)
        # flèche encochée tenue par la main droite
        rig.cylinder((0.12, -0.2 * w, 0.55), 0.012, 0.34, (0.85, 0.8, 0.7), rot=(0, math.radians(90), 0))
        rig.cone((0.3, -0.2 * w, 0.55), 0.03, 0.07, metal, rot=(0, math.radians(90), 0))
    elif weapon == "crossbow":
        stock = (0.45, 0.28, 0.14)
        rig.cylinder((hand[0] + 0.14, hand[1] + 0.05, hand[2] + 0.2), 0.035, 0.46, stock, rot=(0, math.radians(90), 0), rough=0.8)
        rig.cube((hand[0] + 0.33, hand[1] + 0.05, hand[2] + 0.2), (0.025, 0.24, 0.03), wcol if spec.get("weapon_color") else (0.5, 0.33, 0.17), rough=0.7, bevel=0.01)
        rig.cylinder((hand[0] + 0.33, hand[1] + 0.05, hand[2] + 0.2), 0.005, 0.5, (0.95, 0.95, 0.9), rot=(math.radians(90), 0, 0))
        rig.cone((hand[0] + 0.4, hand[1] + 0.05, hand[2] + 0.2), 0.03, 0.09, metal, rot=(0, math.radians(90), 0))
    elif weapon == "dagger":
        for sd in (-1, 1):
            hx = (hand[0], 0.35 * w * sd, hand[2])
            rig.cube((hx[0] + 0.1, hx[1], hx[2]), (0.1, 0.012, 0.02), wcol, rough=0.4, metal=0.3)
            rig.cone((hx[0] + 0.22, hx[1], hx[2]), 0.022, 0.07, wcol, rot=(0, math.radians(90), 0), rough=0.4, metal=0.3)
            rig.cylinder((hx[0], hx[1], hx[2]), 0.02, 0.08, (0.4, 0.25, 0.12), rot=(math.radians(90), 0, 0))
    elif weapon == "staff":
        orb = col(spec, "orb", (0.8, 0.45, 1.0))
        rig.cylinder((hand[0] + 0.02, hand[1] - 0.04, hand[2] + 0.34), 0.03, 0.8, (0.45, 0.3, 0.15), rot=(math.radians(-6), math.radians(8), 0), rough=0.8)
        rig.sphere((hand[0] + 0.07, hand[1] - 0.08, hand[2] + 0.76), 0.09, orb, emit=1.3, rough=0.3)
        rig.cone((hand[0] + 0.07, hand[1] - 0.08, hand[2] + 0.66), 0.065, 0.09, (0.45, 0.3, 0.15), rot=(math.radians(180), 0, 0))
    elif weapon == "club":
        rig.cylinder((hand[0] + 0.1, hand[1], hand[2] + 0.2), 0.035, 0.5, (0.45, 0.3, 0.15), rot=(0, math.radians(25), 0), rough=0.8)
        rig.sphere((hand[0] + 0.24, hand[1], hand[2] + 0.45), 0.12, (0.4, 0.27, 0.14), rough=0.8)
    elif weapon == "axe":
        rig.cylinder((hand[0] + 0.1, hand[1], hand[2] + 0.22), 0.03, 0.62, (0.45, 0.3, 0.15), rot=(0, math.radians(22), 0), rough=0.8)
        rig.cube((hand[0] + 0.28, hand[1], hand[2] + 0.46), (0.13, 0.035, 0.1), wcol, rot=(0, math.radians(22), 0), bevel=0.03, rough=0.45, metal=0.3)
        rig.cube((hand[0] + 0.4, hand[1], hand[2] + 0.42), (0.03, 0.025, 0.15), wcol, rot=(0, math.radians(22), 0), bevel=0.02, rough=0.45, metal=0.3)
    elif weapon == "scythe":
        rig.cylinder((hand[0] + 0.12, hand[1] - 0.03, hand[2] + 0.4), 0.026, 1.05, (0.35, 0.24, 0.14), rot=(0, math.radians(18), 0), rough=0.8)
        for k in range(5):
            rig.cube((hand[0] + 0.32 + 0.11 * k, hand[1] - 0.03, hand[2] + 0.9 - 0.012 * k * k), (0.075, 0.014, 0.055 - 0.008 * k), wcol, rot=(0, math.radians(8 + 11 * k), 0), bevel=0.01, rough=0.4, metal=0.4)
    elif weapon == "trident":
        rig.cylinder((hand[0] + 0.2, hand[1], hand[2] + 0.05), 0.025, 0.9, (0.75, 0.6, 0.25), rot=(0, math.radians(90), 0), rough=0.6, metal=0.3)
        rig.cube((hand[0] + 0.66, hand[1], hand[2] + 0.05), (0.025, 0.14, 0.025), wcol, rough=0.45, metal=0.3)
        for sd in (-1, 0, 1):
            rig.cone((hand[0] + 0.77, hand[1] + 0.12 * sd, hand[2] + 0.05), 0.035, 0.2 if sd == 0 else 0.16, wcol, rot=(0, math.radians(90), 0), rough=0.45, metal=0.3)
    elif weapon == "torch":
        rig.cylinder((hand[0] + 0.1, hand[1], hand[2] + 0.2), 0.032, 0.5, (0.45, 0.3, 0.15), rot=(0, math.radians(25), 0), rough=0.8)
        rig.sphere((hand[0] + 0.23, hand[1], hand[2] + 0.46), 0.095, (1.0, 0.55, 0.1), emit=1.5, rough=0.3)
        rig.cone((hand[0] + 0.26, hand[1], hand[2] + 0.62), 0.07, 0.22, (1.0, 0.85, 0.3), rot=(0, math.radians(20), 0), emit=1.5, rough=0.3)
    elif weapon == "drum":
        rig.cylinder((0.34, 0.0, 0.45), 0.2, 0.2, accent, rot=(0, math.radians(-18), 0), rough=0.7)
        rig.cylinder((0.372, 0.0, 0.555), 0.18, 0.02, (0.95, 0.9, 0.78), rot=(0, math.radians(-18), 0), rough=0.8)
        for sd in (-1, 1):
            rig.cylinder((0.3, 0.27 * sd, 0.58), 0.018, 0.34, (0.55, 0.38, 0.2), rot=(math.radians(55 * sd), math.radians(40), 0), rough=0.8)
            rig.sphere((0.4, 0.16 * sd, 0.66), 0.045, (0.95, 0.9, 0.8), rough=0.6)
    elif weapon == "bomb":
        rig.sphere((hand[0] + 0.1, hand[1], hand[2] + 0.08), 0.17, (0.14, 0.13, 0.17), rough=0.35, metal=0.3)
        rig.cylinder((hand[0] + 0.1, hand[1], hand[2] + 0.28), 0.015, 0.12, (0.75, 0.65, 0.45), rot=(0, math.radians(20), 0))
        rig.sphere((hand[0] + 0.14, hand[1], hand[2] + 0.36), 0.05, (1.0, 0.65, 0.15), emit=1.6, outline=False)
    elif weapon == "cannon":
        rig.cylinder((hand[0] + 0.2, hand[1] + 0.06, hand[2] + 0.2), 0.12, 0.55, (0.28, 0.3, 0.36), rot=(0, math.radians(90), 0), rough=0.4, metal=0.5)
        rig.cylinder((hand[0] + 0.47, hand[1] + 0.06, hand[2] + 0.2), 0.14, 0.06, accent, rot=(0, math.radians(90), 0), rough=0.4, metal=0.3)
        rig.sphere((hand[0] - 0.06, hand[1] + 0.06, hand[2] + 0.2), 0.12, (0.28, 0.3, 0.36), rough=0.4, metal=0.5)
    elif weapon == "sling":
        rig.cylinder((hand[0] + 0.07, hand[1], hand[2] + 0.12), 0.012, 0.3, (0.45, 0.32, 0.18), rot=(0, math.radians(35), 0))
        rig.sphere((hand[0] + 0.17, hand[1], hand[2] + 0.25), 0.085, (0.6, 0.58, 0.55), rough=0.95)
    elif weapon == "spear":
        # longue hampe tenue à l'horizontale, pointe en avant
        rig.cylinder((hand[0] + 0.2, hand[1], hand[2] + 0.05), 0.025, 0.95, (0.48, 0.32, 0.16), rot=(0, math.radians(90), 0), rough=0.8)
        rig.cone((hand[0] + 0.75, hand[1], hand[2] + 0.05), 0.065, 0.2, wcol, rot=(0, math.radians(90), 0), metal=0.3, rough=0.45)
        rig.cylinder((hand[0] + 0.62, hand[1], hand[2] + 0.05), 0.045, 0.05, accent, rot=(0, math.radians(90), 0), rough=0.7)
    elif weapon == "banner":
        # étendard : mât, traverse et toile aux couleurs d'accent
        rig.cylinder((hand[0] + 0.03, hand[1] - 0.04, hand[2] + 0.55), 0.025, 1.3, (0.45, 0.3, 0.15), rough=0.8)
        rig.sphere((hand[0] + 0.03, hand[1] - 0.04, hand[2] + 1.23), 0.06, (0.95, 0.8, 0.3), rough=0.4, metal=0.3)
        rig.cube((hand[0] + 0.03, hand[1] - 0.25, hand[2] + 0.92), (0.02, 0.22, 0.2), accent, rough=0.8, bevel=0.01)
        rig.sphere((hand[0] + 0.05, hand[1] - 0.25, hand[2] + 0.94), (0.025, 0.08, 0.08), (0.98, 0.9, 0.5), rough=0.6)
    elif weapon == "hammer":
        rig.cylinder((hand[0] + 0.05, hand[1], hand[2] + 0.2), 0.04, 0.6, (0.4, 0.27, 0.14), rot=(0, math.radians(15), 0), rough=0.8)
        rig.cube((hand[0] + 0.15, hand[1], hand[2] + 0.52), (0.1, 0.17, 0.1), (0.55, 0.57, 0.62), rough=0.5, metal=0.4)

    # main gauche : bouclier ou rien
    offhand = spec.get("offhand", "none")
    if offhand == "shield":
        scol = col(spec, "shield_color", (0.3, 0.45, 0.75))
        rig.cylinder((0.2, 0.37 * w, 0.5), 0.24, 0.05, scol, rot=(0, math.radians(90), 0), scale_xy=(1.0, 1.15), rough=0.5)
        rig.cylinder((0.225, 0.37 * w, 0.5), 0.26, 0.025, metal, rot=(0, math.radians(90), 0), scale_xy=(1.0, 1.15), rough=0.5, metal=0.3)
        rig.sphere((0.25, 0.37 * w, 0.5), 0.06, metal, rough=0.45, metal=0.3)
    rig.tag_arms(before_weapons)


def build_ghost(rig, spec):
    """Fantôme couronné : drap flottant, grosse tête, couronne dorée."""
    sheet = col(spec, "body", (0.78, 0.86, 1.0))
    gold = col(spec, "accent", (1.0, 0.82, 0.2))
    eye = col(spec, "glow", (0.3, 0.9, 1.0))
    z0 = 0.12  # il flotte un peu
    rig.sphere((0.0, 0.0, z0 + 0.5), (0.3, 0.32, 0.4), sheet, emit=0.5, rough=0.5)
    for k in range(8):
        a = k * math.pi / 4.0
        rig.sphere((0.27 * math.cos(a), 0.27 * math.sin(a), z0 + 0.14), (0.13, 0.13, 0.13 + 0.03 * (k % 2)), sheet, emit=0.5, rough=0.5)
    rig.sphere((0.0, 0.0, z0 + 0.3), (0.28, 0.28, 0.2), sheet, emit=0.5, rough=0.5)
    # tête
    rig.sphere((0.05, 0.0, z0 + 0.95), (0.3, 0.3, 0.28), sheet, emit=0.6, rough=0.5)
    for sd in (-1, 1):
        rig.sphere((0.31, 0.1 * sd, z0 + 0.98), (0.05, 0.05, 0.075), (0.05, 0.05, 0.1), rough=0.4, outline=False)
        rig.sphere((0.345, 0.1 * sd, z0 + 0.99), (0.02, 0.02, 0.035), eye, emit=4.0, outline=False)
    rig.sphere((0.33, 0.0, z0 + 0.82), (0.04, 0.07, 0.05), (0.08, 0.06, 0.12), rough=0.5, outline=False)
    # bras fantomatiques
    before_arms = rig.snapshot()
    for sd in (-1, 1):
        rig.shoulder[sd] = (0.05, 0.36 * sd, z0 + 0.64)
        rig.sphere((0.05, 0.36 * sd, z0 + 0.5), (0.09, 0.09, 0.2), sheet, emit=0.5)
        rig.sphere((0.12, 0.38 * sd, z0 + 0.34), 0.08, sheet, emit=0.6)
    rig.tag_arms(before_arms)
    before_weapons = rig.snapshot()
    weapon = spec.get("weapon", "none")
    steel = col(spec, "weapon_color", (0.85, 0.9, 0.98))
    if weapon == "sword":
        rig.cube((0.4, -0.4, z0 + 0.36), (0.22, 0.014, 0.04), steel, metal=0.3, rough=0.4)
        rig.cone((0.67, -0.4, z0 + 0.36), 0.038, 0.1, steel, rot=(0, math.radians(90), 0), metal=0.3, rough=0.4)
        rig.cylinder((0.14, -0.4, z0 + 0.36), 0.025, 0.14, (0.3, 0.2, 0.35), rot=(math.radians(90), 0, 0))
    elif weapon == "scythe":
        rig.cylinder((0.24, -0.42, z0 + 0.68), 0.028, 1.15, (0.3, 0.2, 0.14), rot=(0, math.radians(18), 0), rough=0.8)
        for k in range(5):
            rig.cube((0.46 + 0.12 * k, -0.42, z0 + 1.22 - 0.014 * k * k), (0.08, 0.016, 0.065 - 0.009 * k), steel, rot=(0, math.radians(8 + 11 * k), 0), bevel=0.01, rough=0.4, metal=0.4)
    rig.tag_arms(before_weapons)
    if "hood" == spec.get("head"):
        rig.dome((0.0, 0.0, z0 + 0.97), (0.35, 0.35, 0.34), gold, cut_z=-0.15, open_front=(0.28, 0.12), rough=0.8)
        return
    # couronne
    rig.cylinder((0.05, 0.0, z0 + 1.22), 0.2, 0.09, gold, rough=0.35)
    for k in range(5):
        a = k * 2.0 * math.pi / 5.0
        rig.cone((0.05 + 0.17 * math.cos(a), 0.17 * math.sin(a), z0 + 1.34), 0.05, 0.17, gold, rough=0.35)
        rig.sphere((0.05 + 0.17 * math.cos(a), 0.17 * math.sin(a), z0 + 1.44), 0.03, (0.9, 0.3, 0.4), emit=1.0, outline=False)


def build_golem(rig, spec):
    stone = col(spec, "body", (0.62, 0.55, 0.45))
    dark = tuple(c * 0.72 for c in stone)
    light = tuple(min(1.0, c * 1.15) for c in stone)
    moss = col(spec, "accent", (0.35, 0.55, 0.28))
    glow = col(spec, "glow", (1.0, 0.8, 0.25))
    # vraies jambes : une cuisse épaisse et un gros pied de pierre par côté (animées par la marche) ; le torse est rehaussé
    rig.leg = {"hip": 0.52, "ankle": 0.09, "length": 0.42, "foot_x": 0.07, "stride": 0.27, "lift": 0.15}
    rig.upper_base = 0.14
    for s in (-1, 1):
        hip_y = 0.25 * s
        thigh = rig.cylinder((0.0, hip_y, 0.31), 0.13, 0.42, dark, rough=0.95)
        foot = rig.cube((0.07, hip_y, 0.09), (0.22, 0.16, 0.09), stone, bevel=0.06, rough=0.95)
        rig.limbs[s] = (thigh, foot, hip_y, 0.0)
    # torse arrondi
    rig.sphere((0.0, 0.0, 0.66), (0.36, 0.42, 0.34), stone, rough=0.95)
    rig.sphere((0.12, 0.0, 0.5), (0.3, 0.36, 0.22), dark, rough=0.95)
    rig.sphere((0.2, 0.0, 0.7), (0.2, 0.26, 0.2), light, rough=0.95)
    for p in ((-0.12, 0.24, 0.98), (0.1, -0.28, 0.92), (-0.24, -0.1, 0.5), (0.3, 0.2, 0.55)):
        rig.sphere(p, (0.12, 0.1, 0.045), moss, rough=0.9)
    # épaules et bras énormes
    before_arms = rig.snapshot()
    for s in (-1, 1):
        rig.shoulder[s] = (0.0, 0.5 * s, 0.86)
        rig.sphere((0.0, 0.5 * s, 0.86), (0.23, 0.2, 0.2), stone, rough=0.95)
        rig.sphere((0.12, 0.58 * s, 0.52), (0.16, 0.14, 0.27), dark, rough=0.95)
        rig.sphere((0.2, 0.6 * s, 0.24), (0.2, 0.17, 0.18), stone, rough=0.95)
    rig.tag_arms(before_arms)
    # tête
    rig.sphere((0.16, 0.0, 1.06), (0.24, 0.26, 0.21), stone, rough=0.95)
    rig.cube((0.3, 0.0, 1.14), (0.1, 0.24, 0.05), dark, bevel=0.03, rough=0.95)
    for s in (-1, 1):
        rig.sphere((0.37, 0.1 * s, 1.07), (0.045, 0.055, 0.05), glow, emit=6.0, rough=0.3, outline=False)
    rig.cube((0.35, 0.0, 0.95), (0.03, 0.12, 0.025), dark, rough=0.95)
    rig.sphere((-0.06, 0.1, 1.27), (0.13, 0.11, 0.05), moss, rough=0.9)
    extras = spec.get("extras", [])
    if "spikes" in extras:
        for (x, y, z, h) in ((-0.22, 0.0, 1.02, 0.34), (-0.3, 0.24, 0.84, 0.28), (-0.3, -0.24, 0.84, 0.28), (-0.12, 0.5, 1.06, 0.26), (-0.12, -0.5, 1.06, 0.26)):
            rig.cone((x, y, z + h * 0.4), 0.1, h, light, rot=(0, math.radians(-28), 0), rough=0.8)
    if "crystals" in extras:
        for (x, y, z, h) in ((-0.2, 0.12, 1.08, 0.38), (-0.26, -0.18, 0.96, 0.3), (-0.08, 0.52, 1.04, 0.28), (-0.08, -0.52, 1.04, 0.28), (0.34, 0.0, 0.66, 0.16)):
            rig.cone((x, y, z + h * 0.35), 0.085, h, glow, rot=(math.radians(-20 if y > 0 else 20), math.radians(-18), 0), emit=1.1, rough=0.2)
    # marteau posé sur l'épaule droite
    before_weapons = rig.snapshot()
    if spec.get("weapon", "hammer") == "hammer":
        hand = (0.2, -0.6, 0.24)
        rig.cylinder((hand[0] - 0.08, hand[1] - 0.02, hand[2] + 0.5), 0.06, 1.1, (0.42, 0.28, 0.15), rot=(0, math.radians(-28), 0), rough=0.8)
        head = (hand[0] - 0.4, hand[1] - 0.05, hand[2] + 1.05)
        rig.cube(head, (0.17, 0.27, 0.17), dark, bevel=0.06, rough=0.9)
        rig.cube((head[0], head[1], head[2]), (0.18, 0.28, 0.06), stone, bevel=0.03, rough=0.9)
        held = [o.name for o in rig.root.children if o.name not in before_weapons]
        rig.tag_arms(before_weapons)
        rig.held = {"names": held, "hand": hand}


def build_beast(rig, spec):
    """Bête à quatre pattes : rat, loup, crapaud, scarabée ou loup monté."""
    kind = spec.get("kind", "wolf")
    fur = col(spec, "body", (0.55, 0.55, 0.62))
    dark = tuple(c * 0.7 for c in fur)
    belly = tuple(min(1.0, c * 1.25) for c in fur)
    accent = col(spec, "accent", (0.9, 0.25, 0.25))
    eye = col(spec, "glow", (1.0, 0.85, 0.2))
    shapes = {
        "rat": {"hip": 0.26, "len": 0.2, "front": 0.2, "back": -0.2, "wide": 0.13, "stride": 0.12, "lift": 0.08, "thick": 0.05},
        "wolf": {"hip": 0.36, "len": 0.3, "front": 0.24, "back": -0.28, "wide": 0.14, "stride": 0.17, "lift": 0.1, "thick": 0.065},
        "wolfrider": {"hip": 0.38, "len": 0.32, "front": 0.26, "back": -0.3, "wide": 0.15, "stride": 0.17, "lift": 0.1, "thick": 0.07},
        "toad": {"hip": 0.26, "len": 0.2, "front": 0.24, "back": -0.24, "wide": 0.3, "stride": 0.11, "lift": 0.1, "thick": 0.085},
        "beetle": {"hip": 0.28, "len": 0.22, "front": 0.24, "back": -0.24, "wide": 0.3, "stride": 0.13, "lift": 0.08, "thick": 0.05},
    }
    sh = shapes[kind]
    rig.leg = {"hip": sh["hip"], "ankle": 0.06, "length": sh["len"], "foot_x": 0.03, "stride": sh["stride"], "lift": sh["lift"]}
    for key, base_x, side in ((-1, sh["front"], -1), (1, sh["front"], 1), (-2, sh["back"], -1), (2, sh["back"], 1)):
        hip_y = sh["wide"] * side
        leg = rig.cylinder((base_x, hip_y, 0.06 + sh["len"] / 2.0), sh["thick"], sh["len"], dark, rough=0.85)
        foot = rig.sphere((base_x + 0.03, hip_y, 0.06), (sh["thick"] * 1.7, sh["thick"] * 1.35, sh["thick"]), dark if kind == "beetle" else belly, rough=0.8)
        rig.limbs[key] = (leg, foot, hip_y, base_x)

    def eyes(x, y, z, r):
        for sd in (-1, 1):
            rig.sphere((x, y * sd, z), r, eye, emit=0.9, rough=0.3)
            rig.sphere((x + r * 0.75, y * sd, z), r * 0.45, (0.08, 0.05, 0.1), outline=False)

    if kind == "rat":
        rig.sphere((-0.04, 0, 0.37), (0.34, 0.2, 0.19), fur, rough=0.85)
        rig.sphere((0.3, 0, 0.42), (0.17, 0.15, 0.14), fur, rough=0.85)
        rig.cone((0.5, 0, 0.39), 0.09, 0.24, belly, rot=(0, math.radians(90), 0), rough=0.8)
        rig.sphere((0.63, 0, 0.39), 0.035, (0.95, 0.5, 0.55), outline=False)
        for sd in (-1, 1):
            rig.sphere((0.24, 0.13 * sd, 0.57), (0.035, 0.09, 0.09), (0.9, 0.6, 0.62), rough=0.7)
        eyes(0.43, 0.075, 0.47, 0.035)
        for k in range(16):
            rig.sphere((-0.34 - 0.032 * k, 0.03 * math.sin(k * 0.4), 0.33 + 0.0016 * k * k), 0.048 - 0.0019 * k, (0.9, 0.6, 0.62), rough=0.7)
    elif kind in ("wolf", "wolfrider"):
        rig.sphere((-0.06, 0, 0.48), (0.4, 0.2, 0.2), fur, rough=0.9)
        rig.sphere((0.2, 0, 0.53), (0.24, 0.23, 0.23), fur, rough=0.9)
        rig.sphere((0.24, 0, 0.45), (0.19, 0.18, 0.15), belly, rough=0.9)
        rig.sphere((0.48, 0, 0.7), (0.18, 0.17, 0.16), fur, rough=0.9)
        rig.sphere((0.65, 0, 0.66), (0.14, 0.085, 0.075), belly, rough=0.8)
        rig.sphere((0.78, 0, 0.68), 0.04, (0.12, 0.08, 0.1), rough=0.4)
        for sd in (-1, 1):
            rig.cone((0.43, 0.11 * sd, 0.89), 0.07, 0.19, dark, rot=(math.radians(-14 * sd), 0, 0), rough=0.8)
            rig.cone((0.7, 0.045 * sd, 0.6), 0.018, 0.06, (1, 1, 0.95), rot=(math.radians(180), 0, 0), outline=False)
        eyes(0.61, 0.085, 0.74, 0.032)
        rig.cone((-0.53, 0, 0.62), 0.11, 0.42, fur, rot=(0, math.radians(-58), 0), rough=0.9)
    elif kind == "toad":
        rig.sphere((-0.02, 0, 0.42), (0.42, 0.38, 0.3), fur, rough=0.55)
        rig.sphere((0.2, 0, 0.34), (0.28, 0.3, 0.2), belly, rough=0.6)
        for sd in (-1, 1):
            rig.sphere((0.2, 0.19 * sd, 0.72), 0.13, fur, rough=0.55)
            rig.sphere((0.27, 0.19 * sd, 0.75), 0.085, eye, rough=0.3)
            rig.sphere((0.345, 0.19 * sd, 0.755), (0.025, 0.05, 0.025), (0.08, 0.05, 0.1), outline=False)
        rig.cube((0.43, 0, 0.45), (0.03, 0.2, 0.018), (0.25, 0.1, 0.12), outline=False, bevel=0.0)
        rig.sphere((0.46, 0.05, 0.4), (0.07, 0.07, 0.035), (0.95, 0.45, 0.55), rough=0.4)
        for loc in ((-0.2, 0.2, 0.66), (-0.12, -0.24, 0.62), (-0.34, 0.0, 0.6), (0.02, 0.05, 0.72)):
            rig.sphere(loc, 0.06, dark, rough=0.7)
    elif kind == "beetle":
        rig.sphere((-0.1, 0, 0.45), (0.42, 0.36, 0.28), fur, rough=0.25, metal=0.4)
        rig.cube((-0.12, 0, 0.72), (0.34, 0.012, 0.02), accent, bevel=0.0, outline=False)
        for loc in ((-0.28, 0.17, 0.66), (-0.28, -0.17, 0.66), (0.02, 0.2, 0.66), (0.02, -0.2, 0.66)):
            rig.sphere(loc, 0.055, accent, rough=0.3, metal=0.3)
        rig.sphere((0.36, 0, 0.42), (0.19, 0.22, 0.17), dark, rough=0.4, metal=0.3)
        rig.cone((0.56, 0, 0.6), 0.075, 0.34, accent, rot=(0, math.radians(48), 0), rough=0.4, metal=0.3)
        eyes(0.51, 0.12, 0.45, 0.04)
        for sd in (-1, 1):
            rig.cylinder((0.5, 0.16 * sd, 0.62), 0.014, 0.28, dark, rot=(math.radians(-35 * sd), math.radians(35), 0))
    if kind == "wolfrider":
        skin = col(spec, "skin", (1.0, 0.8, 0.64))
        cloth = col(spec, "pants", (0.45, 0.2, 0.2))
        metal = col(spec, "metal", (0.72, 0.76, 0.84))
        rig.sphere((-0.06, 0, 0.84), (0.17, 0.18, 0.22), cloth, rough=0.8)
        for sd in (-1, 1):
            rig.cylinder((-0.02, 0.2 * sd, 0.62), 0.065, 0.28, cloth, rot=(math.radians(28 * sd), math.radians(-25), 0), rough=0.8)
        rig.sphere((-0.02, 0, 1.12), (0.17, 0.17, 0.17), skin, rough=0.55)
        for sd in (-1, 1):
            rig.sphere((0.13, 0.065 * sd, 1.14), 0.032, (1, 1, 1), rough=0.3)
            rig.sphere((0.155, 0.065 * sd, 1.14), 0.018, (0.08, 0.06, 0.1), outline=False)
        rig.dome((-0.02, 0, 1.13), (0.2, 0.2, 0.2), metal, cut_z=0.0, open_front=(0.2, 0.2), rough=0.5, metal=0.3)
        rig.cone((-0.06, 0, 1.4), 0.05, 0.2, accent, rot=(0, math.radians(-30), 0), rough=0.7)
        before = rig.snapshot()
        rig.shoulder[-1] = (-0.05, -0.19, 0.94)
        rig.sphere((0.03, -0.23, 0.84), 0.065, skin, rough=0.6)
        rig.cylinder((0.25, -0.24, 0.86), 0.022, 0.8, (0.48, 0.32, 0.16), rot=(0, math.radians(90), 0), rough=0.8)
        rig.cone((0.72, -0.24, 0.86), 0.055, 0.17, (0.85, 0.88, 0.95), rot=(0, math.radians(90), 0), metal=0.3, rough=0.45)
        rig.tag_arms(before)


# ---------------------------------------------------------------- cycle de marche et attaque

WALK_FRAMES = 4  # images par cycle de marche (phases 0, 90, 180, 270 degrés)
ATTACK_FRAMES = 3  # préparation, frappe, retour
# Les images d'attaque sont plus larges (armes levées ou abattues) à la même échelle ; le jeu agrandit son cadre d'autant.
ATTACK_FRAME_SCALE = 1.35


def split_upper(rig):
    """Regroupe le haut du corps sous un objet qu'on peut faire rebondir et pencher, et chaque bras sous un pivot à l'épaule."""
    legs = set()
    for leg, foot, _y, _x in rig.limbs.values():
        legs.add(leg.name)
        legs.add(foot.name)
    rig.upper = bpy.data.objects.new("upper", None)
    bpy.context.scene.collection.objects.link(rig.upper)
    rig.upper.parent = rig.root
    for o in list(rig.root.children):
        if o is not rig.upper and o.name not in legs:
            o.parent = rig.upper
    for side, names in rig.arm_parts.items():
        if not names or side not in rig.shoulder:
            continue
        pivot = bpy.data.objects.new("arm%d" % side, None)
        bpy.context.scene.collection.objects.link(pivot)
        pivot.parent = rig.upper
        shoulder = Vector(rig.shoulder[side])
        pivot.location = shoulder
        for name in names:
            o = bpy.data.objects[name]
            o.parent = pivot
            o.matrix_parent_inverse = Matrix.Translation(-shoulder)
        rig.pivots[side] = pivot
    rig.held_pivot = None
    if rig.held is not None and -1 in rig.pivots:
        hand = Vector(rig.held["hand"])
        grip = bpy.data.objects.new("held", None)
        bpy.context.scene.collection.objects.link(grip)
        grip.parent = rig.pivots[-1]
        grip.location = hand - Vector(rig.shoulder[-1])
        for name in rig.held["names"]:
            o = bpy.data.objects[name]
            o.parent = grip
            o.matrix_parent_inverse = Matrix.Translation(-hand)
        rig.held_pivot = grip
    rig.rest = {s_: (leg.location.copy(), leg.rotation_euler.copy(), leg.scale.copy(), foot.location.copy())
                for s_, (leg, foot, _y, _x) in rig.limbs.items()}
    rig.upper.location = (0.0, 0.0, rig.upper_base)


def place_leg(rig, side, ax, az, hip_lift):
    """Place le pied en (ax, az) et étire la jambe entre la hanche et ce pied."""
    leg, foot, hip_y, base_x = rig.limbs[side]
    hip = rig.leg["hip"] + hip_lift
    foot.location = (base_x + ax, hip_y, az)
    dx, dz = ax, az - hip
    leg.location = (base_x + ax * 0.5, hip_y, (az + hip) * 0.5)
    leg.rotation_euler = (0.0, math.atan2(dx, dz), 0.0)
    leg.scale = (leg.scale[0], leg.scale[1], math.hypot(dx, dz) / rig.leg["length"])


def rest_pose(rig):
    for side, (leg, foot, _y, _x) in rig.limbs.items():
        loc, rot, scale, floc = rig.rest[side]
        leg.location, leg.rotation_euler, leg.scale, foot.location = loc, rot, scale, floc
    for side, pivot in rig.pivots.items():
        pivot.location = Vector(rig.shoulder[side])
        pivot.rotation_euler = (0.0, 0.0, 0.0)
    if rig.held_pivot is not None:
        rig.held_pivot.rotation_euler = (0.0, 0.0, 0.0)
    rig.upper.location = (0.0, 0.0, rig.upper_base)
    rig.upper.rotation_euler = (0.0, 0.0, 0.0)


def pose_walk(rig, spec, phase):
    """Pose à la phase `phase` (radians) du cycle de marche : jambes qui se croisent, corps qui rebondit."""
    rest_pose(rig)
    build = spec.get("build", "normal")
    bob = 0.0
    roll = 0.0
    if build == "beast":
        bob = 0.025 * math.cos(2.0 * phase)
        for side in rig.limbs:
            ph = phase + (0.0 if side in (-1, 2) else math.pi)
            place_leg(rig, side, rig.leg["foot_x"] + rig.leg["stride"] * math.sin(ph), rig.leg["ankle"] + rig.leg["lift"] * max(0.0, math.cos(ph)), bob)
        rig.upper.location = (0.0, 0.0, rig.upper_base + bob)
        rig.upper.rotation_euler = (0.0, math.radians(3.0 * math.sin(2.0 * phase)), 0.0)
        return
    if build == "ghost":
        bob = 0.07 * math.sin(phase)
    else:
        bob = (0.04 if build == "golem" else 0.03) * math.cos(2.0 * phase)
        if build == "golem":
            roll = 0.07 * math.sin(phase)  # le colosse se balance d'un pied sur l'autre
        for side in rig.limbs:
            # avant droite (-1) avec arrière gauche (2), puis l'autre diagonale
            ph = phase + (0.0 if side in (-1, 2) else math.pi)
            ax = rig.leg["foot_x"] + rig.leg["stride"] * math.sin(ph)
            az = rig.leg["ankle"] + rig.leg["lift"] * max(0.0, math.cos(ph))
            place_leg(rig, side, ax, az, bob)
        for side, pivot in rig.pivots.items():
            swing = 14.0 if build == "golem" else 9.0
            pivot.rotation_euler = (0.0, math.radians(swing * math.sin(phase) * side), 0.0)
    rig.upper.location = (0.0, 0.0, rig.upper_base + bob)
    rig.upper.rotation_euler = (roll, 0.0, 0.0)


# Poses d'attaque : (angle du bras droit, angle du bras gauche, recul du bras droit, inclinaison du buste), en degrés.
# Un angle négatif lève le bras vers l'avant puis au-dessus de la tête ; une inclinaison positive penche vers l'avant.
# Direction voulue de l'objet tenu pendant les 3 images (0 = comme au repos, en arrière et vers le haut ; 125 = abattu devant).
HELD_ANGLES = [-15, 125, 60]

ATTACK_POSES = {
    "melee": [(-125, 10, 0.0, -11), (38, -12, 0.0, 18), (6, 0, 0.0, 6)],
    "dagger": [(-110, -30, 0.0, -9), (34, -85, 0.0, 16), (0, -20, 0.0, 5)],
    "bow": [(-28, -32, -0.16, -4), (-28, -32, 0.05, -10), (-12, -16, 0.0, -3)],
    "crossbow": [(-20, -18, -0.06, 2), (-34, -26, -0.12, -12), (-16, -10, -0.03, -4)],
    "staff": [(-70, -30, 0.0, -9), (42, -55, 0.0, 15), (8, -14, 0.0, 4)],
    "spear": [(-12, -8, -0.22, -7), (6, -16, 0.26, 17), (0, -6, 0.04, 5)],
    "beast": [(-110, 0, 0.0, -15), (38, 0, 0.0, 19), (4, 0, 0.0, 6)],
    "golem": [(-135, -135, 0.0, -14), (22, 22, 0.0, 24), (-28, -28, 0.0, 9)],
    "ghost": [(-105, -105, 0.0, -14), (25, 25, 0.0, 26), (-25, -25, 0.0, 8)],
}


def attack_style(spec):
    build = spec.get("build", "normal")
    if build in ("golem", "ghost", "beast"):
        return build
    weapon = spec.get("weapon", "none")
    weapon = {"trident": "spear", "cannon": "crossbow", "drum": "dagger"}.get(weapon, weapon)
    return weapon if weapon in ("dagger", "bow", "crossbow", "staff", "spear") else "melee"


def pose_attack(rig, spec, frame):
    """Image `frame` de l'attaque : 0 préparation, 1 frappe, 2 retour. Les pieds se plantent en position de combat."""
    rest_pose(rig)
    right, left, pull, lean = ATTACK_POSES[attack_style(spec)][frame]
    for side, angle in ((-1, right), (1, left)):
        if side in rig.pivots:
            pivot = rig.pivots[side]
            pivot.rotation_euler = (0.0, math.radians(angle), 0.0)
            if side < 0:
                pivot.location = Vector(rig.shoulder[side]) + Vector((pull, 0.0, 0.0))
    if rig.held_pivot is not None:
        # on retire la rotation du bras pour que l'objet tenu prenne exactement la direction voulue
        rig.held_pivot.rotation_euler = (0.0, math.radians(HELD_ANGLES[frame] - right), 0.0)
    beast = spec.get("build") == "beast"
    lunge = (0.0, 0.07, 0.03)[frame]
    for side in rig.limbs:
        if beast:
            # pattes avant en avant, pattes arrière en appui
            ax = rig.leg["foot_x"] + (rig.leg["stride"] * 0.5 + lunge if abs(side) == 1 else -rig.leg["stride"] * 0.4)
        else:
            ax = rig.leg["foot_x"] + (rig.leg["stride"] * 0.55 + lunge if side > 0 else -rig.leg["stride"] * 0.45)
        place_leg(rig, side, ax, rig.leg["ankle"], 0.0)
    reach = (-0.07, 0.17, 0.04) if beast else (-0.02, 0.07, 0.02)
    rig.upper.location = (reach[frame], 0.0, rig.upper_base)
    rig.upper.rotation_euler = (0.0, math.radians(lean), 0.0)


# ---------------------------------------------------------------- scène, caméra, rendu

def setup_scene(size):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _materials.clear()  # les matériaux de la scène précédente n'existent plus
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = size
    sc.render.resolution_y = size
    sc.render.resolution_percentage = 100
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    try:
        sc.eevee.taa_render_samples = 24
    except Exception:
        pass
    # Les contours de dessin animé sont faits par coque inversée (voir Rig.add), pas par Freestyle.
    # lumières : soleil principal chaud, remplissage froid, contre-jour
    def sun(name, energy, rot, color):
        d = bpy.data.lights.new(name, "SUN")
        d.energy = energy
        d.color = color
        o = bpy.data.objects.new(name, d)
        sc.collection.objects.link(o)
        o.rotation_euler = tuple(math.radians(a) for a in rot)
    sun("key", 5.5, (55, 10, -35), (1.0, 0.96, 0.88))
    sun("fill", 1.2, (70, 0, 140), (0.75, 0.82, 1.0))
    sun("rim", 1.6, (35, 0, 200), (0.9, 0.95, 1.0))
    world = bpy.data.worlds.new("w")
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.75, 0.8, 0.95, 1.0)
    bg.inputs["Strength"].default_value = 0.5
    sc.world = world
    cam_data = bpy.data.cameras.new("cam")
    cam_data.type = "ORTHO"
    cam = bpy.data.objects.new("cam", cam_data)
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam


def aim_camera(cam, elevation_deg, ortho_scale, target_z):
    d = 8.0
    el = math.radians(elevation_deg)
    cam.location = (0.0, -d * math.cos(el), target_z + d * math.sin(el))
    cam.rotation_euler = (math.radians(90.0 - elevation_deg), 0.0, 0.0)
    cam.data.ortho_scale = ortho_scale
    cam.data.clip_end = 40.0


def render(path):
    path = os.path.abspath(path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def main():
    opts = parse_args()
    with open(opts["spec"], "r", encoding="utf-8") as f:
        spec = json.load(f)
    sc, cam = setup_scene(opts["size"])
    rig = Rig()
    if spec.get("build") == "golem":
        build_golem(rig, spec)
    elif spec.get("build") == "ghost":
        build_ghost(rig, spec)
    elif spec.get("build") == "beast":
        build_beast(rig, spec)
    else:
        build_humanoid(rig, spec)
    size_k = float(spec.get("size", 1.0))
    rig.root.scale = (size_k, size_k, size_k)
    split_upper(rig)
    cid = spec["id"]
    out = opts["out"]
    framing = float(spec.get("framing", 2.5))
    if opts["only"] in ("all", "dirs"):
        aim_camera(cam, 52.0, framing, 0.5 * size_k)
        for k in range(8):
            # direction k de l'écran (y vers le bas) : rotation -k x 45 degrés dans le repère monde
            rig.root.rotation_euler = (0, 0, math.radians(-45 * k))
            render(os.path.join(out, "units", cid, "dir_%d.png" % k))
    if opts["only"] in ("all", "card"):
        sc.render.resolution_x = opts["card_size"]
        sc.render.resolution_y = opts["card_size"]
        aim_camera(cam, 24.0, framing * 0.95, 0.52 * size_k)
        rig.root.rotation_euler = (0, 0, math.radians(-52))
        render(os.path.join(out, "cards", "%s.png" % cid))
    if opts["only"] in ("all", "walk"):
        # après les autres rendus : la pose de marche déplace les jambes
        sc.render.resolution_x = opts["size"]
        sc.render.resolution_y = opts["size"]
        aim_camera(cam, 52.0, framing, 0.5 * size_k)
        for f in range(WALK_FRAMES):
            pose_walk(rig, spec, 2.0 * math.pi * f / WALK_FRAMES)
            for k in range(8):
                rig.root.rotation_euler = (0, 0, math.radians(-45 * k))
                render(os.path.join(out, "units", cid, "walk_%d_%d.png" % (k, f)))
    if opts["only"] in ("all", "attack"):
        sc.render.resolution_x = int(round(opts["size"] * ATTACK_FRAME_SCALE))
        sc.render.resolution_y = sc.render.resolution_x
        aim_camera(cam, 52.0, framing * ATTACK_FRAME_SCALE, 0.5 * size_k)
        for f in range(ATTACK_FRAMES):
            pose_attack(rig, spec, f)
            for k in range(8):
                rig.root.rotation_euler = (0, 0, math.radians(-45 * k))
                render(os.path.join(out, "units", cid, "atk_%d_%d.png" % (k, f)))
    print("FR_CHAR_OK", cid)



if __name__ == "__main__":
    main()
