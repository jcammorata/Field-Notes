# Bubble Toad art spec

The Bubble Toad goes through the [creature art pipeline](../creature-art-pipeline.md). This page holds everything specific to it: its design, the images to make, and their prompts.

## Progress

- [x] Step 1: design concepts and the GDD entry
- [x] Step 2: concept pack
- [x] Step 3: parts plan (you chose option B: moving pupils and separate ear flaps)
- [x] Step 4: parts (sheet P1 for the body and legs, and edit E1, the head without ear flaps)
- [ ] Step 5: build (in progress). The parts are cut, fitted and rigged in `scenes/creatures/bubble_toad_rig.tscn` by `tools/creature_rig/`, the membrane is drawn by the game, and the rig has replaced the stand-in in `bubble_toad.tscn` with first-pass animations for every reaction. Its tongue catches the moth from the kid's hand, its pupils move to watch things, its ear flaps flop as it moves, and it casts a shadow on the ground while it floats. Next: your review.
- [ ] Step 6: review

## The design

A grumpy, heavy-lidded orange toad with floppy skin flaps, one buck tooth and a spotted haunch, with a thin, see-through membrane on its back.

- **Hungry,** its membrane hangs deflated over its back in soft folds. A kid who lands on it gets a squish.
- **Fed a glowmoth,** it snatches the moth from the kid's hand with its tongue, gulps and smiles. Its membrane inflates into a big, shimmering bubble, and it floats a little off the ground with its legs dangling. Landing on it then bounces the kid high.
- **View:** the body is in side view facing right. The head is turned three-quarters toward the viewer, so both eyes show.

The images are in `docs/references/bubble-toad/`. The master:
- `bubble-toad-model-sheet.png`: **the approved model sheet**, in the game's style. Its left toad is hungry, with the membrane deflated, and its right toad is fed and floating. Every later image is made from it, and the parts are fitted to it.

The painted design concepts it was made from:
- `bubble-toad-sheet-deflated.png`: hungry and grumpy, membrane deflated. Its bottom row shows it resting and squished; ignore the hop.
- `bubble-toad-inflated.png`: fed and floating, bubble inflated, with a smug smile.
- `bubble-toad-deflated.png`: a closer painting of the same deflated toad, without the title and extra poses. It's the deflated reference to attach to prompts.
- `bubble-toad-sheet-inflated.png`: the first sheet, inflated. Its bottom row shows resting, squished and hopping.

## Size in the game

Sizes are measured in **L**, the body length from the back of the haunch to the tip of the far ear flap. **L is about 210 px** in the game, a little longer than the kid is tall:

| What | In the game |
| --- | --- |
| Deflated, from the ground to the top of the membrane | About 84 px, half the kid's height |
| The inflated bubble | About 200 px wide and 118 px tall |
| Floating | Feet about 13 px off the ground, bobbing |
| Inflated and floating, from the ground to the bubble's top | About 160 px |

The kid is about 165 px tall and jumps about 120 px, so the floating bubble's top is out of reach from the ground. The kid bounces by hopping onto the toad's back (the top of its body is about 74 px up), where the kid's body reaches the bounce area at the top of the bubble.

You chose this size on 2026-11-11. It's 1.68 times the first plan (L about 125 px, which kept the floating bubble's top under 100 px so the kid could hop onto it). For now the 1.68 is set on the test room's toad in the editor; it moves into the rig at review, along with any nudges.

## Step 2: concept pack

Each image after the model sheet is made with the model sheet attached. The prompts are at the end of this page. Save each finished image under the file name in the table, in `docs/references/bubble-toad/` unless the table says otherwise. Anything I cut parts from goes in `field-notes-starter/art/creatures/bubble_toad/source/`, which Godot skips.

