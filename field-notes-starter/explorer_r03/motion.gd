extends Node2D
## R03 cutouts and joint animation in the original 212 x 240 cell space.
## Draw from the far limbs to the near glove so the knee can lift the skirt
## and the glove (including a held item) can cross in front of the belt.
const Gown := preload("gown.gd")
const START := preload("poses/start.png")
const RUN := preload("poses/run.png")
const OUTLINE := Color("#221925")
const BODY_PIVOT := Vector2(106, 132)
const NECK := Vector2(106, 73)
const MASK_CENTER := Vector2(122, 46)
const MASK_TIP := Vector2(139, 19)
const SHOULDER := Vector2(97, 102)
const ELBOW := Vector2(100, 123)
const GLOVE := Vector2(109, 168)
const UPPER_LENGTH := 32.0
const FOREARM_LENGTH := 41.0
# Reference at 20.30 and 21.45 seconds. Phases are relative to vertical
# velocity, so a cut jump, a toad launch and an early collision stay in sync.
# Pitch forward from the belt over the leading knee, then open up for contact.
# Keep the leading knee below the belt, with the boot trailing the knee.
# Phase, belt Y, torso angle, near knee XY, ankle XY, toe angle,
# far knee XY, ankle XY, toe angle.
const LEAP := [
	[0.00, 141, 33,  26, 30,   4, 62, 33,  -8, 33, -36, 55, 60],
	[0.20, 130, 28,  20, 32,   7, 68, 44,  -6, 34, -24, 63, 65],
	[0.47, 124, 25,   5, 37, -13, 72, 56,  27, 27,   9, 60, 48],
	[0.78, 122, 31,   6, 36, -10, 74, 58,  36, 18,  20, 52, 42],
	[1.00, 122, 35,   8, 38,  -6, 78, 54,  38, 15,  24, 50, 42],
	[1.17, 123, 36,   9, 38,  -3, 78, 51,  37, 16,  24, 52, 41],
	[1.36, 124, 35,   9, 39,   0, 79, 49,  35, 19,  23, 55, 39],
	[1.54, 125, 32,  10, 39,   1, 79, 43,  33, 22,  22, 59, 30],
	[1.70, 127, 26,  11, 39,   4, 79, 33,  30, 25,  20, 63, 25],
	[1.84, 130, 19,  13, 37,   7, 78, 20,  25, 29,  16, 67, 18],
	[2.00, 134, 11,  20, 34,  14, 75,  5,   7, 37, -12, 70, 30],
]
# Let the wrists trail the shoulders as the arms open. The hands rise
# behind the pack just after the apex, then swing down to meet the landing.
# Phase, near swing/bend, far swing/bend in degrees from vertical and straight.
const ARM_SWEEP := [
	[0.00,  47,  40,   1,  46],
	[0.20,  51,  32,  19,  44],
	[0.47,  54,  24,  39,  34],
	[0.78,  60,  21,  49,  30],
	[1.00,  68,  18,  59,  24],
	[1.17,  79,  17,  70,  20],
	[1.36,  88,  18,  79,  19],
	[1.54,  80,  23,  71,  24],
	[1.70,  58,  31,  39,  36],
	[1.84,  28,  46,  10,  48],
	[2.00,   0,  58,  -7,  53],
]
# The planted boot and the passing boot in each half-stride of R03.
# Ankle X, Y, pitch, knee X and Y relative to the moving hip for each.
const SPRINT := [
	[129,210, 0, 25,30, 61,186,64, -8,35],
	[114,210, 0, 22,30, 68,181,63,  3,30],
	[100,210, 3, 14,31, 78,178,60, 17,23],
	[ 88,209,17,  5,33, 91,178,50, 29,15],
	[ 78,205,27, -1,34,110,180,35, 36,10],
	[ 69,203,39, -9,33,126,188,16, 39, 9],
	[ 61,198,48,-15,32,137,194, 4, 40,12],
	[ 57,195,60,-19,32,144,200, 0, 39,17],
	[ 56,191,68,-19,33,147,202,-5, 36,23],
	[ 57,187,68,-14,34,141,207,-3, 32,27],
]
const STEP := [
	[124,210, 0, 16,35, 89,207,13, -4,34],
	[120,210, 0, 14,35, 86,205,19, -3,34],
	[117,210, 0, 12,35, 82,204,22, -2,33],
	[114,210, 0, 10,35, 81,202,26,  2,31],
	[110,210, 0,  8,35, 86,201,24,  8,28],
	[106,210, 0,  6,35, 93,201,21, 13,26],
	[102,210, 0,  4,35,102,201,18, 19,24],
	[ 98,210, 0,  2,35,111,201,12, 22,23],
	[ 95,210, 0,  0,35,118,202, 4, 24,24],
	[ 91,210, 0, -2,35,125,204,-6, 24,26],
	[ 87,210, 1, -4,35,130,206,-8, 22,29],
	[ 85,209, 6, -5,35,131,208,-4, 20,32],
]
const BELT_Y := [143,147,150,149,146,142,140,138,139,142, 145,149,152,150,147,143,139,137,137,140]
var cloth := Gown.new()
var belt := Vector2.ZERO
var torso := Transform2D.IDENTITY
var head := Transform2D.IDENTITY
var knee := Vector2.ZERO
var ankle := Vector2.ZERO
var far_knee := Vector2.ZERO
var far_ankle := Vector2.ZERO
var glove := Vector2.ZERO
var far_glove := Vector2.ZERO
var shoulder := Vector2.ZERO
var far_shoulder := Vector2.ZERO
var elbow := Vector2.ZERO
var far_elbow := Vector2.ZERO
var _toe := 0.0
var _far_toe := 0.0
var _flying := false
var _walking := false
@onready var sprite: Sprite2D = get_parent()


