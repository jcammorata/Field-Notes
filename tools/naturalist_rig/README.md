# Naturalist rig tools

These scripts rebuild the player's rig pictures and scene from the source art. Run them from the repo root.

1. Cut the parts into SVG pictures. This writes `rig/*.svg` and `rig/parts.json`:
   `python3 -I tools/naturalist_rig/make_rig_parts.py field-notes-starter/art/characters/naturalist/source field-notes-starter/art/characters/naturalist/rig`
2. Open the project in Godot so the pictures import. For any new picture, turn on mipmaps in its import settings.
3. Write the scene:
   `python3 -I tools/naturalist_rig/build_rig2.py field-notes-starter/art/characters/naturalist/rig/parts.json field-notes-starter/art/characters/naturalist/rig field-notes-starter/scenes/player.tscn`

Step 3 replaces `player.tscn`, including anything changed in the editor. Part placements live in the `PARTS` table in `make_rig_parts.py`, and bones and layers in `build_rig2.py`.
