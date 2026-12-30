"""The naturalist's key poses, from the key pose sheet in docs/references/.

A pose is a dict of bone rotations in radians, added to the rest pose.
Positive turns clockwise on screen, so for the right-facing kid: arms and legs
swing back with +, forward with -; knees bend +, elbows bend -; feet + point
the toes down. Other keys:
  swaps   swap pictures to show ("fist", "open", "blink"; "stream", the scarf's
          old streaming picture, is no longer used: scripts/scarf_ribbon.gd moves
          the scarf's tail)
  hips    Hips position; otherwise ground poses rest on the lowest boot point,
          and air poses lift the Hips by dy
  scale   the Rig's scale, for squash and stretch

The walk plants each boot with two-bone IK: the planted heel or toe moves
back STEP rig units per key, so at WALK_SPEED the feet don't slide.
"""
import math

REST_HIPS = (0.0, -396.0)
# per leg: hip offset from Hips, knee from hip, ankle from knee, sole heel and toe from ankle
LEG = {
    "Front": ((57.4, 0), (8.5, 135), (7.4, 118), (-55, 142), (140, 136)),
    "Back": ((-52, 0), (-31.7, 135), (-27.9, 118), (-85, 140), (100, 135)),
}
SWAPS = {"fist": (["GloveFrontFist", "GloveBackFist"], ["GloveFront", "GloveBack"]),
         "open": (["GloveFrontOpen", "GloveBackOpen"], ["GloveFront", "GloveBack"]),
         "blink": (["EyeClosed"], ["Eye"]),
         "stream": (["ScarfTailStream"], ["ScarfTail"])}
PATH = {"Torso": "Hips/Torso", "Head": "Hips/Torso/Head",
        "UpperArmFront": "Hips/Torso/UpperArmFront", "ForearmFront": "Hips/Torso/UpperArmFront/ForearmFront",
        "HandFront": "Hips/Torso/UpperArmFront/ForearmFront/HandFront",
        "UpperArmBack": "Hips/Torso/UpperArmBack", "ForearmBack": "Hips/Torso/UpperArmBack/ForearmBack",
        "HandBack": "Hips/Torso/UpperArmBack/ForearmBack/HandBack",
        "ThighFront": "Hips/ThighFront", "ShinFront": "Hips/ThighFront/ShinFront",
        "FootFront": "Hips/ThighFront/ShinFront/FootFront",
        "ThighBack": "Hips/ThighBack", "ShinBack": "Hips/ThighBack/ShinBack",
        "FootBack": "Hips/ThighBack/ShinBack/FootBack"}

WALK_SPEED = 220.0    # game px per second the walk is made for: player.gd's WALK_ANIMATION_SPEED
GAME_SCALE = 0.12     # game px per rig unit: Facing's scale
STEP = 101.0          # rig units the planted boot moves back per walk key


def rot(v, a):
    c, s = math.cos(a), math.sin(a)
    return (v[0] * c - v[1] * s, v[0] * s + v[1] * c)


def add(a, b):
    return (a[0] + b[0], a[1] + b[1])


def soles(p, side, hips):
    """Heel and toe of one boot, in rig units, for pose p."""
    hip_off, knee, ankle, heel, toe = LEG[side]
    t = p.get("Thigh" + side, 0.0)
    k = add(add(hips, hip_off), rot(knee, t))
    t2 = t + p.get("Shin" + side, 0.0)
    a = add(k, rot(ankle, t2))
    t3 = t2 + p.get("Foot" + side, 0.0)
    return add(a, rot(heel, t3)), add(a, rot(toe, t3))


def hips_position(p):
    if "hips" in p:
        return p["hips"]
    hips = REST_HIPS
    if p.get("ground"):
        low = max(pt[1] for side in LEG for pt in soles(p, side, hips))
        return (hips[0], hips[1] - low)
    return (hips[0], hips[1] + p.get("dy", 0.0))


