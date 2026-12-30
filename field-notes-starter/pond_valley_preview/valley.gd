extends Node2D
## This alternate level reuses the main project's actors, inputs and journal.
@export_range(0.35, 0.75, 0.005) var view_zoom := 0.465
const LEFT := -860
const RIGHT := 4400
const LOW_POST := Vector2(235, 440)
var elapsed := 0.0
@onready var camera: Camera2D = $Player/Camera2D

func _enter_tree() -> void:
	# The zipline caches the peg and grip positions in its own _ready().
	$Zipline/LowPost.global_position = LOW_POST

	# Glowmoth caches its wing scale in _ready, before its first flap.
	for moth in [$Glowmoth1, $Glowmoth2, $Glowmoth3]:
		moth.get_node("Picture").scale *= 1.35

func _ready() -> void:
	camera.zoom = Vector2.ONE * view_zoom
	camera.position = Vector2(0, -180)
	camera.limit_left = LEFT
	camera.limit_right = RIGHT
	camera.position_smoothing_speed = 6.0
	camera.reset_smoothing()
	# Keep small moths tappable after pulling back. Their body shapes stay intact.
	for moth in [$Glowmoth1, $Glowmoth2, $Glowmoth3]:
		var tap := moth.get_node("Tap") as Control
		tap.size = Vector2.ONE * 52.0 / view_zoom
		tap.position = -tap.size * 0.5
	$MuralDoor/Arch.scale *= 1.35
	$MuralDoor/Light.position.y *= 1.35
	$MuralDoor/Glow.position.y *= 1.35
	$MuralDoor/Glow.scale *= 1.35
	$MuralDoor/Panel.scale *= 1.35

func _process(delta: float) -> void:
	elapsed += delta
	# Visual lights only. Only the lantern and the flower use gameplay Glow markers.
	$Lamp1.energy = 1.35 + 0.08 * sin(elapsed * 2.1)
	$Lamp2.energy = 1.35 + 0.08 * sin(elapsed * 1.7 + 2.3)
	# Pond and distant islands move at a fraction of the camera speed.
	$Sky.position.x = (camera.get_screen_center_position().x - 1300.0) * 0.67
