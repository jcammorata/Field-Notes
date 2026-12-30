class_name Eats
extends Node
## A creature rule: what it eats. Add it to a creature and list its foods.

## The items this creature eats.
@export var foods: Array[ItemData] = []


func likes(item: ItemData) -> bool:
	return foods.has(item)
