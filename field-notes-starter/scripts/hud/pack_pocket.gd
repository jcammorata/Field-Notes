@tool
class_name PackPocket
extends Control
## One pocket of the backpack: what's in it, and how many when there's more
## than one. With index -1 it shows the kid's hand instead. It draws its own
## round shape (a dark pocket with a light rim, and a warm ring on the pocket
## whose item is in hand), so it stays a smooth circle at any size; set its
## colors under Look. The open pack's pockets can be tapped and dragged onto
## each other; pack_screen.gd decides what that does. Pockets that only show
## (the hand bubble's) have their Mouse Filter set to Ignore.

## Sent when a pocket with something in it is tapped.
signal tapped(index: int)
## Sent when the thing in pocket `from` is dragged onto this one, `to`.
signal dropped(from: int, to: int)

## Which pocket this shows: 0 to 2 the front pocket, 3 to 10 the main
## compartment (as in Backpack.pockets), or -1 the kid's hand.
@export var index := 0
## Shown faintly when it's empty, such as an open hand.
@export var empty_icon: Texture2D
## Shows how many when there's more than one. Off for tiny pockets, such as
## the hand bubble's peeks.
@export var show_count := true
## When it's empty, a stitched ring shows inside it: an empty spot, waiting.
## The hand bubble uses it.
@export var empty_ring := false:
	set(value):
		empty_ring = value
		queue_redraw()

@export_group("Look")
## The inside of the pocket.
@export var fill := Color(0.12941177, 0.101960786, 0.08235294, 0.5):
	set(value):
		fill = value
		queue_redraw()
## Its rim.
@export var rim := Color(0.9529412, 0.90588236, 0.8117647, 0.6):
	set(value):
		rim = value
		queue_redraw()
## How thick the rim is, in pixels.
@export var rim_width := 3.0:
	set(value):
		rim_width = value
		queue_redraw()
## The ring on the pocket whose item is in hand.
@export var ring := Color(0.9490196, 0.7058824, 0.3529412):
	set(value):
		ring = value
		queue_redraw()
## How thick that ring is, in pixels.
@export var ring_width := 5.0:
	set(value):
		ring_width = value
		queue_redraw()
## The stitched ring of an empty pocket (Empty Ring).
@export var stitches := Color(0.9529412, 0.90588236, 0.8117647, 0.7):
	set(value):
		stitches = value
		queue_redraw()

@onready var _icon: TextureRect = $Icon
@onready var _count: Label = $Count

var _in_hand := false   # this pocket's item is in hand, so it wears the ring
var _empty := true      # nothing in it, so an Empty Ring pocket shows its stitches


func _ready() -> void:
	if Engine.is_editor_hint():
		return   # in the editor it only draws its shape
	Backpack.changed.connect(refresh)
	refresh()


## What's in it, or null.
func item() -> ItemData:
	return Backpack.in_hand if index < 0 else Backpack.pockets[index]


func refresh() -> void:
	var thing := item()
	_icon.texture = thing.icon if thing else empty_icon
	_icon.modulate.a = 1.0 if thing else 0.6
	var count := Backpack.count(thing)
	_count.text = str(count)
	_count.visible = show_count and count > 1
	var in_hand := index >= 0 and thing != null and thing == Backpack.in_hand
	if in_hand != _in_hand or (thing == null) != _empty:
		_in_hand = in_hand
		_empty = thing == null
		queue_redraw()


func _draw() -> void:
	# draw_circle and draw_arc smooth their edges only when asked (the last true).
	var middle := size / 2.0
	var edge := minf(size.x, size.y) / 2.0
	draw_circle(middle, edge - rim_width / 2.0, fill, true, -1.0, true)
	if empty_ring and _empty:
		_draw_stitches(middle, edge * 0.46)
	draw_arc(middle, edge - rim_width / 2.0, 0.0, TAU, 96, rim, rim_width, true)
	if _in_hand:
		draw_arc(middle, edge - ring_width / 2.0, 0.0, TAU, 96, ring, ring_width, true)


## A ring of short stitches, fewer on small pockets so each stays visible.
func _draw_stitches(middle: Vector2, radius: float) -> void:
	var count := clampi(int(radius * 0.7), 6, 16)
	var step := TAU / count
	var width := maxf(1.5, radius * 0.11)
	for i in count:
		var start := i * step - PI / 2.0
		draw_arc(middle, radius, start, start + step * 0.55, 8, stitches, width, true)


func _gui_input(event: InputEvent) -> void:
	# A tap: the finger lands and lifts here without dragging in between
	# (a drag's lift goes to wherever it's dropped instead).
	var click := event as InputEventMouseButton
	if click and click.button_index == MOUSE_BUTTON_LEFT and not click.pressed and item():
		tapped.emit(index)
		accept_event()


func _get_drag_data(_at: Vector2) -> Variant:
	var thing := item()
	if thing == null:
		return null
	# The picture under the finger while dragging, made here since it only
	# lives for the drag. Its holder keeps it centered on the finger.
	var picture := TextureRect.new()
	picture.texture = thing.icon
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.size = _icon.size * 1.15
	picture.position = -picture.size / 2.0
	var holder := Control.new()
	holder.add_child(picture)
	set_drag_preview(holder)
	_icon.modulate.a = 0.3   # it's on its way out of this pocket
	return {"pocket": index}


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("pocket") and data["pocket"] != index


func _drop_data(_at: Vector2, data: Variant) -> void:
	dropped.emit(data["pocket"], index)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and is_node_ready() and not Engine.is_editor_hint():
		refresh()   # the dragged picture's pocket shows it fully again
