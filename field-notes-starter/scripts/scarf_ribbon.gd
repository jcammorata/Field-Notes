class_name ScarfRibbon
extends Polygon2D
## The loose end of the kid's scarf, flowing. A chain of points hangs from the
## knot at the kid's neck and moves with simple rope physics: gravity, the air
## the kid moves through (so it streams back while running and floats up
## while falling, but never flips over their head), a ripple that runs down
## it while moving, and a gentle sway while standing. The tail picture is laid
## along the chain as a smooth ribbon, its own middle line following the
## chain, and the chain keeps the picture's curve a little, so at rest the
## scarf hangs as drawn. It swings forward when the kid stops, then settles
## behind them, and whips around when they turn.
##
## The rope moves in fixed steps (120 a second), so it behaves the same at any
## frame rate. It goes on the ScarfTail picture, which starts as a plain
## picture skinned to the Torso bone: on start it reads where the knot is from
## that, then draws the ribbon itself.

## Where the ribbon's middle runs down the picture: (down, across) pairs in
## the picture's pixels, from the knot to the tip. Measured from the art.
@export var middle_line := PackedVector2Array([
	Vector2(20, 224), Vector2(60, 210), Vector2(100, 196), Vector2(200, 167), Vector2(300, 148),
	Vector2(400, 135), Vector2(500, 126), Vector2(600, 121), Vector2(700, 120), Vector2(760, 110), Vector2(805, 100)])
## How wide a band of the picture the ribbon carries, in the picture's pixels.
@export var band := 240.0
## How many points the chain has.
@export_range(4, 16) var points := 9
## How much longer than the picture the scarf is: 1 is as drawn.
@export var stretch := 1.0
## How many pieces the ribbon is drawn in between two points of the chain, so
## it bends in smooth curves rather than corners.
@export_range(1, 6) var smoothness := 3

@export_group("Motion")
## Pulls it down, in px per second squared.
@export var gravity := 1200.0
## How hard the air the kid moves through pushes it back.
@export var wind := 9.0
## The most the air can push, in px per second squared.
@export var most_wind := 3000.0
## How much the air of jumping and falling counts, next to running's, 0 to 1.
@export_range(0.0, 1.0) var lift := 0.4
## The most the air of falling can lift it, as a share of gravity: enough to
## float it up behind the kid, not to throw it over their head.
@export_range(0.0, 1.0) var most_lift := 0.3
## How much it's carried along with the kid, 0 to 1, rather than dragged by
## its knot. Higher softens the whip when the kid starts, stops, jumps or
## lands; 0 is a scarf that feels every jolt.
@export_range(0.0, 1.0) var carry := 0.5
## A light pull toward the kid's back, so it settles behind rather than in
## front, in px per second squared.
@export var trail := 260.0
## How quickly a swing dies down, per second.
@export var damping := 2.4
## The ripple running down it while the kid moves.
@export var ripple := 3.5
@export var ripple_speed := 12.0
## The sway while the kid stands still, in px per second squared.
@export var sway := 70.0
## How stiffly it keeps the picture's curve: each bend springs back toward
## the drawn one. Higher is stiffer cloth; 0 is a loose rope.
@export var stiffness := 6000.0
## How stiffly it leaves the knot the way the picture does.
@export var root_stiffness := 20000.0
## How far it can float up behind the kid, in degrees from hanging straight
## down: 90 is straight back. Past this it springs back, so it never flips
## over their head however they fly.
@export_range(0.0, 180.0) var most_behind := 100.0
## How far it can swing out in front of the kid, in degrees.
@export_range(0.0, 180.0) var most_in_front := 60.0

const STEP := 1.0 / 120.0   # one step of the rope, in seconds
const MOST_STEPS := 8       # after a long hitch it catches up only this far
const ROUNDS := 6           # passes per step that keep the chain's links their length
const LIMIT_STIFFNESS := 100000.0   # how hard a link past most_behind or most_in_front springs back

var _torso: Node2D
var _knot_in_torso := Vector2.ZERO   # where the knot is, in the Torso bone's space
var _first_in_torso := Vector2.DOWN  # the way the first link leaves the knot, in the Torso's space
var _turns: PackedFloat32Array       # how much each link turns from the one before, in the picture
var _link := 10.0                    # each link's length, in world px
var _texel := 1.0                    # this node's units per picture pixel
var _picture_left := 0.0             # the picture's left edge and top, in this node's units
var _picture_top := 0.0
var _p := PackedVector2Array()       # the chain, in world px
var _was := PackedVector2Array()     # where each point was a step ago
var _air := Vector2.ZERO             # the push of the air, eased
var _flutter := 0.0                  # how fast the kid moves, eased: drives the ripple
var _last_knot := Vector2.ZERO
var _was_mirrored := false
var _clock := 0.0                    # time not yet stepped
var _time := 0.0


