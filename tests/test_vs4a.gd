extends SceneTree

const EXPECTED_CHECKS := 53
const WINDOW_ONLY_CHECKS := 2
const TIMEOUT_SECONDS := 60.0
const EYE := Vector3(0.0, 1.6, 0.0)
const OPEN_FLOOR := Vector3(0.0, 0.0, 3.0)
const SPOTS := {
	"Bowl": [Vector3(2.5, 0.0, 2.7), Vector3(2.5, 0.76, 1.5)],
	"BowlTrue": [Vector3(4.2, 0.0, 0.2), Vector3(4.2, 0.76, -1.0)],
	"BowlChest": [Vector3(-2.28, 0.0, -1.2), Vector3(-2.28, 0.47, -2.5)],
	"BowlCupboard": [Vector3(-3.4, 0.0, -1.3), Vector3(-4.6, 0.86, -1.3)],
	"OldChestAim": [Vector3(-2.5, 0.0, -1.2), Vector3(-2.5, 0.3, -2.5)],
	"Tray": [Vector3(-2.5, 0.0, 2.7), Vector3(-2.5, 0.58, 1.5)],
	"Note": [Vector3(2.5, 0.0, -0.8), Vector3(2.5, 0.91, -2.0)],
	"Photo": [Vector3(-4.0, 0.0, 2.7), Vector3(-4.0, 0.81, 3.8)],
}
# Tên bát: [chipped, has_fish]
const BOWLS := {
	"BowlTrue": [true, true],
	"Bowl": [true, false],
	"BowlChest": [false, true],
	"BowlCupboard": [false, false],
}

