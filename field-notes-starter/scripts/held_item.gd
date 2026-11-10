class_name HeldItem
extends Sprite2D
## The item in the kid's hand: the one the kid will offer. It also runs the
## item's trips in and out of the pack. Picking something up puts what was in
## hand into the pack, and choosing another item in the backpack bar swaps
## them. Whatever goes into the pack arcs in, shrinking, with a sparkle and a
## bounce of the pack's flap.

const SPARKLE := preload("res://scenes/sparkle.tscn")
## Seconds into the kid's "pick_up" animation when the hand reaches the ground.
const GRAB_TIME := 0.25
## Seconds into the kid's "stow" animation when the hand reaches the pack.
const STOW_TIME := 0.2

@onready var _kid: Player = owner
@onready var _pack: Node2D = owner.get_node("Facing/Rig/Skeleton/Hips/Torso/PackOpening")
@onready var _flap: Node2D = owner.get_node("Facing/Rig/Flap")
@onready var _flap_rest: Vector2 = _flap.position

var _busy := false   # an item is on its way in or out


func _ready() -> void:
	Backpack.changed.connect(_sync)
	Backpack.held.connect(_on_held)
	_sync()


## Picks up an item lying in the world: the kid bends down for it, and
## whatever was in hand goes into the pack first.
func pick_up(pickup: Pickup) -> void:
	if _busy or Backpack.is_full() or pickup.item == null:
		return
	_busy = true
	var item := pickup.item
	_kid.start_action(&"pick_up", pickup.global_position)
	if Backpack.in_hand:
		_into_pack(Backpack.in_hand)   # runs alongside the bend
	texture = null
	await get_tree().create_timer(GRAB_TIME, false).timeout
	_sparkle(pickup.global_position)
	await pickup.collect(self)
	Backpack.add(item)
	texture = item.icon
	await _rest_of_action()
	_busy = false


## The bar put another item in hand: the kid reaches back to the pack, puts
## the old one in and takes the new one out.
func _on_held(item: ItemData, previous: ItemData) -> void:
	if _busy or _kid.is_acting():
		_sync()
		return
	_busy = true
	_kid.start_action(&"stow", _kid.global_position + Vector2(_kid.facing.scale.x, 0.0))
	await get_tree().create_timer(STOW_TIME, false).timeout
	if previous:
		texture = null
		await _into_pack(previous)
	await _fly(item, _pack.global_position, self, 0.2, 0.1, 0.27)
	texture = item.icon
	await _rest_of_action()
	_busy = false
	_sync()


## Waits for the kid's action animation to finish, then frees the kid.
func _rest_of_action() -> void:
	var rest := _kid.anim.current_animation_length - _kid.anim.current_animation_position
	if rest > 0.0:
		await get_tree().create_timer(rest, false).timeout
	_kid.end_action()


## Arcs an item from the hand into the pack, shrinking, then a sparkle and a
## bounce of the flap.
func _into_pack(item: ItemData) -> void:
	await _fly(item, global_position, _pack, 0.32, 0.27, 0.08)
	_sparkle(_pack.global_position)
	_bounce_flap()


## A picture of the item flying along an arc to a node that may be moving.
func _fly(item: ItemData, from: Vector2, to: Node2D, seconds: float, from_scale: float, to_scale: float) -> void:
	var bit := Sprite2D.new()   # lives for a moment, so it's made here
	bit.texture = item.icon
	bit.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bit.z_index = 5
	_kid.get_parent().add_child(bit)
	bit.global_position = from
	var tween := bit.create_tween()
	tween.tween_method(func(t: float) -> void:
		var end := to.global_position
		var top := (from + end) / 2.0 + Vector2(0.0, -50.0)
		bit.global_position = from.lerp(top, t).lerp(top.lerp(end, t), t)
		bit.scale = Vector2.ONE * lerpf(from_scale, to_scale, t), 0.0, 1.0, seconds)
	await tween.finished
	bit.queue_free()


func _sparkle(at: Vector2) -> void:
	var burst := SPARKLE.instantiate() as Node2D
	_kid.get_parent().add_child(burst)
	burst.global_position = at


## One bounce of the pack's flap.
func _bounce_flap() -> void:
	var tween := _flap.create_tween()
	tween.tween_property(_flap, "position", _flap_rest + Vector2(0.0, -45.0), 0.08).set_ease(Tween.EASE_OUT)
	tween.tween_property(_flap, "position", _flap_rest, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _sync() -> void:
	if not _busy:
		texture = Backpack.in_hand.icon if Backpack.in_hand else null
