class_name NameReveal
extends Control
## The moment the kid first meets a creature by tapping its "?": the world
## dims around it, "New creature!" appears, and the creature's sign in the
## ancients' writing sketches itself in glowing light where its "?" was. The
## kid can't read the sign yet: its name is what discovering the creature
## earns. Then the journal opens on the creature's page and the sign
## flies onto it, cooling from light into pencil at the top of the page. The
## game stays paused while it plays.

const SPARKLE := preload("res://scenes/sparkle.tscn")
## Seconds the sign stays before it goes into the journal.
const HOLD := 1.6

## The journal page the sign is carried onto.
@export var page: JournalPage

@onready var _spotlight: TextureRect = $Spotlight
@onready var _kicker: Label = $Kicker
@onready var _sign: CreatureSign = $Sign
@onready var _light: Color = _sign.ink
@onready var _sign_size: Vector2 = _sign.size

## Whether the reveal is playing.
var playing := false


func _ready() -> void:
	hide()
	Journal.met.connect(_on_met)


func _on_met(creature: Creature) -> void:
	var title := creature.display_name
	if not Journal.introduced.has(title):
		Journal.introduced.append(title)
	playing = true
	get_tree().paused = true
	# The spotlight on the creature. The sign takes the place of its "?" (hidden
	# while this plays), with "New creature!" above, all kept on screen.
	var middle := _middle_of(creature)
	_spotlight.position = middle - _spotlight.size / 2.0
	var button := creature.get_node_or_null(^"Question") as Control
	var spot := middle + Vector2(0.0, -150.0)
	if button:
		spot = button.get_global_transform_with_canvas() * (button.size / 2.0)
		button.visible = false
	var screen := get_viewport_rect().size
	_sign.size = _sign_size
	_sign.ink = _light
	_sign.glow = 1.0
	var bottom := spot.y + 48.0   # it ends where the "?" did
	_sign.position = Vector2(clampf(spot.x - _sign_size.x / 2.0, 24.0, screen.x - _sign_size.x - 24.0),
			clampf(bottom - _sign_size.y, _kicker.size.y + 8.0, screen.y - _sign_size.y - 8.0))
	_sign.show_sign(creature.symbol, false)
	_kicker.position = Vector2(_sign.position.x + (_sign_size.x - _kicker.size.x) / 2.0, _sign.position.y - _kicker.size.y)
	_kicker.modulate.a = 0.0
	_spotlight.modulate.a = 0.0
	show()
	var dim := create_tween()
	dim.tween_property(_spotlight, "modulate:a", 1.0, 0.35)
	dim.parallel().tween_property(_kicker, "modulate:a", 1.0, 0.3).set_delay(0.15)
	await dim.finished
	await _sign.draw_in(1.1)
	_sparkle(_sign.position + _sign_size / 2.0)
	await get_tree().create_timer(HOLD).timeout
	# Into the journal: the page opens behind, and the sign flies onto it,
	# cooling from light into pencil.
	page.open(title)
	page.hide_sign()
	await get_tree().process_frame   # the page lays itself out first
	await get_tree().process_frame
	var target := page.sign_rect()
	var fly := create_tween().set_parallel()
	fly.tween_property(_spotlight, "modulate:a", 0.0, 0.25)
	fly.tween_property(_kicker, "modulate:a", 0.0, 0.2)
	fly.tween_property(_sign, "position", target.position, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	fly.tween_property(_sign, "size", target.size, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	fly.tween_property(_sign, "ink", page.sign_ink(), 0.6)
	fly.tween_property(_sign, "glow", 0.0, 0.5)
	await fly.finished
	page.show_sign()
	if button and not Journal.discoveries.has(title):
		button.visible = true   # back over the creature, for when the kid closes the journal
	hide()
	playing = false


## The middle of the creature's body, on screen.
func _middle_of(creature: Creature) -> Vector2:
	var body := creature.get_node_or_null(^"Shape") as Node2D
	return (body if body else creature).get_global_transform_with_canvas().origin


func _sparkle(at: Vector2) -> void:
	for offset: Vector2 in [Vector2(-90.0, 10.0), Vector2.ZERO, Vector2(90.0, -10.0)]:
		var burst := SPARKLE.instantiate() as Node2D
		add_child(burst)
		burst.position = at + offset
