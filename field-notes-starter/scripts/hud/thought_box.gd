class_name ThoughtBox
extends Control
## The kid's thoughts: a short line in a thought bubble above their head,
## drawn like a quick sketch in the journal: paper inside, an ink outline that
## wobbles (gone over twice, like pencil), and a trail of little sketched
## circles down to the kid, so it reads as thinking, not talking. The outline
## "boils" a little, redrawn a few times a second the way hand-drawn lines
## are in animation. Something in the world calls Player.think() with a key,
## and this shows that key's line once, for a few seconds. It never stops
## play, can't be tapped, and waits while the journal is open.
##
## Thoughts point at what to look at, never at the answer, and the game still
## works for a kid who can't read them yet.

## Every thought the kid can have: key -> its line. Edit the words here.
@export var lines := {
	&"refused": "Hmm, doesn't seem to like that... maybe something else?",
	&"ate": "It ate it! So that's what it eats!",
	&"moth_to_lantern": "Did that moth just fly toward my lantern?",
	&"moths_to_light": "It closed! And the moths came toward my light...",
	&"too_high": "Too high... I need a boost.",
	&"way_home": "Too high to climb back up... how will I get home?",
	&"broken_line": "This old line has snapped... I need something to mend it.",
	&"mended": "Mended! I can ride it back to the doorway.",
}
## Seconds a thought stays up, plus a little more for each letter.
@export var stay := 2.4
@export var per_letter := 0.03
## How far above the kid's feet the bubbles end, in px.
@export var above := 190.0
## The room around the words inside the bubble, in px.
@export var padding := Vector2(34.0, 22.0)
@export var paper := Color(0.98, 0.95, 0.88, 0.97)
@export var ink := Color(0.13, 0.1, 0.08)
## How far the outline wanders from a smooth shape, in px.
@export var wobble := 4.5
## Seconds between redraws of the wobble, so the line boils; 0 keeps it still.
@export var boil := 0.13

const SIDES := 5.0   # how square the bubble is: 2 is an oval, higher is boxier

@onready var _box: Control = $Box
@onready var _words: Label = %Words

var _kid: Player
var _said := {}             # keys already thought, so each shows once
var _tween: Tween
var _bubble := Rect2()      # where the bubble is on screen
var _head := Vector2.ZERO   # the kid's head on screen, where the trail leads
var _rise := 0.0            # px it still has to drift up while appearing
var _boil_frame := 0        # which of three wobbles is drawn now
var _boil_clock := 0.0


func _ready() -> void:
	hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_find_kid()


func _process(delta: float) -> void:
	if _kid == null:
		_find_kid()
	if not visible:
		return
	if boil > 0.0:
		_boil_clock += delta
		if _boil_clock >= boil:
			_boil_clock = 0.0
			_boil_frame = (_boil_frame + 1) % 3
	if is_instance_valid(_kid):
		_follow()


## Shows a line above the kid now (any words, not just the ones in `lines`).
func say(text: String) -> void:
	_words.text = text
	_box.reset_size()
	if _tween:
		_tween.kill()
	modulate.a = 0.0
	_rise = 10.0
	show()
	_follow()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.2)
	_tween.parallel().tween_property(self, "_rise", 0.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(stay + per_letter * text.length())
	_tween.tween_property(self, "modulate:a", 0.0, 0.35)
	_tween.tween_callback(hide)


func _find_kid() -> void:
	_kid = get_tree().get_first_node_in_group(&"player") as Player
	if _kid and not _kid.thinks.is_connected(_on_thinks):
		_kid.thinks.connect(_on_thinks)


func _on_thinks(about: StringName) -> void:
	if _said.has(about) or not lines.has(about):
		return
	_said[about] = true
	say(lines[about])


## Keeps the bubble above the kid's head, on screen, with the words in it.
func _follow() -> void:
	var head := _kid.get_global_transform_with_canvas() * Vector2(0.0, -above)
	var screen := get_viewport_rect().size
	var bubble_size := _box.size + padding * 2.0
	var at := Vector2(head.x - bubble_size.x / 2.0, head.y - 72.0 - bubble_size.y + _rise)   # room for the trail
	at.x = clampf(at.x, 12.0, screen.x - bubble_size.x - 12.0)
	at.y = clampf(at.y, 12.0, screen.y - bubble_size.y - 12.0)
	_bubble = Rect2(at, bubble_size)
	_box.position = at + padding
	_head = head
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + _boil_frame
	var middle := _bubble.get_center()
	var half := _bubble.size / 2.0
	var outline := _sketch(middle, half, SIDES, wobble, rng)
	draw_colored_polygon(outline, paper)
	_ink(outline, ink, 3.0)
	# Gone over a second time, a little off, like a pencil line.
	_ink(_sketch(middle + Vector2(1.5, -1.0), half - Vector2(1.5, 1.5), SIDES, wobble, rng), Color(ink, 0.4), 1.5)
	# A trail of little circles from the bubble down to the kid's head.
	var from := Vector2(clampf(_head.x, _bubble.position.x + 40.0, _bubble.end.x - 40.0), _bubble.end.y + 4.0)
	for i in 3:
		var t := (i + 1) / 4.0
		var r := lerpf(10.0, 4.5, t)
		var dot := _sketch(from.lerp(_head, t), Vector2(r, r), 2.0, r * 0.12, rng)
		draw_colored_polygon(dot, paper)
		_ink(dot, ink, 2.0)


## A closed wobbly outline around `middle`: a rounded box (`sides`: 2 is an
## oval) whose edge wanders in and out by up to `amount` px, smoothly.
func _sketch(middle: Vector2, half: Vector2, sides: float, amount: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var phase := Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
	var points := PackedVector2Array()
	var count := 96
	for i in count:
		var a := TAU * i / count
		var c := cos(a)
		var s := sin(a)
		var edge := Vector2(signf(c) * pow(absf(c), 2.0 / sides) * half.x, signf(s) * pow(absf(s), 2.0 / sides) * half.y)
		var wander := 0.6 * sin(a * 3.0 + phase.x) + 0.3 * sin(a * 7.0 + phase.y) + 0.2 * sin(a * 13.0 + phase.z)
		points.append(middle + edge + edge.normalized() * wander * amount)
	return points


func _ink(points: PackedVector2Array, color: Color, width: float) -> void:
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, color, width, true)
