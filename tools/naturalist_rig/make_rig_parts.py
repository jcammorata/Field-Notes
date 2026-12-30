"""Cuts the naturalist's rig textures out of the source SVGs.

Each part keeps its vector paths, wrapped in one transform that scales it to
texture pixels (T px per concept px), mirrors it if needed and moves its crop
to the origin. Writes <rig_dir>/<name>.svg and <rig_dir>/parts.json with what
the scene builder needs: texture size, the anchor in texture px, and where
that anchor sits in concept px (the paste-up layout the user approved).

usage: python3 -I make_rig_parts.py source_dir rig_dir
"""
import json, math, os, re, sys

SRC, OUT = sys.argv[1], sys.argv[2]
T = 1.5          # texture px per concept px
U = 1.645        # sheet units per concept px (scale 1 in the paste-up)
PAD = 12         # sheet units of transparent margin around each crop
CE = "claude_edits/"
NEW_IMPORT = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\nmipmaps/generate=true\nsvg/scale=1.0\n'


# name, source file, group id, crop rect (sheet units), scale p, sx, flip, anchor (sheet), target (concept px)
PARTS = [
    ("glove_back", "updates/hand_relaxed.svg", "hand_relaxed", (20, 20, 222, 257), 0.867, 1.0, False, (64, 65), (723, 948)),
    ("arm", CE + "sheet2a_body_sleeve_fixed.svg", "sleeve", (625, 50, 185, 492), 1.0, 1.3, False, (718, 144), None),
    ("leg", CE + "sheet2b_leg_tapered.svg", "trouser_leg", (30, 50, 225, 691), 1.0, 1.25, False, (142, 732), None),
    ("boot_back", "boots/boot_left_view.svg", "boot_left_view", (31, 31, 323, 280), 0.6 * U, 1.0, False, (192.5, 311), (442, 1458)),
    ("boot_front", "boots/boot_right_view.svg", "boot_right_view", (31, 31, 343, 280), 0.62 * U, 1.0, False, (202.5, 311), (663, 1460)),
    ("body", CE + "coat_strap_fixed_lightblue.svg", "coat", (20, 20, 475, 652), 1.265, 1.0, False, (32, 31), (410.1, 620.9)),
    ("hook", "sheet3c_lantern.svg", "lantern_hook", (50, 50, 348, 273), 1.0, 1.0, True, (126, 296), (300, 665)),
    ("pack", "sheet3a_backpack.svg", "backpack", (50, 50, 564, 785), 1.0, 1.0, False, (331, 818), (325, 1105)),
    ("flap", CE + "sheet3a_backpack_strap_tab.svg", "backpack_flap", (714, 50, 469, 340), 1.0, 1.0, True, (946, 70), (325, 655)),
    ("lantern", "sheet3c_lantern.svg", "lantern", (498, 50, 249, 395), 1.0, 1.0, False, (622, 83), (151, 594)),
    ("scarf_tail", "updates/scarf_tail_hanging.svg", "scarf_tail_hanging", (20, 20, 311, 898), 0.987, 1.0, False, (319, 31), (493, 690)),
    ("glove_front", "sheet4_hands.svg", "hand_relaxed", (50, 50, 195, 252), 1.0, 1.0, False, (136, 66), (497.7, 956.5)),
    ("head", "sheet1a_head.svg", "head", (50, 50, 1036, 1112), 0.74, 1.0, False, (456, 762), (513, 496)),
    ("eye", "sheet5_face.svg", "eye_open", (137, 106, 44, 87), 0.74 * 2.1, 1.0, False, (159.5, 149.5), (723, 480)),
    ("brow", CE + "brow.svg", None, (0, 0, 160, 110), 1.0, 1.0, False, (85.8, 61.1), (710, 395)),
    ("scarf_wrap", "updates/scarf_wrap.svg", "scarf_wrap", (20, 20, 455, 249), 0.987, 1.0, False, (463, 32), (687.3, 597.3)),
    ("cap", "sheet1b_cap.svg", "cap", (50, 50, 1152, 717), 0.9, 1.0, False, (124, 746), (362, 494)),
    # Swaps that animations show in place of a part (hidden at rest). Each anchor is the same
    # point as its base part's (the cuff's edge, the eye patch's centre, the scarf knot) at the
    # same target, and the cuffs are scaled to match the relaxed glove's so they fit the sleeve.
    ("glove_front_fist", "sheet4_hands.svg", "hand_fist", (440, 50, 215, 185), 0.91, 1.0, False, (456, 148.5), (497.7, 956.5)),
    ("glove_front_open", "sheet4_hands.svg", "hand_open_reach", (830, 50, 286, 251), 0.88, 1.0, False, (846, 179), (497.7, 956.5)),
    ("glove_back_fist", "sheet4_hands.svg", "hand_fist", (440, 50, 215, 185), 0.91, 1.0, False, (456, 148.5), (723, 948)),
    ("glove_back_open", "sheet4_hands.svg", "hand_open_reach", (830, 50, 286, 251), 0.88, 1.0, False, (846, 179), (723, 948)),
    ("eye_closed", "sheet5_face.svg", "eye_closed", (390, 144, 85, 32), 0.74 * 2.1, 1.0, False, (439.5, 149.5), (723, 480)),
    ("scarf_tail_stream", "sheet3b_scarf.svg", "scarf_tail_streaming", (58, 1028, 906, 399), 0.987, 1.0, False, (850, 1110), (500, 680)),
]

