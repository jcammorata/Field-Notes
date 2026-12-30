class_name LearnButton
extends Control
## The round "?" button that floats over a creature the kid hasn't figured
## out yet: tap it to learn about the creature, and its journal page opens.
## It pops in the first time it comes on screen, bobs, and sends out a ring
## now and then, like the ripple of a tap, until the kid has tapped it once.
## A tap presses it in with a burst of sparkles before the page opens.
##
## Once the creature has a page, three pips under the button light up, one
## for each step to discovering it (a name, a picture, what it eats). When
## all three are done the "?" turns into a "!" and ripples again: the page is
## ready to stamp "Discovered". The button pops away once it's stamped.
##
## The button draws itself (shadow, outline, ring, face and a shine); its
## Mark child is the "?". It stays the same size on screen however big the
## creature is, and the whole Control is the touch area, a little bigger than
## the button you see.

## Sent once the press has played, so the page opens after it.
signal pressed

const SPARKLE := preload("res://scenes/sparkle.tscn")

## How big the round button is across, in px.
@export var diameter := 76.0
@export var face := Color(0.953, 0.906, 0.812)
@export var ring := Color(0.91, 0.57, 0.23)
@export var outline := Color(0.13, 0.1, 0.08)
## Seconds between the rings it sends out while it's inviting a first tap.
@export var ripple_every := 1.8
## How far it bobs up and down, in px.
@export var bob := 7.0

const RIPPLE_TIME := 1.0    # seconds a ring takes to spread and fade
const RIPPLE_REACH := 34.0  # px a ring spreads past the button's edge

var _pop := 0.0          # its size now, 0 (not shown yet) to 1, for popping in and pressing
var _shown := false      # has popped in
var _inviting := true    # sends out rings until the first tap
var _ripple := -1.0      # 0 to 1 through a ring, or -1 between rings
var _until_ripple := 0.4
var _hover := false
var _pressing := false
var _time := 0.0
var _rest_y := 0.0
var _press_frame := -1   # a tap can arrive as a click and a touch; act once
var _steps := -1         # discovery steps done (0 to 3), or -1 before the creature has a page
var _ready_to_stamp := false

@onready var _mark: Label = $Mark


func _ready() -> void:
	_rest_y = position.y
	pivot_offset = size / 2.0
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	_apply_scale()


func _process(delta: float) -> void:
	_time += delta
	if not _shown and _on_screen():
		_shown = true
		var tween := create_tween()
		tween.tween_method(_set_pop, 0.0, 1.15, 0.22).set_ease(Tween.EASE_OUT)
		tween.tween_method(_set_pop, 1.15, 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	position.y = _rest_y + sin(_time * TAU / 1.6) * bob
	if _inviting and _shown:
		if _ripple >= 0.0:
			_ripple += delta / RIPPLE_TIME
			if _ripple >= 1.0:
				_ripple = -1.0
		else:
			_until_ripple -= delta
			if _until_ripple <= 0.0:
				_until_ripple = ripple_every
				_ripple = 0.0
		queue_redraw()
	_apply_scale()


## Shows how far the kid is with discovering the creature: steps done (0 to
## 3, or -1 for no pips yet), and whether its page is ready to stamp.
func show_progress(steps: int, ready_to_stamp: bool) -> void:
	if steps == _steps and ready_to_stamp == _ready_to_stamp:
		return
	_steps = steps
	if ready_to_stamp and not _ready_to_stamp:
		_inviting = true      # it calls the kid back to stamp the page
		_until_ripple = 0.2
	_ready_to_stamp = ready_to_stamp
	_mark.text = "!" if ready_to_stamp else "?"
	queue_redraw()


## Floats up by `by` px (in the creature's own size), over a moment, such as
## above the Bubble Toad's bubble once it's full.
func rise(by: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "_rest_y", _rest_y - by, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Pops away with a burst of sparkles, once the creature is discovered.
func dismiss() -> void:
	_inviting = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sparkle()
	var tween := create_tween()
	tween.tween_method(_set_pop, _pop, 1.2, 0.08)
	tween.tween_method(_set_pop, 1.2, 0.0, 0.18).set_ease(Tween.EASE_IN)
	tween.tween_callback(hide)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var touch := event as InputEventScreenTouch
	var down := (click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) or (touch and touch.pressed)
	if not down:
		return
	accept_event()
	if _pressing or _press_frame == Engine.get_process_frames():
		return
	_press_frame = Engine.get_process_frames()
	_press()


## Pressed in, a burst of sparkles, back out, and then the page opens.
func _press() -> void:
	_pressing = true
	_inviting = false
	_ripple = -1.0
	_sparkle()
	var tween := create_tween()
	tween.tween_method(_set_pop, _pop, 0.8, 0.06).set_ease(Tween.EASE_OUT)
	tween.tween_method(_set_pop, 0.8, 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tween.finished
	_pressing = false
	pressed.emit()


func _on_hover(on: bool) -> void:
	_hover = on
	queue_redraw()


func _set_pop(value: float) -> void:
	_pop = value
	_apply_scale()


## Its scale on the creature: popped in or pressed, and undoing the
## creature's own size, so it's the same size on screen for any creature.
func _apply_scale() -> void:
	var parent := get_parent() as CanvasItem
	var outer := parent.get_global_transform().get_scale().abs() if parent else Vector2.ONE
	scale = Vector2(_pop / maxf(outer.x, 0.001), _pop / maxf(outer.y, 0.001))


func _on_screen() -> bool:
	var middle := get_global_transform_with_canvas() * (size / 2.0)
	return get_viewport_rect().has_point(middle)


func _sparkle() -> void:
	var world := get_parent().get_parent() if get_parent() else null
	if world == null:
		return
	var burst := SPARKLE.instantiate() as Node2D
	world.add_child(burst)
	burst.global_position = get_global_transform() * (size / 2.0)


func _draw() -> void:
	var middle := size / 2.0
	var radius := diameter / 2.0
	if _ripple >= 0.0:
		var spread := radius + 4.0 + _ripple * RIPPLE_REACH
		var fade := Color(ring, (1.0 - _ripple) * 0.85)
		draw_arc(middle, spread, 0.0, TAU, 64, fade, lerpf(6.0, 2.0, _ripple), true)
	# draw_circle smooths its edge only when asked: its last arguments are filled, no outline width, antialiased.
	draw_circle(middle + Vector2(0.0, 6.0), radius, Color(0.0, 0.0, 0.0, 0.3), true, -1.0, true)   # shadow: it stands off the world
	draw_circle(middle, radius, outline, true, -1.0, true)
	draw_circle(middle, radius - 3.0, ring, true, -1.0, true)
	var lit := face.lightened(0.25) if _hover else face
	draw_circle(middle, radius - 10.0, lit, true, -1.0, true)
	draw_arc(middle, radius - 15.0, PI * 1.08, PI * 1.42, 12, Color(1.0, 1.0, 1.0, 0.75), 4.0, true)   # shine
	if _steps >= 0:   # a pip for each step to discovering the creature
		for i in 3:
			var pip := middle + Vector2((i - 1) * 20.0, radius + 15.0)
			draw_circle(pip, 7.0, outline, true, -1.0, true)
			draw_circle(pip, 5.0, ring if i < _steps else Color(face, 0.55), true, -1.0, true)
