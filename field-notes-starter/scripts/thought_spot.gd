class_name ThoughtSpot
extends Area2D
## A place where the kid has a thought, such as "too high" under a ledge the
## kid can't jump to. Set its shape in the editor and its Thought key (one of
## the ThoughtBox's lines). By default the kid only thinks it while jumping
## (not when walking through, and not when a creature has launched them).

## Which thought, a key in the ThoughtBox's lines.
@export var thought: StringName
## Only while the kid is in the air from their own jump.
@export var only_jumping := true


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var kid := body as Player
	if kid == null:
		return
	if only_jumping and (kid.is_on_floor() or kid.is_launched()):
		return
	kid.think(thought)
