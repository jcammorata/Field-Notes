extends RayCast2D

func update_contact() -> void:
	force_raycast_update()
	visible = is_colliding()
	if not visible:
		return
	var floor_point := get_collision_point()
	var strength := clampf(1.0 - to_local(floor_point).y/255.0, 0.16, 1.0)
	$Shade.global_position = floor_point
	$Shade.scale = Vector2(0.6 + strength * 0.4, 0.8 + strength * 0.2)
	$Shade.modulate.a = strength

func _ready() -> void:
	$Shade.draw.connect(_draw_contact)
	$Shade.queue_redraw()

func _draw_contact() -> void:
	var shade: Node2D = $Shade
	shade.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1,0.18))
	for width in [28, 24, 20, 16, 12]:
		shade.draw_circle(Vector2.ZERO, width, Color(0.085,0.040,0.077,0.108), true, -1.0, true)
