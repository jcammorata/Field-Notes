extends HBoxContainer
## The backpack bar, always on screen: one slot per item carried. The item in
## hand has a ring around it; tapping another item puts that one in hand.


func _ready() -> void:
	for i in get_child_count():
		(get_child(i) as Button).pressed.connect(_on_slot_pressed.bind(i))
	Backpack.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	for i in get_child_count():
		var slot := get_child(i) as Button
		var item: ItemData = Backpack.items[i] if i < Backpack.items.size() else null
		slot.icon = item.icon if item else null
		slot.disabled = item == null
		(slot.get_node("Ring") as CanvasItem).visible = item != null and item == Backpack.in_hand


func _on_slot_pressed(index: int) -> void:
	if index < Backpack.items.size():
		Backpack.hold(Backpack.items[index])
