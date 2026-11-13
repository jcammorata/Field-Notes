extends Control
## The seal that marks a tested idea, without words. It pops out of the
## creature's "?" button in the stamp's color (orange when confirmed, blue when
## ruled out), with the item that was tried inside, then arcs into the journal
## button, which glows until the kid opens the journal. The stamp itself, with
## its word, lands on the item's card on the creature's page. (Over the kid's
## head is where the kid's thoughts appear, so the seal keeps clear of it.)

@export var confirmed_color := Color(0.95, 0.58, 0.22)
@export var ruled_out_color := Color(0.42, 0.66, 0.95)
## The journal button the seal flies into.
@export var journal_button: JournalButton

@onready var _fill: CanvasItem = $Fill
@onready var _icon: TextureRect = $Icon

var _tween: Tween


func _ready() -> void:
	hide()
	Journal.stamped.connect(_on_stamped)


func _on_stamped(entry: JournalEntry) -> void:
	var color := confirmed_color if entry.confirmed else ruled_out_color
	_icon.texture = entry.item.icon
	_fill.self_modulate = color
	if _tween:
		_tween.kill()
	var start := _start_point(entry.creature) - size / 2.0
	global_position = start
	scale = Vector2(0.2, 0.2)
	show()
	# Pop out of the "?", a short beat, then an arc into the journal button.
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(0.35)
	_tween.tween_method(func(t: float) -> void:
		var end := journal_button.get_global_rect().get_center() - size / 2.0
		var top := (start + end) / 2.0 + Vector2(0.0, -90.0)
		global_position = start.lerp(top, t).lerp(top.lerp(end, t), t)
		scale = Vector2.ONE * lerpf(1.0, 0.35, t), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_arrive.bind(color))


## Where the seal starts, on screen: the creature's "?" button, or above the
## creature once it has none.
func _start_point(creature_name: String) -> Vector2:
	var creature := _find_creature(get_tree().current_scene, creature_name)
	if creature == null:
		return get_viewport_rect().size / 2.0
	var question := creature.get_node_or_null("Question") as Control
	if question and question.is_visible_in_tree():
		return question.get_global_transform_with_canvas() * (question.size / 2.0)
	return creature.get_global_transform_with_canvas() * Vector2(0.0, -120.0)


func _find_creature(node: Node, creature_name: String) -> Creature:
	if node is Creature and (node as Creature).display_name == creature_name:
		return node
	for child in node.get_children():
		var found := _find_creature(child, creature_name)
		if found:
			return found
	return null


func _arrive(color: Color) -> void:
	hide()
	journal_button.receive_stamp(color)
