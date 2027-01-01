extends SceneTree

const EXPECTED_CHECKS := 57
const WINDOW_ONLY_CHECKS := 3
const TIMEOUT_SECONDS := 60.0
const EYE := Vector3(0.0, 1.6, 0.0)
const STANDS := {
	"Bowl": Vector3(2.5, 0.0, 2.7),
	"Tray": Vector3(-2.5, 0.0, 2.7),
	"Note": Vector3(2.5, 0.0, -0.8),
	"Chest": Vector3(-2.5, 0.0, -1.2),
}
const AIMS := {
	"Bowl": Vector3(2.5, 0.76, 1.5),
	"Tray": Vector3(-2.5, 0.58, 1.5),
	"Note": Vector3(2.5, 0.91, -2.0),
	"Chest": Vector3(-2.5, 0.3, -2.5),
}
const PROMPTS := {
	"Bowl": "[E] Nhặt bát",
	"Tray": "[E] Đặt bát",
	"Note": "[E] Đọc",
	"Chest": "[E] Mở rương",
}
const BOWL_ON_TRAY := Vector3(-2.5, 0.66, 1.5)
const TRAY_EDGE_STAND := Vector3(-2.27, 0.0, 2.7)
const TRAY_EDGE_AIM := Vector3(-2.27, 0.59, 1.5)
const CHEST_FRONT := Vector3(-2.5, 0.2, -2.25)
const DEFAULT_NOTE := "Tờ giấy thử. Nội dung thật sẽ viết sau."

var failures := 0
var checks := 0
var room: Node
var player: CharacterBody3D
var head: Node3D
var hold_point: Node3D
var prompt: Label
var note_panel: Control
var note_label: Label


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	var groups: Array[Callable] = [
		test_targets,
		test_no_target,
		test_range,
		test_empty_tray,
		test_pickup,
		test_second_item,
		test_occupied_tray,
		test_place,
		test_reading,
		test_falling,
		test_keys,
		test_mouse_capture,
		test_hud,
		test_note_default,
		test_chest,
		test_collision_size,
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


func test_targets() -> void:
	for key: String in ["Bowl", "Note", "Chest"]:
		await _look(key)
		_check(_target() == room.get_node(key), "target %s" % key)
		_check(prompt.visible and prompt.text == PROMPTS[key], "prompt %s" % key)
	await _pick_bowl()
	await _look("Tray")
	_check(_target() == room.get_node("Tray"), "target Tray")
	_check(prompt.visible and prompt.text == PROMPTS["Tray"], "prompt Tray")


func test_no_target() -> void:
	await _aim(Vector3(2.5, 0.0, 4.5), AIMS["Bowl"])
	_check(_has_no_target(), "too far from Bowl")
	await _aim(Vector3(-2.5, 0.0, 0.5), AIMS["Chest"])
	_check(_has_no_target(), "too far from Chest")

	await _look("Bowl")
	player.rotation = Vector3(0.0, PI, 0.0)
	head.rotation = Vector3.ZERO
	await _wait_frames(3)
	_check(_has_no_target(), "looking away")

	var blocker := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.6, 2.0, 0.1)
	shape.shape = box
	blocker.add_child(shape)
	blocker.position = Vector3(2.5, 1.0, 2.2)
	room.add_child(blocker)
	await _look("Bowl")
	_check(_has_no_target(), "blocked by obstacle")
	room.remove_child(blocker)
	blocker.queue_free()
	await _wait_frames(3)
	_check(_target() == room.get_node("Bowl"), "target returns without obstacle")


func test_range() -> void:
	await _aim_chest_at(1.95)
	var inside := _target() == room.get_node("Chest") and prompt.visible
	_check(inside, "target at 1.95 m")
	await _aim_chest_at(2.05)
	_check(_has_no_target(), "no target at 2.05 m")


func test_empty_tray() -> void:
	await _look("Tray")
	_check(_has_no_target(), "empty hands: no prompt on Tray")


