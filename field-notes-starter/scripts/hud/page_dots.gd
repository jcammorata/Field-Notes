class_name PageDots
extends Control
## A row of dots along the bottom of the scratch pages, one per page: the
## open page's dot is filled. It draws itself and can't be tapped.

@export var count := 5
@export var ink := Color(0.13, 0.1, 0.08, 0.5)

## The open page, from 0.
var current := 0:
	set(value):
		current = value
		queue_redraw()


func _draw() -> void:
	var gap := 24.0
	var start := Vector2(size.x / 2.0 - gap * (count - 1) / 2.0, size.y - 13.0)
	for i in count:
		var at := start + Vector2(gap * i, 0.0)
		if i == current:
			# draw_circle smooths its edge only when asked: its last arguments are filled, no outline width, antialiased.
			draw_circle(at, 6.5, ink, true, -1.0, true)
		else:
			draw_arc(at, 5.5, 0.0, TAU, 20, ink, 2.0, true)
