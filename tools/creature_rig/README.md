# Creature rig tools

These scripts turn a creature's art into a cutout rig: the pictures, their lighting maps and a rig scene. They are shared by every creature. Each creature has one config module here (`bubble_toad.py` is the first), which says where its art is, how its parts are cut and placed, and what its bones and layers are. The steps are those of `docs/creature-art-pipeline.md`, step 5.

Run from the repo root with the Python that has Pillow (on this Mac, `/usr/bin/python3`, without `-I`), and point `GODOT` at Godot, which draws the SVGs exactly as its importer does:

```
GODOT=/path/to/Godot /usr/bin/python3 tools/creature_rig/build.py bubble_toad [steps]
```

The steps run in this order (all four when none are given):

1. `cut` cuts every picture into the creature's `rig/` folder and lists them in `rig/parts.json` with where each sits in the rest pose. Any new picture gets an import file with mipmaps on.
2. `maps` makes each picture's lighting map, `<part>_n.png`, with the kid's lighting-map code (`tools/naturalist_rig/make_lighting_maps.py`). Face swaps take the matching piece of the head's map, so no seam shows around them.
3. `pasteup` draws the rest pose next to the model sheet, plus an overlay of both outlines (the sheet in blue, the parts in red), to check the fit. It writes the image named by `--out`, or one in the system's temp folder.
4. `scene` writes the rig scene: a Skeleton2D with the config's bones, and one Polygon2D per layer, bound to its bone, in draw order. Pictures with a lighting map get a CanvasTexture pairing the two. Swaps are hidden layers.
5. `animate` (run only when asked for) writes the first-pass animations from `<creature>_anim.py` into the creature's own scene. It replaces only animations it wrote itself, and refuses if the scene has any made in the editor.

`scene` refuses to replace a rig scene that changed since it last wrote it (edited, or saved by the editor), because a rebuild would throw those changes away. Fold editor nudges into the config first, or pass `--force`. The creature's own scene (such as `bubble_toad.tscn`, with its rules and animations) instances the rig scene; only `animate` writes into it, and only its animations.

## Animations

A creature's `<creature>_anim.py` poses its animations and sorts its tracks into two kinds. Mood tracks are keyed only by the idles and the mood changes (for the toad: Float, the legs, the bubble's fill and the Bouncy area). Reaction tracks are keyed by every animation (the body's lean and squash, the head, the face swaps). A reaction therefore never undoes a mood: a floating toad stays afloat while it looks up at the kid.

## Coordinates

Everything is measured in model px: pixels of the creature's model sheet, where its rest pose is drawn. Each picture records which of its texture points (`anchor`) lands on which model point (`target`), turned `rot` degrees clockwise and scaled `scale` model px per texture px. The rig scene puts its origin at the config's `ORIGIN`, the ground under the creature, and scales model px to game px with `GAME_SCALE`.

## What a config holds

- Paths: `SOURCE` (the art), `RIG` (the pictures), `SCENE` (the rig scene), `MODEL_SHEET` and `MODEL_BOX` (the rest pose on it).
- `ORIGIN`, `GAME_SCALE` and the rig's root node name, `RIG_NODE`.
- `cut(pictures, source_dir)`: cuts the pictures. Vector parts use `rigkit.svg_groups`, `svg_bounds` and `svg_picture`. Parts cut from a PNG, such as a head, use the mask helpers (`flood`, `grow`, `changed`, `keep`) and `png_picture`.
- `BONES`: name, parent and joint in model px, and for end bones the gizmo's length and angle.
- `LAYERS`, back to front: each names its picture and bone, and can override the picture's placement (`target`, `rot`, `scale`), start hidden (`hidden`), or nest under another layer (`parent`) with clipping (`clip`). A layer can instead be a node the config writes itself (`raw`), such as a game-drawn effect; `uses` lists the pictures it draws, so the scene gets their textures. The toad's bubble and tongue are raw layers. A nested layer with `behind` is drawn just before its parent and hidden with it; the toad's eyeball fills and pupils sit behind their eye swaps that way. A layer with `bend` (another bone's name) is skinned to both bones over a grid, so it bends instead of turning stiffly. Its picture needs a bend grid, stored with it in `parts.json`. `cut` makes the grid with `rigkit.bend_grid`, which says how much each point follows the layer's own bone: none over a mask of where the part grows from, easing to all of it a set distance out from that mask's edge. The toad's ear flaps bend that way, so their roots stay anchored. The far flap's mask is the head it hangs from; the near flap's is a polygon of the head beyond its root edge.
- Lighting-map settings: `MAP_SOFTER` (gentler rounding per picture) and `map_from(parts)` (pictures that borrow another's map).
- `SKELETON_HIDDEN`: write the Skeleton2D hidden, so its bone outlines stay out of the way in the editor. The art still follows the bones.
