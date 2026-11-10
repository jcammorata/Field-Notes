# Naturalist rig tools

These scripts rebuild the player's rig pictures, their lighting maps and the scene from the source art. Run them from the repo root.

1. Cut the parts into SVG pictures. This writes `rig/*.svg` and `rig/parts.json`:
   `python3 -I tools/naturalist_rig/make_rig_parts.py field-notes-starter/art/characters/naturalist/source field-notes-starter/art/characters/naturalist/rig`
2. Make the lighting maps. This writes `rig/<part>_n.png`, the normal maps Godot's 2D lights use to shade each part as if it were softly rounded:
   `GODOT=/path/to/Godot python3 tools/naturalist_rig/make_lighting_maps.py field-notes-starter/art/characters/naturalist/rig`
   It needs Pillow, and it runs Godot in the background (`rasterize_svgs.gd`) to draw each SVG exactly as the importer does. On this Mac, Pillow is installed for `/usr/bin/python3`; don't add `-I` there, or Python won't find it. New maps get an import file with mipmaps on.
3. Open the project in Godot so the pictures and maps import. For any new picture, turn on mipmaps in its import settings.
4. Write the scene:
   `python3 -I tools/naturalist_rig/build_rig2.py field-notes-starter/art/characters/naturalist/rig/parts.json field-notes-starter/art/characters/naturalist/rig field-notes-starter/scenes/player.tscn`
   Each part with an imported lighting map gets a CanvasTexture that pairs the two. The scene also gets the lantern's light.

Step 4 replaces `player.tscn`, including anything changed in the editor. Part placements live in the `PARTS` table in `make_rig_parts.py`, and bones and layers in `build_rig2.py`. To refresh only the lighting maps after an art change, run step 2 alone. The scene picks up the new maps without a rebuild.

Lighting map settings live at the top of `make_lighting_maps.py`. `EDGE` and `BULGE` set how rounded the parts look. `SOFTER` makes the face and hands gentler, and `SKIP` leaves out the eye and brow.
