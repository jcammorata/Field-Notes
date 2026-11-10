# Field Notes

A Godot 4 adventure where kids learn to think like scientists by figuring out the creatures of strange worlds.

## Getting started

1. Open Godot 4, choose **Import**, and select `project.godot` in this folder.
2. Press **Play**. You'll get a test room with a floor and a ledge, and the naturalist standing in it.
3. Controls: **A/D** or arrow keys to move, **Space** to jump. Touch controls come later.

## Folder layout

```
art/characters/naturalist/rig/     the naturalist's pictures (SVG), cut from the source art, and their
                                   lighting maps (*_n.png); the other PNGs there are no longer used
art/characters/naturalist/source/  source art made to docs/naturalist-art-spec.md; Godot skips this folder
art/characters/naturalist/parts/   the older parts-sheet art (no longer used)
scenes/player.tscn                 the naturalist (movement + rig)
scenes/test_room.tscn              a floor and a ledge for testing, with daytime lighting
scripts/player.gd                  movement and animation switching
scripts/joint_helper.gd            keeps knees and elbows round when they bend (on the helper bones)
scripts/input_setup.gd             input actions, registered in code
```

## The rig

The naturalist is built from vector parts made to `docs/naturalist-art-spec.md`. Each part is its own picture in `art/characters/naturalist/rig/`. A skeleton of bones moves the pictures and bends the sleeves and trouser legs, so elbows and knees bend smoothly with no seams, as in the key pose sheets.

```
Player
└── Facing        player.gd flips this to face left or right; its scale (0.12) sets the kid's size
    └── Rig       free to animate (bob, squash and stretch); Texture Filter: Linear Mipmap
        ├── Skeleton            the bones: pose and animate these
        │   └── Hips
        │       ├── Torso
        │       │   ├── Head
        │       │   ├── UpperArmBack → (ElbowBack) ForearmBack → HandBack
        │       │   ├── UpperArmFront → (ElbowFront) ForearmFront → HandFront
        │       │   └── Lantern         holds LanternLight, the lantern's glow
        │       ├── ThighBack → (KneeBack) ShinBack → FootBack
        │       └── ThighFront → (KneeFront) ShinFront → FootFront
        └── the pictures (Polygon2D), drawn back to front:
            GloveBack, GloveBackFist, GloveBackOpen, ArmBack, LegBack, BootBack,
            LegFront, BootFront, Body, Hook, Pack, Flap, LanternArt, ScarfTail,
            ScarfTailStream, GloveFront, GloveFrontFist, GloveFrontOpen, ArmFront,
            HeadArt, Eye, EyeClosed, Brow, ScarfWrap, Cap
```

The bones in brackets are helper bones; see below.

- **Pose the bones, not the pictures.**
  - Select a bone in the Scene dock (under Skeleton), then rotate it with the Rotate tool in the 2D toolbar, or type into **Rotation** in the Inspector.
  - Each sleeve and trouser leg is a mesh weighted to its two bones and a helper bone at the elbow or knee, so it bends there and stays round.
  - **Don't pose the helper bones** (ElbowBack, ElbowFront, KneeBack, KneeFront). Each follows its shin or forearm by half, using `joint_helper.gd`, in the editor too. Without them, a deep bend pinches into a notch.
  - The other pictures are stiff, and each follows one bone:
    - the head, eye, brow and cap follow Head;
    - the coat, pack, flap, hook and both scarf pieces follow Torso;
    - the lantern follows Lantern;
    - the gloves and boots follow the hand and foot bones.
- **Nudging a picture:** select it under **Rig** and drag it with the Move tool, or edit its **Position**, **Rotation** and **Scale** in the Inspector. The picture keeps following its bone, so the nudge holds when the kid moves.
  - Each stiff picture turns around its bone. If you move one well away from its bone, such as the lantern away from its ring, move the bone too, so it still turns at the right spot: add the same amount to both the bone's **Position** and the origin of its **Rest**.
  - For a sleeve or trouser leg, move its top bone instead (such as UpperArmFront), so the elbow or knee still bends in the right place. Godot treats that move as a pose, not a new starting position, so **Reset to Rest Pose** undoes it. To keep it, set the origin of the bone's **Rest** to its new Position, then add the same move to the Position of each picture that follows it (for the front arm, ArmFront and GloveFront).
