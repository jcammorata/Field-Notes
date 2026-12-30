# Field Notes

A Godot 4 adventure where kids learn to think like scientists by figuring out the creatures of strange worlds.

## Getting started

1. Open Godot 4, choose **Import**, and select `project.godot` in this folder.
2. Press **Play**. You'll get a test room with a floor and a ledge, and the naturalist standing in it.
3. Controls: **A/D** or arrow keys to move, **Space** to jump, **E** to use (pick up, offer what's in hand, or act on the flower), **Q** to put what's in hand away, **1**–**3** to hold what's in the backpack's front pocket, **B** for the backpack (or click its button, top left), **J** for the journal. The touch controls are hidden in the test room for now; see **Touch controls** below.
   - If clicks do nothing in the running game, check the toolbar of Godot's **Game** tab: its first button, **Allow game input**, must be on. The two beside it (for selecting 2D or 3D nodes) send your clicks to the editor instead of the game.
   - **Judging the look on a Mac with a Retina screen plus a regular monitor:** run the game in its own window. Godot 4.7 draws a game shown inside the editor at the Retina screen's scale, then shrinks it for a regular monitor without smoothing (the embedded window's layer uses nearest-neighbor filtering), so edges stair-step there. It looks right on the Retina screen. Two editor settings, which change nothing in the project:
     1. In the **Game** workspace's toolbar, click the last of its three **⋮** buttons, at the far right (**Game Window Options**), and untick **Embed Game on Next Play**.
     2. Open **Editor Settings** (on a Mac it's in the **Godot** menu next to the Apple logo, or press ⌘ ,; elsewhere it's under **Editor**), then under **Run › Window Placement**, set **Rect** to **Force Maximized**. Otherwise the game's window opens at the project's 1280×720 in Godot's units, which is only 640×360 real pixels on the regular monitor.
4. Try the guess-and-test loop with the Bubble Toad: see **The guess-and-test loop** below.

## Folder layout

```
art/characters/naturalist/rig/     the naturalist's pictures (SVG), cut from the source art, and their
                                   lighting maps (*_n.png); the other PNGs there are no longer used
art/characters/naturalist/source/  source art made to docs/naturalist-art-spec.md; Godot skips this folder
art/characters/naturalist/parts/   the older parts-sheet art (no longer used)
art/ui/                            pictures for the touch controls, the backpack and journal buttons, and the app icon (placeholders)
art/items/                         item pictures (placeholders)
art/creatures/bubble_toad/         the Bubble Toad's stand-in pictures
items/                             the items: leaf, glowmoth, rope (ItemData resources)
scenes/player.tscn                 the naturalist (movement + rig)
scenes/test_room.tscn              the test room: ledges, the leaf, glowmoth, rope and Bubble Toad, the HUD,
                                   daytime lighting, and the touch controls (hidden for now); the cliff with the
                                   mural doorway, and the zipline
scenes/mural_door.tscn             a mural doorway: the way in from the treehouse, and the way home
scenes/zipline.tscn                the ancients' zipline from the high ledge down to the doorway's cliff
scenes/home.tscn                   home: the treehouse at the end of the trip (placeholder art)
scenes/creature.tscn               the base every creature inherits
scenes/creatures/bubble_toad.tscn  the Bubble Toad (stand-in art)
scenes/pickup.tscn                 an item lying in the world
scenes/hud.tscn                    the backpack button and the open pack, journal button, stamp and journal page
scenes/pack_pocket.tscn            one pocket of the backpack, or the hand
scenes/touch_controls.tscn         the on-screen stick, the Jump and Use buttons, and the hand bubble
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
scripts/mural_door.gd, zipline.gd  the doorway and the zipline
scripts/home/                      home's scripts: the ending, the mural, the pinned page, the beacon, play again
```

## The guess-and-test loop

The test room holds the phase 1 loop: the Bubble Toad's puzzle, the journal, and discovering the toad.

**Try it:** press **Play**.

