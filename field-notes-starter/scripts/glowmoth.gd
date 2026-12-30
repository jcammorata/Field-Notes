class_name Glowmoth
extends Node2D
## A glowmoth: a small glowing creature that flies to the brightest light it
## can see and circles it (its AttractedByLight rule picks the light). Now
## and then it dips toward a dimmer light close by and comes back, and while
## another light is tempting it (because its own went dark), it swoops part
## of the way there.
##
## It's a creature, not an item, so the kid can't pick it up: a tap, or the
## kid jumping into it, makes it flit away and come back. A hungry creature
## that eats glowmoths catches one that comes near; hold_still() keeps it in
## place for the tongue.
##
## Its kind gets a card on the journal's pages once the kid has met one on
## purpose: tapped it, or had moths follow the lantern (bumping into one in a
## jump only startles it). The card flies from the moth into the journal
## button, so kids see they've found something they could guess with. Seeing
## moths isn't enough; noticing them is the kid's own discovery. Until then, a
## tap on a moth always reaches it; after that, taps on moths circling
## another light (a glow flower) pass through to the flower behind them.
##
## Glowmoths have no journal page of their own yet, so for now they're a
## small scene of their own rather than a Creature.

## Every glowmoth is in this group, for the creatures that eat them.
const GROUP := &"glowmoths"

## What kind of creature it is: the name and picture on its journal card, and
## what an Eats rule lists.
@export var kind: ItemData
## How far from its light it circles, in pixels. Each moth varies it a little.
@export var circle := 46.0
## Its top speed, in pixels per second.
@export var max_speed := 330.0
## How near a dimmer light must come to the light it circles for it to dip
## toward it now and then, in pixels.
@export var lean_range := 340.0
## How far toward a dimmer light a dip goes, as a share of the way.
@export_range(0.0, 1.0) var dip_share := 0.4
## How far toward a tempting light it swoops by the time it would switch to
## it, as a share of the way.
@export_range(0.0, 1.0) var swoop_share := 0.6

const DIP_TIME := 1.1       # seconds a dip lasts, there and back
const MOST_LEAN := 150.0    # it never leans further than this from its light, in pixels
const FLIT := 130.0         # how far it darts when startled, in pixels
const FLIT_TIME := 0.5      # seconds a dart lasts, there and back
const FLAP_SPEED := 17.0    # how fast its wings beat, in radians per second

@onready var _rule: AttractedByLight = $AttractedByLight
@onready var _picture: Node2D = $Picture
@onready var _tap: Control = $Tap
@onready var _body: Area2D = $Body
@onready var _picture_scale: Vector2 = _picture.scale

var _velocity := Vector2.ZERO
var _angle := 0.0           # where it is on its circle
var _spin := 2.0            # how fast it goes round, in radians per second; the sign is which way
var _radius := 46.0
var _phase := 0.0           # so the moths don't flutter in step
var _time := 0.0
var _home := Vector2.ZERO   # what it circles while it can't see a light
var _dip_to: Glow           # the dimmer light it's dipping toward, during a dip
var _dip := 0.0             # 0 to 1 through a dip
var _next_dip := 0.0        # seconds until it may dip again
var _near: Glow             # the dimmer light near its own, last frame
var _swoop := 0.0           # how far it has swooped toward a tempting light, eased
var _swoop_at := Vector2.ZERO
var _flit := Vector2.ZERO   # where a dart takes it, from where it would be
var _flit_left := 0.0
var _held := false          # held still for a creature catching it
var _tap_frame := -1        # a tap can arrive as a click and a touch; act once


func _ready() -> void:
	add_to_group(GROUP)
	_angle = randf() * TAU
	_spin = randf_range(1.7, 2.6) * (1.0 if randf() < 0.5 else -1.0)
	_radius = circle * randf_range(0.75, 1.3)
	_phase = randf() * TAU
	_next_dip = randf_range(0.3, 2.0)
	_home = global_position
	_tap.gui_input.connect(_on_tap_input)
	_body.body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	_flap()
	if _held:
		return
	_rule.update(global_position, delta)
	var with_kid := _rule.light != null and _rule.light.owner is Player
	if with_kid:
		_met()   # following the lantern counts as meeting it
	var known := Journal.found.has(kind)
	_tap.mouse_filter = Control.MOUSE_FILTER_STOP if with_kid or _rule.light == null or not known else Control.MOUSE_FILTER_IGNORE
	_angle += _spin * delta
	var goal := _center(delta) + Vector2(cos(_angle), sin(_angle) * 0.6) * _radius + _flutter()
	var speed := max_speed
	if _flit_left > 0.0:
		_flit_left -= delta
		goal += _flit * sin(PI * clampf(_flit_left / FLIT_TIME, 0.0, 1.0))
		speed *= 1.8
	var want := ((goal - global_position) * 3.5).limit_length(speed)
	_velocity = _velocity.lerp(want, 1.0 - exp(-6.0 * delta))
	global_position += _velocity * delta


