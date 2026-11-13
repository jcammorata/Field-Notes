class_name GlowFlower
extends Area2D
## A glowing flower that glowmoths circle: the brightest light around. A tap,
## or the kid slapping it (Use with nothing that fits), makes it flinch shut
## for a moment. Use with something that can cover it, such as a leaf, lays
## that over it, and then it stays dark. While it's shut its Glow (what moths
## go by) and its light are out. It sits on physics layer 2, so the kid's
## Interactor finds it.

const SPARKLE := preload("res://scenes/sparkle.tscn")

## What can cover it, such as items/leaf.tres.
@export var covers: Array[ItemData] = []
## Seconds a slap or a tap keeps it shut. Keep it under a glowmoth's
## settle_time (1.2 s), or a slap alone sends the moths to the kid's lantern:
## that's the puzzle's easy setting, if playtests show it's too hard.
@export var flinch_time := 0.8
## Seconds after it opens again before it can flinch shut again.
@export var flinch_rest := 1.2
## How far from the middle of its head the kid stands to slap it, in px, so
## the hand lands on the petals.
@export var slap_distance := 64.0

## What's covering it, or null.
var covered: ItemData

@onready var _head: Node2D = $Head
@onready var _open: CanvasItem = $Head/Open
@onready var _shut: CanvasItem = $Head/Shut
@onready var _cover: Sprite2D = $Head/Cover
@onready var _light: PointLight2D = $Head/Light
@onready var _glow: Glow = $Head/Glow
@onready var _tap: Control = $Tap
@onready var _full_light: float = _light.energy

var _resting := 0.0      # seconds until it can flinch shut again
var _tap_frame := -1     # a tap can arrive as a click and a touch; act once
var _light_tween: Tween
var _recoil_tween: Tween


func _ready() -> void:
	_tap.gui_input.connect(_on_tap_input)
	# A gentle sway, so it looks alive.
	var sway := create_tween().set_loops()
	sway.tween_property(_head, "rotation", 0.05, 1.6).set_trans(Tween.TRANS_SINE)
	sway.tween_property(_head, "rotation", -0.05, 1.6).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	_resting = maxf(0.0, _resting - delta)


## The kid pressed Use in front of it. Holding something that covers it, the
## kid lays that over it; otherwise the kid walks up and slaps it.
func use(kid: Player) -> void:
	if not kid.is_on_floor():
		return
	var item := Backpack.in_hand
	if covered == null and item and covers.has(item):
		covered = item   # at once, so a second press can't cover it twice
		if not await kid.hands.put(item, _cover):
			covered = null   # the kid's hand was busy
			return
		_cover.texture = item.icon
		_cover.show()
		_set_shut(true)
		_wiggle()
	else:
		await kid.slap(_head.global_position, slap_distance)
		flinch(kid.global_position.x)
		await kid.finish_action()


## A tap, or a slap from a kid standing at from_x: it flinches shut for a
## moment (bending away from the kid's hand, if slapped) and opens again.
## Right after that, or while it's covered, it only wiggles.
func flinch(from_x := NAN) -> void:
	_wiggle()
	if not is_nan(from_x):
		_recoil(1.0 if global_position.x >= from_x else -1.0)
	if covered or _resting > 0.0:
		return
	_resting = flinch_time + flinch_rest
	_set_shut(true)
	_puff(0.0 if is_nan(from_x) else signf(from_x - global_position.x))
	await get_tree().create_timer(flinch_time, false).timeout
	if covered == null:
		_set_shut(false)
		_wiggle()


## Shows it shut (dark, petals closed) or open (glowing).
func _set_shut(shut: bool) -> void:
	_open.visible = not shut
	_shut.visible = shut
	_glow.lit = not shut
	if _light_tween:
		_light_tween.kill()
	_light_tween = create_tween()
	_light_tween.tween_property(_light, "energy", 0.0 if shut else _full_light, 0.12 if shut else 0.35)


## A puff of its light as it snaps shut, on the side it was slapped from
## (side: -1 left, 1 right, 0 the middle, for a tap).
func _puff(side: float) -> void:
	var burst := SPARKLE.instantiate() as CPUParticles2D
	burst.modulate = Color(0.75, 1.0, 0.95)
	get_parent().add_child(burst)
	burst.global_position = _head.global_position + Vector2(side * 24.0, 0.0)


## The whole flower bends away from a slap (way: 1 to the right, -1 to the
## left), swings back past upright and settles.
func _recoil(way: float) -> void:
	if _recoil_tween:
		_recoil_tween.kill()
	_recoil_tween = create_tween()
	_recoil_tween.tween_property(self, "rotation", way * 0.28, 0.06).set_ease(Tween.EASE_OUT)
	_recoil_tween.tween_property(self, "rotation", -way * 0.08, 0.2).set_trans(Tween.TRANS_SINE)
	_recoil_tween.tween_property(self, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_SINE)


## A quick squash and spring back.
func _wiggle() -> void:
	var tween := create_tween()
	tween.tween_property(_head, "scale", Vector2(1.15, 0.85), 0.06)
	tween.tween_property(_head, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_tap_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var touch_event := event as InputEventScreenTouch
	var pressed := (click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) \
			or (touch_event and touch_event.pressed)
	if not pressed:
		return
	_tap.accept_event()
	if _tap_frame != Engine.get_process_frames():
		_tap_frame = Engine.get_process_frames()
		flinch()