def group(svg, gid):
    m = re.search(r'<g id="%s"[^>]*>.*?</g>' % gid, svg, re.S)
    if not m:
        raise SystemExit("no group %s" % gid)
    return m.group(0)

def element(name, svg, gid):
    if name.startswith("eye"):
        # Each eye is the hole in its skin patch: keep just that outline, filled dark.
        g = group(svg, gid)
        head = re.match(r'<g[^>]*>', g).group(0)
        skin = [p for p in re.findall(r'<path[^>]*/>', g) if 'fill="#e0894c"' in p][0]
        d = re.search(r' d="([^"]*)"', skin).group(1)
        hole = [x for x in re.split(r'(?=M)', d.strip()) if x.strip()][1]
        tr = re.search(r'transform="([^"]*)"', skin).group(1)
        return head + '<path d="%s" fill="#211a15" transform="%s"/></g>' % (hole.strip(), tr)
    if gid is None:  # whole drawing (brow.svg)
        return re.search(r'<svg[^>]*>(.*)</svg>', svg, re.S).group(1)
    g = group(svg, gid)
    if name == "arm":  # keep the cut below the cuff
        g = '<g clip-path="url(#cuffclip)">' + g + '</g>'
    return g

meta = {"T": T, "parts": {}}
for name, src, gid, rect, p, sx, flip, anchor, target in PARTS:
    svg = open(os.path.join(SRC, src)).read()
    el = element(name, svg, gid)
    defs = re.search(r'<defs>.*?</defs>', svg, re.S)
    defs = defs.group(0) if defs and 'url(#' in el else ""
    x0, y0, w, h = rect[0] - PAD, rect[1] - PAD, rect[2] + 2 * PAD, rect[3] + 2 * PAD
    m = T * p / U                 # texture px per sheet unit
    mx = m * sx
    W, H = int(math.ceil(w * mx)), int(math.ceil(h * m))
    if flip:
        a, e = -mx, (x0 + w) * mx
        ax = (x0 + w - anchor[0]) * mx
    else:
        a, e = mx, -x0 * mx
        ax = (anchor[0] - x0) * mx
    ay = (anchor[1] - y0) * m
    out = ('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">%s'
           '<g transform="matrix(%.6f 0 0 %.6f %.4f %.4f)">%s</g></svg>' % (W, H, W, H, defs, a, m, e, -y0 * m, el))
    open(os.path.join(OUT, name + ".svg"), "w").write(out)
    if not os.path.exists(os.path.join(OUT, name + ".svg.import")):
        # a new picture imports with mipmaps on, so it stays smooth when drawn small
        open(os.path.join(OUT, name + ".svg.import"), "w").write(NEW_IMPORT)
    meta["parts"][name] = {"size": [W, H], "anchor": [round(ax, 3), round(ay, 3)], "target": target}
    print("%-11s %4dx%-4d anchor (%.1f, %.1f)" % (name, W, H, ax, ay))
json.dump(meta, open(os.path.join(OUT, "parts.json"), "w"), indent=1)
