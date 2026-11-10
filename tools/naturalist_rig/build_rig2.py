"""Writes scenes/player.tscn for the naturalist rig built from the vector parts.

Every layer is a Polygon2D whose texture is one part SVG (cut by
make_rig_parts.py), paired with its lighting map in a CanvasTexture once
make_lighting_maps.py has made one. Rigid parts are quads following one bone; sleeves and
trouser legs are two-column strips weighted to two bones so elbows and knees
bend. Coordinates: concept px minus ORIGIN (the ground point between the
boots); Facing scales the rig down to game size.

usage: python3 -I build_rig2.py parts.json rig_dir out.tscn
"""
import json, math, os, re, sys

meta = json.load(open(sys.argv[1]))
RIG_DIR, OUT = sys.argv[2], sys.argv[3]
T = meta["T"]
P = meta["parts"]
ORIGIN = (545.0, 1461.0)

J = {  # joints in concept px, matching the approved paste-up
    "hips": (545, 1065), "torso": (550, 1050), "head": (565, 650),
    "shoulder_b": (600, 800), "elbow_b": (663.9, 876.9), "wrist_b": (723, 948),
    "shoulder_f": (545, 751), "elbow_f": (524.6, 843.8), "wrist_f": (497.7, 956.5),
    "lantern": (151, 594),
    "hip_b": (493, 1065), "knee_b": (461.3, 1200), "ankle_b": (433.4, 1318),
    "hip_f": (602.4, 1065), "knee_f": (610.9, 1200), "ankle_f": (618.3, 1318),
}
BONES = [  # name, parent path, joint
    ("Hips", None, "hips"),
    ("Torso", "Hips", "torso"),
    ("Head", "Hips/Torso", "head"),
    ("UpperArmBack", "Hips/Torso", "shoulder_b"),
    ("ForearmBack", "Hips/Torso/UpperArmBack", "elbow_b"),
    ("HandBack", "Hips/Torso/UpperArmBack/ForearmBack", "wrist_b"),
    ("UpperArmFront", "Hips/Torso", "shoulder_f"),
    ("ForearmFront", "Hips/Torso/UpperArmFront", "elbow_f"),
    ("HandFront", "Hips/Torso/UpperArmFront/ForearmFront", "wrist_f"),
    ("Lantern", "Hips/Torso", "lantern"),
    ("ThighBack", "Hips", "hip_b"),
    ("ShinBack", "Hips/ThighBack", "knee_b"),
    ("FootBack", "Hips/ThighBack/ShinBack", "ankle_b"),
    ("ThighFront", "Hips", "hip_f"),
    ("ShinFront", "Hips/ThighFront", "knee_f"),
    ("FootFront", "Hips/ThighFront/ShinFront", "ankle_f"),
]
LEAF_ANGLE = {"Head": -90, "HandBack": 50, "HandFront": 95, "Lantern": 90, "FootBack": 0, "FootFront": 0}
B = "Hips/Torso/"
# Layers, back to front: node, texture, rotation (deg), target override, kind
# kind: ("quad", bone) or ("strip", upper, lower, joint distance from the anchor in px, blend px)
LAYERS = [
    ("GloveBack", "glove_back", 0, None, ("quad", B + "UpperArmBack/ForearmBack/HandBack")),
    ("ArmBack", "arm", -39.7, (600, 800), ("strip", B + "UpperArmBack", B + "UpperArmBack/ForearmBack", 100.0, 30.0)),
    ("LegBack", "leg", 13.3, (427, 1345), ("strip", "Hips/ThighBack", "Hips/ThighBack/ShinBack", -149.0, 38.0)),
    ("BootBack", "boot_back", 0, None, ("quad", "Hips/ThighBack/ShinBack/FootBack")),
    ("LegFront", "leg", -3.6, (620, 1345), ("strip", "Hips/ThighFront", "Hips/ThighFront/ShinFront", -145.3, 38.0)),
    ("BootFront", "boot_front", 0, None, ("quad", "Hips/ThighFront/ShinFront/FootFront")),
    ("Body", "body", 0, None, ("quad", "Hips/Torso")),
    ("Hook", "hook", 0, None, ("quad", "Hips/Torso")),
    ("Pack", "pack", 0, None, ("quad", "Hips/Torso")),
    ("Flap", "flap", 0, None, ("quad", "Hips/Torso")),
    ("LanternArt", "lantern", 0, None, ("quad", B + "Lantern")),
    ("ScarfTail", "scarf_tail", 0, None, ("quad", "Hips/Torso")),
    ("GloveFront", "glove_front", 12.4, None, ("quad", B + "UpperArmFront/ForearmFront/HandFront")),
    ("ArmFront", "arm", 12.4, (545, 751), ("strip", B + "UpperArmFront", B + "UpperArmFront/ForearmFront", 95.0, 30.0)),
    ("HeadArt", "head", 0, None, ("quad", B + "Head")),
    ("Eye", "eye", 0, None, ("quad", B + "Head")),
    ("Brow", "brow", 0, None, ("quad", B + "Head")),
    ("ScarfWrap", "scarf_wrap", 0, None, ("quad", "Hips/Torso")),
    ("Cap", "cap", -9.0, None, ("quad", B + "Head")),
]

