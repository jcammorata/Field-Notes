extends Node
## Registers the game's input actions in code, so the project runs
## without editing the Input Map. The touch controls (touch_controls.tscn)
## press these same actions.

const ACTIONS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE, KEY_W, KEY_UP],
	"use": [KEY_E],
	"stow": [KEY_Q],   # put the item in hand away in the backpack
	"pocket_1": [KEY_1],   # hold what's in the front pocket's first pocket
	"pocket_2": [KEY_2],   # ... its second
	"pocket_3": [KEY_3],   # ... its third
	"pack": [KEY_B],   # open or close the backpack
	"journal": [KEY_J],
}


func _ready() -> void:
	for action in ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in ACTIONS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