func _ready() -> void:
	process_priority = 50   # after the animation has posed the bones
	var skeleton_path := skeleton
	_torso = get_node(skeleton_path).get_node(NodePath(String(get_bone_path(0)))) as Node2D
	# The picture as it was laid out: its corners in this node's units.
	var picture_width := uv[1].x - uv[0].x
	_texel = (polygon[1].x - polygon[0].x) / picture_width
	_picture_left = polygon[0].x
	_picture_top = polygon[0].y
	# Its middle line as drawn (the bones are at rest now), in world px and in
	# the Torso's own space, where its turns read the same whichever way the
	# kid faces.
	var torso := _torso.global_transform
	var torso_back := torso.affine_inverse()
	var line := PackedVector2Array()
	var in_torso := PackedVector2Array()
	for i in points:
		line.append(global_transform * _local_at(_down_at(i)))
		in_torso.append(torso_back * line[i])
	_knot_in_torso = in_torso[0]
	_first_in_torso = (in_torso[1] - in_torso[0]).normalized()
	_turns = PackedFloat32Array()
	_turns.append(0.0)
	var length := 0.0
	for i in range(1, points):
		length += line[i].distance_to(line[i - 1])
		if i >= 2:
			_turns.append((in_torso[i - 1] - in_torso[i - 2]).angle_to(in_torso[i] - in_torso[i - 1]))
		else:
			_turns.append(0.0)
	_link = length * stretch / (points - 1)
	_p = line
	_was = line.duplicate()
	_last_knot = line[0]
	_was_mirrored = torso.determinant() < 0.0
	# From now on this draws the ribbon itself, not skinned to the bone.
	clear_bones()
	skeleton = NodePath()


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var torso := _torso.global_transform
	var knot := torso * _knot_in_torso
	var mirrored := torso.determinant() < 0.0
	if knot.distance_to(_last_knot) > 150.0:   # the kid was put somewhere new: the scarf comes along
		var shift := knot - _last_knot
		for i in points:
			_p[i] += shift
			_was[i] += shift
		_last_knot = knot
	# How fast the knot moved this frame. Turning around moves it too, but
	# that's not the kid moving through the air, so it doesn't count.
	var moving := Vector2.ZERO if mirrored != _was_mirrored else (knot - _last_knot) / delta
	_was_mirrored = mirrored
	# The air it moves through, eased so a sudden start or stop doesn't snap it.
	var push := -moving * wind * Vector2(1.0, lift)
	push.y = clampf(push.y, -gravity * most_lift, gravity * most_lift)
	_air = _air.lerp(push.limit_length(most_wind), 1.0 - exp(-10.0 * delta))
	_flutter = lerpf(_flutter, minf(moving.length(), 900.0), 1.0 - exp(-6.0 * delta))
	# Step the rope in even steps, the knot gliding from where it was to where it is.
	_clock += delta
	var steps := floori(_clock / STEP)
	_clock -= steps * STEP
	steps = mini(steps, MOST_STEPS)
	var from := _last_knot
	for s in steps:
		_step(from.lerp(knot, float(s + 1) / steps), torso, mirrored)
	_last_knot = knot
	_p[0] = knot
	_draw_ribbon()


