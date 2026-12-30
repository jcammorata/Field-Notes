"""Makes a scene's world-art templates from the game itself (see docs/world-art-pipeline.md).

It renders the scene in Godot from a fixed view at 2x (in a scratch copy of the project,
so the repo gets no import files), then draws, in docs/references/<world>/templates/:
  <scene>-layout-16x9.png, <scene>-layout-3x2.png  flat layout guides to attach to key frame prompts
  <scene>-check-16x9.png        transparent: walkable top edges, HUD and controls, the kid's height
  <scene>-characters-16x9.png   transparent: the real kid and creatures, lit as in the game

Needs Godot, which opens a small window for a moment, and Python 3 with Pillow.
Run from the repo root:
  GODOT=/path/to/Godot python3 tools/world_art/make_templates.py
The scene's numbers are in SCENE below. Update them when the room's layout changes.
"""
import json
import os
import re
import shutil
import subprocess
import tempfile

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
PROJECT = os.path.join(REPO, "field-notes-starter")

# The test room, from test_room.tscn. World units are game pixels.
SCENE = {
    "name": "test-room",
    "world": "pond-valley",
    "path": "res://scenes/test_room.tscn",
    "view_center": [1200, 460],  # the key frame: world x 560..1840 (the camera sits 180 px above the kid's feet)
    "kid_node": "Player",
    "kid_at": [1080, 640],       # between the flower's ledge and the toad
    "hide": ["HUD", "TouchControls", "Background"],
    "hide_in_groups": ["Leaf"],
    "groups": {
        "kid": ["Player"],
        "toad": ["BubbleToad"],
        "flower": ["GlowFlower"],
        "moths": ["Glowmoth", "Glowmoth2", "Glowmoth3"],
        "rope": ["Rope"],
        "ground": ["Floor", "Ledge", "HighLedge"],
    },
    # Things that wander, pinned for the render so the guide is the same every time:
    # the moths in a ring around the flower's head.
    "place": {"Glowmoth": [845, 445], "Glowmoth2": [958, 425], "Glowmoth3": [900, 372]},
    "floor_top": 640,
    "blocks": [[733, 540, 1033, 580]],    # ledges the kid can't walk under: drawn solid down to the floor
    "shelves": [[1470, 291, 1770, 321]],  # ledges the kid walks under: drawn as floating shelves (raised 2026-11-12)
    "characters": ["kid", "toad"],        # what the characters overlay shows
    "kid_height": 165,                    # as the specs give it; the idle pose's breathing varies it by a pixel
}

SIZE = (2560, 1920)  # a 4:3 master at 2x, cropped to 16:9 and 3:2

# Flat guide colors. The world's spec names them in its prompts, so keep the two in step.
BG = (222, 219, 212)      # light gray: open for the painting
GROUND = (58, 61, 69)     # dark gray: what the kid walks on
GUIDE = [("flower", (198, 224, 74)), ("moths", (245, 215, 66)), ("toad", (79, 154, 148)), ("kid", (232, 131, 58))]

ZONE = (255, 60, 172)     # check overlay: HUD and controls
WALK = (0, 229, 255)      # check overlay: walkable top edges
FONT_FILE = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"


def render(out_dir):
    """Renders each group of things on its own into out_dir, using a scratch copy of the project."""
    godot = os.environ["GODOT"]
    tmp = tempfile.mkdtemp(prefix="world_art_")
    copy = os.path.join(tmp, "project")
    shutil.copytree(PROJECT, copy, ignore=shutil.ignore_patterns(".godot"))
    shutil.copy(os.path.join(HERE, "render_templates.gd"), copy)
    scene_file = os.path.join(PROJECT, SCENE["path"].replace("res://", ""))
    with open(scene_file) as f:
        uid = re.search(r'uid="(uid://[a-z0-9]+)"', f.readline()).group(1)
    with open(os.path.join(copy, "render_templates.tscn"), "w") as f:
        f.write('[gd_scene format=3]\n\n'
                '[ext_resource type="Script" path="res://render_templates.gd" id="1_s"]\n'
                '[ext_resource type="PackedScene" uid="%s" path="%s" id="2_room"]\n\n'
                '[node name="RenderTemplates" type="Node"]\nscript = ExtResource("1_s")\n\n'
                '[node name="Room" parent="." instance=ExtResource("2_room")]\n' % (uid, SCENE["path"]))
    config = dict(SCENE, size=list(SIZE))
    config_file = os.path.join(tmp, "config.json")
    with open(config_file, "w") as f:
        json.dump(config, f)
    try:
        subprocess.run([godot, "--headless", "--path", copy, "--import"], check=True, capture_output=True)
        run = subprocess.run([godot, "--path", copy, "res://render_templates.tscn", "--resolution", "640x360",
                              "--position", "40,40", "--always-on-top", "--quit-after", "3000", "--",
                              "--out=" + out_dir, "--config=" + config_file], capture_output=True, text=True)
        if "RENDER DONE" not in run.stdout:
            raise SystemExit("The render didn't finish:\n" + run.stdout + run.stderr)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


