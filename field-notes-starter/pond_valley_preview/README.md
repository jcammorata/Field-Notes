# Pond Valley • first playable layout

Open `pond_valley.tscn` and run the current scene (F6). F5 still runs the original test room. Use A/D or the arrows to walk, Space to jump, E to interact and J for the journal. The original touch controls remain available. This study uses the existing actors and simple terrain. The panorama is an art target.

## What to watch

Start a child at the door without telling them the solution. Watch where they first pause, which light they expect the moths to follow and whether they look back toward the cliff when they find the rope. Record the first wrong guess and the clue that changed their mind. Check the toad’s gaze, the leaf and the three moths at phone size and half brightness. Check the journal button and touch targets with the actual device safe area.

## Room and camera

The 1280 × 720 view at 0.465 zoom gives the 165-unit player a nominal 77-pixel height. The camera shows about 2,753 world units across. Movement, gravity, jump and toad launch settings come from the existing scenes.

| Beat | World position | Intent |
| --- | --- | --- |
| Willow Gate | 0, 440 | Establish the way back. A 200-unit drop at x 420 prevents a normal return jump. |
| Crossing | x 710–1470, y 640 | Keep the walk clear. The overhead line is broken, the bridge intact. |
| Lily Basin | 1740, 594 | Offer a single leaf before the flower. |
| Glow Garden | 2180, 548 | A short hop and a reversible flower tap expose the light rule. |
| Toad Hollow | 2630, 640 | Show the hungry toad looking toward the moths. Feeding it enables the bounce. |
| Upper Canopy | x 2750, y 300 | A 340-unit rise guards the repair post and coil of rope. |
| Return | 2925, 300 to 235, 440 | Mend, ride, walk through the door. The empty handle returns so exploring again is safe. |

## Art handoff

Use the two images in `reference` together. The guide controls platform heights and spacing. The panorama sets the ink, colors, canopy and atmosphere. It compresses the gate drop and exaggerates the size of some props. Keep collision fixed when fitting the art. The masked explorer in the concept is a design reference. The scene uses the current player rig.

1. Start with the gate bank, the drop and the bridge. Paint a distant willow and pond, a separate gate tree with roots, and opaque foreground silhouettes. Keep the bank’s top and the bridge deck aligned with the shapes in the scene. Keep overhead branches out of the rider’s path.
2. Build a reusable bridge span with separate supports and lamp caps. Use fine colored linework in the play plane, softer low-contrast shapes behind it. Allow canopy and moss overlap below the walking edge. Keep interactive items sharper than the scenery.
3. Paint clean source layers at twice their intended display resolution. Bake depth blur using the existing world art workflow after adding a dedicated preview profile. Leave glow, fog, moving light, reflections and the player's highlights to Godot. Bridge lamps are visual lights only. The flower and player lantern carry the two moth-attracting Glow markers.
4. Review walking in both directions, the moving lantern in shade, the flower closing and the zipline ride before producing the remaining terrain and repainting the toad. Keep its live expression rig and bubble effect for that comparison.

## Reproduce checks

Run from the Godot project folder using the Godot 4.7 executable. The first command writes a guide to the game's user data folder. Pass an absolute PNG destination after `--` to choose a different location. The second replays the route at fixed physics steps. An optional integer after `--` selects a different moth seed.

```sh
godot --headless --path . -s pond_valley_preview/layout_guide.gd
godot --headless --path . --fixed-fps 60 -s pond_valley_preview/test_route.gd
```

The test drives the player with input actions and triggers the flower's brief flinch directly. It checks the cliff, pickups, moths, bounce, ride, handle reset and home scene. Device input, art and puzzle comprehension need a separate playtest.