| # | Image | Shows | File | Status |
| --- | --- | --- | --- | --- |
| C1 | Model sheet | Two full-body poses at one scale: deflated and resting with a grumpy face; inflated and floating with a smug smile and its legs hanging | `bubble-toad-model-sheet.png` | Done |
| C2 | Expression sheet | Ten heads: grumpy, blink, startled, sniffing, snooty, curious, eager, tongue out, gulp, content | `source/bubble-toad-expressions.png` | Done. It's also where the head, face swaps and tongue come from, so it lives in `source/`. |
| C3 | Key poses: eating | Eager, tongue out with the moth, tongue back, gulp, content | `bubble-toad-poses-eating.png` | Done |
| C4 | Key poses: no thanks | Curious, sniffing the leaf, recoiling, turning away | `bubble-toad-poses-no-thanks.png` | Done |
| C5 | Key poses: bubble | Inflating in four steps up to floating; something landing on the bubble (squashed, then springing back); something landing on the deflated toad | `bubble-toad-poses-bubble.png` | Done. Its overshoot (pose 3) is much taller than "a little"; the game will use a milder one. |

The concept pack is complete, and so is the art for the parts: the expression sheet, P1 and E1 (see the parts plan below).

How they map onto the toad's reactions:

| Reaction | When | Poses | Expressions |
| --- | --- | --- | --- |
| `idle` | Hungry: breathing, a slow blink, the membrane swaying | C1, left | grumpy, blink |
| Content idle | Fed: floating and bobbing, legs dangling, the bubble wobbling | C1, right | content, blink |
| `curious` | The kid presses Use with nothing in hand: it looks up at the kid | C4 1 | curious |
| `notice` | A glowmoth comes into sight while it's hungry: it turns to it, its eyes pop wide and its head comes up for a beat, then it settles back to grumpy, still watching | C3 1 (the eyes) | eager eyes with the grumpy mouth |
| `tell` | A hint after two wrong offers: eyes on the moth, a lick | C3 1 | eager |
| `refuse` | Offered a leaf: sniff, recoil, turn away | C4 2–4 | sniffing, snooty |
| `eat` | Offered a moth: the tongue catch, gulp and smile | C3 1–5 | tongue out, gulp, content |
| Inflate | Right after eating: fills up and lifts off | C5 1–4 | content |
| `squish` | Landed on while hungry | C5 7 | startled |
| `bounce` | Landed on while inflated: the whole toad bumps down under the kid as the bubble squashes flat, then springs back up, the bubble tall, and settles | C5 5–6 | startled, content |

The content idle and the inflate are named `idle_content` and `inflate`. `creature.gd` plays `idle_content` instead of `idle` once the toad has been fed, and `inflate` right after its first meal.

## Palette

Sampled from the deflated and inflated concepts. Values marked \* are suggested, because the concepts don't show them.

| Material | Shadow | Base | Highlight |
| --- | --- | --- | --- |
| Skin (head, body, front legs, feet) | `#b5733d` | `#e0924d` | `#f2aa5f` |
| Haunch | `#a55c37` | `#c86a3e` | `#da8248` |
| Spots (haunch, head, back) | | `#eeac63` | |
| Freckles (cheeks) | | `#a88f50`\* | |
| Lids and lips | `#a65a37` | `#d98455` | `#e6965e` |
| Eye | `#8f7337` | `#bc9a48` | pupil `#211a15`, glint `#fbf3dc`\* |
| Tooth | `#e4bb77` | `#f8d38a` | |
| Tongue\* | `#c4616f` | `#e88a96` | `#f4b4b8` |
| Inside of the mouth\* | `#5c2a28` | | |
| Membrane part\* (the game recolors it) | `#a8c896` | `#d2e6b8` | `#f4f8e6`, with glints `#f2c4cc` and `#f6d6a8` |
| Outline | `#211a15` | | |

The model sheet uses this palette almost exactly. Where the membrane lies over the back, it also uses two khaki tones, `#d7cf9b` and `#baba8f`: that's the back showing through the film.

The game draws the inflated bubble's colors itself. From the inflated concept: mint `#a8eda8`, lime `#dff79d`, a gold rim `#fcd182`, pink glints `#f2c0c8`, and white highlights.

## Proportions

Measured from the model sheet, on its left (deflated) toad except for the bubble. Values marked ~ are measured by eye and accurate to about ±0.02 L.

