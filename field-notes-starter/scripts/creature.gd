class_name Creature
extends CharacterBody2D
## A creature the kid can figure out. Each species is a scene inherited from
## creature.tscn, with its own pictures, animations and rule nodes (such as
## Eats and Bouncy). It reacts by playing animations by name: "idle" (or
## "idle_content" once it's been fed, if it has one), "refuse", "eat", then
## "inflate" the first time it's fed, "curious", "tell", "squish" and
## "bounce". Any it lacks are skipped.
##
## A creature with a tongue also catches living food that comes near while
## it's hungry, such as a glowmoth following the kid's lantern: a double take,
## then the tongue snaps it out of the air, and that counts as a test too.
##
## Tapping its "?" button (LearnButton) opens its journal page. The button
## shows how far the kid is with discovering the creature (a name, a picture,
## what it eats) and pops away once the kid stamps its page "Discovered".
##
## While it's hungry it shows a tell:
## the moment its food comes into sight it turns to it and plays "notice" (a
## quick double take), it keeps turning to look at its food while that's
## nearby, and after two wrong offers it also plays "tell" (the Bubble Toad
## licks its lips). After four, the journal shows journal_hint. Hints nudge;
## they never give the answer.

## Sent when the kid taps its "?"; the journal opens on its page.
signal spotted(creature: Creature)
## Sent when the kid tests an idea on it, such as offering a leaf.
signal guess_tested(creature: Creature, fact: StringName, item: ItemData, confirmed: bool)

## Its name in the journal: the ancients' name for it, which the kid can
## read once they've discovered it.
@export var display_name := "Creature"
## Its sign in the ancients' writing, which is its name: white lines the
## journal tints like a sketch. Its page shows the sign from the first
## meeting, and the name beside it once it's discovered.
@export var symbol: Texture2D
## How it feels. Rules can depend on it: eating makes a hungry creature
## content, and a content Bubble Toad lets the kid bounce on it.
@export var mood: StringName = &"hungry"
## How far from its middle the kid stands to offer it something, in pixels,
## so the item lands at its mouth rather than in its face.
@export var offer_distance := 110.0
## Seconds into "refuse" when it clearly says no; the kid takes the item back.
@export var refuse_answer_time := 0.95
## Seconds into "eat" when the food leaves the kid's hand for its mouth, for
## a creature without a tongue.
@export var take_time := 0.12
## Its tongue, if it catches food with one (the Bubble Toad's): during "eat"
## it reaches the food in the kid's hand and brings it back.
@export var tongue: Tongue
## Its moving pupils, if it has them (the Bubble Toad's). They watch what the
## kid holds out to it, else its food when that's near, else the kid.
@export var gaze: Gaze
## How near the kid has to be for it to keep an eye on them, in pixels.
@export var look_range := 700.0
## How near its mouth living food (a glowmoth) has to come for its tongue to
## catch it, in pixels. Only a creature with a tongue catches.
@export var catch_range := 230.0
## How far its "?" rises once it's fed, in pixels, to clear anything it grows
## (the Bubble Toad's bubble).
@export var question_rise := 0.0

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
@onready var _question: LearnButton = $Question

var _busy := false       # in the middle of a reaction
var _progress_clock := 0.0   # counts up to PROGRESS_EVERY
var _tell_clock := 0.0   # counts up to tell_every
var _food_in_sight := false   # noticed already; it notices again once the food has been gone a while
var _food_gone_for := 0.0

## Seconds its food must be out of sight before it notices it again, so a kid
## stepping in and out of range doesn't set it off over and over.
const NOTICE_AGAIN_AFTER := 2.0
## Seconds between looks at the journal, for the "?" button's pips.
const PROGRESS_EVERY := 0.3

const KID_FACE := Vector2(0.0, -135.0)   # from the kid's feet to their face


func _ready() -> void:
	_play(_idle())
	_question.pressed.connect(func() -> void: spotted.emit(self))
	Journal.discovered.connect(_on_discovered)


func _process(delta: float) -> void:
	if gaze:
		gaze.target = _look_target()
	_notice_food(delta)
	_catch_nearby()
	_tell_clock += delta
	if _tell_clock >= tell_every:
		_tell_clock = 0.0
		_show_tell()
	_progress_clock += delta
	if _progress_clock >= PROGRESS_EVERY:
		_progress_clock = 0.0
		_show_progress()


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
		var food := _food_from(item, kid)
		var was_hungry := mood == &"hungry"
		if _anim.has_animation(&"eat"):
			_anim.play(&"eat")
		if tongue:
			await tongue.catch(food, kid.hands)
		else:
			await get_tree().create_timer(take_time, false).timeout
			await _fly_to_mouth(food)
		kid.answer_offer(true)
		await _after_eating(was_hungry)
	else:
		misses += 1
		get_tree().create_timer(refuse_answer_time, false).timeout.connect(kid.answer_offer.bind(false))
		await _play(&"refuse")
	_busy = false
	_play(_idle())
	guess_tested.emit(self, &"eats", item, eats)


