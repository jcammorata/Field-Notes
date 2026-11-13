class_name SketchPad
extends Control
## A patch of journal paper kids draw or write on with a finger: a
## creature's drawing, its name, or notes. The journal keeps the strokes (so
## they stay while the game runs); this draws them and adds new ones. The
## journal's tools (JournalTools) set the color and width, or turn the finger
## into an eraser that takes away whole strokes it passes over. Every mark
## can be undone. On a computer, the mouse draws (it counts as a finger).

enum Paper { BOX, LINES, BASELINE }

## Which of the page's marks this shows: &"drawing", &"name" or &"notes" on
## a creature's spread, &"left" or &"right" on the scratch pages.
@export var area: StringName = &"drawing"
## What's printed on it: a frame, writing lines, or one line to write on.
@export var paper := Paper.BOX
## The space between writing lines, in px.
@export var line_gap := 46.0
## The printed frame and lines.
@export var print_color := Color(0.13, 0.1, 0.08, 0.3)
## Shows a faint pencil while it's empty, inviting a drawing.
@export var invite := false
## Writing lines get a faint red margin line down the left, like notebook paper.
@export var margin_line := false
## The margin line's color.
@export var margin_color := Color(0.85, 0.3, 0.25, 0.35)

## The tools every pad on the page shares. The page sets it.
var tools: JournalTools

const STEP := 3.0          # px a finger must move before the line gets another point
const ERASER_REACH := 14.0 # px around the finger the eraser reaches, past a line's edge

var _strokes: Array = []   # the journal's strokes for this area of the page shown
var _finger := -1          # the touch drawing, or -1
var _line: Line2D          # the stroke being drawn
var _stroke: Dictionary    # ...and its record


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP


## Shows a page's strokes: the journal's own array, which drawing adds to.
func show_marks(strokes: Array) -> void:
	_finish()
	_strokes = strokes
	for child in get_children():
		if child is Line2D:
			child.free()
	for stroke: Dictionary in _strokes:
		_add_line(stroke)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch:
		if touch.pressed and _finger == -1:
			_finger = touch.index
			_start(touch.position)
		elif not touch.pressed and touch.index == _finger:
			_finish()
		accept_event()
		return
	var drag := event as InputEventScreenDrag
	if drag and drag.index == _finger:
		_move_to(drag.position)
		accept_event()


func _start(at: Vector2) -> void:
	if tools and tools.erasing:
		_erase_at(at)
		return
	_stroke = {"color": tools.color if tools else Color.BLACK, "width": tools.width if tools else 6.0,
			"points": PackedVector2Array([at, at + Vector2(0.1, 0.0)])}   # two points, so a tap leaves a dot
	_strokes.append(_stroke)
	_line = _add_line(_stroke)
	queue_redraw()


func _move_to(at: Vector2) -> void:
	if tools and tools.erasing:
		_erase_at(at)
		return
	if _line == null:
		return
	var points: PackedVector2Array = _stroke.points
	if points.size() == 2 and points[0].distance_to(points[1]) < 1.0:
		points[1] = at                     # the tap's dot becomes the line's second point
	elif points[points.size() - 1].distance_to(at) >= STEP:
		points.append(at)
	else:
		return
	_stroke.points = points
	_line.points = points


func _finish() -> void:
	if _line and tools:
		var strokes := _strokes
		var stroke := _stroke
		var line := _line
		tools.remember(func() -> void:
			strokes.erase(stroke)
			if is_instance_valid(line):
				line.queue_free()
			queue_redraw())
	_line = null
	_stroke = {}
	_finger = -1


func _notification(what: int) -> void:
	# A stroke ends if the page closes or the app loses focus mid-line.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		_finish()


## Takes away every stroke within reach of the finger; undo puts them back.
func _erase_at(at: Vector2) -> void:
	var strokes := _strokes
	for i in range(strokes.size() - 1, -1, -1):
		var stroke: Dictionary = strokes[i]
		if _near(stroke, at):
			strokes.remove_at(i)
			var line := _line_for(stroke)
			if line:
				line.queue_free()
			if tools:
				tools.remember(func() -> void:
					var at_index := mini(i, strokes.size())
					strokes.insert(at_index, stroke)
					if is_same(strokes, _strokes):    # still showing that page: draw it again, in its place
						move_child(_add_line(stroke), mini(at_index, get_child_count() - 1))
						queue_redraw())
	queue_redraw()


func _near(stroke: Dictionary, at: Vector2) -> bool:
	var reach: float = ERASER_REACH + float(stroke.width) * 0.5
	var points: PackedVector2Array = stroke.points
	for i in points.size() - 1:
		if Geometry2D.get_closest_point_to_segment(at, points[i], points[i + 1]).distance_to(at) <= reach:
			return true
	return points.size() == 1 and points[0].distance_to(at) <= reach


func _add_line(stroke: Dictionary) -> Line2D:
	var line := Line2D.new()
	line.points = stroke.points
	line.width = stroke.width
	line.default_color = stroke.color
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	line.set_meta(&"stroke", stroke)
	add_child(line)
	return line


func _line_for(stroke: Dictionary) -> Line2D:
	for child in get_children():
		if child is Line2D and child.get_meta(&"stroke") == stroke:
			return child
	return null


func _draw() -> void:
	match paper:
		Paper.BOX:
			var frame := StyleBoxFlat.new()
			frame.bg_color = Color(1.0, 1.0, 1.0, 0.18)
			frame.border_color = print_color
			frame.set_border_width_all(3)
			frame.set_corner_radius_all(14)
			draw_style_box(frame, Rect2(Vector2.ZERO, size))
		Paper.LINES:
			var y := line_gap
			while y < size.y - 4.0:
				draw_line(Vector2(0.0, y), Vector2(size.x, y), print_color, 2.0)
				y += line_gap
			if margin_line:
				draw_line(Vector2(line_gap, 0.0), Vector2(line_gap, size.y), margin_color, 2.0)
		Paper.BASELINE:
			draw_line(Vector2(0.0, size.y - 8.0), Vector2(size.x, size.y - 8.0), print_color, 2.0)
	if invite and _strokes.is_empty():
		_draw_pencil(size / 2.0, minf(size.x, size.y) * 0.16)


## A faint pencil, tip down and to the left, inviting a drawing.
func _draw_pencil(middle: Vector2, length: float) -> void:
	var faint := Color(print_color, print_color.a * 0.8)
	var along := Vector2(1.0, -1.0).normalized()
	var across := along.orthogonal() * length * 0.13
	var tip := middle - along * length * 0.5
	var wood := tip + along * length * 0.25
	var top := middle + along * length * 0.5
	draw_colored_polygon(PackedVector2Array([wood + across, top + across, top - across, wood - across]), faint)
	draw_colored_polygon(PackedVector2Array([tip, wood + across, wood - across]), Color(faint, faint.a * 0.7))
