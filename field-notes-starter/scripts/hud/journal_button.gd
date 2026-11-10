class_name JournalButton
extends Button
## The journal button. Stamps fly into it and it bounces; a dot shows when
## there's something new, and it glows on and off while a hint is waiting.
## The very first stamp opens the journal by itself (unless the kid has
## already opened it), so kids learn where their results go.

## The journal page this button opens.
@export var page: JournalPage

@onready var _dot: CanvasItem = $Dot

var _glow: Tween


func _ready() -> void:
	_dot.hide()
	pressed.connect(_on_pressed)
	Journal.hint_unlocked.connect(_on_hint_unlocked)


## A stamp has landed in the journal.
func receive_stamp() -> void:
	_dot.show()
	pivot_offset = size / 2.0
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not page.opened_once:
		page.open()


func _on_hint_unlocked(_creature: String) -> void:
	_dot.show()
	if _glow:
		_glow.kill()
	_glow = create_tween().set_loops()
	_glow.tween_property(self, "modulate", Color(1.5, 1.3, 0.85), 0.5).set_trans(Tween.TRANS_SINE)
	_glow.tween_property(self, "modulate", Color.WHITE, 0.5).set_trans(Tween.TRANS_SINE)


func _on_pressed() -> void:
	page.open()


## The page opened: nothing is waiting any more.
func seen() -> void:
	_dot.hide()
	if _glow:
		_glow.kill()
		_glow = null
	modulate = Color.WHITE
