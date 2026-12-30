# Pond valley art spec

The first world's scenes go through the [world art pipeline](../world-art-pipeline.md). This page holds the world's mood and, scene by scene, the images to make and their prompts. The first scene is the test room, where the Bubble Toad's puzzle is.

## Progress

- [x] Step 1: the mood (below) and the test room's templates (2026-11-12)
- [x] Step 2: the test room's key frame. You approved `test-room-k1b.png` on 2026-11-12: the deep green mood, painted, with muted colors. `test-room-k1a.png` came first; k1b is its painted edit. You'd like the scene a little darker, which the room's ambient light now does for everything, backdrop included.
- [x] Step 3: layer plan (below). You approved it on 2026-11-12.
- [x] Step 4: layer art (all sheets in, 2026-11-13). W6 is in the game (2026-11-12): the log, the shelf fungus, the ground and the stones, with its fern swaying on the bank. I painted the leaf out of the ground tile, since plants are now separate, swaying pieces, and upscaled the tile 2×. An Upscayl pass of `source/test_room/path/ground.png` would make its edge crisper. W6b is in too (2026-11-13): 3 ferns, 3 broad-leaf sprigs and 2 grass tufts, placed with W6's ferns along the top edge of the bank (34 plants, 2026-11-13). They sit in uneven clusters around the stones, with bases just below the walking line, so the kid walks behind them; the leaf pickup stays clear, and only small grass sits at the toad's feet. They're a touch lighter and cooler than W6's fern, which reads as different species under the room's light; the PathPlants layer's tint can bring them closer. W1 is in (2026-11-13): 4 far trees (9 placed, flipped and sized 520 to 640 tall) and 3 overlapping treetop bands, replacing the placeholder crowns. The far fog dropped from 0.85 to 0.35, since real art carries its own color. W2 is in (2026-11-13): its 3 leaves, 2 trunks and 2 bushes replaced the middle layer's placeholders one for one (11 leaves, 10 trunks, 4 bushes), at matching sizes with bases on the same lines. The middle fog dropped from 0.6 to 0.3. W3 is in (2026-11-13): the far bank runs the whole middle layer, four copies mirrored every other one and overlapped so the joins don't show, over a plain fill in its own color, replacing the placeholder ground band. The still water replaced the three placeholder ponds, its top along one line, the middle one between the log and the giant trunk as in k1b. The water is brightened 1.5x so it reads as a pale surface reflecting the haze, as in k1b. W4 is in (2026-11-13), from the sheet's `sprites/` set (its `native-masters/` are kept too): stones, the flared trunk, bushes and ferns replaced their placeholders one for one at matching sizes, bases on the same lines; the bushes and ferns sway. 11 root mounds replaced the placeholder ground band, in clusters with a gap where the pond shows. The near fog dropped from 0.5 to 0.25, and both near layers filter with mipmaps. W5 is in (2026-11-13): the giant trunk replaced the placeholder at 0.9 of its painted size, about 320 wide at the shelf, so it feels giant beside the kid. Its base sits on the floor and its left edge covers the shelf fungus's cut end. The path-back layer now keeps its art at full resolution, unblurred like the path, and its fog dropped from 0.5 to 0.15. W7 is in (2026-11-13): its 3 hanging leaf clusters and 2 fern clusters, scaled to twice their game size so the foreground's blur comes out as tuned, replaced the placeholders (8 leaves along the top, keeping their top edges; 7 fern clusters along the bottom, keeping their bottoms). W8's floor pattern is in (2026-11-13): seamless as made, so it went in unchanged, drawn 1400 by 700 on the floor at the walking line, with moss clumps a little smaller than the kid. It replaced the generated stand-in and brightened the lit strip under the path, closer to Maskborne's. The stones and plants standing on the floor still borrow W4's and W6b's. Every sheet is in: the test room's backdrop is real art throughout, apart from what the game makes (sky, mist, light shaft, dust, glows).
- [x] Step 5: build. Groundwork done (2026-11-12): the test room's depth layers run as a gray-box, with placeholder pictures laid out like the key frame and tuned to k1b's colors (`scenes/backdrops/test_room_backdrop.tscn`). The layer art replaces the placeholders: done 2026-11-13, every placeholder replaced; each layer's fog lowered for real art; glowing dust added at four depths. A second pass (2026-11-13): the backdrop is denser, with more far trees, middle leaves and trunks, near mounds and plants, all placed unevenly; the light shaft is now drawn by the game, as soft, uneven beams that widen as they fall and shimmer slowly, aimed at the flower, with the hanging foreground leaves moved so they frame the top corners and leave it clear; and the ground in front of the path runs as a gray-box (below): one level floor the game draws from a stand-in pattern, with borrowed stones and plants standing on it, until W8 is in. The first try, bands with their own mossy rims, read as steps down into a ditch, so it became one floor (2026-11-13). Then, to show less of it, as in Maskborne: only a strip under the path stays lit, the floor sinks into near-black toward the camera, and a plane of dark, blurred foliage stands in front of the strip. Its fade matches Maskborne's, measured row by row in your two reference frames. The camera then moved to Maskborne's framing too: the walking line sits 75% down the screen instead of 67% (2026-11-13). The templates in `docs/references/pond-valley/templates/` show the earlier framing, so remake them (`tools/world_art/make_templates.py`, already updated) before painting another key frame of this scene.
- [ ] Step 6: review. Your pass in the editor and on the phone. Still open: W8's optional pieces (`w8-pieces.png`), if you want the floor's stones and plants to be their own rather than borrowed from W4 and W6b.

## The mood

A dim, deep green forest pond, painted, with muted colors: soft fog, giant leaves on stalks, a shaft of warm light, and glowing moths around their flower. Wondrous with a touch of mystery, softened for kids: more Studio Ghibli than horror. The approved key frame, `docs/references/pond-valley/test-room-k1b.png`, is the look every piece matches.

Its colors, sampled layer by layer. Each layer farther back is lighter, grayer and closer to the fog, and the far trees nearly melt into it:

