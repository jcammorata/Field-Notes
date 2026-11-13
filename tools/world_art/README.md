# World art tools

Two tools for the [world art pipeline](../../docs/world-art-pipeline.md): `make_templates.py` makes a scene's concept-art templates, and `bake_layers.py` bakes the blur into its layer pictures.

## Baking the layers' blur

Layer art is painted sharp, at twice game size, in `field-notes-starter/art/world/<world>/source/<scene>/<layer>/`. `bake_layers.py` blurs every picture by its layer's amount (the `SCENES` table at its top, in game pixels) and saves it at game size in `field-notes-starter/art/world/<world>/<scene>/<layer>/`, where the scene's layers use it. From the repo root:

```
python3 tools/world_art/bake_layers.py
```

Name layers after it to bake only those, such as `python3 tools/world_art/bake_layers.py ground_near ground_close`. A layer with blur `None` (the path) is copied as painted, at 2x and unblurred, so it stays crisp. Re-run it after changing a picture or a layer's blur, then let Godot re-import. Each baked picture gets a clear margin as wide as its blur, so its center stays put and the pictures placed in the scene still line up. It needs Python 3 with Pillow.

## Templates

`make_templates.py` makes a scene's templates for the [world art pipeline](../../docs/world-art-pipeline.md) from the game itself, so their layout and scale are exact:
- `<scene>-layout-16x9.png` and `<scene>-layout-3x2.png`: the frame as flat shapes, to attach to key frame prompts;
- `<scene>-check-16x9.png`: transparent, with the walkable top edges, the HUD and touch controls, and the kid's height;
- `<scene>-characters-16x9.png`: transparent, with the real kid and creatures, lit as in the game.

They go in `docs/references/<world>/templates/`.

### Running it

Needs Godot 4.7 and Python 3 with Pillow. From the repo root:

```
GODOT=/path/to/Godot python3 tools/world_art/make_templates.py
```

It copies the game project to a temporary folder, so the repo gets no import files, and imports it there. Then it opens a small Godot window for a few seconds while `render_templates.gd` renders the scene from a fixed view at twice the game's size, one picture per group of things, with the game paused so every pass shows the same moment. The window stays on top, since Godot stops drawing a covered window.

### A scene's numbers

`SCENE` at the top of `make_templates.py` holds them, read from the scene file: the frame's center, where the kid stands, which nodes make up each group, the walkable shapes, and anything pinned in place for the render (the moths, which otherwise wander). When the room's layout changes, update them and rerun. The world's prompts name the guide's flat colors, so change the two together.

The HUD and control zones come from `hud.tscn` and `touch_controls.tscn`. If those move, update `check()`.