## A creature is about to catch it: it stops where it is, wings still beating.
func hold_still() -> void:
	_held = true
	_velocity = Vector2.ZERO
	remove_from_group(GROUP)   # nothing else goes for it
	_tap.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Startled: it darts away from `away_from`, mostly upward, and comes back.
func flit(away_from: Vector2) -> void:
	if _held:
		return
	var away := global_position - away_from
	if away.length() < 1.0:
		away = Vector2(randf_range(-1.0, 1.0), 0.0)
	_flit = (away.normalized() + Vector2(0.0, -0.8)).normalized() * FLIT
	_flit_left = FLIT_TIME


## Where it circles now: its light, leaning toward a tempting or a dimmer one.
func _center(delta: float) -> Vector2:
	if _rule.light:
		_home = _rule.light.global_position
	var center := _home
	# Another light is tempting it: it swoops part of the way while it makes up its mind.
	if _rule.tempting:
		_swoop_at = _rule.tempting.global_position
		_kid_sees(_rule.tempting, &"moths_to_light")
	_swoop = move_toward(_swoop, _rule.pull, delta * 2.0)
	if _swoop > 0.0:
		return center + _lean(center, _swoop_at, swoop_share * _swoop)
	# A dimmer light close by: now and then it dips toward it and comes back.
	# Measured from its own light, so it doesn't depend on where it is on its
	# circle, and the first dip comes soon after the dimmer light arrives.
	var near := _rule.other_near(center, lean_range)
	if near != _near:
		_near = near
		if near:
			_next_dip = minf(_next_dip, randf_range(0.15, 0.8))
	_next_dip -= delta
	if _dip_to == null and _next_dip <= 0.0:
		_dip_to = near
		_dip = 0.0
		_next_dip = randf_range(1.3, 2.6)
		_kid_sees(near, &"moth_to_lantern")
	if _dip_to and not is_instance_valid(_dip_to):
		_dip_to = null
	if _dip_to:
		_dip += delta / DIP_TIME
		if _dip >= 1.0:
			_dip_to = null
		else:
			center += _lean(center, _dip_to.global_position, dip_share * sin(PI * _dip))
	return center


## If `light` is the kid's lantern, the kid notices what the moth is doing.
func _kid_sees(light: Glow, thought: StringName) -> void:
	if light and light.owner is Player:
		(light.owner as Player).think(thought)


## Part of the way from `from` toward `to`, but never further than MOST_LEAN.
func _lean(from: Vector2, to: Vector2, share: float) -> Vector2:
	return ((to - from) * share).limit_length(MOST_LEAN)


## A little unsteadiness, so it flies like a moth rather than on rails.
func _flutter() -> Vector2:
	return Vector2(sin(_time * 3.3 + _phase) * 7.0, sin(_time * 4.7 + _phase * 1.7) * 9.0)


## Its wings beat: the picture narrows and widens.
func _flap() -> void:
	var beat := absf(sin(_time * FLAP_SPEED + _phase))
	_picture.scale = Vector2(_picture_scale.x * lerpf(0.35, 1.0, beat), _picture_scale.y)


## The kid has met it: its kind gets a card in the journal, which flies
## there from here the first time.
func _met() -> void:
	if kind and not Journal.found.has(kind):
		Journal.find(kind, get_global_transform_with_canvas().origin)


func _on_tap_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var touch := event as InputEventScreenTouch
	var pressed := (click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) or (touch and touch.pressed)
	if not pressed:
		return
	_tap.accept_event()
	if _tap_frame != Engine.get_process_frames():
		_tap_frame = Engine.get_process_frames()
		_met()
		flit(global_position + Vector2(randf_range(-20.0, 20.0), 30.0))


## The kid jumping into it startles it, unless it's following the kid's lantern.
func _on_body_entered(body: Node2D) -> void:
	var kid := body as Player
	if kid and not kid.is_on_floor() and not (_rule.light and _rule.light.owner == kid):
		flit(kid.global_position + Vector2(0.0, -80.0))
