# Willow Gate · inked shoreline study

**For art review** · Run `res://willow_gate/ink/willow_gate_v2.tscn` with F6. Walk right past the bridge. Run the [first pass](../willow_gate.tscn) with F6 to compare. F5 keeps the existing main scene. This study covers the east bank, flower shelf, toad clearing and first high cliff. The gate side, cast, props and distant pond retain their previous art.

## Compare at the same scale

The plates below use the scene textures, rig geometry and positions at a 1920 × 1080 equivalent scale, cropped to the crossing. These are static layout proofs with approximate shading. The live lights, shader effects, UI and motion require an in-engine review. Both use the same player pose at x = 1905.

**First pass** · A compressed copy of the full bank makes the garden look like a small box sitting on another copy of the same ground.

![First pass with a separate rectangular platform](review/before.png)

**Inked study** · Follow the exposed root from below the left bank, over the flower shelf and back down into the rocks. The moss breaks over the lip while the player's footing stays level.

![New root shelf, continuous shoreline and inked cliff](review/after.png)

## Repeatable process

This adds a terrain-specific step to the [world art pipeline](../../../docs/world-art-pipeline.md). The unit of illustration is a connected stretch of land bounded by a natural join such as a bridge, a tree or a bend under water.

1. **Record the playable profile.** Start with an approved route. Export its collision tops at a fixed origin and camera scale. Record actor positions, standing headroom and landing widths. Preserve the player-facing edge of each drop.
2. **Draw the entire formation.** Pick a physical explanation for every height change. Trace one root, rock seam or band of sediment across the joins. Sketch the silhouette first, then the visible top plane, front face and overlap shadows. Check the empty space around the player's feet, the flower and the toad before adding plants.
3. **Ink at viewing size.** Use fine, tapering dark umber contours. Put stronger lines underneath the moss lip, lighter broken lines inside the rock. Limit each material to a local color and one or two shadow shapes. Leave broad quiet areas. Start with olive turf, warm brown bark and cooler slate. Keep watercolor softness in the distant foliage. Keep glow, directional light, bloom and cast light off the sheets.
4. **Separate only where movement, overlap or lighting needs it.** Keep the whole bank together. Export the framing root, reeds and small overlapping plants with clean alpha. Keep the same visual scale for rocks, root thickness and pen width across all ledges. A plant should have a visible crevice to grow from. Check each crop against a contrasting background.
5. **Fit the art to the route.** Register the landmarks below. Adjust the texture coordinates if a redraw moves a landmark. Check the first and last standing position on each surface. The bridge extension sits underneath its last plank and the dark rock face continues beneath the waterline. Leave collision shapes and gameplay lights intact.
6. **Review in context.** Compare the same camera and actor pose at play size. Inspect the frame with the flower open, covered and glowing again. Move from the bridge to the high bank and back along the zipline. Approve the visual treatment before applying it to the west bank.

### Guide from the graybox

![Collision guide in olive and brown](review/profile.png)

| Surface | World x | Standing y | Source landmark in shore.png |
| --- | --- | --- | --- |
| Bridge to lower bank | 1470–2030 | 640 | Moss around row 444. Left overlap starts at column 37. |
| Raised willow root | 2030–2330 | 548 | Columns 433–664 at row 375 |
| Toad clearing | 2330–2750 | 640 | Columns 664–965 at row 444 |
| Upper bank | 2750–3670 | 300 | Lip begins at column 965, row 180 |

Guide origin is (1420, 60). It covers 2400 × 1200 world units at 0.75 pixels per unit. The guide extends bodies down to a common depth solely to show the continuous rock mass. The flower is at (2180, 548). The rise is 92 units or about 43 pixels at the project's base view. The click target, creature and bounce remain inherited.

### Asset handoff

- `shore.png` is one 1774 × 887 transparent drawing made from the guide. Its original outline is preserved. In `Backdrop/Path/InkBank/Shore`, the Polygon2D maps six columns and five rows to a continuous mesh. Adjacent faces share edges. The bottom row darkens into the water at y = 949. Use the UV editor if the replacement sheet shifts.
- `willow.png` is the matching 1774 × 887 sheet. The right portion covers the cliff end. The three left regions supply rushes, trailing groundcover and stones. Each placement is an editable Sprite2D. The tiny stones at the flower base overlap the stem. The reeds are on a lit DepthLayer at scroll scale (1, 1) with 7 units of sway.
- The inherited V1 tiles and competing plants are hidden only in V2. Both textures use lossless import with mipmaps. The painted pond, lamp intensity changes, water shader and player lighting stay shared. An environment lamp gets no gameplay Glow marker.
- The first illustration pass repeated a white-flowered clump directly under the shelf and put tall reeds at the approach. The revised study removes that clump and shortens those reeds to preserve the glow flower's silhouette.

### Drawing brief for a new stretch

> Draw one connected shore over the supplied collision guide. Keep each run of ground level at the guide's top and let a single physical structure explain each step. Carry the material past both sides of the elevation. Use a thin uneven umber pen, flat local colors, two restrained shadow shapes and a few broken cracks. Vary eroded edges and overlapping sod. Preserve clear landing space, exposed root paths and quiet areas beside interactive objects. Export with true transparency and extra depth below water. Omit figures, pickups, sky, glow, lighting effects and labels.

## Verification

Run from the Godot project root. Set GODOT to the editor executable. The first command checks the inherited collisions, actor positions, hidden layers, mesh landmarks, atlas bounds and reed depth. Supplying a path after -- also writes a new guide. The route check uses the existing test in a temporary script with only its scene path changed.

```sh
GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . -s res://willow_gate/ink/check_bank.gd -- /tmp/willow-profile.png
work_dir=$(mktemp -d)
sed 's|res://pond_valley_preview/pond_valley.tscn|res://willow_gate/ink/willow_gate_v2.tscn|' pond_valley_preview/test_route.gd > "$work_dir/route.gd"
for seed in 17 12129; do
  "$GODOT" --headless --path . --fixed-fps 60 -s "$work_dir/route.gd" -- "$seed" || break
done
```

**Checked in Godot 4.7.2** · Geometry checks passed. Both seeds completed the arrival, leaf pickup, brief flinch, moth following, feeding, bounce, rope pickup, repair, ride, handle reset and return home. Static layout review covered the bridge join, shelf, clearing, high bank and trunk.

**Pending visual approval** · Check the lit flower against the moss, shadow detail below the cliff, plant motion, the water reflection and the moving camera at the top of the bounce. Look for planted feet at both ends of the step, a readable jump edge and a clear path to the rope. Leave the rest of Willow Gate unchanged until this comparison is approved.
