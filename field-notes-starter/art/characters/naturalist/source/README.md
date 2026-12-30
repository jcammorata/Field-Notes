# Naturalist source art — updated spec

Nine SVG sheets contain 30 named part groups, with the nine original PNG generations alongside them. Open `overview.png` for the inventory. Each SVG contains editable paths; there are no embedded bitmap images, blur filters, gradients or external links.

The supplied updated `naturalist-art-spec.md` is included with this handoff. The approved in-thread character reference was used for every generation. The project file `docs/references/naturalist-concept.png` was not available here.

## Sheets

| SVG and original PNG basename | Named parts |
| --- | --- |
| `sheet1a_head` | `head`: blank face, ear, full hair and neck |
| `sheet1b_cap` | `cap`: crown, button, brim and underside |
| `sheet2a_body` | `coat`, `sleeve` |
| `sheet2b_leg_boot` | `trouser_leg`, `boot` |
| `sheet3a_backpack` | `backpack`, `backpack_flap` |
| `sheet3b_scarf` | `scarf_wrap`, `scarf_tail_hanging`, `scarf_tail_streaming` |
| `sheet3c_lantern` | `lantern_hook`, `lantern` |
| `sheet4_hands` | `hand_relaxed`, `hand_fist`, `hand_open_reach`, `hand_palm_up`, `hand_pinch` |
| `sheet5_face` | `eye_open`, `eye_closed`, `eye_happy`, `eye_wide`, `eye_worried`; `brow_neutral`, `brow_raised`, `brow_worried`, `brow_determined`; `mouth_smile`, `mouth_oh`, `mouth_frown` |

The head has no eyes, brows, nose or mouth baked into it. The three mouth swaps follow the updated spec and are separate; leave them unused for the eyes-and-brows-only face.

## Vector preparation

- Backgrounds and soft fringes were removed, tones were flattened to the supplied palette, and the shapes were traced as filled Bézier paths.
- Outer contours use `#211a15`. Their thickness was brought toward 9 SVG units at a working head height of 900 units. Internal seams retain the generated shapes and need the final line-weight check after fitting.
- Parts have been arranged in named SVG groups at a shared working scale. The leg/boot and glove sizing was adjusted during vector preparation. These are fitting guides, not registered rig coordinates.
- Facial marks remain on flat `#e0894c` skin patches, as requested. Remove the patch paths when extracting the facial marks. The assembled character illustration that appeared in the raw face generation is excluded from the SVG.
- The lantern glass is painted amber. There is no exterior glow in the SVG; light belongs in the game.
- The PNG files are untouched native generations, not vector renders or upscales. They retain their original transparency or green background. Their layout and scale may differ from the cleaned SVG sheets.
- `parts_manifest.json` lists group IDs, positions, sizes, palettes and file hashes.

## Fitting and validation

Select the named SVG groups to extract the parts. Fit them to the approved concept and existing skeleton; reuse the sleeve, leg and boot for the far limbs, and split the scarf wrap into front/back layers as needed. Set the final import size to support a character at least 2,400 pixels tall. The SVG contours can be rasterized at the required resolution without scaling the original PNGs.

The SVGs were rendered and inspected on light and dark backgrounds, including 400% contour crops. All 30 groups were counted, and the files were checked for real vector paths and palette-only fills.

The actual Godot project and skeleton were not available. Joint placement, mesh deformation, final proportions, cuff joins, animation overlap and in-game readability still need the fitting pass and Godot check described in your spec. No rig or animation files are included or replaced.

There were no rejected image-generation attempts in this source-art batch. The earlier pose/PSD prototype is a separate deliverable and is not included here.
