@tool
class_name Backdrop
extends Node2D
## A scene's depth layers (DepthLayer children; see docs/world-art-pipeline.md).
##
## Ambient light: far layers ignore the room's lights, but they follow its ambient light (the
## room's CanvasModulate, next to the Backdrop). Darken or tint the ambient and the whole scene
## darkens or tints with it. The layers show exactly the colors they were tuned to while the
## ambient is Tuned Ambient.
##
## Editor preview: in the game, the camera slides each layer. In the editor nothing slides, so
## this shows the layers the way the game does when the camera's view has its top-left corner
## at Editor View. Lay pieces out by eye there, then change Editor View to check elsewhere.

## The camera view the editor shows: its top-left corner, in world pixels. The game ignores it.
@export var editor_view := Vector2(560, 160):
	set(value):
		editor_view = value
		_preview()
## The room's ambient light when the layers' colors were tuned.
@export var tuned_ambient := Color(0.64, 0.66, 0.72):
	set(value):
		tuned_ambient = value
		_last_ambient = Color(-1, -1, -1)

var _scales := {}  # each layer's Scroll Scale when last previewed
var _room_ambient: CanvasModulate
var _last_ambient := Color(-1, -1, -1)


func _ready() -> void:
	for node in (get_parent().get_children() if get_parent() else []):
		if node is CanvasModulate:
			_room_ambient = node
	set_process(Engine.is_editor_hint() or _room_ambient != null)
	_preview()
	_follow_ambient()


func _process(_delta: float) -> void:
	_follow_ambient()
	if not Engine.is_editor_hint():
		return
	# A Parallax2D doesn't move when its Scroll Scale changes, so redo the preview then.
	for layer in get_children():
		if layer is Parallax2D and _scales.get(layer) != layer.scroll_scale:
			_preview()
			return


## Passes the ambient light's change since tuning to the far layers.
func _follow_ambient() -> void:
	var now := Color.WHITE
	if _room_ambient and _room_ambient.visible:
		var a := _room_ambient.color
		now = Color(a.r / maxf(tuned_ambient.r, 0.01), a.g / maxf(tuned_ambient.g, 0.01), a.b / maxf(tuned_ambient.b, 0.01))
	if now == _last_ambient:
		return
	_last_ambient = now
	for layer in get_children():
		if layer is DepthLayer:
			layer.ambient = now


func _preview() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	for layer in get_children():
		if layer is Parallax2D:
			_scales[layer] = layer.scroll_scale
			# Setting the same screen offset again does nothing, so step off it and back.
			layer.screen_offset = editor_view + Vector2(1, 0)
			layer.screen_offset = editor_view
