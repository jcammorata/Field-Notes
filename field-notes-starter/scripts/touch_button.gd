extends Control
## A round on-screen button for touch screens. While a finger is on it, its
## input action is held down just like a key, so the rest of the game doesn't
## need to know about touch. On a computer, mouse clicks count as touches.

## The input action to hold, such as jump or use.
@export var action: StringName = &"jump"
## Room around the picture that still counts as a press, in pixels, so a
## small finger landing near the edge still presses it.
@export var extra_reach := 24.0

var _finger := -1   # the touch holding the button, or -1 when there's none


func _ready() -> void:
	pivot_offset = size / 2.0   # so the pressed look shrinks toward the middle


func _has_point(point: Vector2) -> bool:
	# Round, with extra room around the picture for small fingers.
	return point.distance_to(size / 2.0) <= size.x / 2.0 + extra_reach


func _gui_input(event: InputEvent) -> void:
	# Godot sends a finger's touches here once it lands on the button.
	var touch := event as InputEventScreenTouch
	if touch == null:
		return
	if touch.pressed and _finger == -1:
		_finger = touch.index
		Input.action_press(action)
		scale = Vector2(0.9, 0.9)
		modulate = Color(1.3, 1.3, 1.3)
		accept_event()
	elif not touch.pressed and touch.index == _finger:
		_let_go()
		accept_event()


func _notification(what: int) -> void:
	# Let go if the app loses focus, or the button is hidden or removed
	# mid-press, so the action never stays stuck down.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE \
			or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		_let_go()


func _let_go() -> void:
	if _finger == -1:
		return
	_finger = -1
	Input.action_release(action)
	scale = Vector2.ONE
	modulate = Color.WHITE
