extends SceneTree

const EXPECTED_CHECKS := 37
const WINDOW_ONLY_CHECKS := 3
const TIMEOUT_SECONDS := 60.0
const EYE := Vector3(0.0, 1.6, 0.0)
const SPOTS := {
	"BowlNote": [Vector3(4.0, 0.0, 2.7), Vector3(4.0, 0.91, 3.8)],
	"Note": [Vector3(2.5, 0.0, -0.8), Vector3(2.5, 0.91, -2.0)],
	"Photo": [Vector3(-4.0, 0.0, 2.7), Vector3(-4.0, 0.81, 3.8)],
	"Bowl": [Vector3(2.5, 0.0, 2.7), Vector3(2.5, 0.76, 1.5)],
}
const TARGETS: Array[Vector2] = [
	Vector2(40.0, 50.0),
	Vector2(190.0, 50.0),
	Vector2(40.0, 200.0),
	Vector2(190.0, 200.0),
]
const GRAB := Vector2(20.0, 30.0)
const TODO_START := "Phục chế xong tấm ảnh rồi ra khỏi nhà."
const TODO_BOWL := "Tìm cái bát sứt có con cá."
const SEEN_BOWL := "Tờ giấy ghi: bát của Út sứt một miếng, đáy có con cá. Có người đã cất nó đi."
const SEEN_PHOTO := "Ảnh đã vá đủ bốn mảnh."
const NOTE_HEAD := "Bát thằng Út sứt một miếng, đáy có con cá. "
const NOTE_TAIL := " Chỗ cất ướt quanh năm."
const NOTE_BOWL := NOTE_HEAD + "Tôi cất rồi. Đừng ai dọn nó ra mâm nữa." + NOTE_TAIL

