@tool
class_name Tongue
extends Node2D
## A creature's tongue, drawn by the game from its picture so it can reach
## anywhere: the part by the mouth lies just as drawn, and the rest curves out
## to `target` and back. Its middle stretches (and thins a little) while the
## round tip keeps its size; shorter than drawn, it shows less of its middle
## rather than squeezing it, which would blur it. Where the two parts meet,
## the end of the mouth part fades out and the rest eases into its outline,
## so no seam shows. Animations key `reach` (0: no further out than the
## drawing's root, 1: the tip at the target) and `visible`. catch() aims it
## at food in the kid's hand and brings the food back into the mouth.
##
## tools/creature_rig writes its texture and where its picture lies.

## 0: only the part by the mouth. 1: the middle of the tip at the target.
@export_range(0.0, 1.0) var reach := 0.0:
	set(value):
		reach = value
		queue_redraw()
## The tongue's picture: a CanvasTexture pairing it with its lighting map.
@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
## The bone it rides on.
@export var follow: NodePath
## With no target (such as in the editor), how far the middle of the tip
## goes past where the tongue leaves the head, in the bone's px.
@export var flick_length := 190.0
## How much thinner its middle gets once stretched to twice its drawn length.
@export_range(0.0, 0.5) var thin := 0.15

@export_group("Picture")
## Where the picture's left end lies (inside the mouth, on its middle line),
## in the bone's space.
@export var root := Vector2.ZERO
## Picture px from the left end to where the tongue leaves the head. Up to
## here it always lies as drawn, over the open mouth where the drawing had it.
@export var bend_at := 180.0
## Picture px from the left end to where the round tip starts. From there to
## the end it keeps its size.
@export var tip_from := 330.0

## Where it reaches, in global coordinates. Vector2.INF reaches straight out.
var target := Vector2.INF

const STEP := 8.0          # bone px between the columns of its curved middle
const FADE := 24.0         # picture px over which the part by the mouth fades into the rest
const MATCH := 40.0        # bone px over which the rest eases from the mouth part's edges to its own
const MOST_UP := -110.0    # degrees from straight ahead: it can aim this far up...
const MOST_DOWN := 60.0    # ...and this far down

var _food: Node2D          # what it's catching, then carrying
var _hand: Node2D          # where the food waits until the tip gets there
var _food_scale := Vector2.ONE
var _measured: Texture2D   # the picture its outline was measured on
var _tops := PackedFloat32Array()      # per picture column: the outline's top edge (rows)...
var _bottoms := PackedFloat32Array()   # ...and its bottom edge


func _init() -> void:
	process_priority = 10   # after the AnimationPlayer has posed the bones this frame


func _process(_delta: float) -> void:
	var bone := get_node_or_null(follow) as Node2D
	var parent := get_parent() as Node2D
	if bone and parent:
		transform = parent.global_transform.affine_inverse() * bone.global_transform
	if _food and texture:
		if _hand:
			target = _hand.global_position
			_food.global_transform = _hand.global_transform
		else:
			_food.global_position = to_global(_shape()[1])
			_food.scale = _food_scale * lerpf(0.4, 1.0, reach)
	queue_redraw()


## Catches `food` from `hand` during the creature's "eat": the food stays in
## the hand until the tip gets there, then rides the tip back into the mouth,
## where it's gone. The animation drives the reach; this follows it.
func catch(food: Node2D, hand: Node2D) -> void:
	_food = food
	_hand = hand
	await _until(func() -> bool: return reach >= 0.98, 1.5)   # out to the hand
	_hand = null                                               # caught: it keeps its aim
	_food_scale = food.scale
	await _until(func() -> bool: return reach <= 0.12, 1.5)   # back to the mouth
	_food = null
	food.queue_free()
	target = Vector2.INF


## Waits until `done` returns true, or `limit` seconds of unpaused play have passed.
func _until(done: Callable, limit: float) -> void:
	var waited := 0.0
	while not done.call() and waited < limit:
		await get_tree().process_frame
		if not get_tree().paused:
			waited += get_process_delta_time()


