"""The Bubble Toad's rig config, read by build.py (see README.md).

Everything is measured on the model sheet's left toad, the rest pose, in model
px. The body and legs come from the vector parts sheet P1, each placed where a
search found it lines up best with the model sheet's outlines. The head pieces
come from the expression sheet, whose ten heads are identical outside the eyes
and mouth, and from E1, the first head with its ear flaps removed.
"""
import math
import sys
from PIL import Image, ImageChops, ImageDraw
import rigkit as kit

NAME = "bubble_toad"
SOURCE = "field-notes-starter/art/creatures/bubble_toad/source"
RIG = "field-notes-starter/art/creatures/bubble_toad/rig"
SCENE = "field-notes-starter/scenes/creatures/bubble_toad_rig.tscn"
CREATURE_SCENE = "field-notes-starter/scenes/creatures/bubble_toad.tscn"   # instances the rig; gets the animations
RIG_NODE = "Rig"
MODEL_SHEET = "docs/references/bubble-toad/bubble-toad-model-sheet.png"
MODEL_BOX = (0, 330, 980, 760)   # the left toad (the rest pose) on the model sheet
ORIGIN = (490.0, 735.0)          # the ground under the toad's middle: the scene's origin
SKELETON_HIDDEN = True          # the user hides the bones in the editor (2026-11-11); the art still follows them
GAME_SCALE = 0.139               # game px per model px: the toad's length L (901 model px) is 125 game px

PARTS_SHEET = "bubble-toad-parts-body-legs.svg"
EXPRESSIONS = "bubble-toad-expressions.png"
HEAD_1 = "bubble-toad-head-1.png"            # expression 1, cropped from the expression sheet at (58, 76)
HEAD_NO_FLAPS = "bubble-toad-head-1-no-flaps.png"
HEAD_TO_MODEL = (402.0, 377.0, 0.5)          # head-1 px p sits at model px (402, 377) + 0.5 * p
HEAD_SIZE = (1124, 714)

# The vector parts: group in the parts sheet -> (model px per sheet unit, turn in degrees
# clockwise, where the group's centre sits in model px). Found by matching outlines.
SVG_PARTS = {
    "body": ("body", 1.0, 0.0, (400.0, 598.0)),
    "haunch": ("haunch", 1.01, 0.0, (186.0, 584.5)),
    "hind_shin": ("hind-shin", 1.0, 0.0, None),          # hidden at rest; placed on its bone below
    "hind_foot": ("hind-foot", 0.98, 0.0, (252.0, 685.0)),
    "front_upper": ("front-upper-leg", 1.0, 0.0, None),
    "front_forearm": ("front-forearm", 1.0, 0.0, None),
    "front_hand": ("front-hand-flat", 1.0, 0.0, (583.0, 700.0)),
    "front_hand_hanging": ("front-hand-hanging", 1.0, 0.0, None),
}

# The ten heads of the expression sheet: crop origins of each head's 1124 x 714 frame.
HEADS = {
    "grumpy": (58, 76), "blink": (1528, 76), "startled": (2998, 76), "sniffing": (4468, 76), "snooty": (5938, 76),
    "curious": (58, 896), "eager": (1528, 896), "tongue_out": (2998, 896), "gulp": (4468, 896), "content": (5938, 896),
}
# Changes above this line (head-1 px) belong to the eyes, below it to the mouth.
EYE_MOUTH_LINE = [(280, 470), (460, 452), (520, 432), (580, 408), (630, 370), (680, 328), (745, 328),
                  (760, 352), (940, 352), (1124, 352)]
# Moving pupils. These expressions have open eyes; the others (blink, snooty, gulp) keep theirs shut.
OPEN_EYES = ["grumpy", "startled", "sniffing", "curious", "eager", "tongue_out", "content"]
# Wide-open eyes have their pupils drawn looking somewhere (curious up, eager ahead). Their
# pupils start in the eyeball's middle instead, since the game aims them; heavy-lidded eyes
# keep their pupils hanging under the lid, as drawn.
CENTRE_PUPILS = ["startled", "curious", "eager", "tongue_out"]
SCLERA = (189, 155, 70)       # the eyeballs' colour on the expression sheet
EYE_BOXES = {"near": (320, 180, 580, 470), "far": (750, 160, 940, 370)}   # head-1 px around each eye
TONGUE_SEED = (1000, 500)     # head-1 px, on the tongue of expression 8
TONGUE_REACH = 1470           # head 8's frame is cut this wide, so the whole tongue fits
# The ear flaps' roots stay anchored on the head; out from them the flaps bend, then swing with
# their bones (kit.bend_grid). Each grows from the head along an edge: the far flap from the
# outline of E1's head, the near flap along its inner edge, the outline running from the V where
# it meets the top of the head down to the curl on the eyelid. NEAR_FLAP_ROOT is the head beyond
# that edge, in head-1 px. Within the first number's model px of its edge a flap doesn't move;
# over the next number's px it eases into swinging.
NEAR_FLAP_ROOT = [(420, 0), (420, 172), (451, 190), (474, 200), (492, 210), (507, 220), (520, 230), (531, 240),
                  (540, 250), (546, 260), (551, 270), (554, 280), (552, 290), (540, 302), (540, 340), (1124, 340),
                  (1124, 0)]
NEAR_FLAP_BEND = (8.0, 80.0)
FAR_FLAP_BEND = (6.0, 22.0)


def name_of(expr):
    return "".join(w.capitalize() for w in expr.split("_"))


def cut(pics, src):
    """Cuts every picture into the rig folder."""
    size, groups = kit.svg_groups(src + "/" + PARTS_SHEET)
    boxes = kit.svg_bounds(size, groups, [g for g, _, _, _ in SVG_PARTS.values()])
    svgs = {}
    for name, (gid, k, rot, centre) in SVG_PARTS.items():
        text, tex, c = kit.svg_picture(groups[gid], boxes[gid], k, pad=6)
        pics.add_svg(name, text, tex, c, centre or (0.0, 0.0), rot, 1.0)
        svgs[name] = text
        if name in INSIDES:
            img, inside = cut_inside(pics, name, text)
            if name == "hind_foot":
                cut_foot_top(pics, img, inside)
    cut_head(pics, src)
    cut_hand_top(pics, svgs)


# Pictures that get an inside without their outline (<name>_inside), for joining limbs.
INSIDES = ("haunch", "hind_foot", "front_forearm", "front_hand", "front_hand_hanging")
# hind_foot px from its heel end to the little dip on its top: from the toes back to there the
# foot keeps its outline, even over the haunch; past it, the heel runs into the haunch (C1, C5).
FOOT_DIP = 69.0


