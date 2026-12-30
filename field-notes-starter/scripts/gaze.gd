class_name Gaze
extends Node
## A creature's moving pupils. Each pupil bone shifts from its rest place
## toward `target`, as far as its reach allows, and eases there. The pupil
## pictures are drawn behind the eye pictures, which show them through the
## eyeball and hide them under the lids and outlines, so they work with every
## expression. The creature picks the target (creature.gd).

## The pupil bones.
@export var pupils: Array[NodePath] = []
## How far each pupil can move from its rest place, in its bone's px: x to
## the side, y up and down. One per pupil; the far eye is foreshortened, so
## it moves less.
@export var reaches := PackedVector2Array()
## How far up the pupils go, as a share of their reach: heavy lids would hide
## them, and a toad that keeps watching a moth should be seen to.
@export_range(0.0, 1.0) var up_share := 0.5
## How far away a target has to be, in the bone's px, for the pupils to move
## all the way; nearer ones move them less.
@export var full_at := 250.0
## How quickly the pupils follow (higher is snappier).
@export var speed := 12.0

## Where it looks, in global coordinates. Vector2.INF looks straight ahead.
var target := Vector2.INF

var _bones: Array[Node2D] = []
var _rests: Array[Vector2] = []


func _ready() -> void:
	process_priority = 10   # after the AnimationPlayer has turned the head this frame
	for path in pupils:
		var bone := get_node_or_null(path) as Node2D
		if bone:
			_bones.append(bone)
			_rests.append(bone.position)


func _process(delta: float) -> void:
	var follow := 1.0 - exp(-speed * delta)
	for i in _bones.size():
		var bone := _bones[i]
		var want := _rests[i]
		var head := bone.get_parent() as Node2D
		if target != Vector2.INF and head:
			var to := head.to_local(target) - _rests[i]
			var pull := to / maxf(to.length(), full_at)   # its length is at most 1
			var reach := reaches[i] if i < reaches.size() else Vector2(10.0, 5.0)
			want += Vector2(pull.x * reach.x, pull.y * reach.y * (up_share if pull.y < 0.0 else 1.0))
		bone.position = bone.position.lerp(want, follow)
