class_name Player
extends CharacterBody2D
## The naturalist: forgiving platforming plus animation state.
## The cutout rig lives under Facing/Rig. This script flips "Facing" to face
## the direction of travel, so animations stay free to key the Rig's own
## scale (squash and stretch). It plays animations by name:
## "idle", "walk", "jump" and "fall" (any that don't exist yet are skipped),
## and an action's animation, such as "offer", while the kid is busy with it.

@export var walk_speed := 220.0
@export var jump_velocity := -620.0
@export var gravity := 1600.0
## Seconds after walking off a ledge when a jump still works.
@export var coyote_time := 0.12
## Seconds a jump press is remembered before landing.
@export var jump_buffer := 0.12
## Falling below this height returns the kid to the last safe spot.
@export var fall_limit_y := 1500.0

## The speed (px per second) the walk animation was made for. The walk plays
## faster or slower to match the kid's real speed, so the boots stay planted
## with any walk_speed, and with a light push on the touch stick.
const WALK_ANIMATION_SPEED := 220.0

@onready var facing: Node2D = $Facing
@onready var anim: AnimationPlayer = $AnimationPlayer
## The item in hand, and its trips in and out of the pack.
@onready var hands: HeldItem = $Facing/Rig/Skeleton/Hips/Torso/UpperArmFront/ForearmFront/HandFront/HeldItem

var _coyote := 0.0
var _buffer := 0.0
var _last_safe_position := Vector2.ZERO
var _acting := false     # busy with an action such as offering: stands still
var _launched := false   # launched by a creature: letting go of Jump doesn't cut it short


func _ready() -> void:
	_last_safe_position = global_position
	add_to_group(&"player")   # creatures look here for food in the kid's hand


func _physics_process(delta: float) -> void:
	if is_on_floor():
		_coyote = coyote_time
		_last_safe_position = global_position
		if velocity.y >= 0.0:
			_launched = false
	else:
		velocity.y += gravity * delta
		_coyote -= delta

	_buffer -= delta
	if Input.is_action_just_pressed("jump") and not _acting:
		_buffer = jump_buffer
	if _buffer > 0.0 and _coyote > 0.0 and not _launched:
		velocity.y = jump_velocity
		_buffer = 0.0
		_coyote = 0.0
	# Letting go of jump early gives a smaller hop (but not after a creature's launch).
	if Input.is_action_just_released("jump") and velocity.y < 0.0 and not _launched:
		velocity.y *= 0.5

	var direction := 0.0 if _acting else Input.get_axis("move_left", "move_right")
	velocity.x = direction * walk_speed
	if direction != 0.0:
		# Keep Facing's size; only flip which way it faces.
		facing.scale.x = absf(facing.scale.x) * (1.0 if direction > 0.0 else -1.0)

	move_and_slide()

	# No fall damage: a fall just puts the kid back where they were.
	if global_position.y > fall_limit_y:
		global_position = _last_safe_position
		velocity = Vector2.ZERO

	_update_animation(direction)


func _update_animation(direction: float) -> void:
	if _acting:
		return   # the action's own animation holds
	var next := "idle"
	if not is_on_floor():
		next = "jump" if velocity.y < 0.0 else "fall"
	elif direction != 0.0:
		next = "walk"
	# assigned_animation keeps its name after a one-shot (jump, fall) ends;
	# current_animation goes blank, which would restart it mid-air.
	if anim.assigned_animation != next and anim.has_animation(next):
		anim.play(next)
	# A light push on the stick walks slowly, so slow the steps to match.
	anim.speed_scale = absf(direction) * walk_speed / WALK_ANIMATION_SPEED if next == "walk" else 1.0


## Starts an action such as offering: the kid stops, faces the point and
## plays the action's animation (if it exists) until end_action().
func start_action(animation: StringName, toward: Vector2) -> void:
	_acting = true
	velocity.x = 0.0
	facing.scale.x = absf(facing.scale.x) * (1.0 if toward.x >= global_position.x else -1.0)
	anim.speed_scale = 1.0
	if anim.has_animation(animation):
		anim.play(animation)


func end_action() -> void:
	_acting = false


func is_acting() -> bool:
	return _acting


## A creature has answered an offer: the kid looks pleased (the item was
## eaten), or takes the item back and looks at it.
func answer_offer(accepted: bool) -> void:
	if _acting:
		var answer := &"offer_accepted" if accepted else &"offer_rejected"
		if anim.has_animation(answer):
			anim.play(answer)


## A creature sends the kid flying upward, like a fed Bubble Toad's bounce.
func launch(speed: float) -> void:
	velocity.y = -speed
	_launched = true


## Where the item in hand is, for a creature taking it.
func hand_position() -> Vector2:
	return hands.global_position