- **Drawing order is the order of the pictures** in the Scene dock, not the bones. That's how the far arm stays behind everything while its bones hang from the torso. Drag a picture up or down to change what's in front.
- **Back to the starting pose:** select **Skeleton**, then in the 2D toolbar choose **Skeleton2D › Reset to Rest Pose**.
- **Avoid Overwrite Rest Pose** in the same menu. It saves every bone where it is now, but each picture snaps back to where it was drawn, so a posed arm jumps back and then bends around the wrong spot.
- **The art:** each picture is an SVG cut from `art/characters/naturalist/source/` at 1.5 pixels per rig unit. Both arms share one sleeve picture, and both legs share one trouser picture. `tools/naturalist_rig/` at the repo root rebuilds the pictures and this scene. Rebuilding replaces the scene, including any nudges.
- **Mipmaps.** The pictures import with mipmaps on, and the Rig's Linear Mipmap filter uses them, so outlines stay smooth when the large art is drawn small.
- **To edit a mesh,** select a picture such as ArmFront and open the **Polygon** panel at the bottom of the editor. You can move points and repaint bone weights there.
- **Swap pictures** are extra pictures hidden at rest, which animations show in place of the usual one. They are the fists and open hands (GloveFrontFist, GloveFrontOpen, GloveBackFist, GloveBackOpen), the closed eye (EyeClosed) and the streaming scarf (ScarfTailStream). In the editor, click the eye icon next to one in the Scene dock to see it.

## Lighting

The kid is lit by Godot's 2D lights, so the kid takes on each scene's light.

- **Lighting maps.** Each picture has a lighting map next to it, such as `head_n.png`. It's a normal map: its colors tell the lights which way each spot faces, as if the flat part were softly rounded. The maps are made automatically from each part's outline by `tools/naturalist_rig/` at the repo root, so nobody draws them.
  - In the Inspector, a picture's **Texture** is a CanvasTexture. It pairs the SVG (**Diffuse**) with its lighting map (**Normal Map**).
  - The eye and brow have no map. They're small and flat, so they take the light evenly.
- **The scene's light.** `test_room.tscn` has two lighting nodes. Each world will set its own, for example dimmer and bluer at dusk.
  - **Ambient** is a CanvasModulate. It tints and darkens everything, like light in the shade.
  - **KeyLight** is a DirectionalLight2D, the main light, coming from the upper left.
- **The lantern** is a real light: **LanternLight**, a PointLight2D on the Lantern bone. It lights the pack and anything nearby, and it swings with the lantern. Its **Energy** sets how bright it is.
- **On its own,** `player.tscn` has no scene light, so the editor shows the kid flat, with just the lantern's glow. Open `test_room.tscn` to see the kid lit.

## Animations

The **AnimationPlayer** holds the kid's animations, posed from the key pose sheet in `docs/references/`. `player.gd` plays them by name:

| Animation | When | What it does |
| --- | --- | --- |
| `idle` | standing still | Breathes, looks up for a moment and blinks. A 4-second loop. |
| `walk` | moving on the ground | Contact, down, passing and up on each leg, with fists and the streaming scarf. A 0.44-second loop. |
| `jump` | rising | From a stretched launch, reaching forward, to the apex with the knees tucked. Open hands. |
| `fall` | dropping | From the apex to legs reaching down for the landing. |
| `RESET` | in the editor | The rest pose. Godot puts it back before saving, so previewing an animation never saves a posed kid. |

- **To watch one,** open `player.tscn`, select **AnimationPlayer**, pick the animation in the **Animation** panel at the bottom, and press its Play button.
- **Every animation keys the same things,** so switching never leaves an arm raised or a fist showing:
  - the bones' **rotation**;
  - **Hips**' position, for the bob;
  - **Rig**'s scale, for breathing and the launch stretch;
  - which swap pictures are **visible**;
  - the near arm's **Z Index**, which puts it in front of the head while it reaches in a jump.
  
  When you add a key to one animation, add it to the others too. Don't key **Facing**; the script owns it.
- **Blending:** animations blend into each other over 0.1 s (**Playback Default Blend Time**). The AnimationPlayer's **Callback Mode › Discrete** is set to **Force Continuous**, so swap pictures switch with the animation that is playing instead of lagging behind.
- **The walk's steps are timed to Walk Speed 220,** so each planted boot keeps pace with the ground. If you change **Walk Speed** on the Player, the feet will slide unless the walk is retimed.
- **Rebuilding:** `tools/naturalist_rig/make_animations.py` writes these first-pass animations into a scene that has none. It refuses a scene that already has animations, so your edits are safe.

Later:
- Code will handle the scarf and lantern swing. The lantern already has its own bone.
- A short `land` crouch (on the pose sheet) needs a small change to `player.gd`, which only knows the four states above.
- More face expressions and hand shapes (palm up, pinch, happy eyes, brows) are in the source sheets, ready to add as swap pictures.