var failures := 0
var checks := 0
var completions := 0
var room: Node
var player: CharacterBody3D
var head: Node3D
var prompt: Label
var notebook: Panel
var ui: CanvasLayer


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	var groups: Array[Callable] = [
		test_start,
		test_keys,
		test_mouse_mode,
		test_frozen,
		test_busy,
		test_holding,
		test_bowl_note,
		test_photo,
		test_events,
	]
	for group in groups:
		if not await _load_room():
			print("FAIL load room")
			quit(1)
			return
		await group.call()

	_release_all()
	var expected := EXPECTED_CHECKS
	if not _is_headless():
		expected += WINDOW_ONLY_CHECKS
	if checks != expected:
		failures += 1
		print("FAIL ran %d of %d checks" % [checks, expected])
	print("RESULT: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func test_start() -> void:
	_check(not notebook.visible and not player.call("is_notebook_open"), "notebook hidden")
	_check(_todo() == PackedStringArray([TODO_START]), "one task at start")
	_check(_seen().is_empty(), "nothing seen at start")
	_check((notebook.get_node("SeenText") as Label).text == "Chưa có gì.", "empty text")
	var ignored := notebook.mouse_filter == Control.MOUSE_FILTER_IGNORE
	for node in notebook.find_children("*", "Control", true, false):
		ignored = ignored and (node as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE
	_check(ignored, "notebook controls ignore the mouse")


func test_keys() -> void:
	await _tap_key(KEY_TAB)
	_check(notebook.visible, "Tab opens")
	var was_open := notebook.visible
	await _tap_key(KEY_TAB)
	_check(was_open and not notebook.visible, "Tab closes")
	await _tap_key(KEY_TAB)
	was_open = notebook.visible
	await _tap_key(KEY_ESCAPE)
	_check(was_open and not notebook.visible, "Esc closes")
	await _send_key(KEY_TAB, true)
	for i in 3:
		await _send_key(KEY_TAB, true, true)
	_check(notebook.visible, "holding Tab opens once")
	await _send_key(KEY_TAB, false)
	was_open = notebook.visible
	await _send_key(KEY_TAB, true)
	for i in 3:
		await _send_key(KEY_TAB, true, true)
	_check(was_open and not notebook.visible, "held Tab closes and does not reopen")
	await _send_key(KEY_TAB, false)


func test_mouse_mode() -> void:
	if _is_headless():
		print("note: headless, mouse mode and left click with the notebook are NOT tested")
		return
	await _tap_key(KEY_TAB)
	var was_open := notebook.visible
	var captured: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_check(was_open and captured, "mouse stays captured when opening")
	await _tap_key(KEY_ESCAPE)
	captured = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_check(was_open and not notebook.visible and captured, "Esc keeps the mouse captured")
	await _tap_key(KEY_TAB)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _wait_frames(2)
	was_open = notebook.visible
	var unchanged: bool = Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	_check(was_open and unchanged, "left click does nothing")


func test_frozen() -> void:
	await _look("BowlNote")
	_check(prompt.visible, "prompt before opening")
	player.call("open_notebook")
	await _wait_frames(2)
	_check(notebook.visible and not prompt.visible, "prompt hidden while open")
	player.call("try_interact")
	_check(not player.call("is_reading") and _seen().is_empty(), "try_interact does nothing")
	await _tap_key(KEY_E)
	_check(notebook.visible and not player.call("is_reading"), "E does nothing")
	var from := player.global_position
	await _walk(30)
	_check(from.distance_to(player.global_position) < 0.01, "cannot walk while open")
	var yaw := player.rotation.y
	var pitch := head.rotation.x
	player.call("apply_mouse_look", Vector2(100.0, 100.0))
	var same := is_equal_approx(player.rotation.y, yaw) and is_equal_approx(head.rotation.x, pitch)
	_check(same, "cannot look while open")
	player.call("show_note", "x")
	_check(not player.call("is_reading"), "cannot read while open")
	player.call("start_patching", ui)
	_check(not player.call("is_patching") and not ui.visible, "cannot patch while open")
	player.global_position = Vector3(0.0, 2.0, 0.0)
	player.velocity = Vector3.ZERO
	await _wait_frames(20)
	_check(notebook.visible and player.global_position.y < 1.7, "gravity still applies")
	var was_open := notebook.visible
	player.call("close_notebook")
	player.global_position = SPOTS["BowlNote"][0]
	player.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	await _wait_frames(3)
	from = player.global_position
	await _walk(20)
	_check(was_open and from.distance_to(player.global_position) > 0.5, "can walk after closing")
	player.call("apply_mouse_look", Vector2(100.0, 0.0))
	_check(was_open and not is_zero_approx(player.rotation.y), "can look after closing")


func test_busy() -> void:
	await _look("Note")
	player.call("try_interact")
	var was_reading: bool = player.call("is_reading")
	await _tap_key(KEY_TAB)
	_check(was_reading and not notebook.visible, "Tab ignored while reading")
	player.call("close_note")
	await _look("Photo")
	player.call("try_interact")
	var was_patching: bool = player.call("is_patching")
	await _tap_key(KEY_TAB)
	_check(was_patching and not notebook.visible, "Tab ignored while patching")


func test_holding() -> void:
	var bowl := room.get_node("Bowl")
	await _look("Bowl")
	player.call("try_interact")
	await _wait_frames(3)
	await _tap_key(KEY_TAB)
	var was_open := notebook.visible
	await _tap_key(KEY_TAB)
	var held: bool = player.call("get_held_item") == bowl
	_check(was_open and not notebook.visible and held, "still holding the Bowl")


func test_bowl_note() -> void:
	await _look("BowlNote")
	player.call("try_interact")
	var label := player.get_node("HUD/NotePanel/NoteText") as Label
	_check(player.call("is_reading") and label.text == NOTE_BOWL, "BowlNote is shown")
	_check(_seen() == PackedStringArray([SEEN_BOWL]), "seen line from BowlNote")
	_check(_todo() == PackedStringArray([TODO_START, TODO_BOWL]), "task from BowlNote")
	var seen_text := (notebook.get_node("SeenText") as Label).text
	var todo_text := (notebook.get_node("TodoText") as Label).text
	_check(seen_text.contains(SEEN_BOWL) and todo_text.contains(TODO_BOWL), "labels updated")
	player.call("close_note")
	player.call("try_interact")
	var again: bool = player.call("is_reading")
	_check(again and _seen().size() == 1 and _todo().size() == 2, "reading twice adds nothing")
	player.call("close_note")
	await _look("Note")
	player.call("try_interact")
	var old: bool = player.call("is_reading")
	_check(old and _seen().size() == 1 and _todo().size() == 2, "old Note adds nothing")


func test_photo() -> void:
	ui.connect("completed", _count_completed)
	completions = 0
	await _look("Photo")
	player.call("try_interact")
	player.call("stop_patching")
	player.call("try_interact")
	for i in 3:
		_drag(i, TARGETS[i])
	_check(_seen().is_empty(), "three pieces record nothing")
	_drag(3, TARGETS[3])
	_check(_seen() == PackedStringArray([SEEN_PHOTO]), "four pieces record one line")
	var links := ui.get_signal_connection_list("completed").size()
	_check(completions == 1 and links == 2, "completed once, connected once")
	player.call("stop_patching")
	player.call("start_patching", ui)
	_drag(3, TARGETS[3])
	_check(completions == 1 and _seen().size() == 1, "reopening adds nothing")


func test_events() -> void:
	player.call("record", &"unknown_event")
	_check(_seen().is_empty() and _todo().size() == 1, "unknown event ignored")
	player.call("record", &"photo_done")
	player.call("record", &"photo_done")
	_check(_seen() == PackedStringArray([SEEN_PHOTO]), "repeated event ignored")
	player.call("record", &"bowl_note_read")
	_check(_seen() == PackedStringArray([SEEN_PHOTO, SEEN_BOWL]), "lines keep event order")


func _load_room() -> bool:
	_release_all()
	if room != null:
		root.remove_child(room)
		room.queue_free()
		room = null
	var packed := load("res://scenes/test_room.tscn") as PackedScene
	if packed == null or not packed.can_instantiate():
		return false
	room = packed.instantiate()
	root.add_child(room)
	await _wait_frames(5)
	player = room.get_node_or_null("Player") as CharacterBody3D
	if player == null or not player.has_method("open_notebook"):
		return false
	head = player.get_node_or_null("Head") as Node3D
	prompt = player.get_node_or_null("HUD/Prompt") as Label
	notebook = player.get_node_or_null("HUD/NotebookPanel") as Panel
	ui = room.get_node_or_null("Photo/PatchUI") as CanvasLayer
	for key: String in SPOTS:
		if room.get_node_or_null(key) == null:
			return false
	return head != null and prompt != null and notebook != null and ui != null


func _look(key: String) -> void:
	var spot: Vector3 = SPOTS[key][0]
	var point: Vector3 = SPOTS[key][1]
	player.global_position = spot
	player.velocity = Vector3.ZERO
	var to := point - (spot + EYE)
	player.rotation = Vector3(0.0, atan2(-to.x, -to.z), 0.0)
	head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), 0.0, 0.0)
	await _wait_frames(3)


func _todo() -> PackedStringArray:
	return notebook.call("todo_entries")


func _seen() -> PackedStringArray:
	return notebook.call("seen_entries")


func _drag(index: int, destination: Vector2) -> void:
	var from: Vector2 = ui.call("piece_position", index)
	ui.call("begin_drag", from + GRAB)
	ui.call("drag_to", destination + GRAB)
	ui.call("end_drag")


func _count_completed() -> void:
	completions += 1


func _walk(frames: int) -> void:
	Input.action_press(&"move_forward")
	await _wait_frames(frames)
	_release_all()


func _send_key(code: Key, pressed: bool, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await _wait_frames(2)


func _tap_key(code: Key) -> void:
	await _send_key(code, true)
	await _send_key(code, false)


func _release_all() -> void:
	for action: StringName in [&"move_forward", &"interact", &"notebook"]:
		if InputMap.has_action(action):
			Input.action_release(action)


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _on_timeout() -> void:
	print("FAIL timeout")
	quit(1)
