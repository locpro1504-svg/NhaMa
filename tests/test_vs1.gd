extends SceneTree

const ACTIONS: Array[StringName] = [
	&"move_forward",
	&"move_back",
	&"move_left",
	&"move_right",
	&"sprint",
]
const START := Vector3(0.0, 0.0, 3.0)
const EXPECTED_CHECKS := 24
const TIMEOUT_SECONDS := 60.0

var failures := 0
var checks := 0
var player: CharacterBody3D
var head: Node3D
var camera: Camera3D


func _initialize() -> void:
	create_timer(TIMEOUT_SECONDS, true, false, true).timeout.connect(_on_timeout)
	_run()


func _run() -> void:
	var packed := load("res://scenes/test_room.tscn") as PackedScene
	if packed == null or not packed.can_instantiate():
		check(false, "load test_room.tscn")
		quit(1)
		return
	var room := packed.instantiate()
	root.add_child(room)
	await process_frame

	player = room.get_node_or_null("Player") as CharacterBody3D
	if player == null or not player.has_method("apply_mouse_look"):
		check(false, "Player is CharacterBody3D with player.gd")
		quit(1)
		return
	head = player.get_node_or_null("Head") as Node3D
	camera = player.get_node_or_null("Head/Camera3D") as Camera3D
	if head == null or camera == null:
		check(false, "Player has Head/Camera3D")
		quit(1)
		return

	check(player.get_parent() == room, "Player is CharacterBody3D under TestRoom")
	check(root.get_camera_3d() == camera, "current camera belongs to Player")
	await test_idle()
	await test_directions()
	await test_speeds()
	await test_walls()
	await test_slide()
	await test_mouse_look()

	release_all()
	if checks != EXPECTED_CHECKS:
		failures += 1
		print("FAIL ran %d of %d checks" % [checks, EXPECTED_CHECKS])
	print("RESULT: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func test_idle() -> void:
	await reset(START)
	var from := player.global_position
	await wait_frames(60)
	var now := player.global_position
	var still := from.distance_to(now) < 0.01 and absf(now.y) < 0.05
	check(still and player.is_on_floor(), "idle: no drift, stays on floor")
	var eye := camera.global_position - now
	check(eye.distance_to(Vector3(0.0, 1.6, 0.0)) < 0.01, "camera at eye height")


func test_directions() -> void:
	var cases := {
		&"move_forward": Vector3.FORWARD,
		&"move_back": Vector3.BACK,
		&"move_left": Vector3.LEFT,
		&"move_right": Vector3.RIGHT,
	}
	for action: StringName in cases:
		var moved: Vector3 = await measure([action])
		var ok := moved.length() > 1.0 and moved.normalized().dot(cases[action]) > 0.99
		check(ok, "direction %s" % action)


func test_speeds() -> void:
	var walk: Vector3 = await measure([&"move_forward"])
	check(absf(walk.length() - 3.0) <= 0.3, "walk speed %.2f" % walk.length())
	var sprint: Vector3 = await measure([&"move_forward", &"sprint"])
	check(absf(sprint.length() - 5.0) <= 0.5, "sprint speed %.2f" % sprint.length())
	var diagonal: Vector3 = await measure([&"move_forward", &"move_right"])
	var length := diagonal.length()
	var ok := length > 2.7 and length <= walk.length() + 0.01
	check(ok, "diagonal speed %.2f" % length)
	var turned: Vector3 = await measure([&"move_forward"], -PI / 2.0)
	var right := turned.length() > 1.0 and turned.normalized().dot(Vector3.RIGHT) > 0.99
	check(right, "forward follows yaw after 90 degree turn")
	var offset := camera.global_position - player.global_position
	check(offset.distance_to(Vector3(0.0, 1.6, 0.0)) < 0.01, "camera follows Player")


func test_walls() -> void:
	var walls := {
		"north": 0.0,
		"south": PI,
		"east": -PI / 2.0,
		"west": PI / 2.0,
	}
	for wall: String in walls:
		var yaw: float = walls[wall]
		await reset(Vector3.ZERO, yaw)
		var direction := Vector3.FORWARD.rotated(Vector3.UP, yaw)
		Input.action_press(&"move_forward")
		Input.action_press(&"sprint")
		var furthest := 0.0
		var lowest := 0.0
		for i in 150:
			await physics_frame
			var now := player.global_position
			furthest = maxf(furthest, maxf(absf(now.x), absf(now.z)))
			lowest = minf(lowest, now.y)
		var reached := player.global_position.dot(direction)
		release_all()
		await wait_frames(2)
		var ok := furthest <= 4.70 and reached >= 4.5 and lowest > -0.05
		check(ok, "wall %s: reached %.3f, max %.3f" % [wall, reached, furthest])


func test_slide() -> void:
	await reset(Vector3(0.0, 0.0, -4.5))
	Input.action_press(&"move_forward")
	Input.action_press(&"move_right")
	await wait_frames(60)
	var now := player.global_position
	release_all()
	await wait_frames(2)
	check(now.x > 1.0 and absf(now.z) <= 4.70, "slides along wall when moving diagonally")


func test_mouse_look() -> void:
	await reset(Vector3.ZERO)
	player.call("apply_mouse_look", Vector2(100.0, 0.0))
	check((-player.global_basis.z).x > 0.1, "mouse right turns right")
	await reset(Vector3.ZERO)
	player.call("apply_mouse_look", Vector2(-100.0, 0.0))
	check((-player.global_basis.z).x < -0.1, "mouse left turns left")
	await reset(Vector3.ZERO)
	player.call("apply_mouse_look", Vector2(0.0, 100.0))
	check((-camera.global_basis.z).y < -0.1, "mouse down looks down")
	await reset(Vector3.ZERO)
	player.call("apply_mouse_look", Vector2(0.0, -100.0))
	check((-camera.global_basis.z).y > 0.1, "mouse up looks up")
	var limit := deg_to_rad(89.0)
	player.call("apply_mouse_look", Vector2(0.0, -100000.0))
	check(absf(head.rotation.x - limit) < 0.001, "pitch clamped looking up")
	player.call("apply_mouse_look", Vector2(0.0, 100000.0))
	check(absf(head.rotation.x + limit) < 0.001, "pitch clamped looking down")


func measure(actions: Array, yaw: float = 0.0) -> Vector3:
	await reset(Vector3.ZERO, yaw)
	for action: StringName in actions:
		Input.action_press(action)
	await wait_frames(10)
	var from := player.global_position
	await wait_frames(30)
	var moved := player.global_position - from
	release_all()
	await wait_frames(2)
	moved.y = 0.0
	return moved * (Engine.physics_ticks_per_second / 30.0)


func reset(spot: Vector3, yaw: float = 0.0) -> void:
	release_all()
	player.global_position = spot
	player.rotation = Vector3(0.0, yaw, 0.0)
	player.velocity = Vector3.ZERO
	head.rotation = Vector3.ZERO
	await wait_frames(10)


func release_all() -> void:
	for action in ACTIONS:
		Input.action_release(action)


func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _on_timeout() -> void:
	print("FAIL timeout")
	quit(1)