class Frame:
    """Maps world positions to the master's pixels."""

    def __init__(self):
        self.ox = SCENE["view_center"][0] - SIZE[0] / 4  # zoom 2: the master covers SIZE / 2 world px
        self.oy = SCENE["view_center"][1] - SIZE[1] / 4
        self.top169 = (SIZE[1] - SIZE[0] * 9 // 16) // 2
        self.h32 = round(SIZE[0] * 2 / 3)
        self.top32 = (SIZE[1] - self.h32) // 2

    def __call__(self, x, y):
        return round((x - self.ox) * 2), round((y - self.oy) * 2)


def mask(renders, name, threshold=128):
    a = Image.open(os.path.join(renders, name + ".png")).convert("RGBA").getchannel("A")
    return a.point(lambda v: 255 if v >= threshold else 0)


def layout(renders, out, fr):
    w, h = SIZE
    img = Image.new("RGB", SIZE, BG)
    d = ImageDraw.Draw(img)
    d.rectangle([0, fr(0, SCENE["floor_top"])[1], w, h], fill=GROUND)  # the ground's front fills the bottom
    for x0, y0, x1, _y1 in SCENE["blocks"]:
        a, b = fr(x0, y0)
        c, e = fr(x1, SCENE["floor_top"])
        d.rectangle([a, b, c - 1, e], fill=GROUND)
    for x0, y0, x1, y1 in SCENE["shelves"]:
        a, b = fr(x0, y0)
        c, e = fr(x1, y1)
        d.rectangle([a, b, c - 1, e - 1], fill=GROUND)
    for name, color in GUIDE:
        img.paste(color, (0, 0), mask(renders, name))
    n = SCENE["name"]
    img.crop((0, fr.top169, w, fr.top169 + w * 9 // 16)).save(os.path.join(out, n + "-layout-16x9.png"))
    img.crop((0, fr.top32, w, fr.top32 + fr.h32)).save(os.path.join(out, n + "-layout-3x2.png"))


def label(d, xy, text, size=34, anchor="la"):
    d.text(xy, text, font=ImageFont.truetype(FONT_FILE, size), fill=(255, 255, 255), anchor=anchor,
           stroke_width=5, stroke_fill=(20, 20, 30))


def check(renders, out, fr):
    w = SIZE[0]
    h = w * 9 // 16  # the 16:9 game frame at 2x: 2560x1440
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fill, line = ZONE + (50,), ZONE + (235,)
    # The HUD (hud.tscn) and touch controls (touch_controls.tscn), at 2x, anchored to the frame's corners.
    d.rounded_rectangle([220, 32, 1232, 184], radius=24, fill=fill, outline=line, width=5)      # backpack bar
    d.ellipse([w - 388, 32, w - 220, 200], fill=fill, outline=line, width=5)                     # journal button
    d.rectangle([0, h - 1080, 1240, h - 1], outline=ZONE + (120,), width=3)                      # stick area
    d.ellipse([480 - 206, h - 400 - 206, 480 + 206, h - 400 + 206], fill=fill, outline=line, width=5)  # stick
    d.ellipse([w - 908, h - 468, w - 652, h - 212], fill=fill, outline=line, width=5)            # Use
    d.ellipse([w - 540, h - 500, w - 220, h - 180], fill=fill, outline=line, width=5)            # Jump
    # Walkable top edges.
    floor_y = fr(0, SCENE["floor_top"])[1] - fr.top169
    d.line([0, floor_y, w, floor_y], fill=WALK + (255,), width=6)
    for x0, y0, x1, _y1 in SCENE["blocks"] + SCENE["shelves"]:
        a, b = fr(x0, y0)
        c, _b = fr(x1, y0)
        d.line([a, b - fr.top169, c, b - fr.top169], fill=WALK + (255,), width=6)
    # The kid's height.
    kb = mask(renders, "kid").getbbox()
    top, bottom, x = kb[1] - fr.top169, kb[3] - fr.top169, kb[2] + 24
    for seg in ([x, top, x, bottom], [x - 14, top, x + 14, top], [x - 14, bottom, x + 14, bottom]):
        d.line(seg, fill=(255, 255, 255, 255), width=4)
    label(d, (726, 108), "backpack bar", anchor="mm")
    label(d, (w - 304, 232), "journal", anchor="mt")
    label(d, (24, h - 24), "stick area: the stick appears where the thumb lands", 28, anchor="ld")
    label(d, (480, h - 400), "stick", anchor="mm")
    label(d, (w - 780, h - 340), "Use", anchor="mm")
    label(d, (w - 380, h - 340), "Jump", anchor="mm")
    label(d, (x + 22, (top + bottom) // 2), "kid: about %d px tall\nin the game" % SCENE["kid_height"], 28, anchor="lm")
    label(d, (1180, floor_y + 18), "ground: feet stand on this line", 28, anchor="mt")
    for rect, text in [(r, "ledge top") for r in SCENE["blocks"]] + [(r, "high ledge top") for r in SCENE["shelves"]]:
        a, b = fr(rect[0], rect[1])
        label(d, (a, b - fr.top169 - 14), text, 28, anchor="ld")
    img.save(os.path.join(out, SCENE["name"] + "-check-16x9.png"))


def characters(renders, out, fr):
    chars = Image.open(os.path.join(renders, "chars.png")).convert("RGBA")
    keep = Image.new("L", SIZE, 0)
    for name in SCENE["characters"]:
        keep.paste(255, (0, 0), mask(renders, name, threshold=1))
    chars.putalpha(Image.composite(chars.getchannel("A"), Image.new("L", SIZE, 0), keep))
    w = SIZE[0]
    chars.crop((0, fr.top169, w, fr.top169 + w * 9 // 16)).save(
        os.path.join(out, SCENE["name"] + "-characters-16x9.png"))


def main():
    out = os.path.join(REPO, "docs", "references", SCENE["world"], "templates")
    os.makedirs(out, exist_ok=True)
    renders = tempfile.mkdtemp(prefix="world_art_renders_")
    try:
        render(renders)
        fr = Frame()
        layout(renders, out, fr)
        check(renders, out, fr)
        characters(renders, out, fr)
    finally:
        shutil.rmtree(renders, ignore_errors=True)
    print("Templates written to", out)


if __name__ == "__main__":
    main()
