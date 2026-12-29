extends Control
## Home: the treehouse, at the end of the trip. In the pond's room, the
## ancients' mural shows the pond's creatures as signs joined by which needs
## which. What the kid found out lights up: the thread from the toad to the
## glowmoth (it eats them), then, once the kid has discovered the toad, its
## sign (they can read it now), and their own page for it is pinned up
## beside the mural. The pond's beacon warms a little for each creature
## understood. Then a button starts the valley over. The journal works here
## too, so a kid who hasn't stamped the toad yet can do it now, and watch it
## light up when they close the journal.

## The creature the trip was about (its display_name).
@export var creature := "Bubble Toad"
## Its sign on the mural, and its food's (the glowmoth's), as indexes.
@export var creature_sign := 0
@export var food_sign := 1
## The fact that joins them.
@export var fact: StringName = &"eats"

@onready var _mural: Mural = $Mural
@onready var _page: PinnedPage = $Page
@onready var _beacon: Beacon = $Beacon
@onready var _again: PlayAgain = $PlayAgain
@onready var _screen: ColorRect = $Fade/Screen

var _celebrated := false


func _ready() -> void:
	_page.hide()
	_again.hide()
	create_tween().tween_property(_screen, "color:a", 0.0, 0.9)
	await get_tree().create_timer(1.0, false).timeout
	if _knows_fact():
		await _mural.light_link(creature_sign, food_sign)
	if Journal.discoveries.has(creature):
		await _celebrate()
	else:
		Journal.discovered.connect(_on_discovered)
	await get_tree().create_timer(0.6, false).timeout
	_again.appear()


func _on_discovered(name: String) -> void:
	if name == creature:
		_celebrate()


## The creature's sign lights up, the beacon warms, and the kid's page goes up.
func _celebrate() -> void:
	if _celebrated:
		return
	_celebrated = true
	await _mural.light_sign(creature_sign)
	_beacon.warm_to(0.08 + 0.92 * float(_mural.lit_count()) / _mural.sign_count())
	await _page.pin_up()


## Whether the kid has confirmed the fact on the creature's page.
func _knows_fact() -> bool:
	return Journal.entries.any(func(entry: JournalEntry) -> bool:
		return entry.creature == creature and entry.fact == fact and entry.confirmed)
