"""Builds a creature's rig from its art, using its config module in this folder.

Run from the repo root with a Python that has Pillow (on this Mac,
/usr/bin/python3, without -I), and Godot for drawing SVGs:
  GODOT=/path/to/Godot /usr/bin/python3 tools/creature_rig/build.py bubble_toad [steps]

Steps, in order (all four when none are given):
  cut       cut every picture into the creature's rig/ folder and list them in parts.json
  maps      make a lighting map for each picture
  pasteup   draw the rest pose next to the model sheet, to check the fit
            (writes the image given by --out, or one in the system's temp folder)
  scene     write the rig scene. It refuses if the scene changed since it last
            wrote it (edited or saved in the editor), since rebuilding would
            throw those changes away; fold them into the config first, or pass
            --force to replace them.
  animate   write the first-pass animations (from <creature>_anim.py) into the
            creature's own scene. It only replaces animations it wrote itself, and
            refuses if the scene has any made in the editor. Not run by default.
"""
import importlib, os, sys, tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rigkit as kit  # noqa: E402


def main():
    args = sys.argv[1:]
    out = None
    if "--out" in args:
        i = args.index("--out")
        out = args[i + 1]
        del args[i:i + 2]
    force = "--force" in args
    args = [a for a in args if a != "--force"]
    name, steps = args[0], args[1:] or ["cut", "maps", "pasteup", "scene"]
    cfg = importlib.import_module(name)
    src = os.path.join(kit.REPO, cfg.SOURCE)
    rig = os.path.join(kit.REPO, cfg.RIG)
    if "cut" in steps:
        print("cutting pictures into", cfg.RIG)
        pics = kit.Pictures(rig)
        cfg.cut(pics, src)
        pics.save()
        cfg = importlib.reload(cfg)          # its layers follow the pictures that exist
    parts = kit.load_parts(rig)
    with tempfile.TemporaryDirectory() as tmp:
        images = kit.rendered(rig, parts, tmp) if ("maps" in steps or "pasteup" in steps) else None
        if "maps" in steps:
            print("making lighting maps")
            kit.lighting_maps(cfg, rig, parts, images)
        if "pasteup" in steps:
            out = out or os.path.join(tempfile.gettempdir(), name + "-pasteup.png")
            kit.paste_up(cfg, rig, parts, images, out)
            print("paste-up:", out)
    if "scene" in steps:
        scene = os.path.join(kit.REPO, cfg.SCENE)
        if kit.scene_changed_since_written(rig, scene) and not force:
            raise SystemExit("%s has changed since this tool last wrote it (edited or saved in the editor). "
                             "Fold those changes into the config first, or pass --force to replace them." % cfg.SCENE)
        kit.write_scene(cfg, rig, parts, scene)
        kit.stamp_scene(rig, scene)
    if "animate" in steps:
        import animkit
        anim = importlib.import_module(name + "_anim")
        animkit.install(os.path.join(kit.REPO, cfg.CREATURE_SCENE), anim.all_animations())


if __name__ == "__main__":
    main()
