# Willow Gate · V2 environment

Open `res://willow_gate/ink/willow_gate_v2.tscn` and press F6. Use [V1](../willow_gate.tscn) for comparison. F5 keeps the project's main scene. V2 inherits V1 and the playable Pond Valley scene. The approved east bank sets the line weight and material colors for the gate, west bank, bridge, posts and foreground framing. The painted pond and distant trees stay soft so the silhouette of the walkable route stands out.

## R03 explorer

V2 runs the masked explorer directly. A/D or the arrows run, Shift walks, and Space, W or Up jumps. Release early for a shorter jump. The left stick and D-pad also move, the left shoulder button walks and the south button jumps. E interacts, Q stows an item, B opens the pack and J opens the journal. Touch controls use the same game actions.

Only V2 overrides the inherited Player script. The [controller](../../explorer_r03/explorer.gd) keeps the original capsule, camera, hand and interaction logic. The [mask shader](../../explorer_r03/mask_emission.gdshader) makes the gold carving luminous and spreads a soft glow over its edge. The inherited point light follows the face and illuminates the hood, clothing and nearby surfaces. Moths still follow the original Glow marker. The [pose sheets](../../explorer_r03/poses/) use a common boot pivot at (106, 224). The artwork scales to the capsule independently of physics so a full jump clears the 92-unit root and stays below the 200-unit gate. The door hop, toad launch and zipline retain their own motion.

Running reaches 480 units/s in 67 ms. Reversing switches direction on the input tick. The 75 ms brake and 33 ms jump windup keep short approaches responsive. A held jump crests at about 0.27 s and lands on the flower shelf at 0.47 s. A tap still produces a low hop. The [jump animation](../../explorer_r03/motion.gd) follows the two jumps around 20.3 and 21.5 seconds in the supplied Torii recording. The arms sweep back as the torso leans forward over the tucked knee. The head pivots at the collar to keep the mask facing the landing. The explorer straightens as the lead boot reaches down. Normalized vertical velocity drives those poses through tap and hold jumps.

The [2D cloth solver](../../explorer_r03/gown.gd) pins a 9 × 5 mesh to the belt during walking, running and flight. The lead knee lifts the front while the trailing heel raises the back. Gravity, drag and seam constraints govern the fall between steps. The mesh uses the embroidered fabric from the first R03 hop frame. Braking, landing, idle and interactions retain their painted poses.

The ten R03 sheets cover locomotion. The [pose driver](../../explorer_r03/ink.gd) uses the landing crouch for pickup and the reaching pose for offers and slaps, synchronized with the original action animations. The zipline uses an airborne pose and a raised arm sampled from the start sheet. The inherited handle drives the grip and swing.

## Gate and crossing

**Top** shows the east bank study at `c06a404`. **Bottom** shows the full ink pass. Both use the same standing pose at (550, 640), a camera origin of (−860, −315) and a crop above the waterline. These static proofs use scene geometry and approximate shading. They exclude the live light pass, water shader, moving ropes, motion and HUD.

![Gate and bridge before and after the west ink pass](review/Willow-Gate-West-Comparison.png)

### From collision to ink

1. Export the [west profile](review/west-profile.png) with `crossing/west_guide.gd`. Its origin is (−1000, 250) and one pixel equals one world unit. The left edge extends past the camera limit. The blocks continue below the pond to give the drawing room for roots.
2. Place the guide beside the approved `shore.png` and `willow.png`. Draw the upper lip, drop and landing as a single rock face. Run a root under both heights and vary its thickness. Break the moss edge around the stone planes. Leave enough quiet rock to see each root turn at gameplay scale.
3. Export RGBA, lossless with mipmaps. Check the alpha channel in isolation. The first terrace had a gray film outside the silhouette that obscured the mist. Reject opaque or semiopaque margins. Sample inside each atlas region to check that no neighboring art bleeds into the crop.
4. Fit the drawing to the existing walkable edges in `Backdrop/Path/WestBank`. Keep the 4 × 4 vertex grid connected, with nine faces sharing edges. Adjust UVs for a new drawing while keeping world positions fixed. Fade the rock into cool shadow below the standing surfaces. The last mesh row at y = 979 extends past the water at y = 864.
5. Check both approaches at game scale. Raise individual fronds to keep lamps readable, root the ivy on a visible seam and tuck both deck ends into the banks. For the first fit, the Silk frond covered a bulb and the ivy floated above the root. Raising the frond and lowering the ivy resolved both in the static review.

