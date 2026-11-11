# Creature art pipeline

This is how a creature goes from a design idea to a rigged, lit and animated creature in the game. Every creature goes through the same six steps. Each one gets its own spec in `docs/creatures/`; copy the [Bubble Toad's](creatures/bubble-toad.md) to start a new one. Its images live in fixed places (see Folders) so the tools can find them.

The naturalist went through an earlier version of these steps. Its [art spec](naturalist-art-spec.md) uses the same style rules.

## The steps

| Step | Who | What | Where it goes |
| --- | --- | --- | --- |
| 1. Design | You | The creature's GDD entry (what it does and how it reacts), plus design concepts painted any way you like | `docs/GDD.md`, `docs/references/<creature>/` |
| 2. Concept pack | You make it, I check it | A model sheet, an expression sheet and key pose sheets, all in the game's style | `docs/references/<creature>/` |
| 3. Parts plan | I write it, you approve it | The creature's spec: size, palette, proportions, parts, rig plan and prompts | `docs/creatures/<creature>.md` |
| 4. Parts | You make and trace them, I check them | Parts sheets, traced to SVG | `field-notes-starter/art/creatures/<creature>/source/` |
| 5. Build | Me | Rig pictures, lighting maps, the rig in the creature's scene, game-drawn effects and first-pass animations | `art/creatures/<creature>/rig/`, `scenes/creatures/<creature>.tscn` |
| 6. Review | You, then me | You nudge it in the editor, I fold your nudges in, and we commit | |

Two checkpoints save the most rework:
- **Approve the model sheet before anything else.** It's where the painted concept turns into the game's look, so it's the cheapest place to fix the design. Every later image is made with it attached.
- **Approve the parts plan before making parts.** It fixes the list of pieces, so no sheet has to be made twice.

## House style

Every image in steps 2 and 4 follows these rules, the same as the naturalist's, so creatures and the kid look like they belong in one game:
- **Crisp line art with flat cel shading.** One dark outline (`#211a15`) of even weight around each shape. Each material gets a base tone plus one shadow and one highlight, with hard edges between them. The game's lights add the soft, rounded shading, and I match the outline's weight to the kid's when fitting.
- **No effects.** No glow, halo, drop shadow, ground shadow, blur, texture or noise. Anything see-through or glowing, such as a bubble, a glow or a sparkle, is made by the game, so it can move and takes the scene's light.
- **Side view, facing right, light from the upper left.** A head may turn toward the viewer if the design calls for it, as the Bubble Toad's does, but every image keeps the same angle.
- **Flat background:** solid `#00FF00`, another flat color the creature never uses, or transparent. No ground or scenery.
- **One design.** When making the model sheet, attach the design concepts plus `docs/references/naturalist-style-reference.png`, the kid's finished art, as a style example, so every creature matches the kid's lines and shading. Attach the approved model sheet when making every image after it.
- **No text,** except a small number under each pose or head.

## Step 2: the concept pack

The pack has three kinds of image. They're references, not game art, so they stay as PNG and don't need tracing.

| Image | What it shows | What I use it for |
| --- | --- | --- |
| Model sheet | The whole creature in its rest pose, with every limb and feature visible and nothing cropped or hidden. If it has more than one body state (the toad's deflated and inflated), one pose per state, side by side at one scale. | The design and proportions every part is fitted to, where the joints go, and the creature's size in the game |
| Expression sheet | The head alone in each expression its reactions need, all at one size and angle, in a grid. Only for creatures whose face acts. | Which face pieces to cut, and how they combine |
| Key pose sheets | One sheet per group of reactions: 3–7 full-body poses, numbered in order, two to four to a row, at the model sheet's scale | The key poses of each animation |

**Ask for one head that never changes.** If the expression sheet's prompt says that only the eyes, lids, mouth and lips change from head to head, and the heads come out identical everywhere else, the sheet is also a parts sheet. I cut the head and the face swaps straight from it, so no separate head or face sheet is needed. The Bubble Toad's sheet worked this way. Such a sheet goes in the creature's `source/` folder, and it stays a PNG so the heads keep lining up.

A creature's reactions decide which expressions and poses it needs. `creature.gd` plays `idle`, `curious`, `tell`, `refuse` and `eat`, and rules add their own, such as Bouncy's `squish` and `bounce`. The creature's spec lists them all.

## Step 3: the creature's spec

From the concept pack I write `docs/creatures/<creature>.md`. It holds:
- its design decisions and its size in the game, checked against the kid (about 165 px tall, jumping 120 px) wherever the kid climbs on it or reaches it;
- the palette, sampled from the concepts;
- proportions, measured from the model sheet;
- the parts list, sheet by sheet, including which pieces are swaps (extra pictures, such as a closed eye, hidden at rest, that animations show in place of the default);
- the rig plan: bones, layer order, and what the game draws instead of art;
- the reactions and the poses behind each one;
- ready-to-paste prompts for every image.

## Step 4: parts

On top of the house style, parts sheets follow four rules:
1. **Separate and complete.** Draw each part on its own and finish it all the way, including the bits that are usually hidden. They show when the creature moves, and through anything see-through.
2. **Limbs straight.** The rig bends and folds them, and a bent drawing can't be straightened. Draw chunky limbs in pieces (thigh, shin, foot) with round ends that overlap at the joints.
3. **One scale per sheet,** as close as possible to the model sheet's, with space between the parts.
4. **Big.** Use your tool's largest size and put only a few parts on each image.

Then:
1. Trace each sheet to SVG. Vectorizer.AI works best on cartoon art; Inkscape's Trace Bitmap with about 16 colors is free. Check the trace at 400% for merged shapes, wobbly lines and specks.
2. If your vector tool lets you, name each part's group in the SVG (`head`, `eye`, and so on). Otherwise I'll split them.
3. Put the SVGs in the creature's `source/` folder with the raw PNGs beside them, and rejected attempts in `source/rejected/`. Godot skips `source/` because it holds a `.gdignore` file.

Checklist before handing parts over:
- [ ] Edges stay crisp at 400%: no halo, color fringe or specks.
- [ ] One outline color and an even weight, with no gaps.
- [ ] Colors match the creature's palette.
- [ ] Every part is complete; nothing is cropped or overlapping.
- [ ] Limbs are straight, and everything faces right, lit from the upper left.

## Step 5: build

What I do with the parts:
1. **Fit** each part over the model sheet (a paste-up) and set the creature's size in the game. You check the paste-up.
2. **Cut** each part into its own SVG picture in `rig/`.
3. **Make lighting maps:** a normal map for each picture, made from its outline, so the scene's lights shade it as if it were rounded.
4. **Rig it** in the creature's scene, under `Facing/Visual`: a Skeleton2D with its bones, and one Polygon2D layer per picture bound to the bones. Swaps are extra layers, hidden at rest.
5. **Add game-drawn effects:** shaders, lights and particles for what the art leaves out, and parts that must stretch or aim, such as a tongue drawn by code from its picture, or pupils that code slides behind the eye pictures. Floppy parts, such as ear flaps, are swung by code on springs around their animated pose.
6. **Animate** a first pass from the key poses, named the way `creature.gd` and the rules play them.
7. **Check** everything in Godot's own renderer, at close zoom and at game size.

Where a limb lies over a body part with no line between them, as the toad's hind foot does over its haunch, the tools draw four layers: the whole part, the whole limb, the part's inside without its outline (hiding the limb's outline wherever it overlaps the part), and the limb's inside without its outline on top. The limb's outline then disappears exactly where it overlaps the part, in any pose, so its art needs no changes.

A floppy part, such as the toad's ear flaps, keeps its root anchored where it grows from the body and bends out from there. Turned stiffly about one point, its root would slide over the head, or the far end of a long root would lift off the head or push out past it. The tools skin it to both bones instead: by its root it stays with the head, farther out it swings with its own bone, and it bends in between. And a part cut out of a picture takes its whole outline with it, soft edge included. Otherwise a faint line of that outline stays behind on whatever was under it, and shows when the part moves.

The shared tools in `tools/creature_rig/` do steps 2 to 6 above from one config file per creature, plus an animation file for step 6; its README says how. A new creature needs those two files and its art, not new tools. The Bubble Toad's are `bubble_toad.py` and `bubble_toad_anim.py`. The kid's older tools, with his parts built in, stay in `tools/naturalist_rig/`.

The rig goes in a scene of its own (`scenes/creatures/<creature>_rig.tscn`), which the creature's scene instances, so rebuilding the rig never touches the creature's rules or animations. The rig tool refuses to rebuild a rig scene that was changed in the editor, so your nudges are never lost by accident.

## Step 6: review

You nudge parts and bones in the editor. I fold your nudges into the rig's rest pose so animations and rebuilds keep them, then we commit. Rebuilding a rig from its config replaces changes made in the editor, so I'll check with you before any rebuild.

## Folders

```
docs/references/<creature>/                            design concepts and the concept pack (PNG)
docs/creatures/<creature>.md                           the creature's spec
field-notes-starter/art/creatures/<creature>/source/   parts sheets: SVGs, raw PNGs, rejected/ (Godot skips it)
field-notes-starter/art/creatures/<creature>/rig/      cut pictures and lighting maps (made by the tools)
field-notes-starter/scenes/creatures/<creature>.tscn   the creature's scene
```

Folder names use underscores inside the game project (`bubble_toad`) and hyphens in `docs/` (`bubble-toad`), to match the files already there.

## Prompt kit

**Style block** (start every prompt with this):

> 2D game creature art for a side-view cutout rig, the same creature, design and colors as the reference images, clean crisp cartoon line art, uniform dark brown outline, flat cel shading with one shadow tone and one highlight tone per color, hard edges, light from the upper left, no texture, no brush strokes, no glow, no drop shadow, no ground, plain solid #00FF00 background

For full worked examples, see the Bubble Toad's prompts in [its spec](creatures/bubble-toad.md#prompts). They use the detailed form that worked best with your tool for the kid's parts: each one gives every attached image's role, says what to keep and what to change, and lists everything to leave out.

**Patterns** (each creature's spec fills them in):
- Model sheet: `[style block]. A model sheet of [creature]: [poses], side by side at the same scale, not touching. [view]. The whole creature visible, nothing cropped or hidden.`
- Expression sheet: `[style block]. An expression sheet of [creature]'s head only, [n] heads in a grid, all the same size and angle as the model sheet: [expressions]. A small number under each head.`
- Key pose sheet: `[style block]. An animation key pose sheet of [creature] [doing what]: [n] full-body poses in rows of two to four, numbered in reading order, same scale as the model sheet, not touching: [poses]. Keep the head at the same angle as the model sheet in every pose. A small number under each pose.` A long, low creature in one long row comes out small. The head keeps its angle because in the rig it's one picture, which can tip but not turn.
- Parts sheet: `[style block]. A parts sheet for a cutout rig: these separate pieces, spaced apart and not touching, all at the same scale: [parts and notes]. Each piece complete, nothing cropped.`

**Avoid** (if your tool takes a negative prompt): blur, soft edges, glow, halo, bloom, noise, paper texture, gradient background, shadow, ground, scenery, overlapping parts, cropped parts, extra fingers, text, watermark.

**Tips:**
- Use the same reference images and style block for every image of a creature. If your tool supports a fixed seed or a style reference, reuse it.
- If poses or parts come out inconsistent, bent, merged or at mixed scales, ask for fewer per image.
- If the tool insists on drawing a scene, ask for "isolated on a flat green background, studio sticker sheet".
