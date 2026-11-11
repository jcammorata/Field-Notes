"""Shared helpers for building a creature's cutout rig from its art.

Each creature has a config module in this folder (bubble_toad.py is the first),
and build.py runs the steps on it. See README.md.

Coordinates: "model px" are pixels of the creature's model sheet, where its rest
pose is drawn. Each picture records where it sits in the rest pose: its texture
point `anchor` lands on the model point `target`, turned `rot` degrees clockwise
and scaled `scale` model px per texture px. The rig scene puts its origin at the
config's ORIGIN (the ground under the creature) and scales model px down to
game px with GAME_SCALE.
"""
import json, math, os, re, subprocess, sys, tempfile
from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
GAME = os.path.join(REPO, "field-notes-starter")
NATURALIST = os.path.join(REPO, "tools", "naturalist_rig")
sys.path.insert(0, NATURALIST)
from make_lighting_maps import make_map  # noqa: E402  (the kid's lighting maps, shared)

GODOT = os.environ.get("GODOT", "godot")
OUTLINE = (33, 26, 21)  # the house outline colour, #211a15
PICTURE_IMPORT = ('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\n'
                  'mipmaps/generate=true\nsvg/scale=1.0\n')
MAP_IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\nmipmaps/generate=true\n'


# ---------------------------------------------------------------- SVG parts

def render_svgs(jobs, out_dir):
    """Draws SVGs to PNGs with Godot's own SVG renderer, the one the importer
    uses. jobs: (name, svg_text, scale) triples; writes out_dir/<name>.png."""
    with tempfile.TemporaryDirectory() as tmp:
        proj = os.path.join(tmp, "proj")
        os.mkdir(proj)
        open(os.path.join(proj, "project.godot"), "w").write(
            'config_version=5\n\n[application]\n\nconfig/name="rasterize"\n')
        args = [GODOT, "--headless", "--path", proj, "--script", os.path.join(NATURALIST, "rasterize_svgs.gd"),
                "--quit-after", "600", "--", out_dir]
        for name, text, scale in jobs:
            path = os.path.join(tmp, name + ".svg")
            open(path, "w").write(text)
            args += [path, str(scale)]
        subprocess.run(args, check=True, timeout=600, capture_output=True)


def svg_groups(path):
    """The sheet's viewBox size, and id -> element text for each top-level
    group (an Inkscape layer), without Inkscape's own attributes."""
    text = open(path).read()
    vb = [float(v) for v in re.search(r'viewBox="([^"]+)"', text).group(1).split()]
    groups = {}
    for m in re.finditer(r'<g id="([^"]+)"[^>]*>.*?</g>', text, re.S):
        groups[m.group(1)] = re.sub(r'\s(?:inkscape|sodipodi):[a-z]+="[^"]*"', "", m.group(0))
    return (vb[2], vb[3]), groups


def svg_bounds(size, groups, ids):
    """id -> (x0, y0, x1, y1): each group's drawn bounds in sheet units,
    measured on a render at 4 px per unit."""
    jobs = [(gid, '<svg xmlns="http://www.w3.org/2000/svg" width="%g" height="%g" viewBox="0 0 %g %g">%s</svg>'
             % (size[0], size[1], size[0], size[1], groups[gid]), 4.0) for gid in ids]
    with tempfile.TemporaryDirectory() as out:
        render_svgs(jobs, out)
        boxes = {}
        for gid in ids:
            bb = Image.open(os.path.join(out, gid + ".png")).getchannel("A").getbbox()
            boxes[gid] = tuple(v / 4.0 for v in bb)
    return boxes


def svg_picture(group, box, k, pad):
    """One group cut into its own SVG at k texture px per sheet unit, with pad
    units of margin. Returns the SVG text, its size, and the texture point of
    the group's centre."""
    x0, y0 = box[0] - pad, box[1] - pad
    w, h = box[2] - box[0] + 2 * pad, box[3] - box[1] + 2 * pad
    W, H = int(math.ceil(w * k)), int(math.ceil(h * k))
    text = ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">'
            '<g transform="matrix(%.6f 0 0 %.6f %.4f %.4f)">%s</g></svg>' % (W, H, W, H, k, k, -x0 * k, -y0 * k, group))
    centre = (((box[0] + box[2]) / 2 - x0) * k, ((box[1] + box[3]) / 2 - y0) * k)
    return text, (W, H), centre


