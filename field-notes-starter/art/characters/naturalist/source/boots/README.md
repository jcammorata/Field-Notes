# Naturalist boots

Both boot views from your concept, rendered as separate complete parts with rounded toes, short plain shafts, flat dark soles and shallow cuff edges.

| File | Contents |
| --- | --- |
| `boot_left_view.svg` / `.png` | The slightly turned boot shown on the left of your reference |
| `boot_right_view.svg` / `.png` | The side-view boot shown on the right of your reference |
| `boots_pair.svg` / `.png` | Both views together at the same working height |
| `boots_source.png` | Untouched final image-generation output |

“Left” and “right” identify their positions in your reference, not the character's anatomical left and right feet. The views are separately drawn, not mirrored copies.

The SVGs contain editable paths and named groups, with no embedded raster or effects. PNGs other than `boots_source.png` are clean transparent exports from the SVGs at 2,400 pixels wide. The vector shading uses a limited palette derived from the concept, retaining its dark soles and small warm and cool rim highlights.

The boots use a nominal height of 279 SVG units (0.31 H at H = 900). Their widths follow the two views' proportions. Fit their cuffs behind the trouser legs and align the sole bottoms to the existing rig. The assets are source art; no skeleton or animation files have been altered, and they have not been tested in the Godot project.

The built-in image generator produced the source sheet and corrected an unwanted notch in the first right sole. Both prompts are included in `generation_prompts.txt`; the first attempt is retained in `rejected/`. The final vector contours were rendered and checked at 400% zoom.
