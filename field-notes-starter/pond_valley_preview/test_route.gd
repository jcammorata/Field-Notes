extends SceneTree

var room
var kid
var toad
var zip
var failed := false
var guard := 0

func _process(_delta):
	guard += 1
	if guard > 4000:
		push_error("Playthrough timed out")
		quit(1)
	return false

func _initialize():
	var args := OS.get_cmdline_user_args()
	seed(12129 if args.is_empty() else int(args[0]))
	run.call_deferred()

func frame(n=1):
	for i in n:
		await physics_frame

func at(note):
	print(note, "  position ", kid.position, "  mood ", toad.mood)
func verify(ok, label):
	if not ok:
		failed=true
		push_error("FAILED: "+label)
	at(label)

func go(x,limit=700):
	var dir=1 if kid.position.x<x else -1
	var key="move_right" if dir>0 else "move_left"
	Input.action_press(key)
	for i in limit:
		await physics_frame
		if (kid.position.x-x)*dir >= -1:break
	Input.action_release(key)
	await frame(2)

func use(wait=80):
	Input.action_press("use")
	await frame(4)
	Input.action_release("use")
	await frame(wait)

func run():
	change_scene_to_file("res://pond_valley_preview/pond_valley.tscn")
	await scene_changed
	room=current_scene
	kid=room.get_node("Player")
	toad=room.get_node("BubbleToad")
	zip=room.get_node("Zipline")
	await frame(270)
	verify(kid.is_on_floor() and kid.position.x>420 and absf(kid.position.y-640)<1,"arrival")
	print("camera ",kid.get_node("Camera2D").zoom,"  low post ",zip.get_node("LowPost").global_position)
	Input.action_press("move_left")
	Input.action_press("jump")
	await frame(58)
	Input.action_release("jump")
	Input.action_release("move_left")
	verify(kid.position.x>420 and kid.position.y>630,"cannot jump back")
	await go(1740)
	await use()
	verify(root.get_node("Backpack").in_hand==load("res://items/leaf.tres"),"leaf")
	await go(1945)
	Input.action_press("jump")
	await go(2160,83)
	Input.action_release("jump")
	await frame(20)
	verify(absf(kid.position.y-548)<1 and toad.mood==&"hungry","flower approach")
	# A tap only briefly closes the flower. All moths should return.
	room.get_node("GlowFlower").flinch()
	await frame(125)
	var staying := 0
	for moth in get_nodes_in_group("glowmoths"):
		if moth.get_node("AttractedByLight").light.owner == room.get_node("GlowFlower"):
			staying += 1
	verify(toad.mood == &"hungry" and staying == 3, "brief flinch")
	await use(170)
	var followers=0
	for moth in get_nodes_in_group("glowmoths"):
		if moth.get_node("AttractedByLight").light.owner==kid:followers+=1
	verify(room.get_node("GlowFlower").covered!=null and followers==3,"covered and following")
	await go(2460)
	await frame(280)
	verify(toad.mood==&"content" and get_nodes_in_group("glowmoths").size()==2,"fed")
	Input.action_press("jump")
	Input.action_press("move_right")
	var top=640
	for i in 154:
		await physics_frame

		top=minf(top,kid.position.y)
		if kid.position.x>2870:break
	Input.action_release("jump")
	Input.action_release("move_right")
	await frame(80)
	verify(top < 240 and kid.position.x>2750 and absf(kid.position.y-300)<1,"upper ledge")
	if failed:
		quit(1)
		return
	await go(3160)
	await use()
	verify(root.get_node("Backpack").in_hand==load("res://items/rope.tres"),"rope")
	await go(2930)
	await use(190)
	verify(zip.is_mended,"repair")
	await use(295)
	verify(kid.position.x<420 and absf(kid.position.y-440)<1,"ride home")
	await frame(175)
	verify(absf(zip._at-zip.ride_from)<0.01,"reset")
	await go(48,115)
	await frame(200)
	print("DESTINATION ", current_scene.scene_file_path)
	quit(1 if failed or not current_scene.scene_file_path.ends_with("/home.tscn") else 0)
