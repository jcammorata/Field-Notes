"""Writes the naturalist's first-pass animations into player.tscn: RESET, idle,
walk, jump and fall, posed from the key pose sheet (naturalist_poses.py).

Every animation keys the same tracks (bone rotations, the Hips position, the
Rig's scale, which swap pictures show, and whether the near arm draws above
the head), so switching animations never leaves anything behind. The
AnimationPlayer gets a 0.1 s blend between animations, and Force Continuous
for on/off tracks so swaps follow the playing animation during a blend.

It refuses a scene that already has animations, so edits made in the editor
are never overwritten. Run from the repo root:
  python3 -I tools/naturalist_rig/make_animations.py field-notes-starter/scenes/player.tscn field-notes-starter/scenes/player.tscn
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from naturalist_poses import JUMP, PATH, STANDING, SWAPS, hips_position, walk_length, walk_poses

ROT = ["Torso", "Head", "UpperArmFront", "ForearmFront", "HandFront", "UpperArmBack", "ForearmBack", "HandBack",
       "ThighFront", "ShinFront", "FootFront", "ThighBack", "ShinBack", "FootBack"]
VIS = ["GloveFront", "GloveFrontFist", "GloveFrontOpen", "GloveBack", "GloveBackFist", "GloveBackOpen",
       "Eye", "EyeClosed", "ScarfTail", "ScarfTailStream"]
SWAP_PICS = {n for s in SWAPS.values() for n in s[0]}
ON_TOP = ["GloveFront", "GloveFrontFist", "GloveFrontOpen", "ArmFront"]
B = "Facing/Rig/Skeleton/"


def num(v):
    """A float as Godot writes it, always with a decimal point: an integer-looking
    first key would make the whole track integer, and blending would round it."""
    s = ("%.4f" % v).rstrip("0")
    if s.endswith("."):
        s += "0"
    return "0.0" if s == "-0.0" else s


def val(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, tuple):
        return "Vector2(%s, %s)" % (num(v[0]), num(v[1]))
    return num(v)


def pose_values(p):
    """Track path -> value for one pose."""
    out = {B + "%s:rotation" % PATH[b]: float(p.get(b, 0.0)) for b in ROT}
    hips = hips_position(p)
    out[B + "Hips:position"] = (round(hips[0], 2), round(hips[1], 2))
    sc = p.get("scale", [1, 1])
    out["Facing/Rig:scale"] = (float(sc[0]), float(sc[1]))
    shown, hidden = set(), set()
    for s in p.get("swaps", []):
        shown |= set(SWAPS[s][0])
        hidden |= set(SWAPS[s][1])
    for n in VIS:
        out["Facing/Rig/%s:visible" % n] = (n in shown) or (n not in SWAP_PICS and n not in hidden)
    for n in ON_TOP:
        out["Facing/Rig/%s:z_index" % n] = 1 if p.get("arm_on_top") else 0
    return out


def track(i, path, keys, interp, loop, transition):
    if all(k[1] == keys[0][1] for k in keys):
        keys = keys[:1]                     # a constant track needs one key
    discrete = path.endswith(":visible") or path.endswith(":z_index")
    return "\n".join([
        'tracks/%d/type = "value"' % i, "tracks/%d/imported = false" % i, "tracks/%d/enabled = true" % i,
        'tracks/%d/path = NodePath("%s")' % (i, path), "tracks/%d/interp = %d" % (i, 1 if discrete else interp),
        "tracks/%d/loop_wrap = %s" % (i, "true" if loop else "false"), "tracks/%d/keys = {" % i,
        '"times": PackedFloat32Array(%s),' % ", ".join(num(t) for t, _ in keys),
        '"transitions": PackedFloat32Array(%s),' % ", ".join(num(transition) for _ in keys),
        '"update": %d,' % (1 if discrete else 0), '"values": [%s]' % ", ".join(val(v) for _, v in keys), "}"])


def animation(name, length, loop, keyed, interp=2, transition=1.0, extra=None):
    """keyed: (time, pose) pairs. extra: track path -> keys, replacing that track."""
    tracks = {}
    for t, p in keyed:
        for path, v in pose_values(p).items():
            tracks.setdefault(path, []).append((t, v))
    tracks.update(extra or {})
    lines = ['[sub_resource type="Animation" id="anim_%s"]' % name, 'resource_name = "%s"' % name,
             "length = %s" % num(length)] + (["loop_mode = 1"] if loop else []) + ["step = 0.0333"]
    lines += [track(i, path, keys, interp, loop, transition) for i, (path, keys) in enumerate(tracks.items())]
    return "\n".join(lines) + "\n"


def build():
    anims = [animation("RESET", 0.001, False, [(0.0, {})])]
    # idle: breathing (the Rig grows 1.2% taller from the feet), a look up, one blink
    idle_extra = {
        "Facing/Rig:scale": [(0.0, (1.0, 1.0)), (1.0, (1.0, 1.012)), (2.0, (1.0, 1.0)), (3.0, (1.0, 1.012))],
        B + "Hips/Torso:rotation": [(0.0, 0.0), (1.0, -0.012), (2.0, 0.0), (3.0, -0.012)],
        B + "Hips/Torso/Head:rotation": [(0.0, 0.0), (1.7, 0.0), (2.2, -0.13), (3.0, -0.13), (3.5, 0.0)],
        B + "Hips/Torso/UpperArmFront:rotation": [(0.0, 0.0), (1.0, 0.025), (2.0, 0.0), (3.0, 0.025)],
        B + "Hips/Torso/UpperArmFront/ForearmFront:rotation": [(0.0, 0.0), (1.0, -0.035), (2.0, 0.0), (3.0, -0.035)],
        B + "Hips/Torso/UpperArmBack:rotation": [(0.0, 0.0), (1.0, -0.02), (2.0, 0.0), (3.0, -0.02)],
        "Facing/Rig/Eye:visible": [(0.0, True), (0.9, False), (1.02, True)],
        "Facing/Rig/EyeClosed:visible": [(0.0, False), (0.9, True), (1.02, False)],
    }
    anims.append(animation("idle", 4.0, True, [(0.0, STANDING)], interp=1, transition=-1.8, extra=idle_extra))
    length = walk_length()
    anims.append(animation("walk", length, True, [(i * length / 8, p) for i, p in enumerate(walk_poses())]))
    anims.append(animation("jump", 0.36, False, [(0.0, JUMP["launch"]), (0.3, JUMP["apex"])], interp=1, transition=-1.6))
    anims.append(animation("fall", 0.32, False, [(0.0, JUMP["apex"]), (0.28, JUMP["fall"])], interp=1, transition=-1.6))
    lib = ['[sub_resource type="AnimationLibrary" id="anim_library"]', "_data = {",
           ",\n".join('&"%s": SubResource("anim_%s")' % (a, a) for a in ("RESET", "fall", "idle", "jump", "walk")), "}\n"]
    return "\n".join(anims) + "\n" + "\n".join(lib)


if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    s = open(src).read()
    if 'type="Animation"' in s or "libraries = {" in s:
        raise SystemExit("The scene already has animations; not overwriting them.")
    i = s.index("\n[node ")                   # resources go before the first node
    s = s[:i] + "\n\n" + build() + s[i:]
    m = re.search(r'\[node name="AnimationPlayer" type="AnimationPlayer" parent="\."[^\n]*\]\n', s)
    s = (s[:m.end()] + 'libraries = {\n&"": SubResource("anim_library")\n}\n'
         "callback_mode_discrete = 2\nplayback_default_blend_time = 0.1\n" + s[m.end():])
    open(dst, "w").write(s)
    print("wrote", dst, "(walk cycle %.3f s)" % walk_length())