def leg_ik(side, hips, point, x_rel, foot_angle):
    """Thigh, shin and foot rotations that put the boot's heel or toe (point)
    on the ground at x_rel from its hip, with the foot at foot_angle."""
    hip_off, knee, ankle, heel, toe = LEG[side]
    hip = add(hips, hip_off)
    off = rot(heel if point == "heel" else toe, foot_angle)
    a = (hip[0] + x_rel - off[0], -off[1])
    l1, l2 = math.hypot(*knee), math.hypot(*ankle)
    vx, vy = a[0] - hip[0], a[1] - hip[1]
    d = min(math.hypot(vx, vy), (l1 + l2) * 0.999)
    bend = math.acos(max(-1.0, min(1.0, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d))))
    t1 = math.atan2(vy, vx) - bend                      # knee forward
    th1 = t1 - math.atan2(knee[1], knee[0])
    k = (hip[0] + l1 * math.cos(t1), hip[1] + l1 * math.sin(t1))
    th2 = math.atan2(a[1] - k[1], a[0] - k[0]) - math.atan2(ankle[1], ankle[0]) - th1
    return {"Thigh" + side: th1, "Shin" + side: th2, "Foot" + side: foot_angle - th1 - th2}


# Walk: contact, down, passing, up on the near (front) leg, then on the far leg.
# The near arm swings opposite the near leg; the far arm opposite the near arm.
NEAR_BACK = dict(UpperArmFront=0.45, ForearmFront=-0.25, UpperArmBack=-0.3, ForearmBack=-0.8)
NEAR_MID_F = dict(UpperArmFront=-0.2, ForearmFront=-0.8, UpperArmBack=0.35, ForearmBack=-0.5)
NEAR_FWD = dict(UpperArmFront=-0.7, ForearmFront=-1.1, UpperArmBack=0.9, ForearmBack=-0.3)
NEAR_MID_B = dict(UpperArmFront=0.1, ForearmFront=-0.6, UpperArmBack=0.3, ForearmBack=-0.6)
# planted boot by phase: heel or toe, x from its hip, foot angle (heel strike, flat, flat, roll, push off)
STANCE = [("heel", 118.0, -0.32), ("heel", 118.0 - STEP, 0.0), ("heel", 118.0 - 2 * STEP, 0.0),
          ("toe", 118.0 - 3 * STEP + 190.0, 0.55), ("toe", 118.0 - 4 * STEP + 190.0, 1.05)]
# lifted boot by phase: just off the ground behind, passing under the body, reaching forward
SWING = [dict(Thigh=0.32, Shin=0.62, Foot=0.6), dict(Thigh=-0.55, Shin=1.25, Foot=0.3),
         dict(Thigh=-0.92, Shin=1.0, Foot=-0.1)]
HIPS_Y = [-352.0, -340.0, -380.0, -392.0]        # contact, down, passing, up
UPPER = [dict(Torso=0.12, Head=-0.08), dict(Torso=0.14, Head=-0.09),
         dict(Torso=0.1, Head=-0.06), dict(Torso=0.1, Head=-0.06)]
ARMS = [NEAR_BACK, NEAR_BACK, NEAR_MID_F, NEAR_FWD, NEAR_FWD, NEAR_FWD, NEAR_MID_B, NEAR_BACK]


def walk_poses():
    """The 8 walk keys, in order."""
    poses = []
    for k in range(8):
        hips = (0.0, HIPS_Y[k % 4])
        p = dict(swaps=["fist"], hips=hips, **UPPER[k % 4], **ARMS[k])
        for side, phase in (("Front", k), ("Back", (k + 4) % 8)):
            if phase <= 4:
                p.update(leg_ik(side, hips, *STANCE[phase]))
            else:
                p.update({name + side: v for name, v in SWING[phase - 5].items()})
        poses.append(p)
    return poses


def walk_length():
    """Seconds per walk cycle, so the planted boot keeps pace with WALK_SPEED."""
    return round(8 * STEP * GAME_SCALE / WALK_SPEED, 3)


AIR = dict(swaps=["open"], arm_on_top=True)   # the near arm draws above the head
JUMP = {
    "launch": dict(AIR, dy=-25, Torso=0.42, Head=-0.3, UpperArmFront=-2.1, ForearmFront=0.05, HandFront=-0.3,
                   UpperArmBack=0.8, ForearmBack=-0.2, ThighFront=0.15, ShinFront=0.25, FootFront=0.9,
                   ThighBack=0.35, ShinBack=0.3, FootBack=0.9, scale=[0.95, 1.06]),
    "apex": dict(AIR, dy=-40, Torso=0.3, Head=-0.2, UpperArmFront=-1.5, ForearmFront=-0.3, HandFront=-0.1,
                 UpperArmBack=0.9, ForearmBack=-0.5, ThighFront=-1.2, ShinFront=1.8, FootFront=0.4,
                 ThighBack=-0.9, ShinBack=1.7, FootBack=0.5),
    "fall": dict(AIR, dy=-20, Torso=0.1, Head=-0.1, UpperArmFront=-1.1, ForearmFront=-0.3, HandFront=-0.2,
                 UpperArmBack=0.9, ForearmBack=-0.3, ThighFront=-0.35, ShinFront=0.25, FootFront=0.5,
                 ThighBack=0.25, ShinBack=0.65, FootBack=0.6),
}
STANDING = dict(hips=REST_HIPS)   # idle stands in the rest pose

