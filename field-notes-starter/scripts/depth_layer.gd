@tool
class_name DepthLayer
extends Parallax2D
## One layer of a scene's depth (see docs/world-art-pipeline.md). As a Parallax2D it slides
## at its Scroll Scale while the camera moves: below 1 it's behind the path, 1 moves with the
## path, above 1 it's in front. This script gives every picture under it the layer's look:
## a tint, then the fog. Pictures share the look through Use Parent Material, which it sets.

const UNLIT := preload("res://shaders/depth_layer.gdshader")
const LIT := preload("res://shaders/depth_layer_lit.gdshader")

## The color the layer sinks into with distance. The foreground uses a near-black instead.
@export var fog_color := Color(0.31, 0.5, 0.44):
	set(value):
		fog_color = value
		_update_look()
## How far into the fog: 0 shows the pictures as painted, 1 is all fog.
@export_range(0.0, 1.0, 0.01) var fog := 0.0:
	set(value):
		fog = value
		_update_look()
## Multiplies the pictures before the fog, to darken or color the whole layer.
@export var tint := Color.WHITE:
	set(value):
		tint = value
		_update_look()
## Lit like the path: by the scene's ambient light, key light and glows. Only for layers
## next to the path. Far layers ignore the lights and follow only the room's ambient light,
## so they show exactly the colors they were tuned to until the ambient changes.
@export var lit := false:
	set(value):
		lit = value
		_update_look()

## How far its pictures sway in the wind, in pixels at their tips. 0 keeps the layer still, so
## put anything that mustn't move, like stones, ground and logs, in a layer without sway.
@export_range(0.0, 20.0, 0.5) var sway := 0.0:
	set(value):
		sway = value
		_update_look()
## Swings per second. Keep it slow: kids read quick movement as something alive.
@export_range(0.05, 1.0, 0.01) var sway_speed := 0.25:
	set(value):
		sway_speed = value
		_update_look()
## For plants that hang down: they're held at their top instead of their bottom.
@export var sway_from_top := false:
	set(value):
		sway_from_top = value
		_update_look()

## How the room's ambient light has changed since the layers were tuned. The Backdrop sets it.
var ambient := Color.WHITE:
	set(value):
		ambient = value
		_update_look()


func _ready() -> void:
	_update_look()
	child_entered_tree.connect(_share_look)
	for child in get_children():
		_share_look(child)


## Pictures under the layer, and in groups under it, use the layer's material.
func _share_look(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).use_parent_material = true
	for child in node.get_children():
		_share_look(child)


func _update_look() -> void:
	var shader := LIT if lit else UNLIT
	var look := material as ShaderMaterial
	if look == null or look.shader != shader:
		look = ShaderMaterial.new()
		look.shader = shader
		material = look
	_set_param(look, &"tint", tint)
	_set_param(look, &"fog_color", fog_color)
	_set_param(look, &"fog_amount", fog)
	_set_param(look, &"ambient", Color.WHITE if lit else ambient)
	_set_param(look, &"sway", sway)
	_set_param(look, &"sway_speed", sway_speed)
	_set_param(look, &"sway_from_top", sway_from_top)


## Only writes a changed value, so opening a scene in the editor doesn't mark it changed.
func _set_param(look: ShaderMaterial, param: StringName, value: Variant) -> void:
	if look.get_shader_parameter(param) != value:
		look.set_shader_parameter(param, value)
