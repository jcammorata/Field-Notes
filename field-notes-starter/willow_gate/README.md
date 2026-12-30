# Willow Gate

Run `res://willow_gate/willow_gate.tscn` with F6. F5 still opens the project's original main scene. The playable graybox remains available in `pond_valley_preview`. This scene inherits its camera, collisions, player, creature logic, journal, zipline and home transition.

## Painting and placement

- Edit the Backdrop in the 2D editor. Its Editor View is the top left of the camera in world units. At 1280 × 720 and 0.465 zoom, use (-860, -514) for arrival, (-285, -314) for the bridge and (1647, -420) for the upper ledge approach.
- Keep the mural centered at x = 0. The original door owns its light and trigger. GateBank ends at (420, 440). The bridge runs from x = 710 to 1470 at y = 640. The garden rim is y = 548 and the high bank is y = 300.
- Keep all supporting art in Path. Mist, Fronds and Reeds use the existing depth layers. Repaint the source sheets in art at their current dimensions and preserve transparency. The bank sheet holds the ground above the bridge. The leaves sheet holds the hanging foliage, lantern and fern from left to right. Check sprite regions after a repaint.
- The two post lights illuminate passing actors. The hanging lanterns use unlit cores and additive halos. Only the flower and the player's lantern may attract moths. The pond reflects the canvas above its top edge before the foreground reeds and HUD draw.

## Review in motion

Cross the bridge in both directions, watch the shadow side of the character under each light and check the ripple reflection. Cover the flower, feed the toad, bounce up, repair the zipline and ride home. Check that the camera never reveals a cut edge on the canopy or the mural and that the hanging leaves never obscure the rope.
