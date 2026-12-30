extends Player
## R03 movement on the existing V2 body. Facing, actions and the camera stay on Player.
const Controls := preload("controls.gd")
const RUN_STRIDE := 1.56 * 107.0
const WALK_STRIDE := 0.492 * 107.0
const POSES_PER_SECOND := 48.0
const MASK_ENERGY := 1.26

@export_group("Ground")
@export_range(100.0, 650.0, 0.1) var run_speed := 480.0
@export_range(30.0, 190.0, 0.1) var slow_speed := WALK_STRIDE
@export_range(0.01, 0.4, 0.001) var seconds_to_run := 4.0 / 60.0
@export_range(0.01, 0.4, 0.001) var seconds_to_stop := 0.075
@export_group("Jump")
@export_range(25.0, 200.0) var hop_height := 80.25
@export_range(40.0, 245.0) var jump_height := 172.27
@export_range(0.2, 1.1, 0.001) var hop_duration := 0.35
@export_range(0.2, 1.1, 0.001) var jump_duration := 0.55
@export_range(0.0, 0.15, 0.001) var anticipation := 2.0 / 60.0
@export_range(0.1, 1.5, 0.05) var air_control := 0.95

var stride := 0.0
var last_drop := 0.0
var ground_y := 0.0
var _queued_tap := false
var _prep := 0.0
var _short := false
var _vertical := 0.0
var _gravity := 0.0
var _up_speed := 0.0
var _apex_y := 0.0
var _start := 0.0
var _stop := 0.0
var _landing := 0.0
var _heavy := false
var _idle := 0.0
var _prev_axis := 0.0
var _walking := false
var _jump_down := false
var _previous_x := 0.0
var _probe := KinematicCollision2D.new()
var _wall_offset := 0.0
var _light_phase := 0.0

@onready var explorer: Node2D = $Facing/ExplorerR03
@onready var reach: Polygon2D = $Facing/ExplorerR03/Reach
@onready var grip: Marker2D = $Facing/ExplorerR03/Reach/Grip
@onready var lantern: Bone2D = $Facing/Rig/Skeleton/Hips/Torso/Lantern
@onready var opening: Marker2D = $Facing/Rig/Skeleton/Hips/Torso/PackOpening
@onready var _item_scale := hands.global_scale.abs()
@onready var mask_light: PointLight2D = lantern.get_node("LanternLight")
@onready var _radius: float = $CollisionShape2D.shape.radius
@onready var ink := $Facing/ExplorerR03/Ink
@onready var shadow := $Shadow


func _init() -> void:
	# Reuse Player's timers. Leave walk_speed for the door and scripted steps.
	coyote_time = 0.085
	jump_buffer = 0.11


func _ready() -> void:
	super()
	Controls.install()
	process_priority = 20  # Position props after AnimationPlayer, before Zipline.
	anim.play(&"idle")
	# Keep the sockets and the action clock. Animation tracks can toggle polygon
	# visibility, so exclude the old cutouts from every canvas layer.
	for part in $Facing/Rig.get_children():
		if part is Polygon2D:
			part.visibility_layer = 0
			part.set_process(false)
	$Facing/Rig.show()
	# The mask illuminates its wearer and nearby surfaces. Preserve the
	# inherited Glow marker, which also determines the moths' behaviour.
	mask_light.color = Color(1.0, 0.77, 0.48)
	mask_light.height = 70.0
	mask_light.energy = MASK_ENERGY
	mask_light.texture_scale = 9.0
	var thoughts := get_node_or_null("../HUD/ThoughtBox") as ThoughtBox
	if thoughts:
		thoughts.lines[&"moth_to_lantern"] = "Did that moth just fly toward my mask?"
	_previous_x = global_position.x
	_apex_y = global_position.y
	_jump_down = _jump_held()
	_reset_arc()
	ink.pose(&"idle", 0)
	shadow.update_contact()