func _draw() -> void:
	if texture == null:
		return
	_measure()
	var size := texture.get_size()
	var mouth_end := _edges_at(bend_at)
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for piece: Array in _shape()[0]:
		var first := points.size()
		for c in piece:
			# c: [point on the middle line, direction along it, picture px from the left,
			# width (1 as drawn), opacity, how far its edges are pulled to the mouth part's]
			# Where this column's outline edges should go (in picture rows), and so where
			# the picture's top and bottom rows go.
			var own := _edges_at(c[2])
			var top_row := 0.0
			var bottom_row := size.y
			if own.y - own.x >= 4.0 and c[5] > 0.0:   # not the thin, rounded ends
				var want := own.lerp(mouth_end, c[5])
				var k := (want.y - want.x) / (own.y - own.x)
				top_row = want.x - own.x * k
				bottom_row = want.x + (size.y - own.x) * k
			var across: Vector2 = (c[1] as Vector2).orthogonal() * float(c[3])
			points.append(c[0] + across * (size.y * 0.5 - top_row))      # the picture's top row
			points.append(c[0] + across * (size.y * 0.5 - bottom_row))   # its bottom row
			uvs.append(Vector2(c[2] / size.x, 0.0))
			uvs.append(Vector2(c[2] / size.x, 1.0))
			var tint := Color(1.0, 1.0, 1.0, c[4])
			colors.append(tint)
			colors.append(tint)
		for i in piece.size() - 1:
			var k := first + i * 2
			indices.append_array([k, k + 2, k + 3, k, k + 3, k + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors, uvs,
			PackedInt32Array(), PackedFloat32Array(), texture.get_rid())


## The tongue in two pieces, drawn in this order: the stretch from the head
## out to the tip, then the part by the mouth on top, its end fading into the
## stretch so they meet without a seam. Each piece is a list of columns
## [point, direction, picture px, width (1 as drawn), opacity] along its
## middle line. With them comes where the middle of the tip is. Everything is
## in its own (the bone's) space.
func _shape() -> Array:
	var size := texture.get_size()
	var bend := root + Vector2(bend_at, 0.0)
	var to_tip := (size.x - tip_from) * 0.5      # from the tip's start to its middle
	var drawn := tip_from - bend_at              # the stretchy part's length as drawn
	# Where it's going: toward the target, or straight out.
	var to := Vector2(flick_length, 0.0)
	if target != Vector2.INF:
		to = to_local(target) - bend
	var aim := clampf(to.angle(), deg_to_rad(MOST_UP), deg_to_rad(MOST_DOWN))
	# It comes out straight and swings toward its aim as it reaches, so it never
	# curls tighter than it is wide.
	var dir := Vector2.from_angle(aim * smoothstep(0.0, 0.7, reach))
	var far := lerpf(to_tip, maxf(to.length(), to_tip), reach)
	var tip_start := bend + dir * (far - to_tip)
	var out := []
	var length := 0.0
	# The stretch: a curve that leaves the head straight and meets the tip head on.
	var span := bend.distance_to(tip_start)
	if span > 0.5:
		var c1 := bend + Vector2.RIGHT * span * 0.45
		var c2 := tip_start - dir * span * 0.45
		var count := clampi(ceili(span / STEP), 2, 48)
		var along := PackedFloat32Array([0.0])
		var at := [bend]
		for i in range(1, count + 1):
			var p := bend.bezier_interpolate(c1, c2, tip_start, float(i) / count)
			along.append(along[i - 1] + p.distance_to(at[i - 1]))
			at.append(p)
		length = along[count]
		var thinning := thin * clampf(length / drawn - 1.0, 0.0, 1.0)
		for i in count + 1:
			var f := along[i] / length
			# Longer than drawn, the picture stretches along it. Shorter, it shows the
			# end of the drawn stretch at its own size: squeezing the picture would blur it.
			var u := lerpf(bend_at, tip_from, f) if length >= drawn else tip_from - length + along[i]
			var way := Vector2.RIGHT if i == 0 else bend.bezier_derivative(c1, c2, tip_start, float(i) / count).normalized()
			if i == count:
				way = dir
			out.append([at[i], way, u, 1.0 - thinning * sin(PI * f), 1.0, _pull(along[i])])
	else:
		out.append([tip_start, dir, tip_from, 1.0, 1.0, 1.0])
	# The round tip, straight on from the stretch at its drawn size.
	var tip_length := size.x - tip_from
	var steps := ceili(tip_length / STEP)
	for i in range(1, steps + 1):
		var d := tip_length * i / steps
		out.append([tip_start + dir * d, dir, tip_from + d, 1.0, 1.0, _pull(length + d)])
	# The part by the mouth, as drawn, running on a little past the bend as it fades out.
	var by_mouth := [[root, Vector2.RIGHT, 0.0, 1.0, 1.0, 0.0], [bend, Vector2.RIGHT, bend_at, 1.0, 1.0, 0.0],
			[bend + Vector2.RIGHT * FADE, Vector2.RIGHT, bend_at + FADE, 1.0, 0.0, 0.0]]
	return [[out, by_mouth], tip_start + dir * to_tip]


## How far a column `along` bone px past the bend has its edges pulled to the
## mouth part's: fully at the bend, easing off to none after MATCH.
func _pull(along: float) -> float:
	return 1.0 - smoothstep(0.0, MATCH, along)


## Where the picture's outline edges are in column `u` (top, bottom), in rows.
func _edges_at(u: float) -> Vector2:
	if _tops.size() < 2:
		return Vector2(0.0, texture.get_size().y)
	var i := clampi(int(u), 0, _tops.size() - 2)
	var f := clampf(u - i, 0.0, 1.0)
	return Vector2(lerpf(_tops[i], _tops[i + 1], f), lerpf(_bottoms[i], _bottoms[i + 1], f))


## Measures where the picture's outline is in each of its columns (once per
## picture), so the stretch can meet the part by the mouth edge to edge: the
## drawn tongue is a little thinner in its middle than near its tip.
func _measure() -> void:
	if _measured == texture:
		return
	_measured = texture
	_tops.clear()
	_bottoms.clear()
	var source := texture
	if source is CanvasTexture:
		source = (source as CanvasTexture).diffuse_texture
	var image := source.get_image() if source else null
	if image == null:
		return
	if image.is_compressed():
		image.decompress()
	for u in image.get_width():
		var top := -1.0
		var bottom := -1.0
		for v in image.get_height():
			if image.get_pixel(u, v).a >= 0.5:
				if top < 0.0:
					top = v
				bottom = v + 1.0
		if top < 0.0:   # an empty column
			top = image.get_height() * 0.5
			bottom = top
		_tops.append(top)
		_bottoms.append(bottom)
