extends Node3D

const KEY_BINDINGS := {
	&"move_forward": KEY_W,
	&"move_back": KEY_S,
	&"move_left": KEY_A,
	&"move_right": KEY_D,
	&"sprint": KEY_SHIFT,
	&"interact": KEY_E,
	&"notebook": KEY_TAB,
	&"inspect": KEY_R,
}


func _ready() -> void:
	_register_actions()


func _register_actions() -> void:
	for action: StringName in KEY_BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)

		var event := InputEventKey.new()
		event.physical_keycode = KEY_BINDINGS[action]
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

		print("InputMap: %s = %s" % [action, event.as_text()])