def place(part, rot, target):
    """Maps texture px (u, v) to rig coordinates."""
    a = P[part]["anchor"]
    t = target or P[part]["target"]
    c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    def f(u, v):
        x, y = (u - a[0]) / T, (v - a[1]) / T
        return (t[0] + x * c - y * s - ORIGIN[0], t[1] + x * s + y * c - ORIGIN[1])
    return f

def fmt(v):
    return ("%.2f" % v).rstrip("0").rstrip(".")

def uid(file):
    s = open(os.path.join(RIG_DIR, file + ".import")).read()
    return re.search(r'uid="([^"]+)"', s).group(1)

# The lantern's light: on the Lantern bone at the glass, lighting the kid and the world nearby.
LANTERN_LIGHT = ('[node name="LanternLight" type="PointLight2D" parent="Facing/Rig/Skeleton/Hips/Torso/Lantern"]\n'
                 'position = Vector2(0, 140)\ncolor = Color(1, 0.66, 0.3, 1)\nenergy = 0.4\n'
                 'texture = SubResource("lantern_glow")\ntexture_scale = 4.0\nheight = 12.0\n')
LANTERN_GLOW = ('[sub_resource type="Gradient" id="lantern_falloff"]\noffsets = PackedFloat32Array(0, 0.3, 1)\n'
                'colors = PackedColorArray(1, 1, 1, 1, 1, 1, 1, 0.5, 1, 1, 1, 0)\n\n'
                '[sub_resource type="GradientTexture2D" id="lantern_glow"]\ngradient = SubResource("lantern_falloff")\n'
                'width = 256\nheight = 256\nfill = 1\nfill_from = Vector2(0.5, 0.5)\nfill_to = Vector2(1, 0.5)\n')

def mesh(node, part, rot, target, kind):
    W, H = P[part]["size"]
    f = place(part, rot, target)
    if kind[0] == "quad":
        uvs = [(0, 0), (W, 0), (W, H), (0, H)]
        return [f(*q) for q in uvs], uvs, [[0, 1, 2, 3]], [(kind[1], [1.0] * 4)]
    _, upper, lower, joint, blend = kind
    ay = P[part]["anchor"][1]
    rows = int(round(H / (7.0 * T))) + 1
    left, right, w_low = [], [], []
    for i in range(rows):
        v = H * i / (rows - 1)
        left.append((0.0, v)); right.append((float(W), v))
        d = (v - ay) / T                        # px along the limb from the anchor
        u = min(1.0, max(0.0, (d - (joint - blend)) / (2.0 * blend)))
        w_low.append(u * u * (3.0 - 2.0 * u))
    uvs = left + right[::-1]
    wl = w_low + w_low[::-1]
    polys = [[i, i + 1, 2 * rows - 2 - i, 2 * rows - 1 - i] for i in range(rows - 1)]
    return [f(*q) for q in uvs], uvs, polys, [(upper, [1.0 - w for w in wl]), (lower, wl)]

tex = sorted({t for _, t, _, _, _ in LAYERS})
# Parts with a lighting map (from make_lighting_maps.py) get a CanvasTexture: picture + map.
lit = [t for t in tex if os.path.exists(os.path.join(RIG_DIR, t + "_n.png.import"))]
o = ['[gd_scene format=3 uid="uid://kln8tudhgilg"]\n',
     '[ext_resource type="Script" uid="uid://b6snx2cum8jjk" path="res://scripts/player.gd" id="1_script"]']