# front_hand px from its top: above this, the resting hand's outline goes wherever the head or
# chest is behind it, so the hand runs into them with no line across its top (C1); its fingers
# and any edge against the background keep their outline.
HAND_TOP = 38


def cut_hand_top(pics, svgs):
    """The resting front hand (front_hand_top), drawn in front of the head: its outline taken
    off along its top wherever the head or the chest lies behind it at rest, with the fill's
    own colour spread into where it was. Only the resting hand needs it; the hanging hands
    join their forearms behind the head instead."""
    import math, tempfile
    from PIL import ImageFilter
    with tempfile.TemporaryDirectory() as tmp:
        kit.render_svgs([("front_hand", svgs["front_hand"], 1.0), ("body", svgs["body"], 1.0)], tmp)
        hand = Image.open(tmp + "/front_hand.png").convert("RGBA")
        body = Image.open(tmp + "/body.png").convert("RGBA")
        hand.load()
        body.load()
    head = Image.open(pics.dir + "/head.png").convert("RGBA")

    def inverse(part):
        a, t, k = part["anchor"], part["target"], part["scale"]
        assert part["rot"] == 0.0
        return lambda x, y: (a[0] + (x - t[0]) / k, a[1] + (y - t[1]) / k)
    to_model = kit.mapper(kit.placement(pics.parts["front_hand"], {}))
    behind = [(img.getchannel("A").load(), img.size, inverse(pics.parts[n])) for img, n in ((head, "head"), (body, "body"))]
    W, H = hand.size
    off = Image.new("L", (W, H), 0)
    op = off.load()
    for v in range(min(H, HAND_TOP + 3)):
        for u in range(W):
            m = to_model(u + 0.5, v + 0.5)
            for alpha, (bw, bh), inv in behind:
                bu, bv = inv(*m)
                if 0 <= bu < bw and 0 <= bv < bh and alpha[int(bu), int(bv)] > 128:
                    op[u, v] = 255
                    break
    ImageDraw.Draw(off).rectangle((0, HAND_TOP, W, H), fill=0)
    # the outline there and its soft inner edge, softened where the outline carries on
    dark = kit.grow(kit.dark(hand), 2)
    off = ImageChops.multiply(off, dark).filter(ImageFilter.GaussianBlur(1.2))
    fill = ImageChops.subtract(kit.solid(hand), kit.grow(kit.dark(hand), 2))
    bled = kit.bleed(hand, fill, 10)          # far enough to cover the outline's full width
    bled.putalpha(hand.getchannel("A"))
    pic = Image.composite(bled, hand, off)
    place = {k: pics.parts["front_hand"][k] for k in ("anchor", "target", "rot", "scale")}
    pics.add_png("front_hand_top", pic, place)


def cut_foot_top(pics, img, inside):
    """The hind foot drawn on top of its haunch (hind_foot_top): the whole foot from the toes
    back to the dip on its top, and its inside without the outline on the heel's side of it,
    fading from one to the other across a few px."""
    W, H = img.size
    side = Image.new("L", (W, H))
    side.putdata([int(255 * max(0.0, min(1.0, (x - FOOT_DIP + 4.0) / 8.0))) for y in range(H) for x in range(W)])
    pic = Image.composite(img, inside, side)
    place = {k: pics.parts["hind_foot"][k] for k in ("anchor", "target", "rot", "scale")}
    pics.add_png("hind_foot_top", pic, place)


def cut_inside(pics, name, text):
    """A picture's inside without its outline (<name>_inside), for joining a limb to what it
    grows out of with no outline across the join, as in the concepts. Each joined limb is
    drawn: the whole part, the whole limb, the part's inside (hiding the limb's outline
    wherever it lies over the part), then the limb's inside, or the limb with its outline only
    where it should show, on top. That holds in any pose. Returns the picture as drawn and
    its inside."""
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        kit.render_svgs([(name, text, 1.0)], tmp)
        img = Image.open(tmp + "/" + name + ".png").convert("RGBA")
        img.load()
    pic = inside_of(img)
    place = {k: pics.parts[name][k] for k in ("anchor", "target", "rot", "scale")}
    pics.add_png(name + "_inside", pic, place)
    return img, pic


def inside_of(img):
    """A picture's inside without its outline: the region the outline encloses, filled from
    the middle, in the fill's own colour right out to a soft, anti-aliased edge."""
    from PIL import ImageFilter
    passable = ImageChops.subtract(kit.solid(img), kit.dark(img))
    # fill from the middle of the picture's opaque area, or the nearest open pixel to it
    bb = kit.solid(img).getbbox()
    mx, my = (bb[0] + bb[2]) // 2, (bb[1] + bb[3]) // 2
    pp = passable.load()
    seed = min(((x, y) for y in range(bb[1], bb[3]) for x in range(bb[0], bb[2]) if pp[x, y]),
               key=lambda q: (q[0] - mx) ** 2 + (q[1] - my) ** 2)
    inside = kit.flood(passable, seed)
    # The fill's own colour right out to the edge (the outline's soft inner edge would
    # leave a faint dark line), faded out by a soft, anti-aliased edge.
    core = inside.filter(ImageFilter.MinFilter(5))
    pic = kit.bleed(img, core, 5)
    pic.putalpha(inside.filter(ImageFilter.GaussianBlur(0.7)))
    return pic


