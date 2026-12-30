extends Node
## The backpack (an autoload, so the whole game shares it): what the kid is
## carrying. It has a front pocket of 3, quick to reach from the hand bubble,
## and a main compartment of 8. Each pocket holds one kind of thing, as many
## as the kid finds. The item in hand is one of those: the one the kid offers
## or uses. A find goes into the hand. A kind the kid already carries joins
## its stack; a new kind takes the first free pocket in the main compartment,
## or the front pocket's once that's full. When every pocket holds something
## else, a find doesn't fit.

## Sent when anything carried, where it is, or the item in hand changes.
signal changed
## Sent when another item is put in hand, or the hand is emptied (item is
## null), so the kid can reach back to the pack; previous was in hand before.
signal held(item: ItemData, previous: ItemData)
## Sent when a find doesn't fit: every pocket holds something else.
signal no_room(item: ItemData)

## Pockets in the front pocket. They come first in `pockets`.
const FRONT := 3
## Pockets in the main compartment. They come after the front pocket's.
const MAIN := 8

## What each pocket holds, or null: the front pocket's 3, then the main
## compartment's 8.
var pockets: Array[ItemData] = []
## How many of each kind the kid carries.
var counts: Dictionary[ItemData, int] = {}
## The item in hand, or null for an empty hand. It stays in its pocket's
## count: the hand holds one of them.
var in_hand: ItemData = null
## Every kind the kid carries, in pocket order.
var items: Array[ItemData]:
	get:
		var out: Array[ItemData] = []
		for item in pockets:
			if item:
				out.append(item)
		return out


func _init() -> void:
	pockets.resize(FRONT + MAIN)


## Empties the pack and the hand, for starting over.
func reset() -> void:
	pockets.fill(null)
	counts.clear()
	in_hand = null
	changed.emit()


## How many of an item the kid carries.
func count(item: ItemData) -> int:
	return counts.get(item, 0) if item else 0


## The pocket an item is in, or -1.
func pocket_of(item: ItemData) -> int:
	return pockets.find(item) if item else -1


## How many pockets hold something.
func used() -> int:
	return pockets.size() - pockets.count(null)


## Whether a find fits: the kid already carries its kind, or a pocket is free.
func fits(item: ItemData) -> bool:
	return counts.has(item) or pockets.has(null)


## Adds a find and puts it in hand. If it doesn't fit, sends no_room and
## returns false.
func add(item: ItemData, amount := 1) -> bool:
	if not fits(item):
		no_room.emit(item)
		return false
	if not counts.has(item):
		pockets[_free_pocket()] = item
	counts[item] = count(item) + amount
	in_hand = item
	changed.emit()
	return true


## Takes items out, such as a leaf laid on the glow flower or food a creature
## ate. When the last one goes, its pocket empties, and the hand too if it
## held one.
func remove(item: ItemData, amount := 1) -> void:
	if not counts.has(item):
		return
	counts[item] -= amount
	if counts[item] <= 0:
		counts.erase(item)
		pockets[pocket_of(item)] = null
		if in_hand == item:
			in_hand = null
	changed.emit()


## Puts the item in hand away, leaving the hand empty.
func put_away() -> void:
	if in_hand:
		var previous := in_hand
		in_hand = null
		held.emit(null, previous)   # first, so the hand starts its trip before anything redraws
		changed.emit()


## Puts a carried item in hand. Null, or the item already in hand, does nothing.
func hold(item: ItemData) -> void:
	if item and counts.has(item) and item != in_hand:
		var previous := in_hand
		in_hand = item
		held.emit(item, previous)
		changed.emit()


## Swaps what two pockets hold (either may be empty): how things move
## between the main compartment and the front pocket.
func move(from: int, to: int) -> void:
	if from == to or from < 0 or to < 0:
		return
	var item := pockets[from]
	pockets[from] = pockets[to]
	pockets[to] = item
	changed.emit()


## The first free pocket in the main compartment, else in the front pocket.
func _free_pocket() -> int:
	for i in range(FRONT, FRONT + MAIN):
		if pockets[i] == null:
			return i
	return pockets.find(null)