| Measure | Size |
| --- | --- |
| Deflated height, ground to the top of the membrane | 0.40 L (~0.38 L to the top of the head) |
| Head, from the back of the near ear flap to the tip of the far one | ~0.56 L wide, ~0.30 L tall |
| Haunch | ~0.32 L long, ~0.25 L tall |
| Hind foot | ~0.29 L long |
| Front hand | ~0.16 L wide |
| Near eyeball | ~0.11 L wide |
| Mouth | ~0.23 L wide |
| Deflated membrane | ~0.79 L long, from the haunch to behind the head |
| Inflated bubble (right toad) | 0.94 L wide, 0.56 L tall |
| Floating, from the feet to the bubble's top | 0.71 L |

The two toads are drawn within 3% of the same scale. Where they differ in small details, such as the spots on the haunch, the parts follow the left toad, since that's the default state.

## Parts plan

The expression sheet turned out better than planned. All ten heads are identical, pixel for pixel, except around the eyes and the mouth. So the head, the face swaps and the tongue can all be cut straight from it, and the planned head and face sheets aren't needed. You chose option B on top of that: pupils that move, and ear flaps that flop freely. That adds one edit of the head, E1, to sheet P1.

**Cut from the expression sheet** (`source/bubble-toad-expressions.png`, no new art):

| Part | From | Notes |
| --- | --- | --- |
| Head | E1, an edit of expression 1 | The base head with its ear flaps removed and the skin under them finished. You make it from `source/bubble-toad-head-1.png`, which is expression 1 cropped on its own. |
| Ear flaps | Expression 1 | Cut where E1 removed them, so they fit the edited head exactly, each with its whole outline, soft edge included, so none of it stays on the head when the flap lifts. The far flap sits behind the head and the near flap in front of it. Each flops on its own bone (see Ear flaps under the rig plan). |
| Pupils | Every open-eyed expression | Done differently from planned, with no clipping. Each open-eyed swap (grumpy, startled, sniffing, curious, eager, tongue out, content) has a hole where its eyeballs show. Its drawn pupils are fitted with circles and redrawn as round pictures of their own, and the part of a drawn pupil outside the hole (over a lid or its outline) is painted out. Behind each swap, and hidden with it, sit an eyeball fill and the two pupils. So a pupil shows only through the eyeball and slides under the lids and outlines wherever it moves. Heavy-lidded faces keep their pupils hanging under the lid, as drawn; wide-open faces start theirs in the middle of the eye, since the game aims them. |
| Eye swaps | All ten expressions | Both eyes and their lids as one region, cut along the flat skin around them so they line up exactly with the head. Duplicates are dropped. |
| Mouth swaps | All ten expressions | The lips, mouth and tooth as one region, cut the same way |
| Tongue | Expression 8 | Straight and even, with a round tip. The game stretches it, and its root stays in the open mouth. |

The expression sheet stays a PNG instead of being traced to SVG, for two reasons:
- Tracing could shift the ten heads slightly apart, and the swaps rely on them lining up.
- Each head is about 1,025 px wide, roughly nine times the size it's drawn on a phone, so it stays sharp in the game.

**Taken from the model sheet:** the deflated membrane's shape and folds, as the guide for the game-drawn bubble. The bubble look test will confirm this.

**Made for the parts:**
- **E1, the head without ear flaps: done.** It's in `source/` as `bubble-toad-head-1-no-flaps.png`, a PNG like the expression sheet. Outside the two flaps it's identical to head 1, pixel for pixel, so the flaps cut from head 1 fit it exactly. Under the big flap, the forehead and the side of the head are finished in flat skin with a highlight, the near eye's lid has its own outline, and both of the head's outlines close in smooth curves.
- **Sheet P1, body and legs: done.** It's in `source/` as `bubble-toad-parts-body-legs.svg`, with its eight pieces in named groups, plus a PNG render. Godot draws the SVG correctly. In a rough paste-up at the model sheet's scale, with head 1, it reads as the model sheet's toad. Two small fitting notes: the front hands come out about 15% larger than on the model sheet, and the body's back sits a little low. Both get adjusted when fitting, and the bubble will follow the body's real back.