def cut_head(pics, src):
    sheet = Image.open(src + "/" + EXPRESSIONS).convert("RGBA")
    h1 = Image.open(src + "/" + HEAD_1).convert("RGBA")
    e1 = Image.open(src + "/" + HEAD_NO_FLAPS).convert("RGBA")
    W, H = h1.size
    # one stray skin-coloured pixel sits inside E1's outline; give it its neighbours' colour
    px = e1.load()
    px[757, 127] = px[756, 127]

    def head(expr, width=W):
        x, y = HEADS[expr]
        return sheet.crop((x, y, x + width, y + H))

    # The near ear flap: everything inside its outline (a fill from inside it), plus the outline
    # and its soft outer edge (whatever beside the outline differs from E1, and whatever of it
    # sticks out past E1's head), so none of the outline stays on the head when the flap lifts.
    # Its root stays on the head (NEAR_FLAP_ROOT), and the rest bends out from it.
    a = h1.getchannel("A")
    soft_edge = a.point(lambda v: 255 if 0 < v < 255 else 0)
    passable = ImageChops.subtract(kit.solid(h1), kit.dark(h1))
    inside = kit.flood(passable, (200, 300))
    rim = ImageChops.multiply(kit.grow(inside, 12), ImageChops.lighter(kit.dark(h1), soft_edge))
    flap_mask = ImageChops.lighter(inside, rim)
    off_head = ImageChops.multiply(a.point(lambda v: 255 if v else 0), e1.getchannel("A").point(lambda v: 255 if v < 255 else 0))
    flap_mask = ImageChops.lighter(ImageChops.lighter(flap_mask, ImageChops.multiply(kit.grow(flap_mask, 3), kit.changed(h1, e1))),
                                   ImageChops.multiply(kit.grow(flap_mask, 8), off_head))
    near = kit.keep(h1, flap_mask)
    pic, offset, place = kit.png_picture(near, HEAD_TO_MODEL)
    bend = kit.bend_grid(pic.size, offset, kit.polygon_mask((W, H), NEAR_FLAP_ROOT), HEAD_TO_MODEL[2], *NEAR_FLAP_BEND)
    pics.add_png("ear_flap_near", pic, place, {"bend": bend})

    # The head without its flaps: E1 where the flaps were, and head 1 everywhere else,
    # so the flap's shadow on the cheek stays and every expression matches the sheet.
    far_area = kit.changed(h1, e1)
    ImageDraw.Draw(far_area).rectangle((0, 0, 745, H), fill=0)
    base = Image.composite(e1, h1, ImageChops.lighter(flap_mask, far_area))
    # The whole head, only for lighting: the head, its swaps and the arm all take its map,
    # so the arm's hole changes nothing at rest.
    pic, _, place = kit.png_picture(base, HEAD_TO_MODEL)
    pics.add_png("head_full", pic, place)
    pic, _, place = kit.png_picture(cut_arm(pics, base), HEAD_TO_MODEL)
    pics.add_png("head", pic, place)

    # The far ear flap: what lies outside E1's head, plus a skin-coloured root that tucks
    # 22 px under the head. It hangs from the head along a long edge, so rather than turning
    # stiffly it bends (FAR_FLAP_BEND): its edge stays on the head and its lobe swings.
    outside = ImageChops.subtract(a.point(lambda v: 255 if v else 0), e1.getchannel("A").point(lambda v: 255 if v == 255 else 0))
    ImageDraw.Draw(outside).rectangle((0, 0, 745, H), fill=0)
    flap = kit.flood(outside, (1000, 180))
    root = ImageChops.multiply(kit.grow(flap, 22), e1.getchannel("A").point(lambda v: 255 if v else 0))
    ImageDraw.Draw(root).rectangle((0, 0, 770, H), fill=0)
    far = kit.keep(h1, ImageChops.lighter(flap, root))
    skin = Image.new("RGBA", far.size, (224, 146, 77, 255))
    far.paste(skin, (0, 0), ImageChops.multiply(root, kit.dark(h1)))   # no outline bits in the hidden root
    pic, offset, place = kit.png_picture(far, HEAD_TO_MODEL)
    bend = kit.bend_grid(pic.size, offset, kit.solid(e1), HEAD_TO_MODEL[2], *FAR_FLAP_BEND)
    pics.add_png("ear_flap_far", pic, place, {"bend": bend})

    # Face swaps. Each swap shows its head where that head differs from head 1, and the
    # head picture everywhere else, so its edges always match the head underneath.
    below = kit.polygon_mask((W, H), EYE_MOUTH_LINE + [(1124, 714), (280, 714)])
    # The tongue is a picture of its own: inside the head, its swap fills the place
    # where it lay; outside, the swap leaves it out.
    head_area = base.getchannel("A").point(lambda v: 255 if v else 0)
    tongue = tongue_mask(head("tongue_out"))
    diffs = {}
    for expr in HEADS:
        if expr != "grumpy":
            d = kit.changed(head(expr), h1)
            if expr == "tongue_out":     # outside the head it's all tongue
                d = ImageChops.multiply(d, head_area)
            diffs[expr] = d
    union = Image.new("L", (W, H), 0)
    for d in diffs.values():
        union = ImageChops.lighter(union, d)
    eye_changes = ImageChops.subtract(union, below)
    mouth_changes = ImageChops.multiply(union, below)
    regions = {
        "eyes": ImageChops.subtract(ImageChops.subtract(kit.grow(eye_changes, 4), mouth_changes), flap_mask),
        "mouth": ImageChops.subtract(ImageChops.subtract(kit.grow(mouth_changes, 4), eye_changes), flap_mask),
    }
    seen = {"eyes": [], "mouth": []}
    for expr in HEADS:
        face = base.copy()
        if expr in diffs:
            face.paste(head(expr), (0, 0), diffs[expr])      # this head's own pixels where it differs
        if expr == "tongue_out":
            face = kit.fill_down(face, ImageChops.multiply(tongue, head_area))
        eyes = cut_pupils(pics, head(expr), expr, regions["eyes"]) if expr in OPEN_EYES else None
        if eyes:
            # paint out what's left of the drawn pupils from beside them: lid, outline or band
            for mask, edge in eyes[1]:
                face = fill_along(face, mask, edge)
        for region, mask in regions.items():
            piece = kit.keep(face, mask)
            if region == "eyes" and eyes:
                # a hole where the eyeball shows, so the pupils behind it show through
                piece.putalpha(ImageChops.subtract(piece.getchannel("A"), eyes[0]))
            same = [e for e, p in seen[region] if near_same(p, piece)]
            if same:
                print("  (the %s of %s are the same as %s's)" % (region, expr, same[0]))
                continue
            seen[region].append((expr, piece))
            pic, _, place = kit.png_picture(piece, HEAD_TO_MODEL)
            pics.add_png("%s_%s" % (region, expr), pic, place, {"expression": expr})

    # The tongue, from expression 8, cut wide enough for its tip.
    h8 = head("tongue_out", TONGUE_REACH)
    tongue = kit.keep(h8, tongue_mask(h8))
    pic, _, place = kit.png_picture(tongue, HEAD_TO_MODEL)
    pics.add_png("tongue", pic, place)


