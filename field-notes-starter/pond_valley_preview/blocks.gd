@tool
extends Node2D
## Read the same platform bounds as physics. All scenery is disposable.
@export var distance_layer := false

func _draw() -> void:
	if distance_layer:
		_pond()
		return
	if not get_parent().has_node("Bridge"):
		return
	_tree(0, 440, 1)
	_tree(3350, 300, -1)
	for key in ["GateBank", "Landing", "Basin", "Garden", "Canopy"]:
		var box := _rect(key)
		draw_rect(box, Color("243e49"))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 42)), Color("637b68"))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 11)), Color("d9d399"))
		for x in range(int(box.position.x + 24), int(box.end.x), 94):
			draw_line(Vector2(x, box.position.y+56), Vector2(x-22, box.position.y+102), Color("36535a"), 5, true)
	_bridge(_rect("Bridge"))

func _rect(key: String) -> Rect2:
	var body := get_parent().get_node(key) as StaticBody2D
	var shape := body.get_node("Shape") as CollisionShape2D
	return Rect2(body.position - shape.shape.size * 0.5, shape.shape.size)

func _tree(x: float, y: float, side: float) -> void:
	draw_set_transform(Vector2(x,y), 0, Vector2(side,1))
	var trunk := Color("344f52")
	draw_colored_polygon(PackedVector2Array([Vector2(-895,0), Vector2(-360,-380), Vector2(-480,-1450), Vector2(130,-1450), Vector2(-90,-490), Vector2(125,-150), Vector2(190,0)]),trunk)
	for i in 3:
		var start := Vector2(-205, -620 - i*110)
		var tip := start + Vector2(760+i*195, -175)
		draw_line(start, tip, trunk, 60-i*10, true)
		for j in 7:
			var p := start.lerp(tip, 0.4 + j*0.1)
			draw_line(p, p+Vector2(0, 140+100*sin(j*4.7+i)), Color("43675f"), 18, true)
	draw_set_transform(Vector2.ZERO)

func _bridge(deck: Rect2) -> void:
	var y := deck.position.y
	for x in [deck.position.x+50, deck.end.x-50]:
		var post := Vector2(x,y)
		draw_line(post+Vector2(0,-62), post+Vector2(0,280), Color("5c4840"), 34)
		draw_line(post+Vector2(0,155), post+Vector2(110 if x < deck.get_center().x else -110,20),Color("644b3f"),25)
		draw_circle(post+Vector2(0,-85),25,Color("e79f52"),true,-1,true)
		draw_circle(post+Vector2(0,-85),16,Color("ffe6ac"),true,-1,true)
	draw_rect(deck, Color("46382d"))
	for i in 19:
		var slab := Rect2(deck.position+Vector2(i*40,0),Vector2(38,24))
		draw_rect(slab, Color("b58b64"))
		draw_line(slab.position,slab.position+Vector2(38,0),Color("f6daa1"),6)

func _pond() -> void:
	draw_rect(Rect2(-3900,-2500,10900,4700),Color("90c5c4"))
	for i in range(-5, 10):
		var x := float(i*600)
		var y := 350.0+115.0*sin(i*2.3)
		draw_line(Vector2(x,y), Vector2(x-20,680), Color("79afb0"), 108)
		draw_set_transform(Vector2(x,y),0,Vector2(1.8,1))
		draw_circle(Vector2.ZERO,222,Color("79afb0"),true,-1,true)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-3900,580,10900,2000),Color("618f97"))
	draw_rect(Rect2(-3900,890,10900,2000),Color("325463"))
	for i in 70:
		var p := Vector2(1500+2950*sin(i*19.75),610 + (i*117)%560)
		draw_line(p,p+Vector2(50+i%5*17,0),Color("98c6bf77"),4)
