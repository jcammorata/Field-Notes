# Naturalist art spec: rig-ready parts

This spec is for generating the naturalist's art with an image generation tool. The game rig (a skeleton that bends the art) is already built. It needs the character drawn as **separate, complete parts** with **crisp, clean edges**.

The current art was cut out of the concept painting (`docs/references/naturalist-concept.png`). That works as a stand-in, but it can never be sharp:
- the painting is small and soft, so it blurs when zoomed;
- every cut edge shows;
- one hand drawing has to serve every pose.

New art made to this spec drops into the same skeleton, so animations built in the meantime carry over.

## The five rules

1. **Separate and complete.** Draw every part on its own and finish it all the way, including the bits that are usually hidden: the coat behind the arm, the thigh under the coat, the neck under the scarf. Hidden areas show when the character moves.
2. **Straight, relaxed limbs.** Draw sleeves and trouser legs straight. The rig bends them; a drawing that is already bent can't be straightened cleanly.
3. **Crisp edges, no effects.** The look is clean cartoon line art with flat cel shading. No soft glow, halo, drop shadow, airbrush, paper or brush texture, or noise. Anything soft at the edge turns into a fringe when the part is cut out.
4. **One look across all parts.** Every part uses the same outline color and weight, the same light direction and the same palette. All parts face right, in side view, matching the concept.
5. **Big.** Use your tool's largest output size and put as few parts in each image as practical. Each part should fill a good share of the frame.

## Style

Design, shapes and colors follow the concept: `docs/references/naturalist-concept.png`. Attach it to every generation as the reference image. The key pose sheets in `docs/references/` show how the character moves.

| Element | Spec |
| --- | --- |
| Outline | One dark outline around each part, even weight, color `#211a15`. Weight about 1/100 of the head height (cap top to chin). |
| Inner lines | Seams, finger separations and folds: same color, about 2/3 of the outline weight. |
| Shading | Cel shading: a base tone plus one shadow and one highlight shape per material, with hard edges between tones. |
| Light | As in the concept: light from the upper left, with a thin pale rim on front edges (see the coat and sleeve). |
| Background | Transparent PNG if your tool supports it. Otherwise one flat color that never appears in the character, such as pure green `#00FF00`, with no gradient and no floor shadow. |

### Palette

Sampled from the concept, except values marked \*: the concept is nearly flat there, so those tones are suggested. Rows marked † come from the approved regenerated parts, which sit closer to the concept: the coat's lighter blue, and the boots, which also carry a warm `#b38a62` and a cool `#b7bcd0` rim highlight. Small variations are fine, but every part must use the same ones.

| Material | Shadow | Base | Highlight |
| --- | --- | --- | --- |
| Cap | `#345859` | `#3f6760` | `#639288` |
| Cap brim | `#3e6967` | `#4a7a70` | `#82af95` |
| Cap button | `#385b59` | `#4e7e75` | `#a7cdba` |
| Skin | `#d77d42` | `#e0894c` | `#f0a76a`\* |
| Hair | `#24180f`\* | `#352419` | `#4d3424`\* |
| Scarf | `#994130` | `#b54c36` | `#ca593b` |
| Coat† | `#4e5369` | `#646a84` | `#8f98b1` |
| Backpack strap | `#5e5026` | `#856d2f` | `#9c7c38` |
| Backpack | `#604f25` | `#836b2f` | `#b89444` |
| Gloves | `#4f3a2c` | `#583e2f` | `#674635` |
| Trousers | `#241e1d`\* | `#342c2b` | `#46403e`\* |
| Boots† | `#533a2b` | `#654a39` | `#90674c` |
| Boot sole† | `#30241b` | `#413127` | |
| Lantern | as in the concept: dark bronze metal, warm amber glass | | |
| Outline | `#211a15` | | |

## Proportions

Measure everything in **H**, the head height from the top of the cap to the chin. The concept's proportions:

| Measure | Size |
| --- | --- |
| Whole character, cap top to soles | 2.6 H |
| Head with cap, back of cap to tip of brim | 1.25 H wide |
| Scarf wrap | 0.48 H wide, 0.27 H tall |
| Coat, scarf to hem | 0.7 H tall, 0.5 H wide at the hem (hem at mid-thigh) |
| Arm, shoulder to fingertips | 0.78 H (fingertips reach the coat hem) |
| Sleeve | 0.2 H wide |
| Glove | 0.22 H wide, 0.26 H tall |
| Legs, hem to soles | 0.64 H |
| Boot | 0.31 H tall, 0.38 H long |
| Backpack | 0.48 H wide, 0.84 H tall |
| Lantern with ring | 0.25 H wide, 0.42 H tall |

Exact pixel scale between images doesn't have to match, because I scale each part to the concept when fitting it. What does have to match is the **outline weight relative to the part**. If one image draws the boot huge and another draws the coat tiny, their outlines won't agree. Keep each sheet's parts at the same scale as each other.

**Size target:** the final full character should be at least 2,400 px tall, so the head (H) is about 900 px. Most tools output 1–2K images, which is why the sheets below hold only a few parts each. If a part comes out small, upscale it 2–4× with a line-art upscaler that keeps edges hard. Don't use one that blurs.

## Parts to make

All parts face right, in side view.

### Sheet 1: Head

| # | Part | Notes |
| --- | --- | --- |
| 1 | **Head** | Face, ear and full hairstyle, drawn as if there were no cap, so the cap can come off later. **No eyes, brows or mouth**: a blank face, since these are swapped for expressions. Include a neck reaching about 0.25 H below the jaw; the scarf hides it. |
| 2 | **Cap** | On its own, shaped as worn and seen from the side at head height: crown, button and brim. One clean bottom edge from the back of the crown to the brim tip; no underside or inside showing. |

### Sheet 2: Body

| # | Part | Notes |
| --- | --- | --- |
| 3 | **Coat** | Torso with no arms or sleeves. Backpack strap drawn on: it arches over the shoulder, runs down the front, and curls back under the arm toward the bottom of the pack, as in the concept. It never just ends on the coat. Finish the shoulder, collar and the whole side where the arm normally hangs. Hem at mid-thigh. |
| 4 | **Sleeve** | One coat sleeve, shoulder to cuff, **straight down**, no hand. Round, finished top at the shoulder, where it rotates. Cuff band at the bottom, open, so the glove tucks in. Used for both arms. |
| 5 | **Trouser leg** | One leg, **straight**, from well above the hip (about 0.3 H that sits under the coat) down to the ankle, plus a little extra that goes into the boot. Used for both legs. |
| 6 | **Boot** | Side view at eye level, so the top rim is seen edge-on and no opening shows; the trouser leg tucks in behind the rim. A darker brown sole along the bottom, as in the concept. Used for both feet. |

### Sheet 3: Gear

| # | Part | Notes |
| --- | --- | --- |
| 7 | **Scarf wrap** | Two snug rolls wrapped around the neck, as in the concept, seen from the side at eye level. No opening or inside shows: the neck tucks in behind the top roll and the chin rests on it. |
| 8 | **Scarf tail, hanging** | Knot at the top, two hanging ends, for standing and walking slowly. |
| 9 | **Scarf tail, streaming** | Knot at the front (right) end, flowing back to the left, for running and jumping. |
| 10 | **Backpack** | The pack body without its flap, complete. |
| 11 | **Backpack flap** | On its own, with the button. Below the button, the short strap end that tucks under the flap's edge, as in the concept. It bounces when an item goes in. |
| 12 | **Lantern hook** | The curved metal hook that rises from the top of the pack. |
| 13 | **Lantern** | With its hanging ring at the top. Glass painted lit, but **no glow or halo around it**: the game adds the light. |

### Sheet 4: Hands

All hands share one scale and fit the sleeve's cuff. Draw a short glove cuff at the wrist that tucks into the sleeve.

| # | Hand shape | Used for |
| --- | --- | --- |
| 14 | **Relaxed:** hanging, fingers down, back of the hand toward us, thumb forward | Idle (near hand) |
| 14b | **Far hand, relaxed:** the left hand, which shows in front of the coat, loosely curled like the concept's | Idle, walk (far hand) |
| 15 | **Fist** | Walk, run |
| 16 | **Open reach:** fingers spread | Jump, reaching |
| 17 | **Palm up, cupped** | Offering an item |
| 18 | **Pinch or grab** | Picking up |