Their prompts are at the end of this page.

| # | Part | Notes |
| --- | --- | --- |
| 1 | Body | The torso without head, legs or membrane. Finish its whole back, since the membrane over it is see-through. Also finish the front end that the head covers, so the head can turn. Skin rolls along the belly. |
| 2 | Haunch | The hind leg's big spotted thigh on its own: an egg shape |
| 3 | Hind shin | Straight, with round ends |
| 4 | Hind foot | Long and flat, toes pointing forward, seen from the side |
| 5 | Front upper leg | Short and straight, with round ends |
| 6 | Front forearm | Straight, with round ends |
| 7 | Front hand, flat | Resting on the ground, four fat fingers spread, seen from the side |
| 8 | Front hand, hanging | Relaxed, fingers pointing down, for floating |

One of each leg serves both sides.

## What the game draws

- **The bubble.** One shape that goes from the draped membrane to the full bubble. Its two outlines are traced from the model sheet: draped on the left toad, full on the right one. Animations key two values on the rig's `Bubble` node: `inflate` (0 draped, 1 full) and `stretch` (below 1 it squashes flat and wide, above 1 it stretches tall and narrow). Its script, `scripts/bubble.gd`, makes it wobble and moves it in the draw order, over the haunch while draped and behind it once full. Its shader, `shaders/bubble.gdshader`, draws the film at the model sheet's opacity (about 72%, which turns the back khaki underneath), with a pale rim, the house outline, white and pink glints, folds while draped, and colours that shift slowly near the edge. It keeps the dark outline because the approved model sheet has one; setting the outline width to 0 removes it. Every colour and width can be changed in the Inspector.
- **The shadow** under the floating toad: a soft dark oval on the ground, the toad's `Shadow` node (a Sprite2D with a radial gradient and `scripts/ground_shadow.gd`). It stays on the ground and shows only once the toad is up: none while it sits, since the kid has no shadow either, then it fades in as the toad rises and gets a little smaller and fainter the higher it floats. Its size, place and darkness (the opacity of its Modulate) are set in the Inspector, and the editor shows it at full strength so you can tune it.
- **The tongue.** It's drawn from its picture by `scripts/tongue.gd`, so it can stretch and bend. From its root in the mouth to where it leaves the head, it lies exactly as drawn, which covers the open mouth where the drawing's tongue was taken out. From there it curves out toward its target: its middle stretches and thins a little, and the round tip keeps its size. The `eat` animation keys how far out it is (`reach`, 0 to 1) and when it shows. Code aims it: the food stays in the kid's hand until the tip gets there, then rides the tip back into the mouth, shrinking. The toad's `offer_distance` (200 px) makes the kid step back to arm's length first, because a moth held right over the toad's face makes the tongue hook back on itself.

## Rig plan (draft)

