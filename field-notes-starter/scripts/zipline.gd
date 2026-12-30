class_name Zipline
extends Area2D
## The ancients' zipline: a line from a post on a high place down to a post by
## a doorway, and a carved handle that rides it. It starts snapped: frayed ends
## hang from both posts, and the handle hangs on a peg on the high post. Use
## there with something that mends it in hand (a rope) ties a new line across:
## the rope leaves the pack and stays, a repair. After that, Use there rides
## it: the kid grabs the handle and slides down to the low post, the line
## dipping under them and their body swinging, and lets go beside it. A
## zipline only runs downhill, so it never carries anyone up, and the handle
## stays at the bottom.
##
## It sits on physics layer 2, so the kid's Interactor finds it; its shape is
## where Use reaches it, by the high post. The posts and the handle are
## pictures; the line and its snapped ends are drawn by the game. The handle
## draws over the kid (Z Index 1), so their fist closes round its grip.

## Sent when a new line is tied across.
signal mended
## Sent when the kid has ridden it down and let go.
signal ridden

## What can mend it, such as items/rope.tres.
@export var mends: Array[ItemData] = []
## Seconds the ride takes, from the high post to the low one.
@export var ride_time := 3.4
## How far the line dips under the kid in the middle of the ride, in px.
@export var sag := 70.0
## How far it dips with nobody on it, in px.
@export var rest_sag := 12.0
## How much the kid swings under the handle as the ride speeds up and slows
## down, 0 to 1.
@export_range(0.0, 1.0) var swing := 0.5
## Where the ride starts and ends along the line, from 0 (the high post) to 1
## (the low post), so the kid hangs beside the posts rather than in them.
@export_range(0.0, 1.0) var ride_from := 0.03
@export_range(0.0, 1.0) var ride_to := 0.97

@export_group("Look")
## The rope's color. It's light, so it shows against the dark forest; the
## room's ambient light darkens it.
@export var rope_color := Color(0.9, 0.78, 0.56)
@export var rope_edge := Color(0.15, 0.1, 0.07)
@export var rope_width := 5.0
## How long the snapped ends hang, in px: from the high post, and the low one.
@export var high_end := 75.0
@export var low_end := 130.0

const SPARKLE := preload("res://scenes/sparkle.tscn")
const HANDLE_DROP := 38.0     # px from the line down to the middle of the handle's grip
const SWING_LENGTH := 110.0   # px from the hands to the middle of the kid, for the swing
const SWING_DAMPING := 2.2    # how quickly a swing dies down, per second

@onready var _high: Marker2D = $HighPost/Top
@onready var _low: Marker2D = $LowPost/Top
@onready var _peg: Marker2D = $HighPost/Peg
@onready var _knot: Sprite2D = $HighPost/Knot
@onready var _handle: Node2D = $Handle

## Whether a new line has been tied across.
var is_mended := false

var _busy := false
var _across := 1.0          # how far a new line has flown across while being tied, 0 to 1
var _taut := 0.0            # extra dip while a new line settles, in px
var _at := 0.0              # where the handle is along the line, 0 to 1
var _on_line := false       # the handle is on the line, not on its peg
var _rider: Player
var _grab := 1.0            # 0 to 1 while the kid is lifted onto the handle
var _stand := Vector2.ZERO  # where the kid stood when they grabbed it
var _angle := 0.0           # the kid's swing under the handle, in radians (clockwise on screen)
var _spin := 0.0            # how fast the swing turns, radians per second
var _last_grip := Vector2.INF
var _last_speed := Vector2.ZERO
var _tug := 0.0             # a snapped end swinging harder after a tug, fading
var _time := 0.0


func _ready() -> void:
	process_priority = 40   # after the kid's animation poses the bones, before the scarf follows them
	_handle.global_position = _peg.global_position
	_handle.rotation = 0.25


func _process(delta: float) -> void:
	_time += delta
	_tug = maxf(0.0, _tug - delta)
	if _on_line:
		_handle.global_position = _line_at(_at)
	if _rider:
		_carry(delta)
	queue_redraw()


## The kid pressed Use by the high post. Holding something that mends it,
## the kid ties a new line across; once it's mended, they ride it down.
## Otherwise they reach for the snapped end, and think about it.
func use(kid: Player) -> void:
	if _busy or _rider or not kid.is_on_floor():
		return
	if is_mended:
		if _on_line and _at <= ride_from + 0.001:   # the handle is up here
			await _ride(kid)
		return
	var item := Backpack.in_hand
	if mends.has(item):
		await _mend(kid, item)
	else:
		kid.start_action(&"offer", _high.global_position)
		_tug = 1.5
		kid.think(&"broken_line")
		await get_tree().create_timer(0.45, false).timeout
		kid.end_action()


