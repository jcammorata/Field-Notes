extends Control
## The floating stick for touch screens. It waits, faint, in the lower left.
## A thumb landing anywhere in this area brings the stick under it, and the
## stick follows the thumb from there. Pushing sideways holds move_left or
## move_right like a key, harder the further the push, so a small push walks
## slowly. On a computer, mouse clicks count as touches.

## How far the knob can move from the middle, in pixels.
@export var reach := 80.0
## Pushes shorter than this part of the reach don't move the kid.
@export_range(0.0, 1.0) var dead_zone := 0.15
## The slowest walk, as a part of full speed, just past the dead zone.
@export_range(0.0, 1.0) var slowest := 0.3
## Pushes past this part of the reach walk at full speed.
@export_range(0.0, 1.0) var full_speed_at := 0.7
## How see-through the stick is while no thumb is on it.
@export_range(0.0, 1.0) var resting_alpha := 0.5

@onready var _stick: Node2D = $Stick
@onready var _knob: Node2D = $Stick/Knob

var _finger := -1           # the touch on the stick, or -1 when there's none
var _moving := false        # whether the push is past the dead zone
var _rest := Vector2.ZERO   # where the stick waits, as placed in the editor


func _ready() -> void:
	_rest = _stick.position
	_stick.modulate.a = resting_alpha


func _gui_input(event: InputEvent) -> void:
	# Godot sends a finger's touches here once it lands in this area, even
	# after it slides out, with positions in this area's own coordinates.
	var touch := event as InputEventScreenTouch
	var drag := event as InputEventScreenDrag
	if touch and touch.pressed and _finger == -1:
		_finger = touch.index
		_stick.position = touch.position
		_stick.modulate.a = 1.0
		accept_event()
	elif touch and not touch.pressed and touch.index == _finger:
		_let_go()
		accept_event()
	elif drag and drag.index == _finger:
		_follow(drag.position)
		accept_event()


func _notification(what: int) -> void:
	# Let go if the app loses focus, or the stick is hidden or removed while
	# a thumb is on it, so the kid never keeps walking on their own.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE \
			or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		_let_go()


func _follow(point: Vector2) -> void:
	var push := point - _stick.position
	if push.length() > reach:
		# A thumb sliding past the edge pulls the stick along behind it.
		push = push.limit_length(reach)
		_stick.position = point - push
	_knob.position = push
	_walk(push.x / reach)


## Holds move_left or move_right, more strongly the further the push.
func _walk(push: float) -> void:
	var amount := absf(push)
	# Start past the dead zone, but stop only well inside it, so a trembling
	# thumb at the edge doesn't flicker between walking and standing.
	var strength := 0.0
	if amount >= dead_zone * (0.6 if _moving else 1.0):
		strength = lerpf(slowest, 1.0, clampf((amount - dead_zone) / (full_speed_at - dead_zone), 0.0, 1.0))
	_moving = strength > 0.0
	_hold(&"move_right", strength if push > 0.0 else 0.0)
	_hold(&"move_left", strength if push < 0.0 else 0.0)


func _hold(action: StringName, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	elif Input.is_action_pressed(action):
		Input.action_release(action)


func _let_go() -> void:
	if _finger == -1:
		return
	_finger = -1
	_walk(0.0)
	_stick.position = _rest
	_knob.position = Vector2.ZERO
	_stick.modulate.a = resting_alpha
