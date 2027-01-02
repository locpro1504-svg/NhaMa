extends SceneTree

const EXPECTED_CHECKS := 53
const TIMEOUT_SECONDS := 60.0
const SHORT_SINK := 0.6
const EYE := Vector3(0.0, 1.6, 0.0)
const SPOTS := {
	"Bowl": [Vector3(2.5, 0.0, 2.7), Vector3(2.5, 0.76, 1.5)],
	"BowlTrue": [Vector3(4.2, 0.0, 0.2), Vector3(4.2, 0.76, -1.0)],
	"BowlChest": [Vector3(-2.28, 0.0, -1.2), Vector3(-2.28, 0.47, -2.5)],
	"BowlCupboard": [Vector3(-3.4, 0.0, -1.3), Vector3(-4.6, 0.86, -1.3)],
	"Tray": [Vector3(-2.5, 0.0, 2.7), Vector3(-2.5, 0.58, 1.5)],
	"RicePot": [Vector3(-3.5, 0.0, 2.7), Vector3(-3.5, 0.66, 1.5)],
}
const PROMPT := "[E] Xới cơm"
const WRONG_NOTE := "Đũa tự dựng đứng trong bát."
const SEEN_RICE := "Cơm trong bát vơi đi, dù không ai ngồi đó."

var failures := 0
var checks := 0
var room: Node
var player: CharacterBody3D
var head: Node3D
var prompt: Label
var note_label: Label
var notebook: Panel
var pot: Node
var tray: Node3D
var rice: Node3D
var sticks: Node3D


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	var groups: Array[Callable] = [
		test_empty,
		test_true_bowl,
		test_wrong_bowl.bind("Bowl"),
		test_wrong_bowl.bind("BowlChest"),
		test_wrong_bowl.bind("BowlCupboard"),
		test_retry.bind("Bowl"),
		test_retry.bind("BowlTrue"),
		test_lift_while_sinking,
		test_serve_twice,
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


func test_empty() -> void:
	await _look("RicePot")
	var no_target: bool = player.call("interact_target") == null
	_check(no_target and not prompt.visible, "empty tray: no rice prompt")
	_check(not rice.visible and not sticks.visible, "rice and chopsticks hidden")
	_check(is_equal_approx(pot.get("sink_seconds"), 3.0), "default sink_seconds is 3.0")
	var angles: Array[float] = []
	var placed := true
	for i in 5:
		var decor := tray.get_node_or_null("DecorBowl%d" % (i + 1)) as MeshInstance3D
		if decor == null:
			break
		var flat := Vector2(decor.position.x, decor.position.z)
		var on_top := is_equal_approx(decor.position.y, 0.075)
		var solid := not decor.find_children("*", "CollisionShape3D", true, false).is_empty()
		placed = placed and on_top and not solid and absf(flat.length() - 0.23) < 0.001
		angles.append(fposmod(rad_to_deg(flat.angle()), 360.0))
	_check(angles.size() == 5, "five decor bowls")
	_check(placed, "decor bowls on tray, 0.23 m from center, no collision")
	angles.sort()
	var even := angles.size() == 5
	for i in angles.size():
		var gap := fposmod(angles[(i + 1) % angles.size()] - angles[i], 360.0)
		even = even and absf(gap - 72.0) < 0.1
	_check(even, "decor bowls 72 degrees apart")


func test_true_bowl() -> void:
	pot.set("sink_seconds", SHORT_SINK)
	var todo: PackedStringArray = notebook.call("todo_entries")
	await _place("BowlTrue")
	await _look("RicePot")
	_check(prompt.visible and prompt.text == PROMPT, "BowlTrue: rice prompt")
	await _press_e()
	_check(rice.visible and not sticks.visible, "BowlTrue: rice shown")
	_check(_seen().is_empty(), "no record right after serving")
	var first := rice.scale.y
	await _wait_seconds(SHORT_SINK * 0.5)
	_check(rice.visible and rice.scale.y < first, "rice is sinking")
	_check(_seen().is_empty(), "no record while sinking")
	await _wait_seconds(SHORT_SINK)
	_check(not rice.visible, "rice gone after sinking")
	_check(_seen() == PackedStringArray([SEEN_RICE]), "one exact line in notebook")
	_check(notebook.call("todo_entries") == todo, "no new todo")


func test_wrong_bowl(key: String) -> void:
	pot.set("sink_seconds", SHORT_SINK)
	await _place(key)
	await _look("RicePot")
	_check(prompt.visible and prompt.text == PROMPT, "%s: rice prompt" % key)
	await _press_e()
	_check(sticks.visible and not rice.visible, "%s: chopsticks stand" % key)
	var shown: bool = player.call("is_reading")
	_check(shown and note_label.text == WRONG_NOTE, "%s: note text" % key)
	var before := sticks.global_transform
	await _wait_seconds(SHORT_SINK * 1.5)
	var still := sticks.visible and sticks.global_transform.is_equal_approx(before)
	_check(still, "%s: chopsticks stay still" % key)
	_check(_seen().is_empty(), "%s: nothing recorded" % key)


func test_retry(key: String) -> void:
	pot.set("sink_seconds", SHORT_SINK)
	var bowl := await _place(key)
	await _look("RicePot")
	await _press_e()
	player.call("close_note")
	await _wait_seconds(SHORT_SINK * 1.5)
	await _look("RicePot")
	_check(not prompt.visible, "%s served: no prompt" % key)
	await _lift(bowl)
	_check(player.call("get_held_item") == bowl, "%s can be lifted" % key)
	_check(not rice.visible and not sticks.visible, "%s lifted: all hidden" % key)
	await _put_on_tray()
	await _look("RicePot")
	_check(prompt.visible and prompt.text == PROMPT, "%s placed again: prompt" % key)
	await _press_e()
	var served := rice.visible if key == "BowlTrue" else sticks.visible
	_check(served, "%s served again" % key)


func test_lift_while_sinking() -> void:
	pot.set("sink_seconds", SHORT_SINK)
	var bowl := await _place("BowlTrue")
	await _look("RicePot")
	await _press_e()
	_check(rice.visible, "rice sinking before lift")
	await _lift(bowl)
	_check(player.call("get_held_item") == bowl and not rice.visible, "lift hides rice")
	await _wait_seconds(SHORT_SINK * 2.0)
	_check(_seen().is_empty() and not rice.visible, "lifted early: nothing recorded")
	await _put_on_tray()
	await _look("RicePot")
	_check(prompt.visible and not rice.visible, "can serve after early lift")


func test_serve_twice() -> void:
	pot.set("sink_seconds", SHORT_SINK)
	var bowl := await _place("BowlTrue")
	for i in 2:
		await _look("RicePot")
		await _press_e()
		await _wait_seconds(SHORT_SINK * 1.5)
		_check(_seen().size() == 1, "one line after serving %d" % (i + 1))
		await _lift(bowl)
		await _put_on_tray()


func _load_room() -> bool:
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
	pot = room.get_node_or_null("RicePot")
	tray = room.get_node_or_null("Tray") as Node3D
	if player == null or pot == null or tray == null or not tray.has_method("get_item"):
		return false
	head = player.get_node_or_null("Head") as Node3D
	prompt = player.get_node_or_null("HUD/Prompt") as Label
	note_label = player.get_node_or_null("HUD/NotePanel/NoteText") as Label
	notebook = player.get_node_or_null("HUD/NotebookPanel") as Panel
	rice = tray.get_node_or_null("Rice") as Node3D
	sticks = tray.get_node_or_null("Chopsticks") as Node3D
	var ui := head != null and prompt != null and note_label != null and notebook != null
	return ui and rice != null and sticks != null and pot.has_method("prompt_text")


func _aim(spot: Vector3, point: Vector3) -> void:
	player.global_position = spot
	player.velocity = Vector3.ZERO
	var to := point - (spot + EYE)
	player.rotation = Vector3(0.0, atan2(-to.x, -to.z), 0.0)
	head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), 0.0, 0.0)
	await _wait_frames(3)


func _look(key: String) -> void:
	await _aim(SPOTS[key][0], SPOTS[key][1])


func _interact() -> void:
	player.call("try_interact")
	await _wait_frames(3)


func _place(key: String) -> Node3D:
	await _look(key)
	# Rương đóng che BowlChest: lần tương tác đầu mở rương.
	if key == "BowlChest":
		await _interact()
		await _look(key)
	await _interact()
	var bowl: Node3D = player.call("get_held_item")
	await _put_on_tray()
	_check(bowl != null and tray.call("get_item") == bowl, "%s on tray" % key)
	return bowl


func _put_on_tray() -> void:
	await _look("Tray")
	await _interact()


func _lift(bowl: Node3D) -> void:
	# Đóng tờ chữ nếu đang mở, để lần tương tác sau nhặt được bát.
	player.call("close_note")
	await _aim(SPOTS["Tray"][0], bowl.global_position + Vector3(0.0, 0.06, 0.0))
	await _interact()


func _press_e() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.physical_keycode = KEY_E
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _wait_frames(2)


func _seen() -> PackedStringArray:
	return notebook.call("seen_entries")


func _wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func _wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout
	await _wait_frames(2)


func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _on_timeout() -> void:
	print("FAIL timeout")
	quit(1)
