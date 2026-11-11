# Field Notes

A 2D exploration adventure for iOS and Android where kids aged 7–12 (core 7–10) learn to think like scientists by figuring out the creatures of strange worlds, then use what they learn to restore an ancient treehouse that once guided a great migration between worlds.

The full game design document is `docs/GDD.md`, with reference images in `docs/references/`. The GDD is the master copy and the source of truth for design; this file summarizes what matters for code. If the two disagree, ask me.

When I make a design decision in a session, update `docs/GDD.md` to match (and tick off its open question if it answers one), then update this file if the decision affects code. Show me the GDD change before committing it.

## Working with me

- I'm a game designer and a beginner in Godot. Explain Godot concepts briefly when you use them, and tell me what to do in the editor when a step can't be done in files.
- Prefer scenes built in the editor for anything visible, and scripts for behavior. Don't build visible node trees in code unless there's a clear reason.
- Keep scripts small, typed, and commented. GDScript only.
- Ask before adding addons or plugins, renaming or moving folders, or changing project settings.
- After a change, tell me how to test it in the editor.

## Tech

- Engine: Godot 4, GDScript, 2D only.
- Display: landscape, 1280×720 base, `canvas_items` stretch with `expand` aspect (wider or taller screens see more of the world, so anchor UI to the screen's edges), Mobile renderer.
- Characters are cutout rigs: separately drawn, rig-ready parts (the kid's spec is `docs/naturalist-art-spec.md`; creatures go through `docs/creature-art-pipeline.md`, each with its own spec in `docs/creatures/`) as Polygon2D layers bound to a Skeleton2D of Bone2D bones, so arms and legs bend without seams. A creature's rig is built by `tools/creature_rig/` from one config per creature into a rig scene of its own, which the creature's scene instances. Animate the bones with AnimationPlayer, switched with AnimationTree later. Draw order is the order of the layers, independent of the bones.
- Characters are lit by 2D lights. Each rig picture's texture is a CanvasTexture pairing its SVG with a lighting map (`<part>_n.png`, a normal map made from the part's outline by `tools/naturalist_rig/make_lighting_maps.py`). Each world scene sets its own light: a CanvasModulate for ambient and a DirectionalLight2D as the key light from the upper left. Pictures without a map, like the eye and brow, take the key light at full strength.
- Knees and elbows have helper bones (KneeFront, ElbowBack and so on) driven by `scripts/joint_helper.gd`; they follow half the joint's bend so deep bends stay round. Animate the main bones only.
- Animations (`idle`, `walk`, `jump`, `fall`, `offer`, `offer_accepted`, `offer_rejected`, `pick_up`, `stow`, plus `RESET`) all key the same tracks, so switching never leaves anything behind: bone rotations, Hips position, Rig scale, swap-picture visibility and the near arm's z_index. The AnimationPlayer blends 0.1 s and uses Force Continuous for discrete tracks. The walk was made for 220 px/s; `player.gd` plays it at the kid's actual speed (`WALK_ANIMATION_SPEED`), so the boots stay planted at any walk_speed or stick push. `tools/naturalist_rig/make_animations.py` writes the first pass.
- Code handles secondary motion (scarf, lantern swing), and a creature's floppy parts: a `Flop` node (`scripts/flop.gd`) swings the bones it lists like weights on springs around whatever pose the animation gives them, so the Bubble Toad's ear flaps lag, swing and settle as it moves. The flaps are skinned to two bones (the rig tool's `bend`), so each flap's root stays anchored on the head and the flap bends out from it. Lantern glow is a Light2D (`LanternLight` on the Lantern bone), never baked into art. Likewise, anything see-through or glowing on a creature is drawn by the game rather than the art: the Bubble Toad's membrane is `scripts/bubble.gd` with `shaders/bubble.gdshader`, keyed by `inflate` (0 draped, 1 full) and `stretch` (squash and stretch), and it moves itself in the draw order (over the haunch while draped, behind it once full). Its tongue is drawn by the game from its picture too (`scripts/tongue.gd`): the part in the mouth lies as drawn, and the rest curves out to a target, stretching. Animations key its `reach` and `visible`. A creature with a `tongue` catches food with it during `eat`: the food stays in the kid's hand until the tip gets there, then rides it back. Its pupils move too: two pupil bones that `scripts/gaze.gd` shifts toward what the creature watches (`creature.gd` picks: what the kid holds out, else food nearby, else the kid). Each open-eyed swap has a hole over its eyeballs, with an eyeball fill and pupil pictures behind it (Show Behind Parent), so the pupils hide under the lids in every expression. Face expressions and hand shapes are swap pictures: extra layers hidden at rest that animations show in place of the default (EyeClosed for Eye, GloveFrontFist for GloveFront). Kid customization would recolor with a palette shader, since one layer can mix skin, hair and clothing.
- Touch controls: `scenes/touch_controls.tscn`, a CanvasLayer (layer 10) placed in each world scene. They press the same input actions as the keyboard, so gameplay code reads only actions. A floating analog stick (`scripts/touch_stick.gd`, lower left) holds `move_left`/`move_right` with a strength; round buttons (`scripts/touch_button.gd`) hold `jump` and `use`. They take touches as UI nodes (`_gui_input`, mouse filter Stop), so a menu on a higher layer gets touches first; hide the controls while a full-screen menu is open. Emulate Touch From Mouse is on, so the mouse acts as one finger on desktop. The test room has them hidden for now.
- iOS test builds: an iOS export preset with Export Project Only writes an Xcode project, which the user signs and runs on their iPhone from Xcode (steps in `field-notes-starter/README.md`). iOS export needs Import ETC2 ASTC on and an app icon (placeholder `art/ui/app_icon.png`).
- Guess-and-test loop: items are `ItemData` resources (`items/*.tres`); `Backpack` and `Journal` are autoloads. The Player's `Interactor` (an Area2D) handles Use: it picks up a `Pickup` (Area2D, physics layer 2) or offers `Backpack.in_hand` to a `Creature`, which picks a reaction from its rule nodes. Creatures start from `scenes/creature.tscn` (CharacterBody2D, `scripts/creature.gd`); each species is an inherited scene in `scenes/creatures/` with its rig, reaction animations (`idle`, `idle_content` once fed, `notice`, `refuse`, `eat`, `inflate` the first time it's fed, `curious`, `tell`, `squish`, `bounce`) and rule nodes from `scripts/rules/` (`Eats`, `Bouncy`). A creature's mood tracks (for the toad: its Float bone, legs, bubble fill and Bouncy area) are keyed only by its idles and its inflate, so reactions never undo a mood. A creature emits `guess_tested`; the Journal listens, and the HUD (`scenes/hud.tscn`, a CanvasLayer on layer 20 that keeps running while paused) listens to the Journal. Opening the journal pauses the game.
- The kid's hand: `HeldItem` (a Sprite2D on the HandFront bone, `scripts/held_item.gd`) shows `Backpack.in_hand` and runs the item's trips. Picking up plays `pick_up` and sends the old in-hand item into the pack. A bar tap (`Backpack.held`) plays `stow` and swaps. Anything going into the pack arcs to `PackOpening` (a Marker2D on the Torso bone) with a sparkle (`scenes/sparkle.tscn`) and a bounce of the `Flap`. The creature calls `Player.answer_offer()` so the kid plays `offer_accepted` or `offer_rejected`.
- Journal and hints: tapping a creature's "?" emits `spotted`; the Journal emits `page_requested` and the page opens at that creature. Each creature gets a two-page spread (`JournalPage` in `hud.tscn`). On the left are `SketchPad`s for the kid's name for it and a drawing. On the right are its questions (from its rules: Eats asks "What does it eat?"), each with a `GuessCard` for every item the kid has found (`Journal.found`). Tapping a card circles it as the kid's guess (`Journal.guesses`), and its stamp lands on it once tested. Below come its hint once unlocked and a notes pad. Kids draw and write by finger with `JournalTools` (colors, thin or thick, eraser, undo). The strokes live in `Journal.marks`, in memory only: nothing is saved or sent. While hungry, a creature turns to its food and plays `notice` the moment the food comes into sight (pulled out, picked up or carried near; once each time it appears). It counts `misses`. From 2 it plays `tell` when its food is near; from 4 the Journal unlocks its `journal_hint` (`hint_unlocked`), and the journal button glows. Stamps fly into the journal button, and the first stamp opens the journal once.
- Physics layers: 1 for solid bodies (world, kid, creatures), 2 for pickups.

### Architecture conventions

| What | Approach |
| --- | --- |
| Worlds, treehouse, player, HUD, journal | Scenes |
| Creatures | One base `Creature` scene; each species is an inherited scene |
| Creature rules | Small reusable rule nodes added in the editor, e.g. `AttractedBy`, `ScaredByShadow` |
| Creature facts, items, build recipes | Resource files edited in the inspector |
| Journal, backpack, progress | Autoload scripts holding game-wide state |
| Communication between systems | Signals, e.g. a creature emits `fact_confirmed` and the journal listens |

### Current layout

The Godot project lives in `field-notes-starter/` (open its `project.godot`); the paths below are relative to that folder.

```
art/characters/naturalist/rig/     the rig's pictures (SVG parts cut from source/) and their lighting maps (*_n.png); the other PNGs there are unused placeholders
art/characters/naturalist/source/  source art made to the spec (vector sheets, fixes, boots, claude_edits/); Godot skips it (.gdignore)
art/characters/naturalist/parts/   older parts-sheet art, no longer used
art/ui/                            touch control pictures, the journal button and its tools' icons, and the app icon (placeholders)
art/items/                         item pictures (placeholders)
art/creatures/bubble_toad/rig/     the Bubble Toad's rig pictures and lighting maps, cut by tools/creature_rig/ (the standin_*.svg one folder up are unused)
art/creatures/bubble_toad/source/  the toad's parts art: expression sheet, E1 head, body-and-legs SVG; Godot skips it (.gdignore)
items/                             item resources (ItemData): leaf, glowmoth, rope
scenes/player.tscn                 CharacterBody2D, collision, Facing > Rig > Skeleton (bones) + layer pictures, AnimationPlayer, Camera2D
scenes/test_room.tscn              floor, a low and a high ledge, daytime lighting (Ambient, KeyLight), the leaf, glowmoth,
                                   rope and Bubble Toad, the HUD, and the touch controls (hidden for now)
scenes/creature.tscn               base creature: body, Facing > Visual, "?" marker, AnimationPlayer; species inherit it
scenes/creatures/bubble_toad.tscn  the Bubble Toad: instances its rig; eats glowmoths, then inflates, floats (with a shadow on the ground) and is bouncy
scenes/creatures/bubble_toad_rig.tscn  the toad's rig (Skeleton2D, layers, the Bubble), written by tools/creature_rig/
scenes/pickup.tscn                 an item lying in the world; set its Item in the Inspector
scenes/hud.tscn                    backpack bar, journal button, stamp and journal page (CanvasLayer)
scenes/sparkle.tscn                a one-shot burst of little lights (CPUParticles2D), such as at the pack
scenes/touch_controls.tscn         on-screen floating stick plus Jump and Use buttons (CanvasLayer)
scripts/player.gd                  movement, forgiving platforming, animation switching, actions (offer), creature launches
scripts/joint_helper.gd            on the knee and elbow helper bones: follows half the joint's bend
scripts/bubble.gd, shaders/bubble.gdshader  a creature's game-drawn membrane (the Bubble Toad's bubble)
scripts/tongue.gd                  a creature's game-drawn tongue: reaches food in the kid's hand and carries it back
scripts/gaze.gd                    a creature's moving pupils: shifts its pupil bones toward what it watches
scripts/flop.gd                    a creature's floppy parts (the toad's ear flaps): swings bones on springs around their pose
scripts/ground_shadow.gd           a soft shadow on the ground under a creature, shown only while it floats off it
scripts/input_setup.gd             autoload that registers input actions in code
scripts/touch_stick.gd             the floating stick: holds move_left/move_right, harder the further it's pushed
scripts/touch_button.gd            a round on-screen button that holds an input action
scripts/backpack.gd                autoload: what the kid carries and the item in hand
scripts/journal.gd                 autoload: every idea tested on a creature (JournalEntry), confirmed or ruled out
scripts/item_data.gd               the ItemData resource: an item's name and picture
scripts/interactor.gd              on the Player's Interactor: Use picks up or offers
scripts/held_item.gd               on the hand bone's HeldItem: the item in hand and its trips in and out of the pack
scripts/sparkle.gd                 the sparkle burst; frees itself when done
scripts/creature.gd, pickup.gd     a creature's reactions; an item in the world
scripts/rules/                     creature rule nodes: Eats, Bouncy
scripts/hud/                       the HUD: backpack bar, stamp, journal page and button, and the journal's sketch pads, drawing tools and guess cards
```

`tools/naturalist_rig/` at the repo root rebuilds the rig pictures, their lighting maps, `player.tscn` and its first-pass animations from `source/`. Rebuilding replaces any editor changes to the scene, so check with me first. `tools/creature_rig/` does the same for creatures (see its README): it refuses to rebuild a rig scene changed in the editor, and its `animate` step only replaces animations it wrote.

Input actions: `move_left`, `move_right`, `jump`, `use`, pressed by the keyboard and by the touch controls, plus `journal` (J, for desktop testing; Esc/`ui_cancel` closes the page). `use` picks up and offers, through the Player's Interactor. `player.gd` plays animations named `idle`, `walk`, `jump`, `fall` (and an action's, such as `offer`) and skips any that don't exist. It turns the kid around by flipping `Facing`, so animations may key `Rig`'s scale but never `Facing`.