| Layer | Color |
| --- | --- |
| Sky | `#34635f` at the top, `#467669` lower down |
| Far | Trees `#467466` in haze `#487564` |
| Middle | Leaves `#3b6558`, `#517765` where the light shaft hits; trunks `#3d6a5b` |
| Pond and mist | Water `#457668`, mist `#528072` |
| Near | Bushes `#366056`, ferns `#355240` |
| Path back | The big trunk `#395140` |
| Path | Front face `#1e3931`, darkening to `#172f2b`; mossy top edge `#88aa72`; log `#415444` with a top of `#90ba83`; shelf fungus top `#8ba976`, underside `#60634f` |
| Foreground | `#1a322d` to `#152b28` |
| Light shaft | Warm beige, `#898e6e` where it's brightest |

The lights match the game's own: the glow flower's mint `#99ffeb`, the moths' warm yellow, and the lantern's orange `#ffa84d`, which the game brings with the kid. The [art concept canvas](https://claude.ai/artifact/CG4YU4vN8ybTSBhoqjyBDz)'s time-of-day palettes ("One valley, four moods") come back when dawn, day, dusk and night repaint the scene.

From the [reference board](../GDD.md#reference-board), take principles, not designs:
- **Blurred depth in the rain** (Maskborne): only the path is in focus, near-black blurred shapes sit at the edges, each layer sinks further into fog, and a glow lights the mist around it.
- **Layered night forest** (Tyto): many layers, each farther one lighter and simpler; the path is the darkest and crispest shape; a warm hero stands out against a cool world.

## Scene 1: the test room

### Layout

The key frame is the view when the kid stands between the flower's ledge and the toad. The camera follows the kid, so the whole room is about two and a half frames wide; this frame is its heart.
- **Left:** the low ledge with the glowing flower, its moths circling above. The ledge is solid down to the ground: the kid can't walk under it, only jump onto it.
- **Middle:** the Bubble Toad, resting on the ground.
- **Right:** the high ledge with the rope: a shelf the kid can walk under, reached only by bouncing on the fed toad.
- **Bottom third:** the ground's dark front face. The stick and the Jump and Use buttons sit over it.

### Templates

In `docs/references/pond-valley/templates/`, made from the game on 2026-11-12:

| File | What it is | How to use it |
| --- | --- | --- |
| `test-room-layout-16x9.png` | The frame as flat shapes: the path dark gray, the kid orange, the toad teal, the flower yellow-green, the moths yellow, and the rest light gray | Attach it as image 1 to every key frame prompt |
| `test-room-layout-3x2.png` | The same frame with more above and below | Attach it instead if your tool's widest shape is 3:2 |
| `test-room-check-16x9.png` | Transparent: the path's top edges (cyan), the HUD and controls (pink), and the kid's height | Lay it over a result |
| `test-room-characters-16x9.png` | Transparent: the real kid and toad, lit as in the test room | Lay it over a result |

Attach only the layout guide. The screenshots on the reference board stay out of the prompts (see the pipeline's house style).

### Images to make

| # | Image | Mood | File | Status |
| --- | --- | --- | --- | --- |
| K1 | Key frame: dusk | The GDD's mood, in the canvas's dusk palette | `test-room-k1.png` | Not made: the deep green mood won |
| K2 | Key frame: deep green | Leaning toward Maskborne: green-teal fog, deeper blur, a light drizzle, a shaft of warm light | `test-room-k1a.png`, then its painted edit `test-room-k1b.png` | Done. **k1b approved** |
| K3 | Key frame: blue night | Leaning toward Tyto: many blue-violet layers of trunks, moonlight, a crisp dark path | `test-room-k3.png` | Not made |

Make K1 first. Try K2 or K3 to compare moods, or if K1's isn't right; mixing is fine too, such as K1's colors with K2's blur. Make several tries of each, keep the best, and put near misses in `docs/references/pond-valley/rejected/`.

### Prompts

Each prompt attaches one image, the layout guide, as image 1.

**K1, key frame: dusk.**

```text
Use case: environment concept art. The key frame for a 2D side-view exploration game for kids aged 7 to 12: the look target for its hand-painted, layered parallax background.

Image 1 is a layout sketch taken from the game: the exact frame, layout and scale to keep. Treat it as the source for the composition, not loose inspiration. Its flat colors mean:
- Dark gray: the ground and two ledges the player walks on. Their TOP edges are where feet stand, so keep them exactly where image 1 has them, at the same heights and lengths. The lower ledge is solid down to the ground. The higher ledge is a shelf with open space underneath.
- Orange figure: the player, a small kid explorer, shown only for scale.
- Teal shape: where a big toad-like creature rests on the ground.
- Yellow-green flower with yellow moths: a glowing flower on the lower ledge, with small glowing moths circling it.
- Light gray: open for you to paint.

Paint image 1's frame as a finished concept painting of a mossy pond valley at dusk: magical, calm and inviting.

Build it from clearly separate layers of depth, like the flats of a stage set. Each layer farther back is lighter, cooler, lower in contrast, simpler, smaller in scale and more blurred, sinking into soft violet fog:
1. Sky: deep indigo #2f3060 at the top, fading through mauve #7a6596 and dusty rose #d48f8c to a warm peach glow #f5bd84 low on the horizon at the left, where the sun has just set.
2. Far: soft rounded hills and treetops in pale lilac #a08ab2, almost lost in the fog. Very blurred.
3. Middle: tall mossy trees, giant round leaves on long stalks and a still pond catching the sky's glow, in muted violet #706598, with mist lying on the water. Blurred.
4. Near, just behind the path: mossy roots, reeds, round stones and the trunk of a giant tree, in dusky purple #4d4878. Slightly soft.
5. The path, image 1's dark gray shapes, in deep slate blue #2d3050, with thick moss along every top edge in muted teal green #4f7a6a and a lit rim #86a898. The sharpest, darkest and most detailed shapes in the painting, and the only ones in crisp focus. Below the ground's top edge, its front face fills the bottom of the frame with roots and stones, darkest at the bottom edge. The lower ledge is a big mossy fallen log or flat-topped boulder resting on the ground. The higher ledge is a broad shelf fungus or mossy branch growing from the giant tree trunk in layer 4.
6. Foreground: a few big, very blurred, near-black #181a2f silhouettes of leaves, stalks and roots, ONLY at the left and right edges and the top corners, never over the middle of the frame.

Light: dusk, from the upper left. The glowing flower is the brightest point in the painting: it casts soft mint-green #99ffeb light on its ledge and the mist around it, and the moths are tiny warm yellow lights. The last warm light of the sky rims the tops of things. Nothing else glows: no other lights, sparkles, fireflies or glowing plants.

Style: hand-painted and soft, with a tactile, felt-like texture, like needle-felted wool and moss. Rounded, friendly shapes and no outlines. Wondrous and gentle, never scary. Keep the four corners calm and simple, because the game's buttons sit there.

Leave out the kid and the toad (the game adds them, so paint the ground under them normally), any creatures other than the moths, people, text, labels, interface, frames, signatures, watermarks, and carved faces or masks.

Output ONE landscape painting with exactly image 1's framing and aspect ratio. Highest native resolution.
```

**K2, key frame: deep green.** Optional.

```text
Use case: environment concept art. The key frame for a 2D side-view exploration game for kids aged 7 to 12: the look target for its hand-painted, layered parallax background.

Image 1 is a layout sketch taken from the game: the exact frame, layout and scale to keep. Treat it as the source for the composition, not loose inspiration. Its flat colors mean:
- Dark gray: the ground and two ledges the player walks on. Their TOP edges are where feet stand, so keep them exactly where image 1 has them, at the same heights and lengths. The lower ledge is solid down to the ground. The higher ledge is a shelf with open space underneath.
- Orange figure: the player, a small kid explorer, shown only for scale.
- Teal shape: where a big toad-like creature rests on the ground.
- Yellow-green flower with yellow moths: a glowing flower on the lower ledge, with small glowing moths circling it.
- Light gray: open for you to paint.

Paint image 1's frame as a finished concept painting of a mossy pond deep in an old, misty forest at dusk, in a light drizzle: hushed, magical and safe.

Build it from clearly separate layers of depth, like the flats of a stage set. Each layer farther back is lighter, lower in contrast, simpler, smaller in scale and much more blurred, sinking into soft green-teal fog, as if a camera were focused only on the path:
1. Sky: barely seen through a high canopy, a dim teal glow #2b4a4c, with one shaft of warm golden light #f2c57c slanting down from the top, left of center.
2. Far: tall trunks and canopy shapes in pale sage #7d9a8e, almost lost in the fog. Very blurred.
3. Middle: giant round leaves on long stalks, mossy trunks and a still pond, in muted teal #567470, with mist lying on the water and faint, thin streaks of rain. Blurred.
4. Near, just behind the path: mossy roots, ferns, round stones and the trunk of a giant tree, in deep teal #35504c. Slightly soft.
5. The path, image 1's dark gray shapes, in deep green-black #1f2c2b, with thick moss along every top edge in moss green #5e8a5a and a lit rim #a9c99a. The sharpest, darkest and most detailed shapes in the painting, and the only ones in crisp focus. Below the ground's top edge, its front face fills the bottom of the frame with roots and stones, darkest at the bottom edge. The lower ledge is a big mossy fallen log or flat-topped boulder resting on the ground. The higher ledge is a broad shelf fungus or mossy branch growing from the giant tree trunk in layer 4.
6. Foreground: a few big, heavily blurred, near-black #0e1514 silhouettes of leaves, stalks and roots, ONLY at the left and right edges and the top corners, never over the middle of the frame.

Light: dim, from the upper left. The glowing flower is the brightest point in the painting: it casts soft mint-green #99ffeb light on its ledge and the mist around it, and the moths are tiny warm yellow lights. The golden shaft warms the mist it passes through. Nothing else glows: no other lights, sparkles, fireflies or glowing plants.

Style: hand-painted and soft, with a tactile, felt-like texture, like needle-felted wool and moss. Rounded, friendly shapes and no outlines. Wondrous and gentle, never scary. Keep the four corners calm and simple, because the game's buttons sit there.

Leave out the kid and the toad (the game adds them, so paint the ground under them normally), any creatures other than the moths, people, text, labels, interface, frames, signatures, watermarks, and carved faces or masks.

Output ONE landscape painting with exactly image 1's framing and aspect ratio. Highest native resolution.
```

**K3, key frame: blue night.** Optional.

```text
Use case: environment concept art. The key frame for a 2D side-view exploration game for kids aged 7 to 12: the look target for its hand-painted, layered parallax background.

Image 1 is a layout sketch taken from the game: the exact frame, layout and scale to keep. Treat it as the source for the composition, not loose inspiration. Its flat colors mean:
- Dark gray: the ground and two ledges the player walks on. Their TOP edges are where feet stand, so keep them exactly where image 1 has them, at the same heights and lengths. The lower ledge is solid down to the ground. The higher ledge is a shelf with open space underneath.
- Orange figure: the player, a small kid explorer, shown only for scale.
- Teal shape: where a big toad-like creature rests on the ground.
- Yellow-green flower with yellow moths: a glowing flower on the lower ledge, with small glowing moths circling it.
- Light gray: open for you to paint.

Paint image 1's frame as a finished concept painting of a mossy pond valley at nightfall, under a moonlit sky: quiet, magical and safe.

Build it from many clearly separate layers of depth, like the flats of a stage set, with at least five rows of tall, straight tree trunks at different depths behind the path. Each layer farther back is lighter, bluer, lower in contrast, simpler and smaller in scale, sinking into soft blue-violet haze:
1. Sky: deep blue-violet #1c2046 at the top to #3e4488 lower down, with a pale moon glow #dfe3ff behind the far trees at the upper left; the moon itself is hidden.
2. Far: rows of pointed treetops and thin trunks in light periwinkle #8183c4, flat and simple, softly blurred.
3. Middle: two or three rows of tall straight trunks and a still pond reflecting the moonlight, from #5d5fa2 to #4a4c8c, each row darker than the one behind it. A little blurred.
4. Near, just behind the path: big mossy trunks, roots and round stones in #36386e. Slightly soft.
5. The path, image 1's dark gray shapes, in near-black navy #15172e, with soft moss along every top edge in cool green #3f6464 and a moonlit rim #9cc0cf. The sharpest and darkest shapes in the painting, and the only ones in crisp focus. Below the ground's top edge, its front face fills the bottom of the frame with roots and stones, darkest at the bottom edge. The lower ledge is a big mossy fallen log or flat-topped boulder resting on the ground. The higher ledge is a broad shelf fungus or mossy branch growing from one of the big trunks in layer 4.
6. Foreground: a few big, blurred, near-black #0b0c1a silhouettes of leaves and branches, ONLY at the left and right edges and the top corners, never over the middle of the frame.

Light: soft, cool moonlight from the upper left. The glowing flower is the brightest point in the painting: it casts soft mint-green #99ffeb light on its ledge and the mist around it, and the moths circling it are tiny warm yellow lights, the only warm lights in the scene. Nothing else glows: no stars, floating motes, sparkles, fireflies or glowing plants.

Style: hand-painted and soft, with a tactile, felt-like texture, like needle-felted wool and moss. Rounded, friendly shapes and no outlines. Wondrous and gentle, never scary. Keep the four corners calm and simple, because the game's buttons sit there.

Leave out the kid and the toad (the game adds them, so paint the ground under them normally), any creatures other than the moths, people, text, labels, interface, frames, signatures, watermarks, and carved faces or masks.

Output ONE landscape painting with exactly image 1's framing and aspect ratio. Highest native resolution.
```

### If it comes back close but not right

Ask your tool to edit it rather than make a new one:
- **The kid or the toad appeared:** "Keep everything else exactly as it is. Remove the kid and the toad, and paint the ground where they stood."
- **The path moved:** "Keep the painting's look. Move the ground and both ledges so their top edges sit exactly where image 1's dark gray shapes are."
- **The layers are muddled:** "Keep the layout and colors. Separate the background into distinct layers, like the flats of a stage set, with soft fog between them: each one farther back lighter, cooler, softer and simpler."
- **Busy or dark behind the path:** "Keep everything the same, but make the layers behind the path lighter and calmer, so the dark path and its mossy top edges stand out clearly."
- **Foreground over the middle:** "Move the dark foreground shapes out to the left and right edges and the top corners, and keep the middle of the frame clear."
- **Too many lights:** "Keep the glowing flower and its moths as the only lights. Remove every other glow, sparkle and glowing plant."
- **Sharp everywhere, or blurry everywhere:** "Keep only the path in crisp focus. Blur each layer behind it more the farther back it is, and blur the foreground shapes the most."
- **Too realistic or too detailed:** "Keep the composition, layout, colors and lighting exactly as they are. Change only how it's painted, to hand-painted 2D game art: simpler shapes with soft, visible brush strokes, moss as soft rounded masses instead of fine fibers, and far less small texture in the bark, roots, stones and ferns. Make the ground's front face calmer and darker toward the bottom edge. Paint the corner leaves as flat, near-black silhouettes with soft edges and no detail inside, not as blurred photographed leaves. No photographic textures, camera blur or 3D-render look."
- **Text or interface:** "Remove all text, labels, buttons and frames."

### Checks

What I'll check, and you can too with the two overlays:
- [ ] The path's top edges sit on the check overlay's cyan lines. Close is fine: layer art is made to exact sizes later.
- [ ] With the characters overlay on top, the kid and the toad read at a glance.
- [ ] Only the path is sharp, and nothing else looks like something to stand on.
- [ ] There are at least four layers behind the path, each lighter, cooler and softer than the one in front of it.
- [ ] Foreground shapes sit only at the edges and top corners, and the middle is clear.
- [ ] The flower is the brightest point, and no other light could pass for a glowmoth.
- [ ] The corners under the backpack bar, journal button, stick and buttons are calm.
- [ ] It isn't too dark: viewed small, or on a phone at half brightness, the path's edges still read.
- [ ] No characters except the moths, and no text, interface, carved faces or masks.

### Handing over

Save your keepers in `docs/references/pond-valley/` under the file names above (`test-room-k1a.png`, `test-room-k1b.png` and so on for more than one), and tell me which you like best. Then I'll:
1. lay the real kid, the toad and the check lines over it, so we can see how the characters read on it and how close the path came;
2. sample its colors layer by layer, for the fog, the ambient light and the key light;
3. write the test room's layer plan (step 3): each layer's pieces, their sizes and their prompts, for you to approve.

### Layer plan (step 3)

The pieces to paint for each layer of the test room, made from the approved key frame. Approve this before making any of them. The gray-box in the game already has every layer, with a placeholder for each piece, so each finished piece drops into its place.

**What you make and what the game makes.** You paint the pieces on the sheets below. The game makes the rest: the sky (a gradient in k1b's colors), the drifting mist, the light shaft, the floating specks of glowing dust, every glow, and each layer's blur and fog.

| Layer | Slides at | In the key frame | Made by |
| --- | --- | --- | --- |
| Sky | 0.05 | The teal gradient behind everything | The game |
| Far | 0.2 | The misty forest: tall trunks with soft crowns | Sheet W1 |
| Middle | 0.45 | Giant round leaves on stalks, mossy trunks, bushes, the pond and its far bank | Sheets W2 and W3 |
| Light shaft and mist | 0.45 and 0.6 | The warm shaft; mist lying on the pond | The game |
| Near | 0.75 | Root mounds, stones and trunks along the back of the path; its bushes and ferns sway, in a layer of their own | Sheet W4 |
| Path back | 1 | The giant mossy trunk the shelf fungus grows from | Sheet W5 |
| Path | 1 | The mossy ground, the log, the shelf fungus and stones | Sheet W6 |
| Path plants | 1 | Ferns, leaf sprigs and grass growing from the bank, swaying | Sheets W6 and W6b |
| Ground in front | 1 at the walking line, faster row by row toward the screen's bottom | Not in k1b: the forest floor running from the path toward the camera as one level floor, as in Maskborne, with stones, humps and tufts standing on it at two depths (1.12 and 1.25), the tufts swaying. Only a strip under the path stays lit; the floor sinks into near-black toward the camera, and the closest things on it are dark, blurred foliage | Sheet W8 (its pattern is in; the stones and plants standing on it still borrow W4's and W6b's) |
| Foreground | 1.4 | Dark leaves along the top edge, fronds along the bottom | Sheet W7 |

**Rules for every sheet,** on top of the pipeline's house style:
1. **Attach the key frame,** `docs/references/pond-valley/test-room-k1b.png`, as image 1. Match its painting style and colors.
2. **Crisp, in the layer's own colors.** Paint each piece in the colors its layer has in k1b (the palette above), but crisp: no blur, haze, mist wisps or glow. The game blurs each layer by its distance. Because the colors already carry k1b's mood, the game's fog stays light, for fine-tuning and time of day.
3. **Separate and complete.** Pieces spaced apart and not touching, nothing cropped by the frame, on a genuinely transparent background.
4. **One scale per sheet.** Exact sizes don't matter, since I scale each piece when I cut it out. The sizes below, in game pixels, say how big each piece ends up; the kid is 165 tall.
5. **Light from the upper left,** and nothing that glows or sparkles.

**The sheets:**

| # | Sheet | Pieces (size in the game) | Save as |
| --- | --- | --- | --- |
| W1 | Far trees (done) | 4 distant trees, each a tall straight trunk with a soft rounded crown (about 350 wide, 800 tall); 1 low, wide band of treetops (about 1200 by 300) | `w1-far.png` |
| W2 | Middle plants (done) | 3 giant round leaves on long stalks, at different tilts (leaf about 250 wide, stalk 350 to 450 long); 2 tall mossy trunks (about 80 wide, 900 tall); 2 bushes (about 360 by 200) | `w2-middle.png` |
| W3 | Pond and far bank (done) | 1 long strip of still water with soft reflections (about 1300 by 110); 1 long strip of the mossy bank behind it, with a flat bottom edge (about 1300 by 120) | `w3-pond.png` |
| W4 | Near (done) | 2 mossy root mounds (about 450 by 130); 2 bushes (300 by 200); 3 stones (130 by 85); 3 ferns (210 by 160); 1 mossy trunk with flared roots (150 wide, 1200 tall) | `w4-near.png` |
| W5 | The giant trunk (done) | 1 giant mossy trunk with flared roots, as in k1b's right edge (about 400 wide, 1150 tall), its left side plain, where the shelf fungus attaches | `w5-trunk.png` |
| W6 | Path pieces (done) | The mossy log, the low ledge (about 320 by 110); the shelf fungus, the high ledge (about 340 by 90); a long strip of ground, its mossy top edge over its dark front face (about 1000 by 450), seamless at its left and right ends; 1 small stone and 1 small fern for the front face | `w6-path.png` (the ground strip can go on its own image, `w6-ground.png`) |
| W6b | Path plants (done) | 3 fern tufts, 3 broad-leaf sprigs and 2 grass tufts, each growing from one base at its bottom edge (about 90 to 180 wide, 50 to 110 tall). Plain ground stays free of plants; these get placed on it and sway | `w6b-plants.png` |
| W7 | Foreground (done) | 3 clusters of big leaves hanging from above (about 420 by 200); 2 clusters of fronds rising from below (about 360 by 240). Flat near-black shapes with no detail inside | `w7-foreground.png` |
| W8 | The floor in front of the path (pattern done) | 1 pattern of mossy forest floor seen from straight above, seamless on all four sides, twice as wide as tall (the game uses it at about 2048 by 1024). Optional, on a second image: things that stand on it, 3 small mossy stones (about 120 by 50), 2 low mossy humps (about 360 by 120) and 3 tufts of grass and fern (about 90 wide, 55 tall) | `w8-floor.png`, and `w8-pieces.png` for the optional pieces |

**The path pieces (W6) carry the most weight.** The kid stands on them, so:
- Their tops are flat and level, with a clearly lit mossy edge. It should be a bit brighter than k1b's, so "stand here" reads at a glance.
- They're the sharpest art in the game. Use your tool's largest size, one or two pieces per image. If the ground strip comes out under 2000 px wide, upscale it 2× with an upscaler that keeps painted edges soft but clean.

Everything else gets blurred, so the tool's normal size is plenty.

**The floor in front of the path (W8) is one level floor, never steps.** It's the top of the forest floor running from the path toward the camera, as in Maskborne. The game draws it from one pattern seen from straight above: each row slides a little faster the lower it is on the screen, and the pattern grows, blurs and darkens toward the camera, so it reads as a flat floor seen from a little above. That's why the pattern has no perspective, horizon or edges of its own, and why it's seamless on every side: the game repeats it and does the perspective. Keep it calm and fairly dark: only a strip of it under the path shows lit, the path's lit edge must stay the brightest line, and below the strip the game sinks it into near-black, with dark foliage in front. The kid's lantern brings it out as the kid walks. Things standing on it (stones, humps, tufts) are separate pieces, like the path plants. The gray-box borrows W4's and W6b's, so the second image is optional. Rule 3 doesn't apply to the pattern: it fills its whole image.

**Plants are separate pieces.** Leaves, ferns and grass never get painted into the ground or banks: they're placed on them, so they can sway, and nothing repeats like wallpaper. Each one grows from a single flat base at its bottom edge, where it's held while it sways.

**What I do with them:** cut each piece out, scale it to its size, save it in its layer's folder (`field-notes-starter/art/world/pond_valley/source/test_room/<layer>/`), bake the blur, and swap it into the backdrop scene in place of its placeholder. The path pieces replace the gray-box ground and ledges. The ledges' collision shapes don't change, so the art has to match their tops. Then you check it all in the editor.

#### Layer prompts

Every prompt attaches the approved key frame, `docs/references/pond-valley/test-room-k1b.png`, as image 1.

**W1, far trees.**

```text
Use case: game background art. Separate pieces for one layer of a 2D side-view parallax background; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY these separate pieces for the FAR layer, the misty forest deep in image 1's background, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame:
1-4. Four distant trees, each a tall, straight, slender trunk with a soft, rounded crown on top, in four different heights and crown shapes. Each about twice as tall as its crown is wide.
5. One low, wide band of distant treetops, like a far tree line, with a flat bottom edge, about four times as wide as it is tall.

Colors as image 1's far forest: muted, misty teal-greens close to #467466 and #487564, all close in value, since distance flattens them. Paint them crisp and clean: no blur, haze, fog, mist or glow on or around them; the game adds the haze and blur. Light from the upper left.

Genuinely transparent background. No ground, sky, scenery, characters, text, labels or frames. Highest native resolution.
```

**W2, middle plants.**

```text
Use case: game background art. Separate pieces for one layer of a 2D side-view parallax background; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY these separate pieces for the MIDDLE layer, the giant plants and trees around the pond in image 1, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame:
1-3. Three giant round leaves on long, thin stalks, like the ones in image 1, each seen from the side with its leaf tilted a little differently. The stalks are about one and a half times as long as the leaves are wide, ending in a clean cut at the bottom.
4-5. Two tall, straight mossy tree trunks, slender, about ten times as tall as they are wide, ending cleanly at the top and bottom.
6-7. Two low, rounded bushes, about twice as wide as they are tall, with flat bottoms.

Colors as image 1's middle layer: muted teal-greens close to #3b6558 for the leaves and #3d6a5b for the trunks. Paint them crisp and clean: no blur, haze, fog, mist or glow on or around them; the game adds the haze and blur. Light from the upper left.

Genuinely transparent background. No ground, water, sky, scenery, characters, text, labels or frames. Highest native resolution.
```

**W3, pond and far bank.**

```text
Use case: game background art. Separate pieces for one layer of a 2D side-view parallax background; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple shapes, muted colors, no outlines.

Paint ONLY these two separate pieces for the MIDDLE layer, both long, flat horizontal strips at the same scale, one above the other with a clear gap, each complete with nothing cropped by the frame:
1. A long strip of still pond water seen from the side, like the pond in image 1: about twelve times as wide as it is tall, with soft, dim reflections of trees and a few gentle ripples. No sparkles, glints or bright spots.
2. A long strip of the low mossy bank behind the pond: a gently bumpy mossy top edge and a flat bottom edge, about ten times as wide as it is tall.

Colors as image 1: the water close to #457668, the bank a slightly darker teal-green. Paint them crisp: no mist, haze, fog or glow; the game adds the mist. Light from the upper left.

Genuinely transparent background. No sky, trees, scenery, characters, text, labels or frames. Highest native resolution.
```

**W4, near.**

```text
Use case: game background art. Separate pieces for one layer of a 2D side-view parallax background; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY these separate pieces for the NEAR layer, the plants and stones just behind the path in image 1, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame:
1-2. Two low, mossy root mounds, wide and rounded, with roots arching out, about three times as wide as they are tall, flat at the bottom.
3-4. Two rounded bushes, a little wider than they are tall, flat at the bottom.
5-7. Three mossy stones of different sizes, flat at the bottom.
8-10. Three ferns, each a fan of fronds from one base, a little wider than tall.
11. One mossy tree trunk with flared roots at the bottom, about eight times as tall as it is wide.

Colors as image 1's near layer: muted greens close to #366056 and #355240, with soft lighter moss where light from the upper left falls. Paint them crisp and clean: no blur, haze, fog or glow.

Genuinely transparent background. No ground strip, sky, scenery, characters, text, labels or frames. Highest native resolution.
```

**W5, the giant trunk.**

```text
Use case: game background art. One piece for a 2D side-view parallax background; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY the giant mossy tree trunk at image 1's right edge, as one complete piece seen from the side, nothing cropped by the frame: a huge trunk, about three times as tall as it is wide, rising from wide, flared roots that spread at the bottom, with soft moss and bark, lit from the upper left. Leave its LEFT side plain bark and moss, with no branch or fungus there: a shelf fungus will be attached there separately. Its top simply ends, cleanly.

Colors as image 1's trunk: muted greens and browns close to #395140, with lighter moss where the light falls. Paint it crisp and clean: no blur, haze, fog or glow.

Genuinely transparent background. No shelf fungus, ground, scenery, characters, text, labels or frames. Highest native resolution, as tall as the image allows.
```

**W6, path pieces.** If the long ground strip doesn't fit well with the other pieces, make it on its own image as `w6-ground.png`.

```text
Use case: game art for the walkable ground of a 2D side-view platformer. Separate pieces; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines. These pieces are what the player walks on, so they are the crispest, clearest art in the scene.

Paint ONLY these separate pieces, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame:
1. The mossy fallen log from image 1, seen from the side, about three times as wide as it is tall. Its top is flat and level, covered in moss with a clearly lit top edge.
2. The shelf fungus from image 1, seen from the side, about four times as wide as it is tall. Its top is flat, level and mossy, with a clearly lit edge; its right end is cut straight, where it meets a tree trunk.
3. A long strip of the mossy ground from image 1, about twice as wide as it is tall: a flat, level mossy top edge, clearly lit, over the ground's dark front face, which darkens toward the bottom and holds only a few faint roots and leaves. The strip is seamless: its left and right ends match, so copies placed side by side join without a visible seam.
4-5. One small mossy stone and one small fern for the ground's front face.

Colors as image 1: the moss on the tops close to #88aa72 and #90ba83, lit a little brighter than in image 1; the ground's front face close to #1e3931, darkening to #172f2b; the log's side close to #415444; the shelf's underside close to #60634f. Light from the upper left. Crisp and clean: no blur, haze, fog or glow.

Genuinely transparent background. No sky, scenery, characters, text, labels or frames. Highest native resolution.
```

**W6b, path plants.** Optionally attach the fern already in the game, `field-notes-starter/art/world/pond_valley/source/test_room/path_plants/fern.png`, as image 2. Then add this after the prompt's "Image 1" paragraph: "Image 2 is a fern already in the game: match its painting style, colors and amount of detail, so the new plants belong beside it."

```text
Use case: game art for plants growing on the walkable ground of a 2D side-view platformer. Separate pieces; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY these separate small plants, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame. Each one grows from a single base at its bottom edge, cut flat there, as if rooted in the ground:
1-3. Three fern tufts, each a fan of fronds from one base, in different sizes, a little wider than tall.
4-6. Three sprigs of broad, rounded leaves on short stems, different from each other, about as tall as they are wide.
7-8. Two tufts of soft grass blades, wider than tall.

Colors as the plants on image 1's mossy ground: muted greens a little lighter than the ground's dark front face (#1e3931), close to #3e6b55 with lighter tips where light from the upper left falls. Crisp and clean: no blur, haze, fog or glow, and nothing sparkly.

Genuinely transparent background. No ground, stones, scenery, characters, text, labels or frames. Highest native resolution.
```

**W7, foreground.**

```text
Use case: game background art. Separate pieces for the foreground layer of a 2D side-view parallax background, which passes in front of everything; production art, not a scene.

Image 1 is the approved key frame of this scene: match the dark leaf shapes at its corners. Treat it as the source, not loose inspiration.

Paint ONLY these separate pieces, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame:
1-3. Three clusters of big, broad leaves hanging down from above, each from a short stem at its top edge, about twice as wide as they are tall.
4-5. Two clusters of fern fronds rising from below, each from a base at its bottom edge, a little wider than they are tall.

Paint them as flat, near-black silhouettes close to #1a322d, with crisp edges and no detail, texture or highlights inside. The game blurs and darkens them.

Genuinely transparent background. No scenery, characters, text, labels or frames. Highest native resolution.
```

**W8, the floor in front of the path.** Two images: the pattern (`w8-floor.png`), and optionally the pieces that stand on it (`w8-pieces.png`).

```text
Use case: a seamless, tileable ground texture for a 2D game: the mossy forest floor seen from straight above, which the game repeats and lays in perspective itself. Production art, not a scene.

Image 1 is the approved key frame of this scene: match its painting style, colors and light. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONE pattern that fills the whole image, twice as wide as it is tall: soft moss in gently varied greens, with darker soil showing between low clumps, a few small pebbles, a few thin roots and a few fallen leaves, all small and spread evenly, with no large shapes, paths or focal points. Seen from straight above: no perspective, horizon, sky, or side views of anything. It must be seamless: its left edge continues into its right edge and its top into its bottom, so copies placed side by side or above each other join without a visible seam.

Colors as the shaded mossy ground in image 1, calm and fairly dark: moss close to #3e6b55 and #2f5444, soil close to #1e3931, the lightest moss no brighter than #577a5c. Soft light from the upper left, with only gentle shading. Crisp and clean: no blur, haze, fog, glow, sparkles or bright spots.

No characters, objects standing up, text, labels or frames. Highest native resolution.
```

The optional pieces:

```text
Use case: game background art. Separate pieces that stand on the forest floor in front of the walkable path of a 2D side-view game; production art, not a scene.

Image 1 is the approved key frame of this scene: the exact painting style, colors and light to match. Treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY these separate pieces, seen from the side, all at the same scale, spaced apart and not touching, each complete with nothing cropped by the frame, each with a flat base at its bottom edge where it sits on the ground:
1-3. Three small, low mossy stones, wider than tall.
4-5. Two low, rounded mossy humps with roots arching out, about three times as wide as they are tall.
6-8. Three small tufts of soft grass and fern, each growing from one base, wider than tall.

Colors as the mossy ground in image 1's lower half: muted greens close to #3e6b55, a little lighter where light from the upper left falls, darker toward their bases. Crisp and clean: no blur, haze, fog or glow; the game blurs and darkens them by distance.

Genuinely transparent background. No ground, sky, scenery, characters, text, labels or frames. Highest native resolution.
```

#### If a sheet comes back close but not right

Ask your tool to edit it rather than make a new one:
- **Pieces sit in a scene, or on a background:** "Keep the pieces exactly as they are. Remove everything else: a genuinely transparent background."
- **Hazy or blurred:** "Keep the pieces' shapes and colors. Make them crisp and clean: no blur, haze, fog, mist or glow."
- **Too realistic or detailed:** "Keep the pieces. Paint them in image 1's soft, simple, painterly style, with less small texture."
- **Cropped or touching:** "Show every piece whole, with clear space around it."
- **The ground strip's ends don't match:** "Keep the strip. Make its left and right ends match, so copies placed side by side join without a seam."
- **The floor pattern has seams, perspective or big shapes:** "Keep the style and colors. Make it one even pattern seen from straight above, seamless on all four sides, with no perspective, horizon or large shapes."

#### Checks

- [ ] Every piece is complete and separate, on a clean transparent background.
- [ ] Crisp, with no blur, haze, fog or glow.
- [ ] Colors and painting style match k1b's layer.
- [ ] The log, the shelf fungus and the ground have flat, level tops with a clearly lit mossy edge.
- [ ] Nothing glows or sparkles, so nothing could pass for a glowmoth.
- [ ] The foreground pieces are flat near-black shapes.
- [ ] The floor pattern is seen from straight above, seamless on all four sides, calm and fairly dark, with no big shapes or bright spots.

#### Handing over

Save each sheet in `field-notes-starter/art/world/pond_valley/source/test_room/sheets/` under its name above. Godot skips that folder. Tell me which are in, and I'll cut, scale, bake and place them, layer by layer, starting with whichever you finish first.

### The mural doorway (D1 and sheet W9)

The doorway the kid arrives through and goes home by (GDD: The prototype's start and end) stands on the cliff at the room's left end. It's in the game now as a placeholder drawn with outlines, which doesn't match the painted world. Its art comes in two steps, like the scene's: a concept painted into the scene, to agree on the look, then its pieces.

**What it is.** One of the ancients' mural doorways, the paths between the worlds and the treehouse. This is the valley's end of one: an arch the ancients built here, in their materials (carved wood, woven rope, shell mosaics and moss). Inside the arch, instead of an opening, is a mural: their painting of where all the worlds meet. The great tree stands in the middle, its lanterns (the beacons) in its branches, and paths flow in to its roots from small glimpses of the worlds around the mural's edge, braiding together like streams joining a river, with the migration traveling along them. The kid walks into the mural to go home. No real animals, anywhere (GDD: invented creatures): the arch's carvings are the ancients' abstract signs, and the travelers on the paths are invented creatures, small and simple, like no real animal. The world glimpses stay small and simple, a color and a few shapes each, since which worlds the game has is still open; the pond, the first, is the only one shown clearly.

**What the game does.** The glow is the game's: the mural's light, its soft halo, and the warm light it throws on the ground and the kid. So is its energy: light flowing along the mural's paths into the tree and a slow, shimmering haze over it, so the painting looks alive. That moves, so it can't be painted in: the art paints the mural plain, and the game adds the energy over it once the pieces are in. The doorway flares when the kid arrives or leaves, and breathes softly the rest of the time.

**Size.** In the game the doorway is about 210 wide and 280 tall, its foot on the cliff's mossy top edge. The kid (165 tall) walks into it, so its opening is about 140 wide and 240 tall. Keep its shapes big and simple: at that size, fine carving turns to noise.

| # | Image | What | Save as |
| --- | --- | --- | --- |
| D1 | Concept | The doorway painted into the scene, in place of the template's violet arch | `docs/references/pond-valley/mural-door-d1.png` |
| W9 | Pieces | The doorway's frame with its opening empty, and its mural on its own | `w9-doorway.png`, in the sheets folder |

Approve D1 before making W9, as with the key frame.

#### D1, the concept

Attach `docs/references/pond-valley/templates/mural-door-16x9.png` as image 1: the game's own frame of the cliff at 2x, with the kid beside a flat violet arch where the doorway stands. Make several tries and keep the best. For a different take, swap the words between "Paint a mural doorway" and "Its two posts" for one of the alternatives below the prompt.

```text
Use case: environment concept art; an edit of image 1. Image 1 is a frame from a 2D side-view exploration game for kids: a dim, deep green forest valley, with a child explorer standing on a mossy cliff top beside a flat violet arch.

Paint a mural doorway in place of the flat violet arch, filling exactly its place and size, its foot standing on the mossy ground: an arched doorway built long ago by a vanished people of naturalists, made of old, weathered, carved wood. Its two posts are bound with bands of woven rope and set on a low step of flat mossy stones; along the arch run small carved abstract signs (spirals, curls and round marks) and a row of tiny inlaid shells. No real animals anywhere. Moss and a few small ferns grow on its top and at its feet, and a thin root curls over one side. Inside the arch, where an opening would be, is a painted mural on old plaster, showing where all the worlds meet: a great tree in the middle with small lanterns hanging from its branches, and several winding paths flowing in to its roots from small round glimpses of other worlds set around the mural's edge, braiding together like streams joining a river. One glimpse is a green pond under giant round leaves; the others are simple, each in its own color (teal blue, warm gold, pale white, deep violet), a few soft shapes each. Each path is a band in its world's color. Along the paths travel a few tiny invented creatures, round and simple, with bubbles on their backs, fan tails or leaf-like wings, clearly made up and like no real animal. Muted dusk colors overall. The mural is a little lighter than its surroundings.

Paint it in exactly image 1's style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines. It is crisp, as sharp as the mossy ground it stands on, and lit from the upper left like the scene. Nothing glows: no glow, halo, light rays, sparkles or bright dots; the game adds its glow.

Keep everything else in image 1 exactly as it is: the child, the ground, the forest and the framing. Leave out text, letters, labels, watermark, signature, interface and any other characters. Output ONE landscape image with exactly image 1's framing and aspect ratio.
```

**D1, a second pass.** When a try comes close, edit it rather than starting over. The first try, `docs/references/pond-valley/mural-door-d1a.png`, came close: its doorway was right, but its carvings and mural showed real animals (deer, birds), and its mural was a single spiral rather than many worlds meeting. Attach it as image 1:

```text
Use case: an edit of image 1, environment concept art for a 2D side-view exploration game for kids. Keep image 1 exactly as it is: its framing, the forest, the child, the ground, and the doorway's frame with its posts, rope bands, moss, ferns, shells and stone step. Change only these two things:

1. No real animals anywhere. Replace the carved animals on top of the arch with simple carved abstract signs: spirals, curls and small round marks.

2. Repaint the mural inside the arch to show where all the worlds meet. The great tree stays in the middle, with its small lanterns hanging from its branches. Several winding paths flow in to its roots from small round glimpses of other worlds set around the mural's edge, braiding together like streams joining a river. One glimpse is a green pond under giant round leaves; the others are simple, each in its own color (teal blue, warm gold, pale white, deep violet), a few soft shapes each. Each path is a band in its world's color. Along the paths travel a few tiny invented creatures, round and simple, with bubbles on their backs, fan tails or leaf-like wings, clearly made up and like no real animal.

Keep the mural flat and painterly in muted dusk colors, a little lighter than its surroundings, lit from the upper left. Nothing glows: no glow, halo, light rays, sparkles or bright dots; the game adds the mural's glow and energy. Same style as image 1: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines. Leave out text, letters, labels, watermark and interface. Output ONE landscape image with exactly image 1's framing and aspect ratio.
```

If the travelers still look like real animals, edit again: "Keep everything. Remove the creatures on the paths; keep the paths."

Alternatives for the doorway itself:
- **Grown:** "Paint a mural doorway in place of the flat violet arch, filling exactly its place and size, its foot standing on the mossy ground: an arched doorway the ancients grew from two old roots that curve up from the ground and meet overhead, smoothed and carved."
- **Stone and wood:** "Paint a mural doorway in place of the flat violet arch, filling exactly its place and size, its foot standing on the mossy ground: an arched doorway of old mossy stones fitted together, with a carved wooden lintel."

#### W9, the pieces

Attach the approved concept (D1) as image 1.

```text
Use case: game art for one prop on the walkable path of a 2D side-view game. Separate pieces; production art, not a scene.

Image 1 is the approved concept: the mural doorway standing on the cliff. Match its design, painting style, colors and light exactly; treat it as the source, not loose inspiration. Paint in its style: soft, painterly brushwork, simple rounded shapes, muted colors, no outlines.

Paint ONLY these two separate pieces of that doorway, seen straight on, at the same scale, side by side with a clear gap, each complete with nothing cropped by the frame:
1. The doorway's frame: the arch, its posts, rope bands, carvings, shells, moss and the stone step, with a flat bottom edge where it stands. The opening inside the arch is EMPTY and genuinely transparent: no mural, wall, sky or anything behind it.
2. The mural alone: the painting that fills the doorway's opening, shaped like the opening (rounded top, flat bottom) and a little larger than it on every side, so it can sit behind the frame.

Crisp and clean: no blur, haze, glow, halo, light rays or sparkles; the game adds the glow. Lit from the upper left.

Genuinely transparent background. No ground, scenery, characters, text, labels or frames. Highest native resolution.
```

#### If the doorway comes back close but not right

Ask your tool to edit it rather than make a new one:
- **The frame's opening isn't empty:** "Keep the frame exactly as it is. Make the opening inside the arch genuinely transparent."
- **It glows:** "Keep everything. Remove every glow, halo and light ray."
- **Too detailed to read small:** "Keep the design. Simplify the carvings into a few bold shapes."
- **Outlined like a cartoon:** "Keep the design. Paint it with soft edges and no outlines, like image 1's forest."

#### Doorway checks

- [ ] D1 sits in the scene: its style, light from the upper left, the kid and the forest untouched.
- [ ] Nothing glows, so nothing could pass for a glowmoth, and the game's glow has room.
- [ ] Its shapes read at game size: the doorway is about 280 px tall, the kid 165.
- [ ] W9's frame has a truly empty opening and a flat base, and the mural covers the whole opening.

#### Handing over the doorway

Save D1 in `docs/references/pond-valley/` and W9 in the sheets folder above, and tell me. I'll cut both pieces, scale them to size and keep them sharp at 2x like the path's art. Then I'll swap them into `scenes/mural_door.tscn` in place of the placeholder, and fit the way in and the glow to the new opening.
