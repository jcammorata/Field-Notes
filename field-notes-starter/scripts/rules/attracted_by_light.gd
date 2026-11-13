class_name AttractedByLight
extends Node
## A rule: its creature goes to the brightest light it can see (a Glow), such
## as a glow flower or the kid's lantern. When another light becomes the
## brightest, because its own went dark or a brighter one came near, it makes
## up its mind for settle_time seconds before switching. So a light that's
## dark only for a moment, like a tapped glow flower's flinch, tempts it
## without pulling it away. The creature asks this rule where to go (light),
## and what's tempting it and how much (tempting, pull).

## How far away it can see a light, in pixels.
@export var sight := 520.0
## Once it's going to a light, how far that light can get before it loses
## track of it, in pixels, so a moth following the lantern keeps up when the
## kid runs or bounces.
@export var follow_range := 900.0
## Seconds another light must stay the brightest before it switches.
@export var settle_time := 1.2

## The light it's going to, or null while it can't see one.
var light: Glow
## The light that's become the brightest it can see, but not for settle_time
## yet, or null.
var tempting: Glow
## How far through settle_time it is: 0 to 1.
var pull := 0.0

var _waited := 0.0


## Looks around from `from` (the creature's position). Call it every frame.
func update(from: Vector2, delta: float) -> void:
	if light and (not is_instance_valid(light) or from.distance_to(light.global_position) > follow_range):
		light = null
	var best := brightest(from)
	if best == null or best == light:
		_stop_waiting()
	elif light == null:
		light = best   # nothing to give up, so it goes at once
		_stop_waiting()
	else:
		if best != tempting:
			tempting = best
			_waited = 0.0
		_waited += delta
		pull = clampf(_waited / settle_time, 0.0, 1.0)
		if _waited >= settle_time:
			light = best
			_stop_waiting()


## The brightest lit Glow it can see from `from` (the nearest of equals), or
## null. The light it's already going to counts while it's lit and within
## follow_range.
func brightest(from: Vector2) -> Glow:
	var best: Glow = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(Glow.GROUP):
		var glow := node as Glow
		if glow == null or not glow.lit:
			continue
		var distance := from.distance_to(glow.global_position)
		if distance > (follow_range if glow == light else sight):
			continue
		if best == null or glow.brightness > best.brightness \
				or (glow.brightness == best.brightness and distance < best_distance):
			best = glow
			best_distance = distance
	return best


## The nearest lit light within `within` of `from`, other than the one it's
## going to: one it might dip toward. Null if there's none.
func other_near(from: Vector2, within: float) -> Glow:
	var near: Glow = null
	var near_distance := within
	for node in get_tree().get_nodes_in_group(Glow.GROUP):
		var glow := node as Glow
		if glow == null or glow == light or not glow.lit:
			continue
		var distance := from.distance_to(glow.global_position)
		if distance <= near_distance:
			near = glow
			near_distance = distance
	return near


func _stop_waiting() -> void:
	tempting = null
	_waited = 0.0
	pull = 0.0
