extends CharacterBody3D

@export var walk_speed := 3.0
@export var sprint_speed := 5.0
@export var mouse_sensitivity := 0.002
@export var pitch_limit_degrees := 89.0

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var _head: Node3D = $Head


func _ready() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var motion := event as InputEventMouseMotion
			apply_mouse_look(motion.screen_relative)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	var speed := sprint_speed if Input.is_action_pressed(&"sprint") else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	move_and_slide()


func apply_mouse_look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	var limit := deg_to_rad(pitch_limit_degrees)
	var pitch := _head.rotation.x - relative.y * mouse_sensitivity
	_head.rotation.x = clampf(pitch, -limit, limit)
