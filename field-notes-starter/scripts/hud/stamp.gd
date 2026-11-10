extends Control
## The stamp that lands on screen when the kid tests an idea: orange
## "Confirmed" or blue "Ruled out", beside the item that was tried. After a
## moment it flies into the journal button, so kids see where results go.

@export var confirmed_color := Color(0.95, 0.58, 0.22)
@export var ruled_out_color := Color(0.42, 0.66, 0.95)
## The journal button the stamp flies into.
@export var journal_button: JournalButton

@onready var _ink: Control = $Row/Ink
@onready var _label: Label = $Row/Ink/Label
@onready var _icon: TextureRect = $Row/Icon
@onready var _home: Vector2 = position

var _tween: Tween


func _ready() -> void:
	hide()
	Journal.stamped.connect(_on_stamped)


func _on_stamped(entry: JournalEntry) -> void:
	_icon.texture = entry.item.icon
	_label.text = "Confirmed" if entry.confirmed else "Ruled out"
	_ink.modulate = confirmed_color if entry.confirmed else ruled_out_color
	if _tween:
		_tween.kill()
	position = _home
	pivot_offset = size / 2.0
	scale = Vector2(1.7, 1.7)
	modulate.a = 0.0
	show()
	# Slam down, hold, then fly into the journal button.
	var target := journal_button.get_global_rect().get_center() - size / 2.0
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(self, "modulate:a", 1.0, 0.08)
	_tween.tween_interval(1.2)
	_tween.tween_property(self, "global_position", target, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.parallel().tween_property(self, "scale", Vector2(0.15, 0.15), 0.4).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_arrive)


func _arrive() -> void:
	hide()
	position = _home
	journal_button.receive_stamp()
