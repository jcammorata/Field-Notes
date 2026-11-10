class_name Bouncy
extends Area2D
## A creature rule: once the creature is content, a kid who lands on it gets
## launched upward, like a fed Bubble Toad puffing up. While it's hungry, it
## just squishes. Place this area along the top of the creature.

## How fast the kid leaves, in pixels per second. The kid's own jump is 620.
@export var launch_speed := 950.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var kid := body as Player
	var creature := get_parent() as Creature
	if kid == null or creature == null:
		return
	if creature.mood == &"content":
		kid.launch(launch_speed)
		creature.react(&"bounce")
	else:
		creature.react(&"squish")