# Keep the original HeldItem, LanternLight, Glow and pack marker in their
# original paths. Their world transforms follow the visible glove and satchel.
func _process(delta: float) -> void:
	_light_phase = fposmod(_light_phase + delta * 2.4, TAU)
	var intensity := 1.0 + 0.06 * sin(_light_phase) + 0.025 * sin(3.0 * _light_phase)
	mask_light.energy = MASK_ENERGY * intensity
	ink.emission.material.set_shader_parameter(&"strength", intensity)
	var pack: Vector2 = ink.pack_point()
	var hand: Vector2 = ink.hand_point()
	var basis := explorer.global_transform
	hands.global_transform = basis * Transform2D(0.0, _item_scale, 0.0, hand)
	mask_light.global_position = basis * ink.mask_point()
	opening.global_position = basis * (pack + Vector2(3, -15))


func _jump_held() -> bool:
	return Input.is_action_pressed(&"jump") or Input.is_action_pressed(&"r03_jump")


func _physics_process(dt: float) -> void:
	var down := _jump_held()
	var pressed := not _jump_down and (down or Input.is_action_just_pressed(&"jump")
			or Input.is_action_just_pressed(&"r03_jump"))
	_jump_down = down
	if _riding:
		return
	var axis := Input.get_axis(&"move_left", &"move_right")
	if is_zero_approx(axis):
		axis = Input.get_axis(&"r03_left", &"r03_right")
	var grounded := is_on_floor()
	if grounded:
		if global_position.y < fall_limit_y:
			_last_safe_position = global_position
		_coyote = 0.0 if _launched else coyote_time
		ground_y = global_position.y
		_apex_y = ground_y

	if _acting:
		# Scripted steps already move via Player._step_to. The door uses drift.
		_cancel_input()
		axis = signf(_drift)
		velocity.x = _drift
		if axis != 0.0:
			facing.scale.x = absf(facing.scale.x) * axis
	else:
		_update_horizontal(dt, axis, Input.is_action_pressed(&"r03_walk"), grounded)
		if not _launched:
			_jump_input(dt, grounded, pressed, down)

	# Integrate from the mid-step velocity so hop height is stable at 60 and 120 Hz.
	var starting_y := global_position.y
	velocity.y = minf(1350.0, _vertical + 0.5 * _gravity * dt)
	_vertical = minf(1350.0, _vertical + _gravity * dt)
	move_and_slide()
	if global_position.y > fall_limit_y:
		global_position = _last_safe_position
		velocity = Vector2.ZERO
		_vertical = 0.0
		_launched = false
		_cancel_input()
		_reset_arc()
		_apex_y = global_position.y
		_previous_x = global_position.x
		reset_physics_interpolation()
	if is_on_ceiling() and _vertical < 0.0:
		_vertical = 0.0
	_apex_y = minf(_apex_y, global_position.y)
	if is_on_floor():
		_launched = false
		_vertical = 0.0
		ground_y = global_position.y
		if not grounded:
			last_drop = maxf(0.0, ground_y - _apex_y)
			_heavy = last_drop > 118.0
			_landing = (18.0 if _heavy else 7.0) / POSES_PER_SECOND
			_start = 0.0
			_stop = 0.0
			stride = 0.0
	elif grounded and global_position.y >= starting_y and _prep <= 0.0 and not _launched:
		# Stepping off an edge should start on the falling side of the clip.
		_reset_arc()
	_start = maxf(0.0, _start - dt)
	_stop = maxf(0.0, _stop - dt)
	var distance := absf(global_position.x - _previous_x)
	_previous_x = global_position.x
	shadow.update_contact()
	if _acting and grounded and is_on_floor():
		if distance > 0.001:
			_walking = true
			_locomotion(distance)
		else:
			ink.action(anim.assigned_animation, anim.current_animation_position)
	else:
		_animate(dt, distance, axis)
	_landing = maxf(0.0, _landing - dt)
	_prev_axis = axis
	ink.flow(dt, velocity / run_speed, signf(facing.scale.x))
	_clear_walls(dt)