## Ties a new line across with the item in hand: it arcs to the post, the
## line flies over the valley to the low post and pulls taut, and the handle
## goes on it.
func _mend(kid: Player, item: ItemData) -> void:
	_busy = true
	if not await kid.hands.put(item, _knot):
		_busy = false   # the kid's hand was busy
		return
	is_mended = true
	_knot.texture = item.icon
	_knot.show()
	_sparkle(_high.global_position)
	_across = 0.0
	var tween := create_tween()
	tween.tween_property(self, "_across", 1.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished
	_sparkle(_low.global_position)
	_taut = 50.0
	tween = create_tween()
	tween.tween_property(self, "_taut", 0.0, 0.8).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_handle, "global_position", _line_at(ride_from), 0.4).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(_handle, "rotation", 0.0, 0.4)
	await tween.finished
	_at = ride_from
	_on_line = true
	_busy = false
	kid.think(&"mended")
	mended.emit()


## The kid grabs the handle and rides it down to the low post.
func _ride(kid: Player) -> void:
	_busy = true
	await kid.walk_to(_line_at(ride_from).x)   # under the handle
	kid.hang(_low.global_position)
	_rider = kid
	_stand = kid.global_position
	_grab = 0.0
	_angle = 0.0
	_spin = 0.0
	_last_grip = Vector2.INF
	_last_speed = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(self, "_grab", 1.0, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "_at", ride_to, ride_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_rider = null
	kid.let_go()
	_busy = false
	ridden.emit()


## Holds the rider under the handle: their near hand on the grip, their body
## swinging like a pendulum as the handle speeds up and slows down.
func _carry(delta: float) -> void:
	var grip := _handle.global_position + Vector2(0.0, HANDLE_DROP)
	if delta > 0.0 and _last_grip != Vector2.INF:
		var speed := (grip - _last_grip) / delta
		var push := (speed.x - _last_speed.x) / delta   # how hard the handle speeds up, sideways
		_last_speed = speed
		# Gravity swings the body back under the hands; speeding up leaves it
		# behind, and slowing down swings it on ahead.
		var turn := (push * swing / SWING_LENGTH) * cos(_angle) - (_rider.gravity / SWING_LENGTH) * sin(_angle)
		_spin += turn * delta
		_spin -= _spin * SWING_DAMPING * delta
		_angle += _spin * delta
	_last_grip = grip
	_rider.facing.rotation = _angle * _grab
	var hanging := grip - (_rider.hand_position() - _rider.global_position)
	_rider.global_position = _stand.lerp(hanging, _grab)


## A point on the line, from 0 (the high post) to 1 (the low post), where the
## handle sits: the line dips most in the middle, more with someone on it.
func _line_at(t: float) -> Vector2:
	var dip := (sag if _rider else rest_sag) + _taut
	return _high.global_position.lerp(_low.global_position, t) + Vector2(0.0, dip * 4.0 * t * (1.0 - t))


func _draw() -> void:
	var top := to_local(_high.global_position)
	var bottom := to_local(_low.global_position)
	if not is_mended:
		_draw_snapped(top, high_end, 0.0)
		_draw_snapped(bottom, low_end, 1.3)
	elif _across < 1.0:
		# The new line flies over the valley in an arc, trailing slack.
		var end := top.lerp(bottom, _across) + Vector2(0.0, -sin(PI * _across) * 110.0)
		_draw_rope(_curve(top, end, 30.0))
		_draw_snapped(bottom, low_end, 1.3)
	elif _rider:
		# Weighed down, it runs straight to the handle and straight on.
		_draw_rope(PackedVector2Array([top, to_local(_line_at(_at)), bottom]))
	else:
		_draw_rope(_curve(top, bottom, rest_sag + _taut))


## A snapped end hanging from a post, frayed at the tip. It sways a little,
## and more after a tug.
func _draw_snapped(top: Vector2, length: float, phase: float) -> void:
	var sway := sin(_time * 1.3 + phase) * (0.05 + _tug * 0.2)
	var points := PackedVector2Array()
	for i in 9:
		var along := i / 8.0
		points.append(top + Vector2(along * along * 5.0, length * along).rotated(sway * (0.5 + along)))
	_draw_rope(points)
	var tip := points[points.size() - 1]
	for fray: float in [-5.0, 0.0, 5.0]:
		draw_line(tip, tip + Vector2(fray, 9.0).rotated(sway), rope_color, 2.0, true)


## The line from one point to another, dipping by `dip` px in the middle.
func _curve(from: Vector2, to: Vector2, dip: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 25:
		var along := i / 24.0
		points.append(from.lerp(to, along) + Vector2(0.0, dip * 4.0 * along * (1.0 - along)))
	return points


## Draws rope along points: a dark edge, then the rope over it.
func _draw_rope(points: PackedVector2Array) -> void:
	draw_polyline(points, rope_edge, rope_width + 2.5, true)
	draw_polyline(points, rope_color, rope_width, true)


func _sparkle(at: Vector2) -> void:
	var burst := SPARKLE.instantiate()
	get_parent().add_child(burst)
	burst.global_position = at
