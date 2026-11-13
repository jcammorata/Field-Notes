extends Control
## The hand bubble, between Use and Jump: it shows what's in the kid's hand,
## or a stitched empty ring. The front pocket's three things peek over its
## top (Peeks), so kids can see what's quick to grab. Tap the bubble to put
## the thing in hand away, or tap a peek to hold that thing. Swipe up from
## it, or hold it, and the peeks grow into the fan above it: slide to one and
## let go to hold it, while the world keeps going. After a hold the fan stays
## open for a tap, and with an empty hand a tap opens it too. Like the other
## touch buttons it presses the keyboard's actions: stow (Q), and pocket_1 to
## pocket_3 (1 to 3). The peeks and the fan's pockets sit where they're
## placed in the editor; the fan's grow out of the peeks when it opens.

## How far a finger moves up before it counts as a swipe, in pixels.
@export var swipe_distance := 28.0
## How long a finger rests on the bubble before the fan opens, in seconds.
@export var hold_time := 0.35
## Room around the bubble and each pocket that still counts as on it, in
## pixels, for small fingers.
@export var extra_reach := 18.0

@onready var _hand: Control = $Hand
@onready var _peek_row: Control = $Peeks
@onready var _peeks: Array[PackPocket] = [$Peeks/Peek1, $Peeks/Peek2, $Peeks/Peek3]
@onready var _fan: Control = $Fan
@onready var _pockets: Array[PackPocket] = [$Fan/Pocket1, $Fan/Pocket2, $Fan/Pocket3]

var _rest: Array[Vector2] = []   # where each pocket sits in the open fan
var _finger := -1       # the touch on the bubble, or -1
var _press_peek := -1   # the peek that touch landed on, or -1
var _start := Vector2.ZERO
var _down_for := 0.0    # how long that finger has been down, in seconds
var _open := false
var _by_hold := false   # the fan opened because the finger rested
var _stays := false     # the fan is open, waiting for a tap
var _over := -1         # the pocket under the finger, or -1


func _ready() -> void:
	for pocket in _pockets:
		_rest.append(pocket.position)
	_fan.hide()


func _has_point(point: Vector2) -> bool:
	# Round, and the peeks and the open fan's pockets count too, so a finger
	# sliding or tapping there still talks to the bubble.
	return _on_bubble(point) or _peek_at(point) >= 0 or (_open and _pocket_at(point) >= 0)


func _gui_input(event: InputEvent) -> void:
	# Godot sends a finger's touches here once it lands on the bubble, even
	# when it slides off onto the fan.
	var touch := event as InputEventScreenTouch
	if touch:
		if touch.pressed and _finger == -1:
			_press(touch)
		elif not touch.pressed and touch.index == _finger:
			_lift(touch.position)
		accept_event()
		return
	var drag := event as InputEventScreenDrag
	if drag and drag.index == _finger:
		_slide(drag.position)
		accept_event()


func _input(event: InputEvent) -> void:
	# While the fan waits for a tap, a tap anywhere else closes it.
	var touch := event as InputEventScreenTouch
	if _stays and touch and touch.pressed:
		var local := (make_input_local(touch) as InputEventScreenTouch).position
		if not _has_point(local):
			_close()


func _process(delta: float) -> void:
	if _finger != -1 and not _open:
		_down_for += delta
		if _down_for >= hold_time:
			_by_hold = true
			_open_fan()


func _press(touch: InputEventScreenTouch) -> void:
	if _stays:   # a tap while the fan waits: hold what's tapped, then close
		_choose(_pocket_at(touch.position))
		_close()
		return
	_finger = touch.index
	_start = touch.position
	_down_for = 0.0
	_press_peek = _peek_at(touch.position)
	_pressed_look(true)


func _slide(at: Vector2) -> void:
	if not _open and _start.y - at.y >= swipe_distance:
		_open_fan()
	if _open:
		_hover(_pocket_at(at))


func _lift(at: Vector2) -> void:
	_finger = -1
	_pressed_look(false)
	if not _open:   # a tap
		if _press_peek >= 0:
			_choose(_press_peek)   # on a peek: hold what's there (an empty one does nothing)
		elif Backpack.in_hand:
			_tap(&"stow")
		else:
			_open_fan()   # an empty hand: show what's in the front pocket
			_stays = true
		return
	var pocket := _pocket_at(at)
	if pocket >= 0:
		_choose(pocket)
		_close()
	elif _by_hold and _on_bubble(at):
		_stays = true   # it opened by resting there: wait for a tap
		_hover(-1)
	else:
		_close()


## Holds what's in a front pocket (0 to 2), if there's anything.
func _choose(pocket: int) -> void:
	if pocket >= 0 and Backpack.pockets[pocket]:
		_tap(StringName("pocket_%d" % (pocket + 1)))


## Presses an action and lets it go, as a key would.
func _tap(action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var release := InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)


func _open_fan() -> void:
	if _open:
		return
	_open = true
	_over = -1
	_peek_row.hide()
	_fan.show()
	for i in _pockets.size():
		# Each pocket grows out of its peek: it starts at the peek's spot and size.
		var pocket := _pockets[i]
		var peek := _peeks[i]
		var peek_middle := _peek_row.position + peek.position + peek.size / 2.0
		pocket.position = peek_middle - _fan.position - pocket.size / 2.0
		pocket.scale = Vector2.ONE * (peek.size.x / pocket.size.x)
		var tween := pocket.create_tween()
		tween.tween_interval(0.04 * i)
		tween.tween_property(pocket, "position", _rest[i], 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(pocket, "scale", Vector2.ONE, 0.16)


func _close() -> void:
	_open = false
	_by_hold = false
	_stays = false
	_hover(-1)
	_fan.hide()
	_peek_row.show()


## Makes the pocket under the finger bigger (only if it has something in it).
func _hover(pocket: int) -> void:
	if pocket >= 0 and Backpack.pockets[pocket] == null:
		pocket = -1
	if pocket == _over:
		return
	_over = pocket
	for i in _pockets.size():
		_pockets[i].scale = Vector2(1.15, 1.15) if i == pocket else Vector2.ONE


## Which pocket of the open fan a point (in the bubble's space) is on, or -1.
func _pocket_at(at: Vector2) -> int:
	for i in _pockets.size():
		var middle := _fan.position + _rest[i] + _pockets[i].size / 2.0
		if at.distance_to(middle) <= _pockets[i].size.x / 2.0 + extra_reach:
			return i
	return -1


## Which peek a point (in the bubble's space) is on, or -1. Only while the
## fan is shut, since the fan's pockets take their place.
func _peek_at(at: Vector2) -> int:
	if _open:
		return -1
	for i in _peeks.size():
		var middle := _peek_row.position + _peeks[i].position + _peeks[i].size / 2.0
		if at.distance_to(middle) <= _peeks[i].size.x / 2.0 + 8.0:
			return i
	return -1


func _on_bubble(at: Vector2) -> bool:
	return at.distance_to(size / 2.0) <= size.x / 2.0 + extra_reach


func _pressed_look(down: bool) -> void:
	_hand.scale = Vector2(0.92, 0.92) if down else Vector2.ONE
	_hand.modulate = Color(1.3, 1.3, 1.3) if down else Color.WHITE


func _notification(what: int) -> void:
	# Let go if the app loses focus, or the bubble is hidden or removed
	# mid-press, so nothing stays half open.
	if not is_node_ready():
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE \
			or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		_finger = -1
		_pressed_look(false)
		_close()
