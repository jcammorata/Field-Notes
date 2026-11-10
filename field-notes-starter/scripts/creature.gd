class_name Creature
extends CharacterBody2D
## A creature the kid can figure out. Each species is a scene inherited from
## creature.tscn, with its own pictures, animations and rule nodes (such as
## Eats and Bouncy). It reacts by playing animations by name: "idle",
## "refuse", "eat", "curious", "tell", "squish" and "bounce". Any it lacks
## are skipped.
##
## Tapping its "?" opens its journal page. While it's hungry it shows a tell:
## it turns to look at its food when that's nearby, and after two wrong
## offers it also plays "tell" (the Bubble Toad flicks its tongue). After
## four, the journal shows journal_hint. Hints nudge; they never give the
## answer.

## Sent when the kid taps its "?"; the journal opens on its page.
signal spotted(creature: Creature)
## Sent when the kid tests an idea on it, such as offering a leaf.
signal guess_tested(creature: Creature, fact: StringName, item: ItemData, confirmed: bool)

## Its name in the journal.
@export var display_name := "Creature"
## How it feels. Rules can depend on it: eating makes a hungry creature
## content, and a content Bubble Toad lets the kid bounce on it.
@export var mood: StringName = &"hungry"
## How far from its middle the kid stands to offer it something, in pixels,
## so the item lands at its mouth rather than in its face.
@export var offer_distance := 110.0
## Seconds into "refuse" when it clearly says no; the kid takes the item back.
@export var refuse_answer_time := 0.95

@export_group("Hints")
## Seconds between tells while it's hungry.
@export var tell_every := 2.5
## How far away it notices its food, in pixels. Doubles after two wrong offers.
@export var tell_range := 320.0
## What its journal page adds after four wrong offers.
@export_multiline var journal_hint := ""

## Wrong offers so far.
var misses := 0

@onready var _facing: Node2D = $Facing
@onready var _mouth: Node2D = $Facing/Visual/Mouth
@onready var _anim: AnimationPlayer = $AnimationPlayer
@onready var _question: Control = $Question

var _busy := false       # in the middle of a reaction
var _spotted_frame := -1 # a tap can arrive as a click and a touch; act once
var _tell_clock := 0.0   # counts up to tell_every


func _ready() -> void:
	_play(&"idle")
	_question.gui_input.connect(_on_question_input)
	# The "?" bobs until the creature is understood.
	var tween := create_tween().set_loops()
	var y := _question.position.y
	tween.tween_property(_question, "position:y", y - 8.0, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_question, "position:y", y, 0.8).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	_tell_clock += delta
	if _tell_clock >= tell_every:
		_tell_clock = 0.0
		_show_tell()


## The kinds of idea the kid can test on it, such as [&"eats"].
func facts() -> Array[StringName]:
	var out: Array[StringName] = []
	for child in get_children():
		if child is Eats and not out.has(&"eats"):
			out.append(&"eats")
	return out


## The kid holds out an item. The creature eats it if one of its Eats rules
## lists it, and refuses it otherwise; the kid answers with a happy or a
## puzzled pose. Either way, the journal gets a stamp.
func offer(item: ItemData, kid: Player) -> void:
	if _busy:
		return
	_busy = true
	_face(kid.global_position)
	var eats := _eats(item)
	if eats:
		Backpack.remove(item)
		await _take(item, kid.hand_position())
		kid.answer_offer(true)
		await _play(&"eat")
		mood = &"content"
		_question.hide()
	else:
		misses += 1
		get_tree().create_timer(refuse_answer_time, false).timeout.connect(kid.answer_offer.bind(false))
		await _play(&"refuse")
	_busy = false
	_play(&"idle")
	guess_tested.emit(self, &"eats", item, eats)


## The kid pressed Use with nothing in hand: a curious look.
func greet(kid: Player) -> void:
	if not _busy:
		_face(kid.global_position)
	await react(&"curious")


## Plays one reaction, unless the creature is busy with another.
func react(reaction: StringName) -> void:
	if _busy:
		return
	_busy = true
	await _play(reaction)
	_busy = false
	_play(&"idle")


func _eats(item: ItemData) -> bool:
	for child in get_children():
		if child is Eats and (child as Eats).likes(item):
			return true
	return false


func _face(point: Vector2) -> void:
	_facing.scale.x = 1.0 if point.x >= global_position.x else -1.0


## Plays an animation and waits for it to end. Skipped if this creature
## doesn't have it.
func _play(reaction: StringName) -> void:
	if not _anim.has_animation(reaction):
		return
	_anim.play(reaction)
	if _anim.get_animation(reaction).loop_mode == Animation.LOOP_NONE:
		await _anim.animation_finished


## While hungry, it looks at its food when that's near. After two wrong
## offers it notices from further away and plays "tell" too.
func _show_tell() -> void:
	if _busy or mood != &"hungry":
		return
	var food := _nearest_food(tell_range * (2.0 if misses >= 2 else 1.0))
	if food == Vector2.INF:
		return
	_face(food)
	if misses >= 2:
		react(&"tell")


## Where its nearest food is, lying in the world or in the kid's hand, or
## Vector2.INF if none is within reach.
func _nearest_food(within: float) -> Vector2:
	var spots: Array[Vector2] = []
	for node in get_tree().get_nodes_in_group(&"pickups"):
		var pickup := node as Pickup
		if pickup and _eats(pickup.item):
			spots.append(pickup.global_position)
	for node in get_tree().get_nodes_in_group(&"player"):
		var kid := node as Player
		if kid and Backpack.in_hand and _eats(Backpack.in_hand):
			spots.append(kid.hand_position())
	var best := Vector2.INF
	var best_distance := within
	for spot in spots:
		var distance := spot.distance_to(global_position)
		if distance <= best_distance:
			best = spot
			best_distance = distance
	return best


## The food flies from the kid's hand into the creature's mouth.
func _take(item: ItemData, from: Vector2) -> void:
	var bite := Sprite2D.new()   # a picture that lives for a moment, so it's made here
	bite.texture = item.icon
	bite.scale = Vector2(0.27, 0.27)
	bite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	get_parent().add_child(bite)
	bite.global_position = from
	var tween := bite.create_tween().set_parallel()
	tween.tween_property(bite, "global_position", _mouth.global_position, 0.22).set_ease(Tween.EASE_IN)
	tween.tween_property(bite, "scale", Vector2(0.1, 0.1), 0.22)
	await tween.finished
	bite.queue_free()


func _on_question_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var touch := event as InputEventScreenTouch
	var pressed := (click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) or (touch and touch.pressed)
	if not pressed:
		return
	_question.accept_event()
	if _spotted_frame != Engine.get_process_frames():
		_spotted_frame = Engine.get_process_frames()
		spotted.emit(self)