func test_pickup() -> void:
	var bowl := room.get_node("Bowl") as Node3D
	var camera := player.get_node("Head/Camera3D") as Camera3D
	var offset := camera.to_local(hold_point.global_position)
	var placed := offset.z < 0.0 and offset.y < 0.0 and offset.x > 0.0
	_check(placed, "HoldPoint is in front, lower, right")
	await _pick_bowl()
	_check(_held() == bowl and bowl.get_parent() == hold_point, "Bowl is held")
	var before := bowl.global_position
	player.rotation.y += PI / 2.0
	await _wait_frames(3)
	var follows := bowl.global_position.distance_to(hold_point.global_position) < 0.01
	_check(follows and bowl.global_position.distance_to(before) > 0.2, "Bowl follows camera")
	_check(_collision_of(bowl).disabled, "held Bowl has no collision")


func test_second_item() -> void:
	var bowl := room.get_node("Bowl") as Node3D
	var second := bowl.duplicate() as Node3D
	second.name = "Bowl2"
	await _pick_bowl()
	room.add_child(second)
	await _look("Bowl")
	_check(_has_no_target(), "no prompt for second item")
	player.call("try_interact")
	await _wait_frames(3)
	_check(_held() == bowl and second.get_parent() == room, "still holding first Bowl only")


func test_occupied_tray() -> void:
	var bowl := room.get_node("Bowl") as Node3D
	var second := bowl.duplicate() as Node3D
	second.name = "Bowl2"
	var slot := room.get_node("Tray/Slot") as Marker3D
	await _pick_bowl()
	await _look("Tray")
	player.call("try_interact")
	await _wait_frames(3)
	room.add_child(second)
	await _pick_bowl()
	await _aim(TRAY_EDGE_STAND, TRAY_EDGE_AIM)
	var ray := player.get_node("Head/Camera3D/InteractRay") as RayCast3D
	ray.force_raycast_update()
	var hits_tray := ray.get_collider() == room.get_node("Tray")
	_check(hits_tray and _has_no_target(), "no prompt on occupied Tray")
	player.call("try_interact")
	await _wait_frames(3)
	var first_stays := bowl.global_position.distance_to(slot.global_position) < 0.01
	_check(_held() == second and first_stays, "cannot place a second Bowl")


func test_place() -> void:
	var bowl := room.get_node("Bowl") as Node3D
	var slot := room.get_node("Tray/Slot") as Marker3D
	await _pick_bowl()
	await _look("Tray")
	player.call("try_interact")
	await _wait_frames(3)
	_check(bowl.global_position.distance_to(slot.global_position) < 0.01, "Bowl at Slot")
	_check(bowl.get_parent() == room, "Bowl back under TestRoom")
	_check(_held() == null, "hands empty after placing")
	_check(not _collision_of(bowl).disabled, "placed Bowl has collision")

	await _aim(STANDS["Tray"], BOWL_ON_TRAY)
	_check(_target() == bowl, "can target Bowl on Tray")
	player.call("try_interact")
	await _wait_frames(3)
	_check(_held() == bowl, "picked up Bowl again")
	await _look("Tray")
	_check(prompt.visible and prompt.text == PROMPTS["Tray"], "Tray is empty again")


func test_reading() -> void:
	var note := room.get_node("Note")
	await _look("Note")
	player.call("try_interact")
	await _wait_frames(3)
	var shown: bool = note_panel.visible and note_label.text == note.get("note_text")
	_check(player.call("is_reading") and shown, "note is shown")
	_check(not prompt.visible, "prompt hidden while reading")

	var from := player.global_position
	Input.action_press(&"move_forward")
	await _wait_frames(30)
	_release_all()
	_check(from.distance_to(player.global_position) < 0.01, "cannot walk while reading")
	var yaw := player.rotation.y
	var pitch := head.rotation.x
	player.call("apply_mouse_look", Vector2(100.0, 100.0))
	var same := is_equal_approx(player.rotation.y, yaw) and is_equal_approx(head.rotation.x, pitch)
	_check(same, "cannot look while reading")

	player.call("try_interact")
	_check(not player.call("is_reading") and not note_panel.visible, "note is closed")
	player.rotation.y = PI
	from = player.global_position
	Input.action_press(&"move_forward")
	await _wait_frames(20)
	_release_all()
	_check(from.distance_to(player.global_position) > 0.5, "can walk after closing")
	player.call("apply_mouse_look", Vector2(100.0, 0.0))
	_check(not is_equal_approx(player.rotation.y, PI), "can look after closing")


