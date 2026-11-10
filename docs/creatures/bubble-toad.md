# Bubble Toad art spec

The Bubble Toad goes through the [creature art pipeline](../creature-art-pipeline.md). This page holds everything specific to it: its design, the images to make, and their prompts.

## Progress

- [x] Step 1: design concepts and the GDD entry
- [ ] Step 2: concept pack (model sheet, expression sheet, three key pose sheets)
- [ ] Step 3: parts plan (the parts list below is a draft until the concept pack is in)
- [ ] Step 4: parts sheets
- [ ] Step 5: build
- [ ] Step 6: review

## The design

A grumpy, heavy-lidded orange toad with floppy skin flaps, one buck tooth and a spotted haunch, with a thin, see-through membrane on its back.

- **Hungry,** its membrane hangs deflated over its back in soft folds. A kid who lands on it gets a squish.
- **Fed a glowmoth,** it snatches the moth from the kid's hand with its tongue, gulps and smiles. Its membrane inflates into a big, shimmering bubble, and it floats a little off the ground with its legs dangling. Landing on the bubble bounces the kid high.
- **View:** the body is in side view facing right. The head is turned three-quarters toward the viewer, so both eyes show.

The concepts are in `docs/references/bubble-toad/`. The two states:
- `bubble-toad-sheet-deflated.png`: **hungry and grumpy**, membrane deflated. Its bottom row shows it resting and squished; ignore the hop.
- `bubble-toad-inflated.png`: **fed and floating**, bubble inflated, with a smug smile.

Also there:
- `bubble-toad-deflated.png`: a closer painting of the same deflated toad, without the title and extra poses. It's the deflated reference to attach to prompts.
- `bubble-toad-sheet-inflated.png`: the first sheet, inflated. Its bottom row shows resting, squished and hopping.

## Size in the game

Sizes are measured in **L**, the body length from the back of the haunch to the tip of the far ear flap. In the game, **L is about 140 px**:

| What | In the game |
| --- | --- |
| Deflated, from the ground to the top of the head | About 50 px, under a third of the kid's height |
| The inflated bubble | About 135 px wide and 70 px tall |
| Floating | Feet about 10 px off the ground, bobbing |
| Inflated and floating, from the ground to the bubble's top | About 98 px |

The kid is about 165 px tall and jumps 120 px, so they can hop onto the bubble from the ground. These are starting values: the scale can be nudged in the editor as long as the floating bubble's top stays under about 100 px.

## Step 2: concept pack

Make these in order, and send me the model sheet first. Attach `bubble-toad-deflated.png` and `bubble-toad-inflated.png` when making the model sheet, and the approved model sheet when making every image after it. The prompts are at the end of this page.

| # | Image | Shows |
| --- | --- | --- |
| C1 | Model sheet | Two full-body poses at one scale: deflated and resting with a grumpy face; inflated and floating with a smug smile and its legs hanging |
| C2 | Expression sheet | Ten heads: grumpy, blink, startled, sniffing, snooty, curious, eager, tongue out, gulp, content |
| C3 | Key poses: eating | Eager, tongue out with the moth, tongue back, gulp, content |
| C4 | Key poses: no thanks | Curious, sniffing the leaf, recoiling, turning away |
| C5 | Key poses: bubble | Inflating in four steps up to floating; something landing on the bubble (squashed, then springing back); something landing on the deflated toad |

How they map onto the toad's reactions:

| Reaction | When | Poses | Expressions |
| --- | --- | --- | --- |
| `idle` | Hungry: breathing, a slow blink, the membrane swaying | C1, left | grumpy, blink |
| Content idle | Fed: floating and bobbing, legs dangling, the bubble wobbling | C1, right | content, blink |
| `curious` | The kid presses Use with nothing in hand: it looks up at the kid | C4 1 | curious |
| `tell` | A hint after two wrong offers: eyes on the moth, a lick | C3 1 | eager |
| `refuse` | Offered a leaf: sniff, recoil, turn away | C4 2–4 | sniffing, snooty |
| `eat` | Offered a moth: the tongue catch, gulp and smile | C3 1–5 | tongue out, gulp, content |
| Inflate | Right after eating: fills up and lifts off | C5 1–4 | content |
| `squish` | Landed on while hungry | C5 7 | startled |
| `bounce` | Landed on while inflated | C5 5–6 | startled, content |

