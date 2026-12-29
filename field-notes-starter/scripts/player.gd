class_name Player
extends CharacterBody2D
## The naturalist: forgiving platforming plus animation state.
## The cutout rig lives under Facing/Rig. This script flips "Facing" to face
## the direction of travel, so animations stay free to key the Rig's own
## scale (squash and stretch). It plays animations by name:
## "idle", "walk", "jump" and "fall" (any that don't exist yet are skipped),
## and an action's animation, such as "offer", while the kid is busy with it.
##
## The kid also has thoughts about what happens (think()): the HUD's
## ThoughtBox shows each one once, as a short line above the kid's head.

## Sent when the kid has a thought about something, such as &"refused" when a
## creature turns down an offer. The ThoughtBox holds the words.
signal thinks(about: StringName)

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
## Seconds into the "slap" animation when the open hand lands.
const SLAP_HIT := 0.2
## How fast the kid shuffles back to make room before an action, in px per second.
const STEP_BACK_SPEED := 360.0

@onready var facing: Node2D = $Facing
@onready var anim: AnimationPlayer = $AnimationPlayer
## The item in hand, and its trips in and out of the pack.
@onready var hands: HeldItem = $Facing/Rig/Skeleton/Hips/Torso/UpperArmFront/ForearmFront/HandFront/HeldItem

var _coyote := 0.0
var _buffer := 0.0
var _last_safe_position := Vector2.ZERO
var _acting := false     # busy with an action such as offering: stands still
var _launched := false   # launched by a creature: letting go of Jump doesn't cut it short
var _drift := 0.0        # while acting, a walk of the kid's own (px per second), like stepping out of a doorway
var _riding := false     # hanging from something that carries them, like a zipline's handle


func _ready() -> void:
	_last_safe_position = global_position
	add_to_group(&"player")   # creatures look here for food in the kid's hand


func _physics_process(delta: float) -> void:
	if _riding:
		return   # whatever carries the kid moves them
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

	var direction := _drift / walk_speed if _acting else Input.get_axis("move_left", "move_right")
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
	if _acting and _drift == 0.0:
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
	_drift = 0.0


## Walks the kid at `speed` px per second (negative is left), ignoring the
## controls, until end_action(): a moment of the game's own, like stepping
## out of a doorway. They still fall and land as usual.
func walk_on(speed: float) -> void:
	_acting = true
	_drift = speed


## Walks the kid to x along the ground, ignoring the controls (a second at
## most), and leaves them busy until end_action() or another action.
func walk_to(x: float) -> void:
	_acting = true
	await _step_to(x)


## A small hop of the kid's own, keeping any walk_on().
func hop() -> void:
	velocity.y = jump_velocity * 0.55


## Hangs the kid from something that carries them, like a zipline's handle,
## facing the way they'll go: they reach up (the "hang" animation), stop
## walking, jumping and falling, and pass through things. Whatever carries
## them moves them, then calls let_go().
func hang(toward: Vector2) -> void:
	start_action(&"hang", toward)
	_riding = true
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred(&"disabled", true)


## Lets go of what carried the kid: they drop and land as usual.
func let_go() -> void:
	_riding = false
	end_action()
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred(&"disabled", false)
	create_tween().tween_property(facing, "rotation", 0.0, 0.15)


## Whether the kid is hanging from something that carries them.
func is_riding() -> bool:
	return _riding


## Waits for the action's animation to finish, then frees the kid.
func finish_action() -> void:
	var rest := anim.current_animation_length - anim.current_animation_position
	if rest > 0.0:
		await get_tree().create_timer(rest, false).timeout
	end_action()


func is_acting() -> bool:
	return _acting


## Slaps something with an open hand, such as a glow flower: the kid gets to
## `distance` from `spot` (walking up, or shuffling back if too close), faces
## it and swings. Returns the moment the hand lands, with the kid still busy;
## call finish_action() for the rest of the swing.
func slap(spot: Vector2, distance: float) -> void:
	_acting = true
	var side := signf(global_position.x - spot.x)   # which side of it the kid is on
	if side == 0.0:
		side = -signf(facing.scale.x)
	await _step_to(spot.x + side * distance)
	start_action(&"slap", spot)
	await get_tree().create_timer(SLAP_HIT, false).timeout


## Moves the kid to x along the ground, ignoring the controls: walking if
## that's forward, shuffling backward (still facing the same way) if it's
## only a little way behind. Stops at walls, and after a second at most.
func _step_to(x: float) -> void:
	var time := 0.0
	while absf(x - global_position.x) > 1.0 and time < 1.0:
		var way := signf(x - global_position.x)
		var forward := way == signf(facing.scale.x) or absf(x - global_position.x) > 40.0
		if forward:
			facing.scale.x = absf(facing.scale.x) * way
			if anim.assigned_animation != &"walk":
				anim.play(&"walk")
				anim.speed_scale = walk_speed / WALK_ANIMATION_SPEED
		var speed := walk_speed if forward else STEP_BACK_SPEED
		var step := minf(absf(x - global_position.x), speed * get_physics_process_delta_time())
		if move_and_collide(Vector2(way * step, 0.0)):
			return   # a wall
		await get_tree().physics_frame
		time += get_physics_process_delta_time()


## A creature has answered an offer: the kid looks pleased (the item was
## eaten), or takes the item back, looks at it, and wonders.
func answer_offer(accepted: bool) -> void:
	if _acting:
		var answer := &"offer_accepted" if accepted else &"offer_rejected"
		if anim.has_animation(answer):
			anim.play(answer)
	if not accepted:
		think(&"refused")


## The kid has a thought about something (a key such as &"refused"); the
## ThoughtBox shows its words.
func think(about: StringName) -> void:
	thinks.emit(about)


## Whether a creature has just sent the kid flying, like a fed toad's bounce.
func is_launched() -> bool:
	return _launched


## A creature sends the kid flying upward, like a fed Bubble Toad's bounce.
func launch(speed: float) -> void:
	velocity.y = -speed
	_launched = true


## Where the item in hand is, for a creature taking it.
func hand_position() -> Vector2:
	return hands.global_position