def cut_pupils(pics, img, expr, region):
    """The moving pupils of one open-eyed head. Each eye's drawn pupil is fitted with a
    circle and redrawn as a round picture of its own (pupil_near_/pupil_far_<expr>),
    and an eyeball picture (eyeball_<expr>) fills where the drawn pupils were. Returns the
    holes to cut in the eye swap (the eyeballs, drawn pupils included) and what's left of
    the drawn pupils outside them, to paint out; or None if the eyes are shut."""
    holes = Image.new("L", img.size, 0)
    leftover = []     # per eye: what's left of its drawn pupil, and the curve to fill it along
    fill = []
    for eye, box in EYE_BOXES.items():
        found = find_pupil(img, box)
        if not found:
            continue
        hole, (cx, cy, r), colour, middle, edge = found
        holes = ImageChops.lighter(holes, hole)
        # what's left of the drawn pupil outside the hole, over the lid or its outline
        mine = Image.new("L", img.size, 0)
        mp = mine.load()
        for y in range(int(cy - r - 2), int(cy + r + 3)):
            for x in range(int(cx - r - 2), int(cx + r + 3)):
                if math.hypot(x + 0.5 - cx, y + 0.5 - cy) <= r + 2.0:   # the pupil and its soft edge
                    mp[x, y] = 255
        leftover.append((ImageChops.subtract(mine, hole), edge or (lambda x: 0.0)))
        if expr in CENTRE_PUPILS:
            cx, cy = middle
        fill.append(colour)
        disc = Image.new("RGBA", img.size, (0, 0, 0, 0))
        dp = disc.load()
        for y in range(int(cy - r - 2), int(cy + r + 3)):
            for x in range(int(cx - r - 2), int(cx + r + 3)):
                a = max(0.0, min(1.0, r + 0.5 - math.hypot(x + 0.5 - cx, y + 0.5 - cy)))
                if a > 0:
                    dp[x, y] = kit.OUTLINE + (int(round(255 * a)),)
        pic, _, place = kit.png_picture(disc, HEAD_TO_MODEL)
        centre = [HEAD_TO_MODEL[0] + HEAD_TO_MODEL[2] * cx, HEAD_TO_MODEL[1] + HEAD_TO_MODEL[2] * cy]
        pics.add_png("pupil_%s_%s" % (eye, expr), pic, place, {"expression": expr, "centre": centre,
                                                                 "radius": HEAD_TO_MODEL[2] * r})
    if not fill:
        return None
    colour = tuple(sorted(c[i] for c in fill)[len(fill) // 2] for i in range(3))
    under = ImageChops.multiply(kit.grow(holes, 3), region)     # tucked under the swap's edges
    eyeball = kit.keep(Image.new("RGBA", img.size, colour + (255,)), under)
    pic, _, place = kit.png_picture(eyeball, HEAD_TO_MODEL)
    pics.add_png("eyeball_%s" % expr, pic, place, {"expression": expr})
    return holes, leftover


def find_pupil(img, box):
    """One eye of a head: its eyeball's opening (the sclera plus the drawn pupil, as a
    0/255 mask), the pupil's circle (cx, cy, r) in head px, and the sclera's colour.
    None if the eye is shut. The pupil is found as the dark pixels that rows of sclera
    hold on both sides; where it merges into the lid's outline, the lid's lower edge
    is drawn straight across from either side of it."""
    px = img.load()
    x0, y0, x1, y1 = box

    def sclera(p):
        return p[3] > 250 and sum((p[i] - SCLERA[i]) ** 2 for i in range(3)) < 30 ** 2
    raw = {(x, y) for y in range(y0, y1) for x in range(x0, x1) if sclera(px[x, y])}
    comp_of = {}
    for k, comp in enumerate(c for c in blobs(raw, 4) if len(c) >= 300):
        for q in comp:
            comp_of[q] = k
    if not comp_of:
        return None
    S = set(comp_of)
    held = set()                        # non-sclera runs with the same eyeball on both sides
    for y in range(y0, y1):
        x = x0
        while x < x1:
            if (x, y) in S and (x + 1, y) not in S:
                e = x + 1
                while e < x1 and (e, y) not in S:
                    e += 1
                if e < x1 and e - x - 1 <= 90 and comp_of[(x, y)] == comp_of[(e, y)]:
                    held.update((k, y) for k in range(x + 1, e))
                x = e
            else:
                x += 1
    dark = [b for b in blobs(held, 8) if len(b) >= 40 and
            sum(sum(px[q][:3]) for q in b) / len(b) < 330]
    if not dark:
        return None
    blob = max(dark, key=len)
    rim = [(x, y) for (x, y) in blob if any(q in S for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))]
    cx, cy, r = circle_fit(rim)
    hole = set(S) | set(blob)
    # The lid's lower edge across the pupil: a curve through the sclera's top on either side.
    tops = {}
    for (x, y) in S:
        if abs(x - cx) > r + 2 and abs(x - cx) < 3 * r:
            tops[x] = min(tops.get(x, y), y)
    left, right = [x for x in tops if x < cx], [x for x in tops if x > cx]
    edge = None
    if len(left) + len(right) >= 4:
        edge = curve_fit(tops, 2 if len(left) >= 3 and len(right) >= 3 else 1)
        near_blob = set()
        for (x, y) in blob:
            for dx in range(-3, 4):
                for dy in range(-3, 4):
                    near_blob.add((x + dx, y + dy))
        for (x, y) in near_blob:
            if math.hypot(x + 0.5 - cx, y + 0.5 - cy) <= r + 1.0 and y >= edge(x) - 0.5:
                hole.add((x, y))
    mask = Image.new("L", img.size, 0)
    mp = mask.load()
    for q in hole:
        mp[q] = 255
    colour = sorted(px[q][:3] for q in S)[len(S) // 2]
    middle = (sum(q[0] for q in hole) / len(hole) + 0.5, sum(q[1] for q in hole) / len(hole) + 0.5)
    return mask, (cx, cy, r), colour, middle, edge


def fill_along(img, hole, edge):
    """Fills the hole (a 0/255 mask) with the strips just left and right of it, slid
    along the curve `edge` (y = edge(x)) and blended across, so the lid's outline and the
    band under it carry on across where a pupil was drawn over them."""
    out = img.copy()
    box = hole.getbbox()
    if not box:
        return out
    src, h, p = img.load(), hole.load(), out.load()
    W, H = img.size
    x0, x1 = box[0], box[2] - 1
    shift = x1 - x0 + 4                      # far enough that both copies come from outside it

    def at(x, y):
        x = max(0, min(W - 1, x))
        y = max(0, min(H - 1, int(round(y))))
        return src[x, y]
    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            if not h[x, y]:
                continue
            a = at(x - shift, y + edge(x - shift) - edge(x))
            b = at(x + shift, y + edge(x + shift) - edge(x))
            t = (x - x0 + 0.5) / float(x1 - x0 + 1)
            p[x, y] = tuple(int(round(a[c] * (1 - t) + b[c] * t)) for c in range(4))
    return out


def curve_fit(points, degree):
    """y = f(x) through {x: y} points by least squares: a line (degree 1) or a parabola (2)."""
    xs = list(points)
    mx = sum(xs) / len(xs)
    rows = [[(x - mx) ** k for k in range(degree + 1)] + [points[x]] for x in xs]
    n = degree + 1
    m = [[sum(r[i] * r[j] for r in rows) for j in range(n)] + [sum(r[i] * r[n] for r in rows)] for i in range(n)]
    for i in range(n):
        k = max(range(i, n), key=lambda row: abs(m[row][i]))
        m[i], m[k] = m[k], m[i]
        for row in range(n):
            if row != i and m[i][i]:
                f = m[row][i] / m[i][i]
                m[row] = [u - f * v for u, v in zip(m[row], m[i])]
    c = [m[i][n] / m[i][i] if m[i][i] else 0.0 for i in range(n)]
    return lambda x: sum(c[k] * (x - mx) ** k for k in range(n))


def blobs(points, link):
    """The connected groups of a set of (x, y) points, 4- or 8-linked."""
    steps = ((1, 0), (-1, 0), (0, 1), (0, -1)) + (((1, 1), (-1, -1), (1, -1), (-1, 1)) if link == 8 else ())
    left = set(points)
    out = []
    while left:
        start = left.pop()
        group, todo = [start], [start]
        while todo:
            x, y = todo.pop()
            for dx, dy in steps:
                q = (x + dx, y + dy)
                if q in left:
                    left.remove(q)
                    group.append(q)
                    todo.append(q)
        out.append(group)
    return out


def circle_fit(pts):
    """The circle through points (least squares): (cx, cy, r)."""
    n = len(pts)
    sx = sum(p[0] for p in pts)
    sy = sum(p[1] for p in pts)
    z = [p[0] ** 2 + p[1] ** 2 for p in pts]
    m = [[sum(p[0] ** 2 for p in pts), sum(p[0] * p[1] for p in pts), sx, sum(p[0] * q for p, q in zip(pts, z))],
         [sum(p[0] * p[1] for p in pts), sum(p[1] ** 2 for p in pts), sy, sum(p[1] * q for p, q in zip(pts, z))],
         [sx, sy, n, sum(z)]]
    for i in range(3):
        k = max(range(i, 3), key=lambda row: abs(m[row][i]))
        m[i], m[k] = m[k], m[i]
        for row in range(3):
            if row != i:
                f = m[row][i] / m[i][i]
                m[row] = [u - f * v for u, v in zip(m[row], m[i])]
    a, b, c = (m[i][3] / m[i][i] for i in range(3))
    cx, cy = a / 2.0, b / 2.0
    return cx, cy, math.sqrt(max(c + cx * cx + cy * cy, 0.0))


# The near forearm is drawn on the head: the heads come with their arm, as the concepts show
# it. It's the band between the cheek's crease and the bottom of the head, lying forward from
# the shoulder (the rounded lobe at the back, which stays on the head) to the resting hand.
# Head-1 px columns: the crease bends from steep to level at ARM_FROM (the elbow) and ends at
# ARM_TO (the wrist); the hole in the head runs between them, closing toward the chin over
# ARM_CLOSE more columns. The arm picture also reaches back under the lobe to ARM_BACK.
ARM_BACK, ARM_FROM, ARM_TO, ARM_CLOSE = 150, 184, 364, 36


def cut_arm(pics, base):
    """Cuts the near forearm out of the head as its own picture (front_arm, and front_arm_inside
    for joining the hanging hand), so it can swing down from the elbow when the toad floats.
    Returns the head with a hole below the crease, which keeps the crease as its edge; at rest
    the arm fills the hole, drawn behind the head."""
    px = base.load()
    W, H = base.size

    def darkness(x, y):
        p = px[x, y]
        return (765 - sum(p[:3])) * p[3] / 255.0 if 0 <= y < H else 0.0
    # The crease, followed column by column from the middle of the band, where it's clear,
    # out to both ends: the darkest pixel near where it was in the column before.
    crease = {}                       # x: (top, bottom) of the crease line
    middle = (ARM_FROM + ARM_TO) // 2
    start = max(range(440, 580), key=lambda y: darkness(middle, y))
    for xs in (range(middle, ARM_TO + 1), range(middle, ARM_FROM - 1, -1)):
        y_was = start
        for x in xs:
            y = max(range(y_was - 6, y_was + 7), key=lambda yy: darkness(x, yy))
            top, bottom = y, y
            while darkness(x, top - 1) > 450:
                top -= 1
            while darkness(x, bottom + 1) > 450:
                bottom += 1
            crease[x] = (top, bottom)
            y_was = y
    at_elbow, at_wrist = crease[min(crease)], crease[max(crease)]
    # Behind the bend the lobe's front edge is the crease's steep part; carry it on down to the
    # bottom of the head in the same direction, so the lobe keeps its own rounded shape.
    steep_top = min(range(ARM_FROM - 24, ARM_FROM), key=lambda x: crease.get(x, (H, H))[0]) \
        if any(x in crease for x in range(ARM_FROM - 24, ARM_FROM)) else ARM_FROM - 16
    bend = (ARM_FROM, at_elbow[0])
    lean = (bend[0] - ARM_FROM + 16) / float(max(1, bend[1] - 435))      # columns per row, going down
    band = Image.new("L", (W, H), 0)
    hole = Image.new("L", (W, H), 0)
    bp, hp = band.load(), hole.load()
    for x in range(ARM_BACK, ARM_TO + ARM_CLOSE + 1):
        if x < ARM_FROM:
            top = bottom = at_elbow[0]                     # under the lobe, out of sight
        elif x <= ARM_TO:
            top, bottom = crease[x]
        else:                                              # past the crease: close toward the chin
            f = (x - ARM_TO) / float(ARM_CLOSE)
            top = bottom = int(at_wrist[1] + f * (H - at_wrist[1]))
        for y in range(top, H):
            if px[x, y][3] > 0:
                bp[x, y] = 255
                lobe_edge = bend[0] + (y - bend[1]) * lean
                if x >= ARM_FROM and y > bottom + 1 and x > lobe_edge:
                    hp[x, y] = 255
    arm = kit.keep(base, kit.grow(band, 2))        # a little extra, hidden under the head's edges
    pic, offset, place = kit.png_picture(arm, HEAD_TO_MODEL)
    pics.add_png("front_arm", pic, place)
    pics.add_png("front_arm_inside", inside_of(pic), place)
    # The arm as it hangs, floating: 1.5 times as thick about the line from elbow to wrist, so it
    # sits right with the hanging hand, as in the concepts.
    W2, H2 = pic.size
    line = HEAD_TO_MODEL[1] + HEAD_TO_MODEL[2] * (at_elbow[0] + at_wrist[1]) / 2.0 - (place["target"][1] - place["anchor"][1])
    thick = pic.resize((W2, int(round(H2 * 1.5))), Image.LANCZOS)
    hung = dict(place)
    hung["anchor"] = [place["anchor"][0], place["anchor"][1] * 1.5]
    hung["target"] = [place["target"][0], place["target"][1] + (place["anchor"][1] - line) * 0.5]
    pics.add_png("front_arm_hanging", thick, hung)
    pics.add_png("front_arm_hanging_inside", inside_of(thick), hung)
    out = base.copy()
    out.putalpha(ImageChops.subtract(base.getchannel("A"), hole))
    return out


def near_same(a, b):
    """Two swaps count as the same when fewer than 50 pixels differ noticeably."""
    d = ImageChops.difference(a, b).convert("L").point(lambda v: 255 if v > 8 else 0)
    return d.histogram()[255] < 50


def tongue_mask(h8):
    """The tongue of expression 8: the pink fill reached from its middle, plus its outline."""
    rgb = h8.convert("RGB")
    r, g, b = rgb.split()
    pink = ImageChops.multiply(ImageChops.subtract(r, g).point(lambda v: 255 if v > 40 else 0),
                               ImageChops.subtract(r, b).point(lambda v: 255 if v > 20 else 0))
    pink = ImageChops.multiply(pink, r.point(lambda v: 255 if v > 150 else 0))
    pink = ImageChops.multiply(pink, kit.solid(h8))
    fill = kit.flood(pink, TONGUE_SEED)
    line = kit.dark(h8, below=45)
    soft = h8.getchannel("A").point(lambda v: 255 if 0 < v < 255 else 0)
    return ImageChops.lighter(fill, ImageChops.multiply(kit.grow(fill, 9), ImageChops.lighter(line, soft)))


# ---------------------------------------------------------------- bones and layers

def bone(name, parent, joint, leaf=None):
    return (name, parent, joint) + ((leaf,) if leaf else ())


# Joints in model px, in the rest pose (the model sheet's left toad).
J = {
    "body": (490.0, 735.0),
    "neck": (580.0, 620.0),
    # each ear flap turns about the middle of the edge it grows from (see NEAR_FLAP_ROOT)
    "flap_near": (658.5, 489.0), "flap_far": (855.0, 485.0),
    "hip": (210.0, 560.0), "knee": (195.0, 635.0), "ankle": (152.0, 668.0),
    "hip_far": (220.0, 566.0), "knee_far": (205.0, 641.0), "ankle_far": (162.0, 666.0),
    # the near arm: the elbow at the band's back end and the wrist at its front (see cut_arm)
    "shoulder": (590.0, 625.0), "elbow": (494.0, 627.5), "wrist": (582.0, 677.5),
    "shoulder_far": (845.0, 625.0), "elbow_far": (820.0, 640.0), "wrist_far": (790.0, 678.0),
    "tongue": (742.0, 628.0),
    # the pupils' rest places: the grumpy (rest) face's pupil centres, as cut_pupils() fits them
    "pupil_near": (640.0, 553.0), "pupil_far": (824.5, 520.5),
}
# How far the near forearm swings down when the toad floats, in degrees: from lying along the
# bottom of the head to hanging straight down from the crease's bend (the elbow).
HANG = 60.0
# The hanging near hand, placed at rest so that, once the forearm has swung down and the hand
# has turned back upright, its top tucks 15 px into the end of the arm.
HANGING_HAND = (J["wrist"][0], J["wrist"][1] + 158.0 / 2 - 15.0)

BONES = [
    # Float carries the toad up while it's full; animations of its mood move it, and
    # reactions move Body (lean, squash) and the head, so a reaction never drops it.
    bone("Float", None, J["body"]),
    bone("Body", "Float", J["body"]),
    bone("Head", "Body", J["neck"]),
    bone("EarFlapNear", "Head", J["flap_near"], (60.0, 200.0)),
    bone("EarFlapFar", "Head", J["flap_far"], (40.0, -15.0)),
    bone("Tongue", "Head", J["tongue"], (60.0, 0.0)),
    # Code moves the pupils (scripts/gaze.gd); every expression's pupils ride these two.
    bone("PupilNear", "Head", J["pupil_near"], (14.0, 0.0)),
    bone("PupilFar", "Head", J["pupil_far"], (12.0, 0.0)),
    bone("Haunch", "Body", J["hip"]),
    bone("Shin", "Haunch", J["knee"]),
    bone("Foot", "Shin", J["ankle"], (100.0, 0.0)),
    bone("HaunchFar", "Body", J["hip_far"]),
    bone("ShinFar", "HaunchFar", J["knee_far"]),
    bone("FootFar", "ShinFar", J["ankle_far"], (100.0, 0.0)),
    bone("UpperArm", "Body", J["shoulder"]),
    bone("Forearm", "UpperArm", J["elbow"]),
    bone("Hand", "Forearm", J["wrist"], (60.0, 0.0)),
    bone("UpperArmFar", "Body", J["shoulder_far"]),
    bone("ForearmFar", "UpperArmFar", J["elbow_far"]),
    bone("HandFar", "ForearmFar", J["wrist_far"], (60.0, 0.0)),
]


def between(a, b):
    """Placement of a straight limb piece from joint a to joint b: centred between
    them and turned along them (pieces are drawn lying flat, pointing right)."""
    import math
    return {"target": ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2),
            "rot": math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))}