func _sample(keys: Array, phase: float) -> PackedFloat32Array:
	var key := 1
	while key < keys.size() - 1 and phase > keys[key][0]:
		key += 1
	var a: Array = keys[key - 1]
	var b: Array = keys[key]
	var t := inverse_lerp(a[0], b[0], phase)
	var pose := PackedFloat32Array()
	for i in a.size():
		pose.append(lerpf(a[i], b[i], t))
	return pose


func jump(phase: float, arm_phase: float) -> void:
	_flying = true
	_walking = false
	var pose := _sample(LEAP, phase)
	var arms := _sample(ARM_SWEEP, arm_phase)
	belt = Vector2(106, pose[1])
	var lean := deg_to_rad(pose[2])
	torso = Transform2D(lean, belt).translated_local(-BODY_PIVOT)
	# Counter-rotate at the collar to keep the mask looking toward the landing.
	head = Transform2D(lean * 0.4, torso * NECK).translated_local(-NECK)
	shoulder = torso * SHOULDER
	far_shoulder = torso * Vector2(119, 101)
	_pose_arms(Vector2(arms[1], arms[2]), Vector2(arms[3], arms[4]))
	knee = Vector2(pose[3], pose[4])
	ankle = Vector2(pose[5], pose[6])
	_toe = pose[7]
	far_knee = Vector2(pose[8], pose[9])
	far_ankle = Vector2(pose[10], pose[11])
	_far_toe = pose[12]


func _pose_arms(near_angles: Vector2, far_angles: Vector2) -> void:
	elbow = shoulder + Vector2.DOWN.rotated(deg_to_rad(near_angles.x)) * UPPER_LENGTH
	far_elbow = far_shoulder + Vector2.DOWN.rotated(deg_to_rad(far_angles.x)) * UPPER_LENGTH
	glove = elbow + Vector2.DOWN.rotated(deg_to_rad(near_angles.x - near_angles.y)) * FOREARM_LENGTH
	far_glove = far_elbow + Vector2.DOWN.rotated(deg_to_rad(far_angles.x - far_angles.y)) * FOREARM_LENGTH


func _pump(phase: float) -> Vector2:
	# Open slightly on the backswing and fold the hand toward the chest
	# on the forward drive. The wrist trails the change of direction.
	return Vector2(39.0 + 55.0 * cos(phase), 86.0 - 16.0 * cos(phase) - 8.0 * sin(phase))


func stride(walk: bool, hand := Vector2.ZERO) -> void:
	_flying = false
	_walking = walk
	var f := sprite.frame
	var steps := STEP if walk else SPRINT
	var i := f % steps.size()
	var pair: Array = steps[i]
	var front := 0 if f < steps.size() else 5
	var rear := 5 - front
	belt = Vector2(106, 134 + 2 * cos(TAU * f / 12.0) if walk else BELT_Y[f])
	knee = Vector2(pair[front + 3], pair[front + 4])
	ankle = Vector2(pair[front], pair[front + 1]) - belt
	_toe = pair[front + 2]
	far_knee = Vector2(pair[rear + 3], pair[rear + 4])
	far_ankle = Vector2(pair[rear], pair[rear + 1]) - belt
	_far_toe = pair[rear + 2]
	if walk:
		glove = hand
	else:
		# Counter-swing against the planted foot on the same R03 stride.
		var phase := TAU * (f - 1.0) / (2 * SPRINT.size())
		shoulder = belt + Vector2(6.0 - 3.0 * cos(phase), -33)
		far_shoulder = belt + Vector2(21.0 + 3.0 * cos(phase), -36)
		_pose_arms(_pump(phase), _pump(phase + PI))


