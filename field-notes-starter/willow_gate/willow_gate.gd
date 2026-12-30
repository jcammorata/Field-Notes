extends "res://pond_valley_preview/valley.gd"
## The illustration includes the mural. The original doorway still owns
## its trigger, arrival, light, flare and return to the treehouse.

func _ready() -> void:
	super()
	$MuralDoor/Fade/Screen.show()
	$MuralDoor/Glow.position.y = -87
	$MuralDoor/Light.position.y = -106
	$MuralDoor/Glow.scale = Vector2(1.02, 0.88)
	get_viewport().size_changed.connect(_align_parallax)
	_align_parallax()

func _align_parallax() -> void:
	# Parallax2D uses camera center minus half the unzoomed viewport.
	# Match Backdrop.editor_view (the actual top left) at this room's zoom.
	var half_size := get_viewport_rect().size * 0.5
	var correction := half_size - half_size / camera.zoom
	for layer in $Backdrop.get_children():
		if layer is Parallax2D:
			layer.scroll_offset = correction * (Vector2.ONE - layer.scroll_scale)

func _process(delta: float) -> void:
	super(delta)
	# Match the luminous air to the inherited lights' changing intensity.
	$Backdrop/Path/WestLampGlow.self_modulate.a = $Lamp1.energy * 0.52
	$Backdrop/Path/EastLampGlow.self_modulate.a = $Lamp2.energy * 0.52
	$Backdrop/Path/Threshold.self_modulate.a = $MuralDoor/Glow.modulate.a * 0.6