0. The kid steps out of a glowing mural doorway on a cliff and hops down into the valley. The cliff is too high to climb back up, and the kid wonders how to get home. A snapped old line hangs from a post by the doorway.
1. Walk right with **A**/**D** (**Space** jumps). Walk past the leaf for now and hop onto the low ledge, where glowmoths circle a glowing flower.
2. The toad comes into view with a round **?** over it that ripples. Click it: the world dims, "New creature!" appears, and the toad's sign in the ancients' writing sketches itself in glowing light where the **?** was. The kid can't read it yet: the toad's name is what discovering it earns. The sign flies into the journal and becomes a pencil sketch at the top of the toad's page. Close the journal (**Esc**).
3. Click a glowmoth: its card pops out of it and flies into the journal button. Just seeing the moths doesn't add a card.
4. Press **E** beside the flower with empty hands: the kid walks up and slaps it. It flinches shut for a moment, and the moths swoop toward the kid's lantern, then go back. Clicking the flower does the same.
5. Go back for the leaf (**E** beside it) and offer it to the toad (**E** beside the toad): it sniffs, turns away, and a blue **Ruled out** stamp lands. The very first stamp opens the journal by itself, so kids learn where results go.
6. Stand beside the flower with the leaf in hand and press **E**: the leaf covers it, and the moths follow the lantern instead. Lead them to the toad: it catches one with its tongue (**Confirmed**), fills up and floats.
7. Jump on its back to bounce up to the high ledge and the rope. A post stands there with the other snapped end of the line. Press **E** by it with empty hands, and the kid thinks it needs mending.
8. Discover the toad: on its journal page, write a name for it and draw it. A badge fills in for each step (name, picture, food), and so does a pip under the toad's **?**. With all three, the **?** turns into **!**, and the page's stamp waits: press it, and the "Discovered" seal slams on. Then its name, "Bubble Toad", writes itself in beside the sign. Once what it eats is confirmed, the page's other guess cards fade and close.

9. Pick up the rope (**E**), then press **E** by the post: the rope arcs to it and a new line flies across the valley to the doorway's post and pulls taut. Press **E** there again: the kid grabs the handle and rides down over the toad and the flower, and lets go on the cliff.
10. Walk into the doorway: home. In the treehouse, the ancients' mural lights a thread from the toad's sign to the glowmoth's (what it eats). If the toad is discovered, its sign lights up, the beacon above warms a little, and the kid's own page (their drawing and name) is pinned up beside the mural. If not, open the journal and stamp it there, then close the journal to watch it light up. The round arrow button starts the valley over; the journal keeps everything the kid drew and wrote.

**To skip the arrival** while testing something else, select **MuralDoor** in the test room and turn off **Arrive** in the Inspector: the kid then starts where the Player is placed.

The kid thinks out loud now and then: a short line in a box above their head when the toad turns something down or eats, when a moth dips toward the lantern, when the flower closes, when the high ledge is out of reach, when the doorway's cliff is, and at the snapped and the mended line. Each thought shows once. To change what the kid thinks, select **HUD › ThoughtBox** in the test room and edit its **Lines** in the Inspector.

Wrong guesses bring hints, and never the answer: after 2 wrong offers, the toad licks its lips at its food whenever it's near; after 4, the journal adds a hint and its button glows until you open it.

The journal button at the top right, or **J**, opens the journal at any time; **J** or **Esc** closes it. Its tabs switch between the creature pages and five scratch pages for anything, and the arrows turn the pages. The game pauses while it's open.

To play again, press the round arrow at home, or stop and press **Play**.

**How it's built:**

- **Items** are resources in `items/`: each is an ItemData with a name and a picture. To add one, right-click `items/` in the FileSystem dock, choose **New Resource › ItemData**, and set **Display Name** and **Icon**.
- **Pickups:** `scenes/pickup.tscn` is an item lying in the world. Drag it into a scene and choose its **Item** in the Inspector; the picture shows in the editor too. **Size** sets how big it's drawn. It glows and bobs so kids notice it.
- **The backpack and the journal** (`scripts/backpack.gd`, `scripts/journal.gd`) are autoloads: scripts the whole game shares, listed in **Project Settings › Globals › Autoload**.
- **Use** goes through the kid's **Interactor**, an Area2D on the Player that marks the kid's reach. It picks up the nearest pickup, holds out the item in hand to the nearest creature, or uses whatever else is there. On the glow flower, the leaf covers it and anything else gets a slap; on the zipline, the rope mends it, and then the kid rides it. With nothing in hand, a creature just looks curious.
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
- **The journal** (`scripts/journal.gd`) gives a creature a page when the kid taps its "?" (the first time, its name is shown off) or tests an idea on it. The page asks the creature's questions, which come from its rule nodes (Eats asks "What does it eat?").
- **Stamps:** when a creature finishes reacting, it reports the result. The journal writes it down, once per idea, and the HUD shows the stamp, which then flies into the journal button. `scenes/hud.tscn` holds the backpack button and the open pack, the journal button, the stamp and the journal page. It's a CanvasLayer on layer 20 that keeps running while the game is paused.
- **The way home:**
  - **MuralDoor** (`scripts/mural_door.gd`) plays the arrival and, once the kid has left it, takes them home when they walk in. **Arrive** turns the arrival off; **Walk Out** is how far the kid walks before hopping down; **Rest Glow** is how bright it glows.
  - **Zipline** (`scripts/zipline.gd`) is mended by anything in its **Mends** list (the rope). Under **Ride Time**, **Sag** and **Swing** you can tune how long the ride takes, how far the line dips under the kid, and how much they swing. Its **Look** group holds the rope's color, width and how long the snapped ends hang. Move **LowPost** (and the zipline itself, by the high post) to change where it runs; a zipline only runs downhill.
  - **Home** (`scenes/home.tscn`): the **Mural**'s **Pictures** are its signs, in the order of its sign children, and **Links** says which are joined. The art there is placeholder.
- **Physics layers:** layer 1 is for solid things (the floor, the kid, creatures) and layer 2 for pickups, the glow flower and the zipline.

Not built yet: sounds, and saving the journal between plays.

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
    - the coat, pack, flap, hook and the scarf's wrap follow Torso;
    - the scarf's loose end (ScarfTail) flows by itself (see **The scarf** below);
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
- **Swap pictures** are extra pictures hidden at rest, which animations show in place of the usual one. They are the fists and open hands (GloveFrontFist, GloveFrontOpen, GloveBackFist, GloveBackOpen) and the closed eye (EyeClosed). ScarfTailStream, the old streaming scarf, is no longer shown, since the scarf now flows by itself. In the editor, click the eye icon next to one in the Scene dock to see it.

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
| `walk` | moving on the ground | Contact, down, passing and up on each leg, with fists. A 0.44-second loop. |
| `jump` | rising | From a stretched launch, reaching forward, to the apex with the knees tucked. Open hands. |
| `fall` | dropping | From the apex to legs reaching down for the landing. |
| `offer` | holding something out to a creature | The near arm reaches out with an open hand, the item resting on the palm. It holds until the creature has reacted. |
| `offer_accepted` | the creature ate it | Eyes closed happily, the empty hand still out. |
| `offer_rejected` | the creature refused it | The item pulled back to the chest, looked at. |
| `pick_up` | picking something up | A crouch, the near hand reaching down, then back up. The item reaches the hand at 0.25 s. |
| `stow` | putting what's in hand away, or swapping it for something from the pack | The near arm reaches back to the pack, then returns. |
| `slap` | Use on a glow flower with nothing that fits | A swat: the open near hand swings back behind the hip, then forward to chin height, landing at 0.2 s, and back. |
| `hang` | riding the zipline | Both arms up, fists on the handle, legs dangling. The zipline swings the body under the hands. |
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
- Code will handle the lantern swing. The lantern already has its own bone.
- A short `land` crouch (on the pose sheet) needs a small change to `player.gd`, which only knows the four states above.
- More face expressions and hand shapes (palm up, pinch, happy eyes, brows) are in the source sheets, ready to add as swap pictures.
- The swinging boot's toe dips about 3 pixels into the floor as it passes under the body. Lift it a little in the next walk pass.

## The scarf

The scarf's loose end flows by itself, so no animation keys it. **ScarfTail** has `scripts/scarf_ribbon.gd`:

- **How it works.** A chain of points hangs from the knot at the kid's neck and moves with simple rope physics. The tail picture is laid along the chain as a smooth ribbon, so it bends instead of swapping pictures.
  - The air the kid moves through pushes it back, so it streams behind while running.
  - A ripple runs down it while the kid moves, and a slow breeze sways it while they stand.
  - Springs at its joints keep the drawn curve, so at rest it hangs as drawn.
  - When the kid stops, it droops forward a little and settles behind them. When they turn, it swings around.
  - In a jump it trails down while rising and floats up behind while falling, but limits stop it from flipping over their head.
- **In the editor** it shows as drawn and only moves when the game runs.
- **Tuning:** select ScarfTail and open **Motion** in the Inspector:
  - **Wind**: how hard running pushes it back.
  - **Ripple** and **Ripple Speed**: the wave running down it while moving.
  - **Sway**: the breeze while standing.
  - **Damping**: how quickly a swing dies down.
  - **Carry**: how much it moves with the kid rather than being dragged. Higher softens the whip on starts, stops and landings.
  - **Stiffness**: how firmly it keeps the drawn curve.
  - **Most Behind** and **Most In Front**: how far it can float up or swing out, in degrees.
  - **Stretch** (above Motion) makes it longer than drawn; 1 is as drawn.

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
├── UseButton     holds the use action
└── HandBubble    shows what's in hand (hand_bubble.gd)
    ├── Hand      a PackPocket showing the hand, or a stitched empty ring
    ├── Peeks     the front pocket's 3 things, small, peeking over the bubble's top
    └── Fan       the front pocket's 3 pockets, grown out of the peeks when the fan opens
```

- **They press the same input actions as the keyboard,** so nothing else in the game needs to know about touch.
- **The stick floats.** It waits, faint, in the lower left. A thumb landing anywhere in **StickArea** brings the stick under it, and the stick follows a thumb that slides past its edge. The rest of the screen stays free for tapping the world.
- **The stick is analog.** A small push walks slowly and a bigger push walks at full speed, and the walk animation slows to match. Select **StickArea** to tune it in the Inspector:
  - **Reach:** how far the knob moves, in pixels;
  - **Dead Zone:** the part of the reach that does nothing;
  - **Slowest:** the walking speed just past the dead zone, as a part of full speed;
  - **Full Speed At:** the part of the reach that gives full speed.
- **The hand bubble** sits above and between Use and Jump. With an empty hand it shows a stitched empty ring, not a hand, so it never looks like Use. The front pocket's three things peek over its top, and tapping one holds it. A tap on the bubble puts what's in hand away (like **Q**). A swipe up, or resting a finger on it, grows the peeks into a fan: slide to one of the three and let go to hold it (like **1**–**3**). After a rest the fan stays open for a tap, and with an empty hand a tap opens it. To move the fan's pockets, drag **Pocket1** to **Pocket3** under **Fan**, and the peeks under **Peeks**; each fan pocket grows out of its peek. **Swipe Distance** and **Hold Time** on **HandBubble** tune the gestures.
- **The buttons are round.** **Extra Reach** counts touches up to that many pixels outside the picture, for small fingers. **Action** is the input action a button holds. A quick tap on Jump gives a small hop, and holding it gives the full jump.
- **Placing them:** the buttons are anchored to the bottom-right corner and the stick area to the bottom-left, so they hug the screen's edges on any phone or tablet. Drag them in the 2D view to move them. On an iPhone, keep them about 110 pixels from the left and right edges and 40 from the bottom, clear of the rounded corners and the camera cutout.
- **Screen shapes:** the project's stretch aspect is **expand** (**Project Settings › Display › Window › Stretch › Aspect**), so wider phones see more of the world instead of black bars.
- **On the computer,** a mouse click counts as a touch (**Project Settings › Input Devices › Pointing › Emulate Touch From Mouse**). The mouse is only one finger, so trying the stick and Jump together needs a phone.
- **Pictures:** the pictures in `art/ui/` are placeholders. They're drawn at twice their on-screen size so they stay sharp on phones. The stick's **Base** and **Knob** use **Scale** 0.34, and each button fits its picture to its size. Sizes suit a phone: about 1 cm per button, with extra touch room around each (**Extra Reach**). To use your own art, set each one's **Texture**. On screens that show them smaller than the picture (most computer screens), they stay smooth because of two settings. In the Import dock, **Mipmaps › Generate** is on. On **StickArea**, the buttons and **HandBubble**, **Texture › Filter** is **Linear Mipmap**. Keep both when you swap in new art.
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