# Holding an item out to a creature (the offer sheet's "hold" pose): the near arm
# reaches forward and a little down, hand open.
OFFER = dict(hips=REST_HIPS, swaps=["open"], Torso=0.05, Head=0.06, UpperArmFront=-1.25, ForearmFront=-0.2,
             HandFront=0.25, UpperArmBack=0.12, ForearmBack=-0.1)
# The kid's answer once the creature has reacted (offer sheet poses 3 and 4):
# eaten, eyes closed happily with the empty hand still out; refused, the item
# pulled back to the chest and looked at.
OFFER_ACCEPTED = dict(OFFER, swaps=["open", "blink"], Head=-0.06, UpperArmFront=-1.05, ForearmFront=-0.3)
OFFER_REJECTED = dict(hips=REST_HIPS, swaps=["open"], Torso=0.03, Head=0.2, UpperArmFront=-0.45, ForearmFront=-1.7,
                      HandFront=0.4, UpperArmBack=0.1, ForearmBack=-0.2)


def crouch(hips_y, front_x, back_x):
    """Both boots flat on the ground at heel x (from each hip), with the hips at hips_y."""
    hips = (0.0, hips_y)
    p = dict(hips=hips)
    p.update(leg_ik("Front", hips, "heel", front_x, 0.0))
    p.update(leg_ik("Back", hips, "heel", back_x, 0.0))
    return p


# Picking something up (pick-up sheet pose 5): a crouch, leaning in, the near
# hand open and reaching down in front.
PICK_BEND = dict(crouch(-285.0, -10.0, -175.0), swaps=["open"], Torso=0.75, Head=-0.25, UpperArmFront=-1.25,
                 ForearmFront=-0.15, HandFront=0.2, UpperArmBack=-0.3, ForearmBack=-0.4)
# Putting the item in hand away (pick-up sheet pose 6, without swinging the
# pack round): the near arm reaches back over the shoulder strap to the pack.
STOW = dict(hips=REST_HIPS, swaps=["open"], Torso=-0.08, Head=-0.05, UpperArmFront=1.75, ForearmFront=-0.6,
            HandFront=0.1)

# Slapping something in front, like a glow flower: a swat. The open near hand
# swings back behind the hip (leaning back a little), then sweeps forward to
# land at about chin height, 32 px in front (player.gd's slap() stands the kid
# so it lands on the thing), wrist bent back so the palm leads. The near arm
# draws above the head throughout, so the swinging hand stays in front.
SLAP_START = dict(STANDING, swaps=["open"], arm_on_top=True)
SLAP_WINDUP = dict(hips=REST_HIPS, swaps=["open"], arm_on_top=True, Torso=-0.12, Head=-0.06, UpperArmFront=1.05,
                   ForearmFront=-0.55, HandFront=-0.45, UpperArmBack=0.05, ForearmBack=-0.7, scale=[0.98, 1.02])
SLAP_HIT = dict(hips=REST_HIPS, swaps=["open"], arm_on_top=True, Torso=0.1, Head=-0.1, UpperArmFront=-1.95,
                ForearmFront=-0.05, HandFront=-0.5, UpperArmBack=0.55, ForearmBack=-0.3, scale=[1.03, 0.97])
SLAP_FOLLOW = dict(SLAP_HIT, Torso=0.06, Head=-0.06, UpperArmFront=-1.8, ForearmFront=-0.3, HandFront=-0.25,
                   UpperArmBack=0.45, scale=[1.0, 1.0])

# Hanging from a zipline's handle (no sheet pose yet): both arms up overhead,
# fists gripping, the body hanging below and the legs dangling, toes down.
# The near arm draws above the head. zipline.gd places the kid so the near
# hand is on the handle, and swings the body under it.
HANG = dict(AIR, swaps=["fist"], dy=-20, Torso=-0.05, Head=0.05, UpperArmFront=-3.0, ForearmFront=-0.1,
            HandFront=-0.15, UpperArmBack=-2.85, ForearmBack=-0.15, HandBack=-0.1, ThighFront=-0.35, ShinFront=0.55,
            FootFront=0.85, ThighBack=0.1, ShinBack=0.65, FootBack=0.9)
