class_name GuessCard
extends Button
## Something the kid has found, on a creature's page under one of its
## questions, such as "What does it eat?". Tapping it marks it as the kid's
## guess with a pencil circle; tapping again takes the guess back. Once it's
## been tested, its stamp lands on it: orange "Confirmed", or blue "Ruled out"
## with the picture crossed out. The guess circle stays either way, so the
## page shows what the kid predicted and what happened. Once the question is
## answered, the untested cards close (close_guessing).

@export var confirmed_color := Color(0.85, 0.45, 0.1)
@export var ruled_out_color := Color(0.2, 0.42, 0.75)
## The guess circle's color.
@export var pencil := Color(0.13, 0.1, 0.08, 0.85)
## Where the picture sits on the card, in px.
@export var picture := Rect2(24.0, 10.0, 72.0, 72.0)

var item: ItemData
var guessed := false
var result: JournalEntry   # what testing it showed, or null while it's untested

@onready var _stamp: Label = $Stamp


## Shows an item, whether it's the kid's guess, and its result if it's been tested.
func show_item(new_item: ItemData, is_guessed: bool, tested: JournalEntry) -> void:
	item = new_item
	guessed = is_guessed
	result = tested
	tooltip_text = item.display_name
	_stamp.visible = result != null
	if result:
		_stamp.text = "Confirmed" if result.confirmed else "Ruled out"
		_stamp.modulate = confirmed_color if result.confirmed else ruled_out_color
	queue_redraw()


## Once the question is answered, the cards that weren't tested close: they
## fade and can't be tapped, but a guess circled on one stays to see.
func close_guessing(closed: bool) -> void:
	disabled = closed
	modulate.a = 0.4 if closed else 1.0
	mouse_default_cursor_shape = Control.CURSOR_ARROW if closed else Control.CURSOR_POINTING_HAND


## A little bounce when the kid marks or unmarks it.
func pop() -> void:
	pivot_offset = size / 2.0
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.06)
	tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	if item == null:
		return
	if item.icon:
		draw_texture_rect(item.icon, picture, false)
	var middle := picture.get_center()
	if guessed:
		# A quick pencil circle, a little tilted, its ends overlapping like a hand-drawn one.
		var radius := picture.size.x * 0.62
		draw_set_transform(middle, -0.15, Vector2(1.0, 0.86))
		draw_arc(Vector2.ZERO, radius, deg_to_rad(-40.0), deg_to_rad(335.0), 48, pencil, 4.0, true)
		draw_set_transform(Vector2.ZERO)
	if result and not result.confirmed:
		var reach := picture.size * 0.5
		draw_line(middle - reach, middle + reach, ruled_out_color, 5.0, true)
