extends Sprite2D
## Each atlas is rendered from R03 in the same tracking camera.
## Invariant pivot at the ground below the armature. Facing mirrors the whole figure.
const Motion := preload("motion.gd")
const SHEETS := {
	&"idle": [preload("poses/idle.png"), 6, 6, 36],
	&"walk": [preload("poses/walk.png"), 6, 4, 24],
	&"start": [preload("poses/start.png"), 4, 1, 4],
	&"run": [preload("poses/run.png"), 5, 4, 20],
	&"stop": [preload("poses/stop.png"), 4, 3, 11],
	&"takeoff": [preload("poses/takeoff.png"), 4, 1, 4],
	&"hop": [preload("poses/hop.png"), 7, 3, 21],
	&"air": [preload("poses/air.png"), 6, 6, 33],
	&"soft": [preload("poses/soft.png"), 4, 2, 7],
	&"heavy": [preload("poses/heavy.png"), 5, 4, 19],
}
# Glove centers in the 212 x 240 atlas cells. Each key is (frame, x, y).
# Between keys the glove follows the arc of the arm. The pack uses its brass stud.
const HAND := {
	&"idle": [[0, 109, 168]],
	&"walk": [[0, 78, 168], [4, 84, 169], [7, 107, 168], [9, 125, 164], [10, 130, 162],
		[12, 138, 160], [15, 133, 164], [19, 108, 168], [22, 86, 170], [23, 82, 169]],
	&"start": [[0, 109, 168], [1, 89, 168], [2, 76, 171], [3, 67, 161]],
	&"stop": [[0, 65, 156], [2, 71, 166], [4, 107, 171], [6, 126, 162], [10, 109, 168]],
	&"takeoff": [[0, 65, 156], [1, 71, 161], [2, 72, 170], [3, 132, 158]],
	&"air": [[0, 154, 91], [6, 150, 81], [9, 154, 85], [14, 165, 100],
		[18, 163, 101], [21, 158, 116], [26, 154, 130], [32, 141, 156]],
	&"hop": [[0, 154, 91], [4, 150, 81], [9, 165, 100], [13, 158, 116], [17, 151, 139], [20, 141, 156]],
	&"heavy": [[0, 141, 156], [2, 139, 193], [5, 126, 220], [8, 131, 205],
		[11, 138, 177], [14, 125, 166], [18, 109, 168]],
	&"soft": [[0, 141, 156], [2, 122, 182], [3, 99, 175], [6, 65, 156]],
}
const PACK := {
	&"idle": [[0, 70, 111]],
	&"walk": [[0, 69, 112], [7, 69, 109], [13, 72, 113], [20, 70, 109], [23, 69, 111]],
	&"start": [[0, 70, 111], [3, 85, 110]],
	&"run": [[0, 81, 109], [3, 86, 114], [7, 83, 100], [10, 79, 102],
		[13, 83, 112], [17, 83, 101], [19, 81, 105]],
	&"stop": [[0, 81, 109], [3, 71, 123], [5, 66, 120], [8, 72, 111], [10, 70, 111]],
	&"takeoff": [[0, 81, 109], [2, 86, 114], [3, 78, 107]],
	&"air": [[0, 72, 106], [7, 67, 112], [15, 73, 110], [26, 69, 106], [32, 73, 106]],
	&"hop": [[0, 72, 106], [4, 67, 112], [9, 73, 110], [16, 69, 106], [20, 73, 106]],
	&"heavy": [[0, 73, 106], [5, 82, 121], [11, 76, 115], [18, 70, 111]],
	&"soft": [[0, 73, 106], [2, 82, 112], [6, 81, 109]],
}
# Mask centers in each sheet. Short key runs follow the head through deep
# compressions, so the emission never sticks to a world position or to the hood.
const MASK := {
	&"idle": [[0, 125, 46], [5, 124, 45], [10, 116, 44], [16, 116, 44], [23, 123, 46], [35, 125, 46]],
	&"walk": [[0, 126, 48], [7, 126, 45], [13, 128, 48], [19, 126, 45], [23, 126, 47]],
	&"start": [[0, 122, 46], [1, 140, 58], [2, 158, 77], [3, 156, 73]],
	&"run": [[0, 153, 69], [2, 162, 81], [5, 156, 69], [8, 154, 58], [10, 159, 67],
		[12, 164, 78], [15, 157, 67], [18, 151, 59], [19, 153, 64]],
	&"stop": [[0, 153, 69], [2, 137, 68], [4, 105, 54], [6, 112, 49], [8, 126, 47], [10, 122, 46]],
	&"takeoff": [[0, 153, 69], [2, 154, 79], [3, 137, 53]],
	&"hop": [[0, 116, 34], [4, 106, 36], [8, 126, 48], [12, 129, 49], [16, 125, 48], [20, 135, 52]],
	&"air": [[0, 116, 34], [6, 106, 36], [8, 107, 37], [14, 129, 49], [20, 129, 49],
		[24, 126, 48], [28, 127, 47], [32, 135, 52]],
	&"soft": [[0, 135, 52], [2, 155, 79], [4, 150, 62], [6, 153, 69]],
	&"heavy": [[0, 135, 52], [2, 150, 82], [4, 162, 105], [6, 162, 105], [9, 152, 84],
		[12, 136, 59], [16, 120, 44], [18, 122, 46]],
}
const CELL := Vector2(212, 240)
var clip: StringName = &""
var _jumping := false
@onready var emission: ColorRect = $MaskEmission
@onready var motion: Motion = $Motion


