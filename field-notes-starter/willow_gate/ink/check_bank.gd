extends SceneTree
## Headless geometry and layer checks. Pass an absolute PNG path after --
## to export a drawing guide from the current gameplay bodies.
const SOURCE := "res://pond_valley_preview/pond_valley.tscn"
const ART := "res://willow_gate/ink/willow_gate_v2.tscn"
const ORIGIN := Vector2(1420, 60)
const EXTENT := Vector2(2400, 1200)
const SCALE := 0.75
const BOTTOM := 1100.0
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)

func _rect(room: Node, key: String) -> Rect2:
	var body := room.get_node(key) as StaticBody2D
	var collider := body.get_node("Shape") as CollisionShape2D
	var dims := (collider.shape as RectangleShape2D).size
	return Rect2(body.position + collider.position - dims * 0.5, dims)

func _guide(room: Node, output: String) -> void:
	var image := Image.create(int(EXTENT.x * SCALE), int(EXTENT.y * SCALE), false, Image.FORMAT_RGB8)
	image.fill(Color("d7eeed"))
	for key in ["Basin", "Garden", "Canopy"]:
		var r := _rect(room, key)
		var size := Vector2(r.size.x, BOTTOM - r.position.y)
		var box := Rect2i((r.position - ORIGIN) * SCALE, size * SCALE)
		image.fill_rect(box, Color("695340"))
		image.fill_rect(Rect2i(box.position, Vector2i(box.size.x, 36)), Color("98913b"))
	_check(image.save_png(output) == OK, "Unable to save drawing guide")

func _run() -> void:
	var original := (load(SOURCE) as PackedScene).instantiate()
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_guide(original, args[0])
	if change_scene_to_file(ART) != OK:
		original.free()
		quit(1)
		return
	await scene_changed
	await process_frame
	var room := current_scene
	for key in ["GateBank", "Landing", "Bridge", "Basin", "Garden", "Canopy", "WestLimit", "EastLimit"]:
		_check(_rect(room, key) == _rect(original, key), "Collision moved on " + key)
	for key in ["GlowFlower", "BubbleToad", "Zipline", "Leaf", "Rope"]:
		_check(room.get_node(key).position == original.get_node(key).position, key + " moved")
	var path := room.get_node("Backdrop/Path")
	for key in ["GateBank", "Landing", "EastShore", "UpperBank", "Garden", "OuterRoots", "Grotto", "ShorePlant", "EastFerns", "NearRoots"]:
		_check(not path.get_node(key).visible, key + " still draws over the new bank")
	var mesh := path.get_node("InkBank/Shore") as Polygon2D
	var garden := _rect(room, "Garden")
	var basin := _rect(room, "Basin")
	var high := _rect(room, "Canopy")
	var anchors := {
		14: garden.position,
		15: Vector2(garden.end.x, garden.position.y),
		20: Vector2(garden.position.x, basin.position.y),
		21: Vector2(garden.end.x, basin.position.y),
		10: high.position,
		22: Vector2(high.position.x, basin.position.y)
	}
	_check(mesh.polygon.size() == 30 and mesh.uv.size() == 30 and mesh.polygons.size() == 20, "Shore mesh topology changed")
	for i in anchors:
		_check(mesh.to_global(mesh.polygon[i]).is_equal_approx(anchors[i]), "Art registration changed at vertex %d" % i)
	_check(mesh.texture.get_size() == Vector2(1774, 887), "Shore source dimensions changed")
	var reed_layer := room.get_node("Backdrop/BankReeds") as Parallax2D
	_check(reed_layer.scroll_scale == Vector2.ONE, "Reeds must move with their roots")
	_check_crossing(room, path)
	for group in [path, reed_layer, room.get_node("Backdrop/Fronds"), room.get_node("Backdrop/Reeds"), room.get_node("Zipline")]:
		for prop in group.find_children("*", "Sprite2D", true, false):
			if prop.visible and prop.region_enabled:
				_check(Rect2(Vector2.ZERO, prop.texture.get_size()).encloses(prop.region_rect), "Atlas crop outside " + prop.name)
	original.free()
	if not failed:
		print("PASS  Willow Gate V2 banks, bridge, lamps, zipline sockets, collision, actor positions and atlas crops")
	quit(1 if failed else 0)


func _check_crossing(room: Node, path: Node) -> void:
	var bank := path.get_node("WestBank") as Polygon2D
	var gate := _rect(room, "GateBank")
	var landing := _rect(room, "Landing")
	var bridge := _rect(room, "Bridge")
	_check(bank.texture.get_size() == Vector2(1882, 836), "Terrace source dimensions changed")
	_check(bank.polygon.size() == 16 and bank.uv.size() == 16 and bank.polygons.size() == 9, "Terrace topology changed")
	var marks := {5: Vector2(gate.end.x, gate.position.y), 9: landing.position, 10: bridge.position}
	for i in marks:
		_check(bank.to_global(bank.polygon[i]).is_equal_approx(marks[i]), "West bank moved at vertex %d" % i)
	var deck := path.get_node("Footbridge") as Sprite2D
	var left := deck.to_global(Vector2(35, 42))
	var right := deck.to_global(Vector2(1740, 42))
	_check(left.x <= bridge.position.x and right.x >= bridge.end.x, "Deck no longer overlaps the banks")
	_check(absf(left.y - bridge.position.y) < 3.0 and absf(right.y - bridge.position.y) < 3.0, "Footing left the deck")
	for side in ["West", "East"]:
		var lamp := path.get_node(side + "Lamp") as Sprite2D
		var light := room.get_node("Lamp1" if side == "West" else "Lamp2") as PointLight2D
		var bulb := lamp.to_global(Vector2(138, 230))
		_check(bulb.distance_to(light.global_position) < 6.0, side + " lamp misses its light")
		_check(bulb.distance_to(path.get_node(side + "LampGlow").global_position) < 4.0, side + " halo misses its lamp")
	for key in ["HighPost", "LowPost"]:
		var post := room.get_node("Zipline/" + key) as Sprite2D
		var art := post.get_node("InkPost") as Sprite2D
		var top := post.get_node("Top") as Marker2D
		var center_x := 68.0 if art.flip_h else 122.0
		_check(post.texture == null and art.visible, "Expected one visible post at " + key)
		_check(art.to_global(Vector2(center_x, 410)).distance_to(post.global_position) < 3.0, "Post foot moved at " + key)
		_check(art.to_global(Vector2(center_x, 58)).distance_to(top.global_position) < 16.0, "Rope misses " + key)
	for group in [path, room.get_node("Backdrop/Fronds"), room.get_node("Backdrop/Reeds")]:
		for sprite in group.find_children("*", "Sprite2D", false, false):
			if sprite.visible and sprite.texture is CompressedTexture2D:
				_check(sprite.texture.resource_path.begins_with("res://willow_gate/ink/"), "Old close art still active on " + sprite.name)
