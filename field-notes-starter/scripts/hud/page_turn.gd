class_name PageTurn
extends Control
## Turns a page of the journal like a real book: the page on one side lifts
## at its outer edge, folds over the spine (its edge rising toward you as it
## stands up), and lands on the other side, while the next spread shows
## underneath. A soft shadow runs ahead of the turning edge.
##
## It works from a picture of the spread taken just before the turn, so the
## page turning away keeps the kid's drawing on it (Flap), and the page it
## lands on stays as it was until covered (Still). The back of the turning
## page is plain paper; the new page's own marks show as it settles. While a
## page turns, nothing underneath can be tapped.

## The paper of the turning page's back.
@export var paper := Color(0.953, 0.906, 0.812)
## Seconds a turn takes, not counting the moment it settles.
@export var turn_time := 0.55

const LIFT := 0.07    # how much taller the turning page's edge looks at its highest, as a share of its height
const SHADOW := 44.0  # how far the shadow reaches past the turning edge at its widest, in px

@onready var _still: TextureRect = $Still
@onready var _shadow: Polygon2D = $Shadow
@onready var _flap: Polygon2D = $Flap

## Whether a page is turning.
var busy := false

var _forward := true
var _spine := 0.0
var _width := 0.0
var _top := 0.0
var _height := 0.0
var _front: ImageTexture


func _ready() -> void:
	hide()


## Turns the page over the spread made of `left` and `right` (the two pages'
## rects on screen): forward, the right page turns over to the left, as in a
## book; back, the left page turns to the right. `swap` is called once the old
## spread is covered, to put the new one underneath.
func turn(forward: bool, left: Rect2, right: Rect2, swap: Callable) -> void:
	if busy:
		return
	var shot := get_viewport().get_texture().get_image()
	var lifting := right if forward else left
	var staying := left if forward else right
	var pixels := Vector2(shot.get_size()) / get_viewport_rect().size if shot else Vector2.ZERO
	var whole := Rect2i(Vector2i.ZERO, shot.get_size()) if shot else Rect2i()
	var lift_px := _in_pixels(lifting, pixels)
	var stay_px := _in_pixels(staying, pixels)
	if not lift_px.has_area() or not whole.encloses(lift_px) or not whole.encloses(stay_px):
		swap.call()   # no picture of the spread to turn (it isn't on screen): just change pages
		return
	busy = true
	_front = ImageTexture.create_from_image(shot.get_region(lift_px))
	_still.texture = ImageTexture.create_from_image(shot.get_region(stay_px))
	_still.position = staying.position - global_position
	_still.size = staying.size
	_forward = forward
	_spine = (left.end.x + right.position.x) / 2.0 - global_position.x
	_width = lifting.size.x
	_top = lifting.position.y - global_position.y
	_height = lifting.size.y
	_still.show()
	_shadow.show()
	_flap.modulate.a = 1.0
	_place(0.0)
	show()
	swap.call()
	var tween := create_tween()
	tween.tween_method(_place, 0.0, PI, turn_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	# The page has landed: the new page's marks show through as it settles.
	_still.hide()
	_shadow.hide()
	var settle := create_tween()
	settle.tween_property(_flap, "modulate:a", 0.0, 0.16)
	await settle.finished
	hide()
	busy = false


## The turning page at angle theta: 0 lying flat where it started, PI/2
## standing up on the spine, PI lying flat on the other side.
func _place(theta: float) -> void:
	var side := 1.0 if _forward else -1.0   # where it starts, from the spine
	var edge := _spine + cos(theta) * _width * side
	var rise := sin(theta) * _height * LIFT
	_flap.polygon = PackedVector2Array([Vector2(_spine, _top), Vector2(edge, _top - rise),
			Vector2(edge, _top + _height + rise), Vector2(_spine, _top + _height)])
	var face_up := theta < PI / 2.0
	if face_up:
		var w := float(_front.get_width())
		var h := float(_front.get_height())
		var inner := 0.0 if _forward else w   # the picture's edge at the spine
		_flap.texture = _front
		_flap.uv = PackedVector2Array([Vector2(inner, 0.0), Vector2(w - inner, 0.0), Vector2(w - inner, h), Vector2(inner, h)])
		_flap.color = Color.WHITE
	else:
		_flap.texture = null
		_flap.color = paper
	# Darker as it stands up, turned away from the light, and darker at the spine.
	var light := 1.0 - 0.32 * sin(theta)
	var spine_light := light * 0.86
	_flap.vertex_colors = PackedColorArray([Color(spine_light, spine_light, spine_light), Color(light, light, light),
			Color(light, light, light), Color(spine_light, spine_light, spine_light)])
	# The shadow, on the page below, just past the turning edge.
	var away := signf(edge - _spine)
	if away == 0.0:
		away = side
	var reach := SHADOW * sin(theta)
	var dark := Color(0.0, 0.0, 0.0, 0.3 * sin(theta))
	var clear := Color(0.0, 0.0, 0.0, 0.0)
	_shadow.polygon = PackedVector2Array([Vector2(edge, _top), Vector2(edge + away * reach, _top),
			Vector2(edge + away * reach, _top + _height), Vector2(edge, _top + _height)])
	_shadow.vertex_colors = PackedColorArray([dark, clear, clear, dark])


func _in_pixels(rect: Rect2, pixels: Vector2) -> Rect2i:
	return Rect2i(Vector2i((rect.position * pixels).round()), Vector2i((rect.size * pixels).round()))
