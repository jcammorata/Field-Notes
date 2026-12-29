class_name Mural
extends Control
## The ancients' mural of one world's creatures, on the wall of its room in
## the treehouse: each creature's sign, joined by threads for which needs
## which. A sign stays dim until the kid can read it, and a thread lights up
## once the kid has found it out (the Bubble Toad eats glowmoths). The slab
## and the threads are drawn here; the signs are CreatureSign children.

## The signs' pictures, in the order of the CreatureSign children.
@export var pictures: Array[Texture2D] = []
## Which signs are joined, as pairs of their indexes.
@export var links: Array[Vector2i] = []

@export_group("Look")
@export var frame := Color(0.36, 0.25, 0.17)
@export var frame_edge := Color(0.14, 0.09, 0.06)
@export var plaster := Color(0.55, 0.45, 0.33)
@export var plaster_shade := Color(0.45, 0.36, 0.26)
@export var dim_ink := Color(0.22, 0.15, 0.1, 0.5)
@export var lit_ink := Color(1.0, 0.92, 0.66, 1.0)
@export var dim_thread := Color(0.22, 0.15, 0.1, 0.38)
@export var lit_thread := Color(1.0, 0.84, 0.48, 1.0)

var _signs: Array[CreatureSign] = []
var _lit := {}   # Vector2i(from, to) -> how far its light has grown from `from`, 0 to 1


func _ready() -> void:
	for child in get_children():
		if child is CreatureSign:
			_signs.append(child)
	for i in _signs.size():
		_signs[i].ink = dim_ink
		if i < pictures.size():
			_signs[i].show_sign(pictures[i])


## Lights a sign: the kid can read it now.
func light_sign(index: int) -> void:
	var sign := _signs[index]
	var tween := create_tween()
	tween.tween_property(sign, "ink", lit_ink, 0.6)
	tween.parallel().tween_property(sign, "glow", 1.0, 0.6)
	await tween.finished
	await sign.pulse()


## Lights the thread between two signs, growing from the first to the second.
func light_link(from: int, to: int) -> void:
	var link := Vector2i(from, to)
	var tween := create_tween()
	tween.tween_method(func(grown: float) -> void:
		_lit[link] = grown
		queue_redraw(), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


## How many of its signs are lit.
func lit_count() -> int:
	return _signs.filter(func(sign: CreatureSign) -> bool: return sign.glow > 0.5).size()


func sign_count() -> int:
	return _signs.size()


func _draw() -> void:
	# A carved wooden frame around old painted plaster, a little cracked.
	draw_style_box(_box(frame, frame_edge, 20.0), Rect2(Vector2.ZERO, size))
	var wall := Rect2(Vector2(18.0, 18.0), size - Vector2(36.0, 36.0))
	draw_style_box(_box(plaster, frame_edge, 10.0), wall)
	draw_rect(Rect2(wall.position + Vector2(6.0, wall.size.y * 0.72), Vector2(wall.size.x - 12.0, wall.size.y * 0.28 - 6.0)), Color(plaster_shade, 0.5))
	for crack: PackedVector2Array in _cracks(wall):
		draw_polyline(crack, Color(frame_edge, 0.45), 2.0, true)
	for link in links:
		draw_dashed_line(_middle(link.x), _middle(link.y), dim_thread, 3.0, 9.0, true, true)
	for link: Vector2i in _lit:
		var from := _middle(link.x)
		var to := from.lerp(_middle(link.y), _lit[link])
		draw_line(from, to, Color(lit_thread, 0.25), 12.0, true)
		draw_line(from, to, lit_thread, 4.0, true)
		draw_circle(to, 6.0, Color(1.0, 0.97, 0.85), true, -1.0, true)


## A few fine cracks running in from the plaster's edges.
func _cracks(wall: Rect2) -> Array[PackedVector2Array]:
	var corner := wall.position
	var span := wall.size
	return [
		PackedVector2Array([corner + span * Vector2(0.0, 0.18), corner + span * Vector2(0.06, 0.22), corner + span * Vector2(0.09, 0.3), corner + span * Vector2(0.15, 0.33)]),
		PackedVector2Array([corner + span * Vector2(1.0, 0.62), corner + span * Vector2(0.95, 0.6), corner + span * Vector2(0.91, 0.66), corner + span * Vector2(0.86, 0.67)]),
		PackedVector2Array([corner + span * Vector2(0.55, 1.0), corner + span * Vector2(0.56, 0.94), corner + span * Vector2(0.6, 0.9)]),
		PackedVector2Array([corner + span * Vector2(0.38, 0.0), corner + span * Vector2(0.37, 0.07), corner + span * Vector2(0.41, 0.1)]),
	]


func _middle(index: int) -> Vector2:
	var sign := _signs[index]
	return sign.position + sign.size / 2.0


func _box(fill: Color, edge: Color, radius: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(4)
	box.set_corner_radius_all(int(radius))
	box.corner_detail = 12
	box.anti_aliasing = true
	return box
