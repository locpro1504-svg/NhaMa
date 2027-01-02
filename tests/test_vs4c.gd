extends SceneTree

const EXPECTED_CHECKS := 23
const TIMEOUT_SECONDS := 60.0
const ROOM_PATH := "res://scenes/test_room.tscn"
const EYE := Vector3(0.0, 1.6, 0.0)
const SPOTS := {
	"Bowl": [Vector3(2.5, 0.0, 2.7), Vector3(2.5, 0.76, 1.5)],
	"Chest": [Vector3(-2.5, 0.0, -1.2), Vector3(-2.5, 0.3, -2.5)],
	"BowlNote": [Vector3(4.0, 0.0, 2.7), Vector3(4.0, 0.91, 3.8)],
	"Photo": [Vector3(-4.0, 0.0, 2.7), Vector3(-4.0, 0.81, 3.8)],
}
const BOWLS: Array[String] = ["Bowl", "BowlTrue", "BowlChest", "BowlCupboard"]
const PIECE_START := Vector2(620.0, 230.0)
const PIECE_TARGET := Vector2(40.0, 50.0)
const GRAB := Vector2(20.0, 30.0)
const TODO_START := "Phục chế xong tấm ảnh rồi ra khỏi nhà."
const SEEN_BOWL := "Tờ giấy ghi: bát của Út sứt một miếng, đáy có con cá. Có người đã cất nó đi."
const NOTE_HEAD := "Bát thằng Út sứt một miếng, đáy có con cá. "
const NOTE_TAIL := " Chỗ cất ướt quanh năm."
const NOTE_BOWL := NOTE_HEAD + "Tôi cất rồi. Đừng ai dọn nó ra mâm nữa." + NOTE_TAIL

