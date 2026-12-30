@tool
class_name GroundPlane
extends ColorRect
## The ground in front of the path, drawn as one level floor running toward the camera, the way
## the floor looks in Maskborne: each row slides at its own speed, faster the lower it is on the
## screen, and the floor's pattern grows, blurs and darkens toward the camera. So the ground
## reads as one flat floor, not a ledge with steps below it. Its look is in its shader
## (shaders/ground_plane.gdshader), which follows the camera by itself.
##
## Things standing on it, like stones and tufts, go in a DepthLayer whose Scroll Scale matches
## the row they stand on (see the shader's notes), so they stay put on the floor as it slides.
##
## Put it in a Backdrop: in the editor, nothing slides, so it shows the floor as the game does
## when the camera's view starts at the Backdrop's Editor View, like the layers.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # never takes taps meant for the world
	set_process(Engine.is_editor_hint())
	_preview()


func _process(_delta: float) -> void:
	_preview()


func _preview() -> void:
	var look := material as ShaderMaterial
	if look == null:
		return
	var editor := Engine.is_editor_hint()
	_set_param(look, &"use_fixed_view", editor)
	var backdrop := get_parent() as Backdrop
	if editor and backdrop:
		_set_param(look, &"fixed_view", backdrop.editor_view)


## Only writes a changed value, so opening the scene in the editor doesn't mark it changed.
func _set_param(look: ShaderMaterial, param: StringName, value: Variant) -> void:
	if look.get_shader_parameter(param) != value:
		look.set_shader_parameter(param, value)