## The food's gone down: the rest of "eat" plays, it's content, and the first
## time it's fed it plays "inflate".
func _after_eating(was_hungry: bool) -> void:
	if _anim.current_animation == &"eat":
		await _anim.animation_finished
	mood = &"content"
	var kid := get_tree().get_first_node_in_group(&"player") as Player
	if kid:
		kid.think(&"ate")
	if question_rise != 0.0:
		_question.rise(question_rise)
	if was_hungry:
		await _play(&"inflate")


## While it's hungry, living food that comes near enough gets caught.
func _catch_nearby() -> void:
	if _busy or mood != &"hungry" or tongue == null:
		return
	var moth := _moth_near_mouth()
	if moth:
		_catch(moth)


## The glowmoth nearest its mouth within catch_range that it eats, or null.
func _moth_near_mouth() -> Glowmoth:
	var best: Glowmoth = null
	var best_distance := catch_range
	for node in get_tree().get_nodes_in_group(Glowmoth.GROUP):
		var moth := node as Glowmoth
		if moth and _eats(moth.kind):
			var distance := moth.global_position.distance_to(_mouth.global_position)
			if distance <= best_distance:
				best = moth
				best_distance = distance
	return best


## A double take, then its tongue snaps the moth out of the air. That's a
## test like an offer, so the journal stamps it.
func _catch(moth: Glowmoth) -> void:
	_busy = true
	var kind := moth.kind
	moth.hold_still()
	_face(moth.global_position)
	await _play(&"notice")
	var was_hungry := mood == &"hungry"
	if _anim.has_animation(&"eat"):
		_anim.play(&"eat")
	await tongue.catch(moth, moth)   # it waits in the air for the tip, then rides it back
	await _after_eating(was_hungry)
	_busy = false
	_play(_idle())
	guess_tested.emit(self, &"eats", kind, true)


## The "?" button's pips: one for each step to discovering it the kid has
## done, once it has a page.
func _show_progress() -> void:
	if not Journal.pages.has(display_name) or Journal.discoveries.has(display_name):
		return
	var steps := Journal.discovery_steps(display_name).values().count(true)
	_question.show_progress(steps, Journal.can_discover(display_name))


func _on_discovered(creature: String) -> void:
	if creature == display_name:
		_question.dismiss()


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
	_play(_idle())


## The idle that fits its mood: "idle_content" once it's been fed, if it has one.
func _idle() -> StringName:
	if mood == &"content" and _anim.has_animation(&"idle_content"):
		return &"idle_content"
	return &"idle"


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


## The moment its food comes into sight while it's hungry (pulled out of the
## backpack, picked up nearby, carried near, or flying near), it turns to it and plays
## "notice", once each time the food appears.
func _notice_food(delta: float) -> void:
	var food := _nearest_food(tell_range * 1.5) if mood == &"hungry" else Vector2.INF
	if food == Vector2.INF:
		_food_gone_for += delta
		if _food_gone_for >= NOTICE_AGAIN_AFTER:
			_food_in_sight = false
		return
	_food_gone_for = 0.0
	if _food_in_sight or _busy:
		return
	_food_in_sight = true
	_face(food)
	react(&"notice")


## What it watches: what the kid holds out to it, else its food when that's
## near (it can't take its eyes off a glowmoth), else the kid, or nothing.
func _look_target() -> Vector2:
	var kid := get_tree().get_first_node_in_group(&"player") as Player
	if kid and kid.is_acting():
		return kid.hand_position()
	var food := _nearest_food(tell_range * 1.5)
	if food != Vector2.INF:
		return food
	if kid and kid.global_position.distance_to(global_position) <= look_range:
		return kid.global_position + KID_FACE
	return Vector2.INF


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


## Where its nearest food is, lying in the world, in the kid's hand or flying
## (a glowmoth), or Vector2.INF if none is within reach.
func _nearest_food(within: float) -> Vector2:
	var spots: Array[Vector2] = []
	for node in get_tree().get_nodes_in_group(&"pickups"):
		var pickup := node as Pickup
		if pickup and _eats(pickup.item):
			spots.append(pickup.global_position)
	for node in get_tree().get_nodes_in_group(Glowmoth.GROUP):
		var moth := node as Glowmoth
		if moth and _eats(moth.kind):
			spots.append(moth.global_position)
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


## The food the kid holds out, as a picture of its own (it lives only a
## moment, so it's made here), right where the kid's hand shows it.
func _food_from(item: ItemData, kid: Player) -> Sprite2D:
	var food := Sprite2D.new()
	food.texture = item.icon
	food.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	food.z_index = kid.hands.z_index
	get_parent().add_child(food)
	food.global_transform = kid.hands.global_transform
	return food


## The food flies from the kid's hand into the creature's mouth.
func _fly_to_mouth(food: Node2D) -> void:
	var tween := food.create_tween().set_parallel()
	tween.tween_property(food, "global_position", _mouth.global_position, 0.22).set_ease(Tween.EASE_IN)
	tween.tween_property(food, "scale", food.scale * 0.4, 0.22)
	await tween.finished
	food.queue_free()