func advance(delta: float, speed: Vector2, facing: float) -> void:
	var leading := knee if knee.x > far_knee.x else far_knee
	var trailing := ankle if ankle.x < far_ankle.x else far_ankle
	cloth.simulate(delta, speed, facing, leading, trailing, _walking, _flying)
	queue_redraw()


func _draw() -> void:
	if not _walking:
		_arm(far_shoulder, far_elbow, far_glove, true)
	else:
		# The rear hand passes behind the raised thigh.
		var reach := 1.0 - smoothstep(69.0, 112.0, glove.x)
		var hand := Vector2(125 + 30 * reach, belt.y + 31 - reach * 6)
		_bracer(Vector2(125, belt.y - 12), hand, Color(0.77, 0.74, 0.8))
	_leg(far_knee, far_ankle, _far_toe, true)
	_leg(knee, ankle, _toe, false)
	draw_set_transform(belt)
	if _flying:
		# The back of the jacket rises with the shoulders. Continue the tunic
		# under the belt where it overlaps the pinned top of the gown.
		draw_colored_polygon([torso * Vector2(86, 126) - belt,
				torso * Vector2(110, 126) - belt, Vector2(4, 5), Vector2(-21, 5)],
				Color("#272439"))
	cloth.draw(get_canvas_item())
	if _flying:
		_upper_body()
	else:
		_runner()
	if _walking:
		_bracer(Vector2(98, 120).lerp(glove, 0.23), glove)
	else:
		_arm(shoulder, elbow, glove, false)


func _leg(joint: Vector2, foot: Vector2, pitch: float, far: bool) -> void:
	draw_set_transform(belt)
	var tint := Color(0.72, 0.74, 0.80) if far else Color.WHITE
	var hip := Vector2(5 if far else -5, 3)
	var cuff := foot.lerp(joint, 0.22)
	var fabric := Color("#323049") * tint
	# Rounded breeches, tapered greave and the R03 leather boot.
	draw_line(hip, joint, OUTLINE, 31, true)
	draw_circle(joint, 16, OUTLINE, true, -1, true)
	draw_line(joint, cuff, OUTLINE, 21, true)
	draw_circle(cuff, 10.5, OUTLINE, true, -1, true)
	draw_line(cuff, foot, OUTLINE, 16, true)
	draw_line(cuff, foot, Color("#78423a") * tint, 10, true)
	draw_line(joint, cuff, fabric, 16, true)
	draw_circle(cuff, 8, fabric, true, -1, true)
	draw_line(hip, joint, fabric, 25, true)
	draw_circle(joint, 13, fabric, true, -1, true)
	draw_line(joint + Vector2(6, -5), joint.lerp(cuff, 0.8) + Vector2(4, 0), Color("#484760") * tint, 3, true)
	var across := (foot - joint).normalized().orthogonal() * 7.5
	draw_line(cuff - across, cuff + across, Color("#46465a") * tint, 3, true)
	var angle := deg_to_rad(pitch)
	var sole := Vector2(20.0 if angle > 0.0 else -6.0, 13.0).rotated(angle)
	foot.y = minf(foot.y, 224.0 - belt.y - sole.y)
	draw_set_transform(belt + foot, angle)
	draw_texture_rect_region(RUN, Rect2(-10, -3, 36, 18), Rect2(424 + 134, 240 + 197, 36, 18), tint)