## Design rules the code must respect

- **Pillars:** Discovery, Ingenuity, Problem-solving, on a foundation of a beautiful world where mistakes are safe. Every feature serves at least one pillar.
- **Forgiving play:** coyote time, jump buffering, short hop on early release, no fall damage (a fall returns the kid to the last safe spot). No lives, no game over, no timers.
- **Mistakes are progress:** a wrong guess gets a funny reaction and a blue "Ruled out" stamp; a right one gets an orange "Confirmed" stamp. Retries are always seconds away. Hints escalate after misses but never give the answer.
- **Creatures are never fought or harmed** by the kid. Food chains still happen: a Bubble Toad eats a glowmoth the kid offers. The only enemies are the blight (shadow wisps, thorn crawlers, dust blooms). Blight bursts into petals or light rather than dying. A hit knocks the kid back and may drop one backpack item; no health bar.
- **Creatures run on simple shared rules,** not scripts: what attracts them, what scares them, moods, and schedule. Rules are consistent across all worlds so kids can predict and experiment. Puzzles should allow more than one solution ("Found a new way!" stamp).
- **Invented creatures, real cause and effect:** creatures and their science are made up, with no real-world cousins, but the kinds of cause and effect they run on are real (eating and hunger, light and dark, hiding, being chased), and so are physics and building. A creature that looks like a real animal differs from it in big, obviously magical ways, never small, believable ones.
- **Controls:** floating analog stick on the left, Jump and Use buttons on the right, tap objects to interact, tap a spot to send the companion. Large touch targets for small hands. Little required reading; icons and behavior carry meaning.

