@tool
class_name Pickup
extends Area2D
## An item lying in the world. When the kid presses Use beside it, the kid
## bends down for it and it flies into the kid's hand (held_item.gd runs
## that). Choose its item in the Inspector; its picture shows in the editor
## too.

## The item this is, such as items/leaf.tres.
@export var item: ItemData:
	set(value):
		item = value
		queue_redraw()
## How big its picture is drawn, in pixels.
@export var size := 40.0:
	set(value):
		size = value
		queue_redraw()

var _bob := 0.0   # the picture's gentle bob, so it catches the eye


func _ready() -> void:
	add_to_group(&"pickups")   # creatures look for their food among these
	if Engine.is_editor_hint():
		return
	var tween := create_tween().set_loops()
	tween.tween_method(_set_bob, 0.0, -5.0, 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_method(_set_bob, -5.0, 0.0, 0.9).set_trans(Tween.TRANS_SINE)


func _draw() -> void:
	if item and item.icon:
		var box := Vector2(size, size)
		draw_texture_rect(item.icon, Rect2(Vector2(-size / 2.0, -size / 2.0 + _bob), box), false)


## Flies into the kid's hand (a moving target, so the flight follows it),
## then disappears.
func collect(hand: Node2D) -> void:
	set_deferred("monitorable", false)   # can't be picked up twice
	remove_from_group(&"pickups")
	var start := global_position
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		global_position = start.lerp(hand.global_position, t)
		scale = Vector2.ONE * lerpf(1.0, 0.8, t), 0.0, 1.0, 0.14)
	await tween.finished
	queue_free()


## The kid's pack has no room for it: it hops toward the pack, bounces off
## and lands back where it lay.
func bounce_off(pack: Node2D) -> void:
	var start := global_position
	var tween := create_tween()
	tween.tween_method(func(t: float) -> void:
		global_position = start.lerp(pack.global_position, 0.75 * t)
		scale = Vector2.ONE * lerpf(1.0, 0.85, t), 0.0, 1.0, 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", start, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.25)
	await tween.finished


func _set_bob(value: float) -> void:
	_bob = value
	queue_redraw()
