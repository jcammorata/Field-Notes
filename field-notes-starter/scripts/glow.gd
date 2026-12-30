class_name Glow
extends Marker2D
## Something that shines, the way creatures see it: the kid's lantern, a glow
## flower. Glowmoths fly to the brightest one they can see (AttractedByLight).
## Put it where the light is. Its Light2D is only the look; creatures go by
## this, so tuning how a light looks never changes a puzzle.

## How bright creatures find it. The glow flower (1) outshines the kid's
## lantern (0.6), so moths stay at the flower until it goes dark.
@export var brightness := 1.0
## Whether it's shining now. A shut or covered flower isn't.
@export var lit := true

## Every Glow in the game is in this group.
const GROUP := &"glows"


func _enter_tree() -> void:
	add_to_group(GROUP)
