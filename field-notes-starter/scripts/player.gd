extends CharacterBody2D
## The naturalist: forgiving platforming plus animation state.
## The cutout rig lives under Facing/Rig. This script flips "Facing" to face
## the direction of travel, so animations stay free to key the Rig's own
## scale (squash and stretch). It plays animations by name:
## "idle", "walk", "jump" and "fall" (any that don't exist yet are skipped).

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

var _coyote := 0.0
var _buffer := 0.0
var _last_safe_position := Vector2.ZERO


func _ready() -> void:
	_last_safe_position = global_position


func _physics_process(delta: float) -> void:
	if is_on_floor():
		_coyote = coyote_time
		_last_safe_position = global_position
	else:
		velocity.y += gravity * delta
		_coyote -= delta

	_buffer -= delta
	if Input.is_action_just_pressed("jump"):
		_buffer = jump_buffer
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_velocity
		_buffer = 0.0
		_coyote = 0.0
	# Letting go of jump early gives a smaller hop.
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	var direction := Input.get_axis("move_left", "move_right")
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
