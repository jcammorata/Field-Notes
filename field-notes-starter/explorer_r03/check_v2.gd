extends SceneTree
## Exercise the actual V2 player and geometry at the requested physics rate.
## godot --headless --fixed-fps 60 -s res://explorer_r03/check_v2.gd -- 60
const ROOM := "res://willow_gate/ink/willow_gate_v2.tscn"
var kid
var hz := 60
var failed := false
var clips := {}
var flight := 0.0
var crest := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		hz = int(args[0])
	Engine.physics_ticks_per_second = hz
	create_timer(25.0).timeout.connect(func(): quit(1))
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true
	else:
		print("PASS  ", label)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame
		clips[kid.ink.clip] = true


# Measure the rendered joint positions, including the far arm when occluded.
func _arm_bends() -> Vector2:
	var body = kid.ink.motion
	var upper: Vector2 = body.elbow - body.shoulder
	var far_upper: Vector2 = body.far_elbow - body.far_shoulder
	return Vector2(upper.angle_to(body.glove - body.elbow),
			far_upper.angle_to(body.far_glove - body.far_elbow)) * (-180.0 / PI)


func _jump(seconds: float) -> float:
	var start: float = kid.position.y
	var top := start
	var airborne := 0
	var highest := 0
	var sweep := false
	var highest_knee := INF
	var tuck := false
	var forward := true
	var extended := false
	var recovered := false
	var aligned := true
	var relaxed := true
	Input.action_press(&"jump")
	for i in hz * 2:
		if i == roundi(seconds * hz):
			Input.action_release(&"jump")
		await _ticks(1)
		if kid.is_on_floor() and top < start:
			break
		if not kid.is_on_floor():
			airborne += 1
			var body = kid.ink.motion
			var angles := _arm_bends()
			relaxed = relaxed and minf(angles.x, angles.y) > 10.0 and maxf(angles.x, angles.y) < 70.0
			sweep = sweep or (kid.velocity.y < 0 and body.glove.x < body.belt.x - 45.0)
			highest_knee = minf(highest_knee, body.far_knee.y)
			if absf(kid._vertical) < 0.1 * kid._up_speed:
				var lift: float = body.ankle.y - body.far_ankle.y
				tuck = tuck or (body.far_knee.y <= 19.0 and body.far_knee.x >= 34.0
						and lift >= 22.0 and lift <= 32.0)
				var collar: Vector2 = body.torso * body.NECK
				forward = forward and collar.x > body.belt.x + body.far_knee.x - 11.0
				forward = forward and body.head.get_rotation() < body.torso.get_rotation()
			extended = extended or (kid.velocity.y > 0 and maxf(angles.x, angles.y) < 26.0
					and body.shoulder.x - body.glove.x > 60.0
					and body.far_shoulder.x - body.far_glove.x > 53.0
					and body.glove.y < body.shoulder.y + 25.0)
			recovered = recovered or (extended and body.glove.x > body.shoulder.x
					and body.glove.y > body.belt.y and minf(angles.x, angles.y) > 39.0)
			aligned = aligned and body.visible and kid.hands.global_position.distance_to(
					body.to_global(body.glove)) < 0.1 and kid.mask_light.global_position.distance_to(
					body.to_global(body.head * body.MASK_CENTER)) < 0.1
		if kid.position.y < top:
			top = kid.position.y
			highest = airborne
	flight = float(airborne + 1) / hz
	crest = float(highest) / hz
	Input.action_release(&"jump")
	_check(sweep and tuck, "Arm sweep with one lifted boot at the apex")
	_check(highest_knee >= 12.0, "Leading knee stays below the belt (%.1f px minimum)" % highest_knee)
	_check(tuck and forward, "Chest leans over the lifted knee while the mask faces ahead")
	_check(extended and relaxed, "Both arms trail behind with soft elbows past the apex")
	_check(recovered, "Hands swing down and elbows bend again before landing")
	_check(aligned, "Glove and light follow the airborne joints")
	_check(absf(start - kid.position.y) < 0.2 and kid.is_on_floor(), "Land on the bridge")
	return start - top


