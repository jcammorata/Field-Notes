"""Writes a creature's first-pass animations into its scene (an AnimationLibrary
on its AnimationPlayer), from poses its animation module describes.

An animation is (length, loop, tracks, ease), where tracks maps a property path
(relative to the creature's root, such as "Facing/Visual/Rig/Skeleton/Float:position")
to (time, value) keys. Every animation keys every track in the module's TRACKS
that it doesn't say otherwise, so switching animations never leaves anything
behind. Values: floats, bools (discrete), and tuples for Vector2.
"""
import re

ANIM_ID = "creature_anim_"        # sub_resource ids this tool writes (and may replace)
LIBRARY_ID = "creature_anim_library"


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
    if isinstance(v, tuple):
        return "Vector2(%s, %s)" % (num(v[0]), num(v[1]))
    return num(float(v))


def track(i, path, keys, loop, ease):
    discrete = isinstance(keys[0][1], bool)
    if all(k[1] == keys[0][1] for k in keys):
        keys = keys[:1]                     # a constant track needs one key
    return "\n".join([
        'tracks/%d/type = "value"' % i, "tracks/%d/imported = false" % i, "tracks/%d/enabled = true" % i,
        'tracks/%d/path = NodePath("%s")' % (i, path), "tracks/%d/interp = %d" % (i, 1),
        "tracks/%d/loop_wrap = %s" % (i, "true" if loop else "false"), "tracks/%d/keys = {" % i,
        '"times": PackedFloat32Array(%s),' % ", ".join(num(t) for t, _ in keys),
        '"transitions": PackedFloat32Array(%s),' % ", ".join(num(1.0 if discrete else ease) for _ in keys),
        '"update": %d,' % (1 if discrete else 0), '"values": [%s]' % ", ".join(val(v) for _, v in keys), "}"])


def animation(name, length, loop, tracks, ease):
    lines = ['[sub_resource type="Animation" id="%s%s"]' % (ANIM_ID, name), 'resource_name = "%s"' % name,
             "length = %s" % num(length)] + (["loop_mode = 1"] if loop else []) + ["step = 0.0333"]
    lines += [track(i, p, sorted(keys), loop, ease) for i, (p, keys) in enumerate(sorted(tracks.items()))]
    return "\n".join(lines) + "\n"


def library(names):
    entries = ",\n".join('&"%s": SubResource("%s%s")' % (n, ANIM_ID, n) for n in sorted(names))
    return '[sub_resource type="AnimationLibrary" id="%s"]\n_data = {\n%s\n}\n' % (LIBRARY_ID, entries)


def fill(anims, defaults, everywhere):
    """Adds the tracks an animation leaves out: tracks in `everywhere` are keyed by
    every animation at their default; the rest only where the animation says."""
    out = {}
    for name, (length, loop, tracks, ease) in anims.items():
        t = dict(tracks)
        for path in everywhere:
            if path not in t:
                t[path] = [(0.0, defaults[path])]
        out[name] = (length, loop, t, ease)
    return out


def install(scene_path, anims, player_node="AnimationPlayer"):
    """Replaces the scene's animations and animation library with these. Refuses
    if the scene has animations this tool didn't write, so editor-made ones are
    never lost."""
    s = open(scene_path).read()
    ids = re.findall(r'\[sub_resource type="Animation(?:Library)?" id="([^"]+)"\]', s)
    foreign = [i for i in ids if not i.startswith(ANIM_ID)]
    if foreign:
        raise SystemExit("%s has animations this tool didn't write (%s); not replacing them."
                         % (scene_path, ", ".join(foreign)))
    # drop this tool's old animations and library
    s = re.sub(r'\[sub_resource type="Animation(?:Library)?" id="%s[^"]*"\]\n.*?(?=\n\[)' % ANIM_ID, "", s, flags=re.S)
    s = re.sub(r"\n{3,}", "\n\n", s)
    block = "\n".join(animation(n, *a) for n, a in anims.items()) + "\n" + library(anims) + "\n"
    i = s.index("\n[node ")
    s = s[:i] + "\n" + block + s[i + 1:]
    # point the AnimationPlayer at the library
    m = re.search(r'\[node name="%s"[^\]]*\]\n' % player_node, s)
    head_end = m.end()
    rest = s[head_end:]
    rest = re.sub(r'^libraries/ = SubResource\("[^"]+"\)\n', "", rest)
    s = s[:head_end] + 'libraries/ = SubResource("%s")\n' % LIBRARY_ID + rest
    open(scene_path, "w").write(s)
    print("wrote %d animations into %s: %s" % (len(anims), scene_path, ", ".join(sorted(anims))))
