"""Bakes the blur into a scene's layer pictures (see docs/world-art-pipeline.md).

Layer art is painted sharp at twice game size. For each layer, this blurs every picture by
the layer's amount and saves it at game size, ready for the scene's DepthLayer:
  field-notes-starter/art/world/<world>/source/<scene>/<layer>/<piece>.png   sharp, 2x
  field-notes-starter/art/world/<world>/<scene>/<layer>/<piece>.png          blurred, 1x
Blurring here instead of in the game costs phones nothing while playing. Each blurred
picture gets a clear margin as wide as its blur, on every side, so its center stays put
and the scene's placements still fit after a re-bake.

Needs Python 3 with Pillow. Run from the repo root:
  python3 tools/world_art/bake_layers.py
or name layers to bake only those:
  python3 tools/world_art/bake_layers.py ground_near ground_close
Re-run it after changing a source picture or a layer's blur, then let Godot re-import.
"""
import os
import shutil
import sys

from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(os.path.dirname(os.path.dirname(HERE)), "field-notes-starter", "art", "world")

# Each scene's layers and their blur, as the Gaussian's spread in game pixels. 0 bakes the
# picture at game size without blurring. None copies it as painted, at 2x and unblurred: for
# the path, the crispest art in the scene. The foreground's two layers share one folder.
SCENES = {
    ("pond_valley", "test_room"): {
        "far": 7.0,
        "middle": 4.0,
        "mist": 0.0,
        "near": 1.5,
        "near_plants": 1.5,
        "path_back": None,
        "path": None,
        "path_plants": None,
        # The ground in front of the path (sheet W8): the floor's pattern, which its shader blurs
        # by nearness, and the things standing on it, blurrier the closer they are.
        "ground_plane": None,
        "ground_near": 3.5,
        "ground_near_plants": 3.5,
        "ground_close": 9.0,
        "ground_close_plants": 9.0,
        "foreground": 12.0,
    },
}


def bake(src, dst, blur):
    if blur is None:
        shutil.copyfile(src, dst)
        return
    img = Image.open(src).convert("RGBA")
    # Work premultiplied, so see-through edges don't pick up a dark fringe.
    img = img.convert("RGBa").resize((img.width // 2, img.height // 2), Image.LANCZOS)
    if blur > 0:
        pad = int(blur * 3 + 0.5)
        padded = Image.new("RGBa", (img.width + pad * 2, img.height + pad * 2), (0, 0, 0, 0))
        padded.paste(img, (pad, pad))
        img = padded.filter(ImageFilter.GaussianBlur(blur))
    img.convert("RGBA").save(dst)


def main():
    only = sys.argv[1:]
    for (world, scene), layers in SCENES.items():
        for layer, blur in layers.items():
            if only and layer not in only:
                continue
            src_dir = os.path.join(ART, world, "source", scene, layer)
            dst_dir = os.path.join(ART, world, scene, layer)
            if not os.path.isdir(src_dir):
                print("no pictures for", world, scene, layer)
                continue
            os.makedirs(dst_dir, exist_ok=True)
            for name in sorted(os.listdir(src_dir)):
                if name.endswith(".png"):
                    bake(os.path.join(src_dir, name), os.path.join(dst_dir, name), blur)
                    print("baked %s/%s/%s/%s (%s)" % (world, scene, layer, name, "2x, unblurred" if blur is None else "blur %.1f" % blur))


if __name__ == "__main__":
    main()
