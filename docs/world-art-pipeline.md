# World art pipeline

This is how a scene's world art goes from a mood to layered, moving art in the game: its background, the path the kid walks on, and anything in front of it. Each world gets a spec in `docs/worlds/`; the first is the [pond valley's](worlds/pond-valley.md). Characters and creatures have their own: the [naturalist art spec](naturalist-art-spec.md) and the [creature art pipeline](creature-art-pipeline.md).

## How the game builds a scene

A scene is a stack of flat painted layers at different distances, like the flats of a stage set. A layer's distance decides how fast it slides as the camera follows the kid, how blurred it is and how much fog covers it, so depth always reads the same way. In the game, each layer is a `DepthLayer` (a `Parallax2D`) under the scene's `Backdrop`.

| Layer | What's in it | Slides at | Blur | Fog | Lit by glows |
| --- | --- | --- | --- | --- | --- |
| Sky | Its gradient, the sun's or moon's glow, clouds | 0.05 | Soft already | It's the fog's color | No |
| Far | Hills, distant treetops | 0.2 | Strong (7 px) | Heavy | No |
| Middle | Trees, big leaves, water | 0.45 | Medium (4 px) | Medium | No |
| Mist | Soft bands of mist that drift on their own | 0.6 | Soft already | None | No |
| Near | Roots, reeds, stones and trunks just behind the path | 0.75 | Slight (1.5 px) | Light | Yes |
| Path back | Whatever the path rests on or grows from, such as the trunk the high ledge sticks out of | 1 | None | None | Yes |
| Path | The ground and ledges the kid walks on | 1 | None | None | Yes |
| Ground in front | The floor running from the path toward the camera, drawn by the game as one level floor from a pattern seen from above, and the stones and plants standing on it | 1 at the walking line, faster row by row toward the screen's bottom (about 1.3) | Grows toward the camera | Only a strip under the path stays lit; it sinks into near-black toward the camera | Yes |
| Foreground | Leaves along the top edge, fronds along the bottom edge | 1.4 across | Heaviest (12 px) | Darkened to near black | No |

"Slides at" is a layer's speed across the screen compared with the path's. Blur is in game pixels. These are the test room's values, tuned in the game. The top foreground stays pinned to the top of the screen, so when the kid bounces, hanging leaves don't drop into the middle of the view; the bottom foreground moves up and down with the ground. The ground in front of the path is one level floor: each row slides at its own speed, faster the lower it is on the screen, and its pattern grows, blurs and darkens toward the camera, so it reads as a floor seen from a little above, not as steps. Only a strip of it under the path stays lit: it sinks into near-black toward the camera, and the closest things standing on it are dark, blurred foliage in front of that strip, as in Maskborne. Things standing on it go in layers whose speed matches the row they stand on, so they stay put on it, and they're short enough never to reach the walking line, so they never cover the kid's feet.

The game adds the rest, so the art leaves it out:
- **Blur,** baked into each layer's pictures by `tools/world_art/bake_layers.py`, by the layer's distance. Blurring live would cost phones a full-screen pass per layer every frame.
- **Fog,** mixed in live, so dawn, day, dusk and night can repaint the same art, and a world can change color as it heals.
- **Every light and glow,** as 2D lights and halos drawn by the game.
- **Movement:** mist drifting between layers, motes, spores or rain, and plants swaying in the wind. Plants are separate pieces in layers of their own at the same depth, so stones, ground and logs stay still.

So layer art (step 4) is painted crisp, in the colors the key frame gives its layer, but without blur, mist or glows, while the key frame (step 2) shows the finished look. The game's fog then only fine-tunes a layer and repaints it for time of day.

Far layers ignore the room's lights, but they follow its ambient light. Darken or tint the room's ambient and the whole scene darkens or tints with it, backdrop included. Layers next to the path take every light, like the path.

## The steps

| Step | Who | What | Where it goes |
| --- | --- | --- | --- |
| 1. Mood and templates | You set the mood, I make the templates | The world's mood and palette (from the GDD and the art concept canvas), and template images of each scene made from the game | `docs/worlds/<world>.md`, `docs/references/<world>/templates/` |
| 2. Key frame | You make it, I check it | One finished painting of the scene over its layout guide: the look target | `docs/references/<world>/` |
| 3. Layer plan | I write it, you approve it | The scene's layers, the pieces to paint for each, their sizes, the colors sampled from the key frame, and prompts | `docs/worlds/<world>.md` |
| 4. Layer art | You make it, I check it | Each layer's pieces: sharp, fog-free, on transparent backgrounds | `field-notes-starter/art/world/<world>/source/` |
| 5. Build | Me | The layers in the scene, with baked blur, fog, light, mist, particles and sway | `field-notes-starter/art/world/<world>/`, the scene |
| 6. Review | You, then me | You tune it in the editor, then we commit | |

Two checkpoints save the most rework:
- **Approve the key frame before anything else.** It's where the mood is set, so it's the cheapest place to change it. Every layer image is made with it attached.
- **Approve the layer plan before painting layers.** It fixes the list of pieces, so none has to be made twice.

## House style

