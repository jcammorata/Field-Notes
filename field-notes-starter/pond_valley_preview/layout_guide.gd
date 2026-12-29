extends SceneTree
## Offline art guide. Platforms and actors follow the scene. The walker,
## willow silhouettes and color blocks are illustrative framing guides.
var svg := ""
var level
func _initialize():
	level = load("res://pond_valley_preview/pond_valley.tscn").instantiate()
	var left = level.LEFT
	var height := roundi(720.0/level.view_zoom)
	var width = level.RIGHT - left
	svg = '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%d %d %d %d">' % [width * 0.5,height * 0.5,left,460 - height * 0.5,width,height]
	box(left,460-height/2,width,height,"#8dbdc0")
	box(-860,800,width,600,"#39606b")
	svg+='<path d="M-860 -320H140L-40 40L175 440H-860Z M3110 -320H4400V380H3200L3450 0Z" fill="#31565c"/>'
	for key in ["GateBank","Landing","Bridge","Basin","Garden","Canopy"]:
		var body=level.get_node(key)
		var size=body.get_node("Shape").shape.size
		var a=body.position-size/2
		box(a.x,a.y,size.x,size.y,"#24393e" if key!="Bridge" else "#895637")
		box(a.x,a.y,size.x,18,"#b5ba75")
	for i in [760,1420]:
		box(i-14,570,28,375,"#5a3d31")
		circle(i,555,24,"#ffcc69")
	svg+='<path d="M-122 440 V222 A122 122 0 0 1 122 222 V440Z" stroke="#a07342" stroke-width="30" fill="#543c30"/><path d="M0 120V440M-70 230L0 290L70 230" fill="none" stroke="#ffcc69" stroke-width="14"/>'
	for i in [level.LOW_POST,level.get_node("Zipline").position]:
		box(i.x-15,i.y-232,30,232,"#624633")
		box(i.x-41,i.y-225,82,17,"#906238")
		box(i.x+37,i.y-218,6,88,"#fff0b5")
	box(1070,519,51,121,"#382e2c")
	circle(1100,504,31,"#e49e54")
	box(1056,532,65,17,"#b02826")
	for key in ["Leaf","Rope"]:
		var p=level.get_node(key).position
		circle(p.x,p.y,32,"#76ae38" if key=="Leaf" else "#de9a46")
	var flower=level.get_node("GlowFlower").position
	box(flower.x-7,flower.y-100,14,100,"#348458")
	circle(flower.x,flower.y-95,46,"#82ffde")
	for key in ["Glowmoth1","Glowmoth2","Glowmoth3"]:
		var p=level.get_node(key).position
		circle(p.x,p.y,13,"#fff386")
	var t=level.get_node("BubbleToad").position
	svg+='<ellipse cx="%d" cy="%d" rx="110" ry="56" fill="#cd612a"/>'%[t.x,t.y-56]
	circle(t.x-60,t.y-94,31,"#ee8b47")
	circle(t.x-71,t.y-93,11,"#281516")
	svg+='</svg>'
	var img=Image.new()
	var err := img.load_svg_from_string(svg)
	var args := OS.get_cmdline_user_args()
	var path := "user://pond-layout.png" if args.is_empty() else args[0]
	if err == OK:
		err = img.save_png(path)
	if err != OK:
		push_error(error_string(err))
	else:
		print("Layout written to ",ProjectSettings.globalize_path(path))
	level.free()
	quit(err)
func box(x,y,w,h,c):
	svg+='<rect x="%d" y="%d" width="%d" height="%d" fill="%s"/>'%[x,y,w,h,c]
func circle(x,y,r,c):
	svg+='<circle cx="%d" cy="%d" r="%d" fill="%s"/>'%[x,y,r,c]
