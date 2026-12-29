class_name PinnedPage
extends Control
## The kid's own journal page for a creature, pinned up on the treehouse
## wall: their drawing of it and the name they gave it, in their own strokes.
## It draws itself: paper with a shadow, the strokes fitted inside, and a pin.

## Whose page it is (its display_name, as the journal keys it).
@export var creature := "Bubble Toad"
@export var paper := Color(0.95, 0.91, 0.82)
@export var edge := Color(0.55, 0.47, 0.36)
@export var pin := Color(0.8, 0.27, 0.2)


## Flies up onto the wall and is pinned there, with a little bounce.
func pin_up() -> void:
	var rest := position
	var tilt := rotation
	position = rest + Vector2(40.0, 520.0)
	rotation = tilt + 0.35
	pivot_offset = Vector2(size.x / 2.0, 0.0)
	show()
	var tween := create_tween()
	tween.tween_property(self, "position", rest, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "rotation", tilt, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.04, 0.97), 0.08)
	tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_SINE)
	await tween.finished


func _draw() -> void:
	var sheet := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(sheet.position + Vector2(5.0, 7.0), sheet.size), Color(0.0, 0.0, 0.0, 0.35))
	draw_rect(sheet, paper)
	draw_rect(sheet, edge, false, 2.0, true)
	var inside := sheet.grow(-16.0)
	_draw_strokes(Journal.marks_for(creature, &"drawing"), Rect2(inside.position + Vector2(0.0, 14.0), Vector2(inside.size.x, inside.size.y * 0.66)))
	draw_line(Vector2(inside.position.x, inside.end.y - inside.size.y * 0.2), Vector2(inside.end.x, inside.end.y - inside.size.y * 0.2), Color(edge, 0.4), 1.5, true)
	_draw_strokes(Journal.marks_for(creature, &"name"), Rect2(Vector2(inside.position.x, inside.end.y - inside.size.y * 0.19), Vector2(inside.size.x, inside.size.y * 0.19)))
	# The pin.
	var head := Vector2(size.x / 2.0, 12.0)
	draw_circle(head + Vector2(2.0, 3.0), 9.0, Color(0.0, 0.0, 0.0, 0.3), true, -1.0, true)
	draw_circle(head, 9.0, pin, true, -1.0, true)
	draw_circle(head + Vector2(-3.0, -3.0), 3.0, Color(1.0, 0.85, 0.8), true, -1.0, true)


## Draws the kid's strokes, shrunk to fit inside `area` and kept in proportion.
func _draw_strokes(strokes: Array, area: Rect2) -> void:
	var bounds := Rect2()
	var started := false
	for stroke: Dictionary in strokes:
		for point: Vector2 in stroke.points:
			if started:
				bounds = bounds.expand(point)
			else:
				bounds = Rect2(point, Vector2.ZERO)
				started = true
	if not started:
		return
	var fit := minf(area.size.x / maxf(bounds.size.x, 1.0), area.size.y / maxf(bounds.size.y, 1.0))
	fit = minf(fit, 1.0)
	var shift := area.position + (area.size - bounds.size * fit) / 2.0 - bounds.position * fit
	for stroke: Dictionary in strokes:
		var width := maxf(float(stroke.width) * fit, 1.5)
		var points := PackedVector2Array()
		for point: Vector2 in stroke.points:
			points.append(shift + point * fit)
		if points.size() == 1:
			draw_circle(points[0], width / 2.0, stroke.color, true, -1.0, true)
		else:
			draw_polyline(points, stroke.color, width, true)