- **Bones:** Body (the root), Head, the two ear flaps, the two pupils, three bones for each of the four legs, the Tongue and the Bubble.
- **Layers, back to front:** the far legs, the body, the near hind leg (the shin, the haunch, the foot, the haunch's inside without its outline, then the foot drawn whole from its toes back to the little dip on its top and without its outline past that: the foot lies over the haunch with its outline running from the toes to the dip, and its heel runs into the haunch, resting or dangling, as in the concepts), the bubble, the far ear flap, the near forearm (drawn on the head on the expression sheet: the band between the cheek's crease and the bottom of the head, with the rounded lobe behind it as the shoulder; the tools cut it out of the head so it can swing down from the crease's bend when the toad floats, swapping to a version 1.5 times as thick, with the hanging hand joined to its end and no line across the wrist; at rest it fills its hole in the head), the head, the eye swap with its pupils, the mouth swap, the tongue, the near ear flap, and the resting near hand, in front of the chin as on the model sheet, with no outline across its top so it runs into the chin and chest.
- **Draw order of the membrane:** on the model sheet, the deflated membrane drapes over the haunch, but the inflated bubble sits behind it. The inflate animation switches the order, the way the kid's near arm switches in the air.
- **Swaps:** the eyes and mouths from the expression sheet, and the hanging hand.
- **Pupils:** code points them at what the toad watches: whatever the kid is holding out to it, else the glowmoth when it's near, else the kid (`scripts/gaze.gd`, picked by `creature.gd`). That shows the journal's hint, "It keeps watching anything that glows," in play. They move up only half as far as down, so heavy lids don't hide them from a kid watching for the tell.
- **Ear flaps:** code swings them like weights on springs (`scripts/flop.gd`, the toad's `Flop` node) around whatever pose the animation gives them. They lag when the toad jerks or turns its head, swing when it squishes or bounces, then settle. Each flap's root stays anchored on the head (you asked for that on 2026-11-11), and the flap bends out from it, so its tip swings the most. Each is skinned to both the head and its own bone: by its root it stays with the head, and farther out it swings with its bone. The near flap's root is its inner edge, the outline running from the V where it meets the top of the head down to the curl on the eyelid. The far flap's root is the long edge it hangs from. Turned stiffly instead, the far flap pushed a tab of skin out past the cheek, and the near flap's root slid over the brow. In the Inspector, `bounce` sets how fast they swing, `settle` how quickly they stop, `swing` and `twist` how strongly the head's moving and turning sets them going, and `most` the farthest they go (28°).
- **Lighting maps:** for every part. The eye and mouth swaps use the matching piece of the head's lighting map, so no seams show around them.

## Prompts

Every prompt is written out in full, in the detailed form that worked best with your tool for the kid's parts. C1 was made from the painted concepts. Every image after it, except the E1 edit, attaches only the model sheet, `docs/references/bubble-toad/bubble-toad-model-sheet.png`, as image 1. If one image can't keep all its poses or heads consistent, split it in two.

The key pose sheets ask for two to four poses per row, since a long, low toad in one long row comes out small. They also ask that the head never turns to a new angle: in the rig it's one picture, which can tip, but not turn.

**C1, model sheet.** Attach these three images, in this order:
1. `docs/references/bubble-toad/bubble-toad-deflated.png`
2. `docs/references/bubble-toad/bubble-toad-inflated.png`
3. `docs/references/naturalist-style-reference.png`

```text
Use case: style conversion / character model sheet. Production reference art for the same game's 2D side-view cutout rigs.

Image 1 (the hungry, deflated toad) and image 2 (the fed, floating toad) are the exact design to reproduce: one creature, the Bubble Toad. Treat them as the source, not loose inspiration. Image 3 is ONLY a style example from the same game: match its drawing style, but do NOT copy its character, clothing or colors.

Redraw the toad in image 3's style: clean 2D cartoon line art with smooth dark brown #211a15 outlines of even weight, and flat cel shading in large hard-edged color regions (a base, one shadow and one highlight tone per material), lit from the upper left. No painterly brushwork, texture, grain, blur, glow, gradients or soft edges. Change only the drawing style, never the design: keep the same heavy-lidded grumpy face, floppy ear flaps, pouting lower lip, single buck tooth, spotted haunch, skin folds, freckles and proportions as images 1 and 2.

Output ONE landscape model sheet with EXACTLY TWO full-body toads side by side, not touching, at the same scale (their heads, haunches and feet the same size). Both in strict side view with the body facing RIGHT and the head turned slightly toward the viewer so both eyes show, as in the references.
- LEFT, as in image 1: hungry, resting low and flat on its belly, its thin pale mint-green membrane lying deflated over its back in soft wavy folds. Grumpy face.
- RIGHT, as in image 2: fed, the membrane inflated into a big round bubble on its back, floating in the air with its legs hanging down. Smug little smile.

Draw the membrane and the bubble as a thin see-through film: flat, slightly transparent pale mint-green shapes with a pale rim and a few hard-edged white and pink highlight shapes, so the toad's back shows through. No glow.

Colors: skin #e0924d with shadow #b5733d and highlight #f2aa5f; haunch #c86a3e with shadow #a55c37 and highlight #da8248; spots #eeac63; eyelids and lips #d98455 with shadow #a65a37; eyes #bc9a48 with #211a15 pupils; tooth #f8d38a; membrane #d2e6b8 with #f4f8e6 and #f2c4cc highlights.

Show each whole toad large in the frame with a margin: the full spotted haunch, every foot the references show and both ear flaps, nothing cropped or hidden. Genuinely transparent background. No title, text, labels, scenery, ground, grass, water, cast shadow, motion lines or extra poses. Highest native resolution.
```

If the result comes back close but not right, ask your tool to edit it rather than make a fresh image:
- **Scenery, a title or a ground shadow:** "Keep both toads exactly as they are. Remove everything else: a genuinely transparent background, with no title, text, ground or shadow."
- **Still painterly:** "Keep the design, poses and layout exactly the same. Change only the rendering to image 3's style: flat hard-edged cel shading, even dark brown outlines, no brush texture or soft gradients."

**C2, expression sheet.** Done: `source/bubble-toad-expressions.png`. Kept here for the next creature. Attach the model sheet.

```text
Use case: character expression sheet. Production reference art for a 2D side-view cutout rig.

Image 1 is the approved model sheet of the Bubble Toad: the exact design, colors and drawing style to keep. Treat it as the source, not loose inspiration. Its LEFT toad's head is the default.

Draw ONLY the Bubble Toad's head and face, with no body and no membrane: TEN heads in two rows of five, all exactly the same size, angle and design as the heads in image 1. Same flat cel shading in hard-edged color regions, same smooth dark brown #211a15 outlines. Only the eyes, eyelids, mouth and lips change from head to head; the head shape, ear flaps, freckles, spots and tooth stay the same.
Row 1:
1. Grumpy, the default: heavy half-closed lids, flat frown, tooth showing.
2. Blink: both eyes fully closed.
3. Startled: lids pulled up, eyes wide open and round, mouth in a small "o".
4. Sniffing: eyes narrowed suspiciously, nostrils flared, lips pushed forward.
5. Snooty: eyes shut, chin tipped up, lower lip pushed up in a pout.
Row 2:
6. Curious: lids raised, eyes looking up.
7. Eager: eyes wide and fixed straight ahead, the tip of a pink tongue licking its lips.
8. Tongue out: mouth wide open showing the dark inside, a long sticky pink tongue shooting straight out ahead, with a round tip.
9. Gulp: mouth tight, eyes squeezed shut and pulled down, cheeks full.
10. Content: relaxed lids and the smug little smile of image 1's RIGHT toad.

Tongue #e88a96 with shadow #c4616f and highlight #f4b4b8; inside of the mouth #5c2a28. Eyelids and lips stay #d98455 with shadow #a65a37.

Each head complete and uncropped, spaced apart with a clear margin, with a small plain number under it. Genuinely transparent background. No body, membrane, bubble, scenery, ground, shadow, title or other text. Highest native resolution.
```

**C3, key poses: eating.** Attach the model sheet. Save the result as `bubble-toad-poses-eating.png`.

```text
Use case: animation key pose sheet. Production reference art for a 2D side-view cutout rig.

Image 1 is the approved model sheet of the Bubble Toad: the exact design, colors, proportions and drawing style to keep. Treat it as the source, not loose inspiration.

Draw the Bubble Toad catching and eating a small pale moth: FIVE full-body poses in two rows, numbered in reading order (poses 1–3 on the top row, 4–5 below), each the same size as the toads in image 1, not touching. All in strict side view with the body facing RIGHT and the head turned slightly toward the viewer, as in image 1. Keep the head at exactly the same angle as image 1 in every pose: it may tip up or down, but never turns to a new angle. The membrane stays deflated on its back, as on image 1's LEFT toad.
1. Eager: eyes locked on a small pale moth fluttering ahead of it and a little above, licking its lips.
2. Catch: mouth wide open, its long sticky pink tongue shot straight out ahead and up, the moth stuck to the round tip. The tongue is about as long as the head.
3. Reel in: the tongue snapping back, the moth at its lips.
4. Gulp: mouth shut, eyes squeezed shut and pulled down, cheeks bulging.
5. Content: the smug little smile of image 1's RIGHT toad, the membrane just starting to swell.

Same flat cel shading in hard-edged color regions and smooth dark brown #211a15 outlines as image 1. Tongue #e88a96 with shadow #c4616f and highlight #f4b4b8; inside of the mouth #5c2a28; the moth pale cream with simple flat shading.

Each pose complete and uncropped, with a clear margin and a small plain number under it. Genuinely transparent background. No scenery, ground, cast shadow, motion lines, title or other text. Highest native resolution.
```

**C4, key poses: no thanks.** Attach the model sheet. Save the result as `bubble-toad-poses-no-thanks.png`.

```text
Use case: animation key pose sheet. Production reference art for a 2D side-view cutout rig.

Image 1 is the approved model sheet of the Bubble Toad: the exact design, colors, proportions and drawing style to keep. Treat it as the source, not loose inspiration.

Draw the Bubble Toad turning down a leaf: FOUR full-body poses in two rows of two, numbered in reading order, each the same size as the toads in image 1, not touching. All in strict side view with the body facing RIGHT and the head turned slightly toward the viewer, as in image 1, with the membrane deflated on its back as on image 1's LEFT toad. Keep the head at exactly the same angle as image 1 in every pose: it may tip up or down, but never turns to a new angle.
1. Curious: head tipped up, lids raised, looking up at someone tall standing in front of it.
2. Sniff: leaning forward toward a green leaf held out in front of its face, nostrils flared, eyes narrowed.
3. Recoil: head and body pulled back sharply from the leaf, eyes still narrowed, lips pushed forward.
4. Turn away: snooty, with the chin tipped up and the head tipped back away from the leaf, eyes shut, lower lip pushed up in a pout.

Same flat cel shading in hard-edged color regions and smooth dark brown #211a15 outlines as image 1. The leaf is a simple flat green leaf floating on its own, with no hand or person.

Each pose complete and uncropped, with a clear margin and a small plain number under it. Genuinely transparent background. No person, scenery, ground, cast shadow, motion lines, title or other text. Highest native resolution.
```

**C5, key poses: bubble.** Attach the model sheet. Save the result as `bubble-toad-poses-bubble.png`.

```text
Use case: animation key pose sheet. Production reference art for a 2D side-view cutout rig.

Image 1 is the approved model sheet of the Bubble Toad: the exact design, colors, proportions and drawing style to keep. Its LEFT toad has the membrane deflated; its RIGHT toad has it inflated into a bubble and floats. Treat it as the source, not loose inspiration.

Draw SEVEN full-body poses of the Bubble Toad in two rows, each the same size as the toads in image 1, not touching. All in strict side view with the body facing RIGHT and the head turned slightly toward the viewer, as in image 1. Keep the head at exactly the same angle as image 1 in every pose: it may tip up or down, but never turns to a new angle. Draw the membrane and the bubble exactly as in image 1.
Row 1, inflating after a meal, left to right:
1. The deflated membrane starting to swell, still lying low on its back.
2. The membrane half full and rounding out.
3. A big round bubble, stretched a little taller than round as it overshoots, the toad's feet just leaving the ground.
4. Floating, exactly like image 1's RIGHT toad: legs hanging down, smug smile.
Row 2, something landing on top, left to right:
5. The inflated bubble squashed flat and wide like a bean, the toad pressed down low, eyes wide.
6. The bubble springing back up tall and narrow, the toad lifting.
7. With the membrane deflated, the whole toad squashed flat, eyes bulging, the membrane splayed out.

Same flat cel shading in hard-edged color regions and smooth dark brown #211a15 outlines as image 1.

Each pose complete and uncropped, with a clear margin and a small plain number under it. Genuinely transparent background. No kid or other character, scenery, ground, cast shadow, motion lines, title or other text. Highest native resolution.
```

**P1, parts: body and legs.** Done: `source/bubble-toad-parts-body-legs.svg`. Kept here as a worked example. Attach the model sheet. Trace the result to SVG like the kid's parts, and save both files in `field-notes-starter/art/creatures/bubble_toad/source/` as `bubble-toad-parts-body-legs.svg` and `bubble-toad-parts-body-legs.png`.

```text
Use case: precise-object-edit / background-extraction. Production parts for the Bubble Toad's 2D side-view cutout rig.

Image 1 is the approved model sheet of the Bubble Toad: the exact design, colors, proportions and drawing style to reproduce. Treat it as the source, not loose inspiration. Its LEFT toad is the main reference.

Output ONE parts sheet with EIGHT separate pieces of the toad's body and legs, spaced well apart and not touching, all at the same scale as each other and as large as the frame allows. Each piece complete and uncropped, with every edge finished, including the edges that other parts cover in the rig.
1. BODY: the torso on its own, with NO head, NO legs and NO membrane: a long, low, soft loaf shape with the skin folds along its side and the rolls along its belly, as in image 1. Finish its entire back as plain skin (the see-through membrane lies over it in the game), and round off both ends: the head covers the front end and the haunch covers the back end.
2. HAUNCH: the hind leg's big thigh on its own, an egg shape with its pale spots, as in image 1.
3. HIND SHIN: the lower hind leg, perfectly straight, with rounded ends.
4. HIND FOOT: the long, flat hind foot with its toes, seen from the side, toes pointing right.
5. FRONT UPPER LEG: short and perfectly straight, with rounded ends.
6. FRONT FOREARM: perfectly straight, with rounded ends.
7. FRONT HAND, FLAT: resting flat with its fat fingers spread forward, as on image 1's LEFT toad, seen from the side.
8. FRONT HAND, HANGING: relaxed, fingers pointing down, as on image 1's RIGHT toad.

All pieces in strict side view facing RIGHT, lit from the upper left. The same clean 2D cartoon line art as image 1: smooth dark brown #211a15 outlines of even weight, flat cel shading in large hard-edged color regions (one base, one shadow and one highlight tone per material), no texture, grain, blur, glow or gradients. Colors: skin #e0924d with shadow #b5733d and highlight #f2aa5f; haunch #c86a3e with shadow #a55c37 and highlight #da8248; spots #eeac63.

Genuinely transparent background. No head, membrane, bubble, scenery, ground, cast shadow, labels or text. Highest native resolution.
```

**E1, edit: the head without ear flaps.** Done: `source/bubble-toad-head-1-no-flaps.png`. Kept here as a worked example. Attach `field-notes-starter/art/creatures/bubble_toad/source/bubble-toad-head-1.png`, which is expression 1 cropped on its own, and nothing else. Keep the result a PNG, without tracing, and save it in the same folder as `bubble-toad-head-1-no-flaps.png`.

```text
Use case: precise-object-edit. Production edit of a 2D cutout rig part.

Image 1 is the exact image to edit: the Bubble Toad's head, cut from its expression sheet. Keep the same framing, with the head in exactly the same position and at the same size, so the edited head lines up with the original.

Make ONE change: REMOVE the head's two floppy ear flaps, and finish the head underneath them as if they had never been there.
- The BIG flap starts at the top of the head and droops down over the LEFT side of the face, ending in a rounded tip at the far left. Its lower edge rests just above the left eye. Remove all of it. Underneath, show the forehead, the side of the head and the skin above the left eye's lid, in the same flat skin tones and shading, with the head's left outline continuing in one smooth, rounded curve.
- The SMALL flap curls up at the top RIGHT of the head. Remove it, and close the head's top-right outline with one smooth, rounded curve.

Keep EVERYTHING else exactly as it is: both eyes and lids, the mouth, lips and tooth, the freckles, spots and folds, the colors, the outline color and the line weight. Do not move, redraw or restyle anything outside the two flap areas. The same clean flat cel shading with hard-edged color regions and smooth dark brown #211a15 outlines. Genuinely transparent background. No text.
```
