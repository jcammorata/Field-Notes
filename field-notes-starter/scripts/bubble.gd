@tool
class_name Bubble
extends Node2D
## A creature's membrane, drawn by the game: a see-through film that fills
## from a sac draped over the back into a round bubble. Animations key
## `inflate` (0 draped, 1 full) and `stretch` (squash and stretch). It rides on
## a bone, wobbles on its own, and moves itself in the draw order: over the
## haunch while draped, behind it once full. Its colours live in its shader,
## shaders/bubble.gdshader.
##
## Its shape is two outlines per state, sampled at the same places along the
## membrane: its outer surface (`*_top`) and where it sits on the back
## (`*_base`), in the followed bone's space. tools/creature_rig writes them.

## 0: draped over the back. 1: a full bubble.
@export_range(0.0, 1.0) var inflate := 0.0:
	set(value):
		inflate = value
		_sort()
		queue_redraw()
## 1 keeps its shape. Below 1 it squashes flat and wide (landed on), above 1
## it stretches tall and narrow (springing back).
@export_range(0.3, 2.0) var stretch := 1.0:
	set(value):
		stretch = value
		queue_redraw()
## How much it wobbles on its own: 0 for none.
@export_range(0.0, 3.0) var wobble := 1.0
## The bone it rides on.
@export var follow: NodePath

@export_group("Draw order")
## While draped, it's drawn right after this node, so it lies over the haunch...
@export var draped_after: NodePath
## ...and once fuller than switch_at, right after this one, behind the haunch.
@export var full_after: NodePath
@export var switch_at := 0.3

@export_group("Shape")
@export var draped_top := PackedVector2Array()
@export var draped_base := PackedVector2Array()
@export var full_top := PackedVector2Array()
@export var full_base := PackedVector2Array()

const ROWS := 6   # rows of the film's mesh, from the back to the outer surface

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	var bone := get_node_or_null(follow) as Node2D
	var parent := get_parent() as Node2D
	if bone and parent:
		transform = parent.global_transform.affine_inverse() * bone.global_transform
	queue_redraw()


func _draw() -> void:
	var n := draped_top.size()
	if n < 2 or draped_base.size() != n or full_top.size() != n or full_base.size() != n:
		return
	var shader := material as ShaderMaterial
	if shader:
		shader.set_shader_parameter(&"inflate", inflate)
	# Blend the two shapes, then squash or stretch about the middle of the base.
	var top := PackedVector2Array()
	var base := PackedVector2Array()
	top.resize(n)
	base.resize(n)
	for i in n:
		top[i] = draped_top[i].lerp(full_top[i], inflate)
		base[i] = draped_base[i].lerp(full_base[i], inflate)
	# Squash and stretch about one level line (the base's average height), so the
	# uneven base doesn't put bumps in the top.
	var mid_x := (base[0].x + base[n - 1].x) * 0.5
	var level := 0.0
	for b in base:
		level += b.y / n
	var wide := 1.0 / sqrt(stretch)
	for i in n:
		var u := float(i) / (n - 1)
		var b := base[i]
		var t := top[i]
		# wobble: two slow waves along the outer surface, still at the ends
		var w := sin(PI * u) * wobble * lerpf(3.0, 7.0, inflate)
		t.y += w * (0.6 * sin(TAU * 1.5 * u - 1.3 * _time) + 0.4 * sin(TAU * 2.5 * u + 0.9 * _time))
		t.y = minf(level + (t.y - level) * stretch, b.y)   # never below where it sits
		t.x = mid_x + (t.x - mid_x) * wide
		b.x = mid_x + (b.x - mid_x) * wide
		top[i] = t
		base[i] = b
	# The film's mesh: columns along the membrane, rows from the back to the surface.
	# Each point's colour carries its distance to the outer surface (red) and to the
	# back (green) for the shader's outline, in hundreds of the rig's units, so
	# everything within 100 units of an edge keeps its precision.
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in n:
		var height := base[i].distance_to(top[i])
		var lean_top := _slope_cos(top, i)
		var lean_base := _slope_cos(base, i)
		for r in ROWS + 1:
			var v := float(r) / ROWS
			points.append(base[i].lerp(top[i], v))
			uvs.append(Vector2(float(i) / (n - 1), v))
			colors.append(Color(minf((1.0 - v) * height * lean_top / 100.0, 1.0),
					minf(v * height * lean_base / 100.0, 1.0), 0.0, 1.0))
	for i in n - 1:
		for r in ROWS:
			var a := i * (ROWS + 1) + r
			var c := a + ROWS + 1
			indices.append_array([a, c, a + 1, a + 1, c, c + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors, uvs)


## How upright a line is at point i: 1 where it runs level, near 0 where it's
## steep, so a distance measured straight up becomes one measured across it.
func _slope_cos(line: PackedVector2Array, i: int) -> float:
	var a := line[maxi(i - 1, 0)]
	var b := line[mini(i + 1, line.size() - 1)]
	var d := b - a
	return absf(d.x) / maxf(d.length(), 0.001) if d.length() > 0.001 else 1.0


## Moves itself in its parent's draw order: over the haunch while draped,
## behind it once full.
func _sort() -> void:
	if not is_inside_tree():
		return
	var after := get_node_or_null(draped_after if inflate < switch_at else full_after)
	if after == null or after.get_parent() != get_parent():
		return
	var want := after.get_index() + (1 if get_index() > after.get_index() else 0)
	if get_index() != want:
		get_parent().move_child(self, want)


func _ready() -> void:
	_sort.call_deferred()   # the parent may still be adding its children