var failures := 0
var checks := 0
var room: Node
var player: CharacterBody3D
var head: Node3D
var camera: Camera3D
var hold_point: Node3D
var prompt: Label
var hint: Label


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	var groups: Array[Callable] = [
		test_bowls,
		test_pick.bind("BowlTrue"),
		test_pick.bind("Bowl"),
		test_pick.bind("BowlCupboard"),
		test_chest,
		test_tray,
		test_view,
		test_keys,
		test_frozen,
		test_ignored,
		test_hint,
	]
	for group in groups:
		if not await _load_room():
			print("FAIL load room")
			quit(1)
			return
		await group.call()

	Input.action_release(&"move_forward")
	var expected := EXPECTED_CHECKS
	if DisplayServer.get_name() != "headless":
		expected += WINDOW_ONLY_CHECKS
	if checks != expected:
		failures += 1
		print("FAIL ran %d of %d checks" % [checks, expected])
	print("RESULT: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func test_bowls() -> void:
	for key: String in BOWLS:
		var bowl := room.get_node(key)
		var chipped: bool = BOWLS[key][0]
		var fish: bool = BOWLS[key][1]
		var flags: bool = bowl.get("chipped") == chipped and bowl.get("has_fish") == fish
		var nodes := bowl.has_node("Chip") == chipped and bowl.has_node("Fish") == fish
		_check(flags and nodes, "%s traits" % key)


func test_pick(key: String) -> void:
	var bowl := room.get_node(key)
	await _look(key)
	_check(_targets(key) and prompt.text == "[E] Nhặt bát", "%s target and prompt" % key)
	await _tap_key(KEY_E)
	_check(_held() == bowl, "%s picked up" % key)


func test_chest() -> void:
	await _look("BowlChest")
	_check(_targets("Chest"), "closed chest hides BowlChest")
	player.call("try_interact")
	await _wait_frames(3)
	_check(room.get_node("Chest").call("is_open"), "chest opens")
	await _look("OldChestAim")
	_check(player.call("interact_target") == null, "old aim still has no target")
	await test_pick("BowlChest")


func test_tray() -> void:
	var bowl := room.get_node("BowlTrue") as Node3D
	await _take("BowlTrue")
	await _look("Tray")
	player.call("try_interact")
	await _wait_frames(3)
	_check(_held() == null and bowl.get_parent() == room, "BowlTrue placed on Tray")
	var to := bowl.global_position + Vector3(0.0, 0.06, 0.0)
	await _aim(SPOTS["Tray"][0], to)
	player.call("try_interact")
	_check(_held() == bowl, "BowlTrue picked up again")


func test_view() -> void:
	await _take("BowlTrue")
	var bowl := _held()
	var mesh := bowl.get_node("MeshInstance3D") as Node3D
	var before := bowl.transform
	player.call("start_inspect")
	await _wait_frames(3)
	_check(player.call("is_inspecting") and _held() == bowl, "inspecting, still held")
	var to_camera := (camera.global_position - mesh.global_position).normalized()
	_check((-bowl.global_basis.y).normalized().dot(to_camera) > 0.99, "bottom faces camera")
	var distance := camera.global_position.distance_to(mesh.global_position)
	_check(distance >= 0.3 and distance <= 0.6, "distance 0.3 to 0.6 m")
	var local := camera.to_local(mesh.global_position)
	_check(Vector2(local.x, local.y).length() < 0.005 and local.z < 0.0, "screen center")
	player.call("stop_inspect")
	var back := bowl.get_parent() == hold_point and bowl.transform.is_equal_approx(before)
	_check(not player.call("is_inspecting") and back, "bowl back at HoldPoint")
	await _look("Tray")
	player.call("try_interact")
	var upright := bowl.global_basis.y.dot(Vector3.UP) > 0.999
	_check(_held() == null and upright, "placed bowl is upright")


func test_keys() -> void:
	await _take("Bowl")
	await _tap_key(KEY_R)
	_check(_inspecting(), "R inspects")
	var was := _inspecting()
	await _tap_key(KEY_R)
	_check(was and not _inspecting(), "R stops")
	await _tap_key(KEY_R)
	was = _inspecting()
	await _tap_key(KEY_ESCAPE)
	_check(was and not _inspecting(), "Esc stops")
	await _hold_key(KEY_R)
	_check(_inspecting(), "holding R inspects once")
	await _send_key(KEY_R, false)
	was = _inspecting()
	await _hold_key(KEY_R)
	_check(was and not _inspecting(), "holding R stops once")
	await _send_key(KEY_R, false)
	if DisplayServer.get_name() == "headless":
		print("note: headless, mouse mode and left click are NOT tested")
		return
	await _tap_key(KEY_R)
	was = _inspecting()
	await _tap_key(KEY_ESCAPE)
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_check(was and not _inspecting() and captured, "Esc keeps the mouse captured")
	await _tap_key(KEY_R)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _wait_frames(2)
	var visible_mode := Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	_check(_inspecting() and visible_mode, "left click does nothing")


func test_frozen() -> void:
	await _take("Bowl")
	await _look("Note")
	_check(prompt.visible, "prompt before inspecting")
	player.call("start_inspect")
	await _wait_frames(2)
	_check(_inspecting() and not prompt.visible, "prompt hidden")
	await _tap_key(KEY_E)
	_check(not player.call("is_reading"), "E does nothing")
	player.call("try_interact")
	_check(not player.call("is_reading") and _inspecting(), "try_interact does nothing")
	await _tap_key(KEY_TAB)
	_check(not player.call("is_notebook_open"), "Tab does not open notebook")
	player.call("show_note", "x")
	_check(not player.call("is_reading"), "show_note does nothing")
	player.call("start_patching", room.get_node("Photo/PatchUI"))
	_check(not player.call("is_patching"), "start_patching does nothing")
	await _reset_player()
	var from := player.global_position
	await _walk(30)
	_check(_inspecting() and from.distance_to(player.global_position) < 0.01, "cannot walk")
	var yaw := player.rotation.y
	var pitch := head.rotation.x
	player.call("apply_mouse_look", Vector2(100.0, 100.0))
	var same := is_equal_approx(player.rotation.y, yaw) and is_equal_approx(head.rotation.x, pitch)
	_check(_inspecting() and same, "cannot look")
	player.global_position = Vector3(0.0, 2.0, 0.0)
	await _wait_frames(20)
	_check(_inspecting() and player.global_position.y < 1.7, "gravity still applies")
	var was := _inspecting()
	player.call("stop_inspect")
	await _reset_player()
	from = player.global_position
	await _walk(20)
	_check(was and from.distance_to(player.global_position) > 0.5, "can walk after")
	player.call("apply_mouse_look", Vector2(100.0, 0.0))
	_check(was and not is_zero_approx(player.rotation.y), "can look after")


func test_ignored() -> void:
	await _tap_key(KEY_R)
	_check(not _inspecting() and _held() == null, "R ignored with empty hands")
	await _take("Bowl")
	await _look("Note")
	player.call("try_interact")
	var was: bool = player.call("is_reading")
	await _tap_key(KEY_R)
	_check(was and not _inspecting(), "R ignored while reading")
	player.call("close_note")
	await _look("Photo")
	player.call("try_interact")
	was = player.call("is_patching")
	await _tap_key(KEY_R)
	_check(was and not _inspecting(), "R ignored while patching")
	player.call("stop_patching")
	player.call("open_notebook")
	was = player.call("is_notebook_open")
	await _tap_key(KEY_R)
	_check(was and not _inspecting(), "R ignored with notebook open")


func test_hint() -> void:
	_check(not hint.visible, "no hint with empty hands")
	var ignores := hint.mouse_filter == Control.MOUSE_FILTER_IGNORE
	_check(ignores, "hint ignores the mouse")
	await _take("Bowl")
	_check(hint.visible and hint.text == "[R] Lật bát", "hint while holding")
	player.call("start_inspect")
	_check(hint.visible and hint.text == "[R] Cất lại", "hint while inspecting")
	player.call("stop_inspect")
	_check(hint.visible and hint.text == "[R] Lật bát", "hint after inspecting")
	player.call("show_note", "x")
	_check(not hint.visible, "no hint while reading")
	player.call("close_note")
	player.call("start_patching", room.get_node("Photo/PatchUI"))
	_check(not hint.visible, "no hint while patching")
	player.call("stop_patching")
	player.call("open_notebook")
	_check(not hint.visible, "no hint with notebook open")
	player.call("close_notebook")
	await _look("Tray")
	player.call("try_interact")
	await _wait_frames(3)
	_check(_held() == null and not hint.visible, "no hint after placing")


func _load_room() -> bool:
	if InputMap.has_action(&"move_forward"):
		Input.action_release(&"move_forward")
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
	if player == null or not player.has_method("start_inspect"):
		return false
	head = player.get_node_or_null("Head") as Node3D
	camera = player.get_node_or_null("Head/Camera3D") as Camera3D
	hold_point = player.get_node_or_null("Head/Camera3D/HoldPoint") as Node3D
	prompt = player.get_node_or_null("HUD/Prompt") as Label
	hint = player.get_node_or_null("HUD/InspectHint") as Label
	for key: String in BOWLS:
		if room.get_node_or_null(key) == null:
			return false
	return (
		head != null and camera != null and hold_point != null and prompt != null and hint != null
	)


func _aim(spot: Vector3, point: Vector3) -> void:
	player.global_position = spot
	player.velocity = Vector3.ZERO
	var to := point - (spot + EYE)
	player.rotation = Vector3(0.0, atan2(-to.x, -to.z), 0.0)
	head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), 0.0, 0.0)
	await _wait_frames(3)


func _look(key: String) -> void:
	await _aim(SPOTS[key][0], SPOTS[key][1])


func _take(key: String) -> void:
	await _look(key)
	player.call("try_interact")
	await _wait_frames(3)


func _reset_player() -> void:
	player.global_position = OPEN_FLOOR
	player.rotation = Vector3.ZERO
	player.velocity = Vector3.ZERO
	await _wait_frames(3)


func _targets(key: String) -> bool:
	return player.call("interact_target") == room.get_node(key)


func _held() -> Node3D:
	return player.call("get_held_item")


func _inspecting() -> bool:
	return player.call("is_inspecting")


func _walk(frames: int) -> void:
	Input.action_press(&"move_forward")
	await _wait_frames(frames)
	Input.action_release(&"move_forward")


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


func _hold_key(code: Key) -> void:
	await _send_key(code, true)
	for i in 3:
		await _send_key(code, true, true)


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _on_timeout() -> void:
	print("FAIL timeout")
	quit(1)
