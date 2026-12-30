extends Area2D
## The kid's reach. When Use is pressed, the kid acts on the nearest thing in
## reach: bends down for an item (held_item.gd runs that), holds out the item
## in hand to a creature, or uses anything else with a use() method, which
## decides what happens: on a glow flower a leaf covers it and otherwise the
## kid slaps it; on a zipline a rope mends it, and then the kid rides it.
## With nothing in hand, a creature just looks curious. Use does nothing
## while the kid is busy, such as riding.

@onready var _kid: Player = get_parent()

var _busy := false   # still finishing the last action


func _physics_process(_delta: float) -> void:
	if _busy or _kid.is_acting() or not Input.is_action_just_pressed("use"):
		return
	var target := _nearest()
	if target == null:
		return
	_busy = true
	if target is Pickup:
		await _kid.hands.pick_up(target as Pickup)
	elif target is Creature:
		var creature := target as Creature
		if Backpack.in_hand and _kid.is_on_floor():
			_kid.start_action(&"offer", creature.global_position)
			await _make_room(creature)
			await creature.offer(Backpack.in_hand, _kid)
			_kid.end_action()
		else:
			await creature.greet(_kid)
	else:
		var usable: Variant = target   # a glow flower, a zipline: anything with use(kid)
		await usable.use(_kid)
	_busy = false


## Steps the kid back if they're closer than the creature's offer_distance, a
## little each physics frame (half a second at most), stopping at walls.
func _make_room(creature: Creature) -> void:
	var away := signf(_kid.global_position.x - creature.global_position.x)
	if away == 0.0:
		away = -1.0
	for i in 30:
		var gap := creature.offer_distance - absf(_kid.global_position.x - creature.global_position.x)
		if gap <= 0.0:
			return
		var step := minf(gap, Player.STEP_BACK_SPEED * get_physics_process_delta_time())
		if _kid.move_and_collide(Vector2(away * step, 0.0)):
			return   # a wall
		await get_tree().physics_frame


## The pickup, creature or other usable thing in reach that's closest, or null.
func _nearest() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	var things: Array = get_overlapping_areas() + get_overlapping_bodies()
	for thing: Node2D in things:
		if thing is Pickup or thing is Creature or thing.has_method(&"use"):
			var distance := thing.global_position.distance_to(global_position)
			if distance < best_distance:
				best = thing
				best_distance = distance
	return best
