class_name DiscoveryRow
extends Control
## The foot of a creature's page: what discovering it takes, and its seal.
## Three badges fill in as the kid does each step: a name for it, a picture
## of it, and its question answered (what it eats). Once all three are done,
## the empty spot at the end turns into a stamp that bobs and ripples,
## waiting to be pressed; pressing it slams the round "Discovered" seal onto
## the page. The kid decides when the page is done, so nothing interrupts a
## drawing. It draws itself.

## Sent when the kid presses the stamp, once every step is done.
signal stamp_pressed

const SPARKLE := preload("res://scenes/sparkle.tscn")

@export var ink := Color(0.13, 0.1, 0.08)
## A done step's badge: the orange of a "Confirmed" stamp.
@export var done := Color(0.85, 0.45, 0.1)
## The seal's ink, a deep rubber-stamp red.
@export var seal := Color(0.8, 0.24, 0.14)
@export var badge_radius := 25.0
@export var seal_radius := 48.0

const STEPS: Array[StringName] = [&"name", &"picture", &"facts"]
const LABELS := {&"name": "Name", &"picture": "Picture", &"facts": "Food"}
const SEAL_TILT := -0.22

var _steps := {}
var _ready_to_stamp := false
var _discovered := false
var _landing := 1.0    # 0 to 1 while the seal slams down
var _time := 0.0
var _press_frame := -1


func _process(delta: float) -> void:
	if _ready_to_stamp:
		_time += delta
		queue_redraw()


## Shows which steps are done, whether the stamp is waiting, or the seal.
func show_steps(steps: Dictionary, ready_to_stamp: bool, discovered: bool) -> void:
	_steps = steps
	_ready_to_stamp = ready_to_stamp and not discovered
	_discovered = discovered
	_landing = 1.0
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _ready_to_stamp else Control.CURSOR_ARROW
	queue_redraw()