func _upper_body() -> void:
	draw_set_transform_matrix(torso)
	draw_circle(NECK, 12, Color("#2e2331"), true, -1, true)
	_cut(START, [Vector2(42, 80), Vector2(89, NECK.y), Vector2(116, NECK.y),
			Vector2(160, 89), Vector2(160, 133), Vector2(42, 133)])
	# Continue the satchel, strap and pouch below the moving shoulder.
	_cut(START, [Vector2(46, 130), Vector2(85, 130), Vector2(81, 149), Vector2(46, 149)])
	_cut(START, [Vector2(119, 117), Vector2(142, 117), Vector2(137, 141), Vector2(124, 140)])
	draw_line(Vector2(94, 118), Vector2(108, 118), Color("#242137"), 10, true)
	draw_line(Vector2(90, 126), Vector2(117, 126), Color("#693637"), 11, true)
	draw_line(Vector2(80, 139), Vector2(124, 113), Color("#46242a"), 6, true)
	draw_line(Vector2(80, 139), Vector2(124, 113), Color("#9f4d38"), 3, true)
	draw_set_transform_matrix(head)
	var hood := Rect2(0, 0, 160, NECK.y)
	draw_texture_rect_region(START, hood, hood)


func _arm(origin: Vector2, joint: Vector2, hand: Vector2, far: bool) -> void:
	var tint := Color(0.72, 0.71, 0.76) if far else Color.WHITE
	var angle := Vector2.DOWN.angle_to(joint - origin)
	draw_set_transform_matrix(Transform2D(angle, origin).translated_local(-SHOULDER))
	var end := SHOULDER + Vector2.DOWN * UPPER_LENGTH
	draw_line(SHOULDER, end, OUTLINE, 24, true)
	draw_line(SHOULDER, end, Color("#242238") * tint, 18, true)
	draw_circle(end, 11.5, OUTLINE, true, -1, true)
	if not far:
		_cut(START, [Vector2(79, 106), Vector2(80, 93), Vector2(91, 79), Vector2(103, 80),
				Vector2(115, 88), Vector2(119, 104), Vector2(114, 115), Vector2(108, 110),
				Vector2(99, 102), Vector2(91, 102), Vector2(83, 111)], tint)
	_bracer(joint, hand, tint)


func _bracer(joint: Vector2, hand: Vector2, tint := Color.WHITE) -> void:
	# Stretch only along the painted bracer so its glove lands on the socket.
	var axis := hand - joint
	var source := GLOVE - ELBOW
	var size := Vector2(axis.length() / source.length(), 1.0)
	var basis := Transform2D(axis.angle(), size, 0.0, joint).rotated_local(-source.angle())
	draw_set_transform_matrix(basis.translated_local(-ELBOW))
	draw_circle(ELBOW, 10, Color("#35222a") * tint, true, -1, true)
	draw_circle(GLOVE, 8.5, OUTLINE, true, -1, true)
	_cut(START, [Vector2(90, 122), Vector2(108, 118), Vector2(117, 170), Vector2(114, 174),
			Vector2(102, 175), Vector2(98, 164)], tint)


func _runner() -> void:
	draw_set_transform(Vector2.ZERO)
	var cell := Vector2(sprite.frame_coords) * Vector2(212, 240)
	var y := belt.y
	var sheet := sprite.texture
	# The backswing uncovers the strap where the painted bracer used to be.
	# Borrow the clear lower pack from run frame 12, registered to the belt.
	var outline := PackedVector2Array([Vector2(36, 16), Vector2(189, 16),
			Vector2(189, y - 26), Vector2(138, y - 5), Vector2(136, y + 6),
			Vector2(126, y + 6), Vector2(124, y)])
	if _walking:
		outline.append_array([Vector2(86, y), Vector2(79, y + 13), Vector2(50, y + 13)])
	elif sprite.frame <= 4 or sprite.frame >= 18:
		outline.append_array([Vector2(106, y), Vector2(106, y - 29),
				Vector2(74, y - 32), Vector2(58, y - 22)])
		draw_set_transform(Vector2(0, y - BELT_Y[12]))
		_cut(RUN, [Vector2(65, 117), Vector2(108, 117), Vector2(108, 152),
				Vector2(84, 152), Vector2(76, 147), Vector2(65, 134)],
				Color.WHITE, Vector2(424, 480))
		draw_set_transform(Vector2.ZERO)
	else:
		outline.append_array([Vector2(84, y), Vector2(77, y + 1), Vector2(50, y - 10)])
	_cut(sheet, outline, Color.WHITE, cell)


func _cut(sheet: Texture2D, contour: PackedVector2Array, tint := Color.WHITE, cell := Vector2.ZERO) -> void:
	var uv := PackedVector2Array()
	for p in contour:
		uv.append((p + cell) / sheet.get_size())
	draw_colored_polygon(contour, tint, uv, sheet)
