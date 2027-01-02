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
	&"reload_room": KEY_F5,
}

var _reload_pending := false


func _ready() -> void:
	_register_actions()


func _unhandled_input(event: InputEvent) -> void:
	# is_action_pressed mặc định bỏ qua echo, nên giữ phím không tải lại lần nữa.
	if OS.is_debug_build() and event.is_action_pressed(&"reload_room"):
		get_viewport().set_input_as_handled()
		reload_room()


func reload_room() -> void:
	if _reload_pending:
		return
	_reload_pending = true
	_replace_room.call_deferred()


func _replace_room() -> void:
	var packed := load(scene_file_path) as PackedScene
	if packed == null:
		_reload_pending = false
		push_error("Không tải lại được phòng: %s" % scene_file_path)
		return
	# Lấy các tham chiếu trước khi gỡ node khỏi cây.
	var tree := get_tree()
	var parent := get_parent()
	var index := get_index()
	var was_current := tree.current_scene == self
	var room := packed.instantiate()
	room.name = name
	parent.remove_child(self)
	parent.add_child(room)
	parent.move_child(room, index)
	if was_current:
		tree.current_scene = room
	queue_free()


func _register_actions() -> void:
	for action: StringName in KEY_BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)

		var event := InputEventKey.new()
		event.physical_keycode = KEY_BINDINGS[action]
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

		print("InputMap: %s = %s" % [action, event.as_text()])
