"""The Bubble Toad's first-pass animations, posed from its key pose sheets (C3-C5)
and the model sheet. build.py's `animate` step writes them into bubble_toad.tscn.

Two kinds of track:
- Mood tracks, keyed only by the idles and the inflate: Float (the lift while
  full), the legs, the hands' swaps, the bubble's fill and the Bouncy area.
  Reactions leave them alone, so a floating toad stays afloat while it reacts.
- Reaction tracks, keyed by every animation: the body's lean and squash, the
  head, the ear flaps, the tongue, the face swaps and the bubble's stretch.
"""
import math
import rigkit as kit
import bubble_toad as cfg

R = "Facing/Visual/Rig/"
BONE = kit.bone_paths(cfg)


def bone(name, prop):
    return R + "Skeleton/" + BONE[name] + ":" + prop


def deg(d):
    return math.radians(d)


FACE_LAYERS = {"eyes": [L["name"] for L in cfg.LAYERS if L.get("picture", "").startswith("eyes_")],
               "mouth": [L["name"] for L in cfg.LAYERS if L.get("picture", "").startswith("mouth_")]}
FACE_OF = {L["name"]: L["picture"].split("_", 1)[1] for L in cfg.LAYERS if L.get("picture", "").startswith(("eyes_", "mouth_"))}


def face(eyes, mouth=None):
    """Which face swaps show: the eyes of one expression and the mouth of another
    (the same one unless given). An expression without its own mouth uses grumpy's."""
    mouth = mouth or eyes
    out = {}
    for region, want in (("eyes", eyes), ("mouth", mouth)):
        names = FACE_LAYERS[region]
        show = next((n for n in names if FACE_OF[n] == want), next(n for n in names if FACE_OF[n] == "grumpy"))
        for n in names:
            out[R + n + ":visible"] = n == show
    return out


# ---------------------------------------------------------------- poses

LEGS = ["Haunch", "Shin", "Foot", "HaunchFar", "ShinFar", "FootFar", "UpperArm", "Forearm", "UpperArmFar", "ForearmFar"]


def joint_offset(joint, parent):
    return (cfg.J[joint][0] - cfg.J[parent][0], cfg.J[joint][1] - cfg.J[parent][1])


HANG = cfg.HANG        # how far the near forearm swings down when floating (see the config)

# The far front leg hangs a little lower while floating, so their forearms show below the head
# and the hands hang at the end of them, as in the concepts. Model px.
ARM_DROP = 30.0
# (Only the far arm: the near forearm swings down from its elbow under the cheek instead.)
ARMS_IN = {bone("UpperArmFar", "position"): joint_offset("shoulder_far", "body")}
ARMS_DOWN = {k: (v[0], v[1] + ARM_DROP) for k, v in ARMS_IN.items()}
HANDS = ["HandArt", "HandHanging", "HandFar", "HandFarHanging"]

# On the ground, hungry: the rest pose.
GROUND = {bone("Float", "position"): (0.0, 0.0), bone("Foot", "scale"): (1.0, 1.0), bone("FootFar", "scale"): (1.0, 1.0),
          R + "Bubble:inflate": 0.0, "Bouncy/Shape:position": (0.0, -49.0)}
GROUND.update({bone(b, "rotation"): 0.0 for b in LEGS})
GROUND.update(ARMS_IN)
GROUND[bone("Hand", "rotation")] = 0.0
GROUND.update({R + "HandArt:visible": True, R + "HandHanging:visible": False, R + "ArmArt:visible": True, R + "ArmHanging:visible": False,
               R + "HandFar:visible": True, R + "HandFarHanging:visible": False})

# Full and floating, as on the model sheet's right toad: lifted 119 model px (feet about
# 8 game px up), legs dangling. The hind feet are drawn long, so they're foreshortened
# as they hang, as if pointing toward the viewer.
AFLOAT = {bone("Float", "position"): (0.0, -119.0), bone("Foot", "scale"): (0.6, 1.0), bone("FootFar", "scale"): (0.6, 1.0),
          R + "Bubble:inflate": 1.0, "Bouncy/Shape:position": (0.0, -95.0),
          bone("Haunch", "rotation"): deg(-4), bone("Shin", "rotation"): deg(-10), bone("Foot", "rotation"): deg(70),
          bone("HaunchFar", "rotation"): deg(-3), bone("ShinFar", "rotation"): deg(-8), bone("FootFar", "rotation"): deg(66),
          # the near forearm hangs from its elbow under the cheek, the hand kept upright at its end
          bone("UpperArm", "rotation"): 0.0, bone("Forearm", "rotation"): deg(HANG), bone("Hand", "rotation"): deg(-HANG),
          bone("UpperArmFar", "rotation"): deg(-20), bone("ForearmFar", "rotation"): deg(-10),
          R + "HandArt:visible": False, R + "HandHanging:visible": True, R + "ArmArt:visible": False, R + "ArmHanging:visible": True,
          R + "HandFar:visible": False, R + "HandFarHanging:visible": True}
