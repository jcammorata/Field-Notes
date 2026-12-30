"""Makes a lighting map (a 2D normal map) for each naturalist rig picture.

Godot's 2D lights use these maps to shade the flat art as if each part were
softly rounded. Each map comes from the part's outline alone: a small blur of
the shape rounds its edges, a large blur bulges its middle, and the slope of
that height says which way each pixel faces. Maps use Godot's 2D convention
(red = right, green = up) and are saved at half the picture's size, since they
hold only smooth shading.

Needs Godot, which draws each SVG exactly as the importer does, and Python 3
with Pillow. Run from the repo root after make_rig_parts.py:
  GODOT=/path/to/Godot python3 tools/naturalist_rig/make_lighting_maps.py field-notes-starter/art/characters/naturalist/rig
It writes <part>_n.png next to each <part>.svg, plus a .import file with
mipmaps on for any map that doesn't have one yet.
"""
import math, os, re, subprocess, sys, tempfile
from PIL import Image, ImageChops, ImageMath

HERE = os.path.dirname(os.path.abspath(__file__))
SKIP = {"eye", "eye_closed", "brow"}  # small, flat face parts: no rounding needed
SOFTER = {"head": 0.55, "glove_front": 0.8, "glove_back": 0.8}  # skin and hands: gentler rounding
EDGE, BULGE = 1.0, 2.2  # strength of the edge rounding and of the middle bulge
NEW_IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\nmipmaps/generate=true\n'


def gblur(img, sigma):
    """Gaussian blur of a float image (Pillow's own blur doesn't take floats)."""
    if sigma < 0.4:
        return img
    r = int(math.ceil(3 * sigma))
    ws = [math.exp(-(i * i) / (2 * sigma * sigma)) for i in range(-r, r + 1)]
    tot = sum(ws)
    for dx, dy in ((1, 0), (0, 1)):
        acc = None
        for i, w in zip(range(-r, r + 1), ws):
            sh = ImageChops.offset(img, i * dx, i * dy)
            w = w / tot
            if acc is None:
                acc = ImageMath.lambda_eval(lambda a: a["s"] * w, s=sh)
            else:
                acc = ImageMath.lambda_eval(lambda a: a["acc"] + a["s"] * w, acc=acc, s=sh)
        img = acc
    return img


def make_map(alpha, edge, bulge):
    """Returns the lighting map for a part's alpha mask, at half its size."""
    W, H = alpha.size
    area = sum(i * c for i, c in enumerate(alpha.histogram())) / 255.0
    size = math.sqrt(area)                       # the part's size in px
    s1, s2 = 0.035 * size, 0.16 * size           # blur sizes, in picture px
    d = max(1, int(round(size / 120)))           # work at 1/d size; the result is smooth
    pad = int(3 * s2) + 4 * d                    # room for the blur outside the picture
    PW, PH = W + 2 * pad, H + 2 * pad
    PW += (-PW) % d
    PH += (-PH) % d
    big = Image.new("L", (PW, PH), 0)
    big.paste(alpha, (pad, pad))
    low = big.convert("F").resize((PW // d, PH // d), Image.BOX)
    low = ImageMath.lambda_eval(lambda a: a["x"] / 255.0, x=low)
    h1, h2 = gblur(low, s1 / d), gblur(low, s2 / d)
    h = ImageMath.lambda_eval(lambda a: a["p"] * (edge * s1) + a["q"] * (bulge * s2), p=h1, q=h2)
    gx = ImageMath.lambda_eval(lambda a: (a["r"] - a["l"]) / (2.0 * d),
                               r=ImageChops.offset(h, -1, 0), l=ImageChops.offset(h, 1, 0))
    gy = ImageMath.lambda_eval(lambda a: (a["b"] - a["t"]) / (2.0 * d),
                               b=ImageChops.offset(h, 0, -1), t=ImageChops.offset(h, 0, 1))
    R, G = [], []
    for x, y in zip(gx.getdata(), gy.getdata()):
        nx, ny = -x, -y                          # facing, with y pointing down
        inv = 1.0 / math.sqrt(1.0 + nx * nx + ny * ny)
        R.append(max(0, min(255, int(round(127.5 + 127.5 * nx * inv)))))
        G.append(max(0, min(255, int(round(127.5 - 127.5 * ny * inv)))))  # green = up
    rimg, gimg = Image.new("L", low.size), Image.new("L", low.size)
    rimg.putdata(R)
    gimg.putdata(G)
    out = ((W + 1) // 2, (H + 1) // 2)
    box = (pad / d, pad / d, (pad + W) / d, (pad + H) / d)  # exactly the picture's area
    rimg = rimg.resize(out, Image.BICUBIC, box=box)
    gimg = gimg.resize(out, Image.BICUBIC, box=box)
    return Image.merge("RGB", (rimg, gimg, Image.new("L", out, 255)))


def svg_scale(svg_path):
    """The scale the picture is imported at, from its .import file."""
    try:
        m = re.search(r"^svg/scale=([0-9.]+)", open(svg_path + ".import").read(), re.M)
        return m.group(1) if m else "1.0"
    except OSError:
        return "1.0"


def rasterize(svgs, out_dir):
    """Draws the SVGs to PNGs in out_dir with Godot, in a throwaway project."""
    godot = os.environ.get("GODOT", "godot")
    with tempfile.TemporaryDirectory() as proj:
        open(os.path.join(proj, "project.godot"), "w").write('config_version=5\n\n[application]\n\nconfig/name="rasterize"\n')
        args = [godot, "--headless", "--path", proj, "--script", os.path.join(HERE, "rasterize_svgs.gd"),
                "--quit-after", "600", "--", out_dir]
        for s in svgs:
            args += [os.path.abspath(s), svg_scale(s)]
        subprocess.run(args, check=True, timeout=300)


def main():
    rig_dir = sys.argv[1]
    svgs = sorted(os.path.join(rig_dir, f) for f in os.listdir(rig_dir)
                  if f.endswith(".svg") and f[:-4] not in SKIP)
    with tempfile.TemporaryDirectory() as tmp:
        rasterize(svgs, tmp)
        for s in svgs:
            part = os.path.basename(s)[:-4]
            alpha = Image.open(os.path.join(tmp, part + ".png")).convert("RGBA").getchannel("A")
            m = SOFTER.get(part, 1.0)
            dst = os.path.join(rig_dir, part + "_n.png")
            make_map(alpha, EDGE * m, BULGE * m).save(dst)
            if not os.path.exists(dst + ".import"):
                open(dst + ".import", "w").write(NEW_IMPORT)
            print("wrote", dst)


if __name__ == "__main__":
    main()
