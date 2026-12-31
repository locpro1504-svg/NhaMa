extends SceneTree

const ACTIONS := {
	&"move_forward": KEY_W,
	&"move_back": KEY_S,
	&"move_left": KEY_A,
	&"move_right": KEY_D,
	&"sprint": KEY_SHIFT,
	&"interact": KEY_E,
}

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var packed: PackedScene = load("res://scenes/test_room.tscn")
	if packed == null:
		check(false, "load test_room.tscn")
		quit(1)
		return
	var room := packed.instantiate()
	root.add_child(room)
	await process_frame

	for action: StringName in ACTIONS:
		var event := InputEventKey.new()
		event.physical_keycode = ACTIONS[action]
		var found := InputMap.has_action(action) and InputMap.action_has_event(action, event)
		check(found, "action %s" % action)

	for body_name in ["Floor", "WallNorth", "WallSouth", "WallEast", "WallWest"]:
		var body := room.get_node_or_null(body_name)
		var ok := body is StaticBody3D
		if ok:
			var shape := body.get_node_or_null("CollisionShape3D") as CollisionShape3D
			ok = shape != null and shape.shape != null and not shape.disabled
		check(ok, "collision %s" % body_name)

	check(not room.find_children("*", "Light3D", true, false).is_empty(), "has a light")
	check(root.get_camera_3d() != null, "has a current camera")

	print("RESULT: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func check(ok: bool, label: String) -> void:
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1
