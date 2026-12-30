class_name Flop
extends Node
## A creature's floppy parts, such as the Bubble Toad's ear flaps. Each bone
## swings around the pose its animation gives it, like a weight on a spring:
## it lags when the creature jerks or turns its head, swings when it squishes
## or bounces, then settles. Animations still pose the bones; this adds the
## flop on top. It measures motion in the rig's own space, so turning the
## creature around doesn't set the flaps swinging.

## The floppy bones.
@export var bones: Array[NodePath] = []
## Where each part's weight sits from its bone's pivot, in the bone's own px:
## the middle of what swings, measured from the art. One per bone.
@export var reaches := PackedVector2Array()
## The rig: the space motion is measured in (unflipped, in the art's px).
@export var frame: NodePath
## How many times a second a flap REFERENCE px long swings back and forth;
## shorter flaps swing faster, like shorter pendulums.
@export var bounce := 2.5
## How quickly the swinging dies away: 0 swings forever, 1 settles without
## swinging past.
@export_range(0.0, 1.0) var settle := 0.22
## How strongly the head moving swings the flaps...
@export var swing := 1.0
## ...and how strongly its turning does.
@export var twist := 3.0
## The most a flap swings from its pose, in degrees.
@export var most := 28.0

const MOST_ACCELERATION := 30000.0   # rig px/s²: ignores jumps, such as being moved by code
const REFERENCE := 100.0             # rig px: a flap this long swings at `bounce`

var _flaps: Array[Dictionary] = []
var _rig: Node2D


func _ready() -> void:
	process_priority = 10   # after the AnimationPlayer has posed the bones this frame
	_rig = get_node_or_null(frame) as Node2D
	for i in bones.size():
		var bone := get_node_or_null(bones[i]) as Node2D
		if bone:
			_flaps.append({"bone": bone, "reach": reaches[i] if i < reaches.size() else Vector2(60.0, 0.0),
					"base": bone.rotation, "wrote": INF, "angle": 0.0, "speed": 0.0, "fresh": true})


func _process(delta: float) -> void:
	if _rig == null or delta <= 0.0:
		return
	delta = minf(delta, 1.0 / 30.0)
	var to_rig := _rig.global_transform.affine_inverse()
	var limit := deg_to_rad(most)
	for f in _flaps:
		var length := maxf((f.reach as Vector2).length(), 1.0)
		var rate := TAU * bounce * sqrt(REFERENCE / length)
		var k := rate * rate
		var c := 2.0 * settle * rate
		var bone: Node2D = f.bone
		var parent := bone.get_parent() as Node2D
		# The pose the animation gave it this frame, or the last one if nothing has since.
		if not is_equal_approx(bone.rotation, f.wrote):
			f.base = bone.rotation
		# How its pivot moves, and how what it hangs from turns, in the rig's space.
		var pivot: Vector2 = to_rig * bone.global_position
		var turn := to_rig.basis_xform(parent.global_transform.x).angle()
		if f.fresh:
			f.merge({"pivot": pivot, "velocity": Vector2.ZERO, "turn": turn, "spin": 0.0, "fresh": false}, true)
		var velocity: Vector2 = (pivot - f.pivot) / delta
		var acceleration: Vector2 = ((velocity - f.velocity) / delta).limit_length(MOST_ACCELERATION)
		var spin := wrapf(turn - f.turn, -PI, PI) / delta
		var spin_acceleration: float = (spin - f.spin) / delta
		f.pivot = pivot
		f.velocity = velocity
		f.turn = turn
		f.spin = spin
		# The weight is pushed opposite to how the pivot speeds up, and left behind
		# when what it hangs from turns; a spring pulls it back to its pose.
		var weight: Vector2 = (f.reach as Vector2).rotated(turn + f.base + f.angle)
		var push := weight.cross(-acceleration) / (length * REFERENCE)
		var pull: float = -k * f.angle - c * f.speed + swing * push - twist * spin_acceleration
		f.speed += pull * delta
		f.angle = clampf(f.angle + f.speed * delta, -limit, limit)
		if absf(f.angle) >= limit:
			f.speed *= 0.5
		bone.rotation = f.base + f.angle
		f.wrote = bone.rotation