# The coat, pack and an outstretched arm can extend beyond the capsule.
# Probe the body's horizontal clearance and tuck only the picture away from
# nearby walls. This never changes collision shapes, velocity or camera target.
func _clear_walls(dt: float) -> void:
	var direction := signf(facing.scale.x)
	var extent: Vector2 = ink.clearance(hands.texture != null)
	# Ease back toward the feet when a long pose ends. Keep this displacement
	# in world space so a turn mirrors the mask without flipping the offset.
	var left := _overhang(-1.0, extent.x if direction > 0.0 else extent.y)
	var right := _overhang(1.0, extent.y if direction > 0.0 else extent.x)
	_wall_offset = move_toward(_wall_offset, 0.0, run_speed * dt)
	if left > 0.0:
		_wall_offset = maxf(left, _wall_offset)
	elif right > 0.0:
		_wall_offset = minf(-right, _wall_offset)
	ink.position.x = direction * _wall_offset


func _overhang(direction: float, extent: float) -> float:
	var excess := extent + 0.25 - _radius
	if excess > 0.0 and test_move(global_transform, Vector2(direction * excess, 0.0), _probe):
		if absf(_probe.get_normal().x) > 0.9:
			# A glove can already be above the lip while the boots are
			# still approaching it. Only tuck the part below that lip.
			var shape := _probe.get_collider_shape() as CollisionShape2D
			if _vertical < 0.0 and shape and shape.shape is RectangleShape2D:
				var rect: Rect2 = shape.global_transform * shape.shape.get_rect()
				var rise := global_position.y - rect.position.y
				if rise < _vertical * _vertical / (2.0 * _gravity):
					excess *= smoothstep(25.0, 100.0, rise)
			return maxf(0.0, excess - absf(_probe.get_travel().x))
	return 0.0


func _cancel_input() -> void:
	_buffer = 0.0
	_coyote = 0.0
	_queued_tap = false
	_prep = 0.0
	_start = 0.0
	_stop = 0.0
	_landing = 0.0


func _reset_arc() -> void:
	_short = false
	_gravity = 8.0 * jump_height / pow(jump_duration, 2)
	_up_speed = 4.0 * jump_height / jump_duration


# Preserve the room's scripted arcs. Jump release must never cut a toad bounce.
func launch(speed: float) -> void:
	super(speed)
	_scripted_arc()


func hop() -> void:
	super()
	_scripted_arc()


func _scripted_arc() -> void:
	_cancel_input()
	_short = false
	_gravity = gravity
	_vertical = velocity.y
	_up_speed = -_vertical
	_apex_y = global_position.y


func hang(toward: Vector2) -> void:
	super(toward)
	_cancel_input()
	shadow.hide()
	ink.pose(&"air", 5)
	ink.reset_flow()
	_wall_offset = 0.0
	ink.position.x = 0.0
	reach.show()


func let_go() -> void:
	super()
	reach.hide()
	_reset_arc()
	_vertical = 0.0
	_apex_y = global_position.y
	_previous_x = global_position.x


func hand_position() -> Vector2:
	if _riding:
		return grip.global_position
	return super()


func _jump_input(dt: float, grounded: bool, pressed: bool, held: bool) -> void:
	if pressed and _prep <= 0.0:
		_buffer = maxf(jump_buffer, dt)
		_queued_tap = false
	if not held and (_buffer > 0.0 or _prep > 0.0):
		_queued_tap = true

	if _buffer > 0.0 and (grounded or _coyote > 0.0) and _prep <= 0.0:
		_prep = anticipation if grounded else 0.0
		_buffer = 0.0
		_coyote = 0.0
		_landing = 0.0
		_stop = 0.0
		_start = 0.0
		if _prep <= 0.0:
			_launch()
	elif _prep > 0.0:
		_prep -= dt
		if _prep < 0.00001:
			_launch()
	_buffer = maxf(_buffer - dt, 0.0)
	_coyote = maxf(_coyote - dt, 0.0)
	if not held and _vertical < 0.0 and not _short:
		_cut_jump()