func test_falling() -> void:
	player.call("show_note", DEFAULT_NOTE)
	player.global_position = Vector3(0.0, 2.0, 0.0)
	player.velocity = Vector3.ZERO
	await _wait_frames(20)
	var fell := player.global_position.y < 1.7
	_check(player.call("is_reading") and fell, "falls while reading")


func test_keys() -> void:
	await _look("Note")
	await _tap_key(KEY_E)
	_check(player.call("is_reading"), "E interacts")
	await _tap_key(KEY_E)
	_check(not player.call("is_reading"), "E closes note")

	await _send_key(KEY_E, true)
	for i in 3:
		await _send_key(KEY_E, true, true)
	_check(player.call("is_reading"), "holding E does not repeat")
	await _send_key(KEY_E, false)

	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _wait_frames(2)
	_check(player.call("is_reading"), "click does nothing while reading")
	click = click.duplicate() as InputEventMouseButton
	click.pressed = false
	Input.parse_input_event(click)
	Input.flush_buffered_events()

	await _send_key(KEY_E, true)
	for i in 3:
		await _send_key(KEY_E, true, true)
	_check(not player.call("is_reading"), "held E closes note and does not reopen")
	await _send_key(KEY_E, false)

	await _tap_key(KEY_E)
	await _tap_key(KEY_ESCAPE)
	_check(not player.call("is_reading"), "Esc closes note")


func test_mouse_capture() -> void:
	if _is_headless():
		print("note: headless, mouse capture when closing a note is NOT tested")
		return
	await _look("Note")
	_check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "mouse captured before reading")
	await _tap_key(KEY_E)
	await _tap_key(KEY_E)
	var kept_e: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_check(not player.call("is_reading") and kept_e, "mouse captured after closing with E")
	await _tap_key(KEY_E)
	await _tap_key(KEY_ESCAPE)
	var kept_esc: bool = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	_check(not player.call("is_reading") and kept_esc, "mouse captured after closing with Esc")