The content idle and the inflate are new reactions; `creature.gd` gains them during the build.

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

The game draws the inflated bubble's colors itself. From the inflated concept: mint `#a8eda8`, lime `#dff79d`, a gold rim `#fcd182`, pink glints `#f2c0c8`, and white highlights.

## Proportions

Measured from the deflated concept, except the bubble, which comes from the inflated one. The model sheet replaces these once it's approved.

| Measure | Size |
| --- | --- |
| Deflated height, ground to the top of the head | 0.31 L (0.35 L to the membrane's crest) |
| Head, from the back of the near ear flap to the tip of the far one | 0.55 L wide, 0.26 L tall |
| Haunch | 0.30 L long, 0.23 L tall |
| Hind foot | 0.26 L long |
| Front hand | 0.15 L wide |
| Near eyeball | 0.09 L wide |
| Mouth | 0.23 L wide |
| Deflated membrane | 0.8 L long, from the haunch to behind the head |
| Inflated bubble | 0.95 L wide, 0.5 L tall, its middle level with the top of the head |
| Floating, ground to the bubble's top | 0.63 L, plus the float height |

## Parts (draft)

This list gets confirmed once the concept pack is in, especially the face, which the expression sheet decides. The parts prompts come with the confirmed list. Every part follows the pipeline's part rules.

**Sheet P1: body and legs**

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

**Sheet P2: head**

| # | Part | Notes |
| --- | --- | --- |
| 9 | Head | At the model sheet's angle, with its brow folds, cheeks, spots, freckles, nostrils, upper lip and tooth. Leave out the eyes and lids (draw the eye sockets as plain, darker skin), the lower lip and the ear flaps. |
| 10 | Near ear flap | The floppy flap that droops beside the near eye |
| 11 | Far ear flap | The flap that curls up at the back of the head |

**Sheet P3: face**

| # | Part | Notes |
| --- | --- | --- |
| 12 | Eyeball | Olive yellow, without the pupil. One eyeball serves both eyes. |
| 13 | Pupil | A round dark pupil with a small glint, separate so the eyes can look around |
| 14 | Upper lids | Heavy and pinkish, each one separate: half-closed (the grumpy default), closed, raised, squeezed shut |
| 15 | Lower lips | The pouting lower lip and chin, each one separate: frown (the default), open wide with the dark inside of the mouth, slightly open, smile, pursed |

**Sheet P4: membrane and tongue**

| # | Part | Notes |
| --- | --- | --- |
| 16 | Membrane, deflated | On its own, shaped as it hangs over the toad's back in soft, wavy folds. Drawn solid, not see-through, in the membrane colors, with white and pink glints. The game takes its shape and folds for the bubble's deflated look and makes it see-through. |
| 17 | Tongue | Perfectly straight and level: a tube of even width with a slightly wider, round, sticky tip at the right end, open at the left end (its root). No marks along its length, because the game stretches it. About as long as the head. |

## What the game draws

- **The bubble.** One shape that goes from the deflated membrane to the full bubble, driven by a single value the animations key. A shader (a small program the graphics card runs to draw something) makes it see-through so the toad's back shows through, puts shifting colors at its rim and highlights on top, and leaves out the dark outline. Code makes it wobble, the way it swings the kid's scarf. I'll build a look test of the bubble first, for you to judge against the concepts.
- **The shadow** under the floating toad.
- **The tongue's reach.** Code aims the tongue at the moth in the kid's hand and stretches it there, so the catch works wherever the kid stands.

## Rig plan (draft)

- **Bones:** Body (the root), Head, Jaw, the two ear flaps, the two pupils, three bones for each of the four legs, the Tongue and the Bubble.
- **Layers, back to front:** the far legs, the far ear flap, the body, the bubble, the haunch and near hind leg, the lower lip, the tongue, the head, the eyeballs, pupils and lids, the near ear flap, and the near front leg.
- **Swaps:** the lids, the lower lips and the hanging hand.
- **Lighting maps:** for every part except the eyeballs, pupils and tooth.

## Prompts

Start each prompt with the style block from the [prompt kit](../creature-art-pipeline.md#prompt-kit). If one image can't keep all its poses or heads consistent, split it in two.

**C1, model sheet.** Attach `bubble-toad-deflated.png` and `bubble-toad-inflated.png`.

> [style block]. A model sheet of the Bubble Toad: two full-body poses side by side at the same scale, not touching. The body in side view facing right, the head turned slightly toward the viewer so both eyes show, as in the reference images. Left: hungry, resting low and flat, its thin membrane hanging deflated in soft wavy folds over its back, grumpy face with heavy droopy lids. Right: fed and content, the membrane inflated into a big round shimmering bubble on its back, floating with all four legs hanging down, smug little smile. The whole toad visible in both poses, including the full spotted haunch, all four feet and both ear flaps, nothing cropped or hidden.

**C2, expression sheet.** Attach the approved model sheet.

> [style block]. An expression sheet of the Bubble Toad's head only, no body: ten heads in two rows of five, all the same size and angle as the model sheet. Row 1: 1 grumpy, the default, heavy droopy lids, flat frown, tooth showing; 2 blink, eyes closed; 3 startled, eyes wide open and bulging; 4 sniffing, nostrils flared, eyes narrowed suspiciously; 5 snooty, eyes shut, chin up, lower lip pushed up. Row 2: 6 curious, lids raised, eyes looking up; 7 eager, eyes wide and fixed ahead, the tip of its tongue licking its lips; 8 mouth wide open, its long sticky pink tongue shooting straight out ahead; 9 gulp, eyes squeezed shut and pulled down, cheeks full; 10 content, relaxed lids and a smug little smile. A small number under each head.

**C3, key poses: eating.** Attach the approved model sheet.

> [style block]. An animation key pose sheet of the Bubble Toad catching and eating a small pale moth: five full-body poses in order from left to right, same scale as the model sheet, not touching, its membrane deflated on its back. 1 eager, eyes locked on a moth in the air ahead of it and a little above, licking its lips; 2 mouth wide open, its long sticky pink tongue shot out ahead and up, the moth stuck to the round tip; 3 the tongue snapping back, the moth at its lips; 4 gulp, eyes squeezed shut and pulled down, cheeks bulging; 5 content, a smug little smile, the membrane just starting to swell. A small number under each pose.

**C4, key poses: no thanks.** Attach the approved model sheet.

> [style block]. An animation key pose sheet of the Bubble Toad turning down a leaf: four full-body poses in order from left to right, same scale as the model sheet, not touching, its membrane deflated on its back. 1 curious, looking up at someone tall in front of it, lids raised; 2 sniffing a green leaf held out in front of its face, leaning forward, nostrils flared; 3 recoiling, head pulled back, nose wrinkled; 4 turning away, chin up, eyes shut, head turned away from the leaf. A small number under each pose.

**C5, key poses: bubble.** Attach the approved model sheet.

> [style block]. An animation key pose sheet of the Bubble Toad and its membrane: seven full-body poses in two rows, same scale as the model sheet, not touching. Row 1, inflating after a meal: 1 the deflated membrane starting to swell; 2 the membrane half full and rounding out; 3 a big round bubble, stretched a little taller than round as it overshoots; 4 floating, all four legs hanging down, smug smile. Row 2, something landing on top: 5 the inflated bubble squashed flat and wide like a bean, the toad pressed down; 6 the bubble springing back up tall and narrow, the toad lifting; 7 the deflated toad squashed flat, eyes bulging, membrane splayed out. A small number under each pose.
