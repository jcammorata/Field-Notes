class_name JournalButton
extends Button
## The journal button. A tested idea's seal flies into it: it bounces, a dot
## shows, and a soft glow in the stamp's color pulses behind it until the kid
## opens the journal. A waiting hint makes it glow too. Something the kid meets
## out in the world (a glowmoth they tap) sends its picture flying in: it has
## a card now. Results never show as words out in the world; the HUD carries them.

## The journal page this button opens.
@export var page: JournalPage
## Open the journal by itself when the first stamp lands. Off, the glow invites
## the kid in instead.
@export var open_on_first_stamp := false
## The glow's color while a hint is waiting.
@export var hint_color := Color(1.0, 0.85, 0.45)
## Room around the round button that still counts as a press, in pixels, so
## a small finger landing near its edge still presses it on a phone.
@export var extra_reach := 14.0

@onready var _dot: CanvasItem = $Dot
@onready var _halo: Control = $Halo

var _glow: Tween


func _ready() -> void:
	_dot.hide()
	pressed.connect(_on_pressed)
	Journal.hint_unlocked.connect(_on_hint_unlocked)
	Journal.found_new.connect(_on_found_new)


## A stamp has landed in the journal: a bounce, and a glow in its color.
func receive_stamp(color: Color) -> void:
	_bounce()
	_pulse(color)
	if open_on_first_stamp and not page.opened_once:
		page.open()


## A soft glow behind the button, breathing until the journal is opened.
func _pulse(color: Color) -> void:
	_dot.show()
	if _glow:
		_glow.kill()
	_halo.self_modulate = color
	_halo.modulate.a = 0.0
	_halo.scale = Vector2.ONE
	_halo.show()
	_glow = create_tween().set_loops()
	_glow.tween_property(_halo, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	_glow.parallel().tween_property(_halo, "scale", Vector2(1.12, 1.12), 0.7).set_trans(Tween.TRANS_SINE)
	_glow.tween_property(_halo, "modulate:a", 0.35, 0.7).set_trans(Tween.TRANS_SINE)
	_glow.parallel().tween_property(_halo, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)


## The dot, and a bounce.
func _bounce() -> void:
	_dot.show()
	pivot_offset = size / 2.0
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A new card: if the kid met the thing out in the world, its picture pops
## out of it there, then flies along an arc into this button.
func _on_found_new(thing: ItemData, from: Vector2) -> void:
	if not from.is_finite() or thing.icon == null:
		return
	var picture := TextureRect.new()   # lives for a moment, so it's made here
	picture.texture = thing.icon
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size = Vector2(76.0, 76.0)
	picture.pivot_offset = picture.size / 2.0
	get_parent().add_child(picture)
	var start := from - picture.size / 2.0
	picture.position = start
	picture.scale = Vector2(0.3, 0.3)
	var tween := picture.create_tween()
	tween.tween_property(picture, "scale", Vector2(1.25, 1.25), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.45)
	tween.tween_method(func(t: float) -> void:
		var end := get_global_rect().get_center() - picture.size / 2.0
		var top := (start + end) / 2.0 + Vector2(0.0, -120.0)
		picture.position = start.lerp(top, t).lerp(top.lerp(end, t), t)
		picture.scale = Vector2.ONE * lerpf(1.25, 0.45, t), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(picture.queue_free)
	tween.tween_callback(_bounce)


func _on_hint_unlocked(_creature: String) -> void:
	_pulse(hint_color)


func _on_pressed() -> void:
	page.open()


## The page opened: nothing is waiting any more.
func seen() -> void:
	_dot.hide()
	if _glow:
		_glow.kill()
		_glow = null
	_halo.hide()
	modulate = Color.WHITE


func _has_point(point: Vector2) -> bool:
	# Round, with extra room around it for small fingers.
	return point.distance_to(size / 2.0) <= size.x / 2.0 + extra_reach
