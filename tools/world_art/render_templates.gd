extends Node
## Renders a scene from a fixed view at 2x for the world-art templates, one picture per
## group of things (the kid, a creature, the ground...), on a transparent background.
## make_templates.py writes a scene that instances the game scene as a child of this
## node, plus a JSON config, and runs it in a scratch copy of the project.

var out_dir := ""
var config: Dictionary = {}
@onready var room: Node = get_child(0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps rendering while the game is paused
	room.process_mode = Node.PROCESS_MODE_PAUSABLE  # or the game would inherit Always and never freeze
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--config="):
			config = JSON.parse_string(FileAccess.get_file_as_string(a.substr(9)))
	for n in config["hide"]:
		room.get_node(n).set("visible", false)  # CanvasItems and CanvasLayers alike
	var kid := room.get_node(config["kid_node"]) as Node2D
	kid.global_position = Vector2(config["kid_at"][0], config["kid_at"][1])
	_run()


func _run() -> void:
	# A second viewport that shares the game's world, so it draws the same canvas
	# (with its ambient and lights) from our own camera, at any size.
	var vp := SubViewport.new()
	vp.size = Vector2i(int(config["size"][0]), int(config["size"][1]))
	vp.transparent_bg = true
	vp.world_2d = get_viewport().world_2d
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var cam := Camera2D.new()
	cam.position = Vector2(config["view_center"][0], config["view_center"][1])
	cam.zoom = Vector2(2, 2)
	vp.add_child(cam)
	cam.make_current()
	await get_tree().create_timer(2.0).timeout  # let the kid land and the moths settle
	for q in room.find_children("Question", "", true, false):
		q.set("visible", false)  # the creatures' "?" buttons
	get_tree().paused = true  # freeze every pose for the passes below
	for n in config.get("place", {}):
		var at: Array = config["place"][n]
		(room.get_node(n) as Node2D).global_position = Vector2(at[0], at[1])
	var groups: Dictionary = config["groups"]
	await _shot(vp, "all", [])
	await _shot(vp, "chars", groups["ground"])
	for g in groups:
		var hide: Array = config["hide_in_groups"].duplicate()
		for other in groups:
			if other != g:
				hide.append_array(groups[other])
		await _shot(vp, g, hide)
	print("RENDER DONE")
	get_tree().quit()


func _shot(vp: SubViewport, shot_name: String, hide: Array) -> void:
	for n in hide:
		room.get_node(n).set("visible", false)
	for i in 4:
		await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out_dir.path_join(shot_name + ".png"))
	for n in hide:
		room.get_node(n).set("visible", true)
