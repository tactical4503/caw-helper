extends Node
## Input map (autoload "Controls"), built in code so the bindings live in one
## readable place, plus which device was used last for on-screen prompts.

signal device_changed(gamepad: bool)

var gamepad := false

# action: [keys/mouse buttons, joypad buttons, joypad axes as [axis, sign]]
const BINDINGS := {
	"move_forward": [[KEY_W, KEY_UP], [], [[JOY_AXIS_LEFT_Y, -1.0]]],
	"move_back": [[KEY_S, KEY_DOWN], [], [[JOY_AXIS_LEFT_Y, 1.0]]],
	"move_left": [[KEY_A, KEY_LEFT], [], [[JOY_AXIS_LEFT_X, -1.0]]],
	"move_right": [[KEY_D, KEY_RIGHT], [], [[JOY_AXIS_LEFT_X, 1.0]]],
	"look_left": [[], [], [[JOY_AXIS_RIGHT_X, -1.0]]],
	"look_right": [[], [], [[JOY_AXIS_RIGHT_X, 1.0]]],
	"look_up": [[], [], [[JOY_AXIS_RIGHT_Y, -1.0]]],
	"look_down": [[], [], [[JOY_AXIS_RIGHT_Y, 1.0]]],
	"jump": [[KEY_SPACE], [JOY_BUTTON_A], []],
	"dodge": [[KEY_SHIFT], [JOY_BUTTON_B], []],
	"attack_light": [[MOUSE_BUTTON_LEFT], [JOY_BUTTON_RIGHT_SHOULDER], []],
	"attack_heavy": [[MOUSE_BUTTON_RIGHT], [], [[JOY_AXIS_TRIGGER_LEFT, 1.0]]],
	"guard": [[KEY_Q], [JOY_BUTTON_LEFT_SHOULDER], []],
	"lock_on": [[MOUSE_BUTTON_MIDDLE, KEY_TAB], [JOY_BUTTON_RIGHT_STICK], []],
	"gadget": [[KEY_F], [], [[JOY_AXIS_TRIGGER_RIGHT, 1.0]]],
	"flask": [[KEY_R], [JOY_BUTTON_X], []],
	"walk": [[KEY_ALT], [], []],
	"dummy_hostile": [[KEY_T], [JOY_BUTTON_BACK], []],
	"pause": [[KEY_ESCAPE], [JOY_BUTTON_START], []],
	"debug_overlay": [[KEY_F3], [], []],
	"help": [[KEY_H], [], []],
}

const PROMPTS := {
	"attack_light": ["LMB", "RB"],
	"attack_heavy": ["RMB", "LT"],
	"guard": ["Q", "LB"],
	"jump": ["SPACE", "A"],
	"dodge": ["SHIFT", "B"],
	"lock_on": ["MMB / TAB", "R3"],
	"gadget": ["F", "RT"],
	"flask": ["R", "X"],
	"dummy_hostile": ["T", "VIEW"],
}


func _enter_tree() -> void:
	for action in BINDINGS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.2)
		var b: Array = BINDINGS[action]
		for k in b[0]:
			if k is int and k <= MOUSE_BUTTON_XBUTTON2 and k >= MOUSE_BUTTON_LEFT and k < 32:
				var mb := InputEventMouseButton.new()
				mb.button_index = k
				InputMap.action_add_event(action, mb)
			else:
				var ke := InputEventKey.new()
				ke.physical_keycode = k
				InputMap.action_add_event(action, ke)
		for jb in b[1]:
			var je := InputEventJoypadButton.new()
			je.button_index = jb
			InputMap.action_add_event(action, je)
		for ax in b[2]:
			var ja := InputEventJoypadMotion.new()
			ja.axis = ax[0]
			ja.axis_value = ax[1]
			InputMap.action_add_event(action, ja)
	InputMap.action_set_deadzone("attack_heavy", 0.4)
	InputMap.action_set_deadzone("gadget", 0.4)


func _input(event: InputEvent) -> void:
	var pad := event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.4)
	var kbm := event is InputEventKey or event is InputEventMouseButton or (event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length() > 2.0)
	if pad and not gamepad:
		gamepad = true
		device_changed.emit(true)
	elif kbm and gamepad:
		gamepad = false
		device_changed.emit(false)


func prompt(action: String) -> String:
	if not PROMPTS.has(action):
		return ""
	return PROMPTS[action][1 if gamepad else 0]
