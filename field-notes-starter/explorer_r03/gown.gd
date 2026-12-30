extends RefCounted
## A short, flared skirt. Points are simulated relative to the moving belt.
## Each panel can fold out of the screen, so seams limit extension only.
const COLS := 9
const ROWS := 5
const LAST := COLS * (ROWS - 1)
const FABRIC := preload("poses/hop.png")
# Pattern cut from the unobstructed panel in the first hop cell. The last
# row traces the hem around the boots. The top row sits under the belt.
const TOP := [Vector2(86, 124), Vector2(91, 124), Vector2(96, 124),
	Vector2(101, 124), Vector2(106, 124), Vector2(111, 124),
	Vector2(116, 124), Vector2(121, 124), Vector2(126, 124)]
const EDGE := [Vector2(49, 183), Vector2(61, 179), Vector2(74, 181),
	Vector2(87, 183), Vector2(103, 187), Vector2(118, 190),
	Vector2(134, 188), Vector2(146, 182), Vector2(155, 184)]
var points := PackedVector2Array()
var _previous := PackedVector2Array()
var _rest := PackedVector2Array()
var _uv := PackedVector2Array()
var _triangles := PackedInt32Array()
var _seams := PackedVector3Array()
var _velocity := Vector2.ZERO
var _facing := 1.0
var _initialized := false


func _init() -> void:
	for row in ROWS:
		var t := float(row) / (ROWS - 1)
		for col in COLS:
			var i := _rest.size()
			var uv: Vector2 = TOP[col].lerp(EDGE[col], t)
			# Give the back panel a concave cut at the hip.
			uv.x += (6.0 - col) * 0.65 * sin(t * PI)
			_uv.append(uv / FABRIC.get_size())
			_rest.append(uv - Vector2(106, 125))
			if row > 0:
				_seam(i - COLS, i)
				if col > 0:
					_seam(i - 1, i)
					_seam(i - COLS - 1, i)
					_seam(i - COLS, i - 1)
					_triangles.append_array(PackedInt32Array([
						i - COLS - 1, i - COLS, i, i - COLS - 1, i, i - 1]))
	reset()


func _seam(a: int, b: int) -> void:
	_seams.append(Vector3(a, b, _rest[a].distance_to(_rest[b]) * 1.13))


func reset() -> void:
	if not _initialized and not points.is_empty():
		return
	points = _rest.duplicate()
	_previous = points.duplicate()
	_initialized = false


func simulate(dt: float, speed: Vector2, facing: float, knee: Vector2,
		heel: Vector2, walking: bool, flying: bool) -> void:
	# Change of reference frame on a turn. Preserve the direction of travel
	# of the loose fabric while the belt and body reverse immediately.
	if _initialized and _facing != facing:
		for i in range(COLS, points.size()):
			_previous[i].x = 2.0 * points[i].x - _previous[i].x
	if not _initialized:
		_velocity = speed
		_initialized = true
	_facing = facing
	var acceleration := (speed - _velocity) / dt
	_velocity = speed
	# Forces in atlas pixels per second squared. Drag opposes the player,
	# and braking transfers the inertia of the moving belt to the fabric.
	var wind := speed.x * facing
	var force := Vector2(-5400.0 * wind - 48.0 * acceleration.x * facing,
			3800.0 - 1550.0 * speed.y - 12.0 * acceleration.y)
	var width := 0.78 if walking else 1.0
	var count := maxi(1, ceili(dt * 120.0))
	var h := dt / count
	for substep in count:
		_integrate(h, force, width)
		for pass_index in 3:
			_limit_stretch()
			_leg_contact(knee, heel, walking, flying)


func _integrate(h: float, force: Vector2, width: float) -> void:
	for i in range(COLS, points.size()):
		var t := float(i / COLS) / (ROWS - 1)
		var p := points[i]
		var travel := (p - _previous[i]) * exp(-17.0 * h)
		_previous[i] = p
		# Bias-cut fabric recovers its silhouette more strongly near the belt.
		var rest := _rest[i]
		rest.x *= lerpf(1.0, width, t)
		var bend := (rest - p) * (780.0 - 460.0 * t)
		points[i] = p + travel + (force * t * t + bend) * h * h


func _limit_stretch() -> void:
	for seam in _seams:
		var a := int(seam.x)
		var b := int(seam.y)
		var line := points[b] - points[a]
		var length := line.length()
		if length > seam.z:
			var excess := line * (1.0 - seam.z / length)
			if a >= COLS:
				points[a] += excess * 0.5
				excess *= 0.5
			points[b] -= excess


func _leg_contact(knee: Vector2, heel: Vector2, walking: bool, flying: bool) -> void:
	# Front cloth rides up over the advancing thigh. The back catches
	# the rising heel independently, then falls freely when it passes.
	var up := clampf(34.0 - knee.y, 0.0, 29.0)
	var kick := clampf(65.0 - heel.y, 0.0, 27.0)
	if walking:
		up *= 1.3
		kick = clampf(76.0 - heel.y, 0.0, 11.0)
	elif flying:
		kick = minf(kick, 15.0)
	else:
		up = minf(up * 1.26, 32.0)
	for col in COLS:
		var i := LAST + col
		var u := float(col) / (COLS - 1)
		var thigh := smoothstep(0.04, 0.74, u)
		var back := 1.0 - smoothstep(0.0, 0.53, u)
		var lift := maxf(up * thigh, kick * back)
		var edge := points[i]
		var limit := _rest[i].y - lift + 4.0 * (1.0 - smoothstep(0.0, 7.0, lift))
		if edge.y > limit:
			edge.y = limit
			_previous[i].y = minf(_previous[i].y, limit + 1.2)
		var spread := _rest[i].x * (0.78 if walking else 1.0)
		edge.x = maxf(edge.x, spread + (up * 0.52 - 4.0) * thigh - 22.0 * back - 6.0)
		# Keep embroidery facing out as the skirt folds into depth.
		edge.y = clampf(edge.y, 23.0, 71.0)
		points[i] = edge
	for i in range(COLS, points.size()):
		var p := points[i]
		if i % COLS > 0:
			p.x = maxf(p.x, points[i - 1].x + 3.0)
		if i < LAST:
			var t := float(i / COLS) / (ROWS - 1)
			p.y = lerpf(p.y, points[LAST + i % COLS].y * t, 0.42)
		points[i] = p


func draw(item: RID) -> void:
	RenderingServer.canvas_item_add_triangle_array(item, _triangles, points,
			PackedColorArray([Color.WHITE]), _uv, PackedInt32Array(),
			PackedFloat32Array(), FABRIC.get_rid())
