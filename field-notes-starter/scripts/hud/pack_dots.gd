class_name PackDots
extends Control
## The dots under the backpack button, one per pocket, in two rows like the
## open pack: the main compartment's 8 above, the front pocket's 3 below. A
## pocket with something in it has a filled dot. It draws itself and can't
## be tapped.

## Distance between dots, center to center, in pixels.
@export var gap := 10.0
## Distance between the two rows, in pixels.
@export var row_gap := 11.0
@export var ink := Color(0.9529412, 0.90588236, 0.8117647, 0.95)


func _ready() -> void:
	Backpack.changed.connect(queue_redraw)


func _draw() -> void:
	_row(range(Backpack.FRONT, Backpack.FRONT + Backpack.MAIN), 5.0)
	_row(range(Backpack.FRONT), 5.0 + row_gap)


## One row of dots, centered, for these pockets.
func _row(pockets: Array, y: float) -> void:
	var left := size.x / 2.0 - gap * (pockets.size() - 1) / 2.0
	for i in pockets.size():
		var at := Vector2(left + gap * i, y)
		if Backpack.pockets[pockets[i]]:
			# draw_circle smooths its edge only when asked: its last arguments are filled, no outline width, antialiased.
			draw_circle(at, 4.0, ink, true, -1.0, true)
		else:
			draw_arc(at, 3.4, 0.0, TAU, 16, Color(ink, ink.a * 0.55), 1.5, true)