func _run() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	room.get_node("MuralDoor").arrive = false
	kid = room.get_node("Player")
	kid.position = Vector2(950, 640)
	root.add_child(room)
	await _ticks(5)
	var shape: CapsuleShape2D = kid.get_node("CollisionShape2D").shape
	_check(get_nodes_in_group(&"player") == [kid] and kid is CharacterBody2D and shape.radius == 30.0
			and shape.height == 160.0, "Original body, capsule and group")
	_check(room.camera.get_parent() == kid and room.camera.zoom.is_equal_approx(Vector2.ONE * 0.465)
			and room.camera.limit_left == -860 and room.camera.limit_right == 4400, "V2 camera")
	_check(kid.lantern.get_node("LanternLight/Glow").owner == kid and kid.hands.is_visible_in_tree()
			and kid.shadow.visible, "Glow, hand and ground contact")
	_check(kid.ink.emission.visible and kid.mask_light.energy > 0.9 and kid.mask_light.texture_scale >= 8.0
			and kid.get_node("Facing/Rig/LanternArt").visibility_layer == 0
			and kid.mask_light.global_position.distance_to(kid.explorer.to_global(kid.ink.mask_point())) < 0.1,
			"Mask carries the glow")
	_check("mask" in room.get_node("HUD/ThoughtBox").lines[&"moth_to_lantern"], "V2 moth hint")
	var pad := InputEventJoypadButton.new()
	pad.device = 0
	pad.button_index = JOY_BUTTON_A
	_check(pad.is_action(&"r03_jump"), "Controller jump")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_SHIFT
	_check(key.is_action(&"r03_walk"), "Walk modifier")

	Input.action_press(&"move_right")
	await _ticks(roundi(hz / 15.0))
	_check(absf(kid.velocity.x - 480.0) < 0.1, "Full speed in 67 ms")
	await _ticks(hz / 5)
	var x: float = kid.position.x
	var phase: float = kid.stride
	var low := INF
	var high := -INF
	var mask_error := 0.0
	var glove_error := 0.0
	var min_bend := Vector2(INF, INF)
	var max_bend := Vector2(-INF, -INF)
	var mesh = kid.ink.motion.cloth
	var pinned: PackedVector2Array = mesh.points.slice(0, mesh.COLS)
	var held := true
	var crests := 0
	var lifted := false
	var cloth_clear := true
	# Sample one second at full pace. The stride follows distance even when
	# there is no integer number of physics ticks per leg cycle.
	for i in hz:
		await _ticks(1)
		var hem: float = mesh.points[mesh.LAST + 6].y
		low = minf(low, hem)
		high = maxf(high, hem)
		if hem < 40.0 and not lifted:
			crests += 1
			lifted = true
		elif hem > 51.0:
			lifted = false
		held = held and pinned == mesh.points.slice(0, mesh.COLS)
		for point in mesh.points:
			cloth_clear = cloth_clear and point.is_finite() and point.y + kid.ink.motion.belt.y < 224
		var bends := _arm_bends()
		min_bend = min_bend.min(bends)
		max_bend = max_bend.max(bends)
		var glove: Vector2 = kid.ink.motion.to_global(kid.ink.motion.glove)
		glove_error = maxf(glove_error, kid.hands.global_position.distance_to(glove))
		var anchor: Vector2 = kid.explorer.to_global(kid.ink.mask_point())
		mask_error = maxf(mask_error, kid.mask_light.global_position.distance_to(anchor))
	var expected := fposmod(phase + (kid.position.x - x) / 166.92, 1.0)
	_check(absf(kid.stride - expected) < 0.001, "Distance-based stride")
	_check(held and cloth_clear, "Waist stays pinned and cloth stays above the ground")
	_check(crests in [5, 6] and high - low > 20.0,
			"Gown lifts with each leg (%d rises per second, %.1f atlas pixels)" % [crests, high - low])
	_check(mask_error < 0.1, "Running mask alignment")
	_check(glove_error < 0.1, "Item socket follows the running glove")
	_check(min_bend.x > 60 and min_bend.y > 60 and max_bend.x > 95 and max_bend.y > 95
			and min_bend.x < 80 and min_bend.y < 80, "Running elbows pump through both halves of the stride")
	Input.action_release(&"move_right")
	Input.action_press(&"move_left")
	x = kid.position.x
	await _ticks(1)
	_check(kid.position.x < x and kid.velocity.x < -479 and kid.ink.global_transform.x.x < 0, "One-tick reversal")
	Input.action_release(&"move_left")
	x = kid.position.x
	await _ticks(ceili(0.075 * hz))
	_check(is_zero_approx(kid.velocity.x) and x - kid.position.x <= 18.1, "Brake in %.2f units" % (x - kid.position.x))
	Input.action_press(&"move_right")
	Input.action_press(&"r03_walk")
	await _ticks(1)
	_check(kid.ink.clip == &"walk" and kid.velocity.x > 0, "Walk cancels braking")
	await _ticks(1)
	_check(absf(kid.velocity.x - 52.644) < 0.1, "Walk speed")
	low = INF
	high = -INF
	for i in hz:
		await _ticks(1)
		var hem: float = mesh.points[mesh.LAST + 6].y
		low = minf(low, hem)
		high = maxf(high, hem)
	_check(high - low > 9.0 and high - low < 24.0, "Walking produces a smaller lift (%.1f)" % (high - low))
	Input.action_release(&"move_right")
	Input.action_release(&"r03_walk")
	await _ticks(5)
	var tap := await _jump(0.033)
	_check(absf(tap - 80.25) < 0.5 and kid.ink.clip == &"soft", "Tap %.2f, soft landing" % tap)
	_check(absf(flight - 0.35) <= 1.1 / hz, "Tap air time %.3f s" % flight)
	var early := await _jump(0.15)
	var full := await _jump(0.9)
	_check(absf(flight - 0.55) <= 1.1 / hz and absf(crest - 0.275) <= 1.0 / hz,
			"Hold crest %.3f s, air time %.3f s" % [crest, flight])
	_check(tap < early and early < full and absf(full - 172.27) < 0.5 and kid.ink.clip == &"heavy",
			"Early release %.2f, hold %.2f, heavy landing" % [early, full])
	Input.action_press(&"move_left")
	await _ticks(1)
	_check(kid.velocity.x < 0 and kid.ink.clip != &"heavy", "Cancel landing recovery")
	Input.action_press(&"jump")
	await _ticks(hz / 4)
	Input.action_release(&"move_left")
	Input.action_press(&"move_right")
	await _ticks(1)
	_check(kid.velocity.x > 479 and kid.ink.global_transform.x.x > 0 and not kid.is_on_floor(), "Air reversal")
	Input.action_release(&"move_right")
	await _ticks(hz)
	_check(kid.is_on_floor(), "Held jump does not auto-repeat")
	Input.action_release(&"jump")
	await _ticks(2)
	Input.action_press(&"jump")
	await _ticks(roundi(0.045 * hz))
	Input.action_release(&"jump")
	await _ticks(roundi(0.28 * hz))
	_check(not kid.is_on_floor() and kid.velocity.y > 0, "Still airborne at buffer input")
	Input.action_press(&"jump")
	await _ticks(roundi(0.04 * hz))
	Input.action_release(&"jump")
	await _ticks(roundi(0.17 * hz))
	_check(not kid.is_on_floor() and kid.ink.clip == &"hop", "Buffer a tap before touchdown")
	await _ticks(hz)
	_check(not kid.ink.motion.visible and mesh.points == mesh._rest, "Gown settles at rest")
	_check(clips.size() == 10, "All ten clips played")

	# Run into the west cliff, then jump against it. The front of the coat
	# and the glove must stay on the playable side, including on reversal.
	kid.position = Vector2(620, 640)
	Input.action_press(&"move_left")
	var nearest := INF
	var max_step := 0.0
	var previous: float = kid.position.x
	for i in 2 * hz:
		if i == hz:
			Input.action_press(&"jump")
		await _ticks(1)
		var width: Vector2 = kid.ink.clearance(false)
		nearest = minf(nearest, kid.ink.global_position.x - width.y)
		if kid.ink.clip == &"air":
			var body = kid.ink.motion
			nearest = minf(nearest, body.to_global(body.head * body.MASK_TIP).x)
		if i > 0:
			max_step = maxf(max_step, absf(kid.ink.global_position.x - previous))
		previous = kid.ink.global_position.x
	Input.action_release(&"jump")
	Input.action_release(&"move_left")
	_check(nearest >= 420.0 and absf(kid.position.x - 450) < 0.2 and kid.is_on_floor(),
			"West cliff clearance and one-way drop (leftmost %.2f)" % nearest)
	_check(max_step < 12.0, "Smooth wall stop and recovery (largest step %.2f)" % max_step)
	kid.position = Vector2(2530, 640)
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await _ticks(hz)
	_check(kid.position.x < 2721 and kid.is_on_floor() and kid.position.y > 639, "Hungry toad cannot skip the puzzle")
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await _ticks(hz / 3)
	kid.position = Vector2(2210, 548)
	await _ticks(5)
	Input.action_press(&"move_left")
	for i in hz:
		await _ticks(1)
		if not kid.is_on_floor():
			break
	await _ticks(roundi(hz * 0.04))
	Input.action_press(&"jump")
	await _ticks(2)
	_check(kid.velocity.y < -500, "Ledge grace off the raised root")
	Input.action_release(&"move_left")
	Input.action_release(&"jump")
	await _ticks(hz)
	# Full drop with no grace left, followed by a recovery from out of bounds.
	kid.position = Vector2(2270, 548)
	await _ticks(5)
	Input.action_press(&"move_right")
	for i in hz:
		await _ticks(1)
		if not kid.is_on_floor():
			break
	await _ticks(roundi(hz * 0.12))
	Input.action_press(&"jump")
	await _ticks(2)
	_check(kid.velocity.y > 0 and not kid.is_on_floor(), "No jump after ledge grace")
	Input.action_release(&"move_right")
	Input.action_release(&"jump")
	await _ticks(hz)
	# Match the reference's running jump onto a higher landing.
	root.get_node("Backpack").add(load("res://items/leaf.tres"))
	kid.position = Vector2(1870, 640)
	await _ticks(5)
	Input.action_press(&"move_right")
	await _ticks(roundi(0.2 * hz))
	Input.action_press(&"jump")
	var elapsed := 0
	var air := 0
	var max_tuck := 0.0
	var max_hand_step := 0.0
	for i in hz:
		var last_hand: Vector2 = kid.ink.hand_point()
		await _ticks(1)
		if air > 0:
			max_hand_step = maxf(max_hand_step, last_hand.distance_to(kid.ink.hand_point()))
		elapsed += 1
		max_tuck = maxf(max_tuck, absf(kid.ink.position.x))
		if not kid.is_on_floor():
			air += 1
		elif air > 0:
			break
	_check(max_hand_step < 28.0, "Glove recovers smoothly over the shelf (largest step %.2f)" % max_hand_step)
	_check(max_tuck < 1.0, "Carried leaf clears the lip without pulling the body back (%.2f)" % max_tuck)
	var landing := float(air + 1) / hz
	_check(absf(kid.position.y - 548) < 0.2 and absf(landing - 0.46) < 0.025
			and elapsed - air - 1 == roundi(hz / 30.0), "Push to raised landing %.3f s" % landing)
	await _ticks(roundi(hz * 0.075))
	_check(kid.ink.clip == &"run" and kid.velocity.x > 479, "Run straight out of landing")
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await _ticks(hz / 2)
	var safe: Vector2 = kid.position
	kid.position.y = kid.fall_limit_y + 10
	await _ticks(5)
	_check(kid.is_on_floor() and kid.position.distance_to(safe) < 0.2, "Restore last safe ground")
	print("R03 / V2 at ", hz, " Hz ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
