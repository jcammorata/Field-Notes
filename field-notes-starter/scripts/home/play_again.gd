class_name PlayAgain
extends Button
## A big round button that starts the valley over: a looping arrow, no words.
## The kid's journal (their drawings, names and stamps) stays; what they
## carry and the valley start fresh.

@export var color := Color(0.98, 0.84, 0.5)
@export var ink := Color(0.3, 0.2, 0.12)
## Room around the button that still counts as a press, in px, for small fingers.
@export var extra_reach := 18.0
## Where it starts over; empty is the project's main scene.
@export_file("*.tscn") var start := ""


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	pressed.connect(_on_pressed)


## Pops into view.
func appear() -> void:
	pivot_offset = size / 2.0
	scale = Vector2.ZERO
	show()
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var middle := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 1.0
	var face := color.darkened(0.12) if get_draw_mode() == DRAW_PRESSED else color
	draw_circle(middle + Vector2(0.0, 4.0), radius, Color(0.0, 0.0, 0.0, 0.3), true, -1.0, true)
	draw_circle(middle, radius, face, true, -1.0, true)
	draw_arc(middle, radius - 2.0, 0.0, TAU, 64, ink, 3.0, true)
	# A looping arrow, open at the top, its head pointing on round.
	var loop := radius * 0.48
	var width := radius * 0.15
	var start_angle := deg_to_rad(-55.0)
	var end_angle := deg_to_rad(215.0)
	draw_arc(middle, loop, start_angle, end_angle, 40, ink, width, true)
	var tip := middle + Vector2(cos(end_angle), sin(end_angle)) * loop
	var along := Vector2(-sin(end_angle), cos(end_angle))
	var out := Vector2(cos(end_angle), sin(end_angle))
	draw_colored_polygon(PackedVector2Array([tip + along * width * 1.6, tip + out * width * 1.3 - along * width * 0.4,
		tip - out * width * 1.3 - along * width * 0.4]), ink)


func _has_point(point: Vector2) -> bool:
	return point.distance_to(size / 2.0) <= size.x / 2.0 + extra_reach


func _on_pressed() -> void:
	Backpack.reset()
	var scene := start if start != "" else String(ProjectSettings.get_setting("application/run/main_scene"))
	get_tree().change_scene_to_file(scene)
