# Naturalist: scarf, body strap and relaxed hand

These are replacement source parts for the current side-view character. The scarf follows the supplied concept's two rounded neck folds, long overlapping ends and uneven tips. The coat's lower strap continues around the arm position to the rear edge of the torso, where it can meet the backpack. The relaxed hand from the preceding request is included as a finished vector part.

| File | Use |
| --- | --- |
| `scarf_wrap.svg` | Two-fold neck wrap, with no exposed neck opening or added knot |
| `scarf_tail_hanging.svg` | Long overlapping hanging ends; tuck their upper fabric behind the wrap |
| `scarf_assembled.svg` / `.png` | Placement reference showing the wrap over the tails at the concept's proportions |
| `coat_strap_fixed.svg` | Complete torso with the continuous strap returning to the rear/left edge |
| `hand_relaxed.svg` | Relaxed brown glove in the supplied reference pose |
| `overview.png` | Inventory of the revised parts |

Each individual part has an untouched generated PNG with the same basename and a clean transparent `_render.png` exported from its SVG. The clean renders have a longest side of 2,400 pixels. SVGs contain editable paths and named groups, with flat fills in the established palette and no embedded raster images or glow effects.

Use the SVGs as the source art. Place the scarf tails behind the wrap. Place the moving arm in front of the strap, and let the backpack cover the small rear strap connection. The complete coat remains painted behind the arm. Use the assembled scarf as a placement reference rather than a second rig part.

The scarf's relative width, length and overlap were fitted to the supplied crop. Final position, scale, wrist attachment and joint setup still need to be aligned to your existing rig; no skeleton or animation files were changed. These assets have been rendered and their contours checked at 400%, but have not been tested inside the Godot project.

The new scarf and coat PNGs were made with the built-in image generator; their prompts are retained in `generation_prompts.txt`. The hand reuses the render already created in this chat. The original PNGs preserve the generated look; the SVGs and clean renders use the limited-color production palette.
