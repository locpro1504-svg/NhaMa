extends SceneTree

const EXPECTED_CHECKS := 49
const WINDOW_ONLY_CHECKS := 2
const TIMEOUT_SECONDS := 60.0
const EYE := Vector3(0.0, 1.6, 0.0)
const PHOTO_STAND := Vector3(-4.0, 0.0, 2.7)
const PHOTO_AIM := Vector3(-4.0, 0.81, 3.8)
const BOWL_STAND := Vector3(2.5, 0.0, 2.7)
const BOWL_AIM := Vector3(2.5, 0.76, 1.5)
const PROMPT := "[E] Vá ảnh"
const DONE_TEXT := "Ảnh đã vá xong."
const STARTS: Array[Vector2] = [
	Vector2(620.0, 230.0),
	Vector2(450.0, 230.0),
	Vector2(620.0, 50.0),
	Vector2(450.0, 50.0),
]
const TARGETS: Array[Vector2] = [
	Vector2(40.0, 50.0),
	Vector2(190.0, 50.0),
	Vector2(40.0, 200.0),
	Vector2(190.0, 200.0),
]
const GRAB := Vector2(20.0, 30.0)

var failures := 0
var checks := 0
var room: Node
var player: CharacterBody3D
var head: Node3D
var prompt: Label
var photo: Node3D
var ui: CanvasLayer
var board: Control
var message: Label


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	var groups: Array[Callable] = [
		test_target,
		test_open_and_close,
		test_keys,
		test_drag,
		test_snap,
		test_locked_and_bounds,
		test_reopen,
		test_mouse_events,
		test_hidden,
		test_complete,
		test_holding_bowl,
		test_mouse_mode,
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


func test_target() -> void:
	await _aim(PHOTO_STAND, PHOTO_AIM)
	_check(player.call("interact_target") == photo, "target Photo")
	_check(prompt.visible and prompt.text == PROMPT, "prompt on Photo")
	_check(not ui.visible, "PatchUI hidden at start")


func test_open_and_close() -> void:
	await _open()
	_check(ui.visible and player.call("is_patching"), "PatchUI opens")
	_check(not prompt.visible, "prompt hidden while patching")
	player.call("show_note", "x")
	_check(not player.call("is_reading"), "cannot read a note while patching")
	player.rotation.y = -PI / 2.0
	var from := player.global_position
	await _walk(30)
	_check(from.distance_to(player.global_position) < 0.01, "cannot walk while patching")
	var yaw := player.rotation.y
	var pitch := head.rotation.x
	player.call("apply_mouse_look", Vector2(100.0, 100.0))
	var same := is_equal_approx(player.rotation.y, yaw) and is_equal_approx(head.rotation.x, pitch)
	_check(same, "cannot look while patching")

	var was_open := ui.visible
	player.call("try_interact")
	_check(was_open and not ui.visible and not player.call("is_patching"), "try_interact closes")
	from = player.global_position
	await _walk(20)
	_check(from.distance_to(player.global_position) > 0.5, "can walk after closing")
	yaw = player.rotation.y
	player.call("apply_mouse_look", Vector2(100.0, 0.0))
	_check(not is_equal_approx(player.rotation.y, yaw), "can look after closing")


func test_keys() -> void:
	await _aim(PHOTO_STAND, PHOTO_AIM)
	await _tap_key(KEY_E)
	_check(ui.visible, "E opens")
	var was_open := ui.visible
	await _tap_key(KEY_E)
	_check(was_open and not ui.visible, "E closes")

	await _tap_key(KEY_E)
	was_open = ui.visible
	await _tap_key(KEY_ESCAPE)
	_check(was_open and not ui.visible, "Esc closes")

	await _send_key(KEY_E, true)
	for i in 3:
		await _send_key(KEY_E, true, true)
	_check(ui.visible, "holding E opens once")
	await _send_key(KEY_E, false)
	was_open = ui.visible
	await _send_key(KEY_E, true)
	for i in 3:
		await _send_key(KEY_E, true, true)
	_check(was_open and not ui.visible, "held E closes and does not reopen")
	await _send_key(KEY_E, false)


func test_drag() -> void:
	var placed := true
	for i in STARTS.size():
		placed = placed and _at(i, STARTS[i])
	_check(placed, "fixed start positions")
	await _open()
	ui.call("begin_drag", STARTS[0] + GRAB)
	ui.call("drag_to", Vector2(300.0, 200.0))
	_check(_at(0, Vector2(300.0, 200.0) - GRAB), "drag keeps the grab offset")
	var piece := board.get_node("Pieces/Piece0")
	_check(piece.get_index() == piece.get_parent().get_child_count() - 1, "dragged piece on top")
	ui.call("end_drag")

	_drag(1, STARTS[2])
	ui.call("begin_drag", STARTS[2] + GRAB)
	ui.call("drag_to", Vector2(400.0, 100.0))
	ui.call("end_drag")
	var top_moved := _at(1, Vector2(400.0, 100.0) - GRAB) and _at(2, STARTS[2])
	_check(top_moved, "overlap picks the top piece")


func test_snap() -> void:
	await _open()
	_drag(0, TARGETS[0] + Vector2(30.0, 0.0))
	_check(ui.call("is_locked", 0) and _at(0, TARGETS[0]), "30 px snaps and locks")
	var near := TARGETS[1] + Vector2(0.0, 31.0)
	_drag(1, near)
	_check(not ui.call("is_locked", 1) and _at(1, near), "31 px does not lock")
	near = TARGETS[2] + Vector2(22.0, 22.0)
	_drag(2, near)
	_check(not ui.call("is_locked", 2) and _at(2, near), "31 px diagonal does not lock")
	_drag(3, TARGETS[1])
	_check(not ui.call("is_locked", 3) and _at(3, TARGETS[1]), "other target does not lock")


func test_locked_and_bounds() -> void:
	await _open()
	_drag(1, TARGETS[0])
	_drag(0, TARGETS[0])
	_check(ui.call("is_locked", 0), "piece locks over a stray piece")
	_drag(1, Vector2(300.0, 20.0))
	_check(_at(1, Vector2(300.0, 20.0)), "locked piece does not cover the stray piece")
	ui.call("begin_drag", TARGETS[0] + GRAB)
	ui.call("drag_to", Vector2(500.0, 300.0))
	ui.call("end_drag")
	_check(_at(0, TARGETS[0]), "locked piece cannot be dragged")
	_drag(2, Vector2(-500.0, -500.0))
	_check(_at(2, Vector2.ZERO), "stays inside top left")
	_drag(3, Vector2(5000.0, 5000.0))
	_check(_at(3, Vector2(650.0, 250.0)), "stays inside bottom right")


func test_reopen() -> void:
	await _open()
	_drag(0, TARGETS[0])
	_drag(1, Vector2(300.0, 20.0))
	var near := TARGETS[2] + Vector2(10.0, 0.0)
	ui.call("begin_drag", STARTS[2] + GRAB)
	ui.call("drag_to", near + GRAB)
	var was_open := ui.visible
	player.call("stop_patching")
	_check(was_open and not ui.visible, "closes during a drag")
	await _open()
	ui.call("drag_to", Vector2(400.0, 300.0))
	ui.call("end_drag")
	_check(ui.visible and _at(2, near), "piece is not dragged after reopening")
	_check(not ui.call("is_locked", 2), "closing during a drag does not lock")
	_check(ui.call("is_locked", 0) and _at(0, TARGETS[0]), "locked piece is kept")
	_check(_at(1, Vector2(300.0, 20.0)), "moved piece is kept")


func test_mouse_events() -> void:
	await _open()
	_mouse_button(STARTS[0] + GRAB, true)
	_mouse_motion(Vector2(300.0, 200.0))
	_check(_at(0, Vector2(300.0, 200.0) - GRAB), "mouse drags a piece")
	_mouse_button(TARGETS[0] + GRAB, false)
	_check(ui.call("is_locked", 0) and _at(0, TARGETS[0]), "mouse release snaps")
	_mouse_motion(Vector2(500.0, 300.0))
	_check(_at(0, TARGETS[0]), "motion after release moves nothing")


func test_hidden() -> void:
	_mouse_button(STARTS[0] + GRAB, true)
	_mouse_motion(Vector2(300.0, 200.0))
	_mouse_button(Vector2(300.0, 200.0), false)
	_check(not ui.visible and _at(0, STARTS[0]), "hidden UI ignores the mouse")
	await _open()
	var was_open := ui.visible
	player.call("stop_patching")
	_mouse_button(STARTS[0] + GRAB, true)
	_mouse_motion(Vector2(300.0, 200.0))
	_mouse_button(Vector2(300.0, 200.0), false)
	_check(was_open and _at(0, STARTS[0]), "closed UI ignores the mouse")


func test_complete() -> void:
	await _open()
	for i in 3:
		_drag(i, TARGETS[i])
	_check(not message.visible and not ui.call("is_complete"), "three pieces: not complete")
	_drag(3, TARGETS[3])
	_check(ui.call("is_complete"), "four pieces: complete")
	_check(message.visible and message.text == DONE_TEXT, "Message is shown")
	_check(ui.visible and player.call("is_patching"), "stays open when complete")
	var was_open := ui.visible
	await _tap_key(KEY_E)
	_check(was_open and not ui.visible, "complete UI closes")
	await _aim(PHOTO_STAND, PHOTO_AIM)
	_check(player.call("interact_target") == null and not prompt.visible, "no prompt when done")
	player.call("try_interact")
	await _tap_key(KEY_E)
	_check(not ui.visible and not player.call("is_patching"), "cannot reopen")


func test_holding_bowl() -> void:
	var bowl := room.get_node("Bowl")
	await _aim(BOWL_STAND, BOWL_AIM)
	player.call("try_interact")
	await _wait_frames(3)
	_check(player.call("get_held_item") == bowl, "holds the Bowl")
	await _open()
	_check(ui.visible and player.call("get_held_item") == bowl, "patches while holding")
	var was_open := ui.visible
	player.call("stop_patching")
	_check(was_open and player.call("get_held_item") == bowl, "still holding after closing")


func test_mouse_mode() -> void:
	if _is_headless():
		print("note: headless, mouse mode when opening and closing is NOT tested")
		return
	await _aim(PHOTO_STAND, PHOTO_AIM)
	await _tap_key(KEY_E)
	_mouse_button(Vector2(5.0, 5.0), true)
	_mouse_button(Vector2(5.0, 5.0), false)
	_check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "mouse visible while patching")
	var was_open := ui.visible
	await _tap_key(KEY_ESCAPE)
	var captured: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_check(was_open and captured, "mouse captured after closing")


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
	photo = room.get_node_or_null("Photo") as Node3D
	if player == null or not player.has_method("is_patching") or photo == null:
		return false
	head = player.get_node_or_null("Head") as Node3D
	prompt = player.get_node_or_null("HUD/Prompt") as Label
	ui = photo.get_node_or_null("PatchUI") as CanvasLayer
	if ui == null or not ui.has_method("begin_drag"):
		return false
	board = ui.get_node_or_null("Board") as Control
	message = ui.get_node_or_null("Board/Message") as Label
	return head != null and prompt != null and board != null and message != null


