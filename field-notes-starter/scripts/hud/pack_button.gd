class_name PackButton
extends Button
## The backpack button, top left: tap it (or press B) to open the pack. Its
## dots show how full the pack is. It bounces when a new kind of thing takes
## a pocket, and wiggles when a find doesn't fit, with no words: opening the
## pack is how to make room.

## The open pack this button shows.
@export var screen: PackScreen
## Room around the round button that still counts as a press, in pixels, so
## a small finger landing near its edge still presses it on a phone.
@export var extra_reach := 14.0

var _used := 0   # pockets in use, to notice one filling


func _ready() -> void:
	pressed.connect(screen.open)
	Backpack.changed.connect(_on_changed)
	Backpack.no_room.connect(_on_no_room)
	_used = Backpack.used()


func _on_changed() -> void:
	var used := Backpack.used()
	if used > _used:
		_bounce()
	_used = used


## A new kind of thing took a pocket.
func _bounce() -> void:
	pivot_offset = size / 2.0
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.25, 1.25), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A find didn't fit: a quick shake.
func _on_no_room(_item: ItemData) -> void:
	pivot_offset = size / 2.0
	var tween := create_tween()
	for angle: float in [0.22, -0.2, 0.14, -0.08, 0.0]:
		tween.tween_property(self, "rotation", angle, 0.07)


func _has_point(point: Vector2) -> bool:
	# Round, with extra room around it for small fingers.
	return point.distance_to(size / 2.0) <= size.x / 2.0 + extra_reach
