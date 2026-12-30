# Naturalist rig tools

These scripts rebuild the player's rig pictures, their lighting maps, the scene and its first-pass animations from the source art. Run them from the repo root.

1. Cut the parts into SVG pictures. This writes `rig/*.svg` and `rig/parts.json`, including the swap pictures (fists, open hands, closed eye, streaming scarf). Any new picture also gets an import file with mipmaps on:
   `python3 -I tools/naturalist_rig/make_rig_parts.py field-notes-starter/art/characters/naturalist/source field-notes-starter/art/characters/naturalist/rig`
2. Make the lighting maps. This writes `rig/<part>_n.png`, the normal maps Godot's 2D lights use to shade each part as if it were softly rounded:
   `GODOT=/path/to/Godot python3 tools/naturalist_rig/make_lighting_maps.py field-notes-starter/art/characters/naturalist/rig`
   It needs Pillow, and it runs Godot in the background (`rasterize_svgs.gd`) to draw each SVG exactly as the importer does. On this Mac, Pillow is installed for `/usr/bin/python3`; don't add `-I` there, or Python won't find it. New maps get an import file with mipmaps on.
3. Open the project in Godot so the pictures and maps import.
4. Write the scene:
   `python3 -I tools/naturalist_rig/build_rig2.py field-notes-starter/art/characters/naturalist/rig/parts.json field-notes-starter/art/characters/naturalist/rig field-notes-starter/scenes/player.tscn`
   Each part with an imported lighting map gets a CanvasTexture that pairs the two. The scene also gets the lantern's light, the helper bones at the knees and elbows (with `scripts/joint_helper.gd`), and the swap pictures, hidden.
5. Add the animations:
   `python3 -I tools/naturalist_rig/make_animations.py field-notes-starter/scenes/player.tscn field-notes-starter/scenes/player.tscn`
   This writes `RESET`, `idle`, `walk`, `jump`, `fall`, `offer` (with `offer_accepted` and `offer_rejected`), `pick_up`, `stow`, `slap` and `hang` from the poses in `naturalist_poses.py`, and refuses a scene that already has animations. To add only the animations a scene doesn't have yet (such as a new pose), put `--add` before the two paths; it never touches animations already there.

Step 4 replaces `player.tscn`, including anything changed in the editor and the animations. Part placements live in the `PARTS` table in `make_rig_parts.py`, and bones and layers in `build_rig2.py`. To refresh only the lighting maps after an art change, run step 2 alone. The scene picks up the new maps without a rebuild.

Lighting map settings live at the top of `make_lighting_maps.py`. `EDGE` and `BULGE` set how rounded the parts look. `SOFTER` makes the face and hands gentler, and `SKIP` leaves out the eye and brow.

How the limbs bend: each sleeve and trouser leg is a strip with a middle column of points and fine rows near the joint. It is weighted to the upper bone, a helper bone at the joint and the lower bone. The helper turns half as far as the joint (`HB` and `FINE` in `build_rig2.py`). Where the limb folds, the thigh is drawn over the back of the knee and the forearm over the inside of the elbow.

How the walk is posed: `naturalist_poses.py` plants each boot with two-bone IK, moving it back `STEP` rig units per key. The walk's length then matches `WALK_SPEED`, the speed the walk is made for. `player.gd` plays the walk faster or slower to match the kid's actual speed, so its `WALK_ANIMATION_SPEED` must equal `WALK_SPEED`.
