class_name CreatureSign
extends Control
## A creature's sign in the ancients' writing (which is its name), drawn like
## a sketch: in pencil at the top of its journal page, and in glowing light
## above it in the world the first time the kid meets it. The picture is
## white, and `ink` tints it. It can sketch itself in, left to right, with a
## glint (Nib) at the pencil's tip. It draws itself, keeping the picture's
## shape inside its rect.

## The sign's color: pencil on the page, light in the world.
@export var ink := Color(0.22, 0.16, 0.12, 0.88):
	set(value):
		ink = value
		queue_redraw()
## How much soft light surrounds it, 0 to 1: for the dark world.
@export_range(0.0, 1.0) var glow := 0.0:
	set(value):
		glow = value
		queue_redraw()

var texture: Texture2D
var _drawn := 1.0   # how much of it is drawn, left to right
static var _halo: GradientTexture2D   # a soft round light, shared by every sign

@onready var _nib: CPUParticles2D = $Nib


## Shows a sign, sketched in already, or blank (drawn = false) until draw_in().
func show_sign(sign: Texture2D, drawn := true) -> void:
	texture = sign
	_drawn = 1.0 if drawn else 0.0
	queue_redraw()


## Sketches itself in, left to right, with a glint at the pencil's tip.
func draw_in(seconds := 1.0) -> void:
	if texture == null:
		return
	_nib.emitting = true
	var tween := create_tween()
	tween.tween_method(_draw_to, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_nib.emitting = false


## A moment of glow, as the kid suddenly can read it.
func pulse() -> void:
	pivot_offset = size / 2.0
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.2).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(self, "modulate", Color(1.5, 1.3, 0.9), 0.2)
	tween.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.35)
	await tween.finished


func _soft_light() -> GradientTexture2D:
	if _halo == null:
		var fade := Gradient.new()
		fade.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
		fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		_halo = GradientTexture2D.new()
		_halo.gradient = fade
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
		_halo.width = 128
		_halo.height = 128
	return _halo


func _draw_to(part: float) -> void:
	_drawn = part
	var box := _fit()
	_nib.position = Vector2(box.position.x + box.size.x * part, box.position.y + box.size.y * (0.35 + 0.3 * sin(part * TAU * 3.0)))
	queue_redraw()


## Where the picture goes: as big as fits, keeping its shape, in the middle.
func _fit() -> Rect2:
	if texture == null:
		return Rect2(Vector2.ZERO, size)
	var picture := Vector2(texture.get_size())
	var fit := minf(size.x / picture.x, size.y / picture.y)
	var shown := picture * fit
	return Rect2((size - shown) / 2.0, shown)


func _draw() -> void:
	if texture == null or _drawn <= 0.0:
		return
	var box := _fit()
	if glow > 0.0:   # soft light around it, brighter in the middle
		var reach := maxf(box.size.x, box.size.y) * 0.8
		draw_texture_rect(_soft_light(), Rect2(size / 2.0 - Vector2(reach, reach), Vector2(reach, reach) * 2.0), false, Color(ink, 0.4 * glow))
	var source := Rect2(Vector2.ZERO, Vector2(texture.get_width() * _drawn, texture.get_height()))
	var target := Rect2(box.position, Vector2(box.size.x * _drawn, box.size.y))
	if glow > 0.0:   # a halo hugging the lines
		for offset: Vector2 in [Vector2(-2.5, 0.0), Vector2(2.5, 0.0), Vector2(0.0, -2.5), Vector2(0.0, 2.5)]:
			draw_texture_rect_region(texture, Rect2(target.position + offset, target.size), source, Color(ink, 0.3 * glow))
	draw_texture_rect_region(texture, target, source, ink)