func test_hud() -> void:
	var crosshair := player.get_node_or_null("HUD/Crosshair") as Control
	_check(crosshair != null and crosshair.visible, "has Crosshair")
	var controls := player.get_node("HUD").find_children("*", "Control", true, false)
	var ignored := controls.size() >= 4
	for node in controls:
		if (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
			ignored = false
	_check(ignored, "HUD controls ignore the mouse")
	_check(not note_panel.visible, "NotePanel hidden at start")


func test_note_default() -> void:
	var script := load("res://scripts/note.gd") as GDScript
	var fresh := script.new() as Node
	var in_room := room.get_node("Note")
	var same: bool = fresh.get("note_text") == DEFAULT_NOTE
	_check(same and in_room.get("note_text") == DEFAULT_NOTE, "default note_text")
	fresh.free()


func test_chest() -> void:
	var chest := room.get_node("Chest") as Node3D
	var lid := room.get_node("Chest/Lid") as Node3D
	var lid_mesh := room.get_node("Chest/Lid/MeshInstance3D") as Node3D
	var hinge := chest.to_local(lid.global_position)
	var lid_center := chest.to_local(lid_mesh.global_position)
	var at_back := absf(hinge.z + 0.25) < 0.01 and lid_center.z > hinge.z + 0.2
	_check(at_back, "lid hinge is at the back")
	_check(chest.global_basis.z.dot(Vector3.BACK) > 0.99, "chest front faces +Z")
	_check(not chest.call("is_open"), "chest starts closed")
	var before := lid.basis.get_rotation_quaternion()
	var front_height := lid.to_global(Vector3(0.0, 0.0, 0.5)).y
	await _look("Chest")
	player.call("try_interact")
	await _wait_frames(3)
	_check(chest.call("is_open"), "chest is open")
	var angle := rad_to_deg(before.angle_to(lid.basis.get_rotation_quaternion()))
	_check(angle >= 60.0, "lid rotated %.1f degrees" % angle)
	_check(lid.to_global(Vector3(0.0, 0.0, 0.5)).y > front_height + 0.3, "lid front moved up")
	await _look("Chest")
	_check(_has_no_target(), "no prompt after opening")


func test_collision_size() -> void:
	var measured := 0
	var wrong: Array[String] = []
	for child in room.get_children():
		var key := String(child.name)
		if not child is StaticBody3D or key == "Floor" or key.begins_with("Wall"):
			continue
		var width := _footprint(child)
		measured += 1
		if width.x > 1.0 or width.y > 1.0 or width == Vector2.ZERO:
			wrong.append(key)
	_check(measured >= 7 and wrong.is_empty(), "collision width <= 1 m %s" % str(wrong))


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
	if player == null or not player.has_method("try_interact"):
		return false
	head = player.get_node_or_null("Head") as Node3D
	hold_point = player.get_node_or_null("Head/Camera3D/HoldPoint") as Node3D
	prompt = player.get_node_or_null("HUD/Prompt") as Label
	note_panel = player.get_node_or_null("HUD/NotePanel") as Control
	note_label = player.get_node_or_null("HUD/NotePanel/NoteText") as Label
	for key: String in STANDS:
		if room.get_node_or_null(key) == null:
			return false
	var hud_ok := prompt != null and note_panel != null and note_label != null
	return head != null and hold_point != null and hud_ok


func _aim(spot: Vector3, point: Vector3) -> void:
	player.global_position = spot
	player.velocity = Vector3.ZERO
	var to := point - (spot + EYE)
	player.rotation = Vector3(0.0, atan2(-to.x, -to.z), 0.0)
	head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), 0.0, 0.0)
	await _wait_frames(3)


func _aim_chest_at(distance: float) -> void:
	var drop := EYE.y - CHEST_FRONT.y
	var back := sqrt(distance * distance - drop * drop)
	await _aim(Vector3(CHEST_FRONT.x, 0.0, CHEST_FRONT.z + back), CHEST_FRONT)


func _look(key: String) -> void:
	await _aim(STANDS[key], AIMS[key])


func _pick_bowl() -> void:
	await _look("Bowl")
	player.call("try_interact")
	await _wait_frames(3)


func _target() -> Node:
	return player.call("interact_target")


func _held() -> Node3D:
	return player.call("get_held_item")


func _has_no_target() -> bool:
	return _target() == null and not prompt.visible


func _collision_of(body: Node) -> CollisionShape3D:
	return body.get_node("CollisionShape3D") as CollisionShape3D


func _footprint(body: Node) -> Vector2:
	var bounds := AABB()
	var first := true
	for node in body.find_children("*", "CollisionShape3D", true, false):
		var collision := node as CollisionShape3D
		var size: Vector3
		if collision.shape is BoxShape3D:
			size = (collision.shape as BoxShape3D).size
		elif collision.shape is CylinderShape3D:
			var cylinder := collision.shape as CylinderShape3D
			size = Vector3(cylinder.radius * 2.0, cylinder.height, cylinder.radius * 2.0)
		else:
			return Vector2.INF
		var box := collision.global_transform * AABB(-size / 2.0, size)
		bounds = box if first else bounds.merge(box)
		first = false
	return Vector2(bounds.size.x, bounds.size.z)


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"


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


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _on_timeout() -> void:
	print("FAIL timeout")
	quit(1)
