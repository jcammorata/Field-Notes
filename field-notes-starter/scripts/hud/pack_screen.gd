class_name PackScreen
extends Control
## The open backpack, over the paused world: the kid's hand at the left, the
## main compartment's 8 pockets, and the front pocket's 3 on the flap (the
## hand bubble reaches those without opening the pack). Tap a thing to hold
## it: the pack closes and the kid reaches back for it. Drag a thing onto
## another pocket to move it there, or onto a full one to swap the two:
## that's how kids choose what rides in the front pocket. Tap the hand, or
## drag what's in it onto a pocket, to put it away. The backpack button, or B,
## opens it; the close button, a tap outside the pack, Esc or B close it.

@onready var _body: Control = $Body


func _ready() -> void:
	hide()
	for pocket: PackPocket in find_children("*", "PackPocket", true, false):
		pocket.tapped.connect(_on_tapped)
		pocket.dropped.connect(_on_dropped)
	($Body/Close as Button).pressed.connect(close)
	($Dim as Control).gui_input.connect(_on_dim_input)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pack"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"journal")):
		close()   # one book open at a time: J closes the pack too
		get_viewport().set_input_as_handled()


## Opens the pack, unless something else has the world paused (the journal,
## or a creature's name reveal).
func open() -> void:
	if visible or get_tree().paused:
		return
	show()
	get_tree().paused = true
	_body.pivot_offset = _body.size / 2.0
	_body.scale = Vector2(0.92, 0.92)
	create_tween().tween_property(_body, "scale", Vector2.ONE, 0.18) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false


func _on_tapped(index: int) -> void:
	close()   # first, so the kid can reach back for it in the running world
	if index < 0:
		Backpack.put_away()
	else:
		Backpack.hold(Backpack.pockets[index])


func _on_dropped(from: int, to: int) -> void:
	if from < 0:   # what's in hand, onto a pocket: it goes there, and the hand empties
		Backpack.move(Backpack.pocket_of(Backpack.in_hand), to)
		close()
		Backpack.put_away()
	elif to < 0:   # onto the hand: hold it
		close()
		Backpack.hold(Backpack.pockets[from])
	else:
		Backpack.move(from, to)


func _on_dim_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed:
		close()
