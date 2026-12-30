extends RefCounted
## Project-local names. Existing bindings take precedence when the scene is reused.

static func install() -> void:
	_bind(&"r03_left", [KEY_A, KEY_LEFT], JOY_BUTTON_DPAD_LEFT, -1.0)
	_bind(&"r03_right", [KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT, 1.0)
	_bind(&"r03_jump", [KEY_SPACE, KEY_W, KEY_UP], JOY_BUTTON_A)
	_bind(&"r03_walk", [KEY_SHIFT], JOY_BUTTON_LEFT_SHOULDER)

static func _bind(action: StringName, keys: Array, button: JoyButton, stick := 0.0) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.20)
	for code in keys:
		var key := InputEventKey.new()
		key.physical_keycode = code
		InputMap.action_add_event(action, key)
	var pad := InputEventJoypadButton.new()
	pad.button_index = button
	pad.device = -1
	InputMap.action_add_event(action, pad)
	if stick != 0.0:
		var axis := InputEventJoypadMotion.new()
		axis.axis = JOY_AXIS_LEFT_X
		axis.axis_value = stick
		axis.device = -1
		InputMap.action_add_event(action, axis)