def shin(a, b):
    """The shin piece is drawn standing up, so it turns 90 degrees less."""
    p = between(a, b)
    p["rot"] -= 90.0
    return p


EXPRESSIONS_SHOWN = ["grumpy", "blink", "startled", "sniffing", "snooty", "curious", "eager", "tongue_out", "gulp", "content"]


def face_layers(region, prefix):
    """One layer per distinct swap of a region; the grumpy one shows at rest."""
    import json, os
    parts = json.load(open(os.path.join(kit.REPO, RIG, "parts.json")))["parts"] if os.path.exists(
        os.path.join(kit.REPO, RIG, "parts.json")) else {}
    out = []
    for expr in EXPRESSIONS_SHOWN:
        pic = "%s_%s" % (region, expr)
        if parts and pic not in parts:
            continue
        name = prefix + ("" if expr == "grumpy" else name_of(expr))
        out.append({"name": name, "picture": pic, "bone": "Head", "hidden": expr != "grumpy"})
        # Open eyes have a hole where the eyeball shows. Behind each swap, drawn before it
        # and hidden with it: the eyeball's fill, then the two pupils, which show through
        # the hole and hide under the lids and outlines wherever they move.
        if region == "eyes" and "eyeball_" + expr in parts:
            for part, bone in (("eyeball", "Head"), ("pupil_far", "PupilFar"), ("pupil_near", "PupilNear")):
                if "%s_%s" % (part, expr) in parts:
                    out.append({"name": name_of(part) + name_of(expr), "picture": "%s_%s" % (part, expr),
                                "bone": bone, "parent": name, "behind": True})
    return out


