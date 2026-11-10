# Field Notes

A Godot 4 adventure where kids learn to think like scientists by figuring out the creatures of strange worlds.

## Getting started

1. Open Godot 4, choose **Import**, and select `project.godot` in this folder.
2. Press **Play**. You'll get a test room with a floor and a ledge, and the naturalist standing in it.
3. Controls: **A/D** or arrow keys to move, **Space** to jump, **E** to use (pick up, or offer what's in hand), **J** for the journal. The touch controls are hidden in the test room for now; see **Touch controls** below.
   - If clicks do nothing in the running game, check the toolbar of Godot's **Game** tab: its first button, **Allow game input**, must be on. The two beside it (for selecting 2D or 3D nodes) send your clicks to the editor instead of the game.
4. Try the guess-and-test loop with the Bubble Toad: see **The guess-and-test loop** below.

## Folder layout

```
art/characters/naturalist/rig/     the naturalist's pictures (SVG), cut from the source art, and their
                                   lighting maps (*_n.png); the other PNGs there are no longer used
art/characters/naturalist/source/  source art made to docs/naturalist-art-spec.md; Godot skips this folder
art/characters/naturalist/parts/   the older parts-sheet art (no longer used)
art/ui/                            pictures for the touch controls and the journal button, and the app icon (placeholders)
art/items/                         item pictures (placeholders)
art/creatures/bubble_toad/         the Bubble Toad's stand-in pictures
items/                             the items: leaf, glowmoth, rope (ItemData resources)
scenes/player.tscn                 the naturalist (movement + rig)
scenes/test_room.tscn              the test room: ledges, the leaf, glowmoth, rope and Bubble Toad, the HUD,
                                   daytime lighting, and the touch controls (hidden for now)
scenes/creature.tscn               the base every creature inherits
scenes/creatures/bubble_toad.tscn  the Bubble Toad (stand-in art)
scenes/pickup.tscn                 an item lying in the world
scenes/hud.tscn                    the backpack bar, journal button, stamp and journal page
scenes/touch_controls.tscn         the on-screen stick and the Jump and Use buttons
scripts/player.gd                  movement, animation switching and actions such as offering
scripts/joint_helper.gd            keeps knees and elbows round when they bend (on the helper bones)
scripts/input_setup.gd             input actions, registered in code
scripts/touch_stick.gd             the floating stick
scripts/touch_button.gd            a round on-screen button that holds an input action
scripts/backpack.gd, journal.gd    what the kid carries; what the kid has tested (autoloads)
scripts/interactor.gd              Use: picks up or offers
scripts/creature.gd, rules/        a creature's reactions, and its rule nodes (Eats, Bouncy)
scripts/pickup.gd, item_data.gd    an item in the world; what an item is
scripts/hud/                       the HUD's scripts
```

## The guess-and-test loop

The test room holds the phase 1 loop: find things, offer them to a creature, and see what the journal stamps.

**Try it:** press **Play**.

1. Walk to the glowmoth and the leaf and press **E** (Use) beside each. The kid bends down and the item flies into their hand.
   - Picking up a second item puts the first one away: it arcs into the pack with a sparkle, and the flap bounces.
   - The backpack bar at the top left shows everything carried, with a ring around the item in hand.
   - Click another item in the bar and the kid reaches back to the pack to swap.
2. Cross the ledge to the Bubble Toad and click its **?** (or press **J**). The journal opens on its page, which asks "What does it eat?".
3. Press **E** to hold out what's in hand.
   - **A leaf:** the toad sniffs, sneezes and turns away, and the kid takes the leaf back to look at it. A blue **Ruled out** stamp lands, then flies into the journal button, which bounces and shows a dot.
   - **A glowmoth:** the toad eats it and the kid beams. An orange **Confirmed** stamp lands, and the "?" over the toad goes away.
   - The very first stamp opens the journal by itself, unless you've already opened it, so kids learn where results go.
4. Wrong guesses bring hints, and never the answer.
   - After 2 wrong offers, the toad flicks its tongue at its food whenever it's near, lying in the world or in the kid's hand.
   - After 4, the journal adds a hint and its button glows until you open it.
5. Fed, the toad is content: jump on its back and it launches you to the high ledge, where there's a rope.

The journal button at the top right, or **J**, opens the journal at any time; **J** or **Esc** closes it. The page lists each creature's question, its hint once it appears, and every idea with its stamp, with ruled-out ideas crossed out. The game pauses while it's open.

To play again, stop and press **Play**.

**How it's built:**

- **Items** are resources in `items/`: each is an ItemData with a name and a picture. To add one, right-click `items/` in the FileSystem dock, choose **New Resource › ItemData**, and set **Display Name** and **Icon**.
- **Pickups:** `scenes/pickup.tscn` is an item lying in the world. Drag it into a scene and choose its **Item** in the Inspector; the picture shows in the editor too. **Size** sets how big it's drawn. It glows and bobs so kids notice it.
- **The backpack and the journal** (`scripts/backpack.gd`, `scripts/journal.gd`) are autoloads: scripts the whole game shares, listed in **Project Settings › Globals › Autoload**.
- **Use** goes through the kid's **Interactor**, an Area2D on the Player that marks the kid's reach. It picks up the nearest pickup, or holds out the item in hand to the nearest creature. With nothing in hand, the creature just looks curious.
- **The kid's hand:** **HeldItem**, a picture on the hand bone (`scripts/held_item.gd`), shows the item in hand and runs its trips in and out of the pack.
  - Things fly to **PackOpening**, a marker on the Torso bone, and land with a sparkle (`scenes/sparkle.tscn`) and a bounce of the **Flap**.
  - The poses are the kid's `pick_up` and `stow` animations.
- **Creatures** all start from `scenes/creature.tscn`. Each species is an inherited scene in `scenes/creatures/`: it keeps the base's parts and adds its own pictures (under **Facing › Visual**), animations and rule nodes. To start a new species, choose **Scene › New Inherited Scene** and pick `creature.tscn`.
  - **Rule nodes** (`scripts/rules/`) say how a creature behaves. **Eats** lists its foods; the toad's is the glowmoth, and you can change it in the Inspector. **Bouncy** launches a kid who lands on the creature once it's content.
  - **Reactions** are animations with set names: `idle`, `refuse`, `eat`, `curious`, `tell`, `squish` and `bounce`. Any a creature lacks are skipped.
  - **Hints:** each creature's Inspector has a **Hints** group.
    - **Misses** counts its wrong offers.
    - While hungry, it turns to look at its food within **Tell Range**, every **Tell Every** seconds.
    - From 2 misses it also plays `tell` (the toad's tongue flick) and notices food twice as far away.
    - From 4 misses the journal shows its **Journal Hint**.
  - In the Inspector, **Mood** starts as hungry, and eating makes it content. **Offer Distance** is how far back the kid stands to offer, so the item lands at the creature's mouth.
  - The Bubble Toad's pictures are stand-ins until its real art exists.
- **The journal** (`scripts/journal.gd`) gives a creature a page when the kid taps its "?" or tests an idea on it. The page asks the creature's questions, which come from its rule nodes (Eats asks "What does it eat?").
- **Stamps:** when a creature finishes reacting, it reports the result. The journal writes it down, once per idea, and the HUD shows the stamp, which then flies into the journal button. `scenes/hud.tscn` holds the backpack bar, the journal button, the stamp and the journal page. It's a CanvasLayer on layer 20 that keeps running while the game is paused.
- **Physics layers:** layer 1 is for solid things (the floor, the kid, creatures) and layer 2 for pickups.

Not built yet: the toad's real art, sounds, saving the journal between plays, and the journal's sketching and naming.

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
| `offer` | holding something out to a creature | The near arm reaches out with an open hand, the item resting on the palm. It holds until the creature has reacted. |
| `offer_accepted` | the creature ate it | Eyes closed happily, the empty hand still out. |
| `offer_rejected` | the creature refused it | The item pulled back to the chest, looked at. |
| `pick_up` | picking something up | A crouch, the near hand reaching down, then back up. The item reaches the hand at 0.25 s. |
| `stow` | swapping items from the bar | The near arm reaches back to the pack, then returns. |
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
- **The walk keeps the boots planted at any speed.** It was made for 220 pixels per second, and `player.gd` plays it faster or slower to match the kid. A light push on the stick slows the steps down, and so does a lower **Walk Speed** on the Player.
- **Rebuilding:** `tools/naturalist_rig/make_animations.py` writes these first-pass animations into a scene that has none. It refuses a scene that already has animations, so your edits are safe.

Later:
- Code will handle the scarf and lantern swing. The lantern already has its own bone.
- A short `land` crouch (on the pose sheet) needs a small change to `player.gd`, which only knows the four states above.
- More face expressions and hand shapes (palm up, pinch, happy eyes, brows) are in the source sheets, ready to add as swap pictures.
- The swinging boot's toe dips about 3 pixels into the floor as it passes under the body. Lift it a little in the next walk pass.

## Touch controls

`scenes/touch_controls.tscn` puts the controls on screen. It's a **CanvasLayer**: a layer drawn on top of the world that doesn't move with the camera, so the controls stay put while the kid walks. The test room has one. Each world scene needs one too: drag `touch_controls.tscn` from the FileSystem dock onto the scene's root node.

**Hidden for now:** in the test room, **TouchControls** has its eye icon turned off in the Scene dock. Click the eye to bring the controls back.

```
TouchControls     CanvasLayer, layer 10, above the world
├── StickArea     where a thumb can start the stick: the lower left (touch_stick.gd)
│   └── Stick     where the stick waits; drag it to change its resting spot
│       ├── Base
│       └── Knob
├── JumpButton    holds the jump action while pressed (touch_button.gd)
└── UseButton     holds the use action
```

- **They press the same input actions as the keyboard,** so nothing else in the game needs to know about touch.
- **The stick floats.** It waits, faint, in the lower left. A thumb landing anywhere in **StickArea** brings the stick under it, and the stick follows a thumb that slides past its edge. The rest of the screen stays free for tapping the world.
- **The stick is analog.** A small push walks slowly and a bigger push walks at full speed, and the walk animation slows to match. Select **StickArea** to tune it in the Inspector:
  - **Reach:** how far the knob moves, in pixels;
  - **Dead Zone:** the part of the reach that does nothing;
  - **Slowest:** the walking speed just past the dead zone, as a part of full speed;
  - **Full Speed At:** the part of the reach that gives full speed.
- **The buttons are round.** **Extra Reach** counts touches up to that many pixels outside the picture, for small fingers. **Action** is the input action a button holds. A quick tap on Jump gives a small hop, and holding it gives the full jump.
- **Placing them:** the buttons are anchored to the bottom-right corner and the stick area to the bottom-left, so they hug the screen's edges on any phone or tablet. Drag them in the 2D view to move them. On an iPhone, keep them about 110 pixels from the left and right edges and 40 from the bottom, clear of the rounded corners and the camera cutout.
- **Screen shapes:** the project's stretch aspect is **expand** (**Project Settings › Display › Window › Stretch › Aspect**), so wider phones see more of the world instead of black bars.
- **On the computer,** a mouse click counts as a touch (**Project Settings › Input Devices › Pointing › Emulate Touch From Mouse**). The mouse is only one finger, so trying the stick and Jump together needs a phone.
- **Pictures:** the pictures in `art/ui/` are placeholders. They're drawn at twice their on-screen size so they stay sharp on phones. The stick's **Base** and **Knob** use **Scale** 0.5, and each button fits its picture to its size. To use your own art, set each one's **Texture**.
- **Menus later:** the controls take touches the way other UI does, from the top layer down, so a menu on a higher layer gets touches first. Hide **TouchControls** while a full-screen menu or the journal is open.

## Testing on iPhone

Godot makes an Xcode project, and Xcode puts it on your phone. Your Apple ID needs to be signed in to Xcode (**Xcode › Settings › Accounts**); a free account works.

1. **Make the iOS export preset (once).** In Godot, choose **Project › Export…**, then **Add… › iOS**, and set:
   - **App Store Team ID:** your Apple team's 10-character ID. If you don't know it, type `ABCDE12345` for now; you'll pick your team in Xcode in step 3.
   - **Bundle Identifier:** a name that's yours, written like a reversed web address, such as `com.yourname.fieldnotes`.
   - **Export Project Only:** on.
   - **Icons › Icon 1024 X 1024:** `res://art/ui/app_icon.png`, a placeholder icon.
   - If the dialog says the platform needs **ETC2/ASTC** texture compression, click **Fix Import**. Every iPhone and Android build needs this project setting. If there's no button, turn on **Project Settings › Rendering › Textures › VRAM Compression › Import ETC2 ASTC** instead (switch on **Advanced Settings** at the top right of Project Settings to see it).
2. **Export.** Click **Export Project…**, choose a folder outside the game folder (for example `Documents/FieldNotes-iOS`), name the file `FieldNotes.ipa`, leave **Export With Debug** on, and save. Godot writes `FieldNotes.xcodeproj` into that folder.
3. **Sign it in Xcode.** Open `FieldNotes.xcodeproj`. Click **FieldNotes** at the top of the left sidebar, choose the **FieldNotes** target, and open **Signing & Capabilities**. Keep **Automatically manage signing** on and pick your team.
4. **Run it.** Connect the iPhone with a cable, unlock it and tap **Trust**. Choose the iPhone in the device menu at the top of the Xcode window, then press **Run** (▶). The first build takes a few minutes.
   - The first time, the iPhone needs **Developer Mode**: open **Settings › Privacy & Security › Developer Mode**, turn it on, and restart the phone when it asks.
   - If the phone says the developer isn't trusted, open **Settings › General › VPN & Device Management**, tap your Apple ID, and tap **Trust**.
   - With a free Apple account, the app stops opening after 7 days. Run it from Xcode again to renew it.
5. **After a change,** export again into the same folder and press **Run** in Xcode. Exporting rebuilds the Xcode project, so with the stand-in team ID you'll need to pick your team again (step 3). With your real team ID in the preset, you won't.
