// A far depth layer: unshaded, so the scene's ambient light and lights never touch it,
// and it shows exactly the color its tint and fog give it.
shader_type canvas_item;
render_mode unshaded;

#include "res://shaders/depth_layer.gdshaderinc"