These rules keep the world readable for kids and let the characters stand out:
- **Hand-painted, soft and tactile,** like felted wool and moss, with rounded, friendly shapes and **no outlines**. Outlines belong to the kid, creatures and items, which helps kids tell what's alive or usable from the world around it.
- **Light from the upper left,** like the characters.
- **Sharp means touchable.** Only the path is in crisp focus, so anything sharp and lit is something to stand on or tap, and anything soft is scenery.
- **Ground looks solid, and what looks solid is solid.** The path is the darkest, crispest shape in the scene, with a lit top edge. Nothing else may look like something to stand on. A wall, cliff or trunk the kid walks past goes behind the kid, in the path-back layer, never on the path. So does anything a ledge rests on or grows from: that layer moves with the path, and in a slower one the ledge would slide off it as the camera moves. The ground in front of the path is the floor's top running toward the camera, never a ledge, wall or steps below the path: that read as a ditch.
- **Foreground at the edges.** Foreground shapes stay at the left and right edges and the top corners, clear of the kid, creatures and their "?" buttons.
- **Plants are pieces, not painted in.** Leaves, ferns and grass are separate pictures placed on the ground and banks, so they can sway and nothing repeats like wallpaper. Ground and bank pictures stay plain. Sway stays slow and small, since kids read quick movement as something alive.
- **Glows are the game's.** No painted glows, pools of light, sparkles or glowing plants in layer art; the key frame may show them, as the target. Nothing in the background may look like a glowmoth, since glowmoths are puzzle pieces.
- **Calm corners.** The backpack bar and the journal button sit over the top corners, and the stick and the Jump and Use buttons over the bottom corners. Keep those areas simple.
- **Not too dark.** The path's edges must read on a phone at half brightness. Dark scenes keep a warm light nearby, since very dark scenes can feel spooky to young kids.
- **Original.** References set principles, never designs to copy. Don't attach other games' screenshots to prompts: tools copy them too literally, HUDs and watermarks included. The prompts say in words what to take from them.

## Sizes

- The game's frame is 1280×720, and world art is made at twice that: 2560×1440 for one frame. The kid is 165 px tall in the game (330 px at 2×), about a quarter of the frame's height.
- The camera frames the kid low, as in Maskborne: with the kid on the ground, the walking line sits three quarters of the way down the frame, so most of the frame is the world above and around them.
- Screens vary: phones show up to a third more width, and iPads a third more height. Key frames are 16:9, or 3:2 with more above and below; layer art covers the extra.
- The camera follows the kid, so a scene is usually wider than one frame. Layers farther back slide less, so they need less width than the path. The layer plan gives each layer's size.
- Farther is smaller: a layer that slides at 0.5 shows things at about half the size they'd be on the path.
- Layer art is painted at 2× but baked at game size, since the blur removes fine detail anyway. Only the path's art stays at 2×.

## Templates

For each scene I make these from the game itself, rendered in Godot by `tools/world_art/`, so the layout and scale are exact:

| Template | What it is | How to use it |
| --- | --- | --- |
| Layout guide (16:9 and 3:2) | The game's frame as flat shapes: the path in dark gray, the kid in orange for scale, creatures and key objects in their own colors, and the rest light gray, open for painting | Attach it to the key frame prompts |
| Check overlay | Transparent: the path's top edges (cyan), the HUD and controls (pink) and the kid's height | Lay it over a result to check the layout |
| Characters | Transparent: the real kid and creatures at their spots, lit as in the game | Lay it over a result to see how they read on it |

To lay one over a result, use any editor with layers (Photopea is free in a browser), or give me the result and I'll do it. If a scene's layout changes, I remake its templates.

## Folders

```
docs/worlds/<world>.md                          the world's spec: mood, scenes, layer plans and prompts
docs/references/<world>/templates/              templates made from the game
docs/references/<world>/                        key frames, with rejected attempts in rejected/
field-notes-starter/art/world/<world>/source/<scene>/<layer>/   layer art as made: sharp, at 2x (step 4); Godot skips it
field-notes-starter/art/world/<world>/<scene>/<layer>/          the same pictures with their blur baked in, at game size
field-notes-starter/scenes/backdrops/<scene>_backdrop.tscn      the scene's depth layers, instanced in the scene
```

Folder names use hyphens in `docs/` (`pond-valley`) and underscores inside the game project (`pond_valley`), as the creatures' do.

## Prompt kit

Each world's spec writes its prompts out in full, in the detailed form that worked best with your tool for the kid's and the toad's art: each one gives every attached image's role, says what to keep and what to change, and lists everything to leave out.

**Patterns:**
- Key frame: `Use case: environment concept art. [What the game is.] Image 1 is a layout sketch taken from the game: [what each flat color means]. Paint [the scene and its mood]. Build it from clearly separate layers of depth, like the flats of a stage set: [each layer, its contents and colors]. Light: [where it comes from, what glows]. Style: [the house style]. Leave out [characters, text and so on]. Output ONE landscape painting with exactly image 1's framing and aspect ratio.`
- Layer pieces (the layer plan fills it in): `Use case: game background art for one parallax layer. Image 1 is the approved key frame: the look, colors and painting style to match. Paint ONLY [the pieces] for the [layer] layer, separate and not touching, each complete, in crisp focus, with no fog, glow or pool of light, lit from the upper left, on a genuinely transparent background.`

**Avoid** (if your tool takes a negative prompt): text, watermark, signature, interface, frame, border, outlines, characters, people, glowing dots, sparkles, extra platforms.

**Tips:**
- Make several tries and keep the best. When one comes close, ask your tool to edit it rather than starting over.
- If your tool supports a fixed seed or a style reference, reuse it across a scene's images.
- If the layers come out muddled, ask for "separate layers, like the flats of a stage set, with soft fog between them".
