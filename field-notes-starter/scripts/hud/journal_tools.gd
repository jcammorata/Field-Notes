class_name JournalTools
extends HBoxContainer
## The journal's drawing tools, shared by every sketch pad on the open page:
## a few colors, a thin or a thick line, an eraser, and undo, which takes back
## the last mark made anywhere on the page. The color buttons are the children
## named Swatch...; each one's color is its own normal style's color. The
## chosen tool shows its Ring.

## Sent when a mark is made, erased or taken back, so the page can see what's on it.
signal changed

## How wide a thin and a thick line are, in px.
@export var thin := 6.0
@export var thick := 16.0

## What the finger does now: draw a line this color and width, or erase.
var color := Color(0.13, 0.1, 0.08)
var width := 6.0
var erasing := false

var _swatches: Array[Button] = []
var _picked: Button          # the chosen swatch
var _undo: Array[Callable] = []

@onready var _thin: Button = $Thin
@onready var _thick: Button = $Thick
@onready var _eraser: Button = $Eraser
@onready var _undo_button: Button = $Undo


func _ready() -> void:
	for child in get_children():
		if child is Button and String(child.name).begins_with("Swatch"):
			var swatch := child as Button
			_swatches.append(swatch)
			swatch.pressed.connect(_pick_color.bind(swatch))
	_thin.pressed.connect(_pick_width.bind(thin))
	_thick.pressed.connect(_pick_width.bind(thick))
	_eraser.pressed.connect(_pick_eraser)
	_undo_button.pressed.connect(undo)
	width = thin
	if not _swatches.is_empty():
		_pick_color(_swatches[0])


## Keeps a way to take back a mark: undo calls the newest first.
func remember(take_back: Callable) -> void:
	_undo.append(take_back)
	_show()
	changed.emit()


## Takes back the newest mark.
func undo() -> void:
	if not _undo.is_empty():
		_undo.pop_back().call()
		changed.emit()
	_show()


## When a page opens: forgets every mark that could be taken back, and puts
## the eraser down, so the finger draws again.
func forget() -> void:
	_undo.clear()
	erasing = false
	_show()


func _pick_color(swatch: Button) -> void:
	_picked = swatch
	var style := swatch.get_theme_stylebox(&"normal") as StyleBoxFlat
	if style:
		color = style.bg_color
	erasing = false
	_show()


func _pick_width(new_width: float) -> void:
	width = new_width
	erasing = false
	_show()


func _pick_eraser() -> void:
	erasing = true
	_show()


## Shows which tool is chosen, and whether there's anything to undo.
func _show() -> void:
	for swatch in _swatches:
		_ring(swatch, swatch == _picked and not erasing)
	_ring(_thin, width == thin and not erasing)
	_ring(_thick, width == thick and not erasing)
	_ring(_eraser, erasing)
	_undo_button.disabled = _undo.is_empty()
	_undo_button.modulate.a = 0.4 if _undo.is_empty() else 1.0


func _ring(button: Button, on: bool) -> void:
	var ring := button.get_node_or_null(^"Ring") as CanvasItem
	if ring:
		ring.visible = on