def hand_layers(name, picture, bone_name, forearm, place, arm_place, hidden=False, arm_picture="front_forearm_inside"):
    """A front hand swap joined to its forearm: the whole hand, then (inside it, so they show
    and hide with it) the forearm's inside, which hides the hand's outline wherever it lies
    over the forearm, and the hand's inside on top."""
    return [dict(name=name, picture=picture, bone=bone_name, hidden=hidden, **place),
            dict(name=name + "ArmInside", picture=arm_picture, bone=forearm, parent=name, **arm_place),
            dict(name=name + "Inside", picture=picture + "_inside", bone=bone_name, parent=name, **place)]


# Layers, back to front. The game-drawn membrane will move itself in this order: over
# the haunch while deflated, behind it once inflated (no z_index, which would also put
# parts of the toad behind or in front of the rest of the world).
LAYERS = [
    # The far legs hide behind the near ones at rest, a little forward.
    # Each hind foot lies over its haunch with no outline across the join, as in the concepts:
    # the whole haunch, the whole foot, the haunch's inside (which hides the foot's outline
    # wherever it lies over the haunch), then the foot's inside on top. See cut_inside().
    dict(name="ShinFar", picture="hind_shin", bone="ShinFar", **shin(J["knee_far"], J["ankle_far"])),
    dict(name="HaunchFar", picture="haunch", bone="HaunchFar", target=(196.0, 590.5)),
    dict(name="FootFar", picture="hind_foot", bone="FootFar", target=(262.0, 683.0)),
    dict(name="HaunchFarInside", picture="haunch_inside", bone="HaunchFar", target=(196.0, 590.5)),
    dict(name="FootFarInside", picture="hind_foot_top", bone="FootFar", target=(262.0, 683.0)),
    dict(name="UpperArmFar", picture="front_upper", bone="UpperArmFar", **between(J["shoulder_far"], J["elbow_far"])),
    dict(name="ForearmFar", picture="front_forearm", bone="ForearmFar", **between(J["elbow_far"], J["wrist_far"])),
] + hand_layers("HandFar", "front_hand", "HandFar", "ForearmFar", dict(target=(841.5, 695.0), rot=-6.0, scale=0.92),
                between(J["elbow_far"], J["wrist_far"])) + hand_layers(
    "HandFarHanging", "front_hand_hanging", "HandFar", "ForearmFar", dict(target=(800.0, 735.0), scale=0.92),
    between(J["elbow_far"], J["wrist_far"]), hidden=True) + [
    dict(name="BodyArt", picture="body", bone="Body"),
    dict(name="ShinArt", picture="hind_shin", bone="Shin", **shin(J["knee"], J["ankle"])),
    dict(name="HaunchArt", picture="haunch", bone="Haunch"),
    dict(name="FootArt", picture="hind_foot", bone="Foot"),
    dict(name="HaunchInside", picture="haunch_inside", bone="Haunch"),
    dict(name="FootInside", picture="hind_foot_top", bone="Foot"),
    dict(name="Bubble", raw=lambda: bubble_node()),
    # The far flap bends: by its edge it follows the head, out in its lobe the flap's bone.
    dict(name="EarFlapFarArt", picture="ear_flap_far", bone="EarFlapFar", bend="Head"),
    # The near forearm, cut from the head (cut_arm): at rest it fills its hole in the head;
    # floating, it swings down from the elbow under the cheek, the hanging hand at its end with
    # no line across the wrist. (The resting hand lies in front of the head; see below.)
    dict(name="ArmArt", picture="front_arm", bone="Forearm"),
    dict(name="ArmHanging", picture="front_arm_hanging", bone="Forearm", hidden=True),
] + hand_layers(
    "HandHanging", "front_hand_hanging", "Hand", "Forearm", dict(target=HANGING_HAND), {},
    hidden=True, arm_picture="front_arm_hanging_inside") + [
    dict(name="HeadArt", picture="head", bone="Head"),
] + face_layers("eyes", "Eyes") + face_layers("mouth", "Mouth") + [
    dict(name="TongueArt", raw=lambda: tongue_node(), uses=["tongue"]),
    # The near flap bends too: its root stays on the head, and the rest swings with its bone.
    dict(name="EarFlapNearArt", picture="ear_flap_near", bone="EarFlapNear", bend="Head"),
    # The resting near hand lies in front of the chin, as on the model sheet, running into the
    # chin and chest with no outline across its top (front_hand_top).
    dict(name="HandArt", picture="front_hand_top", bone="Hand"),
]