## Privacy and child safety (non-negotiable)

- No ads, no purchases aimed at kids, no third-party analytics or SDKs that collect data.
- Kids' drawings, writing and any recordings stay on the device. No network calls that send kids' data anywhere.
- No sharing between kids. Saving or printing journal pages, settings, and any link out of the game sit behind a parent gate (press and hold for 3 seconds).
- Build toward COPPA and the Apple Kids Category and Google Families rules from the start.

## Vocabulary

- **Creatures**, never "animals," for the game's wildlife.
- **The naturalist:** the player character, a customizable kid with a teal cap, red scarf, blue-gray coat, big olive backpack, and a lantern hanging from a hook on the pack.
- **The companion:** a silent, lost young migrator who follows the kid, acts as the hint system, and gains abilities as worlds heal. Not designed yet.
- **The treehouse:** home base, built by the ancients in an old tree as a waystation. Each room holds a **beacon** for one world; restored rooms relight beacons and open **mural doors** to worlds.
- **The ancients:** long-gone caretakers who wrote in creature symbols. A symbol becomes readable once its creature is understood.
- **The blight:** what spreads into a weakened world; the only thing kids fight.
- **First creature:** Bubble Toad (eats glowmoths, catching them with its tongue; while it's hungry its membrane hangs deflated, and once fed it inflates into a bubble, floats a little, and the kid can bounce on it). Others in the first world: glowmoths, Shellbacks, burrowers.

## Current milestone: phase 1, one-screen prototype

Goal: the player, one Bubble Toad, a leaf and a moth, and the guess-and-test loop with a journal kids can draw, write and guess in, nothing else. Gate to move on: kids replay it without being asked.

Next tasks, in order:

1. Help me build the naturalist's cutout rig under `Rig` in `player.tscn` and set pivots. (done)
2. Animate `idle`, `walk`, `jump`, `fall` from my key pose sheets. (done)
3. Touch controls: floating stick plus Jump and Use buttons. (done; not yet tried on a phone)
4. Pick-up: item arcs from hand into the pack (Tween, shrinking), a small CPUParticles2D sparkle, and a one-time bounce of the pack flap. (done: the item in hand goes into the pack when the kid picks up another or swaps from the bar)
5. A Bubble Toad that reacts to offered items: a leaf gets a sniff and a turned-away head ("Ruled out"), a moth gets eaten ("Confirmed"). (done; the real rig, its first-pass animations, the tongue catch, moving pupils, flopping ear flaps and its shadow while floating are in, awaiting your review)
6. A minimal journal that records those two stamps. (done)
7. A journal kids can draw, write and guess in, before the playtest: a spread per creature with a drawing, a name and notes by hand, and guess cards the stamps land on. (done; awaiting your review)

Later phases: systems prototype (3–4 creatures with 3–4 rules each), then a vertical slice of the first world, then full production.

## Open questions (don't decide these without me)

- Which 4–5 worlds, and their science themes
- The companion's look, name, abilities per world, and fate at the end
- Whether backpack items are used up by builds
- Business model
- The first world's keystone puzzle
- How much kids can customize the naturalist