# ---------------------------------------------------------------- PNG parts

def solid(img, at_least=128):
    return img.getchannel("A").point(lambda v: 255 if v >= at_least else 0)


def dark(img, below=80):
    """Outline pixels: opaque and dark."""
    lum = img.convert("RGB").convert("L")
    return ImageChops.multiply(lum.point(lambda v: 255 if v < below else 0), solid(img))


def fill_down(img, hole):
    """Fills the hole (a 0/255 mask) column by column, blending from the pixel
    above it to the pixel below, which suits a hole left by something lying
    across, such as a tongue."""
    out = img.copy()
    p, h = out.load(), hole.load()
    W, H = img.size
    for x in range(W):
        y = 0
        while y < H:
            if not h[x, y]:
                y += 1
                continue
            y0 = y
            while y < H and h[x, y]:
                y += 1
            top = p[x, y0 - 1] if y0 > 0 else p[x, y]
            bot = p[x, y] if y < H else top
            n = y - y0 + 1
            for i in range(y0, y):
                t = (i - y0 + 1) / float(n)
                p[x, i] = tuple(int(round(top[c] * (1 - t) + bot[c] * t)) for c in range(4))
    return out


def bleed(img, solid_mask, px):
    """The image with the colours of the pixels in solid_mask (a 0/255 mask) spread
    outward by px pixels, each new pixel taking the average of its spread neighbours.
    Under a soft edge this shows the fill's own colour, not an outline's."""
    out = img.copy()
    p = out.load()
    done = solid_mask.copy()
    d = done.load()
    W, H = img.size
    for _ in range(px):
        ring = [(x, y) for y in range(H) for x in range(W) if not d[x, y] and any(
            0 <= x + dx < W and 0 <= y + dy < H and d[x + dx, y + dy]
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        for x, y in ring:
            near = [p[x + dx, y + dy] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1))
                    if 0 <= x + dx < W and 0 <= y + dy < H and d[x + dx, y + dy]]
            p[x, y] = tuple(sum(c[i] for c in near) // len(near) for i in range(3)) + (255,)
        for x, y in ring:
            d[x, y] = 255
    return out


def changed(a, b, more_than=0):
    """Where two same-size RGBA images differ (transparent pixels compare equal)."""
    def on_black(im):
        return Image.alpha_composite(Image.new("RGBA", im.size, (0, 0, 0, 255)), im).convert("RGB")
    d = ImageChops.difference(on_black(a), on_black(b)).convert("L")
    da = ImageChops.difference(a.getchannel("A"), b.getchannel("A"))
    return ImageChops.lighter(d, da).point(lambda v: 255 if v > more_than else 0)


def flood(passable, seed):
    """The region of `passable` (a 0/255 mask) connected to the seed point."""
    m = passable.copy()
    ImageDraw.floodfill(m, seed, 128)
    return m.point(lambda v: 255 if v == 128 else 0)


def grow(mask, px):
    """The mask, grown by px pixels."""
    return mask.filter(ImageFilter.MaxFilter(2 * px + 1))


def keep(img, mask):
    """The image inside the mask (a 0/255 mask), clear outside it."""
    return Image.composite(img, Image.new("RGBA", img.size, (0, 0, 0, 0)), mask)


def polygon_mask(size, points):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon(points, fill=255)
    return m


def half(img):
    """Halves an RGBA image's size, averaging in premultiplied colour so edges
    don't darken. The size must be even."""
    return img.convert("RGBa").resize((img.size[0] // 2, img.size[1] // 2), Image.BOX).convert("RGBA")


def png_picture(img, to_model, pad=8):
    """Cuts a piece drawn on a source frame (such as a head crop) into a
    picture at half the frame's resolution. to_model = (x, y, s): frame px p
    sits at model px (x, y) + s * p. Returns the picture, its offset in the
    frame, and its placement."""
    bb = img.getchannel("A").getbbox()
    x0 = max(0, (bb[0] - pad) // 2 * 2)
    y0 = max(0, (bb[1] - pad) // 2 * 2)
    x1 = (bb[2] + pad + 1) // 2 * 2
    y1 = (bb[3] + pad + 1) // 2 * 2
    canvas = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))
    canvas.paste(img.crop((x0, y0, min(x1, img.size[0]), min(y1, img.size[1]))), (0, 0))
    pic = half(canvas)
    W, H = pic.size
    place = {"anchor": [W / 2.0, H / 2.0],
             "target": [to_model[0] + to_model[2] * (x0 + W), to_model[1] + to_model[2] * (y0 + H)],
             "rot": 0.0, "scale": to_model[2] * 2}
    return pic, (x0, y0), place


# ---------------------------------------------------------------- pictures

class Pictures:
    """The rig's pictures: writes them to rig/ and records them in parts.json."""

    def __init__(self, rig_dir):
        self.dir = rig_dir
        os.makedirs(rig_dir, exist_ok=True)
        self.parts = {}

    def add_svg(self, name, text, size, centre, target, rot=0.0, scale=1.0):
        self._write(name + ".svg", text, size, {"anchor": list(centre), "target": list(target), "rot": rot, "scale": scale})

    def add_png(self, name, img, place, extra=None):
        path = os.path.join(self.dir, name + ".png")
        img.save(path)
        self._record(name + ".png", img.size, place, extra)

    def _write(self, file, text, size, place):
        open(os.path.join(self.dir, file), "w").write(text)
        self._record(file, size, place, None)

    def _record(self, file, size, place, extra):
        if not os.path.exists(os.path.join(self.dir, file + ".import")):
            open(os.path.join(self.dir, file + ".import"), "w").write(PICTURE_IMPORT)
        entry = {"file": file, "size": list(size)}
        entry.update(place)
        entry.update(extra or {})
        self.parts[file.rsplit(".", 1)[0]] = entry
        print("  %-22s %4dx%-4d" % (file, size[0], size[1]))

    def save(self):
        json.dump({"parts": self.parts}, open(os.path.join(self.dir, "parts.json"), "w"), indent=1)


def load_parts(rig_dir):
    return json.load(open(os.path.join(rig_dir, "parts.json")))["parts"]


def rendered(rig_dir, parts, tmp):
    """name -> RGBA image of each picture at texture size (SVGs drawn by Godot)."""
    svgs = [(n, open(os.path.join(rig_dir, p["file"])).read(), 1.0) for n, p in parts.items() if p["file"].endswith(".svg")]
    if svgs:
        render_svgs(svgs, tmp)
    out = {}
    for n, p in parts.items():
        path = os.path.join(tmp, n + ".png") if p["file"].endswith(".svg") else os.path.join(rig_dir, p["file"])
        out[n] = Image.open(path).convert("RGBA")
    return out


def placement(part, layer):
    """A layer's placement: its picture's, with the layer's overrides."""
    pl = {k: part[k] for k in ("anchor", "target", "rot", "scale")}
    pl.update({k: layer[k] for k in ("target", "rot", "scale") if k in layer})
    return pl


def mapper(pl, origin=(0.0, 0.0)):
    """Texture px -> model px (minus origin) for a placement."""
    c, s = math.cos(math.radians(pl["rot"])), math.sin(math.radians(pl["rot"]))
    a, t, k = pl["anchor"], pl["target"], pl["scale"]

    def f(u, v):
        x, y = (u - a[0]) * k, (v - a[1]) * k
        return (t[0] + x * c - y * s - origin[0], t[1] + x * s + y * c - origin[1])
    return f


# ---------------------------------------------------------------- lighting maps

def lighting_maps(cfg, rig_dir, parts, images):
    """Writes <part>_n.png for each picture. Pictures listed in cfg.MAP_FROM
    take the matching piece of another picture's map instead, so swaps shade
    exactly like the head they sit on."""
    soft = getattr(cfg, "MAP_SOFTER", {})
    skip = getattr(cfg, "MAP_SKIP", set())
    borrow = cfg.map_from(parts) if hasattr(cfg, "map_from") else {}
    maps = {}
    for n in sorted(parts):
        if n in skip or n in borrow:
            continue
        m = soft.get(n, 1.0)
        maps[n] = make_map(images[n].getchannel("A"), 1.0 * m, 2.2 * m)
    for n, src in borrow.items():
        if n not in parts:
            continue
        # the swap's texture offset inside the source picture, from their placements
        p, q = parts[n], parts[src]
        ox = q["anchor"][0] + (p["target"][0] - q["target"][0]) / q["scale"] - p["anchor"][0] * p["scale"] / q["scale"]
        oy = q["anchor"][1] + (p["target"][1] - q["target"][1]) / q["scale"] - p["anchor"][1] * p["scale"] / q["scale"]
        W, H = p["size"]
        box = (ox / 2.0, oy / 2.0, (ox + W) / 2.0, (oy + H) / 2.0)
        pad = 64                     # flat (facing the viewer) beyond the source map's edges
        src_map = Image.new("RGB", (maps[src].size[0] + 2 * pad, maps[src].size[1] + 2 * pad), (128, 128, 255))
        src_map.paste(maps[src], (pad, pad))
        box = tuple(v + pad for v in box)
        maps[n] = src_map.resize(((W + 1) // 2, (H + 1) // 2), Image.BICUBIC, box=box)
    for n, img in maps.items():
        dst = os.path.join(rig_dir, n + "_n.png")
        img.save(dst)
        if not os.path.exists(dst + ".import"):
            open(dst + ".import", "w").write(MAP_IMPORT)
        print("  %s_n.png" % n)


# ---------------------------------------------------------------- paste-up

def draw_rest(cfg, parts, images, box, z_sorted=True):
    """The rest pose in model px over `box`, as an RGBA image."""
    W, H = box[2] - box[0], box[3] - box[1]
    canvas = Image.new("RGBa", (W, H), (0, 0, 0, 0))
    hidden = set()
    for L in visible_order(cfg):
        part = parts[L["picture"]]
        pl = placement(part, L)
        c, s = math.cos(math.radians(pl["rot"])), math.sin(math.radians(pl["rot"]))
        k, a, t = pl["scale"], pl["anchor"], pl["target"]
        tx, ty = t[0] - box[0], t[1] - box[1]
        data = (c / k, s / k, a[0] - (c * tx + s * ty) / k, -s / k, c / k, a[1] - (-s * tx + c * ty) / k)
        layer = images[L["picture"]].convert("RGBa").transform((W, H), Image.AFFINE, data, Image.BICUBIC)
        canvas = Image.alpha_composite(canvas.convert("RGBA"), layer.convert("RGBA")).convert("RGBa")
    return canvas.convert("RGBA")


def visible_order(cfg):
    """The layers shown at rest, in draw order (z_index first, then scene order, with
    layers shown behind their parent just before it)."""
    shown = []
    off = set()
    index = {L["name"]: i for i, L in enumerate(cfg.LAYERS) if "name" in L}
    for i, L in enumerate(cfg.LAYERS):
        if "picture" not in L:
            continue
        if L.get("hidden") or L.get("parent") in off or L.get("mask"):
            off.add(L["name"])
            continue
        at = (index[L["parent"]] - 0.5 + i * 1e-4) if L.get("behind") and L.get("parent") in index else i
        shown.append((L.get("z", 0), at, L))
    return [L for _, _, L in sorted(shown, key=lambda t: (t[0], t[1]))]


def paste_up(cfg, rig_dir, parts, images, out_png):
    """The model sheet's rest pose, the paste-up of the parts, and an overlay of
    their outlines (sheet in blue, parts in red)."""
    box = cfg.MODEL_BOX
    sheet = Image.open(os.path.join(REPO, cfg.MODEL_SHEET)).convert("RGBA").crop(box)
    rest = draw_rest(cfg, parts, images, box)
    bg = (214, 226, 236, 255)

    def on_bg(im):
        return Image.alpha_composite(Image.new("RGBA", im.size, bg), im)
    grey = on_bg(sheet).convert("L").point(lambda v: 160 + v * 95 // 255).convert("RGBA")
    blue = Image.new("RGBA", sheet.size, (0, 70, 255, 255))
    blue.putalpha(dark(sheet).point(lambda v: v * 150 // 255))
    red = Image.new("RGBA", rest.size, (230, 0, 0, 255))
    red.putalpha(dark(rest).point(lambda v: v * 190 // 255))
    over = Image.alpha_composite(Image.alpha_composite(grey, blue), red)
    W, H = sheet.size
    out = Image.new("RGBA", (W, H * 3 + 40), (255, 255, 255, 255))
    out.paste(on_bg(sheet), (0, 0))
    out.paste(on_bg(rest), (0, H + 20))
    out.paste(over, (0, 2 * H + 40))
    out.convert("RGB").save(out_png)
    return rest


# ---------------------------------------------------------------- scene

def fmt(v):
    s = ("%.3f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def bone_paths(cfg):
    """bone name -> its path under the Skeleton2D, and its joint in model px."""
    parent = {b[0]: b[1] for b in cfg.BONES}
    paths = {}
    for b in cfg.BONES:
        chain, n = [], b[0]
        while n:
            chain.append(n)
            n = parent[n]
        paths[b[0]] = "/".join(reversed(chain))
    return paths


def scene_changed_since_written(rig_dir, out_path):
    """True if the scene on disk isn't the one this tool last wrote (it was
    edited or saved in the editor), so a rebuild would throw those changes away."""
    import hashlib
    stamp = os.path.join(rig_dir, "scene.sha1")
    if not os.path.exists(out_path):
        return False
    if not os.path.exists(stamp):
        return True
    return hashlib.sha1(open(out_path, "rb").read()).hexdigest() != open(stamp).read().strip()


def stamp_scene(rig_dir, out_path):
    import hashlib
    open(os.path.join(rig_dir, "scene.sha1"), "w").write(hashlib.sha1(open(out_path, "rb").read()).hexdigest() + "\n")


def write_scene(cfg, rig_dir, parts, out_path):
    """Writes the rig scene: a Skeleton2D with the config's bones, and one
    Polygon2D per layer bound to its bone, in draw order. Pictures with a
    lighting map get a CanvasTexture pairing the two."""
    res_dir = "res://" + os.path.relpath(rig_dir, GAME).replace(os.sep, "/")
    joints = {b[0]: b[2] for b in cfg.BONES}
    parent = {b[0]: b[1] for b in cfg.BONES}
    paths = bone_paths(cfg)
    used = sorted({L["picture"] for L in cfg.LAYERS if "picture" in L}
                  | {n for L in cfg.LAYERS for n in L.get("uses", [])})   # pictures a raw layer draws
    lit = [n for n in used if os.path.exists(os.path.join(rig_dir, n + "_n.png"))]
    uid = None
    if os.path.exists(out_path):
        m = re.search(r'\[gd_scene[^\]]*uid="([^"]+)"', open(out_path).read())
        uid = m.group(1) if m else None
    head = '[gd_scene format=3%s]\n' % (' uid="%s"' % uid if uid else "")
    o = [head]
    for n in used:
        o.append('[ext_resource type="Texture2D" path="%s/%s" id="t_%s"]' % (res_dir, parts[n]["file"], n))
    for n in lit:
        o.append('[ext_resource type="Texture2D" path="%s/%s_n.png" id="n_%s"]' % (res_dir, n, n))
    for rtype, path, rid in getattr(cfg, "SCENE_EXT", []):
        o.append('[ext_resource type="%s" path="%s" id="%s"]' % (rtype, path, rid))
    o.append("")
    for n in lit:
        o.append('[sub_resource type="CanvasTexture" id="lit_%s"]\ndiffuse_texture = ExtResource("t_%s")\n'
                 'normal_texture = ExtResource("n_%s")\n' % (n, n, n))
    for block in getattr(cfg, "SCENE_SUB", []):
        o.append(block)
    o.append('[node name="%s" type="Node2D"]\nscale = Vector2(%s, %s)\ntexture_filter = 4\n'
             % (cfg.RIG_NODE, fmt(cfg.GAME_SCALE), fmt(cfg.GAME_SCALE)))
    # SKELETON_HIDDEN keeps the bones' outlines out of the way in the editor (the art still follows them)
    o.append('[node name="Skeleton" type="Skeleton2D" parent="."]\n' + ("visible = false\n" if getattr(cfg, "SKELETON_HIDDEN", False) else ""))
    has_child = {b[1] for b in cfg.BONES}
    for name, par, joint, *rest in cfg.BONES:
        pj = joints[par] if par else cfg.ORIGIN
        p = (joint[0] - pj[0], joint[1] - pj[1])
        under = "Skeleton" + ("/" + paths[par] if par else "")
        o.append('[node name="%s" type="Bone2D" parent="%s"]' % (name, under))
        o.append("position = Vector2(%s, %s)" % (fmt(p[0]), fmt(p[1])))
        o.append("rest = Transform2D(1, 0, 0, 1, %s, %s)" % (fmt(p[0]), fmt(p[1])))
        if name not in has_child:
            length, angle = rest[0] if rest else (40.0, 0.0)
            o += ["auto_calculate_length_and_angle = false", "length = %s" % fmt(length), "bone_angle = %s" % fmt(angle)]
        o.append("")
    layer_path = {}
    for L in cfg.LAYERS:
        if "raw" in L:              # a node written by the config itself, such as a game-drawn effect
            o.append(L["raw"]())
            continue
        par = L.get("parent")
        node_parent = "." if not par else layer_path[par]
        layer_path[L["name"]] = L["name"] if not par else layer_path[par] + "/" + L["name"]
        depth = layer_path[L["name"]].count("/") + 1
        part = parts[L["picture"]]
        f = mapper(placement(part, L), cfg.ORIGIN)
        W, H = part["size"]
        inner = 0
        if L.get("strip"):
            verts, uvs, polys, weights = strip_mesh(f, W, H, L["strip"], paths)
        elif L.get("bend"):
            verts, uvs, polys, weights, inner = bend_mesh(f, part["bend"], paths[L["bend"]], paths[L["bone"]])
        else:
            uvs = [(0, 0), (W, 0), (W, H), (0, H)]
            verts = [f(*q) for q in uvs]
            polys = [[0, 1, 2, 3]]
            weights = [(paths[L["bone"]], [1.0] * 4)]
        o.append('[node name="%s" type="Polygon2D" parent="%s"]' % (L["name"], node_parent))
        if L.get("hidden"):
            o.append("visible = false")
        if L.get("behind"):
            o.append("show_behind_parent = true")    # drawn before its parent layer
        if L.get("z"):
            o.append("z_index = %d" % L["z"])
        if L.get("clip"):
            o.append("clip_children = %d" % {"only": 1, "draw": 2}[L["clip"]])
        o.append(('texture = SubResource("lit_%s")' if L["picture"] in lit else 'texture = ExtResource("t_%s")') % L["picture"])
        o.append('skeleton = NodePath("%sSkeleton")' % ("../" * depth))
        o.append("polygon = PackedVector2Array(" + ", ".join("%s, %s" % (fmt(x), fmt(y)) for x, y in verts) + ")")
        o.append("uv = PackedVector2Array(" + ", ".join("%s, %s" % (fmt(x), fmt(y)) for x, y in uvs) + ")")
        if inner:
            o.append("internal_vertex_count = %d" % inner)
        o.append("polygons = [" + ", ".join("PackedInt32Array(" + ", ".join(map(str, p)) + ")" for p in polys) + "]")
        o.append("bones = [" + ", ".join('NodePath("%s"), PackedFloat32Array(%s)' % (b, ", ".join(fmt(w) for w in ws))
                                         for b, ws in weights) + "]")
        for line in L.get("extra", []):
            o.append(line)
        o.append("")
    for block in getattr(cfg, "SCENE_EXTRA", []):
        o.append(block)
    open(out_path, "w").write("\n".join(o))
    print("wrote %s: %d bones, %d layers" % (os.path.relpath(out_path, REPO), len(cfg.BONES), len(cfg.LAYERS)))


def strip_mesh(f, W, H, spec, paths):
    """A picture that stretches along its length (such as a tongue): columns at
    the given texture x positions; columns up to `split` follow the first bone,
    the rest follow the second. spec = (xs, split, bone_a, bone_b)."""
    xs, split, ba, bb = spec
    uvs = [(x, 0.0) for x in xs] + [(x, float(H)) for x in reversed(xs)]
    n = len(xs)
    verts = [f(*q) for q in uvs]
    polys = [[i, i + 1, 2 * n - 2 - i, 2 * n - 1 - i] for i in range(n - 1)]
    wa = [1.0 if x <= split else 0.0 for x in xs]
    wa = wa + wa[::-1]
    return verts, uvs, polys, [(paths[ba], wa), (paths[bb], [1.0 - w for w in wa])]


def bend_grid(size, offset, attached, scale, start, width, step=8):
    """For a picture cut by png_picture (its size and its offset in the frame):
    how much each point of it follows its own bone rather than the part it's
    attached to, from 0 to 1, on a grid every `step` picture px. It's 0 over
    `attached` (a 0/255 mask on the frame, such as the head an ear flap hangs
    from) and out to `start` model px from its edge, easing to 1 over the next
    `width` model px. `scale` is model px per frame px. A layer with `bend`
    uses it (see bend_mesh), so the part bends near the edge it hangs from
    instead of turning stiffly there, and that edge never moves."""
    W, H = size
    xs = list(range(0, W, step)) + [W]
    ys = list(range(0, H, step)) + [H]
    x0, y0 = offset
    # the attached shape's edge pixels, around the picture (2 frame px to a picture px)
    reach = int((start + width) / scale) + 2
    box = (max(0, x0 - reach), max(0, y0 - reach),
           min(attached.size[0], x0 + 2 * W + reach), min(attached.size[1], y0 + 2 * H + reach))
    region = attached.crop(box)
    rim = ImageChops.subtract(region, region.filter(ImageFilter.MinFilter(3))).load()
    edge = [(box[0] + x, box[1] + y) for y in range(box[3] - box[1]) for x in range(box[2] - box[0]) if rim[x, y]]
    a = attached.load()
    rows = []
    for y in ys:
        row = []
        for x in xs:
            fx, fy = x0 + 2 * x, y0 + 2 * y
            inside = 0 <= fx < attached.size[0] and 0 <= fy < attached.size[1] and a[fx, fy]
            if inside or not edge:
                row.append(0.0)
                continue
            d = min((fx - ex) ** 2 + (fy - ey) ** 2 for ex, ey in edge) ** 0.5 * scale
            t = min(max((d - start) / width, 0.0), 1.0)
            row.append(round(t * t * (3.0 - 2.0 * t), 3))
        rows.append(row)
    return {"xs": xs, "ys": ys, "w": rows}


def bend_mesh(f, bend, fixed, moving):
    """A picture that bends (see bend_grid): a grid of vertices, each following
    the `moving` bone by its weight and the `fixed` one by the rest. The grid's
    outline comes first and its inner vertices last, as Polygon2D expects;
    returns the mesh and how many inner vertices it has."""
    xs, ys, w = bend["xs"], bend["ys"], bend["w"]
    nx, ny = len(xs), len(ys)
    ring = ([(i, 0) for i in range(nx)] + [(nx - 1, j) for j in range(1, ny)]
            + [(i, ny - 1) for i in range(nx - 2, -1, -1)] + [(0, j) for j in range(ny - 2, 0, -1)])
    inner = [(i, j) for j in range(1, ny - 1) for i in range(1, nx - 1)]
    order = ring + inner
    index = {p: k for k, p in enumerate(order)}
    uvs = [(float(xs[i]), float(ys[j])) for i, j in order]
    verts = [f(*q) for q in uvs]
    polys = [[index[(i, j)], index[(i + 1, j)], index[(i + 1, j + 1)], index[(i, j + 1)]]
             for j in range(ny - 1) for i in range(nx - 1)]
    moves = [w[j][i] for i, j in order]
    return verts, uvs, polys, [(fixed, [1.0 - m for m in moves]), (moving, moves)], len(inner)
