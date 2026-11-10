extends Node
## The backpack (an autoload, so the whole game shares it): what the kid is
## carrying. The item in hand is the one the kid offers. Picking something
## up puts it in hand; tapping an item in the backpack bar puts that one in
## hand instead.

## Sent when the items, or the one in hand, change.
signal changed
## Sent when the bar puts another item in hand; previous was in hand before.
signal held(item: ItemData, previous: ItemData)

## How many things fit. The GDD starts the kid with about 6 slots.
const SLOTS := 6

var items: Array[ItemData] = []
var in_hand: ItemData = null


func is_full() -> bool:
	return items.size() >= SLOTS


## Adds an item and puts it in hand. Returns false if the backpack is full.
func add(item: ItemData) -> bool:
	if is_full():
		return false
	items.append(item)
	in_hand = item
	changed.emit()
	return true


## Takes an item out, such as one a creature ate.
func remove(item: ItemData) -> void:
	items.erase(item)
	if in_hand == item and not items.has(item):
		in_hand = null
	changed.emit()


## Puts an item the kid is carrying in hand.
func hold(item: ItemData) -> void:
	if items.has(item) and item != in_hand:
		var previous := in_hand
		in_hand = item
		changed.emit()
		held.emit(item, previous)