func _update_horizontal(dt: float, axis: float, walk: bool, grounded: bool) -> void:
	var magnitude := absf(axis)
	_walking = walk or (magnitude > 0.0 and magnitude < 0.36)
	var target := axis * run_speed
	if _walking:
		target = signf(axis) * slow_speed * minf(magnitude * 3.0, 1.0)
	if axis != 0.0:
		facing.scale.x = absf(facing.scale.x) * signf(axis)
		if velocity.x * axis < 0.0:
			velocity.x = signf(axis) * minf(absf(velocity.x), absf(target))
		if grounded and _prev_axis == 0.0 and absf(velocity.x) < 5.0:
			stride = 0.0
			_start = 0.0 if _walking else seconds_to_run
		_stop = 0.0
		if _prev_axis == 0.0 or axis * _prev_axis < 0.0:
			_landing = 0.0
	elif grounded and _prev_axis != 0.0 and _prep <= 0.0:
		_start = 0.0
		_stop = 10.0 / POSES_PER_SECOND if absf(velocity.x) > slow_speed + 2.0 else 0.0
	var time := seconds_to_stop if absf(target) < absf(velocity.x) else seconds_to_run
	var rate := run_speed / time
	velocity.x = move_toward(velocity.x, target, rate * dt * (1.0 if grounded else air_control))


func _launch() -> void:
	_prep = 0.0
	_coyote = 0.0
	_short = _queued_tap
	_queued_tap = false
	ground_y = global_position.y
	_apex_y = ground_y
	var height := minf(hop_height, jump_height) if _short else jump_height
	var duration := hop_duration if _short else jump_duration
	_gravity = 8.0 * height / (duration * duration)
	_up_speed = 4.0 * height / duration
	_vertical = -_up_speed


func _cut_jump() -> void:
	# A release during ascent interpolates between tap and full height.
	var attained := maxf(0.0, ground_y - global_position.y)
	var floor_height := minf(hop_height, jump_height)
	var proportion := clampf(attained / jump_height, 0.0, 1.0)
	var aim := lerpf(floor_height, jump_height, proportion)
	_short = true
	_gravity = lerpf(8.0 * floor_height / pow(hop_duration, 2), _gravity, proportion)
	_vertical = -minf(-_vertical, sqrt(2.0 * _gravity * maxf(aim - attained, 0.0)))
	_up_speed = sqrt(2.0 * _gravity * aim)


func _animate(dt: float, distance: float, axis: float) -> void:
	if _prep > 0.0:
		var t := 1.0 - _prep / maxf(anticipation, 0.001)
		ink.pose(&"takeoff", 1 + roundi(2.0 * t))
	elif not is_on_floor():
		var progress := clampf(1.0 + _vertical / _up_speed, 0.0, 2.0)
		# A higher shelf shortens the descent. Use the existing shadow ray
		# to time the hand recovery without changing the jump or knee tuck.
		var arm_phase := progress
		if _vertical > 0.0 and shadow.is_colliding():
			var gap := maxf(0.0, shadow.get_collision_point().y - global_position.y)
			var impact_speed := sqrt(_vertical * _vertical + 2.0 * _gravity * gap)
			arm_phase = maxf(progress, 1.0 + _vertical / impact_speed)
		ink.jump_pose(progress, _short, arm_phase)
	elif _landing > 0.0:
		var index := roundi((18 if _heavy else 7) - _landing * POSES_PER_SECOND)
		if axis == 0.0 or (is_on_wall() and distance < 0.001):
			ink.pose(&"heavy" if _heavy else &"soft", index)
			return
		# Keep moving through the compression. Catch the next footfall
		# under the body instead of restarting on a fully extended leg.
		if index < 3:
			ink.pose(&"soft", index)
			return
		_landing = 0.0
		stride = 0.1
		_locomotion(distance)
	elif _stop > 0.0:
		ink.pose(&"stop", roundi(10.0 - _stop * POSES_PER_SECOND))
	elif _start > 0.0 and distance > 0.001:
		ink.pose(&"start", 1 + floori(3.0 * (1.0 - _start / seconds_to_run)))
	elif distance > 0.001 and axis != 0.0:
		_locomotion(distance)
	else:
		_idle = fposmod(_idle + dt, 3.0)
		ink.pose(&"idle", floori(_idle * 12.0))


func _locomotion(distance: float) -> void:
	stride = fposmod(stride + distance / (WALK_STRIDE if _walking else RUN_STRIDE), 1.0)
	ink.pose(&"walk" if _walking else &"run", floori(stride * (24 if _walking else 20)))
