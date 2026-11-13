class_name CreatureTitle
extends VBoxContainer
## The words beside a creature's sign at the top of its journal page: its
## name, once it's discovered. Until then the space stays empty, because the
## name is the sign, which the kid can't read yet. When it's discovered the
## name writes itself in, letter by letter. A smaller line under it (Caption)
## can say what's happening.

@export var name_color := Color(0.36, 0.2, 0.09)
@export var name_size := 42

const SPARKLE := preload("res://scenes/sparkle.tscn")

@onready var _words: Label = $Words
@onready var _caption: Label = $Caption

var _bold: FontVariation


func _ready() -> void:
	_bold = FontVariation.new()
	_bold.variation_embolden = 0.8
	_caption.modulate.a = 0.0


## Nothing yet, before the creature is discovered.
func show_unread() -> void:
	_words.text = ""


## The creature's name, once it's discovered (written = false: blank until write_name()).
func show_name(title: String, written := true) -> void:
	_words.add_theme_font_override(&"font", _bold)
	_words.add_theme_font_size_override(&"font_size", name_size)
	_words.add_theme_color_override(&"font_color", name_color)
	_words.text = title
	_words.visible_ratio = 1.0 if written else 0.0
	_words.modulate.a = 1.0


## The kid can read the sign now: the name writes itself in.
func write_name(title: String, per_letter := 0.08) -> void:
	show_name(title, false)
	var write := create_tween()
	write.tween_property(_words, "visible_ratio", 1.0, maxf(0.3, title.length() * per_letter))
	await write.finished
	var burst := SPARKLE.instantiate() as Node2D
	add_child(burst)
	burst.position = _words.position + Vector2(_words.size.x * 0.5, _words.size.y * 0.5)


## Shows the smaller line under the words for a few seconds, then fades it.
func say(text: String, seconds := 2.6) -> void:
	_caption.text = text
	var tween := create_tween()
	tween.tween_property(_caption, "modulate:a", 1.0, 0.3)
	tween.tween_interval(seconds)
	tween.tween_property(_caption, "modulate:a", 0.0, 0.5)