### Sheet 5: Face

Draw these on a patch of the skin color, at the same scale as the head on Sheet 1. I cut them out of the patch.

| # | Part | Variants |
| --- | --- | --- |
| 19 | **Eyes** | Open (neutral), closed (blink), happy (upward arcs), wide (surprised), worried |
| 20 | **Brows** | Neutral, raised, worried, determined |
| 21 | **Mouth** | Small smile, open "oh", small frown |

## Prompt kit

Attach `naturalist-concept.png` as the reference image every time.

**Style block** (start every prompt with this):

> 2D game character art for a side-view cutout rig, the same character and colors as the reference image, side view facing right, clean crisp cartoon line art, uniform dark brown outline, flat cel shading with one shadow tone and one highlight tone, hard edges, no texture, no brush strokes, no glow, no drop shadow, plain solid #00FF00 background

**Sheet prompt pattern:**

> [style block]. A parts sheet with these separate pieces, spaced apart and not touching, all at the same scale: [list the parts from one sheet above, with their notes]. Each piece complete, nothing cropped by the frame.

**Avoid** (if your tool has a negative prompt): blur, soft edges, glow, halo, bloom, noise, paper texture, gradient background, shadow on background, overlapping parts, cropped parts, extra fingers, text, watermark.

**Tips:**
- Keep the same reference image and the same style block for every sheet. If your tool supports a fixed seed or a style reference, reuse it.
- If parts come out bent, merged, or at mixed scales, regenerate with fewer parts per image. One part per image is fine for the big pieces (head, coat, backpack).
- If the tool insists on a background scene, ask for "isolated on a flat green background, studio sticker sheet".

## From generated image to sharp art

Image tools output pixels, and pixels go soft when zoomed. To make the parts sharp at any size, convert them to **vector shapes (SVG)**:

1. **Generate flat.** Follow the style block. Flat cel shading with hard edges is what makes the next step clean; painterly shading traces into blobs.
2. **Trace to vector.** Run each sheet through a vectorizer:
   - **Vectorizer.AI:** the best results on cartoon art. Set the palette to the colors above if it asks.
   - **Illustrator, Image Trace:** use a limited-color preset.
   - **Inkscape, Trace Bitmap:** free; use multiple scans by color, about 16 colors.
   - Some generators output vectors directly (Recraft's vector styles, Illustrator's Text to Vector); with those, skip this step.
3. **Check the trace at 400%.** Look for merged shapes, wobbly lines and specks. Fix small things in any vector editor, or regenerate.
4. **Export SVG.** Godot loads SVG files and draws them at whatever resolution we pick, so they can always be re-imported sharper later.

**Fallback,** if you want to keep the exact generated look: upscale 4× with a line-art upscaler that keeps edges hard (Upscayl's digital-art model, for example) and hand over PNGs. It's sharp at game size and moderate zoom, but still pixels.

## Checklist before handing art over

- [ ] Edges stay crisp at 400% zoom: no halo, color fringe or stray specks.
- [ ] One outline color and an even weight on every part, with no gaps in the outline.
- [ ] Colors match the palette.
- [ ] Every part is complete, nothing cropped or overlapping, and hidden areas are finished.
- [ ] Sleeve and trouser leg are straight; hands fit the cuff.
- [ ] Everything faces right, in side view, with light from the upper left.
- [ ] The background is a flat color (or transparent) that comes off cleanly.

## Handing the art over

Put the files in `field-notes-starter/art/characters/naturalist/source/`, named by sheet, for example `sheet2_body.svg`:
- the SVGs, preferred;
- the raw PNG generations alongside them, so we can re-trace if needed;
- rejected attempts in a subfolder, which are worth keeping too.

Then I will:
1. cut each part out cleanly;
2. scale it to the concept's proportions and check line weight across parts;
3. set its joints and mesh, and swap it into the rig, so the skeleton and any animations stay as they are.

Then you check it in Godot at close zoom and in game.