## The seal slams down onto the page, with a burst of sparkles as it lands.
func slam() -> void:
	_ready_to_stamp = false
	_discovered = true
	mouse_default_cursor_shape = Control.CURSOR_ARROW
	var tween := create_tween()
	tween.tween_method(_land, 0.0, 1.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
	for offset: Vector2 in [Vector2(-30.0, -20.0), Vector2(30.0, 10.0)]:
		var burst := SPARKLE.instantiate() as Node2D
		add_child(burst)
		burst.position = seal_center() + offset


func _land(t: float) -> void:
	_landing = t
	queue_redraw()


## Where the seal goes: the end of the row.
func seal_center() -> Vector2:
	return Vector2(size.x - seal_radius - 14.0, size.y / 2.0)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var touch := event as InputEventScreenTouch
	var down := (click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) or (touch and touch.pressed)
	if not down or not _ready_to_stamp:
		return
	var at: Vector2 = click.position if click else touch.position
	if at.distance_to(seal_center()) > seal_radius + 12.0:
		return
	accept_event()
	if _press_frame != Engine.get_process_frames():
		_press_frame = Engine.get_process_frames()
		stamp_pressed.emit()


func _draw() -> void:
	var font := get_theme_default_font()
	for i in STEPS.size():
		var step := STEPS[i]
		var middle := Vector2(badge_radius + 10.0 + i * (badge_radius * 2.0 + 34.0), badge_radius + 8.0)
		var is_done: bool = _steps.get(step, false)
		if is_done:
			# draw_circle smooths its edge only when asked: its last arguments are filled, no outline width, antialiased.
			draw_circle(middle, badge_radius, done, true, -1.0, true)
			draw_arc(middle, badge_radius, 0.0, TAU, 40, ink, 2.5, true)
			_icon(step, middle, Color.WHITE)
			_check(middle + Vector2(badge_radius * 0.72, badge_radius * 0.72))
		else:
			_dashed_circle(middle, badge_radius, Color(ink, 0.4))
			_icon(step, middle, Color(ink, 0.4))
		var label: String = LABELS[step]
		draw_string(font, Vector2(middle.x - 50.0, middle.y + badge_radius + 22.0), label, HORIZONTAL_ALIGNMENT_CENTER,
				100.0, 17, Color(ink, 0.85 if is_done else 0.55))
	var spot := seal_center()
	if _discovered:
		_seal(spot)
	elif _ready_to_stamp:
		_stamp_button(spot)
	else:
		_dashed_circle(spot, seal_radius, Color(ink, 0.3))
		_star(spot, seal_radius * 0.34, Color(ink, 0.22))


## A step's little picture: a name written on a line, a framed picture, a bowl.
func _icon(step: StringName, middle: Vector2, color: Color) -> void:
	var r := badge_radius
	match step:
		&"name":
			var wave := PackedVector2Array()
			for k in 9:
				wave.append(middle + Vector2(-r * 0.55 + k * r * 0.14, -r * 0.08 + sin(k * 1.4) * r * 0.16))
			draw_polyline(wave, color, 2.5, true)
			draw_line(middle + Vector2(-r * 0.6, r * 0.28), middle + Vector2(r * 0.6, r * 0.28), color, 2.0)
		&"picture":
			var frame := Rect2(middle - Vector2(r * 0.58, r * 0.45), Vector2(r * 1.16, r * 0.9))
			draw_rect(frame, color, false, 2.5)
			draw_colored_polygon(PackedVector2Array([frame.position + Vector2(r * 0.1, r * 0.8), frame.position + Vector2(r * 0.45, r * 0.32),
					frame.position + Vector2(r * 0.75, r * 0.8)]), color)
			draw_circle(frame.position + Vector2(r * 0.86, r * 0.26), r * 0.12, color, true, -1.0, true)
		&"facts":
			var bowl := PackedVector2Array()
			for k in 13:
				var a := PI * k / 12.0
				bowl.append(middle + Vector2(cos(a) * r * 0.6, r * 0.02 + sin(a) * r * 0.42))
			draw_colored_polygon(bowl, color)
			draw_line(middle + Vector2(-r * 0.68, r * 0.02), middle + Vector2(r * 0.68, r * 0.02), color, 2.5)
			for side in [-1.0, 1.0]:   # steam
				var x: float = side * r * 0.2
				draw_polyline(PackedVector2Array([middle + Vector2(x, -r * 0.12), middle + Vector2(x + r * 0.08, -r * 0.3),
						middle + Vector2(x - r * 0.04, -r * 0.48)]), color, 2.0, true)


func _check(at: Vector2) -> void:
	draw_circle(at, 9.0, Color.WHITE, true, -1.0, true)
	draw_arc(at, 9.0, 0.0, TAU, 20, ink, 2.0, true)
	draw_polyline(PackedVector2Array([at + Vector2(-4.5, 0.0), at + Vector2(-1.0, 3.5), at + Vector2(4.5, -3.5)]), done, 2.5, true)


## The stamp, waiting to be pressed: it bobs and sends out a ring.
func _stamp_button(at: Vector2) -> void:
	var ripple := fmod(_time, 1.4) / 1.4
	draw_arc(at, seal_radius + 4.0 + ripple * 22.0, 0.0, TAU, 48, Color(seal, (1.0 - ripple) * 0.7), 4.0, true)
	var bob := sin(_time * 5.0) * 3.0
	var c := at + Vector2(0.0, bob)
	draw_circle(at + Vector2(0.0, 5.0), seal_radius * 0.86, Color(0.0, 0.0, 0.0, 0.18), true, -1.0, true)
	draw_circle(c, seal_radius * 0.86, seal, true, -1.0, true)
	draw_arc(c, seal_radius * 0.86, 0.0, TAU, 40, ink, 3.0, true)
	# A rubber stamp: a round knob on a handle, over its base.
	var s := seal_radius
	draw_circle(c + Vector2(0.0, -s * 0.38), s * 0.16, Color.WHITE, true, -1.0, true)
	draw_rect(Rect2(c + Vector2(-s * 0.08, -s * 0.26), Vector2(s * 0.16, s * 0.3)), Color.WHITE)
	draw_rect(Rect2(c + Vector2(-s * 0.36, s * 0.04), Vector2(s * 0.72, s * 0.18)), Color.WHITE)
	draw_rect(Rect2(c + Vector2(-s * 0.42, s * 0.24), Vector2(s * 0.84, s * 0.08)), Color.WHITE)


## The "Discovered" seal, landing: it starts big and see-through and slams down.
func _seal(at: Vector2) -> void:
	var grow := lerpf(2.2, 1.0, _landing)
	var fade := clampf(_landing * 1.4, 0.0, 1.0)
	draw_set_transform(at, SEAL_TILT, Vector2(grow, grow))
	var r := seal_radius + 10.0
	var col := Color(seal, 0.92 * fade)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 64, col, 5.0, true)
	draw_arc(Vector2.ZERO, r - 8.0, 0.0, TAU, 64, col, 2.0, true)
	draw_rect(Rect2(-r - 6.0, -13.0, (r + 6.0) * 2.0, 26.0), col)
	var font := get_theme_default_font()
	draw_string(font, Vector2(-r - 6.0, 6.0), "DISCOVERED", HORIZONTAL_ALIGNMENT_CENTER, (r + 6.0) * 2.0, 15, Color(1.0, 1.0, 1.0, fade))
	_star(Vector2(0.0, -r * 0.55), r * 0.16, col)
	_star(Vector2(0.0, r * 0.55), r * 0.16, col)
	draw_set_transform(Vector2.ZERO)


func _star(at: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array()
	for k in 10:
		var a := -PI / 2.0 + k * PI / 5.0
		points.append(at + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
	draw_colored_polygon(points, color)


func _dashed_circle(at: Vector2, r: float, color: Color) -> void:
	for k in 16:
		var a := k * TAU / 16.0
		draw_arc(at, r, a, a + TAU / 32.0, 4, color, 2.5, true)