## One step of the rope.
func _step(knot: Vector2, torso: Transform2D, mirrored: bool) -> void:
	_time += STEP
	# Part of the knot's move carries the whole scarf along, as is.
	var carried := (knot - _p[0]) * carry
	for i in range(1, points):
		_p[i] += carried
		_was[i] += carried
	var behind := torso.basis_xform(Vector2.LEFT).normalized() * trail   # the kid's back, whichever way they face
	var forces := PackedVector2Array()
	forces.resize(points)
	for i in range(1, points):
		var along := (_p[i] - _p[i - 1]).normalized()
		var reach := float(i) / (points - 1)
		var force := Vector2(0.0, gravity) + _air + behind
		# A ripple running down it while moving, and a slow breeze while still.
		force += Vector2(-along.y, along.x) * sin(_time * ripple_speed - i * 0.8) * ripple * _flutter * reach
		force.x += sin(_time * 1.7 + i * 0.5) * sway * reach
		forces[i] = force
	# Its stiffness. Each joint springs back toward the picture's bend, pushing
	# the points either side of it one way and the joint the other. Balanced
	# like that, the springs never add energy to a swing, so it settles.
	var flip := -1.0 if mirrored else 1.0
	for j in range(1, points - 1):
		var a := _p[j] - _p[j - 1]
		var b := _p[j + 1] - _p[j]
		var off := wrapf(a.angle_to(b) - _turns[j + 1] * flip, -PI, PI) * stiffness
		var turn_a := Vector2(-a.y, a.x) / maxf(a.length_squared(), 0.01)
		var turn_b := Vector2(-b.y, b.x) / maxf(b.length_squared(), 0.01)
		forces[j - 1] -= turn_a * off
		forces[j] += (turn_a + turn_b) * off
		forces[j + 1] -= turn_b * off
	# And the first link springs back toward the way the picture leaves the knot.
	var first := torso.basis_xform(_first_in_torso).normalized()
	var link_1 := _p[1] - _p[0]
	forces[1] -= Vector2(-link_1.y, link_1.x) / maxf(link_1.length_squared(), 0.01) * wrapf(first.angle_to(link_1), -PI, PI) * root_stiffness
	# It floats up behind the kid or swings out in front only so far: past
	# that, a link springs back (and pushes back on the one before it).
	var back := Vector2(1.0 if mirrored else -1.0, 0.0)
	var limit_behind := deg_to_rad(most_behind)
	var limit_in_front := deg_to_rad(most_in_front)
	for i in range(1, points):
		var link := _p[i] - _p[i - 1]
		var angle := atan2(link.dot(back), link.y)   # 0 hanging down, more behind, less in front
		var over := 0.0
		if angle > limit_behind:
			over = angle - limit_behind
		elif angle < -limit_in_front:
			over = angle + limit_in_front
		if over != 0.0:
			var push := (back * link.y - Vector2.DOWN * link.dot(back)) / maxf(link.length_squared(), 0.01) * over * LIMIT_STIFFNESS
			forces[i] -= push
			forces[i - 1] += push
	var keep := 1.0 - damping * STEP
	for i in range(1, points):
		var step := (_p[i] - _was[i]) * keep
		_was[i] = _p[i]
		_p[i] += step + forces[i] * STEP * STEP
	# Keep it hung from the knot, its links their length.
	for pass_number in ROUNDS:
		_p[0] = knot
		for i in range(1, points):
			var link := _p[i] - _p[i - 1]
			if link.length() < 0.001:
				continue
			var fix := link.normalized() * (link.length() - _link)
			if i == 1:
				_p[i] -= fix   # the knot holds
			else:
				_p[i - 1] += fix * 0.5
				_p[i] -= fix * 0.5


## Lays the picture along the chain: a smooth curve through its points, with
## a band of the picture each side of it.
func _draw_ribbon() -> void:
	var last := points - 1
	var middle := PackedVector2Array()
	var downs := PackedFloat32Array()
	for i in last:
		var before := to_local(_p[maxi(i - 1, 0)])
		var from := to_local(_p[i])
		var to := to_local(_p[i + 1])
		var after := to_local(_p[mini(i + 2, last)])
		for k in smoothness:
			var t := float(k) / smoothness
			middle.append(from.cubic_interpolate(to, before, after, t))
			downs.append(lerpf(_down_at(i), _down_at(i + 1), t))
	middle.append(to_local(_p[last]))
	downs.append(_down_at(last))
	var count := middle.size()
	var half := band * 0.5 * _texel
	var shape := PackedVector2Array()
	var mapping := PackedVector2Array()
	shape.resize(count * 2)
	mapping.resize(count * 2)
	for i in count:
		var ahead := middle[mini(i + 1, count - 1)] - middle[maxi(i - 1, 0)]
		var along := ahead.normalized() if ahead.length() > 0.001 else Vector2.DOWN
		var side := Vector2(-along.y, along.x)   # toward the picture's left
		var across := _across_at(downs[i])
		shape[i] = middle[i] + side * half
		shape[count + i] = middle[i] - side * half
		mapping[i] = Vector2(across - band * 0.5, downs[i])
		mapping[count + i] = Vector2(across + band * 0.5, downs[i])
	polygon = shape
	uv = mapping
	if polygons.size() != count - 1:   # the pieces only need setting up once
		var pieces := []
		for i in count - 1:
			pieces.append(PackedInt32Array([i, i + 1, count + i + 1, count + i]))
		polygons = pieces


## How far down the picture point i of the chain is, in picture pixels.
func _down_at(i: int) -> float:
	var top := middle_line[0].x
	var bottom := middle_line[middle_line.size() - 1].x
	return lerpf(top, bottom, float(i) / (points - 1))


## Where the ribbon's middle is across the picture at a height, in pixels.
func _across_at(down: float) -> float:
	for i in range(1, middle_line.size()):
		if down <= middle_line[i].x:
			var a := middle_line[i - 1]
			var b := middle_line[i]
			return lerpf(a.y, b.y, (down - a.x) / maxf(b.x - a.x, 0.001))
	return middle_line[middle_line.size() - 1].y


## A spot on the picture's middle line, in this node's units.
func _local_at(down: float) -> Vector2:
	return Vector2(_picture_left + _across_at(down) * _texel, _picture_top + down * _texel)
