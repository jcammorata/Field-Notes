class_name MuralDoor
extends Area2D
## A mural doorway: the ancients' path between this world and the treehouse.
## When the room starts, the kid arrives through it: a flash of its light,
## then they step out, walk to the cliff's edge and hop down into the valley.
## After that, coming back to it (walking into it) takes them home. Its mural
## glows; the glow and its light are the game's.

## Plays the arrival when the room starts. Turn it off to start the kid where
## they stand in the room, to test other things quickly.
@export var arrive := true
## How far right of the doorway the kid walks before hopping down, in px.
@export var walk_out := 280.0
## The scene the kid goes home to.
@export_file("*.tscn") var home := "res://scenes/home.tscn"
## How brightly it glows while nobody's coming through, 0 to 1.
@export_range(0.0, 1.0) var rest_glow := 0.6

@onready var _glow: CanvasItem = $Glow
@onready var _light: PointLight2D = $Light
@onready var _screen: ColorRect = $Fade/Screen
@onready var _full_light: float = _light.energy

var _armed := false   # the kid has stepped out; coming back in takes them home
var _flare := 0.0     # extra glow while someone comes through, 0 to 1
var _time := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_arrive.call_deferred()   # once the whole room is ready, so `arrive` can still be turned off


func _process(delta: float) -> void:
	_time += delta
	var glow := lerpf(rest_glow * (0.88 + 0.12 * sin(_time * 1.4)), 1.0, _flare)
	_glow.modulate.a = glow
	_light.energy = _full_light * glow


## The kid steps out of the doorway and hops down into the valley, while the
## controls wait.
func _arrive() -> void:
	var kid := get_tree().get_first_node_in_group(&"player") as Player
	if kid == null or not arrive:
		_screen.color.a = 0.0
		_armed = true
		return
	kid.global_position = global_position
	kid.facing.scale.x = absf(kid.facing.scale.x)   # facing out, to the right
	var camera := kid.get_node_or_null(^"Camera2D") as Camera2D
	if camera:
		camera.reset_smoothing()
	kid.modulate.a = 0.0
	kid.walk_on(0.0)
	_flare = 1.0
	var tween := create_tween()
	tween.tween_property(_screen, "color:a", 0.0, 0.7)
	tween.parallel().tween_property(self, "_flare", 0.0, 1.6)
	tween.parallel().tween_property(kid, "modulate:a", 1.0, 0.4).set_delay(0.3)
	await get_tree().create_timer(0.5, false).timeout
	kid.walk_on(kid.walk_speed * 0.8)
	await _until(func() -> bool: return kid.global_position.x >= global_position.x + walk_out)
	kid.hop()
	for i in 3:
		await get_tree().physics_frame
	await _until(func() -> bool: return kid.is_on_floor())
	kid.end_action()
	_armed = true
	await get_tree().create_timer(0.5, false).timeout
	kid.think(&"way_home")


func _on_body_entered(body: Node2D) -> void:
	var kid := body as Player
	if kid and _armed:
		_armed = false
		_go_home(kid)


## The kid walks into the doorway's light, and the screen fills with it.
func _go_home(kid: Player) -> void:
	await kid.walk_to(global_position.x)
	kid.start_action(&"idle", global_position)
	var tween := create_tween()
	tween.tween_property(self, "_flare", 1.0, 0.5)
	tween.parallel().tween_property(kid, "modulate:a", 0.0, 0.5).set_delay(0.15)
	tween.parallel().tween_property(_screen, "color:a", 1.0, 0.6).set_delay(0.25)
	await tween.finished
	get_tree().change_scene_to_file(home)


## Waits for a physics frame where `done` is true, three seconds at most.
func _until(done: Callable) -> void:
	var time := 0.0
	while not done.call() and time < 3.0:
		await get_tree().physics_frame
		time += get_physics_process_delta_time()
