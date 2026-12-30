class_name Beacon
extends Control
## A world's beacon in the treehouse: the ancients' lantern that guided the
## migration through. It's dark until its world is reconnected, and each
## creature the kid understands there warms it a little. A placeholder,
## drawn here: a lantern hanging from a cord, its glass and its glow.

## How lit it is, 0 (dark) to 1 (relit).
@export_range(0.0, 1.0) var warmth := 0.08:
	set(value):
		warmth = value
		queue_redraw()
@export var wood := Color(0.33, 0.22, 0.14)
@export var edge := Color(0.13, 0.08, 0.05)
@export var dark_glass := Color(0.16, 0.19, 0.2)
@export var light := Color(1.0, 0.8, 0.45)

var _time := 0.0
static var _halo: GradientTexture2D


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Warms to a new warmth, slowly.
func warm_to(value: float) -> void:
	create_tween().tween_property(self, "warmth", value, 1.6).set_trans(Tween.TRANS_SINE)


func _draw() -> void:
	var middle := size.x / 2.0
	var glow := warmth * (0.9 + 0.1 * sin(_time * 5.3) * sin(_time * 2.1))
	var glass := Rect2(middle - 28.0, size.y - 110.0, 56.0, 70.0)
	if glow > 0.01:
		var reach := 90.0 + 160.0 * glow
		draw_texture_rect(_soft_light(), Rect2(glass.get_center() - Vector2(reach, reach), Vector2(reach, reach) * 2.0), false, Color(light, glow))
	draw_line(Vector2(middle, 0.0), Vector2(middle, glass.position.y - 22.0), edge, 4.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(middle - 22.0, glass.position.y - 22.0), Vector2(middle + 22.0, glass.position.y - 22.0),
		Vector2(middle + 36.0, glass.position.y), Vector2(middle - 36.0, glass.position.y)]), wood)
	draw_rect(glass, dark_glass.lerp(light, glow))
	draw_rect(glass, edge, false, 4.0, true)
	draw_line(Vector2(middle, glass.position.y), Vector2(middle, glass.end.y), edge, 3.0, true)
	draw_rect(Rect2(middle - 34.0, glass.end.y, 68.0, 14.0), wood)
	draw_rect(Rect2(middle - 34.0, glass.end.y, 68.0, 14.0), edge, false, 3.0, true)


func _soft_light() -> GradientTexture2D:
	if _halo == null:
		var fade := Gradient.new()
		fade.set_color(0, Color(1.0, 1.0, 1.0, 0.8))
		fade.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		_halo = GradientTexture2D.new()
		_halo.gradient = fade
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(0.5, 0.0)
	return _halo