| WestBank vertex | World position | UV in terrace.png | Purpose |
| --- | --- | --- | --- |
| 5 | (420, 440) | (1482, 193) | End of the high turf |
| 9 | (420, 640) | (1482, 408) | Foot of the drop |
| 10 | (710, 640) | (1757, 408) | Start of the deck overlap |

### Artwork and placement

Each sheet lives in `crossing/`. All atlas rectangles below use x, y, width, height in source pixels.

| Sheet | Use | Keep aligned |
| --- | --- | --- |
| mural.png · 1254 × 1254 | Willow, four insets, arch, steps and surrounding roots | Door seam x = 0. Place the step just behind the 440 rim. Align the four small halos with the drawn bulbs. The original MuralDoor still drives arrival, light and exit. |
| terrace.png · 1882 × 836 | West cliff and landing | Hide only the inherited Landing and GateBank pictures. Keep their collision bodies active. |
| timber.png · 1774 × 887 | Deck (0, 440, 1774, 447), short bases (440, 205, 240, 215), zipline post (1120, 0, 190, 430) | Deck from x = 710 to 1470 at y = 640. Lamp centers near x = 760 and 1420. Keep the new InkPost under each existing post so the LowPost follows its runtime offset. Preserve Top, Peg, Knot and Handle. |
| canopy.png · 1774 × 887 | Bough (0, 0, 870, 887), lamp (900, 225, 270, 405), fern (1244, 220, 530, 540) | Reuse the depth layers, cord positions, light sources and unlit lamp materials. Keep all three hanging lights readable. |
| trunk.png · 1254 × 1254 | Left and right framing trunks | Preserve the approved east buttress, mirrored west trunk and the opening over the water. |

### Review in Godot

At 1280 × 720 and 0.465 zoom, use Backdrop's Editor View at (−860, −514) for arrival, (−285, −314) for the bridge and (1647, −420) for the upper bank. Run F6 to check moving fronds, the shadow on the player beneath each lamp, ripples at the posts, rope clearance during the ride and the door fade on return. Keep the existing player, creature, pickups, camera and lights in place while evaluating the environment.

## East bank study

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
6. **Review in context.** Compare the same camera and actor pose at play size. Inspect the frame with the flower open, covered and glowing again. Move from the bridge to the high bank and back along the zipline. Use this approved stretch as the reference for adjacent terrain.

### East guide from the graybox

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

Run from the Godot project root. Set GODOT to the editor executable. After import, check_bank.gd checks the collisions, actor positions, hidden layers, mesh landmarks, atlas bounds, reed depth, deck overlap, lamp alignment and post sockets. The two guide scripts accept absolute output paths. The route check uses the existing test in a temporary script with only its scene path changed.

```sh
GODOT="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --import
for hz in 60 120; do
  "$GODOT" --headless --path . --fixed-fps "$hz" -s res://explorer_r03/check_v2.gd -- "$hz" || break
done
"$GODOT" --headless --path . -s res://willow_gate/ink/check_bank.gd -- /tmp/willow-profile.png
"$GODOT" --headless --path . -s res://willow_gate/ink/crossing/west_guide.gd -- /tmp/willow-west-profile.png
work_dir=$(mktemp -d)
sed 's|res://pond_valley_preview/pond_valley.tscn|res://willow_gate/ink/willow_gate_v2.tscn|' pond_valley_preview/test_route.gd > "$work_dir/route.gd"
for seed in 17 12129; do
  "$GODOT" --headless --path . --fixed-fps 60 -s "$work_dir/route.gd" -- "$seed" || break
done
```

**Checked in Godot 4.7.2** · Geometry checks passed. Both seeds completed the arrival, leaf pickup, brief flinch, moth following, feeding, bounce, rope pickup, repair, ride, handle reset and return home. Static layout review covered arrival, both bridge joins, the flower shelf, clearing, high bank and trunks.

**Pending visual approval** · Check the lit flower against the moss, shadow detail below the cliff, plant motion, the water reflection and the moving camera at the top of the bounce. Look for planted feet at both ends of the step, a readable jump edge and a clear path to the rope. Check the lit scene in motion before promoting V2 to the main game.