for t in tex:
    o.append('[ext_resource type="Texture2D" uid="%s" path="res://art/characters/naturalist/rig/%s.svg" id="rig_%s"]' % (uid(t + ".svg"), t, t))
for t in lit:
    o.append('[ext_resource type="Texture2D" uid="%s" path="res://art/characters/naturalist/rig/%s_n.png" id="rig_%s_n"]' % (uid(t + "_n.png"), t, t))
o.append('\n[sub_resource type="CapsuleShape2D" id="1_shape"]\nradius = 30.0\nheight = 160.0\n')
for t in lit:
    o.append('[sub_resource type="CanvasTexture" id="lit_%s"]\ndiffuse_texture = ExtResource("rig_%s")\nnormal_texture = ExtResource("rig_%s_n")\n' % (t, t, t))
o.append(LANTERN_GLOW)
o.append('[node name="Player" type="CharacterBody2D" unique_id=855665617]\nscript = ExtResource("1_script")\n')
o.append('[node name="CollisionShape2D" type="CollisionShape2D" parent="." unique_id=470771992]\nposition = Vector2(0, -80)\nshape = SubResource("1_shape")\n')
o.append('[node name="Facing" type="Node2D" parent="." unique_id=1372282291]\nscale = Vector2(0.12, 0.12)\n')
o.append('[node name="Rig" type="Node2D" parent="Facing" unique_id=1509542239]\ntexture_filter = 4\n')
o.append('[node name="Skeleton" type="Skeleton2D" parent="Facing/Rig"]\n')
joint_of = {n: k for n, _, k in BONES}
children = {}
for n, parent, _ in BONES:
    children.setdefault(parent, []).append(n)
for n, parent, key in BONES:
    pj = J[joint_of[parent.split("/")[-1]]] if parent else ORIGIN
    p = (J[key][0] - pj[0], J[key][1] - pj[1])
    o.append('[node name="%s" type="Bone2D" parent="Facing/Rig/Skeleton%s"]' % (n, "/" + parent if parent else ""))
    o.append("position = Vector2(%s, %s)" % (fmt(p[0]), fmt(p[1])))
    o.append("rest = Transform2D(1, 0, 0, 1, %s, %s)" % (fmt(p[0]), fmt(p[1])))
    full = (parent + "/" if parent else "") + n
    if full not in children:
        o += ["auto_calculate_length_and_angle = false", "length = 60.0", "bone_angle = %s.0" % LEAF_ANGLE.get(n, 90)]
    o.append("")
    if full == "Hips/Torso/Lantern":
        o.append(LANTERN_LIGHT)
for node, part, rot, target, kind in LAYERS:
    verts, uvs, polys, bones = mesh(node, part, rot, target, kind)
    o.append('[node name="%s" type="Polygon2D" parent="Facing/Rig"]' % node)
    o.append(('texture = SubResource("lit_%s")' if part in lit else 'texture = ExtResource("rig_%s")') % part)
    o.append('skeleton = NodePath("../Skeleton")')
    o.append("polygon = PackedVector2Array(" + ", ".join("%s, %s" % (fmt(x), fmt(y)) for x, y in verts) + ")")
    o.append("uv = PackedVector2Array(" + ", ".join("%s, %s" % (fmt(x), fmt(y)) for x, y in uvs) + ")")
    o.append("polygons = [" + ", ".join("PackedInt32Array(" + ", ".join(map(str, p)) + ")" for p in polys) + "]")
    o.append("bones = [" + ", ".join('NodePath("%s"), PackedFloat32Array(%s)' % (b, ", ".join(fmt(w) for w in ws)) for b, ws in bones) + "]")
    o.append("")
o.append('[node name="AnimationPlayer" type="AnimationPlayer" parent="." unique_id=1979449621]\n')
o.append('[node name="Camera2D" type="Camera2D" parent="." unique_id=197845224]\nposition = Vector2(0, -120)\nposition_smoothing_enabled = true\n')
open(OUT, "w").write("\n".join(o))
print("wrote", OUT, "with", len(BONES), "bones and", len(LAYERS), "layers")