func _landmark(keys: Array) -> Vector2:
	var before: Array = keys[0]
	var point := Vector2(before[1], before[2])
	for i in range(1, keys.size()):
		var after: Array = keys[i]
		var next := Vector2(after[1], after[2])
		if frame <= after[0]:
			point = point.lerp(next, inverse_lerp(before[0], after[0], frame))
			break
		before = after
		point = next
	return point


func _socket(keys: Array) -> Vector2:
	return transform * (_landmark(keys) + offset - CELL * 0.5)


func mask_point() -> Vector2:
	if _jumping:
		return transform * (motion.head * Motion.MASK_CENTER - CELL * 0.5)
	return _socket(MASK[clip])


func _sync_emission() -> void:
	var center := _landmark(MASK[clip])
	if _jumping:
		center = Motion.MASK_CENTER
	emission.pivot_offset = emission.size * 0.5
	emission.rotation = motion.head.get_rotation() if _jumping else 0.0
	emission.position = (motion.head * center if _jumping else center) + offset - (CELL + emission.size) * 0.5
	emission.material.set_shader_parameter(&"mask_center", center)
	emission.material.set_shader_parameter(&"poses", SHEETS[&"start"][0] if _jumping else texture)
	emission.material.set_shader_parameter(&"cell_origin", Vector2.ZERO if _jumping else Vector2(frame_coords) * CELL)
	emission.show()


func jump_pose(progress: float, short: bool, arm_phase: float) -> void:
	pose(&"hop" if short else &"air", roundi(progress * (10 if short else 16)), true)
	motion.jump(progress, arm_phase)
	_sync_emission()


func flow(dt: float, speed: Vector2, facing: float) -> void:
	if motion.visible:
		motion.advance(dt, speed, facing)
	elif clip != &"takeoff":
		reset_flow()


func reset_flow() -> void:
	motion.cloth.reset()


func hand_point() -> Vector2:
	if motion.visible:
		return transform * (motion.glove - CELL * 0.5)
	return _socket(HAND[clip])


func pack_point() -> Vector2:
	if _jumping:
		return transform * (motion.torso * Vector2(70, 111) - CELL * 0.5)
	return _socket(PACK[clip])


# Back and front silhouette widths in world units, including the moving hem.
func clearance(carrying: bool) -> Vector2:
	var front := 49.0
	match clip:
		&"run", &"start", &"heavy": front = 62.0
		&"takeoff", &"soft", &"stop": front = 56.0
		&"air", &"hop": front = 51.0
	if carrying:
		front = maxf(front, hand_point().x - position.x + 16.0)
	var back := 55.0 if clip in [&"run", &"start", &"takeoff", &"stop", &"soft"] else 51.0
	if motion.visible:
		var edge := motion.cloth.points[motion.cloth.LAST]
		back = maxf(back, -edge.x * scale.x)
	if _jumping:
		# In a tucked jump the upper edge of the mask leads the silhouette.
		front = maxf(front, ((motion.head * Motion.MASK_TIP).x - CELL.x * 0.5) * scale.x)
	if _jumping or clip == &"run":
		front = maxf(front, (maxf(motion.glove.x, motion.far_glove.x) - 96.0) * scale.x)
		back = maxf(back, (116.0 - motion.glove.x) * scale.x)
		if carrying:
			back = maxf(back, position.x - hand_point().x + 16.0)
	return Vector2(back, front)


func pose(name_id: StringName, number: int, jumping := false) -> void:
	offset = Vector2.ZERO
	rotation = 0.0
	var sheet: Array = SHEETS[name_id]
	if clip != name_id:
		clip = name_id
		frame = 0
		texture = sheet[0]
		hframes = sheet[1]
		vframes = sheet[2]
	frame = clampi(number, 0, sheet[3] - 1)
	_jumping = jumping
	motion.visible = jumping or clip == &"run" or clip == &"walk"
	self_modulate.a = 0.0 if motion.visible else 1.0
	if jumping:
		return
	if clip == &"run":
		motion.stride(false)
	elif clip == &"walk":
		motion.stride(true, _landmark(HAND[clip]))
	_sync_emission()


# V2 actions still use the original AnimationPlayer's timing. Match the glove
# touching down or reaching forward to HeldItem.GRAB_TIME and Player.SLAP_HIT.
func action(animation: StringName, seconds: float) -> void:
	match animation:
		&"pick_up":
			var index := remap(seconds, 0.0, 0.25, 0.0, 5.0) if seconds < 0.25 else remap(seconds, 0.25, 0.6, 5.0, 18.0)
			pose(&"heavy", roundi(index))
		&"offer", &"slap":
			var reach := 0.2 if animation == &"slap" else 0.25
			var amount := minf(seconds / reach, 1.0)
			if animation == &"slap" and seconds > reach:
				amount = maxf(0.0, 1.0 - (seconds - reach) / 0.3)
			pose(&"air", roundi(32.0 - 11.0 * amount))
			# Plant the boots while borrowing the airborne reach.
			offset = Vector2(28.0 if animation == &"slap" else 0.0, 12.0) * amount
			_sync_emission()
		&"stow":
			pose(&"stop", roundi(10.0 - 3.0 * sin(PI * seconds / 0.6)))
		&"offer_accepted", &"offer_rejected":
			var amount := minf(seconds / 0.2, 1.0)
			pose(&"air", roundi(21.0 + 11.0 * amount))
			offset.y = 12.0 * (1.0 - amount)
			_sync_emission()
		_:
			pose(&"idle", 0)