var failures := 0
var checks := 0
var loads := 0


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	root.child_entered_tree.connect(_on_child_entered)
	var groups: Array[Callable] = [
		_test_action,
		_test_note,
		_test_reset,
		_test_busy.bind("reading"),
		_test_busy.bind("notebook"),
		_test_busy.bind("patching"),
		_test_busy.bind("inspecting"),
		_test_hold,
		_test_twice,
		_test_current_scene,
	]
	for group in groups:
		if not await _load_room():
			print("FAIL load room")
			quit(1)
			return
		await group.call()
	if checks != EXPECTED_CHECKS:
		failures += 1
		print("FAIL ran %d of %d checks" % [checks, EXPECTED_CHECKS])
	print("RESULT: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func _test_action() -> void:
	_check(_one_key_each(), "1 one F5 event before reload")
	await _tap_key(KEY_F5)
	_check(_one_key_each(), "1 one F5 event after reload")


func _test_note() -> void:
	await _interact("BowlNote")
	var label := _player().get_node("HUD/NotePanel/NoteText") as Label
	_check(label.text == NOTE_BOWL, "2 new BowlNote text")
	_check(_entries("seen_entries") == PackedStringArray([SEEN_BOWL]), "2 notebook line unchanged")


func _test_reset() -> void:
	var start := _player().global_transform
	var look: Vector3 = _player().get_node("Head").rotation
	var bowls := _bowl_transforms()
	await _interact("Chest")
	await _interact("BowlNote")
	_player().call("close_note")
	await _interact("Photo")
	var ui := _room().get_node("Photo/PatchUI")
	ui.call("begin_drag", PIECE_START + GRAB)
	ui.call("drag_to", PIECE_TARGET + GRAB)
	ui.call("end_drag")
	var locked: bool = ui.call("is_locked", 0)
	_player().call("stop_patching")
	await _interact("Bowl")
	var changed: bool = locked and _room().get_node("Chest").call("is_open")
	changed = changed and _player().call("get_held_item") != null
	_check(changed and not _entries("seen_entries").is_empty(), "3 state changed")
	var old_id := _room().get_instance_id()
	await _tap_key(KEY_F5)
	_check(_room().get_instance_id() != old_id, "3 new room node")
	_check(_room_count() == 1, "3 only one room")
	_check(not is_instance_id_valid(old_id), "3 old room freed")
	_check(_player().call("get_held_item") == null, "3 hands empty")
	_check(_same_bowls(bowls), "3 bowls back in place")
	_check(not _room().get_node("Chest").call("is_open"), "3 chest closed")
	var todo_reset := _entries("todo_entries") == PackedStringArray([TODO_START])
	_check(todo_reset and _entries("seen_entries").is_empty(), "3 notebook reset")
	ui = _room().get_node("Photo/PatchUI")
	var piece: Vector2 = ui.call("piece_position", 0)
	_check(piece.is_equal_approx(PIECE_START) and not ui.call("is_locked", 0), "3 photo reset")
	var now := _player().global_transform
	var head: Vector3 = _player().get_node("Head").rotation
	var same := now.origin.distance_to(start.origin) < 0.01 and head.is_equal_approx(look)
	_check(same and now.basis.is_equal_approx(start.basis), "3 player position and view reset")


func _test_busy(state: String) -> void:
	var method := "is_notebook_open" if state == "notebook" else "is_" + state
	if state == "reading":
		await _aim("BowlNote")
		await _tap_key(KEY_E)
	elif state == "notebook":
		await _tap_key(KEY_TAB)
	elif state == "patching":
		await _aim("Photo")
		await _tap_key(KEY_E)
	else:
		await _interact("Bowl")
		await _tap_key(KEY_R)
	var entered: bool = _player().call(method)
	var old_id := _room().get_instance_id()
	await _tap_key(KEY_F5)
	var fresh := _room().get_instance_id() != old_id
	var clear: bool = not _player().call(method)
	_check(entered and fresh and clear, "4 F5 while %s" % state)


func _test_hold() -> void:
	loads = 0
	_send_key(KEY_F5, true)
	_send_key(KEY_F5, true, true)
	for i in 5:
		await _wait_frames(2)
		_send_key(KEY_F5, true, true)
	await _wait_frames(5)
	_check(loads == 1, "5 holding F5 reloads once (%d)" % loads)
	_send_key(KEY_F5, false)
	await _wait_frames(2)
	await _tap_key(KEY_F5)
	_check(loads == 2, "5 pressing again reloads again (%d)" % loads)


func _test_twice() -> void:
	loads = 0
	var room := _room()
	room.call("reload_room")
	room.call("reload_room")
	await _wait_frames(5)
	_check(loads == 1, "6 two calls in one frame reload once (%d)" % loads)


func _test_current_scene() -> void:
	current_scene = _room()
	var old_id := _room().get_instance_id()
	await _tap_key(KEY_F5)
	var moved := current_scene == _room() and _room().get_instance_id() != old_id
	_check(moved, "7 current_scene follows the new room")
	current_scene = null
	old_id = _room().get_instance_id()
	await _tap_key(KEY_F5)
	var fresh := _room().get_instance_id() != old_id
	_check(fresh and current_scene == null, "7 current_scene stays null")


func _load_room() -> bool:
	var old := root.get_node_or_null("TestRoom")
	if old != null:
		root.remove_child(old)
		old.queue_free()
	var packed := load(ROOM_PATH) as PackedScene
	if packed == null or not packed.can_instantiate():
		return false
	root.add_child(packed.instantiate())
	await _wait_frames(5)
	var room := root.get_node_or_null("TestRoom")
	if room == null or not room.has_method("reload_room"):
		return false
	return room.get_node_or_null("Player") != null


func _room() -> Node:
	return root.get_node("TestRoom")


func _player() -> CharacterBody3D:
	return _room().get_node("Player") as CharacterBody3D


func _room_count() -> int:
	var count := 0
	for child in root.get_children():
		if child.scene_file_path == ROOM_PATH:
			count += 1
	return count


func _one_key_each() -> bool:
	if not InputMap.has_action(&"reload_room"):
		return false
	for action: StringName in _room().get("KEY_BINDINGS"):
		if InputMap.action_get_events(action).size() != 1:
			return false
	var event := InputMap.action_get_events(&"reload_room")[0] as InputEventKey
	return event != null and event.physical_keycode == KEY_F5


func _entries(method: String) -> PackedStringArray:
	return _player().get_node("HUD/NotebookPanel").call(method)


func _bowl_transforms() -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for key in BOWLS:
		result.append((_room().get_node(key) as Node3D).transform)
	return result


func _same_bowls(expected: Array[Transform3D]) -> bool:
	for i in BOWLS.size():
		var bowl := _room().get_node_or_null(BOWLS[i]) as Node3D
		if bowl == null or not bowl.transform.is_equal_approx(expected[i]):
			return false
	return true


func _aim(key: String) -> void:
	var spot: Vector3 = SPOTS[key][0]
	var point: Vector3 = SPOTS[key][1]
	var player := _player()
	player.global_position = spot
	player.velocity = Vector3.ZERO
	var to := point - (spot + EYE)
	player.rotation = Vector3(0.0, atan2(-to.x, -to.z), 0.0)
	var head := player.get_node("Head") as Node3D
	head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), 0.0, 0.0)
	await _wait_frames(3)


func _interact(key: String) -> void:
	await _aim(key)
	_player().call("try_interact")
	await _wait_frames(3)


func _send_key(code: Key, pressed: bool, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap_key(code: Key) -> void:
	_send_key(code, true)
	await _wait_frames(3)
	_send_key(code, false)
	await _wait_frames(3)


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _on_child_entered(node: Node) -> void:
	if node.name == &"TestRoom":
		loads += 1


func _on_timeout() -> void:
	print("FAIL timeout")
	quit(1)