# Lighting maps: the face swaps take the head's map; the flaps and hands are a little softer.
MAP_SOFTER = {"head": 0.55, "ear_flap_near": 0.7, "ear_flap_far": 0.7, "front_hand": 0.8,
              "front_hand_hanging": 0.8, "tongue": 0.6}


def map_from(parts):
    borrow = {n: "head_full" for n in parts if n.startswith(("eyes_", "mouth_", "eyeball_", "pupil_"))}
    for n in ("head", "front_arm", "front_arm_inside"):
        borrow[n] = "head_full"
    for n in ("front_arm_hanging", "front_arm_hanging_inside"):
        borrow[n] = "front_arm"          # roughly: lit like the arm it's made from
    for n in INSIDES:
        borrow[n + "_inside"] = n          # the same picture, so the same shading
    borrow["hind_foot_top"] = "hind_foot"
    borrow["front_hand_top"] = "front_hand"
    return borrow


# ---------------------------------------------------------------- the membrane

# The membrane is drawn by the game (scripts/bubble.gd with shaders/bubble.gdshader).
# Its two shapes are traced from the model sheet: draped on the left toad, full on the
# right one, which floats 88 px higher and sits 993 px to the right (where its haunch
# and head match the left toad's).
SCENE_EXT = [("Script", "res://scripts/bubble.gd", "bubble_script"),
             ("Shader", "res://shaders/bubble.gdshader", "bubble_shader"),
             ("Script", "res://scripts/tongue.gd", "tongue_script")]