func _aim(spot: Vector3, point: Vector3) -> void:
	player.global_position = spot
	player.velocity = Vector3.ZERO
	var to := point - (spot + EYE)
	player.rotation = Vector3(0.0, atan2(-to.x, -to.z), 0.0)
	head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), 0.0, 0.0)
	await _wait_frames(3)


func _open() -> void:
	await _aim(PHOTO_STAND, PHOTO_AIM)
	player.call("try_interact")
	await _wait_frames(2)


func _walk(frames: int) -> void:
	Input.action_press(&"move_forward")
	await _wait_frames(frames)
	_release_all()


func _drag(index: int, destination: Vector2) -> void:
	var from: Vector2 = ui.call("piece_position", index)
	ui.call("begin_drag", from + GRAB)
	ui.call("drag_to", destination + GRAB)
	ui.call("end_drag")


func _at(index: int, expected: Vector2) -> bool:
	var actual: Vector2 = ui.call("piece_position", index)
	return actual.distance_to(expected) < 0.01


func _screen(point: Vector2) -> Vector2:
	return board.get_global_transform_with_canvas() * point


func _mouse_button(point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = _screen(point)
	root.push_input(event, true)


func _mouse_motion(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = _screen(point)
	root.push_input(event, true)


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
	for action: StringName in [&"move_forward", &"interact"]:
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
