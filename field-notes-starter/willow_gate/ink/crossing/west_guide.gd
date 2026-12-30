extends SceneTree
## Export an opaque tracing guide in world units. The overflow below y=864 is underwater.
func _initialize() -> void:
	var level := (load("res://pond_valley_preview/pond_valley.tscn") as PackedScene).instantiate()
	var origin := Vector2(-1000, 250)
	var im := Image.create(1800, 800, false, Image.FORMAT_RGB8)
	im.fill(Color("d7eeed"))
	for key in ["GateBank", "Landing"]:
		var ground := level.get_node(key) as StaticBody2D
		var shape := ground.get_node("Shape") as CollisionShape2D
		var size := (shape.shape as RectangleShape2D).size
		var start := ground.position + shape.position - size / 2 - origin
		var region := Rect2i(start, Vector2(size.x, 754 - start.y))
		im.fill_rect(region, Color("695340"))
		im.fill_rect(Rect2i(region.position, Vector2i(region.size.x, 36)), Color("98913b"))
	var args := OS.get_cmdline_user_args()
	var err := im.save_png(args[0] if args.size() else "user://west_profile.png")
	level.free()
	quit(err)
