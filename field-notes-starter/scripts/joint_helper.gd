@tool
extends Bone2D
## A helper bone at a knee or elbow. It turns by half of the joint's bend, so
## the sleeve or trouser leg stays round when it bends instead of pinching.
## Only the joint's own bone (the shin or forearm) needs animating; this one
## follows it, in the editor too.

## The bone this one follows, such as ShinFront.
@export var follow: Bone2D
## How much of that bone's turn this one takes. Half keeps the joint round.
@export_range(0.0, 1.0) var ratio := 0.5


func _ready() -> void:
	# Run after the AnimationPlayer has posed the joint this frame.
	process_priority = 10


func _process(_delta: float) -> void:
	if follow:
		rotation = follow.rotation * ratio