SCENE_SUB = ['[sub_resource type="ShaderMaterial" id="bubble_material"]\nshader = ExtResource("bubble_shader")\n']
BUBBLE_STATES = {           # flood seed, x range on the sheet, shift onto the rest pose
    "draped": ((250, 430), (92, 808), (0, 0)),
    "full": ((1400, 200), (1017, 1869), (-993, 88)),
}
BUBBLE_COLUMNS = 96


def bubble_shapes():
    """state -> (top, base): the membrane's outer surface and where it sits on the
    back, sampled at the same places along it, in the Body bone's space."""
    import math
    sheet = Image.open(kit.REPO + "/" + MODEL_SHEET).convert("RGBA")
    r, g, b, a = sheet.split()
    lum = sheet.convert("RGB").convert("L")
    film = ImageChops.multiply(ImageChops.multiply(a.point(lambda v: 255 if v >= 128 else 0),
                                                   lum.point(lambda v: 255 if v >= 80 else 0)),
                               ImageChops.lighter(ImageChops.subtract(r, g).point(lambda v: 255 if v < 30 else 0),
                                                  b.point(lambda v: 255 if v > 170 else 0)))
    dark = kit.dark(sheet).load()
    out = {}
    for state, (seed, (x0, x1), (dx, dy)) in BUBBLE_STATES.items():
        m = kit.flood(film, seed).load()
        top, base = [], []
        for i in range(BUBBLE_COLUMNS):
            s = i / (BUBBLE_COLUMNS - 1)            # closer together near the ends, but no slivers
            u = 0.6 * s + 0.4 * (1 - math.cos(math.pi * s)) / 2
            x = int(round(x0 + (x1 - x0) * u))
            ys = [y for y in range(sheet.size[1]) if m[x, y]]
            while not ys:                     # the very ends can be a pixel short: step inward
                x += 1 if u < 0.5 else -1
                ys = [y for y in range(sheet.size[1]) if m[x, y]]
            t = ys[0]
            while t > 0 and dark[x, t - 1] and ys[0] - t < 14:   # take in the outline above it
                t -= 1
            bottom = ys[-1] + 1.0
            rx, ty, by = x + dx, t + dy, bottom + dy
            if rx < 330:
                by += 4.0                     # tuck under the haunch's outline
            if rx >= 450:
                by = max(by, 540.0 - 0.15 * (rx - 450))   # hidden behind the head
            top.append([rx, ty])
            base.append([rx, by])
        for k in (0, -1):                     # the ends pinch to a point
            mid = (top[k][1] + base[k][1]) / 2
            top[k][1] = base[k][1] = mid
        for line in (top, base):              # smooth out pixel steps in the tracing
            ys = [p[1] for p in line]
            for j in range(1, len(line) - 1):
                line[j][1] = (ys[j - 1] + 2 * ys[j] + ys[j + 1]) / 4
        out[state] = ([(x - ORIGIN[0], y - ORIGIN[1]) for x, y in top],
                      [(x - ORIGIN[0], y - ORIGIN[1]) for x, y in base])
    return out


def bubble_node():
    shapes = bubble_shapes()

    def arr(pts):
        return "PackedVector2Array(" + ", ".join("%s, %s" % (kit.fmt(x), kit.fmt(y)) for x, y in pts) + ")"
    return "\n".join([
        '[node name="Bubble" type="Node2D" parent="."]',
        'material = SubResource("bubble_material")',
        'script = ExtResource("bubble_script")',
        'follow = NodePath("../Skeleton/Float/Body")',
        'draped_after = NodePath("../FootInside")',
        'full_after = NodePath("../BodyArt")',
        "draped_top = " + arr(shapes["draped"][0]),
        "draped_base = " + arr(shapes["draped"][1]),
        "full_top = " + arr(shapes["full"][0]),
        "full_base = " + arr(shapes["full"][1]),
        ""])


# ---------------------------------------------------------------- the tongue

def tongue_node():
    """The tongue, drawn by the game (scripts/tongue.gd) from its picture so it can reach
    the kid's hand. It rides the Tongue bone. Up to where it leaves the head it always
    lies as drawn, covering the open mouth's swap where the drawn tongue was taken out;
    past there it curves toward its target, its middle stretching and its round tip
    keeping its size."""
    import os
    rig = os.path.join(kit.REPO, RIG)
    parts = kit.load_parts(rig)
    tongue, mouth = parts["tongue"], parts["mouth_tongue_out"]
    for part in (tongue, mouth):
        assert part["rot"] == 0.0 and part["scale"] == 1.0, "tongue_node() expects unturned, unscaled pictures"
    W, H = tongue["size"]
    t_img = Image.open(os.path.join(rig, tongue["file"])).getchannel("A").load()
    m_img = Image.open(os.path.join(rig, mouth["file"])).getchannel("A")
    mw, mh = m_img.size
    m_img = m_img.load()
    # tongue px -> mouth-swap px
    dx = tongue["target"][0] - tongue["anchor"][0] - (mouth["target"][0] - mouth["anchor"][0])
    dy = tongue["target"][1] - tongue["anchor"][1] - (mouth["target"][1] - mouth["anchor"][1])
    # Where the swap ends under the tongue: past there nothing of the open mouth needs covering.
    under = [u for u in range(W) for v in range(H)
             if t_img[u, v] > 0 and 0 <= u + dx < mw and 0 <= v + dy < mh and m_img[int(u + dx), int(v + dy)] > 0]
    bend_at = max(under) + 4.0
    # Where the round tip starts: the picture gets taller than the shaft.
    tall = [sum(1 for v in range(H) if t_img[u, v] > 128) for u in range(W)]
    shaft = sorted(tall[int(W * 0.3):int(W * 0.7)])[int(W * 0.2)]
    tip_from = next(u for u in range(int(W * 0.5), W) if tall[u] > shaft + 3) - 4.0
    root = kit.mapper(kit.placement(tongue, {}), J["tongue"])(0.0, H / 2.0)
    return "\n".join([
        '[node name="TongueArt" type="Node2D" parent="."]',
        "visible = false",
        'script = ExtResource("tongue_script")',
        'texture = SubResource("lit_tongue")',
        'follow = NodePath("../Skeleton/%s")' % kit.bone_paths(sys.modules[__name__])["Tongue"],
        "flick_length = %s" % kit.fmt((tip_from + W) / 2.0 - bend_at),
        "root = Vector2(%s, %s)" % (kit.fmt(root[0]), kit.fmt(root[1])),
        "bend_at = %s" % kit.fmt(bend_at),
        "tip_from = %s" % kit.fmt(tip_from),
        ""])