AFLOAT.update(ARMS_DOWN)

# The reaction tracks at rest.
STILL = {bone("Body", "position"): (0.0, 0.0), bone("Body", "rotation"): 0.0, bone("Body", "scale"): (1.0, 1.0),
         bone("Head", "rotation"): 0.0, bone("EarFlapNear", "rotation"): 0.0, bone("EarFlapFar", "rotation"): 0.0,
         R + "TongueArt:visible": False, R + "TongueArt:reach": 0.0, R + "Bubble:stretch": 1.0}
STILL.update(face("grumpy"))

DEFAULTS = dict(GROUND)
DEFAULTS.update(STILL)
EVERYWHERE = list(STILL)          # every animation keys the reaction tracks
MOOD = list(GROUND)               # the idles and the inflate also key these


def keys(*timed):
    """(time, {track: value}) pairs -> track: [(time, value)], one key per mention."""
    out = {}
    for t, pose in timed:
        for path, v in pose.items():
            out.setdefault(path, []).append((t, v))
    return out


def merge(*dicts):
    out = {}
    for d in dicts:
        out.update(d)
    return out


def animations():
    A = {}
    A["RESET"] = (0.001, False, keys((0.0, merge(GROUND, STILL))), 1.0)

    # Hungry: slow breathing from the ground up, the head barely moving, one slow blink.
    A["idle"] = (4.0, True, keys(
        (0.0, merge(GROUND, STILL)),
        (2.0, {bone("Body", "scale"): (1.006, 1.02), bone("Head", "rotation"): deg(-0.9),
               bone("EarFlapNear", "rotation"): deg(1.2), bone("EarFlapFar", "rotation"): deg(-1.5)}),
        (2.9, face("blink", "grumpy")),
        (3.05, face("grumpy")),
        (4.0, {bone("Body", "scale"): (1.0, 1.0), bone("Head", "rotation"): 0.0,
               bone("EarFlapNear", "rotation"): 0.0, bone("EarFlapFar", "rotation"): 0.0})), -1.6)

    # Fed: floating and bobbing, legs swaying, the bubble breathing, a smug blink.
    A["idle_content"] = (3.0, True, keys(
        (0.0, merge(AFLOAT, STILL, face("content"))),
        (1.5, {bone("Float", "position"): (0.0, -126.0), bone("Shin", "rotation"): deg(-6), bone("Foot", "rotation"): deg(64),
               bone("Forearm", "rotation"): deg(HANG - 5), bone("Hand", "rotation"): deg(5 - HANG),
               bone("ForearmFar", "rotation"): deg(-15), R + "Bubble:stretch": 1.015,
               bone("EarFlapNear", "rotation"): deg(2.0), bone("EarFlapFar", "rotation"): deg(-2.0)}),
        (2.2, face("blink", "content")),
        (2.35, face("content")),
        (3.0, {bone("Float", "position"): (0.0, -119.0), bone("Shin", "rotation"): deg(-10), bone("Foot", "rotation"): deg(70),
               bone("Forearm", "rotation"): deg(HANG), bone("Hand", "rotation"): deg(-HANG),
               bone("ForearmFar", "rotation"): deg(-10), R + "Bubble:stretch": 1.0,
               bone("EarFlapNear", "rotation"): 0.0, bone("EarFlapFar", "rotation"): 0.0})), -1.6)

    # Right after eating: the membrane fills, overshoots a little, and lifts the toad off.
    dangle_start = {bone(b, "rotation"): 0.0 for b in LEGS + ["Hand"]}
    dangle_start.update({bone("Foot", "scale"): (1.0, 1.0), bone("FootFar", "scale"): (1.0, 1.0)})
    dangle_start.update(ARMS_IN)
    dangled = {k: v for k, v in AFLOAT.items() if k.endswith(":rotation") or k.endswith("Foot:scale") or k.endswith("FootFar:scale")}
    dangled.update(ARMS_DOWN)
    A["inflate"] = (1.4, False, keys(
        (0.0, merge(GROUND, STILL, face("content"))),
        (0.25, {R + "Bubble:inflate": 0.15}),
        (0.45, dangle_start),
        (0.5, {"Bouncy/Shape:position": (0.0, -49.0)}),
        (0.6, {R + "HandArt:visible": False, R + "HandHanging:visible": True, R + "ArmArt:visible": False, R + "ArmHanging:visible": True,
               R + "HandFar:visible": False, R + "HandFarHanging:visible": True}),
        (0.85, {R + "Bubble:inflate": 1.0, bone("Float", "position"): (0.0, -70.0), R + "Bubble:stretch": 1.12}),
        (1.0, {"Bouncy/Shape:position": (0.0, -95.0)}),
        (1.1, merge(dangled, {bone("Float", "position"): (0.0, -128.0), R + "Bubble:stretch": 0.96})),
        (1.4, {bone("Float", "position"): (0.0, -119.0), R + "Bubble:stretch": 1.0})), -1.6)

    # The kid pressed Use with nothing in hand: it tips its head up to look at them.
    A["curious"] = (0.9, False, keys(
        (0.0, STILL),
        (0.05, face("curious")),
        (0.18, {bone("Head", "rotation"): deg(-8), bone("Body", "rotation"): deg(-1), bone("EarFlapNear", "rotation"): deg(4)}),
        (0.7, {bone("Head", "rotation"): deg(-8), bone("Body", "rotation"): deg(-1), bone("EarFlapNear", "rotation"): deg(1)}),
        (0.8, face("grumpy")),
        (0.9, {bone("Head", "rotation"): 0.0, bone("Body", "rotation"): 0.0, bone("EarFlapNear", "rotation"): 0.0})), -1.6)

    # The hint after two wrong offers: eyes on the moth, a lick.
    A["tell"] = (1.0, False, keys(
        (0.0, STILL),
        (0.08, face("eager")),
        (0.25, {bone("Head", "rotation"): deg(-4), bone("Body", "position"): (6.0, 0.0)}),
        (0.75, {bone("Head", "rotation"): deg(-3.5), bone("Body", "position"): (6.0, 0.0)}),
        (0.9, face("grumpy")),
        (1.0, {bone("Head", "rotation"): 0.0, bone("Body", "position"): (0.0, 0.0)})), -1.6)

    # Its food came into sight while it's hungry: a quick double take. Its eyes pop wide for a
    # beat and its head comes up, then it settles back to grumpy, still watching (the pupils
    # keep following the food). No lick: that stronger hint waits for misses ("tell").
    A["notice"] = (0.7, False, keys(
        (0.0, STILL),
        (0.04, face("eager", "grumpy")),
        (0.14, {bone("Head", "rotation"): deg(-5), bone("Body", "scale"): (0.99, 1.025),
                bone("EarFlapNear", "rotation"): deg(5), bone("EarFlapFar", "rotation"): deg(-4)}),
        (0.4, {bone("Head", "rotation"): deg(-4), bone("Body", "scale"): (1.0, 1.0),
               bone("EarFlapNear", "rotation"): deg(-2), bone("EarFlapFar", "rotation"): deg(1)}),
        (0.5, face("grumpy")),
        (0.7, {bone("Head", "rotation"): 0.0, bone("EarFlapNear", "rotation"): 0.0,
               bone("EarFlapFar", "rotation"): 0.0})), -1.6)

    # Offered a leaf: leans in and sniffs, jerks back, then turns its nose up (C4).
    A["refuse"] = (2.4, False, keys(
        (0.0, STILL),
        (0.1, face("sniffing")),
        (0.35, {bone("Body", "position"): (14.0, 0.0), bone("Head", "rotation"): deg(-5), bone("EarFlapNear", "rotation"): deg(4)}),
        (0.55, {bone("Body", "position"): (15.0, 0.0), bone("Head", "rotation"): deg(-3.5)}),
        (0.78, {bone("Body", "position"): (-18.0, 0.0), bone("Head", "rotation"): deg(3.5), bone("EarFlapNear", "rotation"): deg(-6),
                bone("EarFlapFar", "rotation"): deg(5)}),
        (0.95, face("snooty")),
        (1.15, {bone("Body", "position"): (-10.0, 0.0), bone("Head", "rotation"): deg(-9), bone("Body", "rotation"): deg(-1.2),
                bone("EarFlapNear", "rotation"): deg(2), bone("EarFlapFar", "rotation"): deg(-2)}),
        (1.9, {bone("Body", "position"): (-10.0, 0.0), bone("Head", "rotation"): deg(-9.5), bone("Body", "rotation"): deg(-1.2)}),
        (2.15, face("grumpy")),
        (2.4, {bone("Body", "position"): (0.0, 0.0), bone("Head", "rotation"): 0.0, bone("Body", "rotation"): 0.0,
               bone("EarFlapNear", "rotation"): 0.0, bone("EarFlapFar", "rotation"): 0.0})), -1.6)

    # Offered a moth: the tongue shoots out to the kid's hand and back with the moth, a gulp,
    # a smug smile (C3). The tongue aims itself at the hand (scripts/tongue.gd, which also
    # carries the moth); this keys how far out it is.
    A["eat"] = (1.5, False, keys(
        (0.0, merge(STILL, face("eager"))),
        (0.05, merge(face("tongue_out"), {R + "TongueArt:visible": True, R + "TongueArt:reach": 0.0,
                                          bone("Head", "rotation"): deg(-3)})),
        (0.15, {R + "TongueArt:reach": 1.0}),
        (0.2, {R + "TongueArt:reach": 1.0}),
        (0.33, {R + "TongueArt:reach": 0.0, bone("Head", "rotation"): deg(-3)}),
        (0.35, merge(face("gulp"), {R + "TongueArt:visible": False})),
        (0.37, {bone("Body", "scale"): (1.0, 1.0), bone("Head", "rotation"): deg(1)}),
        (0.47, {bone("Body", "scale"): (1.05, 0.93), bone("EarFlapNear", "rotation"): deg(-4)}),
        (0.63, {bone("Body", "scale"): (0.98, 1.04), bone("EarFlapNear", "rotation"): deg(3)}),
        (0.79, merge(face("content"), {bone("Body", "scale"): (1.0, 1.0), bone("Head", "rotation"): 0.0,
                                       bone("EarFlapNear", "rotation"): 0.0}))), -1.6)

    # Landed on while hungry: squashed flat, eyes popping, then springs back (C5, pose 7).
    A["squish"] = (0.5, False, keys(
        (0.0, merge(STILL, face("startled"))),
        (0.05, {bone("Body", "scale"): (1.18, 0.62), bone("EarFlapNear", "rotation"): deg(8), bone("EarFlapFar", "rotation"): deg(-6)}),
        (0.2, {bone("Body", "scale"): (0.94, 1.08), bone("EarFlapNear", "rotation"): deg(-5), bone("EarFlapFar", "rotation"): deg(4)}),
        (0.32, {bone("Body", "scale"): (1.03, 0.97), bone("EarFlapNear", "rotation"): deg(2), bone("EarFlapFar", "rotation"): deg(-1)}),
        (0.38, face("grumpy")),
        (0.5, {bone("Body", "scale"): (1.0, 1.0), bone("EarFlapNear", "rotation"): 0.0, bone("EarFlapFar", "rotation"): 0.0})), 1.0)

    # Landed on while full: the whole toad bumps down under the kid as the bubble squashes flat
    # (34 model px, about 8 px on screen at the test room's size, its dangling feet still clear
    # of the ground), then springs back up past where it floats, the bubble tall, and settles (C5, 5-6).
    A["bounce"] = (0.6, False, keys(
        (0.0, merge(STILL, face("startled", "content"))),
        (0.06, {R + "Bubble:stretch": 0.62, bone("Body", "position"): (0.0, 34.0), bone("EarFlapNear", "rotation"): deg(6)}),
        (0.1, {R + "Bubble:stretch": 0.7, bone("Body", "position"): (0.0, 30.0)}),
        (0.22, {R + "Bubble:stretch": 1.25, bone("Body", "position"): (0.0, -12.0), bone("EarFlapNear", "rotation"): deg(-5)}),
        (0.27, face("content")),
        (0.36, {R + "Bubble:stretch": 0.92, bone("Body", "position"): (0.0, 5.0), bone("EarFlapNear", "rotation"): deg(2)}),
        (0.48, {R + "Bubble:stretch": 1.04, bone("Body", "position"): (0.0, -2.0)}),
        (0.6, {R + "Bubble:stretch": 1.0, bone("Body", "position"): (0.0, 0.0), bone("EarFlapNear", "rotation"): 0.0})), 1.0)
    return A


def all_animations():
    """The animations with every track they share filled in."""
    import animkit
    A = animations()
    # the idles and the inflate key every mood track too
    for name in ("RESET", "idle", "idle_content", "inflate"):
        length, loop, tracks, ease = A[name]
        for path in MOOD:
            if path not in tracks:
                tracks[path] = [(0.0, DEFAULTS[path])]
    return animkit.fill(A, DEFAULTS, EVERYWHERE)
